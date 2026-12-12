# Step 7 - `07_terrain_neighbors`

Step 7 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** Terrain images that match their neighbors, letters A to H.

**Start from:** copy the folder `06_tile_drawing`. Then make these changes:

| File | Change |
| --- | --- |
| `support.py` | new file |
| `editor.py` | changed |
| `main.py` | changed |

The folder holds 5 files: `editor.py`, `main.py`, `menu.py`, `settings.py`, `support.py`.

## Run this step

```
cd code/07_terrain_neighbors
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 43 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `support.py` | the whole file | 18 | 0 |
| `editor.py` | `Editor.__init__` | 2 | 1 |
| `editor.py` | `Editor.check_neighbors` | 14 | 0 |
| `editor.py` | `Editor.canvas_add` | 1 | 0 |
| `editor.py` | `Editor.draw_level` | 3 | 3 |
| `main.py` | top of the file | 1 | 0 |
| `main.py` | `Main.__init__` | 2 | 1 |
| `main.py` | `Main.imports` | 2 | 0 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `06_tile_drawing`. The step after is `08_water_tiles`.
