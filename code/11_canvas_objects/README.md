# Step 11 - `11_canvas_objects`

Step 11 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** Objects you can place and drag, such as palms and the player.

**Start from:** copy the folder `10_tile_deletion`. Then make these changes:

| File | Change |
| --- | --- |
| `editor.py` | changed |
| `support.py` | changed |

The folder holds 5 files: `editor.py`, `main.py`, `menu.py`, `settings.py`, `support.py`.

## Run this step

```
cd code/11_canvas_objects
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 80 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `support.py` | `import_folder` | 1 | 1 |
| `support.py` | `import_folder_dict` | 1 | 1 |
| `editor.py` | `Editor.__init__` | 14 | 0 |
| `editor.py` | `Editor.imports` | 2 | 1 |
| `editor.py` | `Editor.event_loop` | 1 | 0 |
| `editor.py` | `Editor.pan_input` | 2 | 0 |
| `editor.py` | `Editor.canvas_add` | 16 | 8 |
| `editor.py` | `Editor.object_drag` | 11 | 0 |
| `editor.py` | `Editor.draw_level` | 1 | 0 |
| `editor.py` | `Editor.run` | 1 | 0 |
| `editor.py` | `CanvasObject` | 1 | 0 |
| `editor.py` | `CanvasObject.__init__` | 10 | 0 |
| `editor.py` | `CanvasObject.start_drag` | 3 | 0 |
| `editor.py` | `CanvasObject.drag` | 3 | 0 |
| `editor.py` | `CanvasObject.drag_end` | 3 | 0 |
| `editor.py` | `CanvasObject.animate` | 5 | 0 |
| `editor.py` | `CanvasObject.pan_pos` | 2 | 0 |
| `editor.py` | `CanvasObject.update` | 3 | 0 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `10_tile_deletion`. The step after is `12_object_rate_limit`.
