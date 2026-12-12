# Step 5 - `05_canvas_tile`

Step 5 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** One grid cell can hold terrain, water, a coin or an enemy.

**Start from:** copy the folder `04_item_menu`. Then make these changes:

| File | Change |
| --- | --- |
| `editor.py` | changed |
| `settings.py` | changed |

The folder holds 4 files: `editor.py`, `main.py`, `menu.py`, `settings.py`.

## Run this step

```
cd code/05_canvas_tile
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 40 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `editor.py` | `Editor.__init__` | 2 | 0 |
| `editor.py` | `Editor.get_current_cell` | 11 | 0 |
| `editor.py` | `Editor.event_loop` | 1 | 0 |
| `editor.py` | `Editor.canvas_add` | 9 | 0 |
| `editor.py` | `CanvasTile` | 1 | 0 |
| `editor.py` | `CanvasTile.__init__` | 9 | 0 |
| `editor.py` | `CanvasTile.add_id` | 7 | 0 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `04_item_menu`. The step after is `06_tile_drawing`.
