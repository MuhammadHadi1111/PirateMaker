function love.conf(t)
	t.identity = "piratemaker"
	-- There is no t.version line on purpose. The game targets LÖVE 11.4 on a
	-- computer and LÖVE 12 in the browser editor on cupid.hackclub.com.
	t.window.title = "PirateMaker"
	t.window.width = 1280
	t.window.height = 720
	t.window.vsync = 1
	t.window.resizable = false
	t.modules.physics = false
	t.modules.joystick = true
	t.modules.video = false
	t.modules.touch = false
end
