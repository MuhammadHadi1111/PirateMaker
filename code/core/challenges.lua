-- Daily challenges: short goals that refresh each day.

local Challenges = {}

Challenges.list = {
	{
		id = "challenge_0", diff = "Easy", text = "Save 3 custom levels.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_1", diff = "Hard", text = "Save 8 custom levels.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_2", diff = "Normal", text = "Earn 3 time medals.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_3", diff = "Easy", text = "Finish 12 levels without taking damage.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_4", diff = "Easy", text = "Playtest 2 custom levels.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_5", diff = "Hard", text = "Stomp 3 enemies in one jump.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_6", diff = "Easy", text = "Unlock 1 costumes.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_7", diff = "Normal", text = "Finish 5 levels without taking damage.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_8", diff = "Normal", text = "Collect 10 coins in a single run.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_9", diff = "Hard", text = "Stomp 8 enemies in one jump.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_10", diff = "Easy", text = "Collect 1 coins in a single run.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_11", diff = "Normal", text = "Finish 3 levels without taking damage.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_12", diff = "Hard", text = "Unlock 1 costumes.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_13", diff = "Easy", text = "Stomp 5 enemies in one jump.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_14", diff = "Easy", text = "Save 2 custom levels.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_15", diff = "Hard", text = "Save 1 custom levels.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_16", diff = "Easy", text = "Save 2 custom levels.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_17", diff = "Normal", text = "Stomp 1 enemies in one jump.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_18", diff = "Hard", text = "Save 8 custom levels.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_19", diff = "Easy", text = "Earn 1 time medals.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_20", diff = "Easy", text = "Complete 2 tutorials.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_21", diff = "Hard", text = "Finish 10 levels without taking damage.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_22", diff = "Hard", text = "Stomp 5 enemies in one jump.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_23", diff = "Normal", text = "Unlock 8 costumes.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_24", diff = "Easy", text = "Collect 2 coins in a single run.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_25", diff = "Normal", text = "Complete 10 tutorials.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_26", diff = "Hard", text = "Playtest 1 custom levels.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_27", diff = "Hard", text = "Earn 2 time medals.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_28", diff = "Hard", text = "Beat a boss in under 5 seconds.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_29", diff = "Normal", text = "Unlock 5 costumes.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_30", diff = "Hard", text = "Collect 2 coins in a single run.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_31", diff = "Easy", text = "Find 1 star coins today.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_32", diff = "Easy", text = "Playtest 10 custom levels.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_33", diff = "Hard", text = "Find 8 star coins today.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_34", diff = "Normal", text = "Stomp 5 enemies in one jump.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_35", diff = "Hard", text = "Find 5 star coins today.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_36", diff = "Hard", text = "Playtest 8 custom levels.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_37", diff = "Normal", text = "Earn 12 time medals.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_38", diff = "Normal", text = "Complete 3 tutorials.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_39", diff = "Hard", text = "Stomp 8 enemies in one jump.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_40", diff = "Hard", text = "Stomp 8 enemies in one jump.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_41", diff = "Easy", text = "Save 10 custom levels.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_42", diff = "Hard", text = "Earn 10 time medals.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_43", diff = "Normal", text = "Find 10 star coins today.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_44", diff = "Normal", text = "Beat a boss in under 2 seconds.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_45", diff = "Easy", text = "Unlock 2 costumes.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_46", diff = "Normal", text = "Unlock 8 costumes.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_47", diff = "Normal", text = "Save 12 custom levels.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_48", diff = "Normal", text = "Collect 8 coins in a single run.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_49", diff = "Normal", text = "Playtest 2 custom levels.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_50", diff = "Easy", text = "Playtest 3 custom levels.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_51", diff = "Hard", text = "Playtest 5 custom levels.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_52", diff = "Hard", text = "Finish 8 levels without taking damage.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_53", diff = "Hard", text = "Finish 12 levels without taking damage.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_54", diff = "Normal", text = "Save 12 custom levels.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_55", diff = "Easy", text = "Complete 8 tutorials.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_56", diff = "Easy", text = "Finish 2 levels without taking damage.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_57", diff = "Easy", text = "Earn 5 time medals.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_58", diff = "Normal", text = "Unlock 8 costumes.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_59", diff = "Normal", text = "Find 12 star coins today.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_60", diff = "Hard", text = "Finish 8 levels without taking damage.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_61", diff = "Easy", text = "Save 10 custom levels.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_62", diff = "Hard", text = "Earn 3 time medals.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_63", diff = "Easy", text = "Stomp 5 enemies in one jump.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_64", diff = "Easy", text = "Earn 10 time medals.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_65", diff = "Normal", text = "Complete 2 tutorials.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_66", diff = "Hard", text = "Collect 12 coins in a single run.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_67", diff = "Normal", text = "Finish 10 levels without taking damage.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_68", diff = "Easy", text = "Beat a boss in under 5 seconds.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_69", diff = "Normal", text = "Complete 10 tutorials.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_70", diff = "Easy", text = "Earn 12 time medals.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_71", diff = "Normal", text = "Collect 3 coins in a single run.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_72", diff = "Normal", text = "Stomp 12 enemies in one jump.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_73", diff = "Easy", text = "Beat a boss in under 2 seconds.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_74", diff = "Normal", text = "Finish 3 levels without taking damage.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_75", diff = "Easy", text = "Complete 12 tutorials.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_76", diff = "Hard", text = "Finish 5 levels without taking damage.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_77", diff = "Hard", text = "Finish 2 levels without taking damage.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_78", diff = "Normal", text = "Earn 12 time medals.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_79", diff = "Normal", text = "Stomp 12 enemies in one jump.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_80", diff = "Hard", text = "Save 5 custom levels.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_81", diff = "Hard", text = "Unlock 8 costumes.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_82", diff = "Easy", text = "Unlock 10 costumes.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_83", diff = "Normal", text = "Finish 12 levels without taking damage.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_84", diff = "Hard", text = "Finish 2 levels without taking damage.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_85", diff = "Normal", text = "Beat a boss in under 3 seconds.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_86", diff = "Easy", text = "Beat a boss in under 3 seconds.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_87", diff = "Normal", text = "Beat a boss in under 8 seconds.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_88", diff = "Hard", text = "Save 8 custom levels.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_89", diff = "Easy", text = "Complete 10 tutorials.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_90", diff = "Hard", text = "Save 8 custom levels.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_91", diff = "Easy", text = "Save 10 custom levels.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_92", diff = "Normal", text = "Find 1 star coins today.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_93", diff = "Easy", text = "Complete 1 tutorials.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_94", diff = "Easy", text = "Save 10 custom levels.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_95", diff = "Normal", text = "Unlock 8 costumes.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_96", diff = "Hard", text = "Finish 12 levels without taking damage.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_97", diff = "Hard", text = "Save 5 custom levels.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_98", diff = "Hard", text = "Earn 10 time medals.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_99", diff = "Hard", text = "Finish 1 levels without taking damage.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_100", diff = "Normal", text = "Beat a boss in under 5 seconds.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_101", diff = "Easy", text = "Beat a boss in under 1 seconds.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_102", diff = "Easy", text = "Unlock 10 costumes.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_103", diff = "Normal", text = "Save 5 custom levels.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_104", diff = "Hard", text = "Find 3 star coins today.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_105", diff = "Hard", text = "Collect 12 coins in a single run.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_106", diff = "Hard", text = "Stomp 10 enemies in one jump.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_107", diff = "Hard", text = "Find 2 star coins today.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_108", diff = "Normal", text = "Beat a boss in under 5 seconds.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_109", diff = "Easy", text = "Find 8 star coins today.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_110", diff = "Hard", text = "Finish 12 levels without taking damage.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_111", diff = "Normal", text = "Collect 12 coins in a single run.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_112", diff = "Easy", text = "Find 12 star coins today.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_113", diff = "Easy", text = "Beat a boss in under 2 seconds.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_114", diff = "Normal", text = "Unlock 1 costumes.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_115", diff = "Hard", text = "Collect 1 coins in a single run.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_116", diff = "Easy", text = "Complete 10 tutorials.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_117", diff = "Normal", text = "Find 3 star coins today.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_118", diff = "Normal", text = "Collect 2 coins in a single run.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_119", diff = "Easy", text = "Stomp 10 enemies in one jump.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_120", diff = "Hard", text = "Playtest 2 custom levels.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_121", diff = "Easy", text = "Beat a boss in under 5 seconds.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_122", diff = "Hard", text = "Collect 3 coins in a single run.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_123", diff = "Normal", text = "Playtest 3 custom levels.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_124", diff = "Normal", text = "Complete 12 tutorials.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_125", diff = "Easy", text = "Beat a boss in under 2 seconds.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_126", diff = "Normal", text = "Playtest 2 custom levels.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_127", diff = "Easy", text = "Playtest 5 custom levels.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_128", diff = "Easy", text = "Complete 2 tutorials.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_129", diff = "Hard", text = "Collect 1 coins in a single run.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_130", diff = "Easy", text = "Beat a boss in under 3 seconds.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_131", diff = "Hard", text = "Find 1 star coins today.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_132", diff = "Hard", text = "Earn 5 time medals.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_133", diff = "Hard", text = "Save 1 custom levels.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_134", diff = "Hard", text = "Playtest 2 custom levels.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_135", diff = "Easy", text = "Unlock 5 costumes.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_136", diff = "Easy", text = "Stomp 8 enemies in one jump.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_137", diff = "Easy", text = "Playtest 8 custom levels.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_138", diff = "Normal", text = "Save 12 custom levels.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_139", diff = "Normal", text = "Find 10 star coins today.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_140", diff = "Normal", text = "Beat a boss in under 3 seconds.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_141", diff = "Hard", text = "Save 12 custom levels.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_142", diff = "Easy", text = "Find 3 star coins today.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_143", diff = "Normal", text = "Stomp 1 enemies in one jump.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_144", diff = "Easy", text = "Save 10 custom levels.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_145", diff = "Hard", text = "Finish 8 levels without taking damage.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_146", diff = "Easy", text = "Save 3 custom levels.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_147", diff = "Normal", text = "Playtest 2 custom levels.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_148", diff = "Normal", text = "Collect 2 coins in a single run.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_149", diff = "Easy", text = "Finish 1 levels without taking damage.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_150", diff = "Easy", text = "Beat a boss in under 1 seconds.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_151", diff = "Easy", text = "Unlock 8 costumes.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_152", diff = "Normal", text = "Complete 5 tutorials.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_153", diff = "Easy", text = "Complete 3 tutorials.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_154", diff = "Easy", text = "Unlock 2 costumes.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_155", diff = "Normal", text = "Save 8 custom levels.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_156", diff = "Normal", text = "Collect 10 coins in a single run.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_157", diff = "Hard", text = "Finish 8 levels without taking damage.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_158", diff = "Normal", text = "Earn 2 time medals.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_159", diff = "Hard", text = "Finish 8 levels without taking damage.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_160", diff = "Easy", text = "Collect 10 coins in a single run.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_161", diff = "Easy", text = "Find 8 star coins today.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_162", diff = "Normal", text = "Collect 10 coins in a single run.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_163", diff = "Easy", text = "Stomp 1 enemies in one jump.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_164", diff = "Easy", text = "Finish 8 levels without taking damage.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_165", diff = "Easy", text = "Save 3 custom levels.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_166", diff = "Normal", text = "Beat a boss in under 12 seconds.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_167", diff = "Normal", text = "Stomp 3 enemies in one jump.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_168", diff = "Normal", text = "Collect 5 coins in a single run.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_169", diff = "Normal", text = "Find 3 star coins today.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_170", diff = "Normal", text = "Collect 1 coins in a single run.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_171", diff = "Hard", text = "Unlock 12 costumes.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_172", diff = "Easy", text = "Save 3 custom levels.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_173", diff = "Hard", text = "Finish 10 levels without taking damage.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_174", diff = "Hard", text = "Beat a boss in under 1 seconds.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_175", diff = "Easy", text = "Playtest 8 custom levels.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_176", diff = "Easy", text = "Unlock 2 costumes.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_177", diff = "Easy", text = "Stomp 8 enemies in one jump.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_178", diff = "Hard", text = "Find 1 star coins today.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_179", diff = "Easy", text = "Stomp 3 enemies in one jump.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_180", diff = "Easy", text = "Playtest 12 custom levels.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_181", diff = "Hard", text = "Beat a boss in under 10 seconds.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_182", diff = "Hard", text = "Finish 5 levels without taking damage.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_183", diff = "Hard", text = "Complete 8 tutorials.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_184", diff = "Hard", text = "Beat a boss in under 12 seconds.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_185", diff = "Easy", text = "Save 1 custom levels.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_186", diff = "Hard", text = "Earn 2 time medals.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_187", diff = "Normal", text = "Unlock 10 costumes.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_188", diff = "Easy", text = "Unlock 8 costumes.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_189", diff = "Normal", text = "Complete 1 tutorials.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_190", diff = "Hard", text = "Complete 10 tutorials.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_191", diff = "Easy", text = "Find 8 star coins today.", reward = 200,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_192", diff = "Hard", text = "Collect 3 coins in a single run.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_193", diff = "Easy", text = "Find 12 star coins today.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_194", diff = "Easy", text = "Unlock 12 costumes.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_195", diff = "Normal", text = "Beat a boss in under 12 seconds.", reward = 100,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_196", diff = "Easy", text = "Complete 8 tutorials.", reward = 350,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_197", diff = "Hard", text = "Earn 12 time medals.", reward = 50,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_198", diff = "Normal", text = "Beat a boss in under 5 seconds.", reward = 500,
		tip = "Try again if the first run fails.",
	},
	{
		id = "challenge_199", diff = "Normal", text = "Beat a boss in under 1 seconds.", reward = 50,
		tip = "Try again if the first run fails.",
	},
}

function Challenges.total_count() return #Challenges.list end

return Challenges
