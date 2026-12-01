# Wortopia 🎮🇩🇪

**Don't just learn German. Live it.**

Wortopia is a 3D cartoon life-simulation adventure RPG that teaches German language (CEFR A1–A2 levels) through immersive gameplay inspired by Animal Crossing: New Horizons, Disney Dreamlight Valley, and The Sims 4.

## 🎯 Vision

Learn German naturally by living in a beautiful 3D German town. Explore stylized architecture, meet expressive cartoon characters, complete quests, play mini-games, and gradually master beginner German vocabulary and grammar—all while having fun.

- **Learning Focus:** German CEFR A1 and A2 (absolute beginner to elementary)
- **Game Type:** 3D cartoon life simulation with educational gameplay
- **Platform:** Browser-first, desktop-compatible
- **Status:** Milestone 1 - 3D Migration (In Development)
- **License:** MIT (see LICENSE file)
- **Play Online:** https://arjunselvakumar93.github.io/Wortopia/ (Coming soon)

## 🎮 Milestone 1: First Playable Game (Current)

**Status:** In Development

### Implemented Features
- ✅ Main menu (New Game, Continue, Settings, Quit)
- ✅ Mood-based learning selection (Hören, Lesen, Schreiben, Abenteuer, Überraschung)
- ✅ Session duration options (5, 15, 30 min, unlimited)
- ✅ Explorable town with multiple locations
- ✅ Leo character controller with 4-directional movement
- ✅ NPC interaction system (Monica, Angel, Joseph)
- ✅ Dialogue system with character names and portraits
- ✅ Mission tracking system
- ✅ Inventory management
- ✅ Virtual currency (€100 starting balance)
- ✅ XP and reward system
- ✅ Automatic save/load
- ✅ Responsive UI
- ✅ Keyboard controls (Arrow Keys / WASD, E to interact, I for inventory, P to pause)

### Game Controls

| Key | Action |
|-----|--------|
| **Arrow Keys / WASD** | Move Leo |
| **E / Space** | Interact with NPCs |
| **I / Tab** | Open inventory |
| **P** | Pause game |
| **Esc** | Return to main menu |

### Opening Sequence

The first playable mission introduces Leo to Wortopia:

1. **Arrive in Town** - Leo steps off the train into Wortopia
2. **Meet Monica** - Your landlord shows you to your apartment
3. **Receive Keys** - Get your first key item and €100 starting money
4. **Meet Angel** - Your friendly neighbor Angel welcomes you to town
5. **First Dialogue** - Learn basic German greetings (Hallo, Guten Tag, etc.)
6. **Explore Locations** - Visit the bakery, supermarket, and other areas
7. **Meet Joseph** - The baker teaches you about German bread culture
8. **Complete First Mission** - Earn XP and coins for your first interactions

### Locations (Milestone 1)

| Location | NPCs | Activities |
|----------|------|-----------|
| Apartment | Monica | Home base, save point |
| Town Center | Angel | Hub, information source |
| Bakery | Joseph | First dialogue, food vocabulary |
| Supermarket | (future) | Shopping mechanics |
| Railway Station | (future) | Travel system |
| Park | (future) | Relaxation, character encounters |

## 📋 Features (Planned - Future Milestones)

### Learning Modes
- **Hören** — Listening activities
- **Lesen** — Reading activities  
- **Schreiben** — Writing activities
- **Sprechen** — Speaking (future)
- **Abenteuer** — Main storyline
- **Überraschung** — AI-recommended activities

### Gameplay
- Explore an open town with 15+ locations
- Interact with 15 unique characters
- Complete 20 story missions across 2 seasons
- Play 15+ educational mini-games
- Customize apartment and character
- Track XP, coins, and achievements
- Spaced revision system

### AI & Analytics
- **Ask John** — Context-aware AI German tutor (RAG-powered)
- **Mein Fehlerbuch** — Personal mistake notebook with AI explanations
- **Adaptive Learning** — Personalized difficulty and recommendations
- **Analytics** — Learning dashboards and performance tracking

## 🎮 Characters

| ID | Name | Role |
|---|---|---|
| C01 | Leo | Protagonist |
| C02 | Angel | Neighbour |
| C03 | Joseph | Baker |
| C04 | Regina | Supermarket owner |
| C05 | John Durairaj | German teacher / AI tutor |
| C06 | MSD | Train conductor |
| C07 | Angel | Doctor |
| C08 | Raayan | Chef |
| C09 | Monica | Landlord |
| C10 | David | Postman |
| C11 | Elisa | Best friend |
| C12 | Victor | Best friend |
| C13 | Micheal | Mayor |
| C14 | Alex | Police officer |
| C15 | Tiger | Pet cat |

## 🛠️ Tech Stack

**Game:** Godot 4, GDScript, 2D pixel-art  
**Backend:** FastAPI, Python, PostgreSQL  
**AI:** LangChain, LangGraph, Hugging Face  
**ML:** Scikit-learn, XGBoost, PyTorch  
**Data:** dbt, Pandas, Power BI  
**Infra:** Docker, GitHub Actions, Git

## 🚀 Getting Started

### Prerequisites
- Godot 4.x
- Python 3.11+
- Git

### Play Online

The game is deployed to GitHub Pages and playable in your browser:
**https://arjunselvakumar93.github.io/Wortopia/**

### Local Development Setup

#### Prerequisites
- Godot 4.3 or later (download from https://godotengine.org)
- Git

#### Setup

```bash
git clone https://github.com/arjunselvakumar93/Wortopia.git
cd Wortopia
```

**Opening in Godot:**
1. Launch Godot 4.3
2. Click "Open"
3. Navigate to `Wortopia/game/project.godot`
4. Click "Open"

**Running the Game:**
1. Press **F5** in Godot to run
2. Use arrow keys to move Leo
3. Press **E** to talk to NPCs

**Detailed Setup Instructions:**
See `game/GODOT_SETUP.md` for step-by-step scene creation and configuration.

## 📚 Documentation

### Project Documentation
- [Project Vision](docs/PROJECT_VISION.md) — High-level vision and philosophy
- [Game Design](docs/GAME_DESIGN.md) — Game mechanics, locations, and story
- [Characters](docs/CHARACTERS.md) — 15 character profiles with learning integration
- [Architecture](docs/ARCHITECTURE.md) — System design and technical architecture
- [Development Roadmap](docs/DEVELOPMENT_ROADMAP.md) — Timeline and future milestones
- [Technical Decisions](docs/DECISIONS.md) — Why each technology was chosen

### Development Documentation
- [Godot Setup Guide](game/GODOT_SETUP.md) — How to set up and run the game locally
- [Contributing Guide](CONTRIBUTING.md) — How to contribute to the project

## 🎓 Curriculum

The game covers official Goethe-Institut A1 and A2 learning objectives:
- Listening, reading, writing, speaking
- 1500+ vocabulary items
- 50+ grammar topics
- Exam-style practice activities

See [docs/CURRICULUM.md](docs/CURRICULUM.md) for detailed coverage.

## 🤝 Contributing

Contributions are welcome! This is an open-source educational project.

- **Report Issues** — File bugs or suggest features on GitHub
- **Submit Changes** — Create a feature branch and pull request
- **Code Style** — Follow GDScript conventions in existing code
- **Testing** — Test your changes locally in Godot before submitting
- **Documentation** — Update docs when adding features
- **Commits** — Use clear, descriptive commit messages

See [Contributing Guide](CONTRIBUTING.md) for detailed instructions.

## 📄 License

MIT License — see [LICENSE](LICENSE) file

## 🙏 Acknowledgments

- Inspiration: Stardew Valley, Animal Crossing, Duolingo
- Curriculum: Goethe-Institut official resources
- Community: Open-source language learning advocates

---

## 📊 Development Status

| Milestone | Status | Focus |
|-----------|--------|-------|
| **0** | ✅ Complete | Foundation & Architecture |
| **1** | 🔧 In Progress | First Playable Game |
| **2** | ⏳ Planned | A1 Content Vertical |
| **3-4** | ⏳ Planned | Complete A1 & A2 |
| **5** | ⏳ Planned | Backend & AI Tutoring |
| **6** | ⏳ Planned | Analytics & ML |
| **7** | ⏳ Planned | Speaking System |
| **8** | ⏳ Planned | Production Release |

**Last Updated:** 2026-12-01  
**Current Status:** Milestone 1 - First Playable Game
