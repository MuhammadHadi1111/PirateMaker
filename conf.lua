function love.conf(t)
	t.identity = "levelloom"
	-- There is no t.version line on purpose. The game starts on LÖVE 11.4 on a
	-- computer and on LÖVE 12 in the browser editor on cupid.hackclub.com.
	t.window.title = "Level Loom"
	t.window.width = 1280
	t.window.height = 720
	t.window.vsync = 1
	t.modules.physics = false
	t.modules.joystick = false
	t.modules.video = false
	t.modules.touch = false
end
