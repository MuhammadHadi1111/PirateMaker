# How to type Level Loom by hand

You can type the whole game yourself. This page gives the method.
The whole game is about 1,100 lines of real code. That is small.

## The rules

1. Type the code. Do not copy and paste it. Your hands learn the code when you type it.
2. Type one step at a time. Finish a step, run it, then open the next step.
3. Use a **tab** for each indent, not spaces. Every finished file uses tabs.
   If you mix tabs and spaces, Python stops with `TabError: inconsistent use of tabs and spaces in indentation`.
   In VS Code: open Settings, search for `insert spaces`, and turn it off.
   To fix a whole file at once: open the Command Palette with `Ctrl+Shift+P`, then run `Convert Indentation to Tabs`.
4. Keep every name as it is. `player` and `Player` are two different names. `Main` and `main` are too.
5. Do not change the numbers in `settings.py`, such as `TILE_SIZE = 64`. The images are cut for those numbers.
6. Type the image paths in full: `'../../graphics/menu/land.png'`. The two dots mean "one folder up".
7. Save the file before you run it.
8. Run the step after each file. If the window still opens, your last file is fine.

## Where to start

Start at `code/01_project_setup` and go up, one folder at a time.

| Step | Folder | Lines you type |
| --- | --- | --- |
| 1 | `01_project_setup` | 81 |
| 2 | `02_editor_origin` | 41 |
| 3 | `03_custom_cursor` | 4 |
| 4 | `04_item_menu` | 91 |
| 5 | `05_canvas_tile` | 40 |
| 6 | `06_tile_drawing` | 20 |
| 7 | `07_terrain_neighbors` | 43 |
| 8 | `08_water_tiles` | 13 |
| 9 | `09_animations` | 30 |
| 10 | `10_tile_deletion` | 22 |
| 11 | `11_canvas_objects` | 80 |
| 12 | `12_object_rate_limit` | 35 |
| 13 | `13_placement_preview` | 24 |
| 14 | `14_sky_and_clouds` | 43 |
| 15 | `15_grid_export` | 52 |
| 16 | `16_draw_order_fix` | 8 |
| 17 | `17_scene_transition` | 59 |
| 18 | `18_level_terrain_player` | 45 |
| 19 | `19_animated_water` | 57 |
| 20 | `20_coins_and_enemies` | 46 |
| 21 | `21_player_movement` | 61 |
| 22 | `22_player_animation` | 27 |
| 23 | `23_camera_follow` | 26 |
| 24 | `24_shell_enemy` | 65 |
| 25 | `25_tooth_enemy` | 37 |
| 26 | `26_damage_system` | 21 |
| 27 | `27_level_background` | 63 |
| 28 | `28_sound` | 48 |
| 29 | `29_final` | 53 |

That is about 1,235 lines for the whole project. Ten steps are 30 lines or less, so you finish a step in one sitting.

## What each step README gives you

- **What this step shows** - the one thing you can see when the step runs.
- **Start from** - the folder to copy before you type.
- **A table of the files** - which files are new and which ones you change.
- **A "Type it by hand" table** - for each file: the class or method you change, how many lines to add and how many to delete.
- **How to run it** - two lines in a terminal.

## How to type one file

1. Open the finished file of this step. Keep it open in a second editor window, on the other screen half.
2. Open the file you work on. If it is a new file, make an empty one with the same name.
3. Read one block of the finished file. Say out loud what it does. Then type it in your file.
4. Move to the next block.
5. Save and run the step. Look at the window. It should show what the README says.

## When your code does not start

Python prints a traceback. Read it from the bottom to the top:

1. The **last line** gives the error, for example `SyntaxError: expected ':'`.
2. The line above it gives the **file and line number**, for example `File "editor.py", line 42`.
3. Go to that line. Most errors are one of these:
   - a missing `:` at the end of `if`, `for`, `while`, `def` or `class`;
   - an indent that is one tab too deep or too shallow;
   - a name with a wrong letter, such as `seld` instead of `self`;
   - a missing bracket, quote or comma;
   - an image path that does not match a real file.
4. Fix one thing, save, run again. Do not fix five things at once.

## How to compare your file with the finished file

- **By eye:** put the two files side by side and scroll together.
- **With a diff tool:** if you have git, run this from the repo root:

  ```
  git diff --no-index my_code/editor.py code/17_scene_transition/editor.py
  ```

  The lines with `-` are in the finished file only. The lines with `+` are in your file only.
- **With the check script:** run `python code/check_steps.py`. It starts every step with no window and no sound, and prints which steps fail.

## How long it takes

About 1 to 3 hours for a small step and 3 to 6 hours for a large one, if you type alone and fix your own errors.

## After the last step

Read `code/levelloom.py`. It is the same game in one file, cut into 8 named sections.
Read it from top to bottom. Each section only uses the sections above it.
