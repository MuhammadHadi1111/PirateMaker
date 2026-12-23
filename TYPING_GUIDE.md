# How to type Level Loom by hand

You can type the whole game yourself. This page gives the method.
The game began as a small editor and one-level game, which was 9 Lua files. Level Loom keeps those files and adds the folders `code/core/`, `code/gameplay/`, `code/levels/` and `code/scenes/`. Type the original files first, then add the folders one at a time, using the order in [CODING_ORDER.md](CODING_ORDER.md).

## The rules

1. Type the code. Do not copy and paste it. Your hands learn the code when you type it.
2. Type one file at a time. Finish a file, run the game, then open the next file.
   The order is in [CODING_ORDER.md](CODING_ORDER.md).
3. Use a **tab** for each indent, not spaces. The finished files use tabs.
   In VS Code: open Settings, search for `insert spaces`, and turn it off.
   To fix a whole file at once: open the Command Palette with `Ctrl+Shift+P`, then run `Convert Indentation to Tabs`.
4. Keep every name as it is. `player` and `Player` are two different names. `Timer` and `timer` are too.
5. Do not change the numbers in `settings.lua`, such as `TILE_SIZE = 64`. The images are cut for those numbers.
6. Type the image paths in full: `"graphics/menu/land.png"`. The path starts at the project folder, the folder with `main.lua`.
7. Save the file before you run the game.
8. Run the game after each file. If the window still opens, your last file is fine.

## Where to start

Start at `code/settings.lua` and follow the table in [CODING_ORDER.md](CODING_ORDER.md).
Each file is small enough for one sitting, except `sprites.lua` and `editor.lua`. Split those in two.

## How to type one file

1. Open the finished file. Keep it open in a second editor window, on the other screen half.
2. Open the file you work on. If it is a new file, make an empty one with the same name and the `.lua` end.
3. Read one block of the finished file. A block is one function, from `function` to `end`. Say out loud what it does. Then type it in your file.
4. Move to the next block.
5. Save and run. Look at the window. It should show what the game shows.

## When your code does not start

LÖVE opens a red error screen. It shows the error on top, then the file and the line under it.
Read it from the top down:

1. The **first line** gives the error, for example `code/editor.lua:42: 'end' expected`.
2. The line under it gives the **file and the line number**.
3. Go to that line. Most errors are one of these:
   - a missing `end` for a `function`, `if`, `for` or `while`;
   - a missing `then` after `if` or `elseif`, or a missing `do` after `for` or `while`;
   - `=` where you need `==`, or the other way round;
   - a name with a wrong letter, such as `slfe` instead of `self`;
   - a missing bracket, quote or comma;
   - an image or sound path that does not match a real file.
4. Fix one thing, save, run again. Do not fix five things at once.

If the screen is black, the code runs but draws nothing. Read the `draw` function of the file you just changed.

## How to compare your file with the finished file

- **By eye:** put the two files side by side and scroll together.
- **With a diff tool:** if you have git, run this from the project folder:

  ```
  git diff --no-index my_code/editor.lua code/editor.lua
  ```

  The lines with `-` are in the finished file only. The lines with `+` are in your file only.
- **With the game:** replace one file in `code/` with your file. Run `love .`. If the game works, your file is correct.

## How long it takes

About 1 to 3 hours for a small file and 3 to 6 hours for a large one, if you type alone and fix your own errors.

## After the last file

Run the game and play a level you drew. Then read the files again, in the same order. The second time is much faster.
