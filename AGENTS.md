## Summary
This is a **Gamification Engine** for the **GoKollab Flutter app**.  
It rewards users with XP (experience points) for completing in-app activities such as liking posts, leaving comments, completing lessons, and more.

---

## Architecture

The project follows **Clean Architecture** with a strict separation of layers:

```
lib/
├── core/               # Shared utilities, constants, base classes
├── di/                 # Dependency injection setup
├── config/             # App-wide configuration
├── resources/          # Assets, themes, strings
└── feature/
    └── gamification/
        ├── domain/
        │   ├── repositories/       # Abstract repository contracts
        │   ├── use_cases/          # Business logic use cases
        │   └── gamification_rules.dart  # XP rule engine (see below)
        ├── data/
        │   ├── models/             # Data models (PostModel, CommentModel)
        │   ├── repositories/       # Concrete repository implementations
        │   └── data_sources/
        │       ├── local/          # SQLite data sources (sqflite)
        │       └── remote/         # Remote API data sources
        └── presentation/
            ├── bloc/               # Bloc state management
            ├── widgets/            # Reusable UI components
            └── pages/              # Screen-level UI
```

---

## Key Concepts

### XP Rules (`domain/gamification_rules.dart`)
- `XpRules` is an **abstract base class** with `taskName` and `xpReward` fields.
- Concrete classes extend `XpRules` to define individual rules:
  - `LessonLearnt` → 100 XP
  - `DailyLogin` → 20 XP
  - `QuizCompleted` → 50 XP
  - `ProfileCompleted` → 200 XP
  - `StreakMilestone` → 500 XP
  - `PostLikeCompleted` → 500 XP (`task_name: 'post_liked'`)
  - `PostCommented` → 500 XP (`task_name: 'post_commented'`)
- `GamificationRuleEngine` holds a static list of all rules and exposes `getXpForTask(String taskName)` to look up XP by task name.
- To add a new rule: **create a new class extending `XpRules`** and register it in `GamificationRuleEngine._availableRules`.

### XP Deduplication
- XP is awarded **only once per task per source entity** (e.g. per post).
- Enforced at two levels:
  1. **App level**: `XpTrackingRepository.hasEarnedXp(taskName, sourceId)` is checked before awarding.
  2. **DB level**: `xp_earned` table has a `UNIQUE(task_name, source_id)` constraint + `ConflictAlgorithm.ignore`.

---

## Local Databases (SQLite via sqflite)

### `gamification.db` — Post & Comment Storage
Managed by `GamificationLocalDataSourceImpl` (`data_sources/local/gamification_local_data_source.dart`).

| Table      | Columns                                       |
|------------|-----------------------------------------------|
| `posts`    | `id`, `image_url`, `likes_count`, `is_liked`  |
| `comments` | `id`, `post_id` (FK), `text`                  |

### `xp_tracking.db` — XP Event Ledger
Managed by `XpLocalDataSourceImpl` (`data_sources/local/xp_local_data_source.dart`).

| Table       | Columns                                                         |
|-------------|-----------------------------------------------------------------|
| `xp_earned` | `id`, `task_name`, `source_id`, `xp_reward`, `earned_at`, `UNIQUE(task_name, source_id)` |

---

## Data Flow (Example: User likes a post)

```
UI (LessonScreen)
  └─▶ PostBloc dispatches ToggleLikeEvent
        ├─▶ GamificationRepositoryImpl.likedPost() → saves updated post to gamification.db
        └─▶ XpTrackingRepository.hasEarnedXp('post_liked', postId)
              ├─ Already earned → skip (print log)
              └─ Not earned → GamificationRuleEngine.getXpForTask('post_liked')
                               └─▶ XpTrackingImpl.updateXp(PostLikeCompleted(), postId)
                                     └─▶ XpLocalDataSourceImpl inserts into xp_earned
```

---

## Implemented Files

| File | Purpose |
|------|---------|
| `domain/gamification_rules.dart` | `XpRules` abstract class + all concrete rules + `GamificationRuleEngine` |
| `domain/repositories/gamification_repository.dart` | Abstract contract for post interactions |
| `data/models/post_model.dart` | `PostModel` and `CommentModel` with `toMap`/`fromMap` |
| `data/repositories/gamification_repository_impl.dart` | Saves posts/comments to local DB |
| `data/repositories/xp_tracking_impl.dart` | `XpTrackingRepository` + `XpTrackingImpl` |
| `data/data_sources/local/gamification_local_data_source.dart` | SQLite for posts and comments |
| `data/data_sources/local/xp_local_data_source.dart` | SQLite for XP ledger with deduplication |
| `presentation/bloc/post_bloc.dart` | Handles like/comment events; triggers XP awards |
| `presentation/bloc/post_event.dart` | `LoadPostEvent`, `ToggleLikeEvent`, `AddCommentEvent` |
| `presentation/bloc/post_state.dart` | `PostInitial`, `PostLoaded` |
| `presentation/bloc/gamification_state.dart` | `GamificationInitial`, `GamificationLoaded` (WIP) |
| `presentation/pages/lesson_screen.dart` | Post UI with image, like button, comments, comment input |

---

## Dependencies (pubspec.yaml)
- `flutter_bloc: ^8.1.3` — Bloc state management
- `equatable: ^2.0.5` — Value equality
- `sqflite: ^2.3.0` — Local SQLite database
- `path: ^1.8.3` — File path utilities

---

## Conventions
- All state management **must use Bloc** (no `setState`, `ChangeNotifier`, or `Riverpod`).
- New XP rules: extend `XpRules` and add to `GamificationRuleEngine._availableRules`.
- New DB tables: version-bump the database and add an `onUpgrade` migration.
- Repository implementations live in `data/repositories/`, abstract contracts in `domain/repositories/`.
