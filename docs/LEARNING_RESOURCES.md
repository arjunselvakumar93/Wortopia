# Study Library and resource generation

The runtime catalog at `godot_project/curriculum/a1/catalog.json` supplies the Academy, Study Library and generated documents. It contains 1,017 entries across 26 topics and 20 grammar lessons. Story objectives are read from `godot_project/story/catalog.json`. [Study resources](learning/a1/README.md)

Run `python tools/generate_learning_resources.py` from the repository root to regenerate the notes and downloads. Run the same command with `--check` to validate encoding and freshness. Vocabulary exports use stable IDs and retain fields as supplied. Empty plural or conjugation information remains pending. Markdown chapter notes map story objectives to selected existing topic exercises.

In game, open Academy then Study Library. Browse word cards, filter by topic or word type, search German and English, bookmark entries and start existing Academy sessions. Grammar and chapter pages expose the existing data and context prompts for Ask John. The library produces CSV and TSV from the catalog on demand. Web downloads use Godot's browser download bridge. Native exports go to the local game data directory. No downloadable guide is embedded in the game package.

The public preview and future development releases use the same local-only learning progress design. The optional tutor backend uses its canonical knowledge sources. Ask John provides an offline fallback on static hosting. Independent linguistic review remains outstanding, and the curriculum is a project-specific A1 learning collection.
