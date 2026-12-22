-- Input handling for the keyboard, the mouse and game controllers.
-- Scenes ask for actions such as "jump" or "confirm" instead of raw keys.

local Input = {}

Input.default_bindings = {
	left = {"left", "a"},
	right = {"right", "d"},
	up = {"up", "w"},
	down = {"down", "s"},
	jump = {"space", "z"},
	run = {"lshift", "rshift", "x"},
	confirm = {"return", "space", "z", "kpenter"},
	back = {"escape", "backspace"},
	pause = {"escape", "p"},
}

Input.pad_bindings = {
	left = {"dpadleft"},
	right = {"dpadright"},
	up = {"dpadup"},
	down = {"dpaddown"},
	jump = {"a"},
	run = {"x", "rightshoulder"},
	confirm = {"a", "start"},
	back = {"b"},
	pause = {"start"},
}

Input.bindings = {}
Input.pad = {}
Input.down_keys = {}
Input.pressed_keys = {}
Input.released_keys = {}
Input.joy_down = {}
Input.joy_pressed = {}
Input.joy_released = {}
Input.joy_axis = {x = 0, y = 0}
Input.joysticks = {}
Input.any_pad_down = false

Input.mouse = {
	x = 0,
	y = 0,
	down = {},
	clicked = {},
	released = {},
	wheel = 0,
	moved = false,
}

local function copy_bindings(source)
	local result = {}
	for action, keys in pairs(source) do
		result[action] = {}
		for i, key in ipairs(keys) do
			result[action][i] = key
		end
	end
	return result
end

function Input.reset_bindings()
	Input.bindings = copy_bindings(Input.default_bindings)
	Input.pad = copy_bindings(Input.pad_bindings)
end

function Input.set_bindings(saved)
	Input.reset_bindings()
	if type(saved) == "table" then
		for action, keys in pairs(saved) do
			if Input.bindings[action] and type(keys) == "table" and #keys > 0 then
				Input.bindings[action] = {}
				for i, key in ipairs(keys) do
					Input.bindings[action][i] = key
				end
			end
		end
	end
end

function Input.get_bindings()
	return copy_bindings(Input.bindings)
end

function Input.action_for_key(key)
	for action, keys in pairs(Input.bindings) do
		for _, bound in ipairs(keys) do
			if bound == key then
				return action
			end
		end
	end
	return nil
end

-- Bind one key to an action. The key moves away from other actions so it never
-- fires two actions at the same time.
function Input.rebind(action, key)
	if not Input.bindings[action] then
		return
	end
	for other, keys in pairs(Input.bindings) do
		for i = #keys, 1, -1 do
			if keys[i] == key then
				table.remove(keys, i)
			end
		end
		if other ~= action and #keys == 0 then
			keys[1] = Input.default_bindings[other][1]
		end
	end
	Input.bindings[action] = {key}
end

function Input.key_name(key)
	local names = {
		left = "Left", right = "Right", up = "Up", down = "Down",
		space = "Space", lshift = "L-Shift", rshift = "R-Shift",
		["return"] = "Enter", escape = "Esc", backspace = "Backspace",
		lctrl = "L-Ctrl", rctrl = "R-Ctrl", tab = "Tab",
	}
	if names[key] then
		return names[key]
	end
	if #key == 1 then
		return key:upper()
	end
	return key:sub(1, 1):upper() .. key:sub(2)
end

function Input.binding_label(action)
	local keys = Input.bindings[action]
	if not keys or #keys == 0 then
		return "?"
	end
	return Input.key_name(keys[1])
end

function Input.keypressed(key)
	if not Input.down_keys[key] then
		Input.pressed_keys[key] = true
	end
	Input.down_keys[key] = true
end

function Input.keyreleased(key)
	if Input.down_keys[key] then
		Input.released_keys[key] = true
	end
	Input.down_keys[key] = nil
end

function Input.focus_lost()
	Input.down_keys = {}
	Input.joy_down = {}
	Input.mouse.down = {}
	Input.mouse.clicked = {}
	Input.mouse.released = {}
end

function Input.gamepadpressed(joystick, button)
	local name = button
	if joystick and joystick.isGamepad and joystick:isGamepad() then
		local ok, mapped = pcall(function() return joystick:getGamepadButton(button) end)
		if ok and type(mapped) == "string" then
			name = mapped
		end
	end
	if type(button) == "number" then
		name = tostring(button)
	end
	if not Input.joy_down[name] then
		Input.joy_pressed[name] = true
	end
	Input.joy_down[name] = true
end

function Input.gamepadreleased(joystick, button)
	local name = button
	if joystick and joystick.isGamepad and joystick:isGamepad() then
		local ok, mapped = pcall(function() return joystick:getGamepadButton(button) end)
		if ok and type(mapped) == "string" then
			name = mapped
		end
	end
	if type(button) == "number" then
		name = tostring(button)
	end
	if Input.joy_down[name] then
		Input.joy_released[name] = true
	end
	Input.joy_down[name] = nil
end

function Input.mousepressed(x, y, button)
	Input.mouse.x, Input.mouse.y = x, y
	if not Input.mouse.down[button] then
		Input.mouse.clicked[button] = true
	end
	Input.mouse.down[button] = true
end

function Input.mousereleased(x, y, button)
	Input.mouse.x, Input.mouse.y = x, y
	if Input.mouse.down[button] then
		Input.mouse.released[button] = true
	end
	Input.mouse.down[button] = nil
end

function Input.wheelmoved(dx, dy)
	Input.mouse.wheel = Input.mouse.wheel + dy
end

function Input.mousemoved(x, y)
	Input.mouse.x, Input.mouse.y = x, y
	Input.mouse.moved = true
end

function Input.has_joystick()
	return #Input.joysticks > 0
end

function Input.joystick_added(joystick)
	Input.joysticks = love.joystick.getJoysticks()
end

function Input.joystick_removed(joystick)
	Input.joysticks = love.joystick.getJoysticks()
end

-- Read the left stick and resolve button numbers into names when the pad
-- sends raw numbers instead of gamepad names.
function Input.poll_gamepads()
	Input.joysticks = love.joystick.getJoysticks()
	Input.joy_axis.x, Input.joy_axis.y = 0, 0
	local any_down = false
	for _, joystick in ipairs(Input.joysticks) do
		if joystick.isGamepad and joystick:isGamepad() then
			local ok_x, x = pcall(function() return joystick:getGamepadAxis("leftx") end)
			local ok_y, y = pcall(function() return joystick:getGamepadAxis("lefty") end)
			if ok_x and math.abs(x) > 0.35 then
				Input.joy_axis.x = x
			end
			if ok_y and math.abs(y) > 0.35 then
				Input.joy_axis.y = y
			end
		end
	end
	for _ in pairs(Input.joy_down) do
		any_down = true
		break
	end
	Input.any_pad_down = any_down
end

function Input.update(dt)
	Input.poll_gamepads()
	if love.mouse and love.mouse.getPosition then
		local x, y = love.mouse.getPosition()
		if x ~= Input.mouse.x or y ~= Input.mouse.y then
			Input.mouse.x, Input.mouse.y = x, y
			Input.mouse.moved = true
		end
	end
end

function Input.end_frame()
	Input.pressed_keys = {}
	Input.released_keys = {}
	Input.joy_pressed = {}
	Input.joy_released = {}
	Input.mouse.clicked = {}
	Input.mouse.released = {}
	Input.mouse.wheel = 0
	Input.mouse.moved = false
end

function Input.down(action)
	local keys = Input.bindings[action]
	if keys then
		for _, key in ipairs(keys) do
			if Input.down_keys[key] then
				return true
			end
		end
	end
	local buttons = Input.pad[action]
	if buttons then
		for _, button in ipairs(buttons) do
			if Input.joy_down[button] then
				return true
			end
		end
	end
	if action == "left" and Input.joy_axis.x < -0.4 then
		return true
	elseif action == "right" and Input.joy_axis.x > 0.4 then
		return true
	elseif action == "up" and Input.joy_axis.y < -0.5 then
		return true
	elseif action == "down" and Input.joy_axis.y > 0.5 then
		return true
	end
	return false
end

function Input.pressed(action)
	local keys = Input.bindings[action]
	if keys then
		for _, key in ipairs(keys) do
			if Input.pressed_keys[key] then
				return true
			end
		end
	end
	local buttons = Input.pad[action]
	if buttons then
		for _, button in ipairs(buttons) do
			if Input.joy_pressed[button] then
				return true
			end
		end
	end
	return false
end

function Input.released(action)
	local keys = Input.bindings[action]
	if keys then
		for _, key in ipairs(keys) do
			if Input.released_keys[key] then
				return true
			end
		end
	end
	local buttons = Input.pad[action]
	if buttons then
		for _, button in ipairs(buttons) do
			if Input.joy_released[button] then
				return true
			end
		end
	end
	return false
end

function Input.raw_pressed(key)
	return Input.pressed_keys[key] == true
end

function Input.raw_down(key)
	return Input.down_keys[key] == true
end

function Input.mouse_click(button)
	return Input.mouse.clicked[button or 1] == true
end

function Input.mouse_is_down(button)
	return Input.mouse.down[button or 1] == true
end

function Input.mouse_in(rect)
	return Input.mouse.x >= rect.x and Input.mouse.x < rect.x + rect.w
		and Input.mouse.y >= rect.y and Input.mouse.y < rect.y + rect.h
end

Input.reset_bindings()

return Input
