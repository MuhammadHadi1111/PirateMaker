# Step 10 - `10_tile_deletion`

Step 10 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** Remove a tile with the right mouse button.

**Start from:** copy the folder `09_animations`. Then make these changes:

| File | Change |
| --- | --- |
| `editor.py` | changed |

The folder holds 5 files: `editor.py`, `main.py`, `menu.py`, `settings.py`, `support.py`.

## Run this step

```
cd code/10_tile_deletion
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 22 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `editor.py` | `Editor.event_loop` | 1 | 0 |
| `editor.py` | `Editor.canvas_remove` | 9 | 0 |
| `editor.py` | `CanvasTile.__init__` | 1 | 0 |
| `editor.py` | `CanvasTile.remove_id` | 8 | 0 |
| `editor.py` | `CanvasTile.check_content` | 3 | 0 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `09_animations`. The step after is `11_canvas_objects`.
