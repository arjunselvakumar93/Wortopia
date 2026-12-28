# Wortopia — Architecture Document

For the v0.6.1 development revision, see the [story foundation](V061_STORY_FOUNDATION.md), [Study Library and generation architecture](LEARNING_RESOURCES.md), [performance audit](V061_PERFORMANCE_AUDIT.md) and [technical interview guide](TECHNICAL_GUIDE.md). The diagram below describes the earlier foundation; the current adventure renders in 3D.

**Version:** 1.0  
**Last Updated:** 2026-12-01

## System Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                     WEB BROWSER                             │
│  ┌────────────────────────────────────────────────────────┐ │
│  │          Godot HTML5 Export (Game Client)             │ │
│  │  - 2D rendering, game logic, UI                       │ │
│  │  - Local save files, offline playable                 │ │
│  │  - WebGL graphics                                     │ │
│  └────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
                              ↕ HTTP/REST API
┌─────────────────────────────────────────────────────────────┐
│                   BACKEND SERVER                            │
│  ┌────────────────────────────────────────────────────────┐ │
│  │          FastAPI (Python)                             │ │
│  │  - REST endpoints for game data                       │ │
│  │  - Ask John (RAG tutoring)                            │ │
│  │  - Writing evaluation (LLM-based)                     │ │
│  │  - User authentication                                │ │
│  └────────────────────────────────────────────────────────┘ │
│  ┌────────────────────────────────────────────────────────┐ │
│  │          LangChain / LangGraph                        │ │
│  │  - RAG retrieval (Wortopedia grammar)                 │ │
│  │  - LLM workflows (tutoring, evaluation)               │ │
│  │  - LangSmith tracing & evaluation                     │ │
│  └────────────────────────────────────────────────────────┘ │
│  ┌────────────────────────────────────────────────────────┐ │
│  │          PostgreSQL Database                          │ │
│  │  - User accounts & progress                           │ │
│  │  - Learning events                                    │ │
│  │  - Curriculum content                                │ │
│  │  - Chat history                                       │ │
│  └────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
                              ↕
┌─────────────────────────────────────────────────────────────┐
│              VECTOR DATABASE (Qdrant)                       │
│  - Embedded curriculum documents                           │
│  - Grammar reference retrieval                             │
│  - Semantic search for tutor RAG                           │
└─────────────────────────────────────────────────────────────┘

                              ↕
┌─────────────────────────────────────────────────────────────┐
│              ML PIPELINE (Python)                           │
│  - Feature engineering                                      │
│  - Model training (SKLearn, XGBoost)                        │
│  - Inference serving                                        │
│  - Analytics reports (dbt, Pandas)                          │
└─────────────────────────────────────────────────────────────┘
```

## Component Breakdown

### 1. Game Client (Godot 4 — 3D)

**Technology:** Godot 4, GDScript, 3D (Compatibility + Forward+ renderers)

**Responsibilities:**
- Render 3D cartoon environment with stylized characters
- Handle third-person camera and player movement (WASD, arrows)
- Manage NPC interactions, dialogue, and character animations
- Track local gameplay state (position, inventory, missions, XP/coins)
- Persist save files locally (IndexedDB for web)
- Display polished UI (main menu, HUD, dialogue, inventory)
- Play audio (background music, SFX, German dialogue audio)

**Does NOT:**
- Store secrets or API keys
- Require internet connection (fully playable offline)
- Depend on backend for core gameplay

**Key Systems:**
```
game/
├── scenes/
│   ├── main_menu.tscn          # Main menu UI
│   ├── mood_selection.tscn      # Daily learning mode selection
│   ├── game_world.tscn          # Main game world (town, NPCs, locations)
│   ├── dialogue_ui.tscn         # Dialogue box and character portrait
│   ├── inventory_ui.tscn        # Inventory management
│   └── mini_games/
│       ├── bakery_boss.tscn
│       ├── article_dungeon.tscn
│       └── ...
├── scripts/
│   ├── player_controller.gd     # Leo's movement, collision
│   ├── npc_manager.gd           # NPC spawning, behavior
│   ├── dialogue_system.gd       # Dialogue parsing, branching
│   ├── mission_tracker.gd       # Mission state, progression
│   ├── inventory_system.gd      # Item management
│   ├── save_system.gd           # Local save/load
│   └── ...
├── assets/
│   ├── tilesets/
│   ├── characters/
│   ├── ui/
│   └── audio/
└── project.godot
```

### 2. FastAPI Backend

**Technology:** Python 3.11+, FastAPI, Pydantic, PostgreSQL, Qdrant

**Responsibilities:**
- Authenticate users
- Manage user progress and state (optional cloud sync)
- Serve curriculum content and learning objectives
- Provide Ask John tutoring endpoint (RAG + LLM)
- Evaluate writing submissions (LLM-based)
- Generate personalized recommendations
- Log and track learning events
- Serve analytics data

**Key Endpoints:**
```
POST   /api/auth/register               # Register new user
POST   /api/auth/login                  # Login
GET    /api/user/progress               # Get user's learning progress
POST   /api/user/progress               # Update progress

GET    /api/curriculum/objectives       # Get learning objectives
GET    /api/curriculum/vocabulary       # Get vocab list
GET    /api/curriculum/grammar          # Get grammar topics

POST   /api/tutor/ask-john              # Ask John question
POST   /api/tutor/evaluate-writing      # Evaluate written text
GET    /api/tutor/explain-grammar/:id   # Get grammar explanation

POST   /api/events/log                  # Log learning event
GET    /api/analytics/dashboard         # Get user analytics

GET    /api/health                      # Service health
```

**Key Models:**
```
backend/
├── app.py                      # FastAPI app initialization
├── config.py                   # Configuration & environment vars
├── requirements.txt
├── routes/
│   ├── auth.py
│   ├── user.py
│   ├── curriculum.py
│   ├── tutor.py
│   ├── events.py
│   └── analytics.py
├── models/
│   ├── user.py                 # SQLAlchemy models
│   ├── progress.py
│   ├── curriculum.py
│   └── events.py
├── schemas/
│   ├── user.py                 # Pydantic schemas (request/response)
│   ├── progress.py
│   ├── tutor.py
│   └── events.py
├── services/
│   ├── user_service.py
│   ├── curriculum_service.py
│   ├── tutor_service.py        # RAG tutor orchestration
│   └── event_service.py
├── ai/
│   ├── rag_retriever.py        # LangChain RAG for tutoring
│   ├── llm_wrapper.py          # LLM provider abstraction
│   ├── writing_evaluator.py    # LLM-based writing assessment
│   └── prompts.py              # Prompt templates
├── database/
│   ├── connection.py
│   ├── migrations.py           # Alembic migrations
│   └── seeds.py                # Initial data
├── tests/
│   ├── test_auth.py
│   ├── test_tutor.py
│   └── ...
└── docker/
    └── Dockerfile
```

### 3. Curriculum Database

**Storage:** PostgreSQL + Markdown files (versioned in Git)

**Curriculum Schema:**
```
curriculum/
├── objectives.json             # Machine-readable learning objectives
├── vocabulary/
│   ├── a1_basic.json          # A1 vocabulary lists
│   ├── a2_intermediate.json   # A2 vocabulary lists
│   └── ...
├── grammar/
│   ├── articles.md             # Grammar documentation (Markdown)
│   ├── pronouns.md
│   ├── verbs.md
│   └── ...
├── missions/
│   ├── mission_01.json        # Mission definitions
│   ├── mission_02.json
│   └── ...
└── exercises/
    ├── exercise_vocab_01.json
    ├── exercise_grammar_01.json
    └── ...
```

**Learning Objective Schema (JSON):**
```json
{
  "id": "greeting-01",
  "cefr_level": "A1",
  "topic": "greetings",
  "skill": "listening",
  "title": "Basic Greetings",
  "description": "Understand and use basic greetings",
  "vocabulary": ["hallo", "guten_tag", "wie_geht_es_dir"],
  "grammar": ["pronouns_informal"],
  "prerequisites": [],
  "related_missions": ["mission_01"],
  "related_mini_games": [],
  "assessment_criteria": "Identify greetings in audio 80%+ accuracy",
  "revision_schedule": "daily_first_week,weekly_month_1,monthly_month_2plus",
  "source_reference": "https://www.goethe.de/...",
  "validation_status": "validated"
}
```

### 4. Wortopedia (Grammar Reference)

**Technology:** Markdown files + parsed JSON, served by backend

**Structure:**
```
wortopedia/
├── index.md                    # Grammar reference index
├── articles.md                 # Der, die, das explanation
├── pronouns.md                 # Ich, du, er, sie, etc.
├── verbs.md                    # Verb conjugation guide
├── tenses.md                   # Präsens, Perfekt, Präteritum
├── prepositions.md             # German prepositions
└── ...
```

**Each grammar topic includes:**
- Simple English explanation
- German examples with translations
- Rules and exceptions
- Interactive exercises
- Links to related topics
- Cross-reference to missions where topic appears

### 5. Ask John (RAG Tutoring System)

**Technology:** LangChain, LangGraph, LLMs (Claude via Anthropic), Qdrant

**Flow:**
```
User Question
      ↓
[Context Gathering]
  - Load user level
  - Load current mission
  - Load recent mistakes
  - Retrieve relevant grammar from Wortopedia
      ↓
[RAG Retrieval]
  - Search Qdrant for relevant curriculum
  - Rank documents by relevance
      ↓
[LLM Generation]
  - Build system prompt (teacher role, context)
  - Retrieve grammar docs
  - Generate contextual answer
  - Add citations to grammar topics
      ↓
[Response Formatting]
  - Return markdown with links
  - Suggest follow-up exercises
  - Recommend Wortopedia sections
      ↓
User Receives Answer
```

**Example:**
```
User: "Ich habe Schwierigkeiten mit Artikeln"
System:
1. Retrieves grammar_articles.md from Qdrant
2. Checks user's past wrong answers (mostly "das" errors)
3. Builds context-aware prompt
4. LLM generates explanation with examples
5. Returns answer + "See also: Wortopedia > Articles" link
6. Logs question for analytics
```

### 6. Data Pipeline & Analytics

**Technology:** PostgreSQL, Pandas, dbt, Python, Power BI

**Event Flow:**
```
Game Client
   ↓ (HTTP POST)
FastAPI /api/events/log
   ↓
PostgreSQL events table
   ↓
dbt transformations
   ↓
Fact tables (learning_facts, vocabulary_facts)
   ↓
Power BI Dashboard
```

**Event Schema:**
```json
{
  "event_id": "uuid",
  "learner_id": "pseudonymous_id",
  "session_id": "uuid",
  "timestamp": "2026-12-01T14:30:00Z",
  "event_type": "question_answered",
  "event_data": {
    "objective_id": "greeting-01",
    "exercise_id": "ex-001",
    "cefr_level": "A1",
    "skill": "listening",
    "question": "Select the correct greeting",
    "correct_answer": "Guten Tag",
    "user_answer": "Guten Tag",
    "is_correct": true,
    "attempts": 1,
    "response_time_ms": 3500,
    "hints_used": 0,
    "difficulty_level": "beginner"
  }
}
```

**Analytics Tables (dbt models):**
- `fct_learning_events` — All learning activity
- `fct_vocabulary_retention` — Vocab mastery tracking
- `fct_grammar_errors` — Grammar mistake patterns
- `dim_learners` — Anonymized learner attributes
- `dim_objectives` — Curriculum reference
- `dim_dates` — Time dimension

### 7. Machine Learning Pipeline

**Technology:** Scikit-learn, XGBoost, MLflow, Python

**Use Cases (future milestones):**
- **Vocabulary Retention Prediction** — When will user forget this word?
- **Knowledge Tracing** — Estimate probability of mastery
- **Exercise Difficulty Estimation** — Recommend appropriate challenge level
- **Error Classification** — What kind of mistake (spelling, grammar, comprehension)?
- **Learner Segmentation** — Group learners by learning style/pace

**Pipeline:**
```
Raw Events (PostgreSQL)
   ↓
Feature Engineering (Pandas)
   ↓
Training Dataset
   ↓
Model Training (SKLearn, XGBoost)
   ↓
Model Evaluation (Metrics, Validation)
   ↓
MLflow Registry
   ↓
Inference Endpoint (FastAPI)
   ↓
Personalized Recommendations
```

## Data Flow Examples

### Example 1: User Completes a Reading Exercise

```
1. Game (Godot):
   - User reads newspaper article
   - Answers comprehension questions
   - Presses "Submit Answer"

2. Local Processing (Godot):
   - Calculate score locally
   - Display immediate feedback
   - Add XP to local progress

3. Backend (Optional):
   - POST /api/events/log
   - {
       event_type: "exercise_completed",
       objective_id: "reading-01",
       score: 85,
       response_time: 45000,
       ...
     }

4. Backend Processing:
   - Validate event
   - Store in PostgreSQL
   - Update user analytics
   - Trigger ML recommendation if appropriate

5. Analytics:
   - dbt transforms into fact table
   - Dashboard shows user's reading progress
```

### Example 2: User Asks Ask John a Question

```
1. Game (Godot):
   - User clicks "Ask John" button
   - Opens chat interface
   - Asks: "Warum ist 'Mädchen' das?"

2. Backend (FastAPI):
   POST /api/tutor/ask-john
   {
     question: "Warum ist 'Mädchen' das?",
     user_level: "A1",
     current_mission: "mission_02",
     context: "Learning articles"
   }

3. RAG System (LangChain):
   - Retrieve grammar_articles.md from Qdrant
   - Retrieve noun_genders.md
   - Retrieve mission_02_context.md

4. LLM Generation:
   - Build prompt with context
   - Generate explanation in German
   - Add English translation (if requested)
   - Add exercise suggestion

5. Response:
   {
     answer: "Das Mädchen ist weiblich, aber das Diminutiv -chen macht es neutral. 
              Hier sind Beispiele: der Mann → das Männchen, die Frau → das Frauchen",
     english_translation: "...",
     references: [
       { topic: "articles", link: "/wortopedia/articles" },
       { topic: "noun_genders", link: "/wortopedia/noun-genders" }
     ],
     follow_up_exercises: [
       { id: "ex-002", title: "Diminutive Gender Practice" }
     ]
   }

6. Game displays response with links
7. Backend logs the interaction for analytics
```

## Development Milestones

| Milestone | Components |
|-----------|------------|
| **0** | Documentation, Git setup, schemas, architecture decisions |
| **1** | Godot project, main menu, town exploration, dialogue system |
| **2** | 2–3 mini-games, basic curriculum schema, learning events |
| **3–4** | Complete curriculum database, full story missions |
| **5** | FastAPI backend, Ask John RAG system, database |
| **6** | Analytics pipeline, dbt models, dashboards |
| **7** | Speech recognition integration |
| **8** | Testing, CI/CD, production deployment |

## Deployment Architecture

### Development
- Godot running locally (`godot /path/to/project`)
- FastAPI local dev server (`uvicorn main:app --reload`)
- PostgreSQL local instance (Docker)
- Vector DB local instance (Docker)

### Production (Future)
- Godot HTML5 export → CDN (static hosting)
- FastAPI → Cloud container (AWS, Vercel, Railway, etc.)
- PostgreSQL → Managed database service
- Qdrant → Vector DB service
- CI/CD → GitHub Actions
- Monitoring → Application Performance Monitoring (APM) tool

---

**Next Document:** See [DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md) for implementation timeline.
