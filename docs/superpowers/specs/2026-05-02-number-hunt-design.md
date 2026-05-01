# Number Hunt Design

## Goal

Build a small Godot 4.6.2 game for itch.io where the player finds numbers on screen and taps them in ascending order as fast as possible.

## Target

- Engine: Godot 4.6.2
- Device baseline: Apple Intel development machine
- Publish target: itch.io HTML5 export
- Play style: smartphone portrait first, desktop browser compatible through mouse clicks

## Core Loop

1. The title screen shows the game name and a start button.
2. Starting a run creates numbers 1 through 25 in random positions.
3. The player taps or clicks the current target number.
4. Correct taps remove that number, advance the target, and update the display.
5. Wrong taps briefly flash the tapped number red.
6. When 25 is cleared, the game stops the timer and shows the final time.
7. The player can restart immediately.

## Visual Direction

The game uses a simple dot-style presentation:

- Pixel-style text rendering through nearest-neighbor filtering.
- Dark playfield with high-contrast numbered tiles.
- Square-ish UI elements with small borders.
- Minimal animation: correct number pop/fade, wrong number red flash.

## Architecture

The project will use one main scene built with Godot UI nodes. UI nodes are a good fit because they handle touch, mouse input, anchoring, and browser resizing without custom hit testing.

The main script owns game state:

- `next_number`: the number the player must tap next.
- `elapsed_time`: current run time in seconds.
- `running`: whether the timer is active.
- `number_buttons`: button instances for the active run.

Number buttons are generated at runtime inside a play area. Placement is randomized within a portrait-safe region and avoids obvious overlap by using a fixed 5x5 logical grid with randomized cell order and jitter inside each cell.

## Error Handling

There are no network or save dependencies in the first version. Input mistakes are handled as gameplay feedback only. Restarting clears all generated buttons and starts a new run.

## Testing

Verification will focus on:

- Godot project parses without script syntax errors.
- Main scene is configured as the project entry point.
- The game can be run locally in Godot if the `godot` command is available.
- Manual browser export testing can be done later once export templates are installed.

## Scope

Included in the first version:

- Title/start state
- 1 to 25 randomized number hunt
- Timer
- Correct/wrong tap feedback
- Clear result screen
- Restart
- Dot-style visual treatment

Excluded from the first version:

- Online leaderboard
- Audio
- Persistent best time
- Multiple difficulty modes
- Ads or monetization
