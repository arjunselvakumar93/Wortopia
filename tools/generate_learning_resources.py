"""Generate UTF-8 study resources from Wortopia's canonical runtime catalog."""
import argparse
import csv
import io
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "godot_project/curriculum/a1/catalog.json"
STORY = ROOT / "godot_project/story/catalog.json"
OUT = ROOT / "docs/learning/a1"
CHAPTER_TOPICS = ROOT / "godot_project/curriculum/a1/study_chapters.json"
GRAMMAR_GUIDANCE = ROOT / "godot_project/curriculum/a1/study_grammar.json"


def load(path):
    return json.loads(path.read_text(encoding="utf-8"))


def cell(value):
    return str(value or "—").replace("|", r"\|").replace("\n", " ")


def unique(rows):
    ids = [row["id"] for row in rows]
    if len(set(ids)) != len(ids):
        raise ValueError("Duplicate curriculum IDs")
    return set(ids)


def generate():
    catalog, story = load(CATALOG), load(STORY)
    words, topics, grammar = (catalog[key] for key in ("vocabulary", "topics", "grammar"))
    topic_ids = unique(topics)
    unique(words)
    unique(grammar)
    chapters = story["chapters"]
    if [row["id"] for row in chapters] != [f"chapter-{i:02}" for i in range(1, 11)]:
        raise ValueError("Chapter references require the ten A1 chapters")
    for row in words:
        if row["topic"] not in topic_ids or any(not row.get(k, "").strip() for k in ("id", "german", "display_german", "english", "part_of_speech")):
            raise ValueError(f"Invalid vocabulary row {row['id']}")
    files = {}
    disclaimer = "Source: Wortopia's canonical curriculum and authored story. Independent linguistic review remains outstanding. Blank plurals and conjugations indicate missing verified information.\n\n"
    links = []
    columns = ["id", "display_german", "english", "topic", "part_of_speech", "article", "plural", "example_de", "example_en", "validation"]
    for topic in topics:
        filename = f"vocabulary/{topic['number']:02}-{topic['id']}.md"
        links.append(f"- [{topic['title']}]({filename})")
        lines = [f"# {topic['title']}\n\n", disclaimer, "| German | English | Type | Article | Plural | Example DE | Example EN | ID | Review |\n|---|---|---|---|---|---|---|---|---|\n"]
        rows = [word for word in words if word["topic"] == topic["id"]]
        for word in rows:
            keys = ["display_german", "english", "part_of_speech", "article", "plural", "example_de", "example_en", "id", "validation"]
            lines.append("| " + " | ".join(cell(word.get(key)) for key in keys) + " |\n")
        for word in rows:
            if word.get("conjugations"):
                lines.append(f"\n- {word['display_german']} ({word['id']}): " + ", ".join(f"{key} {value}" for key, value in word["conjugations"].items()) + "\n")
        files[filename] = "".join(lines)
    grammar_notes = ["# A1 grammar\n\n", disclaimer]
    guidance = load(GRAMMAR_GUIDANCE)
    if set(guidance) != {row["id"] for row in grammar}:
        raise ValueError("Grammar guidance must reference all existing grammar IDs")
    for row in grammar:
        if not set(row["related_topics"]) <= topic_ids:
            raise ValueError(f"Invalid grammar topic {row['id']}")
        grammar_notes.append(f"## {row['title']} ({row['id']})\n\n{row['explanation']}\n\n- German: {row['example_de']}\n- English: {row['example_en']}\n- Common mistake: {row['common_mistake']}\n- Topics: {', '.join(row['related_topics'])}\n\n")
        rule, example, translation, question, answer = guidance[row["id"]]
        grammar_notes.append(f"**Study explanation (authored, review pending):** {rule}\n\n- {example}\n- {translation}\n\nPractice: {question}\n\nAnswer: {answer}\n\n")
        exercise = next((e for e in catalog["reading"] if e["topic"] in row["related_topics"]), None)
        if exercise:
            grammar_notes.append(f"Topic revision ({exercise['id']}): {exercise['text']} {exercise['question']}\n\nAnswer: {exercise['answer']}\n\n")
    files["grammar/README.md"] = "".join(grammar_notes)
    chapter_links = []
    combined = []
    chapter_topics = load(CHAPTER_TOPICS)
    if set(chapter_topics) != {chapter["id"] for chapter in chapters}:
        raise ValueError("Missing or unknown chapter topic mappings")
    for chapter in chapters:
        refs = chapter_topics[chapter["id"]]
        if not set(refs) <= topic_ids:
            raise ValueError("Invalid chapter topic")
        filename = f"chapters/{chapter['id']}-notes.md"
        chapter_links.append(f"- [{chapter['title']}]({filename})")
        lines = [f"# {chapter['title']}\n\n", disclaimer, "## Journey and learning objectives\n\n"]
        lines.extend(f"- {o['text']}\n" for o in chapter["objectives"])
        lines.append("\n## Vocabulary for revision\n\n")
        for topic in refs:
            for word in [w for w in words if w["topic"] == topic][:5]:
                lines.append(f"- {word['display_german']} — {word['english']} ({word['id']})\n")
        lines.append("\n## Academy practice\n\n")
        for ref in refs:
            exercise = next((e for e in catalog["reading"] if e["topic"] == ref), None)
            if exercise is None:
                lines.append(f"- Browse the {ref} topic in Academy vocabulary.\n")
                continue
            lines.append(f"- {exercise['text']} {exercise['question']} ({exercise['id']})\n  - Answer: {exercise['answer']}\n")
        files[filename] = "".join(lines)
        combined.append(files[filename])
    files["downloads/wortopia-a1-chapter-revision.md"] = "\n".join(combined)
    files["downloads/wortopia-a1-grammar-notes.md"] = files["grammar/README.md"]
    def word_list(title, rows):
        return f"# {title}\n\n"+disclaimer+"\n".join(
            f"- **{row['display_german']}** — {row['english']} ({row['id']})"
            for row in rows
        )+"\n"
    files["revision/essential-verbs.md"] = word_list("Verbs for A1 revision", [w for w in words if w["part_of_speech"] == "verb"])
    files["revision/essential-nouns.md"] = word_list("Nouns for A1 revision", [w for w in words if w["part_of_speech"] == "noun"])
    files["revision/useful-sentences.md"] = word_list("Useful expressions and sentences", [w for w in words if w["part_of_speech"] == "expression" or w["topic"] == "sentences"])
    files["revision/articles-and-plurals.md"] = "# Articles and plurals\n\n"+disclaimer+"\n".join(
        f"- {w['display_german']} — {w['plural'] or 'Plural pending verification'} ({w['id']})"
        for w in words if w["part_of_speech"] == "noun"
    )
    files["revision/common-mistakes.md"] = "# Common mistakes\n\n"+disclaimer+"\n".join(
        f"- {g['title']} ({g['id']}): {g['common_mistake']}" for g in grammar
    )
    files["revision/everyday-conversations.md"] = "# Everyday conversations\n\n"+disclaimer+(
        "## Introductions\n\nA: Wie heißt du? — What's your name?\n\nB: Ich heiße Leo. — My name is Leo.\n\n"
        "## Shopping\n\nA: Was möchten Sie? — What would you like?\n\nB: Drei Brote, bitte. — Three loaves, please.\n\n"
        "## Invitations\n\nA: Möchtest du mit uns feiern? — Would you like to celebrate with us?\n\nB: Ja, sehr gern! — Yes, gladly!\n\n"
        "These are authored revision dialogues. Related topics: personal, food, shopping, hobbies, greetings. Independent review is pending.\n"
    )
    files["revision/self-assessment.md"] = "# A1 self-assessment\n\n"+disclaimer+"\n".join(
        f"- {e['id']}: {e['text']} {e['question']}\n  - Answer: {e['answer']}\n"
        for e in catalog["reading"][:12]
    )
    files["revision/a1-revision-guide.md"] = "# Printable A1 revision guide\n\n"+disclaimer+(
        "Work through the chapters, practise difficult vocabulary and review grammar. Use written prompts and recordings where available.\n\n"
        "1. Introductions and greetings\n2. Shopping and quantities\n3. Questions and sentence order\n4. Friends and invitations\n5. Directions and transport\n6. Cooking and descriptions\n7. Festival revision\n\n"
        "Review your mistakes in Academy and choose further practice in family, health, employment and education.\n"
    )
    files["downloads/wortopia-a1-vocabulary.md"] = "\n".join(files[name] for name in sorted(files) if name.startswith("vocabulary/"))
    for name, delimiter, fields in [
        ("wortopia-a1-vocabulary.csv", ",", columns),
        ("wortopia-a1-flashcards.tsv", "\t", ["display_german", "english", "id"]),
    ]:
        buffer = io.StringIO(newline="")
        writer = csv.writer(buffer, delimiter=delimiter, lineterminator="\n")
        if delimiter == ",": writer.writerow(fields)
        writer.writerows([row.get(field, "") for field in fields] for row in words)
        files[f"downloads/{name}"] = buffer.getvalue()
    files["README.md"] = "# A1 Study Library\n\n" + disclaimer + f"{len(words)} entries · {len(topics)} topics · {len(grammar)} grammar lessons · {len(chapters)} chapter notes\n\n## Vocabulary\n\n" + "\n".join(links) + "\n\n## Grammar\n\n[Grammar lessons](grammar/README.md)\n\n## Chapter revision\n\n" + "\n".join(chapter_links) + "\n\n## Revision guides\n\n" + "\n".join(f"- [{Path(name).stem.replace('-', ' ').title()}]({name})" for name in sorted(files) if name.startswith("revision/")) + "\n\n## Downloads\n\n" + "\n".join(f"- [{Path(name).name}]({name})" for name in sorted(files) if name.startswith("downloads/")) + "\n"
    return {name: content.rstrip()+"\n" if name.endswith(".md") else content for name, content in files.items()}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    files = generate()
    for relative, content in files.items():
        path = OUT / relative
        data = content.encode("utf-8")
        if args.check:
            if not path.is_file() or path.read_bytes() != data:
                # Git may materialise Markdown and CSV with CRLF on Windows.
                if not path.is_file() or path.read_text(encoding="utf-8") != content:
                    raise SystemExit(f"Stale learning resource: {relative}")
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)
    print(f"{len(files)} learning resources {'verified' if args.check else 'generated'}")


if __name__ == "__main__":
    main()
