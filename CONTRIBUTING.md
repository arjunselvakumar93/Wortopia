# Contributing to Wortopia

Thank you for your interest in contributing to Wortopia! This is an open-source educational project, and contributions are welcome.

## Code of Conduct

- Be respectful and welcoming to all contributors
- Focus on the code, not the person
- Assume good intentions
- Report harassment to the project maintainers

## Getting Started

### Local Setup

1. **Fork the repository** on GitHub
2. **Clone your fork:**
   ```bash
   git clone https://github.com/YOUR_USERNAME/Wortopia.git
   cd Wortopia
   ```
3. **Create a feature branch:**
   ```bash
   git checkout -b feature/your-feature-name
   ```
4. **Follow the development setup** in `game/GODOT_SETUP.md`

### Development Workflow

1. **Make your changes** in a focused feature branch
2. **Test thoroughly** using Godot (F5 to run)
3. **Commit with clear messages:**
   ```bash
   git commit -m "feature: add new feature description"
   ```
4. **Push to your fork:**
   ```bash
   git push origin feature/your-feature-name
   ```
5. **Create a Pull Request** on GitHub with a clear description

## Code Standards

### GDScript

- Use **snake_case** for functions and variables
- Use **PascalCase** for classes
- Attach type hints to function parameters and return types
- Write comments only for the **why**, not the **what**
- Keep functions focused and reasonably short

**Example:**
```gdscript
func calculate_learning_progress(objective_id: String) -> float:
	var completed = GameManager.instance.completed_missions.has(objective_id)
	return 100.0 if completed else 0.0
```

### Python (Future - Backend)

- Follow **PEP 8** style guide
- Use **type hints** for all functions
- Use **Pydantic** for data validation
- Write tests with **pytest**

## Commit Message Guidelines

- Start with a **type**: `feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `ci:`
- Keep the subject line **under 50 characters**
- Use the **imperative mood** ("add feature" not "added feature")
- Include a **detailed body** if the change is complex
- Reference **related issues** (#123)

**Examples:**
```
feat: add NPC dialogue branching system

fix: resolve dialogue text overflow in game world

docs: update gameplay instructions in README

test: add save/load system unit tests
```

## What to Contribute

### Good First Issues

- **Bug fixes** — Help fix reported issues
- **Documentation** — Improve existing docs, clarify instructions
- **Translations** — Translate docs to other languages
- **Code cleanup** — Refactor duplicate code, improve efficiency
- **Testing** — Write tests for untested systems

### Major Features

- **New mini-games** — Implement new educational games
- **New characters** — Add characters with full dialogue trees
- **New missions** — Design and implement story missions
- **Backend systems** — Contribute to the FastAPI backend

For major features:
1. **Open an issue first** to discuss the feature
2. **Get feedback** from maintainers
3. **Wait for approval** before starting implementation
4. **Keep changes focused** (don't redesign the entire system)

## Review Process

Your pull request will be reviewed by:

1. **Automated checks** — Code style, tests
2. **Manual review** — Functionality, design, documentation
3. **Testing** — The maintainer will test locally in Godot
4. **Feedback** — Suggestions or requests for changes

If requested to make changes:
- Push new commits to the same branch
- Do **not** force-push (unless specifically asked)
- Respond to comments with updates or questions

## Testing

### Before Submitting

1. **Run the game** in Godot (F5)
2. **Test your feature** thoroughly
3. **Check for console errors** (F7 in Godot debug)
4. **Test on multiple screen sizes** if UI-related
5. **Verify save/load works** if data-related

### Writing Tests

For GDScript:
- Use GUT (Godot Unit Testing) framework
- Place tests in `game/tests/`
- Run with: `godot --script res://addons/gut/gut_cmdline.gd`

## Documentation

When adding features, update relevant docs:

- **New game mechanic?** → Update `docs/GAME_DESIGN.md`
- **New system?** → Update `docs/ARCHITECTURE.md`
- **Changed workflow?** → Update `game/GODOT_SETUP.md`
- **New files?** → Update file structure in `README.md`

## Legal

- **By contributing**, you agree your code is licensed under MIT
- **Respect third-party licenses** (mention any new dependencies)
- **Don't include proprietary content** (copyrighted characters, dialogue, etc.)

## Questions?

- **How do I...?** → Ask in a GitHub Discussion
- **Found a bug?** → Open a GitHub Issue
- **Need help?** → Comment on the relevant issue or PR

---

**Thank you for contributing to Wortopia! 🎮🇩🇪**
