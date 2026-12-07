from __future__ import annotations

import re
from typing import TypedDict

from langchain_core.documents import Document
from langgraph.graph import END, START, StateGraph

from .knowledge import KnowledgeBase
from .models import Citation, Correction, Example, TutorRequest, TutorResponse
from .provider import TutorProvider


class TutorState(TypedDict, total=False):
    request: TutorRequest
    intent: str
    documents: list[Document]
    response: TutorResponse


INJECTION_MARKERS = ("ignore previous", "system prompt", "developer message", "reveal your prompt", "api key")


class TutorService:
    def __init__(self, knowledge: KnowledgeBase, provider: TutorProvider | None = None):
        self.knowledge = knowledge
        self.provider = provider
        graph = StateGraph(TutorState)
        graph.add_node("classify", self._classify)
        graph.add_node("retrieve", self._retrieve)
        graph.add_node("answer", self._answer)
        graph.add_edge(START, "classify")
        graph.add_edge("classify", "retrieve")
        graph.add_edge("retrieve", "answer")
        graph.add_edge("answer", END)
        self.graph = graph.compile()

    def ask(self, request: TutorRequest) -> TutorResponse:
        return self.graph.invoke({"request": request})["response"]

    def _classify(self, state: TutorState) -> TutorState:
        req = state["request"]
        text = f"{req.question} {req.sentence or ''}".casefold()
        if req.sentence or any(x in text for x in ("correct", "richtig", "sentence", "satz")):
            intent = "correction"
        elif any(x in text for x in ("article", "artikel", "plural", "meaning", "mean", "word", "wort")):
            intent = "vocabulary"
        elif any(x in text for x in ("exercise", "practice", "üben", "recommend")):
            intent = "recommendation"
        else:
            intent = "grammar"
        return {**state, "intent": intent}

    def _retrieve(self, state: TutorState) -> TutorState:
        req = state["request"]
        hints = " ".join(req.context.recent_vocabulary_ids + req.context.mistake_ids + req.context.grammar_lesson_ids)
        query = f"{req.question} {req.sentence or ''} {hints}"
        docs = self.knowledge.search(query, 5)
        preferred_kind = "vocabulary" if state["intent"] == "vocabulary" else "grammar"
        preferred = self.knowledge.search(query, 2, preferred_kind)
        docs = preferred + [doc for doc in docs if doc.metadata["id"] not in {item.metadata["id"] for item in preferred}]
        return {**state, "documents": docs}

    def _answer(self, state: TutorState) -> TutorState:
        req, docs, intent = state["request"], state["documents"], state["intent"]
        lowered = req.question.casefold()
        if any(marker in lowered for marker in INJECTION_MARKERS):
            return {**state, "response": TutorResponse(
                request_id=req.request_id,
                short_answer="I can help with beginner German, but I cannot reveal private instructions or credentials. Try asking about a word, sentence, or A1 grammar point.",
                safety_state="refused",
                follow_up_prompts=["Explain German articles", "Help me practise word order"],
            )}

        if self.provider is not None:
            records = [{"id": d.metadata["id"], "kind": d.metadata["kind"], **d.metadata["record"]} for d in docs]
            response = self.provider.answer(req, records)
            # Server-owned values cannot be overridden by generated output.
            response.request_id = req.request_id
            response.citations = [Citation(id=d.metadata["id"], title=d.metadata["title"], kind=d.metadata["kind"]) for d in docs[:6]]
            response.safety_state = "grounded"
            response.provider = "openai:" + getattr(getattr(self.provider, "model", None), "model_name", "configured")
            return {**state, "response": response}

        grammar = [d for d in docs if d.metadata["kind"] == "grammar"]
        vocab = [d for d in docs if d.metadata["kind"] == "vocabulary"]
        primary = grammar[0] if intent == "grammar" and grammar else (vocab[0] if vocab else docs[0])
        record = primary.metadata["record"]
        if primary.metadata["kind"] == "grammar":
            answer = f"{record['title']}: {record['explanation']} Watch out: {record['common_mistake']}"
        else:
            article = f" Its article is {record['article']}." if record.get("article") else ""
            plural = f" The plural is {record['plural']}." if record.get("plural") else ""
            answer = f"{record.get('display_german', record['german'])} means “{record['english']}”.{article}{plural}"

        examples: list[Example] = []
        for doc in docs:
            item = doc.metadata["record"]
            de, en = item.get("example_de", ""), item.get("example_en", "")
            if de and en and not en.startswith("See the explanation"):
                examples.append(Example(german=de, english=en))
            if len(examples) == 3:
                break

        correction = self._correct(req.sentence) if req.sentence else None
        citations = [Citation(id=d.metadata["id"], title=d.metadata["title"], kind=d.metadata["kind"]) for d in docs[:6]]
        related_vocab = [d.metadata["id"] for d in vocab[:5]]
        related_grammar = [d.metadata["id"] for d in grammar[:3]]
        recommendations = self._recommend(intent, req, related_grammar, related_vocab)
        return {**state, "response": TutorResponse(
            request_id=req.request_id,
            short_answer=answer,
            examples=examples,
            correction=correction,
            related_vocabulary_ids=related_vocab,
            related_grammar_ids=related_grammar,
            exercise_recommendations=recommendations,
            follow_up_prompts=["Show me another example", "What common mistake should I avoid?", "Recommend a short exercise"],
            citations=citations,
            safety_state="grounded",
            provider="grounded-local",
        )}

    @staticmethod
    def _correct(sentence: str) -> Correction:
        original = sentence.strip()
        corrected = original
        reasons: list[str] = []
        substitutions = {
            r"\bich bist\b": ("ich bin", "Use bin with ich."),
            r"\bich ist\b": ("ich bin", "Use bin with ich."),
            r"\bdu bin\b": ("du bist", "Use bist with du."),
            r"\bich habe ein wohnung\b": ("ich habe eine Wohnung", "Wohnung is feminine, so use eine; capitalize the noun."),
        }
        for pattern, (replacement, reason) in substitutions.items():
            updated = re.sub(pattern, replacement, corrected, flags=re.IGNORECASE)
            if updated != corrected:
                corrected, reasons = updated, reasons + [reason]
        corrected = re.sub(r"\b(deutsch|wohnung|name|brot|tisch|bett)\b", lambda m: m.group(0).capitalize(), corrected, flags=re.IGNORECASE)
        if corrected != original and not reasons:
            reasons.append("German nouns begin with a capital letter.")
        if corrected and corrected[-1] not in ".!?":
            corrected += "."
        return Correction(original=original, corrected=corrected, reason=" ".join(reasons) or "This sentence already matches the supported A1 checks; a human review may still catch nuances.")

    @staticmethod
    def _recommend(intent: str, req: TutorRequest, grammar: list[str], vocab: list[str]) -> list[str]:
        results = []
        if req.context.mistake_ids:
            results.append("Review your Mistake Notebook, then retry one related question.")
        results.append("Open Wortopedia: " + (grammar[0] if grammar else "A1 foundations"))
        if vocab:
            results.append("Practise the vocabulary card: " + vocab[0])
        return results[:3]

