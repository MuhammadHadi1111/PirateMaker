# Step 21 - `21_player_movement`

Step 21 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** Movement, gravity and collision.

**Start from:** copy the folder `20_coins_and_enemies`. Then make these changes:

| File | Change |
| --- | --- |
| `level.py` | changed |
| `main.py` | changed |
| `sprites.py` | changed |

The folder holds 8 files: `editor.py`, `level.py`, `main.py`, `menu.py`, `settings.py`, `sprites.py`, `support.py`, `timer.py`.

## Run this step

```
cd code/21_player_movement
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 61 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `sprites.py` | `Block` | 1 | 0 |
| `sprites.py` | `Block.__init__` | 3 | 0 |
| `sprites.py` | `Player.__init__` | 7 | 3 |
| `sprites.py` | `Player.input` | 2 | 0 |
| `sprites.py` | `Player.move` | 8 | 2 |
| `sprites.py` | `Player.apply_gravity` | 3 | 0 |
| `sprites.py` | `Player.check_on_floor` | 4 | 0 |
| `sprites.py` | `Player.collision` | 12 | 0 |
| `sprites.py` | `Player.update` | 2 | 0 |
| `level.py` | top of the file | 1 | 1 |
| `level.py` | `Level.__init__` | 1 | 0 |
| `level.py` | `Level.build_level` | 16 | 8 |
| `level.py` | `Level.run` | 1 | 0 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `20_coins_and_enemies`. The step after is `22_player_animation`.
