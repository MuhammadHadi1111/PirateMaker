# Step 4 - `04_item_menu`

Step 4 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** The item menu with clickable buttons.

**Start from:** copy the folder `03_custom_cursor`. Then make these changes:

| File | Change |
| --- | --- |
| `menu.py` | new file |
| `editor.py` | changed |
| `settings.py` | changed |

The folder holds 4 files: `editor.py`, `main.py`, `menu.py`, `settings.py`.

## Run this step

```
cd code/04_item_menu
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 91 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `settings.py` | top of the file | 2 | 0 |
| `menu.py` | the whole file | 72 | 0 |
| `editor.py` | top of the file | 1 | 0 |
| `editor.py` | `Editor.__init__` | 2 | 0 |
| `editor.py` | `Editor.event_loop` | 2 | 0 |
| `editor.py` | `Editor.selection_hotkeys` | 7 | 0 |
| `editor.py` | `Editor.menu_click` | 3 | 0 |
| `editor.py` | `Editor.run` | 2 | 1 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `03_custom_cursor`. The step after is `05_canvas_tile`.
