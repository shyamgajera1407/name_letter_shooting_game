AGENTS.md --- Name Shooter Project Rules
This file defines mandatory rules for any AI coding agent or developer
working on Name Shooter. Follow these rules together with GAME.md.
GAME.md defines the product requirements; this file defines how to
inspect, implement, test and maintain the codebase.
1. Read project instructions first
1. Read AGENTS.md and GAME.md completely before making changes.
2. Inspect the existing project structure, pubspec.yaml, Flutter/Dart
   versions and current implementation before editing.
3. Follow existing architecture and naming conventions unless they
   conflict with these rules or the requirements in GAME.md.
4. Do not overwrite working code or remove existing features without a
   clear technical reason.
5. If a requirement is ambiguous, choose the simplest reliable
   implementation consistent with GAME.md. Ask the user only when a
   decision blocks implementation.
6. Do not claim a feature is complete unless it is implemented and
   tested.
2. Product scope
- Build a real, playable, offline-first 2D letter-shooting arcade
  game.
- Use Flutter for app screens and Flame for real-time gameplay.
- Use Hive CE for persistent local player data, settings, scores and
  match history.
- The first version must not require Firebase, a backend, login
  services or internet access.
- Keep the product centered on the player's name becoming target
  letters.
- Do not replace gameplay with static mockups, screenshots, fake
  controls or UI-only demonstrations.
3. Required implementation standards
- Write clean, modular, maintainable Dart code.
- Use null safety and sound typing.
- Keep widgets, game components, data models, repositories and
  services separated.
- Use descriptive names for classes, methods, variables and files.
- Keep methods focused; avoid giant widgets and giant game classes.
- Avoid duplicated business logic. Put shared logic in reusable
  services or pure functions.
- Avoid unnecessary dependencies. Add a package only when it provides
  a real project benefit.
- Use current stable package versions compatible with the installed
  Flutter/Dart SDK. Verify package APIs rather than guessing.
- Do not use deprecated APIs when a supported alternative exists.
- Do not add secrets, API keys, signing passwords or private
  credentials to source control.
- Do not introduce network calls into core gameplay.
4. UI and design rules
- Preserve the agreed Name Shooter visual direction: polished dark
  arcade UI with neon accents, readable typography and clear game
  feedback.
- Use a consistent theme, color palette, spacing system, typography
  and reusable buttons/cards.
- Design for portrait mobile screens first, while avoiding hard-coded
  dimensions that break on other screen sizes.
- Respect SafeArea and system insets.
- Keep HUD elements, targets and controls separated so they do not
  overlap.
- Maintain readable contrast and sufficiently large touch targets.
- Provide loading, empty, validation, pause, game-over and error
  states where relevant.
- Do not redesign unrelated screens when fixing a specific issue.
- Do not use decorative controls that look interactive but do nothing.
- Avoid excessive glow, particles or animations that make letters
  difficult to read.
5. Game-engine rules
- Use Flame for the real-time game loop, target components, movement,
  effects and collision/hit detection.
- Use delta time for movement so speed is consistent across device
  refresh rates.
- Keep game state explicit: ready, playing, paused, round transition
  and game over.
- Pause must stop target movement, spawning, target lifetime timers
  and round timers.
- Resume must continue from the correct state without duplicating
  timers or components.
- Game over must stop gameplay updates and ignore further firing
  input.
- A target can be hit and scored only once.
- A single shot can hit at most one target.
- Use a controlled spawn manager and enforce the active-target limit.
- Prevent targets from spawning underneath the HUD, pause button or
  fire control.
- Avoid overlapping targets where reasonably possible.
- Remove expired and destroyed components safely. Dispose resources
  and listeners when the game screen is closed.
- Prevent multiple active Flame game instances after navigation or
  restart.
- Keep target lifetime and respawn timing configurable and consistent
  with GAME.md.
- Do not block the Flame update loop with database writes, long
  calculations or asynchronous work.
- Keep the gameplay responsive on lower-end Android devices.
6. Name and target rules
- Trim the entered display name and preserve it separately for
  display.
- Normalize target characters to uppercase A--Z.
- Ignore spaces and punctuation when generating target letters.
- Reject a name that produces no A--Z letters.
- Enforce the maximum target-name length specified in GAME.md.
- Required letters and decoy letters must be distinguishable in game
  logic, not only by color.
- Evaluate shots according to the selected game mode.
- In Name Order mode, only the next required letter is correct.
- In Challenge mode, any remaining required name letter is correct;
  decoys are incorrect.
- Avoid making required letters impossible to find. The spawn manager
  must continue to offer valid progress opportunities.
7. Shooting, scoring and session rules
- Aim and fire controls must work on a physical touch screen.
- Apply a configurable fire cooldown to prevent unintended repeated
  shots.
- Hit detection must be consistent with the visible bullet/tracer
  direction and crosshair.
- Correct shots award the configured points and advance progress.
- Incorrect shots reduce lives exactly once.
- Score must never become negative.
- Accuracy must be calculated as:
  correctShots / (correctShots + wrongShots) * 100
  If no shots were fired, accuracy is 0%.
- Round completion, life loss, timer expiry, pause and restart must
  have predictable state transitions.
- Persist each completed game result once only. Avoid duplicate
  records from repeated callbacks.
- Restarting a round must reset the appropriate session state without
  deleting player profile, settings or past history.
8. Hive CE and local data rules
- Initialize Hive CE before the app calls runApp.
- Centralize box names and storage access.
- Use typed models and adapters where appropriate; keep adapter
  registration and schema changes organized.
- Do not scatter direct Hive reads/writes across UI widgets.
- Use repositories or a storage service for persistence.
- Handle missing boxes, missing keys, invalid stored values and
  first-run state safely.
- Persist player profile, settings, best score, achievements and
  recent game history as defined in GAME.md.
- Keep only a bounded number of recent game records (default: latest
  100).
- Update the best score only when the new score is higher.
- Do not write transient per-frame animation or position data to Hive.
- Do not clear or overwrite existing user data during normal startup
  or app upgrades.
- Any destructive reset must require a clear confirmation in the UI.
- If the Hive schema changes, handle migration or safe backward
  compatibility.
9. Animation and audio rules
- Use Flame effects/components for gameplay animations and Flutter
  animations for menus and app transitions.
- Animate target spawn, target movement, hit/destruction, gun recoil,
  muzzle flash, score feedback and round transitions.
- Animations must not block gameplay input or pause handling.
- Keep animation durations short and consistent with arcade gameplay.
- Respect sound, music and vibration settings everywhere.
- Handle missing audio files gracefully; the game must remain playable
  without audio assets.
- Use only original, licensed or properly attributed assets. Do not
  copy copyrighted game artwork, sounds or branding.
- Document any external asset source and license in an asset-notes
  file.
10. State management and navigation
- Keep app-level navigation separate from Flame game state.
- Avoid creating duplicate controllers, streams, timers or listeners
  during rebuilds.
- Clean up controllers, subscriptions, focus nodes and animation
  controllers in dispose.
- Prevent navigation actions from firing multiple times.
- Android back navigation during gameplay should pause or show a
  confirmation rather than unexpectedly killing the session.
- Returning home or restarting must leave no old game session running
  in the background.
11. Error handling and reliability
- Validate user input before saving or starting a game.
- Handle storage and audio failures gracefully.
- Do not silently swallow exceptions.
- Show user-friendly error messages; keep technical details in debug
  logs where appropriate.
- Avoid force-unwrapping nullable values unless safety is guaranteed.
- Do not use arbitrary delays as a substitute for correct state
  management.
- Do not use Future.delayed or timers without a clear lifecycle and
  cancellation strategy.
- Ensure async operations check that the widget or game is still
  active before updating disposed state.
- Keep offline behavior reliable.
12. Code-change safety rules
    Before editing: 1. Identify the files involved. 2. Understand the
    current flow and dependencies. 3. Make the smallest change that
    correctly solves the task. 4. Preserve existing UI and behavior unless
    the task explicitly requests a change.

After editing: 1. Format changed Dart files. 2. Run static analysis. 3.
Run relevant tests. 4. Fix all newly introduced errors and warnings
where practical. 5. Summarize exactly what changed.

Never: - Delete files or rewrite large sections without need. - Replace
real logic with hard-coded sample values. - Add fake success messages. -
Leave TODOs or placeholder callbacks in core features. - Disable tests
or analysis rules just to make checks pass. - Modify Android Gradle,
Kotlin, Java or manifest configuration unless required; explain why when
doing so. - Upgrade Flutter or major dependencies without a clear
compatibility reason and user approval when the upgrade could affect the
project.
13. Testing and validation
    At minimum, test:
    Unit tests
- Name normalization and validation.
- Correct/incorrect letter evaluation for both modes.
- Score and accuracy calculation.
- Difficulty progression and limits.
- Game result persistence and best-score updates.
  Widget/integration tests
- First-launch registration.
- Returning-user home navigation.
- Settings persistence.
- Pause and resume.
- Game-over and result flow.
- History list and empty state.
- Restart without duplicate results.
  Manual device checks
- Run on an Android emulator and, when available, a physical Android
  device.
- Test small and large screens.
- Test rapid tapping, dragging and repeated firing.
- Test app background/foreground while playing.
- Test pause/resume/restart multiple times.
- Confirm no targets or timers continue after game over or leaving the
  screen.
- Confirm player profile and results remain after force-closing and
  reopening the app.
  Run these commands where the project environment supports them:
  flutter pub get
  dart format .
  flutter analyze
  flutter test
  flutter build apk --debug
  Do not report a command as successful unless it was actually run and its
  result was checked.
14. Completion and reporting rules
    When finishing a task, report:
1. Features implemented.
2. Files created or modified.
3. Packages added or changed.
4. Commands run and their actual results.
5. Tests passed and tests not run.
6. Known limitations or remaining work.
7. APK output location if a build was actually created.
   Use clear, simple English. Be honest about incomplete work. A feature is
   not complete just because its screen exists.
15. Priority order
    When time or complexity requires prioritization, work in this order:
1. App starts reliably.
2. Player registration and Hive CE persistence work.
3. Home-to-game navigation works.
4. Flame targets spawn and move.
5. Aiming, firing and hit detection work.
6. Scoring, lives, rounds and game-over work.
7. Pause/resume/restart are reliable.
8. Results and history persist correctly.
9. Settings and audio work.
10. Additional polish, achievements and optional enhancements.
    Final rule: A small, stable, fully playable game is better than a
    visually impressive game with broken gameplay. Follow GAME.md for the
    complete functional specification and this AGENTS.md for
    implementation discipline.