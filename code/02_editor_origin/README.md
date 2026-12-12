# Step 2 - `02_editor_origin`

Step 2 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** The origin point and the grid lines.

**Start from:** copy the folder `01_project_setup`. Then make these changes:

| File | Change |
| --- | --- |
| `editor.py` | changed |
| `settings.py` | changed |

The folder holds 3 files: `editor.py`, `main.py`, `settings.py`.

## Run this step

```
cd code/02_editor_origin
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 41 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `settings.py` | top of the file | 0 | 3 |
| `editor.py` | top of the file | 3 | 0 |
| `editor.py` | `Editor.__init__` | 7 | 2 |
| `editor.py` | `Editor.event_loop` | 1 | 0 |
| `editor.py` | `Editor.pan_input` | 13 | 0 |
| `editor.py` | `Editor.draw_tile_lines` | 14 | 0 |
| `editor.py` | `Editor.run` | 3 | 1 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `01_project_setup`. The step after is `03_custom_cursor`.
