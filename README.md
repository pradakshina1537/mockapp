# Mindora

**Mindora** is an offline-first cultural and historical heritage learning app built with **Flutter** (supporting **Android** and **Web**) using **Material 3** Light (Parchment) and Dark (Charcoal) themes accented with Terracotta, Deep Slate, Antique Gold, and `HeritageFeedback` semantic colors.

---

## App Features

### 1. Branding & Adaptive Material 3 Theme
- **Material 3 Light & Dark Themes** (`AppTheme`, `AppColors`, `HeritageFeedback`): Custom Parchment light surfaces and Charcoal dark surfaces paired with Terracotta, Deep Slate, Antique Gold, and color-coded semantic feedback states (`success`, `warning`, `info`, `error`).
- **Reusable Heritage Branding** (`HeritageLogo`): Custom-painted classical arch & gilded crest emblem with compact header (`HeritageLogo.header`) and vertical login (`HeritageLogo.login`) lockups.
- **Persisted Preferences**: Theme mode (`System`, `Light`, `Dark`) and timed quiz durations persist across sessions via `SharedPreferences`.

### 2. Profiles, PIN Security & Guest Mode
- **Multi-Profile Support** (`LearnerProfile`): Create local learner accounts with **6 `HeritageAvatar` choices** and an **optional 4-digit numeric PIN**.
- **Guest Explorer Mode**: Jump straight into studying and quizzing without registration or PIN setup.

### 3. Curated Heritage Knowledge Base
- **10 Global Heritage Domains**, **40 Curated Topics**, and **80 Structured Learning Facts** (`heritage_topics_data.dart`): Every fact includes a core `factText`, real-world `example`, and `historicalContext`.
- **Explore Screen** (`ExploreScreen`):
  - Live search across topic titles, facts, examples, tags, and historical eras.
  - Region category filter chips across all 10 heritage domains.
  - Deterministic **Daily Spotlight** card rotating topics across regions by calendar date.
  - **Saved count pill** and one-tap **Flashcard Deck launcher**.
- **Topic Detail Screen** (`TopicDetailScreen`): Renders `FactExampleTile` cards, bookmark toggle, studied-topic completion marking, flashcard launch, and topic quiz access.

### 4. Spaced-Repetition Flashcards
- **Flashcards Screen** (`FlashcardsScreen`):
  - Flippable study cards revealing `Example` and `Historical Context` on tap.
  - **"Got It"** and **"Review Again"** spaced-repetition queue controls.
  - Live mastery progress bar and **`+15 Bonus XP`** awarded on deck completion.

### 5. Offline Quiz Engine & Analytics
- **84 Offline Quiz Questions** (`quiz_questions_data.dart`): 42 Multiple Choice and 42 True/False questions evenly split across Easy (28), Medium (28), and Hard (28) tiers with educational explanations.
- **Quiz Setup** (`QuizSetupScreen`): Choose category or Mixed, **Practice / Timed / Mistake Review** mode, difficulty level, timer duration, and a user-resizable question count.
- **Quiz Runner** (`QuizRunnerScreen`): Progress bar, live answer-streak badge, optional countdown timer, **Fact Clues** toggle, and immediate color-coded **`FeedbackBanner`** (`correct`, `incorrect`, `timedOut`).
- **Quiz Results** (`QuizResultsScreen`): Final score, accuracy %, detailed XP breakdown, duration, personal-best comparison, expandable answer review, and **Retry Missed Questions**.
- **Scoreboard & Progress Analytics** (`ScoreboardScreen`, `ProgressTab`, `ScoreTrendChart`, `CategoryMasteryCard`):
  - Learner XP & rank progression (`Novice Chronicler` → `Grand Historian`) and 10 unlockable `HeritageBadge` milestones.
  - Sortable offline leaderboard (XP, Accuracy, Quizzes) merging local learners with benchmark scholars.
  - Top runs history, improvement delta indicator, custom-painted accuracy trend chart, and per-domain mastery cards.

---

## Technical Flow

```text
main.dart
  └─ ProgressStorageService.create() (SharedPreferences)
       └─ AppState.hydrate() (profiles, activeUserId, theme, timers, progress, spotlights, badges)
            └─ MockApp (MaterialApp + AppTheme light/dark)
                 ├─ Signed out ─▶ LoginScreen (register, 6 avatars, optional 4-digit PIN, guest mode)
                 └─ Signed in  ─▶ HomeShell (5-tab NavigationBar + IndexedStack)
                                    ├─ 0: ExploreScreen ─▶ TopicDetailScreen / FlashcardsScreen (+15 XP)
                                    ├─ 1: QuizSetupScreen ─▶ QuizRunnerScreen ─▶ QuizResultsScreen
                                    ├─ 2: ScoreboardScreen (rank card, sortable board, top runs, badges)
                                    ├─ 3: ProgressTab (ScoreTrendChart + CategoryMasteryCard list)
                                    └─ 4: SavedTab (bookmarked topics & saved flashcard deck)
```

1. **Data & Domain Layer** (`lib/models/`, `lib/data/`): Immutable `@immutable` models (`HeritageTopic`, `LearningFact`, `QuizQuestion`, `QuizAttempt`, `LearnerProfile`, `Scoreboard`, `ScoreboardEntry`, `HeritageBadge`, `LearningStreak`, `CategoryMastery`) with JSON serialization.
2. **Service Layer** (`lib/services/`):
   - `ProgressStorageService` persists all user-scoped progress, mistake bank IDs, XP, streaks, theme, and timer settings in `SharedPreferences`.
   - `QuizEngine` handles pool filtering (category, difficulty, type, mistake bank), scoring, streaks, duration formatting, and XP reward calculations.
3. **State Management** (`lib/state/app_state.dart`): `AppState` (`ChangeNotifier`) coordinates hydration, authentication, topic filtering, daily spotlights, rank/badge calculation, category mastery, improvement delta, and benchmark leaderboard sorting.

---

## End Users

- **Students & Lifelong Learners**: Anyone building foundational literacy in global architecture, science, art, and maritime history through structured facts and spaced-repetition flashcards without needing an internet connection.
- **Classroom & Shared-Device Learners**: Teachers and families using local multi-profile switching, optional 4-digit PINs, and Guest Explorer mode on shared tablets or web browsers.
- **Quiz & Trivia Enthusiasts**: Self-testers tracking personal accuracy trends, domain mastery percentages, daily streaks, and rank progression against offline benchmark scholars.

---

## Verification

Run static analysis and the full automated test suite:

```bash
flutter analyze
flutter test
```
