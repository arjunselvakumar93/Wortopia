# Architecture and remaining product scope

The current vertical slice is Chapter 01. The educational scope remains CEFR A1 and A2 only. The existing curriculum and character documents remain authoritative for the longer product plan, including all 15 characters, both Angels, and the spelling Micheal.

Runtime responsibilities:

- `ChapterState.gd`: versioned checkpoint schema, vocabulary, activities, mistakes, idempotent rewards.
- `AdventurePlayer.gd`: grounded movement, skeletal locomotion and camera collision arm.
- `Village.gd`: licensed model composition, static collisions and material batching.
- `Adventure.gd`: chapter orchestration, interactions and interface.
- `LearningIcon.gd`: portable vector interface artwork.

Local browser storage uses Godot's persistent `user://` filesystem. No account or remote learner database is connected. The state model can later be moved behind a service boundary without changing controller or scene composition. Backend credentials must never be embedded in the web build.

The roadmap retains 20 story chapters, Goethe-oriented listening/reading/writing/speaking coverage, Wortopedia, Ask John AI tutor, vocabulary collection, mistake notebook, adaptive revision, educational mini-games, mock examinations and learning analytics. Only the small Chapter 01 activities are implemented now. Speaking is visibly marked as future work.

Future service architecture remains Python, FastAPI and PostgreSQL; LangChain/LangGraph orchestration; RAG using Qdrant and Hugging Face models; speech recognition; machine-learning recommendations; ETL, SQL analytics, dbt and Power BI; and Docker with CI/CD. These are roadmap items, not current integrations. No corresponding dependencies are added to the visual milestone.

Further art work includes richer facial acting, more expressive custom rigs, a less stylized terrain treatment, larger building variety, richer gardens and shop interiors, authored audio and broader environmental animation. The current character pack is deliberately small and stylized rather than cinematic-quality character art.
