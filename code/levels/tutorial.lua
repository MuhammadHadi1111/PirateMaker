-- Three short tutorial lessons that teach the core moves of the game.

return {
	{
		id = "tut-1",
		name = "Lesson 1: Run and Jump",
		par = 60,
		lesson = "move",
		intro = "Hold Right to run, Space to jump. Hold Space longer to jump higher. Collect the coins and reach the flag.",
		map = [[
                                                                        
                                                                        
                                                                        
                                                                        
                                                                        
                                                                        
                                                                        
                          ooo                                           
                                                                        
           ooo       ooo            ooo                                 
   p  ooo       T          ooo             ooo                       F  
################wwww####################wwww############################
################wwww####################wwww############################
]],
	},
	{
		id = "tut-2",
		name = "Lesson 2: Stomp and Bump",
		par = 60,
		lesson = "combat",
		intro = "Jump on enemies from above to stomp them. Jump into the golden blocks from below to break out coins and power-ups.",
		map = [[
                                                                        
                                                                        
                                                                        
                                                                        
                                                                        
                    ?        ?        ?                                 
                                                                        
                                                                        
               ooo       ooo       ooo                                  
           ooo                                                          
   p  ooo      T      T      R       ooo        ooo                F    
################wwww####################wwww############################
################wwww####################wwww############################
]],
	},
	{
		id = "tut-3",
		name = "Lesson 3: Power-ups and Checkpoints",
		par = 75,
		lesson = "power",
		intro = "Power-ups give special moves: the feather double jumps, the shield blocks a hit, the magnet pulls coins. Touch the flag pole to save your spot.",
		map = [[
                                                                        
                                                                        
                                                                        
                                                                        
                                                                        
              ?                                                         
                                                                        
                   ooo        f         ooo                             
                                                                        
                                                               ooo      
   p  ooo   *   k       ooo        ooo     ooo    u   ooo            F  
################wwww####################wwww############################
################wwww####################wwww############################
]],
	},
	{
		id = "tut-4",
		name = "Lesson 4: Platforms and Springs",
		par = 75,
		lesson = "platform",
		intro = "Jump up through thin platforms and land on top. Step on a springboard to bounce high. Crumbling platforms fall after a moment and come back later.",
		map = [[
                                                                        
                                                                        
                                                                        
                                                                        
                                                                        
                                                                        
               ooooo        ooo                                         
              =======                     oo*o      ooooo               
                                         ~~~~~~      ---                
                                                                        
   pooo  oo      k           S                             ooo     F    
########################################################################
########################################################################
]],
	},
	{
		id = "tut-5",
		name = "Lesson 5: Water, Lava and Traps",
		par = 80,
		lesson = "traps",
		intro = "Hold Jump to swim upward in water. Lava costs a heart and tosses you back up. Jump over spikes and cross fire geysers right after the flames stop.",
		map = [[
                                                                        
                                                                        
                                                                        
                                                                        
                                                                        
                                                                        
                                                                        
                                                                        
               ooo   *                                 ooo              
                    oooo               oo                               
   pooo                          k ooo       h     ^     !   ooo   F    
###################wwwwww##############ll###############################
###################wwwwww##############ll###############################
]],
	},
	{
		id = "tut-6",
		name = "Lesson 6: Gates, Crates and Kegs",
		par = 85,
		lesson = "blocks",
		intro = "Step on the red switch to open every purple gate. Stomp crates to break them. Stay away from powder kegs: they light up when you come close.",
		map = [[
                                                                        
                                                                        
                                                                        
                              g                                         
                              g                             a           
                              g                          =======        
                              g                                         
                              g                       *                 
                              g                ???                      
           oooo    ooo        g            ooo                          
   pooo                  e    g     k  ooo  C                ooo   F    
########################################################################
########################################################################
]],
	},
}
