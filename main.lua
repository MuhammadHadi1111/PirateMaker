-- Start the game.
-- Run this from the project folder:
--     love .

-- The game files are in the code folder.
love.filesystem.setRequirePath("code/?.lua;" .. love.filesystem.getRequirePath())

-- game.lua makes the window and sets its own love.load, love.update and
-- love.draw. LÖVE reads this file first, so it uses those functions.
require("game")
