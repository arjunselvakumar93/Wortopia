"""Losslessly reconcile the supplied 26-category Wortopia vocabulary source.

Every Markdown table row receives a source reference and an audit disposition.
Existing IDs are reused for equivalent topic/German entries so saved learning
records remain valid. No plural or conjugation is invented.
"""
from __future__ import annotations

import json
import re
import unicodedata
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "A1_VOCABULARY_SOURCE.txt"
OUT = ROOT / "godot_project" / "curriculum" / "a1"
OLD = OUT / "catalog.json"

TOPIC_IDS = [
    "personal", "family", "greetings", "pronouns", "questions", "numbers",
    "time", "calendar", "verbs", "modal", "food", "home", "shopping",
    "clothes", "travel", "education", "work", "health", "weather",
    "hobbies", "technology", "adjectives", "prepositions", "connectors",
    "public", "sentences",
]

LOCATION_BY_TOPIC = {
    "food": ["academy", "apartment_kitchen", "bakery", "supermarket"],
    "home": ["academy", "apartment"],
    "shopping": ["academy", "supermarket", "bakery"],
    "clothes": ["academy", "apartment_bedroom", "clothing_shop"],
    "travel": ["academy", "railway_station"],
    "education": ["academy", "school", "library"],
    "work": ["academy", "bakery", "workplace"],
    "health": ["academy", "apartment_bathroom", "hospital", "pharmacy"],
    "weather": ["academy", "park", "town_square"],
    "hobbies": ["academy", "park", "town_square"],
    "technology": ["academy", "apartment", "post_office"],
    "public": ["academy", "town_square", "railway_station"],
}

# Explicit concepts requested by the v0.3.1 world brief but absent from the
# supplied 960-row study list. These remain separately provenanced; they are
# never counted as supplied-source imports.
WORLD_SUPPLEMENTS = {
    "der Teppich": ("carpet", "home"), "der Vorhang": ("curtain", "home"),
    "das Regal": ("shelf", "home"), "das Bücherregal": ("bookcase", "home"),
    "das Bild": ("picture", "home"), "die Pflanze": ("plant", "home"),
    "das Kissen": ("pillow", "home"), "die Decke": ("blanket", "home"),
    "die Matratze": ("mattress", "home"), "der Spiegel": ("mirror", "home"),
    "der Wecker": ("alarm clock", "home"), "der Nachttisch": ("bedside table", "home"),
    "die Schuhe": ("shoes", "clothes"), "der Backofen": ("oven", "home"),
    "die Spüle": ("sink", "home"), "der Topf": ("pot", "home"),
    "die Pfanne": ("frying pan", "home"), "die Badewanne": ("bathtub", "home"),
    "das Waschbecken": ("washbasin", "home"), "das Handtuch": ("towel", "home"),
    "die Seife": ("soap", "health"), "die Zahnbürste": ("toothbrush", "health"),
    "die Zahnpasta": ("toothpaste", "health"), "das Shampoo": ("shampoo", "health"),
    "die Brezel": ("pretzel", "food"), "das Croissant": ("croissant", "food"),
    "das Mehl": ("flour", "food"), "der Korb": ("basket", "shopping"),
    "der Ofen": ("oven", "food"), "der Einkaufswagen": ("shopping cart", "shopping"),
}


def norm(value: str) -> str:
    value = unicodedata.normalize("NFC", value).strip()
    value = re.sub(r"\s+", " ", value)
    return value.casefold().rstrip(".?!")


def parse_source() -> tuple[list[dict], list[dict]]:
    text = SOURCE.read_text(encoding="utf-8-sig")
    lines = text.splitlines()
    heading_re = re.compile(r"^##\s+\*\*(\d+)\.\s*(.*?)\*\*\s*$")
    topics: list[dict] = []
    rows: list[dict] = []
    current: dict | None = None
    table_header: list[str] | None = None
    table_index = 0
    row_in_topic = 0
    for line_no, line in enumerate(lines, 1):
        heading = heading_re.match(line)
        if heading:
            number = int(heading.group(1))
            if not 1 <= number <= 26:
                continue
            current = {
                "id": TOPIC_IDS[number - 1], "number": number,
                "title": heading.group(2), "cefr": "A1 pending formal verification",
                "source": "A1_VOCABULARY_SOURCE.txt",
            }
            topics.append(current)
            table_header = None
            table_index = 0
            row_in_topic = 0
            continue
        if current is None or not line.startswith("|"):
            table_header = None
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if all(re.fullmatch(r":?-{3,}:?", c) for c in cells):
            table_index += 1
            continue
        if len(cells) >= 2 and cells[0].casefold() == "german":
            table_header = cells
            continue
        if table_header and len(cells) >= 2:
            row_in_topic += 1
            rows.append({
                "source_row": len(rows) + 1,
                "source_line": line_no,
                "topic_number": current["number"],
                "topic": current["id"],
                "table": table_index,
                "topic_row": row_in_topic,
                "german": cells[0],
                "english": cells[1],
            })
    if len(topics) != 26 or [t["number"] for t in topics] != list(range(1, 27)):
        raise ValueError("Source must contain exactly the numbered categories 1-26")
    if len(rows) != 960:
        raise ValueError(f"Expected 960 source rows, found {len(rows)}")
    return topics, rows


def split_article(display: str) -> tuple[str, str]:
    match = re.match(r"^(der|die|das)\s+(.+)$", display, re.IGNORECASE)
    return (match.group(1).lower(), match.group(2)) if match else ("", display)


def part_of_speech(row: dict, article: str) -> str:
    if article:
        return "noun"
    if row["topic"] in ("verbs", "modal") or row["english"].lower().startswith("to "):
        return "verb"
    if row["topic"] == "pronouns": return "pronoun"
    if row["topic"] == "questions": return "question word"
    if row["topic"] == "adjectives": return "adjective"
    if row["topic"] == "prepositions": return "preposition"
    if row["topic"] == "connectors": return "conjunction or adverb"
    if row["topic"] in ("greetings", "sentences"): return "expression"
    return "pending linguistic review"


def example_for(row: dict, article: str) -> tuple[str, str]:
    german, english = row["german"], row["english"]
    if row["topic"] == "sentences" or german.endswith((".", "?", "!")):
        return german, english
    if article:
        return f"Das Wort heute ist: {german}.", f"Today's word is: {english}."
    return f"Heute lernen wir: {german}.", f"Today we learn: {english}."


def main() -> None:
    topics, source_rows = parse_source()
    old = json.loads(OLD.read_text(encoding="utf-8")) if OLD.exists() else {}
    old_vocab = old.get("vocabulary", [])
    old_by_topic_german: dict[tuple[str, str], list[dict]] = defaultdict(list)
    old_by_exact: dict[tuple[str, str, str], dict] = {}
    for item in old_vocab:
        old_by_topic_german[(item.get("topic", ""), norm(item.get("display_german", "")))].append(item)
        old_by_exact[(item.get("topic", ""), norm(item.get("display_german", "")), norm(item.get("english", "")))] = item

    canonical: list[dict] = []
    by_exact: dict[tuple[str, str, str], dict] = {}
    audit: list[dict] = []
    reused_ids: set[str] = set()
    new_count = duplicate_count = 0
    for row in source_rows:
        exact_key = (row["topic"], norm(row["german"]), norm(row["english"]))
        if exact_key in by_exact:
            item = by_exact[exact_key]
            item["source_references"].append(f"source-row-{row['source_row']:04d}")
            duplicate_count += 1
            disposition = "duplicate-source-row-merged"
        else:
            article, base = split_article(row["german"])
            candidates = old_by_topic_german.get((row["topic"], norm(row["german"])), [])
            old_item = old_by_exact.get(exact_key, candidates[0] if candidates else None)
            if old_item and old_item["id"] not in reused_ids:
                entry_id = old_item["id"]
                reused_ids.add(entry_id)
                disposition = "existing-id-reused"
            else:
                entry_id = f"src-{row['topic_number']:02d}-{row['topic_row']:03d}"
                disposition = "new-entry-added"
                new_count += 1
            example_de, example_en = example_for(row, article)
            item = {
                "id": entry_id,
                "german": base,
                "display_german": row["german"],
                "english": row["english"],
                "topic": row["topic"],
                "cefr": "A1 pending formal verification",
                "part_of_speech": part_of_speech(row, article),
                "article": article,
                "plural": "",
                "example_de": example_de,
                "example_en": example_en,
                "audio": "browser-tts:de-DE",
                "grammar": [],
                "conjugations": {},
                "separable": None,
                "characters": [],
                "locations": LOCATION_BY_TOPIC.get(row["topic"], ["academy"]),
                "source": "A1_VOCABULARY_SOURCE.txt",
                "source_references": [f"source-row-{row['source_row']:04d}"],
                "validation": "source-imported; linguistic details pending",
                "bookmarked_default": False,
            }
            canonical.append(item)
            by_exact[exact_key] = item
        audit.append({**row, "entry_id": item["id"], "disposition": disposition})

    # Preserve starter entries that are not equivalent to a source entry.
    source_keys = {(v["topic"], norm(v["display_german"])) for v in canonical}
    retained_supplemental = []
    for item in old_vocab:
        if (item.get("topic", ""), norm(item.get("display_german", ""))) not in source_keys:
            kept = dict(item)
            kept["source_references"] = []
            kept["validation"] = "supplementary-reviewed"
            retained_supplemental.append(kept)

    vocabulary = canonical + retained_supplemental
    existing_display = {norm(v["display_german"]) for v in vocabulary}
    world_added = 0
    for index, (display, (english, topic)) in enumerate(WORLD_SUPPLEMENTS.items(), 1):
        if norm(display) in existing_display:
            continue
        article, base = split_article(display)
        vocabulary.append({
            "id": f"world-supp-{index:03d}", "german": base, "display_german": display,
            "english": english, "topic": topic, "cefr": "supplementary pending verification",
            "part_of_speech": "noun", "article": article, "plural": "",
            "example_de": f"Das Wort heute ist: {display}.", "example_en": f"Today's word is: {english}.",
            "audio": "browser-tts:de-DE", "grammar": [], "conjugations": {}, "separable": None,
            "characters": [], "locations": LOCATION_BY_TOPIC.get(topic,["academy"]),
            "source": "Wortopia v0.3.1 master prompt", "source_references": [],
            "validation": "supplementary; linguistic details pending", "bookmarked_default": False,
        })
        existing_display.add(norm(display)); world_added += 1
    ids = [v["id"] for v in vocabulary]
    if len(ids) != len(set(ids)):
        raise ValueError("Reconciliation produced duplicate stable IDs")

    catalog = dict(old)
    def meaning_options(index: int) -> list[str]:
        answer = canonical[index]["english"]
        values = [answer]
        for offset in (17, 43, 79, 131):
            candidate = canonical[(index + offset) % len(canonical)]["english"]
            if candidate not in values: values.append(candidate)
            if len(values) == 4: break
        return values

    listening = [e for e in old.get("listening", []) if not str(e.get("id","")).startswith("listen-src-")]
    reading = [e for e in old.get("reading", []) if not str(e.get("id","")).startswith("read-src-")]
    writing = [e for e in old.get("writing", []) if not str(e.get("id","")).startswith("write-src-")]
    for i, word in enumerate(canonical[130:220], 1):
        script = f"Hören Sie gut zu. Das Wort ist: {word['display_german']}."
        listening.append({"id":f"listen-src-{i:03d}","topic":word["topic"],"script":script,
            "audio":"browser-tts:de-DE","question":"Which meaning matches the word you heard?",
            "options":meaning_options(i+129),"answer":word["english"],"transcript":script,
            "translation":f"Listen carefully. The word is: {word['english']}.","kind":"world_listening","validation":"source-derived"})
        reading.append({"id":f"read-src-{i:03d}","topic":word["topic"],"document_type":["label","notice","message","shopping list","timetable"][i%5],
            "title":"Wortopia world document","text":f"In Wortopia lesen wir: {word['display_german']}. Das bedeutet: {word['english']}.",
            "question":f"What does “{word['display_german']}” mean?","options":meaning_options(i+129),"answer":word["english"],
            "vocabulary_ids":[word["id"]],"validation":"source-derived"})
    for i, word in enumerate(canonical[190:240], 1):
        accepted = list(dict.fromkeys([word["display_german"],word["german"]]))
        writing.append({"id":f"write-src-{i:03d}","topic":word["topic"],"kind":"structured","interface":["form","message","list","ticket","postcard"][i%5],
            "prompt":f"Write the German word or expression for: {word['english']}","accepted":accepted,
            "model":word["display_german"],"validation":"source-derived","sensitive_data":False})
    catalog.update({
        "schema_version": 2,
        "release": "0.3.1",
        "source_status": "960/960 supplied rows reconciled",
        "topics": topics,
        "vocabulary": vocabulary,
        "listening": listening,
        "reading": reading,
        "writing": writing,
        "source_reconciliation": {
            "source_rows": len(source_rows),
            "accounted_rows": len(audit),
            "imported_rows": len(source_rows),
            "unique_source_entries": len(canonical),
            "existing_ids_reused": sum(1 for v in canonical if str(v["id"]).startswith("a1-")),
            "new_entries_added": sum(1 for v in canonical if not str(v["id"]).startswith("a1-")),
            "duplicate_rows_merged": duplicate_count,
            "retained_supplemental_entries": sum(1 for v in retained_supplemental if v.get("source") != "Wortopia v0.3.1 master prompt"),
            "world_brief_supplements_added": sum(1 for v in vocabulary if v.get("source") == "Wortopia v0.3.1 master prompt"),
            "total_catalog_entries": len(vocabulary),
            "unresolved_rows": 0,
            "formal_goethe_validation": "pending",
        },
    })
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "catalog.json").write_text(json.dumps(catalog, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (OUT / "topics.json").write_text(json.dumps(topics, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (OUT / "vocabulary.json").write_text(json.dumps(vocabulary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    expressions = [v for v in vocabulary if v["part_of_speech"] in ("expression", "conjunction or adverb") or " " in v["display_german"]]
    (OUT / "expressions.json").write_text(json.dumps(expressions, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (OUT / "source_row_audit.json").write_text(json.dumps(audit, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (OUT / "exercises.json").write_text(json.dumps({"listening":listening,"reading":reading,"writing":writing,"mini_games":catalog.get("mini_games",[])}, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    summary = catalog["source_reconciliation"] | {
        "categories": len(topics),
        "tables": len({(r["topic_number"], r["table"]) for r in source_rows}),
        "rows_by_topic": dict(sorted(Counter(r["topic"] for r in source_rows).items())),
        "listening_activities": len(listening), "reading_activities": len(reading), "writing_activities": len(writing),
    }
    (OUT / "reconciliation_summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(summary, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
