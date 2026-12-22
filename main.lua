-- Start the game.
-- Run this from the project folder:
--     love .
-- Optional flags: love . --editor   (open the level editor)   |
--                 love . --selftest (run the built-in checks) |
--                 love . --worldmap (open the world map)

-- The game files are in the code folder.
love.filesystem.setRequirePath("code/?.lua;" .. love.filesystem.getRequirePath())

-- game.lua makes the window and sets its own love.load, love.update and
-- love.draw. LÖVE reads this file first, so it uses those functions.
require("game")
