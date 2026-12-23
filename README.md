# QuizVerse: Brain Challenge

An offline quiz and trivia game for Android, built with Flutter and Dart (Material 3).

- **26 categories:** the 20 core subjects plus Capitals & Flags, Food & Cuisine, Mythology, Human Body & Health, Inventions & Discoveries and Famous Landmarks.
- **18,720 offline questions:** 720 per category: 300 multiple choice, 300 Word Guess puzzles and 120 true/false, split evenly across Easy, Medium and Hard. Files: `lib/data/questions/` (original 72 each), `lib/data/questions_more/` (228 more each), `lib/data/questions_words/` (240 extra word puzzles each) and `lib/data/questions_mcq/` (180 extra multiple choice each).
- Every game mode reads from the same category repository and question repository.

## Features

| Mode | What it does |
|---|---|
| Play by Category | Pick a category, then a game type (Quiz, True/False or Word Guess), a difficulty and 10, 20 or 30 questions. Progress, stars and best scores are saved for each category. |
| Word Guess | Pick one category, several, or all. You get a clue and fill in the missing letters from a letter pool. Submit, Hint (costs 10 coins, reveals a letter) and Skip (costs 10 coins) are available. |
| True or False | Pick one category, several, or all. Each statement is timed, and an explanation follows every answer. |
| Daily Challenge | 10 questions from 10 categories, the same set for the whole day. The 200-coin reward can be claimed once a day. It tracks a streak and counts down to the next challenge. |
| Mixed Categories | Pick several or all categories and get random multiple-choice questions from them. |
| Spin & Win | An animated wheel with 3 free spins a day. |
| Battle Mode | Two players take turns on one phone and answer the same questions. Answers stay hidden until both have played. A winner screen ends the battle. Online play is not built; `BattleTransport` is where it would plug in. |
| Statistics | Opened from the chart icon in the home header. Games completed, win rate, accuracy, streaks, then win % and accuracy by game mode, by difficulty and by category (with best score per difficulty). A game is a win at 50% correct or more. |
| Coins | Earned from the daily login reward (with a streak bonus), the Daily Challenge reward and rewarded ads (+10). Correct answers and finished games give no coins. Spent on hints and lifelines (50:50, +15s, Skip). The balance cannot go below zero. Every change is logged in the coin history. |
| Profile | Name, avatar, level, stats and 9 achievements. |
| Settings | Opened from the gear icon in the home header. Sound, vibration, theme (light, dark or system), language list (English for now), privacy policy, about screen and Reset Progress. |

All data is stored on the device with `shared_preferences`. The app needs no internet connection.

## Project structure

```
lib/
  main.dart, app.dart
  core/        theme/ constants/ utils/
  models/      question, category, player, coin, game_mode
  data/        categories_data.dart, questions_data.dart, questions/<category>.dart
  repositories/ category_repository.dart, question_repository.dart
  services/    storage, coin, settings, player, daily_challenge, spin
  screens/     splash, home, categories, select, quiz, word_guess, true_false,
               daily_challenge, mixed, spin_win, battle, statistics, settings,
               results, profile
  widgets/     category_card, coin_widget, quiz_progress_widget, primary_button, common
test/game_logic_test.dart
```

### Adding questions or a category
1. Add seeds to `lib/data/questions/<category>.dart` using `QuestionSeed.mcq`, `.tf` or `.word`. For `.mcq`, the correct answer always goes first; the app shuffles the options.
2. For a new category, add a `QuizCategory` to `categories_data.dart` and its list to `questions_data.dart`.
3. Run `flutter test`. The tests check that every category has every question type at every difficulty, and that every question is well formed.

## Project folder name

Keep `:` out of the project folder name. On Linux, Java treats `:` as a classpath separator, so Gradle fails with
`Could not find or load main class org.gradle.wrapper.GradleWrapperMain`. The current name, `QuizVerse_ Brain_Challenge`, builds fine.

## Build & run

```bash
flutter pub get
flutter analyze
flutter test
flutter run                       # debug on a connected phone
flutter build apk --release       # build/app/outputs/flutter-apk/app-release.apk
flutter build apk --release --split-per-abi   # smaller APKs, one per ABI
flutter build appbundle --release # .aab for Google Play
```

### Release signing
1. Create an upload key:
   ```bash
   keytool -genkey -v -keystore android/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Copy `android/key.properties.example` to `android/key.properties` and fill it in. `.gitignore` already excludes this file.
3. `flutter build appbundle --release`. Release builds use R8 minify and resource shrinking.

Without `key.properties`, release builds are signed with the debug key so they still install for local testing. Those builds cannot be uploaded to Play.

- **Application ID:** `com.karavyasolutions.quizverse`
- **minSdk:** 24

## Testing checklist

- `flutter test` covers:
  - question bank integrity
  - question picking at 30 questions and across several categories
  - the daily set always being the same for a given day
  - the coin balance never going negative
  - the daily login reward granted only once per day
  - the daily spin limit
- **Manual checks:**
  - **Word Guess and True/False:** select one category, several, then Select All, and play each at Easy, Medium and Hard.
  - **Coins persist:** finish a quiz, note the balance, force-stop the app, reopen it, and the balance is the same.
  - **Daily Challenge:** complete it. The reward is granted once, the home card shows "Completed" with a countdown, and starting it again is blocked.
  - **Spin & Win:** after 3 spins the button is disabled and shows the time until the next spin.
  - **Battle Mode:** finish a battle. Statistics then shows one more battle played.
  - **Offline:** turn on airplane mode. Every mode still works.
  - **Reset Progress:** confirm the dialog. Coins return to 100 and stats are cleared.
