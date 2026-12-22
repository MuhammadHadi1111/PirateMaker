-- Music and sound. The game ships a few recorded sounds; all other effects
-- and the world music are made by a small software synth at load time.
-- Music has a base layer and an extra "intensity" layer that fades in when
-- a boss is near, the player is in danger or the timer runs low.

local Save = require("core.save")

local Audio = {}

Audio.SR = 22050
Audio.sfx = {}
Audio.sfx_meta = {}
Audio.tracks = {}
Audio.track_specs = {}
Audio.current = nil
Audio.fading = {}
Audio.intensity = 0
Audio.intensity_target = 0
Audio.sfx_volume = 0.8
Audio.music_volume = 0.65
Audio.master_volume = 0.8
Audio.muted = false
Audio.enabled = true

local function clamp(value, low, high)
	if value < low then return low end
	if value > high then return high end
	return value
end

-- Waves take a phase in cycles and return a value from -1 to 1. --------------

local function wave_sine(phase)
	return math.sin(phase * 6.283185307179586)
end

local function wave_square(phase, duty)
	duty = duty or 0.5
	if (phase % 1) < duty then
		return 1
	end
	return -1
end

local function wave_triangle(phase)
	local p = phase % 1
	if p < 0.5 then
		return 4 * p - 1
	end
	return 3 - 4 * p
end

local function wave_saw(phase)
	return 2 * (phase % 1) - 1
end

local function wave_soft_square(phase)
	local p = phase % 1
	if p < 0.5 then
		return 0.6
	end
	return -0.6
end

local waves = {
	sine = wave_sine,
	square = wave_square,
	soft = wave_soft_square,
	triangle = wave_triangle,
	saw = wave_saw,
}

local function get_wave(name)
	return waves[name] or wave_square
end

-- Buffers --------------------------------------------------------------------

local function new_buffer(duration)
	local count = math.max(1, math.floor(duration * Audio.SR))
	local buffer = {}
	for i = 1, count do
		buffer[i] = 0
	end
	return buffer, count
end

local function add_tone(buffer, count, start_time, length, f0, f1, wave_name, volume, decay, attack, vibrato, vibrato_rate)
	local start_index = math.floor(start_time * Audio.SR)
	local samples = math.floor(length * Audio.SR)
	if samples <= 0 then
		return
	end
	local wave = get_wave(wave_name)
	local phase = 0
	local attack_time = attack or 0.005
	for i = 0, samples - 1 do
		local index = start_index + i + 1
		if index > count then
			break
		end
		if index >= 1 then
			local t = i / Audio.SR
			local u = i / samples
			local freq = f0 + (f1 - f0) * u
			if vibrato and vibrato > 0 then
				freq = freq + math.sin(t * (vibrato_rate or 6) * 6.283185307179586) * vibrato
			end
			phase = phase + freq / Audio.SR
			local envelope = 1
			if attack_time > 0 and t < attack_time then
				envelope = t / attack_time
			end
			if decay and decay > 0 then
				envelope = envelope * math.exp(-t * decay)
			end
			envelope = envelope * math.min(1, (samples - i) / (Audio.SR * 0.012))
			buffer[index] = buffer[index] + wave(phase) * volume * envelope
		end
	end
end

local noise_seed = 1234567

local function next_noise()
	noise_seed = (noise_seed * 1103515245 + 12345) % 2147483648
	return (noise_seed / 1073741824) - 1
end

local function add_noise(buffer, count, start_time, length, volume, decay, hold)
	local start_index = math.floor(start_time * Audio.SR)
	local samples = math.floor(length * Audio.SR)
	local value = 0
	local hold_samples = math.max(1, math.floor((hold or 0) * Audio.SR))
	for i = 0, samples - 1 do
		local index = start_index + i + 1
		if index > count then
			break
		end
		if index >= 1 then
			if i % hold_samples == 0 then
				value = next_noise()
			end
			local t = i / Audio.SR
			local envelope = math.exp(-t * (decay or 8))
			envelope = envelope * math.min(1, (samples - i) / (Audio.SR * 0.008))
			buffer[index] = buffer[index] + value * volume * envelope
		end
	end
end

local function buffer_to_sounddata(buffer, count)
	local data = love.sound.newSoundData(count, Audio.SR, 16, 1)
	for i = 0, count - 1 do
		local value = buffer[i + 1]
		if value > 1 then
			value = 1
		elseif value < -1 then
			value = -1
		end
		data:setSample(i, value)
	end
	return data
end

local function buffer_to_source(buffer, count, looping)
	local data = buffer_to_sounddata(buffer, count)
	local source = love.audio.newSource(data, "static")
	source:setLooping(looping == true)
	return source
end

-- Sound effects --------------------------------------------------------------

local function midi(note)
	return 440 * 2 ^ ((note - 69) / 12)
end

local function build_sfx()
	local defs = {
		jump = function(b, n)
			add_tone(b, n, 0, 0.16, 240, 560, "square", 0.35, 6)
		end,
		jump2 = function(b, n)
			add_tone(b, n, 0, 0.18, 420, 880, "soft", 0.32, 6)
			add_tone(b, n, 0.03, 0.14, 630, 1260, "sine", 0.18, 9)
		end,
		coin_silver = function(b, n)
			add_tone(b, n, 0, 0.07, 1319, 1319, "square", 0.3, 10)
			add_tone(b, n, 0.06, 0.14, 1568, 1568, "square", 0.3, 9)
		end,
		coin_diamond = function(b, n)
			add_tone(b, n, 0, 0.06, 1047, 1047, "square", 0.28, 9)
			add_tone(b, n, 0.05, 0.06, 1319, 1319, "square", 0.28, 9)
			add_tone(b, n, 0.10, 0.16, 1568, 2093, "square", 0.28, 7)
		end,
		star = function(b, n)
			for i, note in ipairs({784, 988, 1175, 1568, 1976}) do
				add_tone(b, n, (i - 1) * 0.06, 0.18, note, note, "triangle", 0.3, 7)
			end
		end,
		gem = function(b, n)
			add_tone(b, n, 0, 0.1, 880, 1760, "sine", 0.32, 6)
			add_tone(b, n, 0.05, 0.2, 1760, 2640, "sine", 0.2, 8)
		end,
		hurt = function(b, n)
			add_tone(b, n, 0, 0.26, 420, 110, "saw", 0.32, 5)
			add_noise(b, n, 0, 0.12, 0.22, 18)
		end,
		die = function(b, n)
			for i, note in ipairs({523, 440, 349, 262, 196}) do
				add_tone(b, n, (i - 1) * 0.12, 0.16, note, note, "square", 0.3, 5)
			end
		end,
		stomp = function(b, n)
			add_tone(b, n, 0, 0.12, 200, 70, "square", 0.36, 12)
			add_noise(b, n, 0, 0.08, 0.25, 26)
		end,
		break_block = function(b, n)
			add_noise(b, n, 0, 0.18, 0.35, 18)
			add_tone(b, n, 0, 0.1, 160, 70, "square", 0.25, 14)
		end,
		bump = function(b, n)
			add_tone(b, n, 0, 0.08, 140, 90, "square", 0.3, 16)
		end,
		powerup = function(b, n)
			for i, note in ipairs({523, 659, 784, 1047, 1319}) do
				add_tone(b, n, (i - 1) * 0.07, 0.16, note, note, "square", 0.28, 6)
			end
		end,
		powerdown = function(b, n)
			for i, note in ipairs({784, 659, 523, 392}) do
				add_tone(b, n, (i - 1) * 0.07, 0.14, note, note, "square", 0.28, 6)
			end
		end,
		shield = function(b, n)
			add_tone(b, n, 0, 0.3, 500, 1400, "sine", 0.3, 3, 0.02)
			add_tone(b, n, 0.05, 0.25, 750, 1900, "triangle", 0.16, 4)
		end,
		shield_break = function(b, n)
			add_tone(b, n, 0, 0.22, 1400, 300, "triangle", 0.3, 6)
			add_noise(b, n, 0, 0.16, 0.2, 16)
		end,
		heal = function(b, n)
			for i, note in ipairs({659, 784, 988}) do
				add_tone(b, n, (i - 1) * 0.09, 0.24, note, note, "sine", 0.28, 4, 0.02)
			end
		end,
		oneup = function(b, n)
			for i, note in ipairs({659, 784, 1047, 1319, 1568}) do
				add_tone(b, n, (i - 1) * 0.08, 0.2, note, note, "square", 0.28, 5)
			end
		end,
		checkpoint = function(b, n)
			add_tone(b, n, 0, 0.12, 523, 523, "triangle", 0.3, 4)
			add_tone(b, n, 0.1, 0.14, 659, 659, "triangle", 0.3, 4)
			add_tone(b, n, 0.2, 0.25, 784, 1047, "triangle", 0.3, 3)
		end,
		goal = function(b, n)
			local notes = {523, 659, 784, 1047, 988, 1047, 1319, 1568}
			for i, note in ipairs(notes) do
				add_tone(b, n, (i - 1) * 0.11, 0.22, note, note, "square", 0.26, 4)
			end
			add_tone(b, n, 0.88, 0.5, 1047, 1047, "triangle", 0.24, 2)
			add_tone(b, n, 0.88, 0.5, 1568, 1568, "triangle", 0.2, 2)
		end,
		explosion = function(b, n)
			add_noise(b, n, 0, 0.45, 0.5, 7, 0.002)
			add_tone(b, n, 0, 0.3, 120, 38, "saw", 0.35, 8)
		end,
		boss_hit = function(b, n)
			add_tone(b, n, 0, 0.25, 240, 70, "saw", 0.4, 7)
			add_noise(b, n, 0, 0.14, 0.3, 16)
		end,
		boss_phase = function(b, n)
			add_tone(b, n, 0, 0.5, 90, 42, "saw", 0.4, 3)
			add_tone(b, n, 0.05, 0.4, 180, 360, "square", 0.2, 4)
			add_noise(b, n, 0, 0.4, 0.25, 6)
		end,
		boss_die = function(b, n)
			add_noise(b, n, 0, 0.9, 0.5, 3, 0.003)
			add_tone(b, n, 0, 0.9, 320, 40, "saw", 0.35, 2)
			for i, note in ipairs({784, 659, 523, 392, 262}) do
				add_tone(b, n, 0.3 + (i - 1) * 0.12, 0.2, note, note, "triangle", 0.25, 4)
			end
		end,
		fireball = function(b, n)
			add_tone(b, n, 0, 0.22, 520, 180, "saw", 0.32, 6)
			add_noise(b, n, 0, 0.2, 0.28, 12, 0.004)
		end,
		ice = function(b, n)
			add_tone(b, n, 0, 0.25, 1600, 500, "sine", 0.3, 5)
			add_noise(b, n, 0, 0.12, 0.15, 24)
		end,
		throw = function(b, n)
			add_tone(b, n, 0, 0.16, 700, 280, "triangle", 0.3, 8)
		end,
		splash = function(b, n)
			add_noise(b, n, 0, 0.3, 0.3, 9, 0.003)
			add_tone(b, n, 0, 0.18, 300, 120, "sine", 0.2, 8)
		end,
		spring = function(b, n)
			add_tone(b, n, 0, 0.25, 180, 940, "triangle", 0.34, 3)
		end,
		switch = function(b, n)
			add_tone(b, n, 0, 0.07, 700, 700, "square", 0.3, 8)
			add_tone(b, n, 0.06, 0.12, 1050, 1050, "square", 0.3, 7)
		end,
		dash = function(b, n)
			add_noise(b, n, 0, 0.2, 0.28, 10, 0.006)
			add_tone(b, n, 0, 0.18, 800, 300, "soft", 0.25, 6)
		end,
		thunder = function(b, n)
			add_noise(b, n, 0, 0.7, 0.45, 4, 0.002)
			add_tone(b, n, 0, 0.5, 70, 35, "saw", 0.3, 4)
		end,
		select = function(b, n)
			add_tone(b, n, 0, 0.06, 880, 880, "square", 0.26, 12)
		end,
		move = function(b, n)
			add_tone(b, n, 0, 0.04, 620, 620, "square", 0.2, 16)
		end,
		back = function(b, n)
			add_tone(b, n, 0, 0.08, 500, 320, "square", 0.24, 10)
		end,
		error = function(b, n)
			add_tone(b, n, 0, 0.14, 150, 120, "square", 0.28, 8)
		end,
		pause = function(b, n)
			add_tone(b, n, 0, 0.06, 660, 660, "triangle", 0.26, 8)
			add_tone(b, n, 0.07, 0.08, 880, 880, "triangle", 0.26, 8)
		end,
		unlock = function(b, n)
			for i, note in ipairs({659, 880, 1109, 1319, 1760}) do
				add_tone(b, n, (i - 1) * 0.075, 0.22, note, note, "triangle", 0.28, 5)
				add_tone(b, n, (i - 1) * 0.075, 0.22, note * 2, note * 2, "sine", 0.1, 7)
			end
		end,
		kick_break = function(b, n)
			add_tone(b, n, 0, 0.12, 260, 80, "square", 0.36, 12)
			add_noise(b, n, 0, 0.1, 0.25, 20)
		end,
		enemy_die = function(b, n)
			add_tone(b, n, 0, 0.16, 520, 140, "square", 0.3, 9)
			add_noise(b, n, 0, 0.08, 0.18, 22)
		end,
		shoot = function(b, n)
			add_tone(b, n, 0, 0.1, 900, 420, "square", 0.22, 12)
		end,
		ink = function(b, n)
			add_tone(b, n, 0, 0.14, 300, 140, "triangle", 0.25, 8)
		end,
		warning = function(b, n)
			add_tone(b, n, 0, 0.12, 880, 880, "square", 0.22, 6)
			add_tone(b, n, 0.14, 0.12, 880, 880, "square", 0.22, 6)
		end,
		magic = function(b, n)
			add_tone(b, n, 0, 0.1, 660, 990, "triangle", 0.26, 7)
			add_tone(b, n, 0.07, 0.16, 990, 1480, "sine", 0.24, 6)
			add_tone(b, n, 0.14, 0.2, 1320, 1760, "sine", 0.18, 5)
		end,
	}
	for name, builder in pairs(defs) do
		local durations = {
			jump = 0.25, jump2 = 0.25, coin_silver = 0.25, coin_diamond = 0.3, star = 0.55, gem = 0.35,
			hurt = 0.35, die = 0.75, stomp = 0.2, break_block = 0.25, bump = 0.12, powerup = 0.55,
			powerdown = 0.4, shield = 0.4, shield_break = 0.3, heal = 0.4, oneup = 0.6, checkpoint = 0.55,
			goal = 1.5, explosion = 0.55, boss_hit = 0.35, boss_phase = 0.6, boss_die = 1.2, fireball = 0.3,
			ice = 0.35, throw = 0.22, splash = 0.4, spring = 0.32, switch = 0.25, dash = 0.28, thunder = 0.8,
			select = 0.1, move = 0.07, back = 0.12, error = 0.2, pause = 0.2, unlock = 0.6, kick_break = 0.2,
			enemy_die = 0.25, shoot = 0.15, ink = 0.2, warning = 0.3, magic = 0.4,
		}
		local buffer, count = new_buffer(durations[name] or 1.0)
		builder(buffer, count)
		Audio.sfx[name] = buffer_to_source(buffer, count, false)
	end
end

-- Music synth ----------------------------------------------------------------

local SCALES = {
	major = {0, 2, 4, 5, 7, 9, 11},
	minor = {0, 2, 3, 5, 7, 8, 10},
	dorian = {0, 2, 3, 5, 7, 9, 10},
	lydian = {0, 2, 4, 6, 7, 9, 11},
	mixolydian = {0, 2, 4, 5, 7, 9, 10},
}

local function parse_pattern(text)
	local tokens = {}
	for token in text:gmatch("[^%s|]+") do
		table.insert(tokens, token)
	end
	return tokens
end

local function degree_to_midi(root, chord_root, chord_quality, scale, token)
	if token == "." or token == "-" or token == "r" then
		return nil
	end
	local degree_text, octave_text = token:match("^(%d)(.*)$")
	local degree = tonumber(degree_text)
	if not degree then
		return nil
	end
	local octave = 0
	if octave_text == "^" then
		octave = 1
	elseif octave_text == "_" then
		octave = -1
	end
	local semis = scale[(degree - 1) % 7 + 1]
	if chord_quality == "min" and (degree == 3 or degree == 6 or degree == 7) then
		semis = semis - 1
	elseif chord_quality == "maj" and (degree == 3 or degree == 6) then
		-- major scale already has the major third
	end
	return root + chord_root + semis + octave * 12
end

local function add_music_part(buffer, count, spec, pattern_text, wave_name, volume, decay, gate, transpose)
	local tokens = pattern_text and parse_pattern(pattern_text) or {}
	if #tokens == 0 then
		return
	end
	local beats = spec.beats or 4
	local steps = spec.steps or 16
	local bars = spec.bars or 4
	local step_time = (60 / spec.bpm) * (beats / steps)
	local scale = SCALES[spec.scale or "major"]
	local chords = spec.chords or {{0, "maj"}}
	local total_steps = bars * steps
	for step = 1, total_steps do
		local token = tokens[(step - 1) % #tokens + 1]
		local bar = math.floor((step - 1) / steps) + 1
		local chord = chords[(bar - 1) % #chords + 1]
		local midi_note = degree_to_midi(spec.root, chord[1], chord[2], scale, token)
		if midi_note then
			local start = (step - 1) * step_time
			local length = step_time * gate
			local freq = midi(transpose and (midi_note + transpose) or midi_note)
			add_tone(buffer, count, start, length, freq, freq, wave_name, volume, decay or 3.5, 0.008, spec.vibrato or 0, 5.5)
		end
	end
end

local function add_music_drums(buffer, count, spec, pattern_text)
	if not pattern_text then
		return
	end
	local tokens = parse_pattern(pattern_text)
	if #tokens == 0 then
		return
	end
	local beats = spec.beats or 4
	local steps = spec.steps or 16
	local bars = spec.bars or 4
	local step_time = (60 / spec.bpm) * (beats / steps)
	local volume = spec.drum_volume or 0.34
	for step = 1, bars * steps do
		local token = tokens[(step - 1) % #tokens + 1]
		local start = (step - 1) * step_time
		if token == "k" then
			add_tone(buffer, count, start, 0.16, 150, 42, "sine", volume * 1.1, 14, 0.001)
		elseif token == "s" then
			add_noise(buffer, count, start, 0.16, volume * 0.8, 16, 0.003)
			add_tone(buffer, count, start, 0.08, 190, 140, "triangle", volume * 0.4, 18)
		elseif token == "h" then
			add_noise(buffer, count, start, 0.045, volume * 0.42, 40, 0.004)
		elseif token == "c" then
			add_noise(buffer, count, start, 0.5, volume * 0.5, 7, 0.002)
		elseif token == "t" then
			add_tone(buffer, count, start, 0.18, 240, 110, "sine", volume * 0.8, 12)
		end
	end
end

local function build_track_layers(spec)
	local beats = spec.beats or 4
	local bars = spec.bars or 4
	local loop_time = bars * beats * (60 / spec.bpm)
	local base_buffer, base_count = new_buffer(loop_time)
	if spec.pad then
		for i = 1, #spec.chords do
			local chord = spec.chords[i]
			local chord_time = loop_time / #spec.chords
			local start = (i - 1) * chord_time + 0.4
			local scale = SCALES[spec.scale or "major"]
			for _, degree in ipairs({1, 3, 5}) do
				local semis = scale[degree]
				if chord[2] == "min" and (degree == 3 or degree == 5) then
					semis = semis - 1
				end
				local freq = midi(spec.root + chord[1] + semis)
				add_tone(base_buffer, base_count, start, 0.45, freq, freq, "soft", spec.pad_volume or 0.07, 4, 0.06)
			end
		end
	end
	add_music_part(base_buffer, base_count, spec, spec.bass, spec.bass_wave or "triangle", spec.bass_volume or 0.3, spec.bass_decay or 3, 0.92)
	add_music_part(base_buffer, base_count, spec, spec.lead, spec.lead_wave or "square", spec.lead_volume or 0.16, spec.lead_decay or 2.2, 0.9)
	if spec.harmony then
		add_music_part(base_buffer, base_count, spec, spec.harmony, spec.harmony_wave or "triangle", spec.harmony_volume or 0.1, 3, 0.9, spec.harmony_shift or 0)
	end

	local intense_buffer, intense_count = new_buffer(loop_time)
	add_music_drums(intense_buffer, intense_count, spec, spec.drums)
	add_music_part(intense_buffer, intense_count, spec, spec.arp, spec.arp_wave or "square", spec.arp_volume or 0.13, 5, 0.6, spec.arp_shift or 12)
	if spec.intense_lead then
		add_music_part(intense_buffer, intense_count, spec, spec.intense_lead, "soft", 0.1, 2.5, 0.85, 12)
	end
	return base_buffer, base_count, intense_buffer, intense_count
end

local function register_specs()
	Audio.track_specs = {
		title = {
			bpm = 104, root = 60, scale = "major", bars = 4,
			chords = {{0, "maj"}, {7, "maj"}, {9, "min"}, {5, "maj"}},
			lead = "5 . 3 . 5 6 5 . 3 . 1 . 3 5 6 5 | 7 . 5 . 7 1^ 7 . 5 . 3 . 5 7 1^ 7 | 6 . 3 . 6 7 6 . 1^ . 6 . 5 6 7 6 | 4 . 6 . 5 4 3 . 2 . 4 . 3 2 1 .",
			bass = "1 . . . 1 . . . 5 . . . 5 . . . | 1 . . . 1 . . . 5 . . . 5 . . . | 1 . . . 1 . . . 5 . . . 5 . . . | 1 . . . 1 . . . 5 . . . 5 . 1^ .",
			arp = "1 3 5 3 1^ 5 3 5 1 3 5 3 1^ 5 3 5",
			drums = "k . h . s . h . k . h . s . h .",
			lead_wave = "square", bass_wave = "triangle", pad = true,
		},
		map = {
			bpm = 90, root = 60, scale = "major", bars = 4,
			chords = {{0, "maj"}, {9, "min"}, {5, "maj"}, {7, "maj"}},
			lead = "3 . 5 . 6 . 5 . 3 . 2 . 3 . 5 . | 6 . 1^ . 7 . 6 . 5 . 3 . 5 . 6 . | 1^ . 6 . 5 . 6 . 4 . 5 . 1 . 2 . | 7 . 5 . 4 . 5 . 2 . 3 . 1 . 2 .",
			bass = "1 . . . . . 5 . 1 . . . . . 3 . | 1 . . . . . 5 . 1 . . . . . 2 . | 1 . . . . . 5 . 1 . . . . . 3 . | 1 . . . . . 5 . 1 . . . 5 . 1^ .",
			arp = "1 . 3 . 5 . 3 . 1^ . 5 . 3 . 1^ .",
			drums = "k . . h . . s . k . . h . . s .",
			lead_wave = "triangle", bass_wave = "triangle", pad = true,
		},
		tutorial = {
			bpm = 112, root = 62, scale = "major", bars = 4,
			chords = {{0, "maj"}, {7, "maj"}, {9, "min"}, {7, "maj"}},
			lead = "1 2 3 5 3 2 1 . 3 4 5 6 5 4 3 . | 1^ 7 5 3 5 7 1^ . 1^ 7 5 3 2 3 5 . | 6 5 4 3 5 4 3 2 1 3 5 6 5 3 2 . | 3 5 7 1^ 7 5 3 2 1 2 3 4 3 2 1 .",
			bass = "1 . 5 . 1 . 5 . 1 . 5 . 1 . 5 . | 1 . 5 . 1 . 5 . 1 . 5 . 1 . 5 . | 1 . 5 . 1 . 5 . 1 . 5 . 1 . 5 . | 1 . 5 . 1 . 5 . 1 . 5 . 1 . 5 .",
			arp = "1 3 5 3 1 3 5 3 1 3 5 3 1 3 5 3",
			drums = "k . h . s . h . k . h . s . h h",
			lead_wave = "square", bass_wave = "triangle", pad = true,
		},
		world2 = {
			bpm = 120, root = 59, scale = "dorian", bars = 4,
			chords = {{0, "min"}, {8, "maj"}, {3, "maj"}, {10, "maj"}},
			lead = "1 . 3 . 5 . 6 . 5 . 3 . 1 . 2 . | 3 . 5 . 6 . 7 . 6 . 5 . 3 . 5 . | 1^ . 7 . 5 . 3 . 5 . 6 . 5 . 3 . | 2 . 4 . 6 . 5 . 4 . 3 . 2 . 1 .",
			bass = "1 . . 1 . . 5 . 1 . . 1 . . 5 . | 1 . . 1 . . 5 . 1 . . 1 . . 5 . | 1 . . 1 . . 5 . 1 . . 1 . . 5 . | 1 . . 1 . . 5 . 1 . 5 . 1^ . 5 .",
			arp = "1 5 3 5 1^ 5 3 5 1 5 3 5 1^ 5 3 5",
			drums = "k . h . s . h k k . h . s . h .",
			lead_wave = "soft", bass_wave = "triangle", pad = true, arp_wave = "triangle",
		},
		world3 = {
			bpm = 102, root = 50, scale = "minor", bars = 4,
			chords = {{0, "min"}, {5, "min"}, {8, "maj"}, {7, "maj"}},
			lead = "5 . . 3 . 5 . 6 . . 5 . 3 . 2 . | 3 . . 1 . 3 . 5 . . 3 . 2 . 1 . | 6 . . 5 . 6 . 1^ . . 7 . 6 . 5 . | 7 . . 5 . 7 . 2^ . . 1^ . 7 . 5 .",
			bass = "1 . . . . . 5 . 1 . . . . . 3 . | 1 . . . . . 5 . 1 . . . . . 3 . | 1 . . . . . 5 . 1 . . . . . 3 . | 1 . . . . . 5 . 1 . . 5 . 1^ . 5",
			arp = "1 . 3 . 5 . 3 . 1^ . 3 . 5 . 3 .",
			drums = "k . . h . . s . k . k . s . . h",
			lead_wave = "triangle", bass_wave = "sine", pad = true, arp_wave = "soft",
		},
		world4 = {
			bpm = 126, root = 64, scale = "minor", bars = 4,
			chords = {{0, "min"}, {8, "maj"}, {3, "maj"}, {10, "maj"}},
			lead = "1^ . 5 . 3 . 5 . 1^ . 7 . 5 . 3 . | 5 . 8 . 7 . 5 . 3 . 5 . 7 . 8 . | 1^ . 5 . 3 . 5 . 1^ . 2^ . 1^ . 7 . | 5 . 3 . 5 . 7 . 8 . 7 . 5 . 3 .",
			bass = "1 . 1 . 5 . 1 . 1 . 1 . 5 . 1 . | 1 . 1 . 5 . 1 . 1 . 1 . 5 . 1 . | 1 . 1 . 5 . 1 . 1 . 1 . 5 . 1 . | 1 . 1 . 5 . 1 . 1 . 5 . 1^ . 5 .",
			arp = "1 3 5 8 5 3 1 3 5 7 8 7 5 3 1 3",
			drums = "k . h . s . h k k . h . s . h h",
			lead_wave = "square", bass_wave = "square", pad = true, arp_wave = "triangle",
		},
		world5 = {
			bpm = 140, root = 55, scale = "minor", bars = 4,
			chords = {{0, "min"}, {8, "maj"}, {10, "maj"}, {0, "min"}},
			lead = "1 . 1 . 3 . 5 . 6 . 5 . 3 . 1 . | 3 . 3 . 5 . 7 . 8 . 7 . 5 . 3 . | 5 . 5 . 7 . 2^ . 1^ . 7 . 5 . 7 . | 8 . 7 . 5 . 3 . 1 . 3 . 5 . 1 .",
			bass = "1 1 . 1 1 1 . 1 5 5 . 5 5 5 . 5",
			arp = "1 3 5 1^ 5 3 1 3 5 7 1^ 7 5 3 1 3",
			drums = "k . h . s . h . k k h . s . h s",
			lead_wave = "saw", bass_wave = "saw", pad = false, arp_wave = "square", bass_volume = 0.22, lead_volume = 0.13,
		},
		world6 = {
			bpm = 132, root = 57, scale = "minor", bars = 4,
			chords = {{0, "min"}, {5, "min"}, {8, "maj"}, {10, "maj"}},
			lead = "1^ . . 5 . 7 . 8 . 7 . 5 . 7 . 8 . | 1^ . . 5 . 7 . 1^ . 2^ . 1^ . 7 . 5 . | 8 . . 5 . 8 . 1^ . 2^ . 1^ . 8 . 7 . | 5 . 7 . 8 . 1^ . 2^ . 1^ . 8 . 7 . 5 .",
			bass = "1 . 1 . 5 . 1 . 1 . 1 . 5 . 1^ . | 1 . 1 . 5 . 1 . 1 . 1 . 5 . 1^ . | 1 . 1 . 5 . 1 . 1 . 1 . 5 . 1^ . | 1 . 1 . 5 . 1 . 1 . 1 . 5 . 1^ .",
			arp = "1 5 8 5 1 5 8 5 1 5 8 5 1 5 8 5",
			drums = "k . h k s . h . k . h k s . h s",
			lead_wave = "square", bass_wave = "triangle", pad = true,
		},
		boss = {
			bpm = 152, root = 52, scale = "minor", bars = 4,
			chords = {{0, "min"}, {0, "min"}, {8, "maj"}, {10, "maj"}},
			lead = "1 . 3 . 5 . 1^ . 7 . 5 . 3 . 5 . | 1 . 3 . 5 . 1^ . 2^ . 1^ . 7 . 8 . | 8 . 7 . 5 . 3 . 5 . 7 . 8 . 1^ . | 1^ . 7 . 5 . 3 . 2 . 3 . 5 . 1 .",
			bass = "1 1 . 1 1 1 . 1 1 1 . 1 1 1 5 .",
			arp = "1 3 5 8 5 3 1 3 5 7 8 1^ 8 7 5 3",
			drums = "k . h . s . h k k . h . s . h s",
			lead_wave = "saw", bass_wave = "saw", pad = false, arp_wave = "soft",
			bass_volume = 0.24, lead_volume = 0.13, drum_volume = 0.36,
		},
		victory = {
			bpm = 140, root = 60, scale = "major", bars = 1,
			chords = {{0, "maj"}},
			lead = "1 3 5 1^ 5 3 5 1^ . . . . . . . .",
			bass = "1 . 1 . 5 . 1 . 1^ . . . . . . .",
			arp = "1 3 5 8 . . . . . . . . . . . .",
			drums = "k . h . k . h . c . . . . . . .",
			loop = false, pad = false,
		},
	}
end

local function get_track(name)
	if Audio.tracks[name] then
		return Audio.tracks[name]
	end
	local spec = Audio.track_specs[name]
	if not spec then
		return nil
	end
	local track = {name = name, loop = spec.loop ~= false, relative_volume = spec.volume or 1}
	if spec.file then
		local source = love.audio.newSource(spec.file, "stream")
		source:setLooping(track.loop)
		track.base = source
		Audio.tracks[name] = track
		return track
	end
	local base_buffer, base_count, intense_buffer, intense_count = build_track_layers(spec)
	track.base = buffer_to_source(base_buffer, base_count, track.loop)
	track.intense = buffer_to_source(intense_buffer, intense_count, track.loop)
	Audio.tracks[name] = track
	return track
end

-- Public API ----------------------------------------------------------------

function Audio.load()
	Audio.sfx = {}
	Audio.tracks = {}
	Audio.current = nil
	Audio.fading = {}

	-- Recorded sounds keep their names.
	Audio.sfx.coin = love.audio.newSource("audio/coin.wav", "static")
	Audio.sfx.hit = love.audio.newSource("audio/hit.wav", "static")
	Audio.sfx.jump = love.audio.newSource("audio/jump.wav", "static")
	Audio.sfx_meta.coin = {volume = 0.55}
	Audio.sfx_meta.hit = {volume = 0.6}
	Audio.sfx_meta.jump = {volume = 0.5}

	build_sfx()
	register_specs()

	-- Recorded music from the original game.
	Audio.track_specs.editor = {file = "audio/Explorer.ogg", loop = true, volume = 0.55}
	Audio.track_specs.classic = {file = "audio/SuperHero.ogg", loop = true, volume = 0.6}
	Audio.tracks.editor = nil
	Audio.tracks.classic = nil

	Audio.apply_volumes()
end

function Audio.apply_volumes()
	local master = Save.get_option("master_volume") or 0.8
	local music = Save.get_option("music_volume") or 0.65
	local sfx = Save.get_option("sfx_volume") or 0.8
	if Audio.muted then
		master = 0
	end
	Audio.master_volume = master
	Audio.music_volume = music
	Audio.sfx_volume = sfx
end

function Audio.play(name, opts)
	if not Audio.enabled or not Audio.sfx[name] then
		return
	end
	opts = opts or {}
	local volume = (opts.volume or 1) * (Audio.sfx_meta[name] and Audio.sfx_meta[name].volume or 0.7)
	volume = volume * Audio.sfx_volume * Audio.master_volume
	if volume <= 0.001 then
		return
	end
	local source = Audio.sfx[name]:clone()
	source:setVolume(clamp(volume, 0, 1))
	if opts.pitch then
		source:setPitch(opts.pitch)
	elseif opts.random_pitch then
		source:setPitch(1 + (love.math.random() - 0.5) * opts.random_pitch)
	end
	source:play()
end

function Audio.play_music(name, opts)
	opts = opts or {}
	if Audio.current and Audio.current.name == name and not Audio.current.stopping and not opts.restart then
		if opts.relative_volume then
			Audio.current.relative_volume = opts.relative_volume
		end
		return
	end
	local track = get_track(name)
	if not track then
		return
	end
	if Audio.current then
		Audio.current.stopping = true
		if not Audio.current.track.loop then
			-- one-shot tracks are simply cut
			Audio.current.track.base:stop()
			Audio.current = nil
		else
			table.insert(Audio.fading, Audio.current)
		end
	end
	for _, old in ipairs(Audio.fading) do
		old.stopping = true
	end
	local source = track.base
	source:stop()
	source:setVolume(0)
	if track.intense then
		track.intense:stop()
		track.intense:setVolume(0)
	end
	source:play()
	if track.intense and track.loop then
		track.intense:play()
	end
	Audio.current = {
		name = name,
		track = track,
		relative_volume = opts.relative_volume or track.relative_volume or 1,
		fade = 0,
		target = 1,
		stopping = false,
		intensity_use = opts.intensity ~= false and track.intense ~= nil,
	}
	Audio.intensity = opts.intensity_start or 0
	Audio.intensity_target = Audio.intensity
end

function Audio.stop_music(fade)
	if Audio.current then
		Audio.current.stopping = true
		Audio.current.fade_time = fade or 0.5
	end
end

function Audio.pause_music()
	if Audio.current and Audio.current.track.base then
		Audio.current.track.base:pause()
		if Audio.current.track.intense then
			Audio.current.track.intense:pause()
		end
	end
end

function Audio.resume_music()
	if Audio.current and Audio.current.track.base then
		Audio.current.track.base:play()
		if Audio.current.track.intense then
			Audio.current.track.intense:play()
		end
	end
end

function Audio.set_intensity(value)
	Audio.intensity_target = clamp(value, 0, 1)
end

function Audio.get_music_name()
	return Audio.current and Audio.current.name or nil
end

local function apply_track_volume(entry, dt)
	local track = entry.track
	local fade
	if entry.stopping then
		local time = entry.fade_time or 0.45
		entry.fade = math.max(0, entry.fade - dt / time)
		fade = entry.fade
	else
		entry.fade = math.min(1, entry.fade + dt / 0.35)
		fade = entry.fade
	end
	local base = 0.5 * Audio.master_volume * Audio.music_volume * entry.relative_volume * fade
	local intense = 0
	if entry.intensity_use then
		intense = Audio.intensity
		if entry.stopping then
			intense = 0
		end
		base = base * (1 - 0.3 * intense)
		intense = base * intense * 0.95
	end
	track.base:setVolume(clamp(base, 0, 1))
	if track.intense then
		if entry.intensity_use then
			track.intense:setVolume(clamp(intense, 0, 1))
		else
			track.intense:setVolume(0)
		end
	end
end

function Audio.update(dt)
	Audio.intensity = Audio.intensity + (Audio.intensity_target - Audio.intensity) * math.min(1, dt * 2.2)
	if Audio.current then
		apply_track_volume(Audio.current, dt)
		if Audio.current.stopping and Audio.current.fade <= 0 then
			Audio.current.track.base:stop()
			if Audio.current.track.intense then
				Audio.current.track.intense:stop()
			end
			Audio.current = nil
		end
	end
	for i = #Audio.fading, 1, -1 do
		local entry = Audio.fading[i]
		apply_track_volume(entry, dt)
		if entry.fade <= 0 then
			entry.track.base:stop()
			if entry.track.intense then
				entry.track.intense:stop()
			end
			table.remove(Audio.fading, i)
		end
	end
end

function Audio.preload_tracks()
	for name in pairs(Audio.track_specs) do
		if name ~= "editor" and name ~= "classic" then
			get_track(name)
		end
	end
end

return Audio
