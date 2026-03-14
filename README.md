# Rankt 🏆

A Flutter app that generates AI-powered rankings on any topic. Ask for the top 10 books on entrepreneurship, the best sci-fi movies from the 90s, or anything else — Rankt builds a rich, visual ranked list with images, ratings, descriptions, and category-specific metadata.

## 🛠️ Tools & Workflow

| Tool | Role |
|------|------|
| **Figma** | Designed screen layouts and component system |
| **Screendesigns** | Generated initial mockups from app description, refined in Figma |
| **Android Studio** | Primary IDE for Flutter development, debugging, and device testing |
| **Claude Code** | Coding partner — used for implementation, brainstorming architecture trade-offs, and rubber-ducking decisions |

## ✨ Features

- **Prompt Builder** — Guided query creation: pick a category, count, and criteria
- **Free-form Input** — Or just type anything
- **Smart Image Resolver** — Fetches real cover art per category (Open Library, iTunes, TMDB, RAWG, Unsplash)
- **History** — Browse and revisit past rankings with swipe-to-delete and undo
- **Item Detail** — Tap any item for full info, metadata pills, full-screen image viewer, and Google search
- **Share** — Export rankings as 1080x1920 story card images, share natively or save to gallery

## 📲 Demo

https://github.com/user-attachments/assets/8a11cece-ea56-4146-a2a5-ca6755764cd0


## 🚀 Setup

### Prerequisites

- Flutter SDK `>=3.9.0`
- Xcode 16+ (iOS) / Android Studio (Android)
- CocoaPods (iOS)
- API keys: OpenAI (required), TMDB, RAWG, Unsplash (optional — for category images)

### API Keys

1. Copy the example env file: `cp .env.example .env`
2. Add your keys in `.env`:
```
OPENAI_API_KEY=sk-your-key-here
TMDB_API_KEY=your-tmdb-key
RAWG_API_KEY=your-rawg-key
UNSPLASH_ACCESS_KEY=your-unsplash-key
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
| `cached_network_image` | Image loading + caching |
| `url_launcher` | External links (Search on Google) |
| `share_plus` | Native share sheet (image + text) |
| `gal` | Save images to device gallery |
| `path_provider` | Temporary directory for share image files |

## 🏗️ Architecture

**MVVM with [Lazx](https://github.com/borombo-git/lazx)**, feature-based folder structure. Three layers:

- **LazxManager** — Global singletons for shared business logic (history persistence). Registered in `LazxApp`, live for the entire app lifecycle.
- **LazxViewModel** — Per-screen logic tied to the view lifecycle. Holds reactive `LazxData` with built-in state tracking (Initial / Loading / Success / Error). Uses `LazxExecutor` for async task management.
- **LazxView** — Base screen widget that auto-creates and disposes the ViewModel. UI reacts to data changes via `LazxBuilder` and `LazxStateBuilder`.

```
lib/
├── main.dart              # Entry point
├── app.dart               # LazxApp — registers managers, theme, routes
├── features/
│   ├── home/              # Query screen — prompt builder + free-form input
│   ├── ranking/           # Result screen — ranked list, item detail, share sheet
│   └── history/           # History bottom sheet — browse & revisit past rankings
├── shared/
│   ├── models/            # Ranking, RankItem, RankCategory (Hive adapters)
│   ├── services/          # OpenAI service, ImageResolver (category-based)
│   ├── managers/          # HistoryManager (Hive CRUD)
│   ├── theme/             # AppColors, AppTypography, AppSpacing, AppRadius, AppShadows
│   ├── widgets/           # Reusable: toasts, slide-in animation, styled dropdown
│   └── utils/             # Logger (emoji tags), DateFormatter
└── routes/                # Named route definitions
```

### 💡 Why this structure

Lazx is a custom MVVM state management library I built for Flutter. It provides reactive data containers with built-in state tracking and widget builders for UI binding — designed to naturally separate global business logic from screen-specific state.

Feature-based folders keep related files close. When working on the ranking screen, everything I need is under `features/ranking/`. Shared concerns (models, services, theme) live in `shared/`.

## 📱 Screens

| Screen | Description |
|--------|-------------|
| **Home** | Prompt builder (category + count + criteria), free-form input, suggestion chips |
| **Ranking Result** | Ranked card list with staggered animations, progressive image loading, top-3 gold styling |
| **History** | Draggable bottom sheet, reactive list, swipe-to-delete with undo, clear all |
| **Item Detail** | Full item info in bottom sheet: image, metadata pills, description, Google search |
| **Share** | Full-screen sheet with 9:16 story card preview, share and download buttons |
| **Full-Screen Image** | Dark overlay viewer with Hero animation, tap to dismiss |

**Flow:** Home → (generate) → Ranking Result → (tap card) → Item Detail | (share) → Share Sheet

**History:** Home → (history icon) → History Sheet → (tap) → Ranking Result

## 🖼️ Image Resolver

Each ranking category routes to a specialized image API for rich visual results:

| Category | API | Notes |
|----------|-----|-------|
| Books | Open Library | Free, no key needed |
| Songs | iTunes Search | Free, no key needed, artwork upscaled to 600x600 |
| Movies | TMDB | Free API key |
| Games | RAWG | Free API key |
| Places | Unsplash | Free access key (50 req/hr) |
| Restaurants / General | — | Gradient + emoji fallback |

Images resolve progressively in parallel — the ranking appears immediately, cover art pops in as each API responds.

## 🎨 Design

- **Primary:** Electric Indigo `#6C5CE7`
- **Accent:** Gold `#FFC048` for top-3 rank styling
- **Font:** Montserrat (via Google Fonts)
- **Cards:** White with subtle shadow, rounded corners, gold left border for top 3
- **Toasts:** Overlay-based with slide-down + fade animation (error: red, success: green)

## 💭 Thought Process

The brief asks for a ranking app powered by OpenAI. The core flow is simple — input a question, get a ranked list — so the opportunity to stand out is in the UX and the depth of the implementation.

**Prompt Builder:** Most users won't write well-structured ranking queries on their own. A guided builder (category + count + criteria) ensures consistent, high-quality prompts while still offering a free-form fallback for power users. Better prompts = better rankings.

**Category-Aware Image Resolver:** OpenAI returns text, not images. Rather than showing a plain list, each ranking category routes to a specialized image API — Open Library for book covers, iTunes for album art, TMDB for movie posters. This turns a text response into a visually rich experience. The resolver is designed as a strategy pattern, so adding new category sources is straightforward.

**Structured JSON Output:** Using OpenAI's JSON mode with a strict schema means every response is parseable and typed. Each item comes with rank, name, description, rating, tags, and an image search query — giving the UI everything it needs to build rich, category-aware cards.
