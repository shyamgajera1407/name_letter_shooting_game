Name Shooter --- Full Flutter Game Specification
Project type: Offline 2D arcade shooting game
Platform: Android first; Flutter-compatible platforms where
supported
Framework: Flutter + Flame
Local database: Hive CE
Game mode: Single-player, endless rounds with increasing difficulty
1. Game overview
   Name Shooter is a casual arcade game built around the letters in the
   player's name.

On the first launch, the player enters a display name. The game converts
the name into individual target letters. Letter targets and distracting
random letters move continuously around the play area. The player aims
with a draggable crosshair and fires. Correct letters earn points;
incorrect letters cost a life.

The game must work completely offline. Player profile, settings, high
scores, achievements and match history are stored locally using Hive CE.
No account, internet connection, Firebase project or backend is
required.
2. Core gameplay rules
1. On first launch, show the player registration screen.
2. Require a non-empty name after trimming whitespace. Support letters,
   spaces, apostrophes and hyphens. Normalize target letters to
   uppercase A--Z.
3. Save the display name locally. On later launches, go to the home
   screen. Provide an edit-name option in settings/profile.
4. Create the target sequence from the normalized name, ignoring spaces
   and punctuation. For example, SHYAM produces S, H, Y, A,
   M.
5. Spawn both required letters and decoy letters. Required letters are
   the letters in the player's name; decoys are letters not currently
   needed for the sequence.
6. Targets move continuously. They must not freeze while the player
   aims, fires or scores.
7. Each target has a visible lifetime randomly selected between 3 and 4
   seconds. After leaving/despawning, it becomes eligible to respawn
   after a randomized 4--5 second delay. Do not allow targets to
   overlap the HUD or fire controls.
8. In the default Name Order mode, the next required letter is
   highlighted in the HUD. Only that next letter counts as a correct
   shot. In Challenge mode, any remaining name letter can score;
   decoys are incorrect. Make the selected mode configurable, with
   Challenge as the default if desired.
9. Correct shot: remove the target, play hit effect and sound, award 10
   points, increment correct shots and advance the name progress.
10. Incorrect shot: remove the target, play a miss effect and sound,
    subtract one life, increment wrong shots. Do not allow score to
    become negative.
11. Start with 3 lives. The round ends when all required letters have
    been completed or lives reach zero, or when the round timer reaches
    zero if timed mode is enabled.
12. After completing the name, begin the next round with the same name,
    reset letter progress and increase difficulty. Show a short round
    transition.
13. Pause/resume must stop game simulation, target timers, spawn timers
    and game timer. Resume continues from the paused state.
14. When the round ends, persist the result and show score, accuracy,
    best score, round and correct/wrong shot totals.
15. Provide restart and return-to-home actions.
    Accuracy
    accuracy = correctShots / (correctShots + wrongShots) * 100

If no shots were fired, display 0%.
3. Controls
- Drag anywhere in the gameplay area to move the crosshair.
- Tap the fire button to shoot toward the crosshair.
- Also support tapping a target directly only if it does not conflict
  with the crosshair/fire control design.
- Add optional vibration/haptics setting.
- Use a visible crosshair, clear fire button and accessible hit
  targets.
- Prevent repeated firing faster than the configured fire cooldown.
4. Visual direction
   Use a polished, modern neon arcade style:
- Dark navy / deep charcoal background.
- Bright cyan, electric blue, violet and amber accents.
- High-contrast letter targets with rounded square or circular
  outlines.
- Large, readable uppercase letters.
- Animated target glow and subtle scale/pulse.
- Crosshair with smooth movement.
- Gun recoil, muzzle flash and bullet/tracer animation.
- Hit particles and target burst animation.
- Floating +10 score text on correct hits.
- Screen transitions and animated score changes.
- Avoid excessive visual effects that reduce readability or game
  performance.
  Use original/simple vector-drawn game elements initially. Do not require
  paid assets. If external assets are added, include their license and
  attribution in ASSETS.md.
5. Screens and navigation
   5.1 Registration screen
- App logo/title: NAME SHOOTER
- Name input with validation.
- Start button.
- Save profile in Hive CE.
- On first launch only, show registration before home.
  5.2 Home screen
- Greeting using saved player name.
- Best score and total games.
- Play button.
- Game mode selector.
- History button.
- Achievements button.
- Settings button.
  5.3 Gameplay screen
  HUD: - Player name - Current score - Best score (optional) - Lives -
  Round number - Required name letters with completed/current/upcoming
  states - Pause button

Play area: - Moving letter targets and decoys - Crosshair - Gun/fire
control - Shot and hit effects
5.4 Pause overlay
- Resume
- Restart round
- Return to home
- Sound toggle shortcut
  5.5 Result screen
- Final score
- Best score
- Accuracy percentage
- Correct shots
- Wrong shots
- Round reached
- Play again
- Home
  5.6 History screen
- List recent games newest first
- Date/time
- Score
- Accuracy
- Round reached
- Correct and wrong shots
- Empty state when no games exist
  5.7 Settings screen
- Sound on/off
- Music on/off
- Vibration on/off
- Difficulty selection
- Game mode selection
- Edit player name
- Reset local game data with confirmation
6. Difficulty progression
   Use a balanced progression and keep values centralized in a difficulty
   configuration.

Suggested starting values:

Setting                        Easy     Normal       Hard
Initial target speed        70 px/s   100 px/s   135 px/s
Maximum target speed       130 px/s   190 px/s   250 px/s
Maximum active targets            3          4          5
Target visible time             4 s      3.5 s        3 s
Respawn delay                   5 s      4.5 s        4 s
Starting lives                    5          3          2

Increase target speed and decoy frequency after each completed round.
Clamp values to configured maximums. Never make targets impossible to
hit.
7. Technical stack and dependencies
   Use the latest mutually compatible stable package versions at
   implementation time. Do not blindly copy old pinned versions.

Required packages: - flutter - flame - flame_audio - hive_ce -
hive_ce_flutter - google_fonts (optional, for app UI typography)

Optional: - vibration or Flutter's built-in haptic feedback for
vibration. - flutter_lints for code quality.

Use Flame for the actual real-time game loop, components, collision
detection, effects and game lifecycle. Use normal Flutter widgets for
menus, forms, settings, history and result screens.
8. Suggested folder structure
   name_shooter/
   ├── assets/
   │   ├── audio/
   │   │   ├── shoot.wav
   │   │   ├── hit.wav
   │   │   ├── miss.wav
   │   │   └── game_over.wav
   │   └── images/
   │       └── (optional original game assets)
   ├── lib/
   │   ├── main.dart
   │   ├── app/
   │   │   ├── name_shooter_app.dart
   │   │   └── app_routes.dart
   │   ├── data/
   │   │   ├── hive_service.dart
   │   │   ├── boxes.dart
   │   │   └── models/
   │   │       ├── player_profile.dart
   │   │       ├── game_settings.dart
   │   │       └── game_result.dart
   │   ├── screens/
   │   │   ├── registration_screen.dart
   │   │   ├── home_screen.dart
   │   │   ├── game_screen.dart
   │   │   ├── result_screen.dart
   │   │   ├── history_screen.dart
   │   │   └── settings_screen.dart
   │   ├── game/
   │   │   ├── name_shooter_game.dart
   │   │   ├── game_config.dart
   │   │   ├── game_state.dart
   │   │   ├── components/
   │   │   │   ├── letter_target.dart
   │   │   │   ├── crosshair.dart
   │   │   │   ├── bullet.dart
   │   │   │   ├── muzzle_flash.dart
   │   │   │   └── floating_score.dart
   │   │   └── systems/
   │   │       ├── target_spawner.dart
   │   │       └── difficulty_manager.dart
   │   ├── services/
   │   │   ├── audio_service.dart
   │   │   └── game_session_service.dart
   │   └── widgets/
   │       ├── game_hud.dart
   │       ├── neon_button.dart
   │       └── letter_progress.dart
   ├── test/
   │   ├── name_normalizer_test.dart
   │   ├── score_calculator_test.dart
   │   └── game_session_test.dart
   └── pubspec.yaml
9. Hive CE data design
   Initialize Hive CE before runApp. Register adapters for typed models,
   or use simple maps for the first implementation. Prefer typed models and
   adapters for maintainability.

Suggested boxes:

Box                Purpose
playerBox        Player profile and display name
settingsBox      Sound, music, vibration, difficulty and mode
scoreBox         Best score and lifetime totals
historyBox       Recent game result records
achievementBox   Achievement unlock states

Suggested model fields:
PlayerProfile
- id
- displayName
- createdAt
- updatedAt
  GameSettings
- soundEnabled
- musicEnabled
- vibrationEnabled
- difficulty
- gameMode
  GameResult
- id
- playedAt
- score
- bestScoreAtThatTime
- accuracy
- correctShots
- wrongShots
- roundReached
- completedName
  Persistence requirements: - Save a new result when a game ends. - Update
  best score only when the new score is higher. - Keep a reasonable
  history limit, such as the latest 100 games. - Persist settings
  immediately when changed. - Handle missing, corrupt or older stored
  values safely. - Do not store transient animation state or every frame
  in Hive.
10. Game architecture and logic requirements
    Name normalization
    Create a pure function that: 1. Trims the input. 2. Converts to
    uppercase. 3. Extracts only A--Z characters for target generation. 4.
    Rejects names that contain no A--Z letters. 5. Applies a sensible
    maximum length (for example, 12 target letters). 6. Retains the original
    display name separately for the UI.
    Target component
    Each target should contain: - Character - Whether it is a required or
    decoy target - Position and velocity - Spawn time / remaining visible
    duration - Respawn eligibility time - Unique target ID

Targets should move using delta time, not fixed per-frame pixel
increments. Handle screen edges by bouncing or changing direction. Keep
movement smooth across different refresh rates and screen sizes.
Target spawning
- Use a controlled spawn manager.
- Avoid spawning directly on top of another target.
- Enforce the active-target cap.
- Randomize spawn positions and directions.
- Required letters should appear often enough to make progress
  possible.
- Decoy distribution should increase with difficulty.
- Ensure a target cannot be hit twice.
- Dispose/remove expired components cleanly.
  Shooting and hit detection
- A fire action creates a bullet/tracer from the weapon origin toward
  the crosshair.
- Use Flame collision detection or a consistent point/segment hit
  test.
- Determine the closest valid target along the shot path.
- A single shot can hit at most one target.
- Add a short fire cooldown.
- Register exactly one result per target hit.
- Correctness is evaluated against the current game mode and remaining
  name letters.
- Pause and game-over states must ignore firing input.
  Game lifecycle
  Use explicit states: - ready - playing - paused -
  roundTransition - gameOver

Ensure timers and spawning stop while paused. Dispose audio/game
components correctly when leaving the game screen. Avoid multiple game
loops or duplicate listeners after restarting.
11. Audio and animation requirements
- Shooting sound on fire.
- Correct-hit sound and particles.
- Wrong-hit sound/effect.
- Target spawn fade/scale-in.
- Target movement and subtle idle pulse.
- Target hit burst/fade-out.
- Gun recoil and muzzle flash.
- Floating score label.
- Round transition animation.
- Result screen score count-up.
  All effects must be lightweight. Respect sound and vibration settings.
  If audio files are not supplied, create a graceful silent fallback and
  document where licensed audio can be added.
12. Responsive design and accessibility
- Support portrait orientation first.
- Scale the play area to available screen dimensions.
- Keep targets large enough to hit on small devices.
- Respect safe areas and system insets.
- Keep text readable with strong contrast.
- Avoid placing targets underneath HUD, pause or fire controls.
- Support Android back navigation: pause the game instead of
  unexpectedly exiting.
- Avoid relying on color alone to communicate correct/incorrect
  status.
13. Testing checklist
    Registration and storage
- First launch opens registration.
- Empty/invalid name is rejected.
- Valid name is saved.
- Relaunch skips registration.
- Edit name updates the profile without deleting history.
- Settings remain saved after restart.
  Gameplay
- Required and decoy letters spawn.
- Targets move continuously.
- Target lifetime and respawn delay work.
- Correct shots award points and progress.
- Incorrect shots reduce lives.
- A target cannot count twice.
- Accuracy is calculated correctly.
- Pause freezes game state and timers.
- Resume continues correctly.
- Completing the name advances the round.
- Game over stops all input and spawning.
  Results and history
- Result is saved once.
- Best score updates correctly.
- History is ordered newest first.
- Empty history is handled.
- Restart does not duplicate old results.
  Device testing
- Test on a small Android phone and a larger screen.
- Test at different refresh rates.
- Test repeated pause/resume and restart.
- Test backgrounding and returning to the app.
- Check memory, audio and component disposal.
14. Definition of done
    The game is considered complete only when:
- The app launches and runs without placeholder screens.
- Registration, home, gameplay, pause, results, history and settings
  all work.
- The actual Flame game loop runs and targets animate.
- Aiming and shooting work on a physical Android device.
- Correct/incorrect hit logic, scoring, lives and rounds work.
- Hive CE persists player details, settings, best score and history
  across app restarts.
- The app works offline after installation.
- No buttons are decorative or non-functional.
- No crashes, unhandled exceptions, duplicate game sessions or stuck
  timers remain.
- flutter analyze completes without errors.
- Tests for name normalization, scoring and game-session logic pass.
- A release APK can be built successfully.
15. Instructions for the coding agent
    Build the complete application, not just a design or prototype.
1. Inspect the existing project before changing files.
2. If this is a new project, create the Flutter project and all
   required files.
3. Read this document fully and follow it as the source of truth.
4. Use compatible current package versions and verify APIs against
   installed packages.
5. Implement each screen and connect every control to real behavior.
6. Implement the Flame gameplay loop, target movement, spawning,
   shooting, hit detection and effects.
7. Implement Hive CE initialization, models/adapters, repositories and
   persistence.
8. Do not replace gameplay with static mockups or simulated
   screenshots.
9. Do not leave TODOs, placeholder handlers or fake data in core
   features.
10. Run formatting, analysis and tests. Fix errors before reporting
    completion.
11. Build a debug APK and, if the environment supports it, a release
    APK.
12. At the end, report implemented features, changed files, commands
    run, test results and any genuine limitations.
    Important: Prioritize a fully playable, reliable core game over
    extra decorative features. If a feature cannot be completed, state that
    clearly rather than claiming it works.