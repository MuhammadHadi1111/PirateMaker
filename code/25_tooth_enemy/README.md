# Step 25 - `25_tooth_enemy`

Step 25 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** The tooth enemy that walks and turns.

**Start from:** copy the folder `24_shell_enemy`. Then make these changes:

| File | Change |
| --- | --- |
| `level.py` | changed |
| `sprites.py` | changed |

The folder holds 8 files: `editor.py`, `level.py`, `main.py`, `menu.py`, `settings.py`, `sprites.py`, `support.py`, `timer.py`.

## Run this step

```
cd code/25_tooth_enemy
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 37 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `sprites.py` | top of the file | 1 | 0 |
| `sprites.py` | `Tooth.__init__` | 8 | 1 |
| `sprites.py` | `Tooth.animate` | 5 | 0 |
| `sprites.py` | `Tooth.move` | 18 | 0 |
| `sprites.py` | `Tooth.update` | 3 | 0 |
| `level.py` | `Level.build_level` | 2 | 1 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `24_shell_enemy`. The step after is `26_damage_system`.
