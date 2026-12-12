# Step 17 - `17_scene_transition`

Step 17 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** The round wipe and the first switch to a level.

**Start from:** copy the folder `16_draw_order_fix`. Then make these changes:

| File | Change |
| --- | --- |
| `level.py` | new file |
| `editor.py` | changed |
| `main.py` | changed |

The folder holds 7 files: `editor.py`, `level.py`, `main.py`, `menu.py`, `settings.py`, `support.py`, `timer.py`.

## Run this step

```
cd code/17_scene_transition
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 59 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `level.py` | the whole file | 18 | 0 |
| `editor.py` | `Editor.__init__` | 2 | 1 |
| `editor.py` | `Editor.event_loop` | 2 | 0 |
| `main.py` | top of the file | 2 | 0 |
| `main.py` | `Main.__init__` | 3 | 1 |
| `main.py` | `Main.toggle` | 2 | 0 |
| `main.py` | `Main.switch` | 4 | 0 |
| `main.py` | `Main.run` | 5 | 1 |
| `main.py` | `Transition` | 1 | 0 |
| `main.py` | `Transition.__init__` | 9 | 0 |
| `main.py` | `Transition.display` | 11 | 0 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `16_draw_order_fix`. The step after is `18_level_terrain_player`.
