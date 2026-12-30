# Pixel Pet

Two pixel cats for the [Ghostty](https://ghostty.org) terminal. They run along the bottom of the window and jump over each other, either continuously (clock) or only when your cursor moves.

## Install

1. Copy `pixel-pet.glsl` to `~/.config/ghostty/shaders/`.
2. Add these lines to your Ghostty config file (usually in `~/.config/ghostty/`):

```
custom-shader = shaders/pixel-pet.glsl
custom-shader-animation = true
```

3. Reload the config or restart Ghostty.

## Movement mode

In `pixel-pet.glsl`, find `MOVEMENT MODE` and keep one block uncommented. Comment out the other with `//`, otherwise the shader will not compile.

```glsl
// Clock mode (active): the cats run continuously
float dist = iTime * SPEED;
int stride = int(mod(floor(dist / STRIDE), 2.0));

// Cursor mode: the cats run only when the cursor moves
// float t = clamp((iTime - iTimeCursorChange) / STEP_T, 0.0, 1.0);
// float delta = (iCurrentCursor.x - iPreviousCursor.x) * GAIN;
// float dist = iCurrentCursor.x * GAIN
//            - clamp(delta, -MAX_STEP, MAX_STEP) * (1.0 - t);
// bool moving = t < 0.5 && iCurrentCursor.x != iPreviousCursor.x;
// int stride = moving ? 1 : 0;
```

The default is clock mode.

## Settings

`custom-shader` is the path to the shader, relative to the config file.

`custom-shader-animation` controls how often the shader is redrawn:

| Value | What happens with this shader |
|---|---|
| `true` | Smooth animation in the focused window. Recommended. |
| `always` | Also animates unfocused windows, using more GPU and battery. |
| `false` | Redraws only when the terminal changes, so the cats move in jumps; in cursor mode they can lag one move behind. |

## Customise

These constants are at the top of the shader:

| Constant | Effect |
|---|---|
| `SCALE` | Size of the cats |
| `SPEED`, `STRIDE` | Clock mode: running speed and distance per pose |
| `GAIN` | Cursor mode: distance travelled per cursor movement |
| `STEP_T` | Cursor mode: duration of each step, in seconds |
| `MAX_STEP` | Cursor mode: longest glide after a large cursor jump |
| `JUMP_H`, `JUMP_R` | Jump height, and how early the jump starts |

## Limitations

In cursor mode, the shader follows the cursor, not the keyboard. Arrow keys and program output can also move the cats, and pressing Enter can make them skip to a new position.
