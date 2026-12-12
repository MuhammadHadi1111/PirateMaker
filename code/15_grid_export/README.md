# Step 15 - `15_grid_export`

Step 15 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** Turn the drawn cells into the level grid. Enter does nothing yet.

**Start from:** copy the folder `14_sky_and_clouds`. Then make these changes:

| File | Change |
| --- | --- |
| `editor.py` | changed |

The folder holds 6 files: `editor.py`, `main.py`, `menu.py`, `settings.py`, `support.py`, `timer.py`.

## Run this step

```
cd code/15_grid_export
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 52 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `editor.py` | `Editor.get_current_cell` | 2 | 2 |
| `editor.py` | `Editor.create_grid` | 40 | 0 |
| `editor.py` | `CanvasTile.__init__` | 2 | 2 |
| `editor.py` | `CanvasTile.add_id` | 4 | 1 |
| `editor.py` | `CanvasTile.get_water` | 2 | 0 |
| `editor.py` | `CanvasTile.get_terrain` | 2 | 0 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `14_sky_and_clouds`. The step after is `16_draw_order_fix`.
