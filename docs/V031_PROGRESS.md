# Wortopia v0.3.1 progress ledger

Updated: 2026-12-03

Branch: `feature/v0.3.1-immersive-world`

## Baseline

- Starting commit: `bb6d628e11bd054088e12cf47e1e1200e91348c5`
- Local checkpoint: `tools/checkpoints/Wortopia-v0.3.1-start.bundle`
- Supplied source: `A1_VOCABULARY_SOURCE.txt`
- Source audit: 26 categories, 30 Markdown tables, 960 rows, valid UTF-8.
- Pre-existing local files preserved: reordered `project.godot` settings and generated curriculum test UID.

## Milestones

- [x] Add camera obstruction safeguards; native baseline did not reproduce the reported defect, regression views added.
- [x] Reconcile all 960 source rows with stable-ID reuse and provenance.
- [x] Add reusable data-driven interactive vocabulary objects.
- [x] Extend save migration without losing v2/v3 player progress.
- [x] Furnish apartment learning zones and expand priority locations.
- [x] Add physical missions, location discovery and vocabulary vision.
- [x] Extend Academy search/revision coverage to the complete catalog.
- [x] Run native, curriculum, migration and browser regression suites.
- [x] Export, publish and verify v0.3.1.

Validated counts: 1,017 catalog entries; 150 listening, 150 reading and 100 writing activities; 215 physical objects. Native chapter suite passes 37 checks; curriculum/world suite passes 44 checks. Local Chromium story and learning persistence flows pass without console or resource failures.

Published from main commit `5a101799f48ce50f173006abfed357fa308a7895`. Main validation and Pages deployment succeeded. The public v0.3.1 learning flow passed with schema-4 persistence and no browser or resource failures.

## Evidence log

This file is updated after each validated milestone. Counts are recorded from generated manifests rather than estimated manually.
