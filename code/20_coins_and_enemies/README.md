# Step 20 - `20_coins_and_enemies`

Step 20 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** Coins, enemies and the layer order.

**Start from:** copy the folder `19_animated_water`. Then make these changes:

| File | Change |
| --- | --- |
| `level.py` | changed |
| `main.py` | changed |
| `sprites.py` | changed |

The folder holds 8 files: `editor.py`, `level.py`, `main.py`, `menu.py`, `settings.py`, `sprites.py`, `support.py`, `timer.py`.

## Run this step

```
cd code/20_coins_and_enemies
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 46 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `sprites.py` | `Spikes` | 1 | 0 |
| `sprites.py` | `Spikes.__init__` | 2 | 0 |
| `sprites.py` | `Tooth` | 1 | 0 |
| `sprites.py` | `Tooth.__init__` | 7 | 0 |
| `sprites.py` | `Shell` | 1 | 0 |
| `sprites.py` | `Shell.__init__` | 10 | 0 |
| `level.py` | top of the file | 1 | 1 |
| `level.py` | `Level.__init__` | 1 | 0 |
| `level.py` | `Level.build_level` | 12 | 0 |
| `main.py` | top of the file | 1 | 0 |
| `main.py` | `Main.imports` | 4 | 0 |
| `main.py` | `Main.switch` | 5 | 1 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `19_animated_water`. The step after is `21_player_movement`.
