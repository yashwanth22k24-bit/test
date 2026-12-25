# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [4230ff5] - 2026-12-25 13:38:55 IST

- **Progression**: `6b2d742` --> `a1c3ed2` --> `4230ff5`
- **Old Commit Hash**: `6b2d742` (changelog commit: `a1c3ed2`)
- **New Commit Hash**: `4230ff5`
- **Timestamp (IST)**: `2026-12-25 13:38:55 IST`
- **Commit Message**: `feat(colorsense): complete offline emotion-learning, stories, games and release polish`

### Progression Summary
Completed the offline ColorSense enhancement suite (Color Buddy, 8 emotion characters, 10 branching stories, Everyday Feelings lessons, 5 games/quiz, Painting Studio, Journal, Rewards/Customization, and Parent reduced-motion + adult guide).
Added lifecycle-safe media/animation wrappers with explicit missing-asset fallbacks and updated Android/Web branding plus root and Source-Code READMEs.
Verified with flutter analyze (0 issues) and flutter test (35/35 passed); release APK (72.3 MB) and AAB (70.14 MB) remain untracked.

---

## [6b2d742] - 2026-12-24 14:19:50 IST

- **Progression**: `ea3d5ee` --> `4a6fcfd` --> `6b2d742`
- **Old Commit Hash**: `ea3d5ee`
- **New Commit Hash**: `6b2d742`
- **Timestamp (IST)**: `2026-12-24 14:19:50 IST`
- **Commit Message**: `test(step5): add end-to-end flow coverage and finalize README`

### Progression Summary
Added an end-to-end widget test walking Feel, animated Stories, Calm breathing, Parent summary and dark theme persistence.
Updated Source-Code/README.md with features, offline storage keys, commands and verification status including the blocked Android toolchain.
Final checks: flutter analyze found no issues, all 10 tests passed, and flutter build web --release --no-web-resources-cdn built build/web (42 files, 41,993,287 bytes).
Chrome screenshots across the build: assets/screenshots/01-scaffold.png, 02-feel-picker.png, 03-animated-story.png, 04-calm-breathing.png, 05-parent-summary.png, 06-dark-mode.png.

### Keylogger Report
setup/keylogger/Windows/check.ps1 reports BUILT no, RUNNING no (klog.exe missing), LATEST 2026-12-24__09-01-33.log 3.9KB unchanged.
The newest log predates all six milestones and contains no keystrokes from Step 5 verification.
Verification activity in Chrome used localhost:8080 with local CanvasKit flags; no new keylogger log was generated.
Keylogger binary and .log files stay excluded by .gitignore.

---

## [ea3d5ee] - 2026-12-24 14:08:52 IST

- **Progression**: `128d4f7` --> `8115764` --> `ea3d5ee`
- **Old Commit Hash**: `128d4f7`
- **New Commit Hash**: `ea3d5ee`
- **Timestamp (IST)**: `2026-12-24 14:08:52 IST`
- **Commit Message**: `feat(m6): add persisted light/dark theme toggle`

### Progression Summary
Added System/Light/Dark theme persistence in MoodRepository and MoodController, restoring the saved ThemeMode on startup.
Moved the Appearance theme chips to the top of the Parent View for quick switching between Material 3 light and dark palettes.
Added a widget test covering dark theme selection and persistence; flutter analyze found no issues and all 9 tests passed.
Captured assets/screenshots/06-dark-mode.png in Chrome after switching from light to dark, with the dark preference saved locally.

### Keylogger Report
Newest log setup/keylogger/Windows/logs/2026-12-24__09-01-33.log is unchanged; no newer log was written during M6.
It covers earlier prompt drafting and checkpoint replies rather than this milestone's code.
Appearance interaction in Chrome used mouse clicks on the Parent tab, Light/Dark chips and Load sample week at localhost:8080.
Keylogger binary and .log files stay excluded by .gitignore.

---

## [128d4f7] - 2026-12-24 13:15:13 IST

- **Progression**: `19cd426` --> `47edf5d` --> `128d4f7`
- **Old Commit Hash**: `19cd426`
- **New Commit Hash**: `128d4f7`
- **Timestamp (IST)**: `2026-12-24 13:15:13 IST`
- **Commit Message**: `feat(m5): add parent weekly emotional summary and charts`

### Progression Summary
Added WeeklySummary to aggregate the last 7 days of check-ins, dominant feeling and calm-activity completion rate.
Rebuilt the Parent tab with weekly stat tiles, a plain-language insight, coloured feeling bars and an appearance selector.
Added unit and widget tests for weekly aggregation and sample-week loading; flutter analyze found no issues and all 8 tests passed.
Captured assets/screenshots/05-parent-summary.png in Chrome showing the loaded sample week and all four feeling bars.

### Keylogger Report
Newest log setup/keylogger/Windows/logs/2026-12-24__09-01-33.log is unchanged; no newer log was written during M5.
It covers earlier prompt drafting and checkpoint replies rather than this milestone's code.
Parent screen interaction in Chrome used mouse clicks on the Parent tab and Load sample week button at localhost:8080.
Keylogger binary and .log files stay excluded by .gitignore.

---

## [19cd426] - 2026-12-24 13:06:52 IST

- **Progression**: `ebca387` --> `ca35be9` --> `19cd426`
- **Old Commit Hash**: `ebca387`
- **New Commit Hash**: `19cd426`
- **Timestamp (IST)**: `2026-12-24 13:06:52 IST`
- **Commit Message**: `feat(m4): add guided balloon breathing and calm activity tracking`

### Progression Summary
Built the Calm Corner with a looping balloon animation, breathing phase prompt, breath counter and start/pause control.
Added the I did it! action that marks the most recent check-in's activity completed in offline storage and shows a confirmation message.
Added a widget test covering starting breathing and saving completion; flutter analyze found no issues and all 5 tests passed.
Captured assets/screenshots/04-calm-breathing.png in Chrome while the breathing activity was active.

### Keylogger Report
Newest log setup/keylogger/Windows/logs/2026-12-24__09-01-33.log is unchanged; no newer log was written during M4.
It covers earlier prompt drafting and checkpoint replies rather than this milestone's code.
Calm screen interaction in Chrome used mouse clicks on the Calm tab and Start breathing button at localhost:8080.
Keylogger binary and .log files stay excluded by .gitignore.

---

## [ebca387] - 2026-12-24 12:44:09 IST

- **Progression**: `dc88ec1` --> `bbe4a61` --> `ebca387`
- **Old Commit Hash**: `dc88ec1`
- **New Commit Hash**: `ebca387`
- **Timestamp (IST)**: `2026-12-24 12:44:09 IST`
- **Commit Message**: `feat(m3): add animated feeling stories and coping tips`

### Progression Summary
Added four three-scene stories keyed to joy, anger, fear and sadness, each with a short coping tip and asset-free looping animations.
Wired the Feel colour choice into the Stories tab with scene dots, next-scene controls, a gentle-idea card and a Try a calm activity action.
Extended the widget test to walk through all scenes to the coping tip; flutter analyze found no issues and all 4 tests passed.
Captured assets/screenshots/03-animated-story.png in Chrome showing The Rainy Cloud animated story scene.

### Keylogger Report
Newest log setup/keylogger/Windows/logs/2026-12-24__09-01-33.log is unchanged; no newer log was written during M3.
It covers earlier prompt drafting and checkpoint replies rather than this milestone's code.
Story navigation in Chrome was driven by mouse clicks at localhost:8080, not typed keyboard input.
Keylogger binary and .log files stay excluded by .gitignore.

---

## [dc88ec1] - 2026-12-24 12:12:19 IST

- **Progression**: `4a1c114` --> `8a58a73` --> `dc88ec1`
- **Old Commit Hash**: `4a1c114`
- **New Commit Hash**: `dc88ec1`
- **Timestamp (IST)**: `2026-12-24 12:12:19 IST`
- **Commit Message**: `feat(m2): add interactive colour picker and mood logging`

### Progression Summary
Made the four colour bubbles interactive so tapping one records an offline check-in via MoodController.
Added an animated celebration card with a Watch a story action linked to the Stories tab, plus a Today's check-ins chip strip.
Added a widget test for tapping a colour and logging a check-in; flutter analyze found no issues and all 4 tests passed.
Captured assets/screenshots/02-feel-picker.png in Chrome after logging Joy.

### Keylogger Report
Newest log setup/keylogger/Windows/logs/2026-12-24__09-01-33.log is unchanged; no newer log was written during M2.
It covers earlier prompt drafting and checkpoint replies rather than this milestone's code.
The screenshot interaction was a mouse click on the Joy colour bubble in Chrome at localhost:8080, not typed keyboard input.
Keylogger binary and .log files stay excluded by .gitignore.

---

## [4a1c114] - 2026-12-24 11:09:35 IST

- **Progression**: `2d15906` --> `ed524d4` --> `4a1c114`
- **Old Commit Hash**: `2d15906`
- **New Commit Hash**: `4a1c114`
- **Timestamp (IST)**: `2026-12-24 11:09:35 IST`
- **Commit Message**: `feat(m1): add ColorSense shell, Material 3 themes and offline mood state`

### Progression Summary
Wired a four-destination bottom navigation bar and centered responsive shell for Feel, Stories, Calm and Parent.
Expanded Material 3 light and dark themes, child-sized feeling bubbles and MoodController with offline SharedPreferences load, save, add, activity completion and clear actions.
Added repository and widget tests (3 passing) and confirmed flutter analyze found no issues.
Captured assets/screenshots/01-scaffold.png from Chrome on port 8080 showing the shell and colour bubbles.

### Keylogger Report
Newest log setup/keylogger/Windows/logs/2026-12-24__09-01-33.log is unchanged; no newer log was written during M1.
That log covers earlier prompt drafting and checkpoint replies in VS Code and Chrome rather than this milestone's code.
M1 was implemented directly in Source-Code/ while Chrome displayed the app at localhost:8080.
The keylogger binary and .log files remain excluded by .gitignore.

---

## [2d15906] - 2026-12-24 10:56:35 IST

- **Progression**: `47a2218` --> `c17ba96` --> `2d15906`
- **Old Commit Hash**: `47a2218`
- **New Commit Hash**: `2d15906`
- **Timestamp (IST)**: `2026-12-24 10:56:35 IST`
- **Commit Message**: `feat: scaffold ColorSense Flutter project and offline skeleton`

### Progression Summary
Created the Flutter app in Source-Code/ with package id com.example.colorsense for Android and web.
Added the planned lib/ skeleton with Material 3 theme, feeling and mood-entry models, offline SharedPreferences repository, mood controller, bottom navigation and four screen stubs.
Added shared_preferences and confirmed flutter analyze found no issues and flutter test passed.
No login, backend or network dependency was introduced; android/local.properties and build output stay ignored.

### Keylogger Report
Newest log setup/keylogger/Windows/logs/2026-12-24__09-01-33.log still covers earlier prompt drafting and checkpoint replies in VS Code and Chrome.
No newer log file was written during the Flutter project scaffolding.
Project files were generated by flutter create after installing the Flutter SDK locally under C:/Users/yashw/flutter.
The keylogger binary and .log files remain excluded from Git by .gitignore.

---

## [47a2218] - 2026-12-24 10:28:20 IST

- **Progression**: `02d8e44` --> `8db923b` --> `47a2218`
- **Old Commit Hash**: `02d8e44`
- **New Commit Hash**: `47a2218`
- **Timestamp (IST)**: `2026-12-24 10:28:20 IST`
- **Commit Message**: `chore: add ColorSense plan and baseline scaffolding`

### Progression Summary
Added IMPLEMENTATION_PLAN.md for ColorSense, an offline emotional-literacy app for young children using colours, animated stories, calming activities and weekly parent summaries.
Defined four bottom-navigation screens, M1 to M6 milestones, Material 3 light and dark themes, shared_preferences persistence, and six Chrome screenshot checkpoints.
Committed the root opencode command config and the setup/keylogger/ scaffolding (build, run and check scripts, C++ source and logs/.gitkeep).
Left Common-Template/ uncommitted so its nested .git directory does not create a broken gitlink on origin.

### Keylogger Report
Newest log setup/keylogger/Windows/logs/2026-12-24__09-01-33.log covers VS Code and Chrome activity while the common prompt was drafted and checked.
It records prompt edits in PROMPT.md, copying prompt text into the chat, and typing yes and commit checkpoint replies.
No Flutter application code appears in the captured log; the keylogger source and scripts are part of this commit while log files and klog_main.exe stay ignored.

---

## [02d8e44] - 2026-12-24 09:44:15 IST

- **Progression**: `394c0f3` --> `02d8e44`
- **Old Commit Hash**: `394c0f3`
- **New Commit Hash**: `02d8e44`
- **Timestamp (IST)**: `2026-12-24 09:44:15 IST`
- **Commit Message**: `chore(template): add baseline template files`

### Progression Summary
Added the baseline Common-Template project files directly to the repository root without its nested .git directory.
Included .gitignore, CHANGELOG.md, PROMPT.md, opencode.json, Source-Code/, apk/, assets/, and the setup/ commit-agent wiring.
Excluded Common-Template/, duplicate root opencode, existing outer README.md, and all setup/keylogger/ files per user instructions.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
