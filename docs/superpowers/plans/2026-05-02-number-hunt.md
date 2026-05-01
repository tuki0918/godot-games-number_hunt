# Number Hunt Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a Godot 4.6.2 number-hunt time attack game for itch.io HTML5 release.

**Architecture:** Use one Godot UI scene with a focused main GDScript. Runtime-generated number buttons provide touch and mouse input, while the main script owns timing, target progression, placement, and restart flow.

**Tech Stack:** Godot 4.6.2, GDScript, Control/Button UI nodes, HTML5 export-ready project settings.

---

## File Structure

- Create `project.godot`: Godot project metadata and main scene setting.
- Create `scenes/Main.tscn`: UI root scene with labels, play area, start/result controls.
- Create `scripts/main.gd`: game state, random number generation, input handling, timer, feedback.
- Create `tests/static_project_check.sh`: shell smoke test for required files and key scene/script references.

## Task 1: Project Skeleton

**Files:**
- Create: `project.godot`
- Create: `scenes/Main.tscn`
- Create: `scripts/main.gd`
- Create: `tests/static_project_check.sh`

- [ ] **Step 1: Add the Godot project file**

Create `project.godot` with the application name, main scene path, and stretch settings for portrait-first browser play.

- [ ] **Step 2: Add the main scene**

Create `scenes/Main.tscn` with a `Control` root named `Main`, a header timer label, a target label, a play area, start button, result label, and restart button.

- [ ] **Step 3: Add a placeholder script**

Create `scripts/main.gd` extending `Control` with `_ready()` and node references.

- [ ] **Step 4: Add static project verification**

Create `tests/static_project_check.sh` to verify required files exist and the project points to `scenes/Main.tscn`.

- [ ] **Step 5: Run static verification**

Run: `bash tests/static_project_check.sh`

Expected: `Static project check passed`

## Task 2: Core Gameplay

**Files:**
- Modify: `scripts/main.gd`

- [ ] **Step 1: Implement run state**

Add `next_number`, `elapsed_time`, `running`, and `number_buttons` state.

- [ ] **Step 2: Implement start and restart**

Connect start and restart buttons to a `start_game()` method that clears prior buttons, resets state, hides result UI, and generates numbers 1 through 25.

- [ ] **Step 3: Implement number placement**

Generate 25 buttons in a 5x5 logical grid. Shuffle the numbers and cell order. Apply small jitter inside each cell so the layout feels like searching rather than a rigid board.

- [ ] **Step 4: Implement tap validation**

Correct taps remove the button and advance `next_number`. Wrong taps briefly flash the button red and leave the target unchanged.

- [ ] **Step 5: Implement completion**

After number 25, stop the timer, show the final time, and show the restart button.

## Task 3: Dot-Style Presentation

**Files:**
- Modify: `scripts/main.gd`
- Modify: `scenes/Main.tscn`

- [ ] **Step 1: Apply pixel-style theme overrides**

Use square button shapes, simple borders, high-contrast text, and no rounded-card visual treatment.

- [ ] **Step 2: Add correct and wrong feedback**

Correct taps create a short scale/fade tween before the number disappears. Wrong taps temporarily switch the button color to red.

- [ ] **Step 3: Verify responsive layout**

Use anchors and margins so the game fits portrait and desktop browser windows.

## Task 4: Verification

**Files:**
- Modify: `tests/static_project_check.sh`

- [ ] **Step 1: Expand static checks**

Verify `scripts/main.gd` contains `start_game`, `_on_number_pressed`, and `finish_game`.

- [ ] **Step 2: Run static verification**

Run: `bash tests/static_project_check.sh`

Expected: `Static project check passed`

- [ ] **Step 3: Optional Godot parse check**

If the `godot` command exists, run: `godot --headless --path . --quit`

Expected: Godot starts and exits without script parse errors.
