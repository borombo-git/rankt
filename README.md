# Rankt 🏆

A Flutter app that generates AI-powered rankings on any topic. Ask for the top 10 books on entrepreneurship, the best sci-fi movies from the 90s, or anything else — Rankt builds a rich, visual ranked list with images, ratings, descriptions, and category-specific metadata.

- **Prompt Builder:** Guided query creation — pick a category, count, and criteria
- **Free-form Input:** Or just type anything
- **Smart Image Resolver:** Fetches real cover art and images based on the ranking category (Google Books, iTunes, TMDB)
- **History:** Browse and revisit past rankings

## 📲 Demo

_Coming soon_

## 🛠️ Tools & Workflow

| Tool | Role |
|------|------|
| **Figma** | Designed screen layouts and component system |
| **Screendesigns** | Generated initial mockups from app description, refined in Figma |
| **Android Studio** | Primary IDE for Flutter development, debugging, and device testing |
| **Claude Code** | Coding partner — used for implementation, brainstorming architecture trade-offs, and rubber-ducking decisions |

## 🚀 Setup

### Prerequisites

- Flutter SDK `>=3.9.0`
- Xcode 16+ (iOS) / Android Studio (Android)
- CocoaPods (iOS)
- An OpenAI API key

### API Key

1. Copy the example env file: `cp .env.example .env`
2. Add your OpenAI API key in `.env`:
```
OPENAI_API_KEY=sk-your-key-here
```

> **Note:** In production, API calls would go through a backend proxy to protect the key. Direct client calls are used here for simplicity and to keep the project self-contained.

### Run

```bash
flutter pub get
flutter run
```

### Other commands

```bash
flutter analyze     # Static analysis
dart format lib/    # Format code
flutter test        # Run tests
```

## 📦 Dependencies

| Package | Purpose |
|---------|---------|
| `lazx` | State management (custom MVVM library) |
| `google_fonts` | Montserrat typography |
| `flutter_dotenv` | Environment variables (.env) |
| `hive` / `hive_flutter` | Local storage for ranking history |
| `dart_openai` | OpenAI API — structured JSON ranking generation |
| `url_launcher` | External links (Search on Google) |

## 🏗️ Architecture

**MVVM with [Lazx](https://github.com/borombo-git/lazx)**, feature-based folder structure. Three layers:

- **LazxManager** — Global singletons for shared business logic (ranking generation, history persistence). Registered in `LazxApp`, live for the entire app lifecycle.
- **LazxViewModel** — Per-screen logic tied to the view lifecycle. Holds reactive `LazxData` with built-in state tracking (Initial → Loading → Success → Error). Uses `LazxExecutor` for async task management.
- **LazxView** — Base screen widget that auto-creates and disposes the ViewModel. UI reacts to data changes via `LazxBuilder` and `LazxStateBuilder`.

```
lib/
├── main.dart              # Entry point
├── app.dart               # LazxApp — registers managers, theme, routes
├── features/
│   ├── home/              # Query screen — prompt builder + free-form input
│   ├── ranking/           # Result screen — ranked list with cards + item detail sheet
│   └── history/           # History bottom sheet — browse & revisit past rankings
├── shared/
│   ├── models/            # Ranking, RankItem, RankCategory
│   ├── services/          # OpenAI, ImageResolver, Storage
│   ├── managers/          # Global managers (ranking, history)
│   ├── theme/             # Colors, typography, spacing
│   └── utils/             # Logger, helpers
└── routes/                # Named route definitions
```

### 💡 Why this structure

Lazx is a custom MVVM state management library I built for Flutter. It provides reactive data containers with built-in state tracking and widget builders for UI binding — designed to naturally separate global business logic from screen-specific state.

Feature-based folders keep related files close. When working on the ranking screen, everything I need is under `features/ranking/`. Shared concerns (models, services, theme) live in `shared/`.

## 🧠 Progress

1. **Project Setup** — Lazx architecture, theme system (Montserrat, custom color palette), routing, folder structure.
2. **Models** — `RankCategory` enum, `RankItem` and `Ranking` models with Hive adapters for local persistence.
3. **OpenAI Service** — Structured JSON generation with `gpt-4o-mini`, system prompt, response parsing, error handling.
4. **Home Screen** — Prompt builder (category + count + criteria dropdowns, generate button), free-form input, suggestion chips with haptic feedback, history button.
5. **Ranking Result Screen** — Ranked card list with staggered slide-in animations, top-3 gold styling, back + share top bar.
6. **History** — `HistoryManager` with Hive CRUD, draggable bottom sheet (reactive list, empty state, clear all with confirmation), relative date formatting.
7. **Item Detail Bottom Sheet** — Tap any rank card to see full details: large image placeholder with rank badge, title + category pill, metadata pills with contextual icons, full description ("THE RANKT TAKE"), "Search on Google" button via `url_launcher`.

## 💭 Thought Process

The brief asks for a ranking app powered by OpenAI. The core flow is simple — input a question, get a ranked list — so the opportunity to stand out is in the UX and the depth of the implementation.

**Prompt Builder:** Most users won't write well-structured ranking queries on their own. A guided builder (category + count + criteria) ensures consistent, high-quality prompts while still offering a free-form fallback for power users. Better prompts → better rankings.

**Category-Aware Image Resolver:** OpenAI returns text, not images. Rather than showing a plain list, each ranking category routes to a specialized image API — Google Books for book covers, iTunes for album art, TMDB for movie posters. This turns a text response into a visually rich experience. The resolver is designed as a strategy pattern, so adding new category sources is straightforward.

**Structured JSON Output:** Using OpenAI's JSON mode with a strict schema means every response is parseable and typed. Each item comes with rank, name, description, rating, tags, and an image search query — giving the UI everything it needs to build rich, category-aware cards.
