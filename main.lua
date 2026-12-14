-- Start the game.
-- Run this from the project folder:
--     love .

function love.load()
	love.graphics.setDefaultFilter("nearest", "nearest")
	-- The game files are in the code folder.
	love.filesystem.setRequirePath("code/?.lua;" .. love.filesystem.getRequirePath())
	require("game")
end
