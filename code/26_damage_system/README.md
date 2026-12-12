# Step 26 - `26_damage_system`

Step 26 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** Damage and a short time with no damage.

**Start from:** copy the folder `25_tooth_enemy`. Then make these changes:

| File | Change |
| --- | --- |
| `level.py` | changed |
| `sprites.py` | changed |

The folder holds 8 files: `editor.py`, `level.py`, `main.py`, `menu.py`, `settings.py`, `sprites.py`, `support.py`, `timer.py`.

## Run this step

```
cd code/26_damage_system
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 21 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `sprites.py` | `Spikes.__init__` | 1 | 0 |
| `sprites.py` | `Tooth.__init__` | 1 | 0 |
| `sprites.py` | `Tooth.animate` | 1 | 0 |
| `sprites.py` | `Pearl.__init__` | 1 | 0 |
| `sprites.py` | `Player.__init__` | 2 | 0 |
| `sprites.py` | `Player.damage` | 4 | 0 |
| `sprites.py` | `Player.animate` | 5 | 0 |
| `sprites.py` | `Player.update` | 1 | 0 |
| `level.py` | `Level.get_damage` | 4 | 0 |
| `level.py` | `Level.run` | 1 | 0 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `25_tooth_enemy`. The step after is `27_level_background`.
