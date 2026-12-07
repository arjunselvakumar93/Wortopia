from __future__ import annotations

import hashlib
import json
import math
import re
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable

from langchain_core.documents import Document
from langchain_core.embeddings import Embeddings
import chromadb


TOKEN_RE = re.compile(r"[\wÄÖÜäöüß]+", re.UNICODE)


class LocalSemanticEmbeddings(Embeddings):
    """Deterministic, private embeddings suitable for the small reviewed corpus.

    Character n-grams make German compounds and inflections retrieve sensibly.
    No model download, network request, personal data, or per-token charge occurs.
    """

    def __init__(self, dimensions: int = 384):
        self.dimensions = dimensions

    def _embed(self, text: str) -> list[float]:
        normalized = " ".join(TOKEN_RE.findall(text.casefold()))
        features = normalized.split()
        features += [normalized[i : i + 3] for i in range(max(0, len(normalized) - 2))]
        vector = [0.0] * self.dimensions
        for feature in features:
            digest = hashlib.blake2b(feature.encode("utf-8"), digest_size=8).digest()
            value = int.from_bytes(digest, "little")
            vector[value % self.dimensions] += -1.0 if value & 1 else 1.0
        norm = math.sqrt(sum(x * x for x in vector)) or 1.0
        return [x / norm for x in vector]

    def embed_documents(self, texts: list[str]) -> list[list[float]]:
        return [self._embed(text) for text in texts]

    def embed_query(self, text: str) -> list[float]:
        return self._embed(text)


def load_documents(repo_root: Path) -> list[Document]:
    base = repo_root / "godot_project" / "curriculum" / "a1"
    grammar = json.loads((base / "grammar.json").read_text(encoding="utf-8"))
    vocabulary = json.loads((base / "vocabulary.json").read_text(encoding="utf-8"))
    documents: list[Document] = []
    for item in grammar:
        content = " | ".join(str(item.get(key, "")) for key in (
            "title", "explanation", "example_de", "example_en", "common_mistake"
        ))
        documents.append(Document(page_content=content, metadata={
            "id": item["id"], "kind": "grammar", "title": item["title"], "record": item
        }))
    for item in vocabulary:
        content = " | ".join(str(item.get(key, "")) for key in (
            "display_german", "german", "english", "article", "plural", "example_de", "example_en", "topic"
        ))
        documents.append(Document(page_content=content, metadata={
            "id": item["id"], "kind": "vocabulary", "title": item.get("display_german", item["german"]), "record": item
        }))
    return documents


@dataclass
class KnowledgeBase:
    documents: list[Document]
    embeddings: LocalSemanticEmbeddings
    collection: object
    by_id: dict[str, Document]

    @classmethod
    def build(cls, repo_root: Path) -> "KnowledgeBase":
        docs = load_documents(repo_root)
        embeddings = LocalSemanticEmbeddings()
        client = chromadb.EphemeralClient()
        collection = client.get_or_create_collection("wortopia-a1", metadata={"hnsw:space": "cosine"})
        batch_size = 400
        for offset in range(0, len(docs), batch_size):
            batch = docs[offset : offset + batch_size]
            collection.add(
                ids=[d.metadata["id"] for d in batch],
                documents=[d.page_content for d in batch],
                embeddings=embeddings.embed_documents([d.page_content for d in batch]),
                metadatas=[{"kind": d.metadata["kind"], "title": d.metadata["title"]} for d in batch],
            )
        return cls(docs, embeddings, collection, {d.metadata["id"]: d for d in docs})

    def search(self, query: str, limit: int = 6, kind: str | None = None) -> list[Document]:
        candidate_count = min(40, len([d for d in self.documents if not kind or d.metadata["kind"] == kind]))
        options = {"query_embeddings": [self.embeddings.embed_query(query)], "n_results": candidate_count}
        if kind:
            options["where"] = {"kind": kind}
        results = self.collection.query(**options)
        query_folded = query.casefold()
        query_tokens = set(TOKEN_RE.findall(query_folded))
        candidates = [self.by_id[record_id] for record_id in results["ids"][0]]
        vector_ranks = {document.metadata["id"]: candidate_count - index for index, document in enumerate(candidates)}

        def relevance(document: Document) -> tuple[float, float]:
            record = document.metadata["record"]
            terms = [str(record.get(key, "")).casefold() for key in ("german", "display_german", "english", "title")]
            exact = max((len(term) for term in terms if len(term) > 2 and term in query_folded), default=0)
            overlap = len(query_tokens.intersection(TOKEN_RE.findall(document.page_content.casefold())))
            vector_rank = vector_ranks[document.metadata["id"]]
            return (exact * 100 + overlap * 5 + vector_rank / candidate_count, exact)

        candidates.sort(key=relevance, reverse=True)
        return candidates[:limit]

