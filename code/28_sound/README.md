# Step 28 - `28_sound`

Step 28 of 29. The order of all steps is in [CODING_ORDER.md](../../CODING_ORDER.md).

**What this step shows:** Coin, hit and jump sounds, plus the music.

**Start from:** copy the folder `27_level_background`. Then make these changes:

| File | Change |
| --- | --- |
| `editor.py` | changed |
| `level.py` | changed |
| `main.py` | changed |
| `sprites.py` | changed |

The folder holds 8 files: `editor.py`, `level.py`, `main.py`, `menu.py`, `settings.py`, `sprites.py`, `support.py`, `timer.py`.

## Run this step

```
cd code/28_sound
python main.py
```

The images come from `graphics/` and the sounds from `audio/`, two folders up.

## Type it by hand

You type about 48 lines in this step. Keep the finished file open and type what you see.

| File | Where | Lines to add | Lines to delete |
| --- | --- | --- | --- |
| `sprites.py` | `Player.__init__` | 3 | 1 |
| `sprites.py` | `Player.input` | 1 | 0 |
| `level.py` | `Level.__init__` | 9 | 3 |
| `level.py` | `Level.build_level` | 2 | 1 |
| `level.py` | `Level.get_coins` | 1 | 0 |
| `level.py` | `Level.get_damage` | 1 | 0 |
| `level.py` | `Level.event_loop` | 1 | 0 |
| `editor.py` | `Editor.__init__` | 3 | 0 |
| `editor.py` | `Editor.event_loop` | 1 | 0 |
| `main.py` | `Main.imports` | 6 | 0 |
| `main.py` | `Main.toggle` | 2 | 0 |
| `main.py` | `Main.switch` | 18 | 16 |

Use a tab for each indent, not spaces. The finished files use tabs.
If your code does not start, compare your file with the finished one in this folder, line by line.
More tips: [TYPING_GUIDE.md](../../TYPING_GUIDE.md).

The step before is `27_level_background`. The step after is `29_final`.
