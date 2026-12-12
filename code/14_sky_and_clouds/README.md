# Step 14 - `14_sky_and_clouds`

Step 14 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** The sky, the horizon and drifting clouds.

**Start from:** copy the folder `13_placement_preview`. Then make these changes:

| File | Change |
| --- | --- |
| `editor.py` | changed |

The folder holds 6 files: `editor.py`, `main.py`, `menu.py`, `settings.py`, `support.py`, `timer.py`.

## Run this step

```
cd code/14_sky_and_clouds
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 43 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `editor.py` | top of the file | 1 | 0 |
| `editor.py` | `Editor.__init__` | 5 | 0 |
| `editor.py` | `Editor.event_loop` | 1 | 0 |
| `editor.py` | `Editor.display_sky` | 17 | 0 |
| `editor.py` | `Editor.display_clouds` | 6 | 0 |
| `editor.py` | `Editor.create_clouds` | 7 | 0 |
| `editor.py` | `Editor.startup_clouds` | 5 | 0 |
| `editor.py` | `Editor.run` | 1 | 1 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `13_placement_preview`. The step after is `15_grid_export`.
