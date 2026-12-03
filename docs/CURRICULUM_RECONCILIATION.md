# A1 curriculum source reconciliation

## Supplied source

`A1_VOCABULARY_SOURCE.txt` is the authoritative source supplied for v0.3.1. The deterministic importer reads it as UTF-8, requires numbered categories 1–26, parses every Markdown table row, and fails if the source-row count is not exactly 960. The row-level ledger is stored in `godot_project/curriculum/a1/source_row_audit.json`.

| Reconciliation measure | Result |
|---|---:|
| Categories | 26 / 26 |
| Markdown tables | 30 |
| Source rows | 960 |
| Imported/accounted rows | 960 / 960 |
| Unique source entries | 960 |
| Existing stable IDs reused | 102 |
| New source entries | 858 |
| Exact duplicate source rows merged | 0 |
| Rows retaining slash-separated meanings | 87 |
| Unresolved source rows | 0 |
| Earlier non-equivalent starter entries retained | 27 |
| Separately provenanced world-brief supplements | 30 |
| Total accessible catalog entries | 1,017 |

Each source row maps to one `source-row-NNNN` reference. Umlauts, `ß`, capitalization, articles, multiple meanings, pronouns, expressions and complete sentences are preserved. No supplied row was silently discarded. No unverified plural or conjugation was invented: absent linguistic details remain empty or explicitly pending.

The 30 extra physical-world concepts requested by the v0.3.1 brief but absent from the source—such as bathroom fixtures—are marked `Wortopia v0.3.1 master prompt`; they are not counted as supplied-source imports. No linguistic correction was applied during this import because none was independently verified. Formal Goethe word-list validation remains pending and separate from this topic-based study source.

## Learning coverage

| Dataset | Accessible records |
|---|---:|
| Vocabulary and expressions | 1,017 |
| Listening activities | 150 |
| Reading activities | 150 |
| Structured writing activities | 100 |
| Grammar lessons | 20 |
| Mini-game definitions | 4 |

The original 60 MP3 listening activities remain available. Ninety additional source-derived listening prompts use the device/browser German speech engine and are identified accordingly. Every catalog entry is available to Academy sessions even if its physical town location is not yet built.
