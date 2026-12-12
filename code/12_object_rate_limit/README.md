# Step 12 - `12_object_rate_limit`

Step 12 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** A time limit between two placements.

**Start from:** copy the folder `11_canvas_objects`. Then make these changes:

| File | Change |
| --- | --- |
| `timer.py` | new file |
| `editor.py` | changed |

The folder holds 6 files: `editor.py`, `main.py`, `menu.py`, `settings.py`, `support.py`, `timer.py`.

## Run this step

```
cd code/12_object_rate_limit
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 35 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `timer.py` | the whole file | 16 | 0 |
| `editor.py` | top of the file | 1 | 0 |
| `editor.py` | `Editor.__init__` | 1 | 0 |
| `editor.py` | `Editor.mouse_on_object` | 4 | 0 |
| `editor.py` | `Editor.canvas_add` | 8 | 6 |
| `editor.py` | `Editor.canvas_remove` | 4 | 0 |
| `editor.py` | `Editor.run` | 1 | 0 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `11_canvas_objects`. The step after is `13_placement_preview`.
