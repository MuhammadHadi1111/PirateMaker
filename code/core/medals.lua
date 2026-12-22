-- Time medals: gold, silver and bronze, based on the best time of a level
-- against its par time.

local LevelData = require("core.leveldata")
local support = require("support")

local Medals = {}

Medals.list = {
	{id = "gold", name = "Gold", ratio = 1.0, color = {1.0, 0.82, 0.30}, desc = "Finish at or under par time."},
	{id = "silver", name = "Silver", ratio = 1.2, color = {0.82, 0.86, 0.94}, desc = "Finish within 20 percent over par time."},
	{id = "bronze", name = "Bronze", ratio = 1.5, color = {0.86, 0.56, 0.32}, desc = "Finish within 50 percent over par time."},
}

Medals.by_id = {}
for _, medal in ipairs(Medals.list) do
	Medals.by_id[medal.id] = medal
end

-- Which medal a time earns against a par time. Returns nil when par is
-- missing or the time is more than 50 percent over par.
function Medals.for_time(time, par)
	if not par or par <= 0 or not time then
		return nil
	end
	for _, medal in ipairs(Medals.list) do
		if time <= par * medal.ratio + 0.0001 then
			return medal
		end
	end
	return nil
end

-- Medal of the record for a story level, or nil.
function Medals.for_level(level_id, profile)
	if not profile then
		return nil
	end
	local record = profile.levels and profile.levels[level_id]
	if not record or not record.completed then
		return nil
	end
	local def = LevelData.get(level_id)
	local par = def and def.par or nil
	return Medals.for_time(record.best_time, par)
end

-- Count medals over all story level records.
function Medals.count(profile)
	local counts = {gold = 0, silver = 0, bronze = 0, total = 0}
	if not profile then
		return counts
	end
	for _, def in ipairs(LevelData.all()) do
		local medal = Medals.for_level(def.id, profile)
		if medal then
			counts[medal.id] = counts[medal.id] + 1
			counts.total = counts.total + 1
		end
	end
	return counts
end

function Medals.summary_text(profile)
	local counts = Medals.count(profile)
	return string.format("Gold %d  Silver %d  Bronze %d", counts.gold, counts.silver, counts.bronze)
end

return Medals
