-- Songs: shanties and sea songs of the archipelago.

local Songs = {}

Songs.list = {
	{
		id = "song_0", title = "Coral Heart 1", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_1", title = "Quiet Harbor 2", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_2", title = "The Sailor's Lament 3", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_3", title = "Pirate's Pride 4", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_4", title = "Quiet Harbor 5", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_5", title = "Home at Last 6", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_6", title = "Moonlit Mast 7", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_7", title = "Coral Heart 8", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_8", title = "Wind in the Sails 9", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_9", title = "Pirate's Pride 10", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_10", title = "Deep Blue 11", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_11", title = "Storm's Coming 12", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_12", title = "Deep Blue 13", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_13", title = "Quiet Harbor 14", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_14", title = "Moonlit Mast 15", lines = 6, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_15", title = "Quiet Harbor 16", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_16", title = "Deep Blue 17", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_17", title = "Deep Blue 18", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_18", title = "Pirate's Pride 19", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_19", title = "The Sailor's Lament 20", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_20", title = "Coral Heart 21", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_21", title = "Coral Heart 22", lines = 6, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_22", title = "Wind in the Sails 23", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_23", title = "Storm's Coming 24", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_24", title = "The Sailor's Lament 25", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_25", title = "Home at Last 26", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_26", title = "Deep Blue 27", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_27", title = "Home at Last 28", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_28", title = "Gold and Glory 29", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_29", title = "Gold and Glory 30", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_30", title = "The Sailor's Lament 31", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_31", title = "Pirate's Pride 32", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_32", title = "The Sailor's Lament 33", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_33", title = "Quiet Harbor 34", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_34", title = "The Sailor's Lament 35", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_35", title = "Coral Heart 36", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_36", title = "Quiet Harbor 37", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_37", title = "Coral Heart 38", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_38", title = "Wind in the Sails 39", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_39", title = "Pirate's Pride 40", lines = 6, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_40", title = "Pirate's Pride 41", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_41", title = "Quiet Harbor 42", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_42", title = "Home at Last 43", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_43", title = "Wind in the Sails 44", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_44", title = "The Sailor's Lament 45", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_45", title = "Moonlit Mast 46", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_46", title = "Home at Last 47", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_47", title = "Deep Blue 48", lines = 6, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_48", title = "Quiet Harbor 49", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_49", title = "Pirate's Pride 50", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_50", title = "Deep Blue 51", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_51", title = "Pirate's Pride 52", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_52", title = "Quiet Harbor 53", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_53", title = "Home at Last 54", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_54", title = "The Sailor's Lament 55", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_55", title = "Moonlit Mast 56", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_56", title = "Home at Last 57", lines = 6, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_57", title = "Storm's Coming 58", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_58", title = "Quiet Harbor 59", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_59", title = "Quiet Harbor 60", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_60", title = "The Sailor's Lament 61", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_61", title = "Deep Blue 62", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_62", title = "Gold and Glory 63", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_63", title = "The Sailor's Lament 64", lines = 4, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_64", title = "Deep Blue 65", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_65", title = "Gold and Glory 66", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_66", title = "The Sailor's Lament 67", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_67", title = "Gold and Glory 68", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_68", title = "Wind in the Sails 69", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_69", title = "Gold and Glory 70", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_70", title = "Quiet Harbor 71", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_71", title = "Pirate's Pride 72", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_72", title = "Quiet Harbor 73", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_73", title = "Quiet Harbor 74", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_74", title = "Moonlit Mast 75", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_75", title = "Storm's Coming 76", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_76", title = "Deep Blue 77", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_77", title = "Home at Last 78", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_78", title = "Pirate's Pride 79", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_79", title = "Coral Heart 80", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_80", title = "Wind in the Sails 81", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_81", title = "Storm's Coming 82", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_82", title = "Quiet Harbor 83", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_83", title = "Quiet Harbor 84", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_84", title = "Pirate's Pride 85", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_85", title = "Storm's Coming 86", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_86", title = "Storm's Coming 87", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_87", title = "Coral Heart 88", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_88", title = "Quiet Harbor 89", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_89", title = "Moonlit Mast 90", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_90", title = "Quiet Harbor 91", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_91", title = "Wind in the Sails 92", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_92", title = "Gold and Glory 93", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_93", title = "Pirate's Pride 94", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_94", title = "The Sailor's Lament 95", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_95", title = "Home at Last 96", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_96", title = "Pirate's Pride 97", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_97", title = "Deep Blue 98", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_98", title = "Gold and Glory 99", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_99", title = "Moonlit Mast 100", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_100", title = "Pirate's Pride 101", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_101", title = "The Sailor's Lament 102", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_102", title = "Pirate's Pride 103", lines = 6, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_103", title = "Gold and Glory 104", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_104", title = "Gold and Glory 105", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_105", title = "Home at Last 106", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_106", title = "Coral Heart 107", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_107", title = "Gold and Glory 108", lines = 6, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_108", title = "Wind in the Sails 109", lines = 4, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_109", title = "Moonlit Mast 110", lines = 4, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_110", title = "Storm's Coming 111", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_111", title = "Deep Blue 112", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_112", title = "Home at Last 113", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_113", title = "Deep Blue 114", lines = 4, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_114", title = "Wind in the Sails 115", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_115", title = "Coral Heart 116", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_116", title = "Home at Last 117", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_117", title = "Wind in the Sails 118", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_118", title = "Gold and Glory 119", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_119", title = "Coral Heart 120", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_120", title = "Deep Blue 121", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_121", title = "The Sailor's Lament 122", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_122", title = "Wind in the Sails 123", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_123", title = "Home at Last 124", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_124", title = "Quiet Harbor 125", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_125", title = "Gold and Glory 126", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_126", title = "Wind in the Sails 127", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_127", title = "The Sailor's Lament 128", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_128", title = "Quiet Harbor 129", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_129", title = "The Sailor's Lament 130", lines = 4, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_130", title = "Home at Last 131", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_131", title = "Deep Blue 132", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_132", title = "Deep Blue 133", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_133", title = "Home at Last 134", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_134", title = "The Sailor's Lament 135", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_135", title = "Gold and Glory 136", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_136", title = "Moonlit Mast 137", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_137", title = "Coral Heart 138", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_138", title = "Gold and Glory 139", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_139", title = "Moonlit Mast 140", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_140", title = "Home at Last 141", lines = 4, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_141", title = "Deep Blue 142", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_142", title = "The Sailor's Lament 143", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_143", title = "Moonlit Mast 144", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_144", title = "Coral Heart 145", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_145", title = "Gold and Glory 146", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_146", title = "Wind in the Sails 147", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_147", title = "Coral Heart 148", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_148", title = "Pirate's Pride 149", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_149", title = "The Sailor's Lament 150", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_150", title = "Wind in the Sails 151", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_151", title = "Wind in the Sails 152", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_152", title = "Deep Blue 153", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_153", title = "The Sailor's Lament 154", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_154", title = "Home at Last 155", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_155", title = "Pirate's Pride 156", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_156", title = "Pirate's Pride 157", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_157", title = "Storm's Coming 158", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_158", title = "Quiet Harbor 159", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_159", title = "Wind in the Sails 160", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_160", title = "Quiet Harbor 161", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_161", title = "Deep Blue 162", lines = 6, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_162", title = "Moonlit Mast 163", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_163", title = "Coral Heart 164", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_164", title = "Home at Last 165", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_165", title = "Storm's Coming 166", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_166", title = "Quiet Harbor 167", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_167", title = "Storm's Coming 168", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_168", title = "Deep Blue 169", lines = 6, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_169", title = "Gold and Glory 170", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_170", title = "Home at Last 171", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_171", title = "Moonlit Mast 172", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_172", title = "Quiet Harbor 173", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_173", title = "Deep Blue 174", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_174", title = "Coral Heart 175", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_175", title = "The Sailor's Lament 176", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_176", title = "Home at Last 177", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_177", title = "Deep Blue 178", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_178", title = "Home at Last 179", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_179", title = "Quiet Harbor 180", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_180", title = "Quiet Harbor 181", lines = 4, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_181", title = "Storm's Coming 182", lines = 4, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_182", title = "Home at Last 183", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_183", title = "Deep Blue 184", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_184", title = "Quiet Harbor 185", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_185", title = "Storm's Coming 186", lines = 6, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_186", title = "Quiet Harbor 187", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_187", title = "Wind in the Sails 188", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_188", title = "The Sailor's Lament 189", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_189", title = "Quiet Harbor 190", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_190", title = "Home at Last 191", lines = 6, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_191", title = "Deep Blue 192", lines = 4, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_192", title = "Storm's Coming 193", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_193", title = "Wind in the Sails 194", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_194", title = "Coral Heart 195", lines = 6, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_195", title = "Pirate's Pride 196", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_196", title = "Pirate's Pride 197", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_197", title = "Storm's Coming 198", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_198", title = "The Sailor's Lament 199", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_199", title = "Storm's Coming 200", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_200", title = "Pirate's Pride 201", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_201", title = "Pirate's Pride 202", lines = 4, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_202", title = "Quiet Harbor 203", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_203", title = "Storm's Coming 204", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_204", title = "Deep Blue 205", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_205", title = "Deep Blue 206", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_206", title = "Pirate's Pride 207", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_207", title = "Home at Last 208", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_208", title = "Coral Heart 209", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_209", title = "Home at Last 210", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_210", title = "Storm's Coming 211", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_211", title = "Home at Last 212", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_212", title = "Storm's Coming 213", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_213", title = "Home at Last 214", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_214", title = "Storm's Coming 215", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_215", title = "The Sailor's Lament 216", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_216", title = "Home at Last 217", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_217", title = "The Sailor's Lament 218", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_218", title = "Home at Last 219", lines = 6, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_219", title = "Deep Blue 220", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_220", title = "Pirate's Pride 221", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_221", title = "Wind in the Sails 222", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_222", title = "Deep Blue 223", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_223", title = "Moonlit Mast 224", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_224", title = "Gold and Glory 225", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_225", title = "Pirate's Pride 226", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_226", title = "Moonlit Mast 227", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_227", title = "The Sailor's Lament 228", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_228", title = "Coral Heart 229", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_229", title = "Moonlit Mast 230", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_230", title = "Moonlit Mast 231", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_231", title = "The Sailor's Lament 232", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_232", title = "Quiet Harbor 233", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_233", title = "Pirate's Pride 234", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_234", title = "The Sailor's Lament 235", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_235", title = "Coral Heart 236", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_236", title = "Wind in the Sails 237", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_237", title = "Gold and Glory 238", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_238", title = "Wind in the Sails 239", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_239", title = "Pirate's Pride 240", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_240", title = "The Sailor's Lament 241", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_241", title = "Moonlit Mast 242", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_242", title = "Home at Last 243", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_243", title = "Storm's Coming 244", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_244", title = "The Sailor's Lament 245", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_245", title = "Wind in the Sails 246", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_246", title = "Coral Heart 247", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_247", title = "Quiet Harbor 248", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_248", title = "Moonlit Mast 249", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_249", title = "Storm's Coming 250", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_250", title = "Pirate's Pride 251", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_251", title = "Pirate's Pride 252", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_252", title = "Gold and Glory 253", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_253", title = "Storm's Coming 254", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_254", title = "Moonlit Mast 255", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_255", title = "Storm's Coming 256", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_256", title = "Storm's Coming 257", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_257", title = "Moonlit Mast 258", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_258", title = "Moonlit Mast 259", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_259", title = "Wind in the Sails 260", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_260", title = "Deep Blue 261", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_261", title = "Gold and Glory 262", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_262", title = "Quiet Harbor 263", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_263", title = "Pirate's Pride 264", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_264", title = "Gold and Glory 265", lines = 4, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_265", title = "Gold and Glory 266", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_266", title = "Storm's Coming 267", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_267", title = "Wind in the Sails 268", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_268", title = "Gold and Glory 269", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_269", title = "Storm's Coming 270", lines = 4, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_270", title = "Pirate's Pride 271", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_271", title = "Coral Heart 272", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_272", title = "Gold and Glory 273", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_273", title = "Quiet Harbor 274", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_274", title = "Gold and Glory 275", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_275", title = "Quiet Harbor 276", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_276", title = "Moonlit Mast 277", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_277", title = "Deep Blue 278", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_278", title = "Gold and Glory 279", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_279", title = "Moonlit Mast 280", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_280", title = "Deep Blue 281", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_281", title = "Gold and Glory 282", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_282", title = "The Sailor's Lament 283", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_283", title = "Moonlit Mast 284", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_284", title = "Wind in the Sails 285", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_285", title = "Home at Last 286", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_286", title = "Home at Last 287", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_287", title = "Quiet Harbor 288", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_288", title = "Pirate's Pride 289", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_289", title = "Gold and Glory 290", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_290", title = "The Sailor's Lament 291", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_291", title = "Deep Blue 292", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_292", title = "Moonlit Mast 293", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_293", title = "The Sailor's Lament 294", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_294", title = "Home at Last 295", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_295", title = "Pirate's Pride 296", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_296", title = "Coral Heart 297", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_297", title = "Home at Last 298", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_298", title = "Coral Heart 299", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_299", title = "Deep Blue 300", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_300", title = "Coral Heart 301", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_301", title = "Gold and Glory 302", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_302", title = "Coral Heart 303", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_303", title = "Deep Blue 304", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_304", title = "Wind in the Sails 305", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_305", title = "Deep Blue 306", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_306", title = "Coral Heart 307", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_307", title = "Gold and Glory 308", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_308", title = "Pirate's Pride 309", lines = 4, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_309", title = "Deep Blue 310", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_310", title = "Wind in the Sails 311", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_311", title = "Gold and Glory 312", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_312", title = "Coral Heart 313", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_313", title = "Quiet Harbor 314", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_314", title = "The Sailor's Lament 315", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_315", title = "The Sailor's Lament 316", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_316", title = "The Sailor's Lament 317", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_317", title = "Wind in the Sails 318", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_318", title = "Deep Blue 319", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_319", title = "The Sailor's Lament 320", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_320", title = "Coral Heart 321", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_321", title = "Deep Blue 322", lines = 4, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_322", title = "Storm's Coming 323", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_323", title = "Storm's Coming 324", lines = 6, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_324", title = "Home at Last 325", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_325", title = "Home at Last 326", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_326", title = "Deep Blue 327", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_327", title = "Coral Heart 328", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_328", title = "Moonlit Mast 329", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_329", title = "Wind in the Sails 330", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_330", title = "Gold and Glory 331", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_331", title = "Coral Heart 332", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_332", title = "The Sailor's Lament 333", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_333", title = "Quiet Harbor 334", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_334", title = "Storm's Coming 335", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_335", title = "Gold and Glory 336", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_336", title = "Storm's Coming 337", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_337", title = "Coral Heart 338", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_338", title = "Pirate's Pride 339", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_339", title = "Home at Last 340", lines = 4, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_340", title = "Coral Heart 341", lines = 4, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_341", title = "Quiet Harbor 342", lines = 6, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_342", title = "Moonlit Mast 343", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_343", title = "Pirate's Pride 344", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_344", title = "Moonlit Mast 345", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_345", title = "Moonlit Mast 346", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_346", title = "Gold and Glory 347", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_347", title = "Moonlit Mast 348", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_348", title = "Home at Last 349", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_349", title = "Wind in the Sails 350", lines = 4, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_350", title = "Quiet Harbor 351", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_351", title = "Gold and Glory 352", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_352", title = "The Sailor's Lament 353", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_353", title = "Moonlit Mast 354", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_354", title = "Gold and Glory 355", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_355", title = "Home at Last 356", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_356", title = "The Sailor's Lament 357", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_357", title = "Storm's Coming 358", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_358", title = "Gold and Glory 359", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_359", title = "Gold and Glory 360", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_360", title = "Quiet Harbor 361", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_361", title = "The Sailor's Lament 362", lines = 12, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_362", title = "Moonlit Mast 363", lines = 12, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_363", title = "Storm's Coming 364", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_364", title = "Pirate's Pride 365", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_365", title = "Coral Heart 366", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_366", title = "Pirate's Pride 367", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_367", title = "Home at Last 368", lines = 8, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_368", title = "Quiet Harbor 369", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_369", title = "Coral Heart 370", lines = 6, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_370", title = "Pirate's Pride 371", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_371", title = "Wind in the Sails 372", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_372", title = "Deep Blue 373", lines = 6, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_373", title = "Quiet Harbor 374", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_374", title = "Deep Blue 375", lines = 4, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_375", title = "Storm's Coming 376", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_376", title = "Coral Heart 377", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_377", title = "Quiet Harbor 378", lines = 12, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_378", title = "Deep Blue 379", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_379", title = "Coral Heart 380", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_380", title = "Moonlit Mast 381", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_381", title = "The Sailor's Lament 382", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_382", title = "The Sailor's Lament 383", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_383", title = "Home at Last 384", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_384", title = "Gold and Glory 385", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_385", title = "Wind in the Sails 386", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_386", title = "The Sailor's Lament 387", lines = 8, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_387", title = "Coral Heart 388", lines = 6, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_388", title = "Wind in the Sails 389", lines = 4, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_389", title = "Moonlit Mast 390", lines = 6, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_390", title = "The Sailor's Lament 391", lines = 4, mood = "Calm",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_391", title = "Deep Blue 392", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_392", title = "Pirate's Pride 393", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_393", title = "Moonlit Mast 394", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_394", title = "Moonlit Mast 395", lines = 6, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_395", title = "Moonlit Mast 396", lines = 8, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_396", title = "Quiet Harbor 397", lines = 8, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_397", title = "Moonlit Mast 398", lines = 6, mood = "Sad",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_398", title = "Gold and Glory 399", lines = 4, mood = "Rousing",
		tip = "Sing along; the crew loves it.",
	},
	{
		id = "song_399", title = "Moonlit Mast 400", lines = 12, mood = "Joyful",
		tip = "Sing along; the crew loves it.",
	},
}

function Songs.total_count() return #Songs.list end

return Songs
