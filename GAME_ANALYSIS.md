# Name Shooter — Technical and Functional Game Analysis Report

**Document Version:** 1.0.0  
**Project:** Name Shooter (`shooting_games`)  
**Target Platform:** Android (Physical Device: Samsung Galaxy A14 5G, API 35; Min SDK: 21, Target SDK: 35+)  
**Framework Stack:** Flutter 3.47.3 (Dart 3.13.3), Flame Engine, Hive CE (Community Edition)  
**Author:** Senior Flutter Game Developer, Flame Engine Architect, Mobile Game Designer & QA Analyst  
**Date:** November 2026  

---

## 1. Executive Summary

**Name Shooter** is an offline 2D arcade shooting game where the player's personal name forms the core gameplay objective. The game decomposes the player's name into individual uppercase alphabetical target letters that drift across a neon-lit arcade playfield alongside distracting decoy letters. The player manipulates a crosshair, tracks targets, and fires bullets to spell out their name in sequence or challenge mode while conserving limited lives and maximizing accuracy.

### Core Strategic Architecture
1. **Hybrid Architecture:** Normal Flutter widgets handle navigation, registration, player profiles, settings, history, and modal menus. The Flame Engine is embedded via `GameWidget` for high-performance 60 FPS real-time rendering, physics, collision detection, and particle effects.
2. **Offline-First Persistence:** Hive CE (`hive_ce` and `hive_ce_flutter`) handles typed, schema-stable local storage without relying on native SQLite bindings or internet services.
3. **Hardware Agility:** Optimized specifically for budget-to-midrange Android devices (e.g., Samsung Galaxy A14 5G) by enforcing zero-allocation frame loops, object recycling, and vector-rendered sprites to minimize garbage collection (GC) stutter.

### Audit Summary
The current project workspace is an unmodified Flutter initial boilerplate (`flutter create`). No game code, models, assets, or domain logic have been added yet. This report delivers the complete architectural, algorithmic, and operational blueprint to transition from this empty shell to a production-ready arcade title.

---

## 2. Existing Project Analysis

### 2.1 Toolchain & Environment Audit
- **Flutter Version:** `3.47.3` (channel stable, revision `e8113bf456`)
- **Dart SDK:** `3.13.3` (Tools), DevTools `2.60.0`
- **Host OS:** Windows 11 (build 26300.9974)
- **Android SDK:** Installed (API level 36.0.0 toolchain, target API 35)
- **Active Physical Device:** `SM A146B` (Samsung Galaxy A14 5G, Android 15 / API 35, `android-arm64`) connected and verified via ADB.

### 2.2 Dependency Audit (`pubspec.yaml`)
Current dependencies are strictly default:
```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
```

#### Required Dependency Additions & Compatibility Matrix:
- **Flame (`flame: ^1.28.0` or compatible stable):** The core 2D game loop, component tree (`Component`, `PositionComponent`), collision detection, and effects.
- **Flame Audio (`flame_audio: ^2.11.0` or compatible stable):** Hardware-accelerated audio effects and BGM loops with automatic pooling.
- **Hive CE (`hive_ce: ^2.1.0` & `hive_ce_flutter: ^2.2.0`):** Fast, lightweight, pure-Dart key-value storage maintained for modern Dart 3 null-safety.
- **Google Fonts (`google_fonts: ^6.2.1`):** Custom arcade typography (e.g., `Orbitron`, `Press Start 2P`, `Chakra Petch`) cached locally for offline play.
- **Haptic / Vibration Support:** Flutter's built-in `HapticFeedback` (`package:flutter/services.dart`) or `vibration` plugin.

### 2.3 Current Codebase State
- `lib/main.dart`: Standard default counter app with purple theme.
- `test/widget_test.dart`: Counter smoke test (fails once app is replaced).
- `assets/`: Completely missing. No directories for audio, fonts, or vector textures exist.

### 2.4 Android Manifest & Gradle Audit
1. **Application Identity:**
   - Package Name: `com.example.shooting_games` (needs custom package namespace or retain cleanly).
   - Label: `android:label="shooting_games"` (must be updated to `Name Shooter`).
2. **Orientation Lock:**
   - Currently unrestricted. Rapid device rotation during gameplay will trigger Activity recreation, destroying the active Flame context and resetting game sessions.
   - **Fix:** Declare `android:screenOrientation="portrait"` on `.MainActivity` in `AndroidManifest.xml`.
3. **Permissions:**
   - Missing `android.permission.VIBRATE` required for full haptic feedback support on physical hardware.
4. **Build System:**
   - Android Gradle Plugin `9.1.0`, Kotlin `2.4.0`, Java 17 compile options configured.

---

## 3. Game Functional Requirements

### 3.1 First-Time Registration vs. Returning Player
- **First Launch:**
  - Route directly to `RegistrationScreen`.
  - Prominently display game branding with arcade neon aesthetic.
  - Require user input for display name.
  - Validate and normalize name.
  - Persist to Hive CE `player_box`.
  - Initialize default settings in `settings_box`.
- **Subsequent Launches:**
  - Inspect `player_box` on splash/boot.
  - If a valid `PlayerProfile` exists, immediately navigate to `HomeScreen`.
  - Display personalized greeting: *"WELCOME BACK, [DISPLAY_NAME]!"*.

### 3.2 Name Normalization & Letter Generation Engine
The name validation and transformation process requires strict algorithmic isolation:
```mermaid
flowchart TD
    A["Raw User Input (e.g. ' Mary-Jane 2nd! ')"] --> B["Trim Whitespace"]
    B --> C["Extract Display Name ('Mary-Jane 2nd')"]
    B --> D["Regex Filtering: [^a-zA-Z] removed"]
    D --> E["Uppercase Transformation: 'MARYJANE'"]
    E --> F{"Length Validation (1 <= length <= 12)"}
    F -- "Valid" --> G["Split to Target Sequence: ['M','A','R','Y','J','A','N','E']"]
    F -- "Invalid (0 letters or >12)" --> H["Return Descriptive Validation Error"]
```

#### Rules & Constraints:
1. **Raw Display Name:** Preserved untouched (trimmed) for UI greeting and scoreboards.
2. **Normalized Gameplay Letters:** Stripped of all non-alphabetical characters (numbers, spaces, hyphens, emojis, punctuation) and cast to uppercase `A-Z`.
3. **Validation Threshold:** Must yield at least 1 valid character and at most 12 characters. Rejecting empty or symbol-only names (`"123"`, `"---"`, `"   "`) prevents game loop lockups.

---

## 4. Gameplay Logic Analysis

### 4.1 Target Generation & Lifecycle Management
Targets operate under two conceptual categories:
1. **Required Letters:** Characters matching the player's normalized name sequence.
2. **Decoy Letters:** Random characters selected from the alphabet $A-Z \setminus \{\text{Required Letters}\}$ or characters not currently allowed by game rules.

```mermaid
stateDiagram-v2
    [*] --> Spawning: Spawner picks position & velocity
    Spawning --> ActiveFloating: Fade/Scale in (300ms)
    ActiveFloating --> DespawnWarning: Lifetime reaches (Total - 0.5s)
    DespawnWarning --> Despawned: Time expired without hit
    Despawned --> RespawnCooldown: 4.0 - 5.0s wait
    RespawnCooldown --> Spawning: Eligible to re-enter
    ActiveFloating --> HitDestroyed: Shot by crosshair
    HitDestroyed --> [*]: Particle burst & score
```

#### Spawner Parameters & Balancing:
- **Visible Lifetime:** $3.0\text{ s}$ to $4.0\text{ s}$ (inversely scaled with difficulty and round number).
- **Respawn Cooldown:** $4.0\text{ s}$ to $5.0\text{ s}$.
- **Active Target Cap:** Controlled by difficulty setting:
  - Easy: Max 3 active targets.
  - Normal: Max 4 active targets.
  - Hard: Max 5 active targets.
- **Fair Progress Guarantee:** In Name Order mode, the spawner algorithm must prioritize the *currently required letter* if it is not currently on screen, ensuring the player is never starved of viable targets for longer than 3 seconds.

### 4.2 Game Modes
1. **Name Order Mode (Sequential):**
   - The HUD highlights the exact target letter index needed (e.g. `[S] -> H -> Y -> A -> M`).
   - Shooting the currently required letter awards points and advances the pointer to index `H`.
   - Shooting any other letter (even if it appears later in the name, e.g. `Y`, or a decoy) is penalized as an **Incorrect Shot**.
2. **Challenge Mode (Unrestricted Remaining):**
   - Any remaining uncompleted letter in the name is valid. If the name is `ANNA`, shooting either `A` or `N` is valid.
   - Once all instances of a letter are exhausted, shooting that letter becomes an incorrect shot.
   - Decoy letters are always penalized.

### 4.3 Shooting, Crosshair, and Ballistics
- **Control Modality:**
  - Crosshair position is controlled via dragging across the playfield (`onPanUpdate` / `DragCallbacks`).
  - A dedicated neon **FIRE** button triggers the shot.
  - Optional Direct-Tap shooting (configurable): Tapping a target directly snaps the crosshair and shoots immediately.
- **Fire Cooldown:** $250\text{ ms}$ minimum between shots to prevent accidental rapid tapping or touch bounce.
- **Hit Detection Resolution:**
  - Ballistic approach: Raycast or hitscan from the bottom-center weapon origin $(W_x, W_y)$ to the crosshair $(C_x, C_y)$.
  - Point-in-polygon / Circle bounds test against all active `LetterTarget` components.
  - **Single Hit Guarantee:** If the crosshair or tracer intersects multiple overlapping targets, the target with the highest z-index or closest center distance to the crosshair is selected. One shot can never hit two targets.

### 4.4 Scoring, Lives, and Accuracy Formulations
- **Correct Shot:** $+10 \text{ points} \times \text{Round Multiplier}$; increments `correctShots`.
- **Incorrect Shot:** $-1 \text{ life}$; increments `wrongShots`; screen flashes red; score never drops below 0 (`score = max(0, score)`).
- **Despawn Penalty:** When a target expires naturally without being shot, no life is lost (encourages deliberate aiming over random spraying).
- **Accuracy Formula:**
  $$\text{Accuracy} = \begin{cases} \left( \frac{\text{correctShots}}{\text{correctShots} + \text{wrongShots}} \right) \times 100 & \text{if } (\text{correctShots} + \text{wrongShots}) > 0 \\ 0.0\% & \text{otherwise} \end{cases}$$
- **Round Completion:** When the final letter of the name is cleared:
  - $+50 \text{ round bonus points}$.
  - Target letter progress resets to 0.
  - Round counter increments (`Round 2`, `Round 3`, ...).
  - Target velocity increases by $+10\%$, and visible lifetime decreases by $0.2\text{ s}$ (capped at min $2.0\text{ s}$).
  - A 2-second celebratory banner overlays the screen without resetting active lives.

---

## 5. UI/UX Analysis

### 5.1 Visual Design Language
- **Theme:** Polished Retro-Modern Cyber Arcade.
- **Color Palette:**
  - Background: Deep Void Navy (`#0A0E1A`) with subtle grid lines.
  - Primary Neon: Electric Cyan (`#00F5FF`) for crosshair, primary CTAs, active letters.
  - Secondary Neon: Hyper Magenta / Violet (`#D946EF`) for decoy targets and secondary accents.
  - Success Accent: Emerald Neon (`#10B981`) for correct hits and completed letters.
  - Warning/Miss Accent: Crimson Red (`#EF4444`) for life loss and wrong shots.
  - Gold Accent: Amber Gold (`#F59E0B`) for high scores and round achievements.

### 5.2 Screen-by-Screen Layout & State Matrix

```
+-----------------------------------------------------------------------+
| SCREEN            | PRIMARY ELEMENTS             | STATE / ACTIONS    |
+-----------------------------------------------------------------------+
| 1. Registration   | - Neon Game Logo             | - Input validation |
|                   | - Uppercase preview box      | - Save & Continue  |
|                   | - Start Game CTA             |                    |
+-----------------------------------------------------------------------+
| 2. Home           | - Player Greeting Banner     | - Play Quick Game  |
|                   | - High Score & Stats Card    | - Mode Toggle      |
|                   | - Mode Select: Order/Chal    | - Settings / Hist  |
+-----------------------------------------------------------------------+
| 3. Gameplay (HUD) | - Top: Score, Lives, Round   | - Pause game       |
|                   | - Center-Top: Letter Chips   | - Realtime updates |
|                   | - Bottom: Weapon & FIRE btn  | - Drag crosshair   |
+-----------------------------------------------------------------------+
| 4. Pause Overlay  | - Semi-transparent blur      | - Resume           |
|                   | - Sound/Music quick toggles  | - Restart          |
|                   | - Quit confirmation          | - Exit to Home     |
+-----------------------------------------------------------------------+
| 5. Result Screen  | - Victory / Defeat Header    | - Animate counts   |
|                   | - Score, Best Score, Acc%    | - Save to Hive     |
|                   | - Shot Breakdown: Hit/Miss   | - Play Again / Home|
+-----------------------------------------------------------------------+
| 6. History Screen | - Infinite scroll list (100) | - Pull down / view |
|                   | - Match item with date/stats | - Empty state view |
+-----------------------------------------------------------------------+
| 7. Settings Screen| - Audio / Haptic toggles     | - Instant save     |
|                   | - Difficulty (Easy/Norm/Hard)| - Edit Name dialog |
|                   | - Destructive data reset     | - 2-step confirm   |
+-----------------------------------------------------------------------+
```

### 5.3 Responsive Layout & SafeArea Enforcement
- The Flutter `SafeArea` wrapper encloses all HUD controls and Flutter overlays to prevent punch-hole cameras or rounded corners from clipping scores or the pause button.
- The Flame canvas spans the entire screen area behind the HUD, with an internal `safeZone` calculated so target spawning is restricted between:
  $$Y_{\text{min}} = \text{Top HUD Height} + 20\text{ px}$$
  $$Y_{\text{max}} = \text{Screen Height} - \text{Bottom Controls Height} - 20\text{ px}$$
  $$X_{\text{min}} = 20\text{ px}, \quad X_{\text{max}} = \text{Screen Width} - 20\text{ px}$$

---

## 6. Animation and Effects Analysis

All visual animations are mapped directly to native Flame components and effects to guarantee hardware-accelerated 60 FPS performance without triggering Flutter widget rebuilds.

```mermaid
graph LR
    subgraph Target Animations
        T1["Spawn: ScaleEffect(0->1) + OpacityEffect(0->1)"]
        T2["Idle: Gentle float with velocity + wall bounce"]
        T3["Hit: ScaleEffect(1->1.4) + ParticleSystemComponent"]
        T4["Expire: OpacityEffect(1->0)"]
    end
    subgraph Weapon Animations
        W1["Muzzle Flash: 60ms Opacity & Scale flare"]
        W2["Recoil: MoveByEffect(0, 12) -> spring back"]
        W3["Bullet Tracer: Glowing Canvas line to target"]
    end
    subgraph UI Animations
        U1["Score Popup: MoveByEffect(0, -50) + FadeOut"]
        U2["Screen Shake: CameraComponent shake effect"]
    end
```

### Animation Specification Matrix:
1. **Target Spawn Effect:**
   - Component: `LetterTarget`
   - Implementation: `ScaleEffect.to(Vector2.all(1.0), EffectController(duration: 0.25, curve: Curves.easeOutBack))` coupled with `OpacityEffect.to(1.0, EffectController(duration: 0.25))`.
2. **Target Hit / Destruction:**
   - Component: `ParticleSystemComponent`
   - Particles: 16 to 24 circular neon sparks with random radial velocities, fading from Cyan/Green to transparent over $0.4\text{ s}$.
3. **Gun Recoil & Muzzle Flash:**
   - Component: `GunComponent` & `MuzzleFlashComponent`
   - Gun kicks downward by $12\text{ px}$ and returns in $100\text{ ms}$ via `SequenceEffect`. Muzzle flash renders an electric diamond sprite for $50\text{ ms}$ before self-removal.
4. **Floating Score Label:**
   - Component: `FloatingTextComponent`
   - Renders `+10` in neon yellow/cyan. Moves upward by $40\text{ px}$ while fading out over $0.6\text{ s}$ via `MoveByEffect` and `OpacityEffect`.
5. **Screen Shake (Miss Penalty):**
   - Attached to Flame `CameraComponent`: `camera.viewfinder.add(MoveEffect.by(Vector2(6, 6), EffectController(duration: 0.15, alternate: true)))`.

---

## 7. Flame Engine Architecture

### 7.1 Game Loop & Component Hierarchy
```
NameShooterGame (extends FlameGame with HasCollisionDetection, TapCallbacks, DragCallbacks)
├── World
│   ├── BackgroundGridComponent (static / subtle pulse)
│   ├── TargetSpawnManager (Component with timer logic)
│   ├── TargetContainer (contains active LetterTarget instances)
│   ├── BulletManager / ParticleEffectsContainer
│   ├── CrosshairComponent (tracks touch coordinates)
│   └── GunComponent (anchored bottom-center, rotates toward crosshair)
└── CameraComponent (manages viewport zoom, bounds, and screen shake)
```

### 7.2 Explicit Game Lifecycle State Machine
```mermaid
stateDiagram-v2
    [*] --> Ready: Initialization complete
    Ready --> Playing: Player taps Start / Countdown ends
    Playing --> Paused: Pause button or App backgrounded
    Paused --> Playing: Resume tapped
    Playing --> RoundTransition: Name completed
    RoundTransition --> Playing: Next round starts
    Playing --> GameOver: Lives == 0
    GameOver --> Ready: Restart game
    GameOver --> [*]: Return to Home
```

### 7.3 Memory Management & Leak Prevention Rules
1. **No Component Zombie Instances:** Expired or destroyed targets must call `removeFromParent()` immediately.
2. **Clean GameWidget Teardown:** When navigating away from `GameScreen`, the `FlameGame` instance must explicitly cancel all internal timers, dispose audio controllers, and remove all components.
3. **Delta-Time Driven:** All movement vectors must multiply by `dt` in `update(double dt)`:
   $$\mathbf{P}_{t+1} = \mathbf{P}_t + (\mathbf{V} \times \Delta t)$$
   Ensures uniform target velocity across 60 Hz, 90 Hz, and 120 Hz displays.

---

## 8. Hive CE Database Architecture

### 8.1 Box Taxonomy & Typed Data Schemas
Hive CE is initialized once prior to `runApp()`. Five dedicated boxes isolate concerns:

```
Hive Storage Architecture
├── Box: 'player_box'      -> Key: 'current_profile' (PlayerProfile)
├── Box: 'settings_box'    -> Key: 'game_settings'  (GameSettings)
├── Box: 'score_box'       -> Keys: 'high_score', 'total_games', 'total_shots'
├── Box: 'history_box'     -> Key: 'matches' (List<GameResult> - capped at 100)
└── Box: 'achievement_box' -> Keys: 'achievement_id' -> unlock timestamp
```

### 8.2 Data Models Specification
1. **`PlayerProfile`:**
   - `String id`: Unique UUID.
   - `String displayName`: Preserved original display name (e.g. `"Alex 2.0"`).
   - `String normalizedName`: Extracted A-Z letters (e.g. `"ALEX"`).
   - `DateTime createdAt`, `DateTime updatedAt`.
2. **`GameSettings`:**
   - `bool soundEnabled` (default: true).
   - `bool musicEnabled` (default: true).
   - `bool vibrationEnabled` (default: true).
   - `String difficulty` (`'easy'`, `'normal'`, `'hard'`).
   - `String gameMode` (`'nameOrder'`, `'challenge'`).
   - `bool directTapShooting` (default: false).
3. **`GameResult`:**
   - `String id`: Match UUID.
   - `DateTime playedAt`: Timestamp.
   - `int score`: Final score.
   - `int bestScoreAtTime`: High score snapshot.
   - `double accuracy`: Computed percentage.
   - `int correctShots`: Count.
   - `int wrongShots`: Count.
   - `int roundReached`: Level attained.
   - `String completedName`: Name played.

### 8.3 Idempotency & Persistence Safety
- **Single-Write Guarantee:** `GameResult` is persisted exactly once when the game enters `gameOver`. A boolean lock `_hasRecordedResult` prevents multiple callbacks from duplicate writes.
- **History Pruning:** Upon adding a new `GameResult`, if total entries exceed 100, the oldest entries are pruned to preserve device flash memory.
- **Fail-Safe Fallbacks:** If a box is corrupted or fails to open, catch the error, reinitialize the box, and restore sensible defaults without crashing the app.

---

## 9. Missing Features & Functional Gaps

Analysis of `GAME.md` reveals critical missing gameplay mechanics and user requirements. Each is evaluated below:

```
+----+-----------------------------+------------------------------------+------------+------------+
| ID | FEATURE / GAP               | PURPOSE & RATIONALE                | PRIORITY   | COMPLEXITY |
+----+-----------------------------+------------------------------------+------------+------------+
| F1 | Combo Multiplier System     | Rewards rapid consecutive correct  | P1         | Easy       |
|    |                             | shots (e.g., 2x, 3x score). Boosts |            |            |
|    |                             | arcade engagement.                 |            |            |
+----+-----------------------------+------------------------------------+------------+------------+
| F2 | Timed Mode (Configurable)   | Optional 60s countdown mode for    | P2         | Medium     |
|    |                             | competitive, fast-paced play.      |            |            |
+----+-----------------------------+------------------------------------+------------+------------+
| F3 | Audio Fallback Synthesizer  | Pure-Dart audio synthesizer or     | P1         | Medium     |
|    |                             | procedural beep generator if audio |            |            |
|    |                             | assets are missing or fail to load.|            |            |
+----+-----------------------------+------------------------------------+------------+------------+
| F4 | Target Avoidance / Bouncing | Prevents targets from bunching or  | P1         | Medium     |
|    |                             | overlapping on screen.             |            |            |
+----+-----------------------------+------------------------------------+------------+------------+
| F5 | Offline Achievements System | Badges (e.g. "Flawless Spelling",  | P2         | Medium     |
|    |                             | "Centurion", "Speed Demon").       |            |            |
+----+-----------------------------+------------------------------------+------------+------------+
| F6 | Practice / Warm-Up Mode     | Infinite lives mode for beginners  | P2         | Easy       |
|    |                             | or small children.                 |            |            |
+----+-----------------------------+------------------------------------+------------+------------+
| F7 | Crosshair Customization     | Unlockable neon crosshair styles   | P3         | Easy       |
|    |                             | (Circle, Dot, Cross, Diamond).     |            |            |
+----+-----------------------------+------------------------------------+------------+------------+
| F8 | Letter Color Blindness Mode | High-contrast symbology so decoys  | P1         | Easy       |
|    |                             | and targets don't rely only on     |            |            |
|    |                             | color hue.                         |            |            |
+----+-----------------------------+------------------------------------+------------+------------+
```

---

## 10. Performance and Memory Optimization

### 10.1 Garbage Collection Stutter Elimination
- **Issue:** On budget devices (e.g., MediaTek Dimensity 700 / Helio chips found in Galaxy A14), allocating new `Vector2`, `Paint`, or `TextPainter` instances inside `update(double dt)` or `render(Canvas canvas)` triggers frequent GC pauses, causing dropped frames (jank).
- **Solution:**
  1. Cache `Paint` and `TextStyle` objects as static or final instance variables.
  2. Mutate existing `Vector2` instances via `.setValues()` or `.setFrom()` instead of constructing new objects per frame.
  3. Pre-render letter target backgrounds to an offscreen image cache or reusable `PictureRecorder` rather than re-evaluating complex gradient shaders every frame.

### 10.2 Particle & Component Recycling
- Limit particle bursts to max 20 particles with a strict $400\text{ ms}$ lifespan.
- Enforce `maxActiveTargets` strictly. Cancel spawner timers when target capacity is reached.

### 10.3 Backgrounding & Lifecycle Handling
- Wire `WidgetsBindingObserver` to pause the Flame game loop when the app loses window focus (`AppLifecycleState.paused` or `inactive`).
- Resume only when returning to foreground, preventing target drift and battery drain in the background.

---

## 11. Testing Requirements

### 11.1 Unit Test Coverage
1. **`name_normalizer_test.dart`:**
   - Valid inputs: `"Alex"` $\to$ `['A','L','E','X']`.
   - Dirty inputs: `"  Shyam-Sundar #1!  "` $\to$ `['S','H','Y','A','M','S','U','N','D','A','R']`.
   - Edge rejection: `""`, `"   "`, `"12345"`, `"!@#$%^&*()"` $\to$ throws `InvalidNameException`.
   - Length clipping / capping checks.
2. **`score_calculator_test.dart`:**
   - Accuracy zero-division: 0 shots fired $\to 0.0\%$.
   - Normal accuracy: 8 hits, 2 misses $\to 80.0\%$.
   - Non-negative score invariant: 0 points with 3 wrong shots $\to 0$ points.
3. **`game_session_test.dart`:**
   - Name Order sequential progression: hitting out-of-order target fails.
   - Challenge mode progression: hitting any remaining target succeeds.
   - Round transition logic and life decrement.

### 11.2 Widget & Screen Tests
1. `registration_screen_test.dart`: Validates form error state on empty input, and navigation upon successful submission.
2. `home_screen_test.dart`: Verifies display name greeting and navigation buttons.
3. `settings_screen_test.dart`: Toggles sound and verifies immediate Hive persistence.
4. `history_screen_test.dart`: Tests empty placeholder vs. populated list.

### 11.3 Integration & Device Validation
- Run end-to-end match execution on the connected Samsung Galaxy A14 5G.
- Rapid touch stress test: multi-finger tapping on the playfield to ensure no crash or state desynchronization.

---

## 12. Android Build and Release Requirements

1. **Manifest Directives (`AndroidManifest.xml`):**
   - App Label: `android:label="Name Shooter"`.
   - Screen Orientation: `android:screenOrientation="portrait"`.
   - Permission: `<uses-permission android:name="android.permission.VIBRATE" />`.
2. **Android Keystore & Build Properties:**
   - Debug build works out-of-the-box.
   - Release APK requires standard `flutter build apk --release` with ProGuard/R8 consumer rules preserving Hive CE type adapters if obfuscation is enabled.
3. **Audio Latency Configuration:**
   - Use low-latency sound pool mode via `flame_audio` to prevent Android audio latency delays on physical hardware.

---

## 13. Technical Risks, Issues and Solutions

The following comprehensive matrix details all identified technical and functional risks:

```
+----+-----------------------+-----------------------+-----------------------------+----------+------------+
| #  | ISSUE DESCRIPTION     | WHY IT MATTERS        | RECOMMENDED SOLUTION        | PRIORITY | COMPLEXITY |
+----+-----------------------+-----------------------+-----------------------------+----------+------------+
| I1 | Target Spawning       | Decoys or targets can | Calculate target bounds and | High     | Medium     |
|    | Overlap & Clumping    | spawn on top of each  | reject candidates within    |          |            |
|    |                       | other, making hitting | minDistance of active ones. |          |            |
|    |                       | one impossible.       |                             |          |            |
+----+-----------------------+-----------------------+-----------------------------+----------+------------+
| I2 | HUD & Button Occlusion| Targets floating over | Enforce strict safe-margin  | Critical | Easy       |
|    | of Gameplay Targets   | pause or fire buttons | coordinates for target      |          |            |
|    |                       | block user inputs.    | viewport boundaries.        |          |            |
+----+-----------------------+-----------------------+-----------------------------+----------+------------+
| I3 | Audio Missing Asset   | Missing .wav files    | Wrap FlameAudio calls in    | Critical | Easy       |
|    | Crash on Startup      | cause uncaught async  | try/catch with graceful     |          |            |
|    |                       | exceptions on Android.| silent fallback.            |          |            |
+----+-----------------------+-----------------------+-----------------------------+----------+------------+
| I4 | Device Rotation       | Recreates Activity,   | Lock portrait orientation   | Critical | Easy       |
|    | Game Destruction      | destroying game loop  | in AndroidManifest.xml.     |          |            |
|    |                       | and dropping session. |                             |          |            |
+----+-----------------------+-----------------------+-----------------------------+----------+------------+
| I5 | Duplicate Match Result| Rapid game-over callbacks| Implement atomic boolean | High     | Easy       |
|    | Persistence           | write duplicate stats | guard (_hasSavedResult) in  |          |            |
|    |                       | to Hive history.      | session controller.         |          |            |
+----+-----------------------+-----------------------+-----------------------------+----------+------------+
| I6 | Touch Control         | Tapping to aim vs     | Clear separation: Drag to   | High     | Medium     |
|    | Ambiguity / Conflict  | tapping to shoot      | aim crosshair, dedicated    |          |            |
|    |                       | causes unintended fire| FIRE button to shoot.       |          |            |
+----+-----------------------+-----------------------+-----------------------------+----------+------------+
| I7 | Memory Leak on Exit   | Flame tickers left    | Implement dispose() in      | Critical | Medium     |
|    | to Home Screen        | running drain battery | GameScreen to unmount and   |          |            |
|    |                       | and CPU cycles.       | destroy FlameGame instance. |          |            |
+----+-----------------------+-----------------------+-----------------------------+----------+------------+
| I8 | Garbage Collection    | Instantiating objects | Reusable Vector2/Paint      | Medium   | Medium     |
|    | Hitching on Low-End   | in update() causes    | instances; pre-cached text  |          |            |
|    | Android Devices       | micro-stutters.       | painters.                   |          |            |
+----+-----------------------+-----------------------+-----------------------------+----------+------------+
| I9 | Long Player Names     | Names > 12 characters | Strict validation clamp     | High     | Easy       |
|    | Breaking HUD Chips    | overflow HUD chips on | (max 12 chars) with warning |          |            |
|    |                       | narrow mobile screens.| text in registration form.  |          |            |
+----+-----------------------+-----------------------+-----------------------------+----------+------------+
| I10| Spawner Starvation    | Player waits 10s+ for | Spawner guarantees required | High     | Medium     |
|    | in Sequential Mode    | next required letter  | letter spawns within        |          |            |
|    |                       | to appear.            | guaranteed window.          |          |            |
+----+-----------------------+-----------------------+-----------------------------+----------+------------+
```

---

## 14. Feature Priority Matrix

```
================================================================================
PRIORITY 0 (P0) — MANDATORY FOR MVP CORE PLAYABLE GAME
================================================================================
- [P0-1] Project dependencies setup (Flame, Flame Audio, Hive CE, Google Fonts)
- [P0-2] Android configuration (Portrait lock, Vibrate permission, App label)
- [P0-3] Player registration & local Hive CE profile storage
- [P0-4] Pure-Dart name validation & normalization engine
- [P0-5] Real-time Flame game loop with target spawning and floating mechanics
- [P0-6] Crosshair dragging and shooting physics
- [P0-7] Hit detection & score/accuracy evaluation
- [P0-8] Sequential (Name Order) & Challenge mode core rules
- [P0-9] Lives system, round progression, and game over state
- [P0-10] Game pause, resume, and restart lifecycle handling
- [P0-11] Result screen with stats and match persistence

================================================================================
PRIORITY 1 (P1) — ESSENTIAL FOR FIRST POLISHED RELEASE
================================================================================
- [P1-1] History screen with past 100 matches
- [P1-2] Settings screen (audio toggles, difficulty selector, mode selector)
- [P1-3] Edit player name flow without resetting history
- [P1-4] Neon arcade visual styling (glowing buttons, custom typography)
- [P1-5] Particle explosion effects and floating +10 score popups
- [P1-6] Sound effects (shoot, hit, miss, game over) with silent fallback
- [P1-7] Fair spawner algorithm preventing target starvation
- [P1-8] Non-overlapping spawn positioning algorithm
- [P1-9] Full unit test suite for normalizer, score, and session state

================================================================================
PRIORITY 2 (P2) — SECONDARY IMPROVEMENTS & RETENTION
================================================================================
- [P2-1] Combo streak scoring multiplier (x2, x3 for consecutive hits)
- [P2-2] Offline achievement badges (First Win, Sharp Shooter, Master)
- [P2-3] Practice / Warm-up mode with infinite lives
- [P2-4] Destructive data reset confirmation flow

================================================================================
PRIORITY 3 (P3) — OPTIONAL ADVANCED ENHANCEMENTS
================================================================================
- [P3-1] Unlockable crosshair reticle skins
- [P3-2] Timed 60-second speed-run mode
- [P3-3] Global / Daily offline challenge seeds
```

---

## 15. Recommended Folder Structure

```
shooting_games/
├── android/
│   └── app/src/main/
│       └── AndroidManifest.xml          # Portrait locked, Vibrate permission
├── assets/
│   ├── audio/
│   │   ├── shoot.wav
│   │   ├── hit.wav
│   │   ├── miss.wav
│   │   └── game_over.wav
│   └── fonts/                           # Local fallback arcade fonts
├── lib/
│   ├── main.dart                        # Hive init, App runner
│   ├── app/
│   │   ├── app.dart                     # MaterialApp, Theme & Route Config
│   │   ├── app_routes.dart              # Route names & navigation helpers
│   │   └── theme/
│   │       ├── arcade_colors.dart       # Neon color palette constants
│   │       └── arcade_theme.dart        # Typography, button styles, themes
│   ├── data/
│   │   ├── storage/
│   │   │   ├── hive_boxes.dart          # Box names and typed references
│   │   │   └── hive_registrar.dart      # Hive CE initialization & adapters
│   │   ├── models/
│   │   │   ├── player_profile.dart      # Hive model for user profile
│   │   │   ├── game_settings.dart       # Sound, difficulty, mode settings
│   │   │   └── game_result.dart         # Historical match records
│   │   └── repositories/
│   │       ├── player_repository.dart   # Profile CRUD operations
│   │       ├── settings_repository.dart # Preferences CRUD
│   │       └── history_repository.dart  # Bounded game results repository
│   ├── domain/
│   │   ├── name_normalizer.dart         # Pure string extraction & validation
│   │   ├── score_calculator.dart        # Accuracy & score computation
│   │   └── game_rules.dart              # Mode rules (Order vs Challenge)
│   ├── game/
│   │   ├── name_shooter_game.dart       # Main FlameGame implementation
│   │   ├── game_config.dart             # Difficulty speeds, caps, times
│   │   ├── game_state.dart              # Playing/Paused/GameOver enums
│   │   ├── components/
│   │   │   ├── letter_target.dart       # Moving letter target component
│   │   │   ├── crosshair.dart           # Touch-tracking aiming reticle
│   │   │   ├── gun_weapon.dart          # Bottom-anchored weapon & recoil
│   │   │   ├── bullet_tracer.dart       # Fast laser/projectile line
│   │   │   ├── muzzle_flash.dart        # Short-lived firing flash
│   │   │   ├── floating_score.dart      # +10 popup text component
│   │   │   └── hit_particles.dart       # Particle explosion on hit
│   │   └── systems/
│   │       ├── target_spawner.dart      # Controlled spawn manager
│   │       └── difficulty_scaler.dart   # Speed & timing round curves
│   ├── services/
│   │   ├── audio_service.dart           # FlameAudio wrapper + silent fallback
│   │   ├── haptic_service.dart          # Vibration & haptics wrapper
│   │   └── game_session_manager.dart    # Bridge between Flutter & Flame
│   ├── screens/
│   │   ├── registration_screen.dart     # First-time player name setup
│   │   ├── home_screen.dart             # Dashboard, play CTA, mode toggle
│   │   ├── game_screen.dart             # Hosts GameWidget & Flutter HUD
│   │   ├── result_screen.dart           # Post-match stats & replay
│   │   ├── history_screen.dart          # Match history listing
│   │   └── settings_screen.dart         # Preferences, difficulty, edit name
│   └── widgets/
│       ├── arcade_button.dart           # Reusable neon glowing button
│       ├── arcade_card.dart             # Glowing glassmorphic container
│       ├── letter_progress_bar.dart     # HUD letter chips display
│       └── pause_overlay.dart           # Translucent in-game pause menu
└── test/
    ├── unit/
    │   ├── name_normalizer_test.dart    # Normalization & validation tests
    │   ├── score_calculator_test.dart   # Accuracy & score tests
    │   └── difficulty_scaler_test.dart  # Difficulty curve tests
    └── widget/
        ├── registration_screen_test.dart
        ├── home_screen_test.dart
        └── settings_screen_test.dart
```

---

## 16. Final Development Roadmap

The development phase will be executed systematically in strict accordance with the priority order specified in `AGENTS.md`:

```
+-------------------------------------------------------------------------------+
| PHASE 1: FOUNDATION & STORAGE (P0)                                            |
| - Configure pubspec.yaml with Flame, Flame Audio, Hive CE, Google Fonts.      |
| - Update AndroidManifest.xml (portrait orientation lock, vibrate permission). |
| - Implement Hive CE models, boxes, and repositories with unit tests.          |
| - Build Name Normalizer pure functions with comprehensive unit tests.         |
+-------------------------------------------------------------------------------+
                                      │
                                      ▼
+-------------------------------------------------------------------------------+
| PHASE 2: REGISTRATION & HOME UI (P0)                                          |
| - Build Arcade Neon Design System (colors, buttons, cards, typography).       |
| - Implement RegistrationScreen with real-time validation and Hive save.       |
| - Implement HomeScreen with personalized greeting, high scores, and nav.      |
| - Verify splash / boot routing (First-time -> Reg; Returning -> Home).        |
+-------------------------------------------------------------------------------+
                                      │
                                      ▼
+-------------------------------------------------------------------------------+
| PHASE 3: CORE FLAME GAMEPLAY ENGINE (P0)                                      |
| - Implement NameShooterGame (FlameGame, World, Camera, lifecycle states).     |
| - Build LetterTarget component with vector rendering, delta-time drift, bounds|
| - Build TargetSpawner with active limits, lifetime timers, non-overlap logic. |
| - Implement Crosshair dragging, Weapon aiming, and single-target hit detection|
| - Implement Game Rules: Name Order vs Challenge letter evaluation.            |
+-------------------------------------------------------------------------------+
                                      │
                                      ▼
+-------------------------------------------------------------------------------+
| PHASE 4: HUD, SESSION LIFECYCLE & RESULTS (P0)                                |
| - Build GameHUD: score, lives, round, and reactive LetterProgressBar chips.   |
| - Implement PauseOverlay: cleanly stops Flame simulation, timers, & spawns.   |
| - Implement Round Progression: speed scaling and name loop reset.             |
| - Implement Game Over and ResultScreen with idempotent Hive persistence.      |
+-------------------------------------------------------------------------------+
                                      │
                                      ▼
+-------------------------------------------------------------------------------+
| PHASE 5: POLISH, AUDIO, SETTINGS & HISTORY (P1)                               |
| - Implement HistoryScreen (displaying last 100 matches, empty state).         |
| - Implement SettingsScreen (audio toggles, difficulty selector, edit name).   |
| - Implement AudioService with silent fallback and HapticService.              |
| - Add visual effects: Muzzle flash, gun recoil, particle bursts, +10 popups.  |
+-------------------------------------------------------------------------------+
                                      │
                                      ▼
+-------------------------------------------------------------------------------+
| PHASE 6: QUALITY ASSURANCE & RELEASE (P0 / P1)                                |
| - Execute full test suite: flutter test.                                      |
| - Run static analysis: flutter analyze.                                       |
| - Deploy and validate on connected Samsung Galaxy A14 5G hardware.            |
| - Build verified debug APK: flutter build apk --debug.                        |
+-------------------------------------------------------------------------------+
```

---

## 17. Conclusion & Next Steps

This analysis provides the complete architectural and operational plan for **Name Shooter**. The project requirements, mathematical mechanics, edge cases, risks, and implementation structures have been formally analyzed and documented.

**Status:** Ready to proceed to **Phase 1: Foundation & Storage**.  
*Awaiting user approval before modifying code or installing dependencies.*
