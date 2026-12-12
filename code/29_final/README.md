# Step 29 - `29_final`

Step 29 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** Pause with `P`, frame rate with `F3`, fullscreen with `F11`.

**Start from:** copy the folder `28_sound`. Then make these changes:

| File | Change |
| --- | --- |
| `main.py` | changed |
| `editor.py` | changed |

The folder holds 8 files: `editor.py`, `level.py`, `main.py`, `menu.py`, `settings.py`, `sprites.py`, `support.py`, `timer.py`.

## Run this step

```
cd code/29_final
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 53 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `editor.py` | `Editor.pan_input` | 3 | 1 |
| `editor.py` | `Editor.menu_click` | 2 | 1 |
| `main.py` | top of the file | 1 | 1 |
| `main.py` | `Main.__init__` | 6 | 0 |
| `main.py` | `Main.extra_keys` | 9 | 0 |
| `main.py` | `Main.toggle_display_mode` | 10 | 0 |
| `main.py` | `Main.draw_pause` | 6 | 0 |
| `main.py` | `Main.draw_fps` | 4 | 0 |
| `main.py` | `Main.run` | 12 | 3 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `28_sound`. This is the last step. The finished game is also in `code/levelloom.py`.
