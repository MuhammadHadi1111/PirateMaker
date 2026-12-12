# Step 16 - `16_draw_order_fix`

Step 16 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** Fix the draw order of terrain and water. Enter still does nothing.

**Start from:** copy the folder `15_grid_export`. Then make these changes:

| File | Change |
| --- | --- |
| `editor.py` | changed |

The folder holds 6 files: `editor.py`, `main.py`, `menu.py`, `settings.py`, `support.py`, `timer.py`.

## Run this step

```
cd code/16_draw_order_fix
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 8 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `editor.py` | `Editor.__init__` | 4 | 2 |
| `editor.py` | `Editor.canvas_add` | 2 | 1 |
| `editor.py` | `Editor.draw_level` | 2 | 1 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `15_grid_export`. The step after is `17_scene_transition`.
