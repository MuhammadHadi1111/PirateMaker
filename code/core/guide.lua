-- Field Guide: the Pirate Almanac. Every enemy, trap, pickup, block, place,
-- boss and world has an entry with facts and tips. Entries unlock when the
-- player meets them in a level (or starts a boss or a world).

local Save = require("core.save")

local Guide = {}

Guide.categories = {
	{id = "basics", title = "Basics", blurb = "The rules of the voyage: moving, health, lives, score and time."},
	{id = "enemy", title = "Enemies", blurb = "Every foe in the archipelago and the best way to beat it."},
	{id = "hazard", title = "Traps", blurb = "Floor traps and moving dangers that cost hearts."},
	{id = "pickup", title = "Pickups", blurb = "Coins, star coins, hearts, lives and power-ups."},
	{id = "block", title = "Blocks", blurb = "Bricks, crates, gates, switches and every kind of platform."},
	{id = "place", title = "Places", blurb = "Liquids, flags and the marks of a level."},
	{id = "boss", title = "Bosses", blurb = "The six guardians of the sea and how to topple them."},
	{id = "world", title = "Worlds", blurb = "The six worlds of the story and what waits in each."},
}

Guide.entries = {
	-- Basics ---------------------------------------------------------------
	{
		id = "moves", cat = "basics", name = "Moving and Jumping",
		where = "Every level", glyph = "M", color = {0.45, 0.78, 0.95},
		desc = "Hold Left or Right to run. Press Jump to leap, and keep holding Jump to fly higher. Let go of Jump early to make a short hop.",
		tips = {"A held jump climbs about four tiles high.", "You can steer left and right while you are in the air.", "Press Jump a little before you land: the game remembers it for a moment."},
		stats = {{"Walk speed", "220"}, {"Run speed", "330"}, {"Jump", "Tap for a hop, hold for a full jump"}},
	},
	{
		id = "stomp", cat = "basics", name = "Stomping",
		where = "Every level", glyph = "S", color = {0.95, 0.76, 0.22},
		desc = "Land on an enemy from above to stomp it and bounce back into the air. Most enemies can be stomped. Touching one from the side or from below costs a heart instead.",
		tips = {"The bounce happens by itself; steer with Left and Right in the air.", "Spiked, sparking and shelled foes cannot be stomped.", "Stomping a crate from above breaks it and drops a coin."},
		stats = {{"Stomp score", "+100 to +200"}, {"Bounce", "Automatic after each stomp"}},
	},
	{
		id = "combo", cat = "basics", name = "Stomp Combos",
		where = "Every level", glyph = "C", color = {1.0, 0.58, 0.25},
		desc = "Defeat several enemies in one jump without touching the ground. Every extra stomp in the chain is worth more points than the one before it.",
		tips = {"Bounce from enemy to enemy instead of landing on the ground.", "Your best combo is saved in your statistics.", "The Combo King badge needs a chain of five stomps."},
		stats = {{"Badge target", "5 stomps in one jump"}, {"Best combo", "Kept for each save slot"}},
	},
	{
		id = "hearts", cat = "basics", name = "Hearts",
		where = "Every level", glyph = "H", color = {0.92, 0.32, 0.36},
		desc = "You start each level with three hearts. An enemy, a trap or a pool of lava costs one heart and gives you a short moment of safety. If your last heart breaks, you lose a life.",
		tips = {"Heart pickups heal one heart, up to three.", "A shield blocks one hit before it breaks.", "Checkpoints heal one heart when you touch them."},
		stats = {{"Starting hearts", "3"}, {"Safety after a hit", "1.7 seconds"}},
	},
	{
		id = "lives", cat = "basics", name = "Lives",
		where = "Every level", glyph = "L", color = {0.45, 0.9, 0.45},
		desc = "Each level starts with three lives. Falling into a pit or losing your last heart costs one life and sends you back to the last checkpoint. If you run out of lives, the level ends.",
		tips = {"An extra life pickup adds one life to this run.", "Falling into a pit or deep water costs a life at once.", "Lives refill when you start or restart a level."},
		stats = {{"Starting lives", "3"}, {"Extra lives", "Green pickup marked 1"}},
	},
	{
		id = "checkpoint", cat = "basics", name = "Checkpoints",
		where = "Every level", glyph = "K", color = {0.4, 0.85, 0.9},
		desc = "Touch a checkpoint flag to save your spot and heal one heart. If you fall later, you continue from the last flag you touched with full hearts.",
		tips = {"The flag shows your color once it is active.", "Restart from Checkpoint in the pause menu costs no life.", "Boss levels have their own single checkpoint at the arena door."},
		stats = {{"Heal", "1 heart"}, {"Costs a life", "No"}},
	},
	{
		id = "starcoins", cat = "basics", name = "Star Coins",
		where = "Every level", glyph = "*", color = {1.0, 0.86, 0.3},
		desc = "Three large star coins are hidden in every level. They are worth 1000 points each and are the main treasure for unlocking costumes and badges.",
		tips = {"Look above the main path and behind side platforms.", "A level record keeps your best star coin count.", "You can replay a level to hunt for the ones you missed."},
		stats = {{"Per level", "3"}, {"Score each", "1000"}},
	},
	{
		id = "partime", cat = "basics", name = "Par Time",
		where = "Every level of the story", glyph = "T", color = {0.82, 0.72, 1.0},
		desc = "Every story level has a par time. Finish at or under par to earn bonus points and the UNDER PAR badge on the results screen. The timer turns red when par has passed.",
		tips = {"Speed Boots help a lot with tight par times.", "The timer stops the moment you touch the goal flag.", "Time bonus is 25 points for every second under par."},
		stats = {{"Time bonus", "25 points per second under par"}, {"Under par badge", "UNDER PAR!"}},
	},
	{
		id = "score", cat = "basics", name = "Score and Leaderboards",
		where = "Every level", glyph = "P", color = {0.98, 0.8, 0.42},
		desc = "Coins, stomps, broken blocks, pickups, star coins and time all add to your score. Every finished level also goes to the local leaderboard for that level.",
		tips = {"A leaderboard keeps the ten best runs for each level.", "The leaderboard sorts by score first, then by time.", "Finishing a level with no damage is a Perfect Run."},
		stats = {{"Leaderboard size", "10 runs per level"}, {"Stored on this computer", "Yes"}},
	},
	{
		id = "powerups", cat = "basics", name = "Power-up Rules",
		where = "Every level", glyph = "U", color = {0.4, 0.85, 0.55},
		desc = "Item blocks and question-mark pickups share one pool: Feather, Shield, Speed Boots and Magnet. A power-up lasts until you lose a life. You can hold several at once.",
		tips = {"The pool gives Feather, then Shield, then Boots, then Magnet.", "Every third item block gives a power-up; the others give a coin.", "The HUD shows a small chip for each active power-up."},
		stats = {{"Power-ups", "4"}, {"Lasts until", "You lose a life"}},
	},

	{
		id = "handbook_editor", cat = "basics", name = "Level Editor",
		where = "Title -> Level Editor", glyph = "E", color = {0.45, 0.78, 0.95},
		desc = "Build your own level from 53 pieces: ground, water, lava, blocks, platforms, coins, pickups, enemies, hazards, palm trees and sky markers. Paint with the mouse, playtest with Enter and save it under your own name.",
		tips = {"Open the editor from the title menu, or start the game with love . --editor", "Pick a world theme in the editor menu to change the sky and colours.", "Saved levels are listed under Custom Levels on the title screen."},
		stats = {{"Pieces", "53"}, {"Tools", "Brush, Fill, Picker, Eraser"}},
	},
	{
		id = "handbook_tools", cat = "basics", name = "Editor Tools",
		where = "Level Editor", glyph = "2", color = {0.45, 0.78, 0.95},
		desc = "Keys 1 to 4 switch tools: 1 Brush paints single cells while you drag, 2 Rect Fill fills a box you drag, 3 Picker copies the piece under the cursor, 4 Eraser clears every layer on a cell.",
		tips = {"Left mouse paints and right mouse erases. Drag to paint a line.", "Left and Right arrows move through the palette; right click a palette button cycles its variant.", "WASD, the wheel or the middle mouse button pan the view. G toggles the grid."},
		stats = {{"Brush", "Key 1"}, {"Rect Fill", "Key 2"}, {"Picker", "Key 3"}, {"Eraser", "Key 4"}},
	},
	{
		id = "handbook_history", cat = "basics", name = "Undo and Redo",
		where = "Level Editor", glyph = "Z", color = {0.62, 0.44, 0.85},
		desc = "Every paint stroke, fill, erase and move is kept in the history. Step back with Undo and forward again with Redo, or use the buttons in the editor menu.",
		tips = {"Undo: Ctrl+Z. Redo: Ctrl+Y.", "With the Eraser chosen, Delete clears the whole canvas; Ctrl+Z brings it back.", "Undo and Redo are also in the editor menu for mouse play."},
		stats = {{"Undo", "Ctrl+Z"}, {"Redo", "Ctrl+Y"}},
	},
	{
		id = "handbook_share", cat = "basics", name = "Share Codes",
		where = "Level Editor -> Menu -> Export", glyph = "H", color = {0.4, 0.85, 0.9},
		desc = "The editor packs a level into a short text code that starts with PM1:. Send the code to a friend and they can paste it into Import to get the same level back. Cut or damaged codes are rejected.",
		tips = {"Export opens the code window; Ctrl+C copies the code again.", "Import takes a pasted code and loads the level straight away.", "A code carries the name, the world theme and every layer."},
		stats = {{"Prefix", "PM1:"}, {"Copy key", "Ctrl+C"}},
	},
	{
		id = "handbook_custom", cat = "basics", name = "Custom Levels",
		where = "Title -> Custom Levels", glyph = "u", color = {0.55, 0.85, 0.4},
		desc = "Saved levels appear under Custom Levels on the title screen. From there you can play, edit, share or delete them, start a new one, or paint a fresh level from the editor.",
		tips = {"Press Enter in the editor to playtest. Esc in the playtest returns you to the editor with the level intact.", "Custom levels do not touch the story records or the story leaderboards.", "Ctrl+S saves the level from the editor at any time."},
		stats = {{"Save key", "Ctrl+S"}, {"Playtest key", "Enter"}},
	},
	{
		id = "handbook_slots", cat = "basics", name = "Save Slots",
		where = "Title -> Save Slots", glyph = "3", color = {0.98, 0.8, 0.42},
		desc = "Three save slots hold three separate captains. Each slot keeps its own progress, records, leaderboards, statistics, costumes, badges and Field Guide.",
		tips = {"Pick a slot on the Save Slots screen to make it the active one.", "Erasing a slot starts a fresh captain in it.", "The game saves by itself while you play and again when you quit."},
		stats = {{"Slots", "3"}, {"File", "piratemaker_save.json"}},
	},
	{
		id = "handbook_keys", cat = "basics", name = "Keyboard Controls",
		where = "Every screen", glyph = "K", color = {0.9, 0.92, 0.97},
		desc = "Move with Left and Right arrows or A and D. Jump with Space or Z. Run with Shift or X. Pause with Esc or P. F3 shows the frame rate and F11 switches fullscreen.",
		tips = {"Hold Jump for a higher jump, tap it for a short hop.", "In menus, arrows choose and Enter or Space confirms; Esc goes back.", "Change every key on the Key Bindings screen in Options."},
		stats = {{"Move", "Arrows / A D"}, {"Jump", "Space / Z"}, {"Run", "Shift / X"}, {"Pause", "Esc / P"}},
	},
	{
		id = "handbook_pad", cat = "basics", name = "Controller",
		where = "Every screen", glyph = "G", color = {0.6, 0.85, 1.0},
		desc = "Plug in a controller and the game picks it up at once. The left stick or D-pad moves, the A button jumps and confirms, X or the right shoulder runs, Start pauses and B goes back.",
		tips = {"Boss weak points are easy to hit with the A button jump.", "The Options screen shows whether a controller is connected.", "Menus work with the D-pad, A and B."},
		stats = {{"Move", "Stick / D-pad"}, {"Jump", "A"}, {"Run", "X / RB"}, {"Back", "B"}},
	},
	{
		id = "handbook_options", cat = "basics", name = "Options",
		where = "Title -> Options & Controls", glyph = "O", color = {0.62, 0.82, 0.45},
		desc = "Options sets the master, music and sound volumes, fullscreen, screen shake, screen flash, weather, the FPS counter, control hints and high contrast. Every change is saved at once.",
		tips = {"Reset Options returns every setting to its default.", "Key Bindings lets you change the keys for moving, jumping, running and pausing.", "The Music Room plays every track and sound effect of the game."},
		stats = {{"Volumes", "3 sliders"}, {"Saved", "At once"}},
	},
	{
		id = "handbook_badges", cat = "basics", name = "Achievements",
		where = "Title -> Achievements", glyph = "A", color = {0.82, 0.72, 1.0},
		desc = "Badges mark milestones: bosses, coins, star coins, stomps, combos, perfect runs, the editor, costumes, Boss Rush and the Field Guide. A new badge shows a toast and plays a short sound.",
		tips = {"Each badge shows its task in plain words.", "Badges are saved in the active slot.", "Some costumes and badges ask for the same treasure, so progress counts twice."},
		stats = {{"Collected", "Shown on the Achievements screen"}, {"Saved in", "The active save slot"}},
	},
	{
		id = "handbook_costumes", cat = "basics", name = "Costumes",
		where = "Title -> Costumes", glyph = "c", color = {0.92, 0.42, 0.3},
		desc = "Costumes paint the pirate in new colours. Each costume lists its unlock task, and any unlocked costume can be worn at once. All animations stay the same.",
		tips = {"Beat bosses, find star coins, collect coins and clear levels to unlock more.", "The active costume shows on the title screen and inside levels.", "Fashionista unlocks for collecting every costume."},
		stats = {{"Unlocked by", "Records, treasures and badges"}, {"Shown on", "Title screen and in levels"}},
	},
	{
		id = "handbook_bossrush", cat = "basics", name = "Boss Rush",
		where = "Title -> Boss Rush", glyph = "R", color = {1.0, 0.58, 0.25},
		desc = "A challenge mode: pick any boss you have beaten and fight from there to the Tempest Admiral without a break. The clock and the score keep running between bosses, and each boss gives you three fresh lives.",
		tips = {"Boss Rush opens after you beat your first story boss.", "Losing all lives ends the run. Your best time and best score are kept.", "Badges: Rush Hour, Storm Runner (under 5 minutes) and Rush Ace (no lost life)."},
		stats = {{"Bosses in a full rush", "6"}, {"Lives per boss", "3"}},
	},
	{
		id = "handbook_guide", cat = "basics", name = "Field Guide",
		where = "Title -> Field Guide", glyph = "F", color = {0.4, 0.85, 0.55},
		desc = "This almanac. Entries unlock when you meet the enemy, trap, pickup, block, place, boss or world in a level.",
		tips = {"An entry unlocks as soon as its subject is seen on screen.", "Boss pages unlock when the boss fight starts.", "The Basics pages are always open, and Sea Scholar unlocks for completing the guide."},
		stats = {{"Categories", "8"}, {"Entries", "60 and more"}},
	},
	{
		id = "handbook_medals", cat = "basics", name = "Time Medals",
		where = "Every story level", glyph = "m", color = {1.0, 0.82, 0.3},
		desc = "Finish a story level at or under par for a Gold medal, within 20 percent over par for Silver, and within 50 percent over par for Bronze.",
		tips = {"Only your best time counts, so replay a level to improve its medal.", "Level Select shows the medal for every finished level.", "Statistics counts how many medals of each kind you hold."},
		stats = {{"Gold", "At or under par"}, {"Silver", "Up to 20% over par"}, {"Bronze", "Up to 50% over par"}},
	},
	{
		id = "handbook_pause", cat = "basics", name = "Pause Menu",
		where = "Inside a level: Esc or P", glyph = "||", color = {0.9, 0.92, 0.97},
		desc = "Pausing stops the clock and the music. From the pause menu you can resume, restart the level, go back to your last checkpoint, flip screen shake, show the controls or leave the level.",
		tips = {"Restart from Checkpoint costs no life and heals you.", "Restart Level starts the level again with fresh lives and score.", "Your star coins and score from the run are lost if you leave the level."},
		stats = {{"Pause", "Esc or P"}, {"Leaving", "Progress in this run is lost"}},
	},
	{
		id = "handbook_hud", cat = "basics", name = "The HUD",
		where = "Top of every level", glyph = "H", color = {0.98, 0.8, 0.42},
		desc = "The top left panel shows your hearts, lives and power-up chips. The middle panel shows the level name, timer with par, star coins, coins and score. Boss fights add a boss bar under it.",
		tips = {"The timer turns red after par has passed.", "The boss bar shows the phase and how many hits are left.", "When the boss rests, the weak point message flashes in the middle of the bar."},
		stats = {{"Left panel", "Hearts, lives, power-ups"}, {"Middle panel", "Time, stars, coins, score"}},
	},
	{
		id = "handbook_map", cat = "basics", name = "World Map and Unlocking",
		where = "Title -> Continue Voyage", glyph = "w", color = {0.62, 0.82, 0.45},
		desc = "The voyage runs through six worlds of six levels. In each world the levels open in order, and the next world opens when the boss of the current world falls. Level Select lists every level and your best record.",
		tips = {"World 1 is open from the start; every other world needs the previous boss beaten.", "Continue Voyage jumps to the first level you have not cleared yet.", "Level Select lets you replay any unlocked level at any time."},
		stats = {{"Worlds", "6"}, {"Levels per world", "5 plus a boss"}},
	},

	-- Enemies --------------------------------------------------------------
	{
		id = "tooth", cat = "enemy", name = "Tooth",
		where = "Palm Cove and every world", glyph = "T", color = {0.93, 0.8, 0.55},
		desc = "A small walker with big teeth. It marches along a ledge at a steady pace and turns around at walls and at the edge of a drop. It never stops and never chases you.",
		tips = {"Land on its head to stomp it.", "Let it walk off a ledge and it turns back at the edge.", "It is slow, so a short hop is enough to land on it."},
		stats = {{"Score", "100"}, {"Speed", "92"}, {"Stompable", "Yes"}},
	},
	{
		id = "shell_left", cat = "enemy", name = "Pearl Shell (Left)",
		where = "Palm Cove", glyph = "<", color = {0.95, 0.82, 0.76},
		desc = "An old cannon shell that faces left. When you come near and in front of it, it winds up and spits a pearl straight ahead at high speed.",
		tips = {"Jump over the pearl or stay away from its front.", "Stomp it from above; its side hurts.", "The pearl only fires when you are on its left side within about eight tiles."},
		stats = {{"Score", "200"}, {"Pearl speed", "210"}, {"Reload", "2.2 seconds"}},
	},
	{
		id = "shell_right", cat = "enemy", name = "Pearl Shell (Right)",
		where = "Palm Cove", glyph = ">", color = {0.95, 0.82, 0.76},
		desc = "The mirror twin of the left pearl shell. It faces right and fires a pearl to the right when you come near its front.",
		tips = {"Watch the flash before the pearl leaves the shell.", "Stomp it from above.", "Approach from behind and it stays quiet."},
		stats = {{"Score", "200"}, {"Pearl speed", "210"}, {"Reload", "2.2 seconds"}},
	},
	{
		id = "crab", cat = "enemy", name = "Charger Crab",
		where = "Palm Cove and sunny shores", glyph = "R", color = {0.92, 0.42, 0.3},
		desc = "A hot-headed crab that paces back and forth. When you come close on its level, it crouches for a moment and then charges in a straight line until it hits a wall or a ledge.",
		tips = {"Jump over the charge and land behind it.", "After a charge it stops to catch its breath: that is your moment to stomp it.", "The orange flash means it is about to charge."},
		stats = {{"Score", "150"}, {"Charge speed", "255"}, {"Wind-up", "0.42 seconds"}},
	},
	{
		id = "slime", cat = "enemy", name = "Bog Slime",
		where = "Foggy Marsh", glyph = "Z", color = {0.55, 0.85, 0.4},
		desc = "A round blob that rests, squashes flat and hops toward you. It cannot turn in the air, so a hop aimed at you will land where you just stood.",
		tips = {"Stomp it while it sits still.", "Bait a hop by stepping close, then step back.", "It is easy to jump over."},
		stats = {{"Score", "120"}, {"Hop", "Every 1.0 to 1.5 seconds"}, {"Stompable", "Yes"}},
	},
	{
		id = "squid", cat = "enemy", name = "Sky Squid",
		where = "Coral Caves", glyph = "Q", color = {0.75, 0.5, 0.85},
		desc = "A floating squid that hovers in place. Now and then it leaps up toward you and drifts back down to its home spot.",
		tips = {"Wait for it to land back home, then stomp it.", "It bounces off walls while it is in the air.", "It can be stomped at any time from above."},
		stats = {{"Score", "150"}, {"Leap", "Upward, every 1.4 to 2.1 seconds"}, {"Stompable", "Yes"}},
	},
	{
		id = "gull", cat = "enemy", name = "Reef Gull",
		where = "Palm Cove and the open sky", glyph = "G", color = {0.95, 0.95, 0.98},
		desc = "A white sea bird that glides up and down in a wide loop above the path, about four tiles higher than where it was placed.",
		tips = {"Run under it when it rises.", "Jump and stomp when it dips low.", "It turns back after about five tiles each way."},
		stats = {{"Score", "120"}, {"Speed", "115"}, {"Stompable", "Yes"}},
	},
	{
		id = "jelly", cat = "enemy", name = "Spark Jelly",
		where = "Coral Caves", glyph = "J", color = {0.7, 0.6, 1.0},
		desc = "A glowing jellyfish that bobs up and down and slides a little toward you when you come close. Its sparking bell cannot be stomped, and no attack can defeat it.",
		tips = {"Do not touch it from any side: it always costs a heart.", "Wait for it to drift up or away from you before you pass.", "It never follows you far from its home spot."},
		stats = {{"Score", "None"}, {"Stompable", "No"}, {"Defeatable", "No"}},
	},
	{
		id = "bat", cat = "enemy", name = "Cave Bat",
		where = "Coral Caves", glyph = "Y", color = {0.45, 0.35, 0.6},
		desc = "A bat that hangs on the ceiling about a tile and a half above its spot. When you come within about four tiles, it swoops at you in a straight line, then flies home.",
		tips = {"Duck under the swoop or jump over it.", "Stomp it while it hangs still.", "The swoop stops as soon as it hits a wall."},
		stats = {{"Score", "130"}, {"Swoop speed", "235"}, {"Stompable", "Yes"}},
	},
	{
		id = "octopus", cat = "enemy", name = "Ink Octopus",
		where = "Coral Caves", glyph = "O", color = {0.85, 0.45, 0.65},
		desc = "An octopus that sits still and spits a fan of three ink blobs toward you from up to nine tiles away. The blobs fly in an arc and fall with gravity.",
		tips = {"Jump between the blobs or wait for the pause after a volley.", "Stomp it from above.", "The ink is slow enough to see coming."},
		stats = {{"Score", "200"}, {"Volley", "3 blobs"}, {"Reload", "2.3 seconds"}},
	},
	{
		id = "cannon", cat = "enemy", name = "Cannon Turret",
		where = "Ember Volcano and fortresses", glyph = "K", color = {0.5, 0.5, 0.58},
		desc = "A floor cannon that slowly turns its barrel toward you and lobs a cannonball in a high arc from up to ten tiles away.",
		tips = {"Walk under the arc or jump over the ball where it lands.", "Stomp the turret between two shots.", "Its shot is slow and easy to read."},
		stats = {{"Score", "200"}, {"Reload", "2.7 seconds"}, {"Stompable", "Yes"}},
	},
	{
		id = "skeleton", cat = "enemy", name = "Bone Thrower",
		where = "Coral Caves and ruins", glyph = "N", color = {0.9, 0.88, 0.8},
		desc = "A walking skeleton that turns at ledges. When you come within about seven tiles it stops, winds up and throws a bone in an arc toward you.",
		tips = {"Jump the bone or close the gap while it winds up.", "Stomp it from above.", "It stands still while it throws, which makes it an easy target."},
		stats = {{"Score", "170"}, {"Throw range", "480"}, {"Reload", "2.5 seconds"}},
	},
	{
		id = "mummy", cat = "enemy", name = "Dune Mummy",
		where = "Dune ruins and late worlds", glyph = "M", color = {0.8, 0.74, 0.55},
		desc = "A wrapped walker that turns at walls and ledges. It moves much faster than a Tooth, so it closes gaps quickly.",
		tips = {"Stomp it from above or let it walk off a ledge.", "Its green eyes glow just before it turns.", "It is fast, so do not stand in its path."},
		stats = {{"Score", "180"}, {"Speed", "160"}, {"Stompable", "Yes"}},
	},
	{
		id = "keg", cat = "enemy", name = "Powder Keg",
		where = "Ember Volcano", glyph = "a", color = {0.4, 0.3, 0.25},
		desc = "A barrel with a short fuse. When you come close it lights up and explodes after less than a second. The blast hurts you, breaks bricks and crates and chains to other kegs and enemies.",
		tips = {"Keep your distance when you pass one.", "Stomping a keg lights it even faster.", "A well-placed keg clears a crowd of enemies for you."},
		stats = {{"Score", "150"}, {"Fuse", "0.85 seconds"}, {"Blast radius", "150"}},
	},

	-- Traps ----------------------------------------------------------------
	{
		id = "spikes", cat = "hazard", name = "Spikes",
		where = "Every world", glyph = "^", color = {0.8, 0.82, 0.9},
		desc = "Sharp teeth that stick out of the floor. Touching them from the side or from above costs one heart.",
		tips = {"Jump over the patch or use a platform above it.", "A shield blocks the hit and breaks.", "Spikes sit at the bottom of their tile, so jumps clear them easily."},
		stats = {{"Damage", "1 heart"}, {"Stompable", "No"}},
	},
	{
		id = "saw", cat = "hazard", name = "Saw Blade",
		where = "Caves, marsh and citadel", glyph = "%", color = {0.8, 0.82, 0.9},
		desc = "A spinning blade that rolls along its row, covering about four tiles each way from where it was placed. It turns around at walls and at the end of its rail.",
		tips = {"Watch one full loop to learn its rhythm.", "Jump over it when it turns around.", "A shield blocks one cut."},
		stats = {{"Damage", "1 heart"}, {"Speed", "150"}, {"Rail", "4 tiles each way"}},
	},
	{
		id = "geyser", cat = "hazard", name = "Fire Geyser",
		where = "Ember Volcano", glyph = "!", color = {1.0, 0.55, 0.2},
		desc = "A floor vent that warns with smoke, then blasts a tall pillar of flame for about one second, on a fixed three second cycle. The flame reaches three and a half tiles high.",
		tips = {"Cross right after the flames stop, not when the smoke starts.", "The warning sound and smoke mean the blast is next.", "A shield blocks the burn."},
		stats = {{"Damage", "1 heart"}, {"Cycle", "3 seconds"}, {"Blast height", "3.5 tiles"}},
	},

	-- Pickups --------------------------------------------------------------
	{
		id = "gold", cat = "pickup", name = "Gold Coin",
		where = "Every world", glyph = "o", color = {1.0, 0.84, 0.25},
		desc = "The most common treasure of the sea. Every gold coin adds 100 points to your score.",
		tips = {"Coins are pulled toward you when you come close.", "The Magnet power-up pulls coins from far away.", "The Coin Purse badge needs 500 gold coins."},
		stats = {{"Score", "100"}, {"Counts toward", "Coins statistic"}},
	},
	{
		id = "silver", cat = "pickup", name = "Silver Coin",
		where = "Hidden spots and bonus rows", glyph = "c", color = {0.82, 0.86, 0.94},
		desc = "A bright silver coin worth 250 points. It is usually placed in rows that need a jump or a power-up to reach.",
		tips = {"Worth two and a half gold coins.", "Counts as a coin for the Treasure Hoarder badge.", "Often sits over water or between platforms."},
		stats = {{"Score", "250"}, {"Counts toward", "Silver statistic"}},
	},
	{
		id = "diamond", cat = "pickup", name = "Diamond",
		where = "Risky spots and secret paths", glyph = "d", color = {0.45, 0.9, 1.0},
		desc = "A blue diamond worth 500 points. It is the rarest coin and often hides above spikes, lava or a crumbling platform.",
		tips = {"Worth five gold coins.", "The Gem Collector badge needs 50 diamonds.", "Grab it with the Magnet from a safe spot when you can."},
		stats = {{"Score", "500"}, {"Counts toward", "Diamonds statistic"}},
	},
	{
		id = "star", cat = "pickup", name = "Star Coin",
		where = "Three in every level", glyph = "*", color = {1.0, 0.86, 0.3},
		desc = "A large golden star coin worth 1000 points. Every level hides three of them, and they are kept in your record even if you finish with fewer.",
		tips = {"Look high and look off the main road.", "They count toward costumes, badges and the stats screen.", "Replay a level to fill all three stars."},
		stats = {{"Score", "1000"}, {"Per level", "3"}},
	},
	{
		id = "heart", cat = "pickup", name = "Heart",
		where = "Every world", glyph = "+", color = {0.92, 0.32, 0.36},
		desc = "A red heart that heals one lost heart. If you already have all three hearts, it gives you 50 points instead.",
		tips = {"Checkpoints heal you for free, so save hearts for later.", "You can hold at most three hearts.", "A heart pickup never goes to waste."},
		stats = {{"Heal", "1 heart"}, {"At full health", "50 points"}},
	},
	{
		id = "powerup", cat = "pickup", name = "Power-up Pickup",
		where = "Item blocks and special spots", glyph = "?", color = {0.4, 0.85, 0.55},
		desc = "A green badge that gives the next power-up in the pool: Feather, then Shield, then Speed Boots, then Magnet, then back to Feather.",
		tips = {"Every third item block gives a power-up.", "Count the blocks you bump to know which power-up is next.", "The HUD shows which power-ups you hold."},
		stats = {{"Score", "100"}, {"Order", "Feather, Shield, Boots, Magnet"}},
	},
	{
		id = "magnet", cat = "pickup", name = "Magnet",
		where = "Item blocks and special spots", glyph = "M", color = {0.9, 0.35, 0.4},
		desc = "A red horseshoe magnet that pulls coins and gems toward you from about four tiles away, even through walls.",
		tips = {"Great for coin rows over water and spikes.", "It pulls gold, silver, diamonds and star coins.", "It lasts until you lose a life."},
		stats = {{"Score", "100"}, {"Pull radius", "270"}},
	},
	{
		id = "boots", cat = "pickup", name = "Speed Boots",
		where = "Item blocks and special spots", glyph = ">", color = {0.95, 0.65, 0.3},
		desc = "Orange boots that make you run 30 percent faster and leave a little dust trail behind you.",
		tips = {"The best power-up for beating par time.", "You still jump the same height.", "It lasts until you lose a life."},
		stats = {{"Score", "100"}, {"Run bonus", "+30 percent"}},
	},
	{
		id = "feather", cat = "pickup", name = "Feather",
		where = "Item blocks and special spots", glyph = "^", color = {0.45, 0.8, 0.98},
		desc = "A blue feather that gives you one extra jump in the air. Press Jump again at the top of your first jump to double jump.",
		tips = {"The second jump resets every time you touch the ground.", "It opens up high star coins and hidden platforms.", "It lasts until you lose a life."},
		stats = {{"Score", "100"}, {"Air jumps", "1"}},
	},
	{
		id = "shield", cat = "pickup", name = "Shield",
		where = "Item blocks and special spots", glyph = "U", color = {0.4, 0.85, 0.9},
		desc = "A pale blue bubble around you that blocks one hit from an enemy, a trap or a projectile, then breaks.",
		tips = {"A shield does not work while you are in water.", "It does not save you from falling into a pit.", "It breaks with a bright flash and a sound."},
		stats = {{"Score", "100"}, {"Blocks", "1 hit"}},
	},
	{
		id = "life", cat = "pickup", name = "Extra Life",
		where = "Rare and hidden spots", glyph = "1", color = {0.45, 0.9, 0.45},
		desc = "A green badge marked with the number one. It adds one life to your stock for the current run.",
		tips = {"Worth 500 points as well as a life.", "Lives reset when you start a level again.", "Keep one for a boss level."},
		stats = {{"Score", "500"}, {"Extra lives", "+1"}},
	},

	-- Blocks and platforms -------------------------------------------------
	{
		id = "brick", cat = "block", name = "Brick Block",
		where = "Every world", glyph = "B", color = {0.78, 0.42, 0.28},
		desc = "A breakable brick. Bump it from below to smash it. About half of all bricks hide a gold coin. Explosions break bricks too.",
		tips = {"Jump and hit the brick with your head to break it.", "A broken brick does not come back in the same run.", "Powder keg blasts clear whole walls of bricks."},
		stats = {{"Breaks from", "Bump or explosion"}, {"Drops a coin", "Sometimes (about half)"}},
	},
	{
		id = "steel", cat = "block", name = "Steel Block",
		where = "Fortresses and late worlds", glyph = "X", color = {0.55, 0.6, 0.7},
		desc = "The hardest block in the game. Nothing can break it, so treat it as solid ground or a wall that is always in your way.",
		tips = {"Bumping it from below only makes a sound.", "Use it as a safe place to stand.", "Explosions do not scratch it."},
		stats = {{"Breaks from", "Nothing"}, {"Solid", "Always"}},
	},
	{
		id = "ice", cat = "block", name = "Ice Block",
		where = "Frostbite Cliffs", glyph = "I", color = {0.55, 0.85, 1.0},
		desc = "A solid block covered in ice. When you stand on ice you slide a long way before you stop, so plan your stops early.",
		tips = {"Start your jump earlier than you think.", "You can still steer left and right while sliding.", "Let go of the direction key early to stop on a short ledge."},
		stats = {{"Solid", "Yes"}, {"Friction", "Very low"}},
	},
	{
		id = "crate", cat = "block", name = "Crate",
		where = "Every world", glyph = "C", color = {0.68, 0.5, 0.28},
		desc = "A wooden crate. Bump it from below, stomp it from above or blow it up with an explosion. It always drops a gold coin.",
		tips = {"Stomping a crate bounces you like a stomp on an enemy.", "Crates hide coins you would otherwise miss.", "A keg can break a stack of crates at once."},
		stats = {{"Breaks from", "Bump, stomp or explosion"}, {"Drops", "1 gold coin"}},
	},
	{
		id = "itemblock", cat = "block", name = "Item Block",
		where = "Every world", glyph = "?", color = {0.95, 0.76, 0.22},
		desc = "A golden question block. Bump it from below to get its reward: every third item block gives a power-up, the other two give a gold coin. It works only once.",
		tips = {"The block stops moving after it has been used.", "Count your item blocks to predict the power-up.", "Explosions do not break item blocks."},
		stats = {{"Uses", "1"}, {"Reward", "Coin or power-up"}},
	},
	{
		id = "gate", cat = "block", name = "Gate",
		where = "Fortresses and puzzles", glyph = "g", color = {0.62, 0.44, 0.85},
		desc = "A purple barrier that blocks the way while it is closed. Touch any red switch in the level to open every gate; touch a switch again to close them.",
		tips = {"Gates fade when they are open, so you can see through them.", "Find the switch first, then plan your run past the gates.", "You can stand where a gate is while it is open."},
		stats = {{"Opens with", "Any switch"}, {"Blocks", "Player and enemies"}},
	},
	{
		id = "switch", cat = "block", name = "Gate Switch",
		where = "Fortresses and puzzles", glyph = "e", color = {0.95, 0.45, 0.4},
		desc = "A red floor switch that opens or closes every gate in the level when you step on it. It needs a short moment before it can be pressed again.",
		tips = {"Step on it once to open, and avoid stepping on it again.", "Watch the light on top: it shows if the gates are open.", "Switches work from any distance."},
		stats = {{"Cooldown", "0.6 seconds"}, {"Controls", "Every gate in the level"}},
	},
	{
		id = "oneway", cat = "block", name = "One-Way Platform",
		where = "Every world", glyph = "=", color = {0.72, 0.56, 0.34},
		desc = "A thin wooden platform. You can jump up through it from below and land on top of it.",
		tips = {"Use it to climb without needing a wall.", "You cannot drop through it, so jump around the edge.", "It only holds you from above, never from below."},
		stats = {{"Solid from", "Above only"}, {"Thickness", "Thin"}},
	},
	{
		id = "moveh", cat = "block", name = "Moving Platform",
		where = "Caves, marsh and citadel", glyph = "-", color = {0.45, 0.78, 0.95},
		desc = "A blue platform that slides left and right over about five tiles. Stand on it and it carries you along its rail.",
		tips = {"Jump on when it comes to your side.", "It carries you over water and spikes.", "Step off before it turns around if you need to jump."},
		stats = {{"Travel", "2.5 tiles each way"}, {"Speed", "85"}},
	},
	{
		id = "movev", cat = "block", name = "Lift Platform",
		where = "Caves, marsh and citadel", glyph = "|", color = {0.45, 0.78, 0.95},
		desc = "A blue platform that rides up and down along a vertical rail. Stand on it and it lifts you to higher ledges.",
		tips = {"Wait for the lift to come down to you.", "It moves up and down over about two tiles.", "Jump off at the top to reach the next ledge."},
		stats = {{"Travel", "2 tiles up and down"}, {"Speed", "85"}},
	},
	{
		id = "crumble", cat = "block", name = "Crumbling Platform",
		where = "Caves and volcano", glyph = "~", color = {0.82, 0.72, 0.5},
		desc = "A cracked platform that shakes as soon as you step on it, then falls apart after half a second. It comes back a couple of seconds later.",
		tips = {"Do not stop on it: keep moving.", "It reappears in the same spot after it drops.", "Watch for the shake before it falls."},
		stats = {{"Delay", "0.55 seconds"}, {"Returns after", "About 2 seconds"}},
	},
	{
		id = "spring", cat = "block", name = "Springboard",
		where = "Every world", glyph = "S", color = {0.9, 0.45, 0.42},
		desc = "A red spring that bounces you high into the air when you land on it. It sends you much higher than a normal jump.",
		tips = {"Hold Jump as you bounce to go even higher.", "You can reach star coins far above the ground.", "Springs always bounce you, so land on them on purpose."},
		stats = {{"Bounce", "Very high"}, {"Reusable", "Yes"}},
	},

	-- Places and liquids ---------------------------------------------------
	{
		id = "water", cat = "place", name = "Water",
		where = "Coves, caves and marsh", glyph = "w", color = {0.3, 0.55, 0.78},
		desc = "A pool of water. Hold Jump to swim upward and let go to sink. Water slows you down, and a shield does not work while you are in it.",
		tips = {"Swim up in short bursts to save breath and height.", "Enemies and coins can sit under water too.", "Pressing Jump at the surface gives a small leap out of the water."},
		stats = {{"Swim", "Hold Jump"}, {"Shield", "Does not work in water"}},
	},
	{
		id = "lava", cat = "place", name = "Lava",
		where = "Ember Volcano", glyph = "l", color = {1.0, 0.42, 0.12},
		desc = "Molten rock that burns on touch. It costs one heart and throws you back up into the air. If your last heart breaks, you lose a life.",
		tips = {"Jump across or ride a platform over it.", "A shield blocks the burn once.", "Do not stay in it: each touch costs a heart."},
		stats = {{"Damage", "1 heart"}, {"Knockback", "Throws you upward"}},
	},
	{
		id = "checkpoint_flag", cat = "place", name = "Checkpoint Flag",
		where = "Every level", glyph = "k", color = {0.4, 0.85, 0.9},
		desc = "A small flag pole on the ground. Touch it to save your respawn point and heal one heart. When you fall you return to the last flag you touched.",
		tips = {"The flag turns your color when it is active.", "Checkpoints cost nothing, so touch every one you pass.", "Restart from Checkpoint in the pause menu costs no life."},
		stats = {{"Heal", "1 heart"}, {"Activation", "Touching the pole"}},
	},
	{
		id = "goal_flag", cat = "place", name = "Goal Flag",
		where = "The end of every level", glyph = "F", color = {0.98, 0.8, 0.42},
		desc = "A tall flag with a skull mark. Touch the pole to finish the level and see your results. In boss levels the goal stays locked until the boss is beaten.",
		tips = {"The timer stops the moment you touch the flag.", "Boss levels open the goal after the boss falls.", "Your star coins and score go into the record for this level."},
		stats = {{"Finishes", "The level"}, {"Locked in boss levels", "Until the boss falls"}},
	},

	-- Bosses ---------------------------------------------------------------
	{
		id = "boss_kraken", cat = "boss", name = "The Kraken",
		where = "1-B Kraken Grotto", glyph = "K", color = {0.85, 0.45, 0.75},
		desc = "Queen of the Shallows and keeper of Palm Cove. The Kraken fires volleys of ink, slams tentacles up through the arena floor and rains ink from above. After every attack its weak point opens on top of its head for a moment.",
		tips = {"Jump on the glowing weak point while it rests. Three hits end a phase.", "Jump the ink blobs and step away from the tentacle shadows.", "In the last phase the tentacles keep coming during other attacks."},
		stats = {{"Phases", "3"}, {"Hits per phase", "3"}, {"Attacks", "Ink volley, tentacles, ink rain"}},
	},
	{
		id = "boss_golem", cat = "boss", name = "Coral Colossus",
		where = "2-B Colossus Chamber", glyph = "C", color = {0.82, 0.48, 0.42},
		desc = "Guardian of the Deep. The Colossus marches toward you and hurls boulders, slams the ground, raises coral spires and charges across the arena. When a charge hits the wall it sends two shockwaves rolling along the floor.",
		tips = {"Jump over the shockwaves, then stomp its weak point while it rests.", "Lure the charge away from your escape route.", "Three hits open the next phase."},
		stats = {{"Phases", "3"}, {"Hits per phase", "3"}, {"Attacks", "Boulders, slam, spires, charge"}},
	},
	{
		id = "boss_witch", cat = "boss", name = "The Mire Hag",
		where = "3-B Hag's Cauldron", glyph = "H", color = {0.62, 0.82, 0.45},
		desc = "Hex of the Hollow. The Mire Hag drifts through the fog, spitting bubbles and magic orbs, summoning helpers and vanishing in a puff of smoke. Her weak point shows when she stops to rest between spells.",
		tips = {"Stomp her weak point right after she finishes a spell.", "Clear the summoned helpers or jump over them.", "Watch where she reappears after a teleport."},
		stats = {{"Phases", "3"}, {"Hits per phase", "3"}, {"Attacks", "Bubbles, orbs, summon, teleport"}},
	},
	{
		id = "boss_titan", cat = "boss", name = "Rime Behemoth",
		where = "4-B Rime Arena", glyph = "R", color = {0.62, 0.86, 1.0},
		desc = "Heart of the Glacier. The Behemoth drops icicles from above, breathes a freezing gust, slams the ice and charges like an avalanche. Its glowing weak point opens after each attack.",
		tips = {"Keep moving so the icicles miss you.", "Jump the freezing breath and the shockwaves.", "Stomp the weak point three times to break a phase."},
		stats = {{"Phases", "3"}, {"Hits per phase", "3"}, {"Attacks", "Icicles, breath, slam, charge"}},
	},
	{
		id = "boss_dragon", cat = "boss", name = "Cinder Wyrm",
		where = "5-B Wyrm's Lair", glyph = "W", color = {1.0, 0.58, 0.25},
		desc = "Terror of the Crater. The Cinder Wyrm spits fireballs, calls up columns of flame from the floor, swoops across the lair and drops meteors from the ceiling.",
		tips = {"Stand between the flame columns and move when they start to glow.", "Jump over the fireballs and stomp the weak point while the Wyrm rests.", "Keep running when the meteors start to fall."},
		stats = {{"Phases", "3"}, {"Hits per phase", "3"}, {"Attacks", "Fireballs, columns, swoop, meteors"}},
	},
	{
		id = "boss_admiral", cat = "boss", name = "Tempest Admiral",
		where = "6-B Tempest Throne", glyph = "A", color = {0.82, 0.72, 1.0},
		desc = "Lord of the Last Storm and the final guardian of the archipelago. The Admiral calls lightning, fires orbs, pushes a strong wind across the arena and fires a full barrage.",
		tips = {"Jump or dodge the lightning marks on the floor.", "Lean against the wind so it does not push you off the platform.", "Stomp the weak point after every attack. Three clean hits per phase."},
		stats = {{"Phases", "3"}, {"Hits per phase", "3"}, {"Attacks", "Lightning, orbs, wind, barrage"}},
	},

	-- Worlds ---------------------------------------------------------------
	{
		id = "world_1", cat = "world", name = "Palm Cove",
		where = "World 1", glyph = "1", color = {0.98, 0.80, 0.42},
		desc = "Sunny shores and shallow secrets. Start the voyage on warm sand. Learn to jump, stomp and swim before the Kraken wakes in its grotto.",
		tips = {"Boss: The Kraken in 1-B Kraken Grotto.", "Watch for pearl shells and charger crabs on the beach.", "The music is the classic PirateMaker tune."},
		stats = {{"Levels", "6"}, {"Boss", "The Kraken"}, {"Theme", "Beach, water, palm trees"}},
	},
	{
		id = "world_2", cat = "world", name = "Coral Caves",
		where = "World 2", glyph = "2", color = {0.35, 0.85, 0.88},
		desc = "Glowing depths below the tide. Dive under the reef. Crumbling ledges, ink turrets and tight jumps wait in the blue dark.",
		tips = {"Boss: Coral Colossus in 2-B Colossus Chamber.", "Spark Jellies cannot be beaten: wait for them to drift away.", "Bats hang above the path and swoop when you come close."},
		stats = {{"Levels", "6"}, {"Boss", "Coral Colossus"}, {"Theme", "Cave, water, bubbles"}},
	},
	{
		id = "world_3", cat = "world", name = "Foggy Marsh",
		where = "World 3", glyph = "3", color = {0.62, 0.82, 0.45},
		desc = "Crooked trees and murky mist. Tiptoe over sinking platforms while fireflies drift through the fog. The Mire Hag rules the bog.",
		tips = {"Boss: The Mire Hag in 3-B Hag's Cauldron.", "Slimes hop toward you and cannot turn in the air.", "Crumbling platforms give you half a second before they fall."},
		stats = {{"Levels", "6"}, {"Boss", "The Mire Hag"}, {"Theme", "Marsh, fog, fireflies"}},
	},
	{
		id = "world_4", cat = "world", name = "Frostbite Cliffs",
		where = "World 4", glyph = "4", color = {0.62, 0.86, 1.0},
		desc = "Slippery stone and howling snow. Ice blocks make every landing a slide. Watch for icicles and the Rime Behemoth in the pass.",
		tips = {"Boss: Rime Behemoth in 4-B Rime Arena.", "Start your jumps earlier on ice.", "Snow and wind hide small details, so look twice."},
		stats = {{"Levels", "6"}, {"Boss", "Rime Behemoth"}, {"Theme", "Ice, snow, cliffs"}},
	},
	{
		id = "world_5", cat = "world", name = "Ember Volcano",
		where = "World 5", glyph = "5", color = {1.0, 0.58, 0.25},
		desc = "Rivers of fire under a red sky. Lava bubbles below every broken bridge. Powder kegs and fire geysers guard the Cinder Wyrm's lair.",
		tips = {"Boss: Cinder Wyrm in 5-B Wyrm's Lair.", "Lava costs one heart and throws you back up.", "Fire geysers warn with smoke before the blast."},
		stats = {{"Levels", "6"}, {"Boss", "Cinder Wyrm"}, {"Theme", "Volcano, lava, embers"}},
	},
	{
		id = "world_6", cat = "world", name = "Tempest Citadel",
		where = "World 6", glyph = "6", color = {0.82, 0.72, 1.0},
		desc = "Storm towers above the clouds. The last climb. Lightning, wind and the Tempest Admiral stand between you and the Pirate King's crown.",
		tips = {"Boss: Tempest Admiral in 6-B Tempest Throne.", "Gates and switches guard the citadel halls.", "Clear every boss to unlock the Ghost Pirate and the crown."},
		stats = {{"Levels", "6"}, {"Boss", "Tempest Admiral"}, {"Theme", "Towers, rain, storm"}},
	},
}

Guide.by_id = {}
Guide.by_category = {}
for _, category in ipairs(Guide.categories) do
	Guide.by_category[category.id] = {}
end
for _, entry in ipairs(Guide.entries) do
	Guide.by_id[entry.id] = entry
	local list = Guide.by_category[entry.cat]
	if list then
		table.insert(list, entry)
	end
end

function Guide.category(id)
	for _, category in ipairs(Guide.categories) do
		if category.id == id then
			return category
		end
	end
	return nil
end

function Guide.entry(id)
	return Guide.by_id[id]
end

function Guide.is_always_known(entry)
	return entry ~= nil and entry.cat == "basics"
end

function Guide.is_unlocked(id)
	local entry = Guide.by_id[id]
	if not entry then
		return false
	end
	if Guide.is_always_known(entry) then
		return true
	end
	return Save.is_guide_seen(id)
end

-- Mark an entry as seen. Returns true when the entry is new.
function Guide.mark(id)
	if not Guide.by_id[id] then
		return false
	end
	if Guide.is_always_known(Guide.by_id[id]) then
		return false
	end
	return Save.mark_guide(id)
end

function Guide.discovered_in(cat)
	local list = Guide.by_category[cat] or {}
	local count = 0
	for _, entry in ipairs(list) do
		if Guide.is_unlocked(entry.id) then
			count = count + 1
		end
	end
	return count
end

function Guide.discovered_total()
	local count = 0
	for _, entry in ipairs(Guide.entries) do
		if Guide.is_unlocked(entry.id) then
			count = count + 1
		end
	end
	return count
end

function Guide.total_count()
	return #Guide.entries
end

-- Entry ids that mark a whole world as visited when a level of it starts.
function Guide.world_mark(world_id)
	return "world_" .. tostring(world_id)
end

-- Entry id for a boss kind ("kraken" -> "boss_kraken").
function Guide.boss_mark(boss_kind)
	if not boss_kind then
		return nil
	end
	return "boss_" .. tostring(boss_kind)
end

return Guide
