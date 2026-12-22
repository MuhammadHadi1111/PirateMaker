-- Weather: the moods of the sea and sky.

local Weather = {}

Weather.list = {
	{
		id = "weather_0", name = "Haze Pattern 1",
		effect = "Hides foes", desc = "A haze that hides foes.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_1", name = "Surge Pattern 2",
		effect = "Boosts jumps", desc = "A surge that boosts jumps.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_2", name = "Tempest Pattern 3",
		effect = "Drains hearts", desc = "A tempest that drains hearts.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_3", name = "Tempest Pattern 4",
		effect = "Slows you", desc = "A tempest that slows you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_4", name = "Haze Pattern 5",
		effect = "Heals", desc = "A haze that heals.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_5", name = "Drizzle Pattern 6",
		effect = "Speeds you", desc = "A drizzle that speeds you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_6", name = "Squall Pattern 7",
		effect = "Brightens", desc = "A squall that brightens.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_7", name = "Tempest Pattern 8",
		effect = "Hides foes", desc = "A tempest that hides foes.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_8", name = "Tempest Pattern 9",
		effect = "Slows you", desc = "A tempest that slows you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_9", name = "Dew Pattern 10",
		effect = "Speeds you", desc = "A dew that speeds you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_10", name = "Gale Pattern 11",
		effect = "Heals", desc = "A gale that heals.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_11", name = "Rain Pattern 12",
		effect = "Blinds", desc = "A rain that blinds.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_12", name = "Calm Pattern 13",
		effect = "Hides foes", desc = "A calm that hides foes.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_13", name = "Squall Pattern 14",
		effect = "Drains hearts", desc = "A squall that drains hearts.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_14", name = "Breeze Pattern 15",
		effect = "Heals", desc = "A breeze that heals.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_15", name = "Lightning Pattern 16",
		effect = "Heals", desc = "A lightning that heals.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_16", name = "Sun Pattern 17",
		effect = "Heals", desc = "A sun that heals.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_17", name = "Gale Pattern 18",
		effect = "Drains hearts", desc = "A gale that drains hearts.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_18", name = "Thunder Pattern 19",
		effect = "Blinds", desc = "A thunder that blinds.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_19", name = "Heat Pattern 20",
		effect = "Hides foes", desc = "A heat that hides foes.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_20", name = "Gale Pattern 21",
		effect = "Slows you", desc = "A gale that slows you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_21", name = "Surge Pattern 22",
		effect = "Heals", desc = "A surge that heals.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_22", name = "Haze Pattern 23",
		effect = "Slows you", desc = "A haze that slows you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_23", name = "Surge Pattern 24",
		effect = "Blinds", desc = "A surge that blinds.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_24", name = "Fog Pattern 25",
		effect = "Drains hearts", desc = "A fog that drains hearts.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_25", name = "Rain Pattern 26",
		effect = "Blinds", desc = "A rain that blinds.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_26", name = "Gale Pattern 27",
		effect = "Speeds you", desc = "A gale that speeds you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_27", name = "Lightning Pattern 28",
		effect = "Heals", desc = "A lightning that heals.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_28", name = "Fog Pattern 29",
		effect = "Blinds", desc = "A fog that blinds.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_29", name = "Mist Pattern 30",
		effect = "Speeds you", desc = "A mist that speeds you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_30", name = "Sun Pattern 31",
		effect = "Heals", desc = "A sun that heals.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_31", name = "Sun Pattern 32",
		effect = "Heals", desc = "A sun that heals.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_32", name = "Snow Pattern 33",
		effect = "Brightens", desc = "A snow that brightens.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_33", name = "Frost Pattern 34",
		effect = "Blinds", desc = "A frost that blinds.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_34", name = "Squall Pattern 35",
		effect = "Boosts jumps", desc = "A squall that boosts jumps.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_35", name = "Calm Pattern 36",
		effect = "Speeds you", desc = "A calm that speeds you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_36", name = "Squall Pattern 37",
		effect = "Brightens", desc = "A squall that brightens.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_37", name = "Storm Pattern 38",
		effect = "Drains hearts", desc = "A storm that drains hearts.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_38", name = "Haze Pattern 39",
		effect = "Blinds", desc = "A haze that blinds.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_39", name = "Rain Pattern 40",
		effect = "Heals", desc = "A rain that heals.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_40", name = "Mist Pattern 41",
		effect = "Heals", desc = "A mist that heals.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_41", name = "Gale Pattern 42",
		effect = "Brightens", desc = "A gale that brightens.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_42", name = "Lightning Pattern 43",
		effect = "Speeds you", desc = "A lightning that speeds you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_43", name = "Storm Pattern 44",
		effect = "Boosts jumps", desc = "A storm that boosts jumps.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_44", name = "Gale Pattern 45",
		effect = "Speeds you", desc = "A gale that speeds you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_45", name = "Sun Pattern 46",
		effect = "Slows you", desc = "A sun that slows you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_46", name = "Squall Pattern 47",
		effect = "Boosts jumps", desc = "A squall that boosts jumps.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_47", name = "Mist Pattern 48",
		effect = "Drains hearts", desc = "A mist that drains hearts.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_48", name = "Cloud Pattern 49",
		effect = "Brightens", desc = "A cloud that brightens.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_49", name = "Thunder Pattern 50",
		effect = "Heals", desc = "A thunder that heals.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_50", name = "Haze Pattern 51",
		effect = "Speeds you", desc = "A haze that speeds you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_51", name = "Frost Pattern 52",
		effect = "Boosts jumps", desc = "A frost that boosts jumps.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_52", name = "Gale Pattern 53",
		effect = "Speeds you", desc = "A gale that speeds you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_53", name = "Gale Pattern 54",
		effect = "Blinds", desc = "A gale that blinds.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_54", name = "Lightning Pattern 55",
		effect = "Hides foes", desc = "A lightning that hides foes.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_55", name = "Tempest Pattern 56",
		effect = "Hides foes", desc = "A tempest that hides foes.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_56", name = "Cloud Pattern 57",
		effect = "Drains hearts", desc = "A cloud that drains hearts.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_57", name = "Fog Pattern 58",
		effect = "Hides foes", desc = "A fog that hides foes.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_58", name = "Calm Pattern 59",
		effect = "Heals", desc = "A calm that heals.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_59", name = "Storm Pattern 60",
		effect = "Hides foes", desc = "A storm that hides foes.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_60", name = "Gale Pattern 61",
		effect = "Brightens", desc = "A gale that brightens.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_61", name = "Fog Pattern 62",
		effect = "Blinds", desc = "A fog that blinds.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_62", name = "Frost Pattern 63",
		effect = "Blinds", desc = "A frost that blinds.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_63", name = "Heat Pattern 64",
		effect = "Blinds", desc = "A heat that blinds.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_64", name = "Lightning Pattern 65",
		effect = "Blinds", desc = "A lightning that blinds.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_65", name = "Dew Pattern 66",
		effect = "Speeds you", desc = "A dew that speeds you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_66", name = "Snow Pattern 67",
		effect = "Hides foes", desc = "A snow that hides foes.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_67", name = "Dew Pattern 68",
		effect = "Heals", desc = "A dew that heals.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_68", name = "Haze Pattern 69",
		effect = "Boosts jumps", desc = "A haze that boosts jumps.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_69", name = "Dew Pattern 70",
		effect = "Hides foes", desc = "A dew that hides foes.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_70", name = "Cloud Pattern 71",
		effect = "Slows you", desc = "A cloud that slows you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_71", name = "Snow Pattern 72",
		effect = "Brightens", desc = "A snow that brightens.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_72", name = "Drizzle Pattern 73",
		effect = "Brightens", desc = "A drizzle that brightens.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_73", name = "Tempest Pattern 74",
		effect = "Drains hearts", desc = "A tempest that drains hearts.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_74", name = "Haze Pattern 75",
		effect = "Drains hearts", desc = "A haze that drains hearts.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_75", name = "Calm Pattern 76",
		effect = "Drains hearts", desc = "A calm that drains hearts.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_76", name = "Surge Pattern 77",
		effect = "Hides foes", desc = "A surge that hides foes.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_77", name = "Drizzle Pattern 78",
		effect = "Drains hearts", desc = "A drizzle that drains hearts.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_78", name = "Gale Pattern 79",
		effect = "Hides foes", desc = "A gale that hides foes.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_79", name = "Frost Pattern 80",
		effect = "Blinds", desc = "A frost that blinds.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_80", name = "Storm Pattern 81",
		effect = "Hides foes", desc = "A storm that hides foes.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_81", name = "Dew Pattern 82",
		effect = "Hides foes", desc = "A dew that hides foes.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_82", name = "Haze Pattern 83",
		effect = "Drains hearts", desc = "A haze that drains hearts.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_83", name = "Lightning Pattern 84",
		effect = "Speeds you", desc = "A lightning that speeds you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_84", name = "Cloud Pattern 85",
		effect = "Heals", desc = "A cloud that heals.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_85", name = "Storm Pattern 86",
		effect = "Blinds", desc = "A storm that blinds.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_86", name = "Dew Pattern 87",
		effect = "Brightens", desc = "A dew that brightens.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_87", name = "Frost Pattern 88",
		effect = "Boosts jumps", desc = "A frost that boosts jumps.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_88", name = "Mist Pattern 89",
		effect = "Heals", desc = "A mist that heals.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_89", name = "Lightning Pattern 90",
		effect = "Hides foes", desc = "A lightning that hides foes.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_90", name = "Breeze Pattern 91",
		effect = "Speeds you", desc = "A breeze that speeds you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_91", name = "Lightning Pattern 92",
		effect = "Brightens", desc = "A lightning that brightens.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_92", name = "Calm Pattern 93",
		effect = "Slows you", desc = "A calm that slows you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_93", name = "Mist Pattern 94",
		effect = "Speeds you", desc = "A mist that speeds you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_94", name = "Surge Pattern 95",
		effect = "Slows you", desc = "A surge that slows you.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_95", name = "Surge Pattern 96",
		effect = "Drains hearts", desc = "A surge that drains hearts.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_96", name = "Calm Pattern 97",
		effect = "Brightens", desc = "A calm that brightens.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_97", name = "Breeze Pattern 98",
		effect = "Hides foes", desc = "A breeze that hides foes.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_98", name = "Rain Pattern 99",
		effect = "Heals", desc = "A rain that heals.",
		tip = "Watch the sky and plan your route.",
	},
	{
		id = "weather_99", name = "Sun Pattern 100",
		effect = "Heals", desc = "A sun that heals.",
		tip = "Watch the sky and plan your route.",
	},
}

function Weather.total_count() return #Weather.list end

return Weather
