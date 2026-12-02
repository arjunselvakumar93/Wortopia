# A1 curriculum source reconciliation

## Supplied-document status

The v0.3.0 request references a comprehensive 26-category vocabulary document. The available session attachment inventory contains only the milestone brief; it contains no vocabulary tables, DOCX, PDF, spreadsheet, or separate source text. Consequently, the supplied document cannot yet be parsed or reconciled without fabricating source data.

| Reconciliation measure | Current result |
|---|---:|
| Source rows available | 0 |
| Source rows imported | 0 |
| Source unique entries | Not measurable |
| Source duplicates merged | Not measurable |
| Source multiple-meaning entries retained | Not measurable |
| Source invalid/unresolved rows | Not measurable |
| Source categories reconciled | 0 / 26 |

This is an explicit external-data gap, not a claim that the source contains zero vocabulary. When the document is attached, every row must be imported into the existing stable-ID schema and this table regenerated.

## Separate Wortopia starter catalog

To make the learning engine usable without misrepresenting the missing source, v0.3.0 contains a separate supplementary starter catalog:

| Dataset | Accessible records |
|---|---:|
| Topic categories | 26 |
| Supplementary vocabulary entries | 130 |
| Listening activities with MP3 audio | 60 |
| Reading activities | 60 |
| Structured writing activities | 50 |
| Reviewed grammar lessons | 20 |
| Mini-game definitions | 4 |

These records are identified as `A1 supplementary` and sourced as `Wortopia curated starter`. They are not described as an exact official Goethe transcription or as a replacement for the missing supplied document. Empty plural fields are intentional: plural forms have not been invented where they were not separately validated.

Automated validation checks stable IDs, required German and English fields, topic references, articles, audio resources, answer options, accepted writing answers, duplicate exercises, and activity reachability.
