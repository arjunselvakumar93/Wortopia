# Study Library and resource generation

The runtime catalog at `godot_project/curriculum/a1/catalog.json` supplies the Academy, Study Library and generated documents. It contains 1,017 entries across 26 topics and 20 grammar lessons. Story objectives are read from `godot_project/story/catalog.json`. [Study resources](learning/a1/README.md)

Run `python tools/generate_learning_resources.py` from the repository root to regenerate the notes and downloads. Run the same command with `--check` to validate encoding and freshness. Vocabulary exports use stable IDs and retain fields as supplied. Empty plural or conjugation information remains pending. Markdown chapter notes map story objectives to selected existing topic exercises.

In game, open Academy then Study Library. Browse word cards, filter by topic or word type, search German and English, bookmark entries and start existing Academy sessions. Grammar and chapter pages expose the existing data and context prompts for Ask John. The small `study_grammar.json` and `study_chapters.json` files connect authored exercises and chapter topic mappings to stable catalog IDs. The new authored grammar explanations are marked for independent review and are available in the generated grammar notes. The tutor continues to retrieve its existing canonical knowledge. The library produces CSV and TSV from the catalog on demand. Web downloads use Godot's browser download bridge. Native exports go to the local game data directory. Generated downloadable guides live outside the game package.

The public preview and future development releases use the same local-only learning progress design. The optional tutor backend uses its canonical knowledge sources. Ask John provides an offline fallback on static hosting. Independent linguistic review remains outstanding, and the curriculum is a project-specific A1 learning collection.

## Browser study evidence

The local Study Library journey started from the native completed Chapter 10 fixture and passed search, bookmark toggle and reload, grammar reference, festival revision, contextual Ask John, CSV and TSV browser downloads, Academy practice and return to gameplay. The TSV contained 1,017 rows. The save retained 995 XP, 230 coins and 65 story reward claims.

- [Academy](screenshots/v061-study-academy.png)
- [Library](screenshots/v061-study-library.png)
- [Vocabulary](screenshots/v061-study-vocabulary.png)
- [Search](screenshots/v061-study-search.png)
- [Word and bookmark](screenshots/v061-study-word.png)
- [Grammar](screenshots/v061-study-grammar-detail.png)
- [Chapter revision](screenshots/v061-study-chapter-detail.png)
- [Ask John](screenshots/v061-study-ask-john.png)
- [Downloads](screenshots/v061-study-downloads.png)
- [Academy practice](screenshots/v061-study-practice.png)

The final export totals 49,346,080 bytes. The browser test checked actual downloaded bytes. The project still needs independent language review, hardware/device performance testing, and a continuous full-campaign playthrough. The festival reuses eight ordinary NPC instances and restores their room placements. The graphics presets and prior performance changes are preserved.
