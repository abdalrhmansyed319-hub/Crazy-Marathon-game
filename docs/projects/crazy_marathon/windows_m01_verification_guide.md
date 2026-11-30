# CRAZY MARATHON — Windows M01 Verification Guide

**Purpose:** hand off the unverified M01 graybox build to a Windows development machine for import, automated profile checks, and manual runtime verification.<br>
**Status:** verification pending; M01 is **not accepted or marked complete**.<br>
**Target editor:** Godot 4.7.2-stable, standard/non-.NET, Windows x86_64.<br>
**Project root:** `game/`; **entry scene:** `res://scenes/main/race_test_course.tscn`.

## 1. Get the handoff branch and record the build

Use the existing CRAZY MARATHON repository checkout and the branch `arena/ebf99984-crazy-marathon-game`. Do not switch branches, merge, or push to `main`.

From PowerShell at the repository root:

```powershell
git fetch origin
git switch arena/ebf99984-crazy-marathon-game
git pull --ff-only origin arena/ebf99984-crazy-marathon-game
git status --short --branch
git rev-parse HEAD
```

Record the full `git rev-parse HEAD` output with the test results. Confirm the worktree is clean before testing; if you have local changes, preserve them and ask the project owner before cleaning, reverting, or changing branches.

## 2. Verify the exact Godot version

Install/open the **standard, non-.NET Godot 4.7.2-stable Windows x86_64 editor** and matching 4.7.2 export templates if needed. In the editor, check **Help → About Godot** and record the displayed version/build. Do not save this project from another Godot minor/patch version during the handoff.

`game/project.godot` advertises the Godot feature level `4.7`, and the project README pins the intended patch to `4.7.2-stable`. The feature tag is a major/minor compatibility tag; it does not by itself enforce the `.2` patch. The editor's About dialog is the verification for the exact patch.

## 3. Open and import the project

1. In Project Manager, choose **Import** / **Import Existing Project** and select the repository's `game/project.godot`. Do not create a new project in the repository root.
2. Open the project and allow the initial filesystem scan/import to finish before running anything.
3. Review the editor's **Output** and **Debugger** panels. Record any parse, load, missing-resource, or import errors before attempting a fix.
4. This handoff contains built-in primitive geometry and text Godot resources (`.tscn`, `.tres`, `.gd`); it does not include external textures, models, audio, fonts, or add-ons that need a separate downloader. Godot may create its normal `game/.godot/` cache; it is generated and must not be committed.
5. Confirm `Project → Project Settings → Application → Run → Main Scene` resolves to `res://scenes/main/race_test_course.tscn`, matching `run/main_scene` in `game/project.godot`.

Do not add final art, assets, plugins, or gameplay while doing this verification. If an import error appears, capture it and stop to report the failing path rather than substituting a guessed file.

## 4. Run engine-independent checks

These checks do not need Godot. From the repository root:

```powershell
py game/tests/validate_scene_resources.py
```

If the Python launcher is unavailable but `python` is installed, use `python game/tests/validate_scene_resources.py`. Record the command, output, Python version, and exit code.

The handoff workspace previously passed gdtoolkit 4.5.0 parsing/linting/format checks on 20 GDScript files. Those are static checks only; gdtoolkit is not a Godot engine or runtime test. They may be repeated on Windows only if gdtoolkit is installed there.

## 5. Run the Godot profile test script

Close the GUI editor before running the headless import/test commands to avoid two processes importing the same project at once. In PowerShell, set paths to the installed **console** executable and project directory (adjust the Godot path as needed):

```powershell
$Godot = "C:\Godot\Godot_v4.7.2-stable_win64_console.exe"
$Project = (Resolve-Path ".\game").Path

& $Godot --headless --editor --path $Project --quit
$ImportExitCode = $LASTEXITCODE
if ($ImportExitCode -ne 0) { throw "Headless editor import failed: $ImportExitCode" }

& $Godot --headless --path $Project --script "res://tests/run_all.gd"
$TestExitCode = $LASTEXITCODE
if ($TestExitCode -ne 0) { throw "Godot profile tests failed: $TestExitCode" }
```

Expected success output from the current suite is `Tests: 8 assertions, 0 failures`, with process exit code `0`. Record the actual output and exit code, including warnings. `run_all.gd` currently tests profile validation only (movement, race rules, and throwable data); it is **not** an integration test for the scene, movement, physics, or race flow. A pass does not accept M01 by itself.

If the editor/import step reports errors, do not interpret a later test failure as a profile bug until import/class registration is fixed. Keep the complete console output.

## 6. Run the main race scene

Open the project in the Godot editor and press **F5 / Run Project**. This should run the configured main scene. If prompted to select a main scene, stop and record the prompt rather than silently choosing a different scene. Use **F6** only for a current-scene check after confirming the intended scene is open.

The HUD is the control reference. Keyboard/mouse bindings are WASD, mouse look, Shift sprint, Space jump, Ctrl slide, Q Bump, E interact/pickup/throw, Esc pause, and R restart. Controller bindings are also present in the InputMap (left stick move, right stick look, trigger sprint, south jump, east slide, left shoulder Bump, west interact, Start pause, Back restart).

### A. Launch, countdown, pause, and restart

- Confirm the runner, course, camera, HUD, and countdown appear without errors. Capture the initial view and HUD.
- During the three-second countdown, try movement and action inputs. The runner should remain at the start until `GO!`; the camera may still be aimed.
- During the run, press Esc / controller Start. Confirm the HUD shows `PAUSED`, movement and race time stop, and the cursor is visible. Press it again and verify the race resumes and mouse capture returns.
- Press R / controller Back at the start, while running, while paused, and after a terminal state as practical. Confirm the scene reloads at the start and the countdown restarts. Record any cursor, pause, or duplicate-runner issue.

### B. Movement and camera

- At `GO!`, test forward/back/strafe and diagonals, then hold Shift. Verify camera-relative movement after orbiting the mouse/right stick; the runner should travel in the direction indicated by the view and turn toward its travel direction.
- Test camera follow, pitch limits, spring-arm obstruction near the blockout towers, mouse release/capture, and controller stick response if a controller is available.
- Record controls that feel reversed, inconsistent, lagged, or blocked. Do not infer target frame-rate performance from an editor preview.

### C. Jumping and sliding

- Approach the yellow hurdle at speed and use Space. Verify takeoff, landing, and that the runner can continue; repeat several attempts and record success/attempt count.
- Build speed before pressing Ctrl at the red low gate. Sliding is speed-gated; pressing Ctrl while stationary is expected not to start a slide. Verify the capsule and placeholder visual lower, pass under the beam, and return to standing only after clearance.
- Try to end a slide beneath the beam and move out in both directions. Record any clipping, inability to stand, or softlock. This is a critical failure if reproducible.

### D. Bump and prop pickup/throw

- Face the crate and press Q within short range. Confirm the crate receives a forward impulse when in range and that repeated presses are limited by cooldown. The scene has only one runner, so it cannot verify runner-versus-runner knockback.
- The code currently has a windup timer but no visual/audio windup tell, recovery presentation, cooldown HUD, or whiff speed penalty. Record their absence; do not report a fully telegraphed or balanced Bump as verified.
- Aim the camera at the crate within its configured pickup range and press E. Confirm it attaches to the hold socket. Press E again; confirm it is released, moves in the aimed direction, collides with the world again, and can be picked up again.
- Note that damage, durability, and direct projectile knockback are not implemented. Record any physics warnings, self-collision, crate tunneling, or a prop that cannot be released.

### E. Moving platform and route

- Reach the gap after the slide gate. Observe the moving platform at both ends of its path and test boarding, riding, and leaving it safely. Attempt the narrow fixed bridge as the alternate route.
- Repeat after a fall/restart to sample different platform phases. Record whether the landing surfaces are visible and reachable, whether the moving body carries the runner, and every fall that appears caused by platform collision/timing.
- This tests graybox physics and readability only; it is not evidence that route risk/reward or final level design is accepted.

### F. Checkpoint and fall recovery

- Fall off the course before reaching the checkpoint. Confirm the runner returns to the start checkpoint with no residual launch velocity.
- Continue through the checkpoint trigger after the gap (the trigger has no dedicated visible marker in this graybox). Fall off again beyond it and confirm the runner returns near the checkpoint spawn, facing back toward the course.
- Repeat each recovery twice. Record approximate location, whether the checkpoint activated, landing/respawn stability, and any repeated loop or softlock.

### G. Timeout and finish

- **Timeout:** the shipped rule profile is 180 seconds. For an unchanged-handoff check, leave the race running until the timer expires; verify `TIME UP`, input lock, and R / Back restart. This takes three minutes. If a shorter timeout is necessary, use a disposable copy of the repository outside the handoff checkout, change only the copy's rule profile to a short test value, record that deviation, and discard the copy afterward. Never leave temporary test values in the handoff branch.
- **Finish:** from a clean restart, follow the course past the arch and cross the finish trigger while the race is active. Verify `FINISH!`, final time, stopped timer/control lock, and restart. Repeat from a checkpoint recovery. Record if the trigger is missed or can activate before `GO!`.
- Confirm timeout/finish do not masquerade as normal gameplay, and that restart always returns to the entry scene.

## 7. Capture evidence and report defects

Create an evidence folder outside the repository, for example `C:\Temp\CrazyMarathon-M01-evidence\`. Do not commit screenshots, logs, Godot cache, or machine-specific exports without approval.

For each run record:

- Date/time, tester, repository branch, full commit hash, Godot About version/build, Windows version, CPU, GPU/driver, RAM, display resolution, input device, and whether the editor or exported build was used.
- Python preflight result, headless import result, exact profile-suite output/exit code, and manual test checklist status: **Pass / Fail / Blocked / Not run**.
- Screenshot PNGs using names such as `M01-01-launch.png`, `M01-02-slide-gate.png`, `M01-03-gap.png`, `M01-04-checkpoint.png`, and `M01-05-finish.png`. Use Windows Snipping Tool (`Win+Shift+S`) or another capture method; include enough screen context to identify the scene and HUD.
- Copy relevant Godot **Output**/**Debugger** messages, the command used, and the full stack trace. For each defect, record steps to reproduce, expected vs observed, frequency, screenshot/log filename, and severity. Keep raw evidence unchanged.

Do not fix bugs directly in the verification checkout unless the project owner asks. Report findings on this handoff branch and leave `origin/main` untouched.

## 8. Acceptance boundary

This guide is a verification plan, not evidence that any test passed. Static parsing/linting and resource preflight do not establish engine import, scene loading, or playability. M01 remains **unverified and not accepted** until the exact-version import, profile test, manual critical path, and review of all recorded issues are completed. Do not mark M01 complete or start M02 from this handoff alone.
