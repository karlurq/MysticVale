# MYSTIC VALE - GAME DESIGN DOCUMENT

---

## Section I - Game Overview

### Game Concept
**Mystic Vale** is a pixel-art action-platformer that blends atmospheric exploration with combat and boss encounters. Players journey through five distinct worlds, collecting coins, battling enemies, and uncovering the mystery of a forgotten realm. Inspired by Dead Cells and Hollow Knight, the game features tight platforming mechanics, strategic combat, and a progression system based on coin collection.

The player explores atmospheric environments ranging from dungeon depths to coastal shores and mysterious otherworldly dimensions, meeting NPCs who provide guidance and hints about the world's lore.

### Feature Set
- **Pixel-art platforming** with responsive movement, variable jump height, and dash mechanics
- **5-Hit combat system** with melee attacks and stamina-based dashing
- **Boss fights** with multi-phase battles and unique attack patterns
- **Coin collection system** that gates progression - all coins must be collected to unlock portals
- **Checkpoint system** that saves player progress and coin state
- **NPC interactions** with dialogue and guidance
- **Enemy variety** including slimes, skeletons, bats, worms, knights, ghosts, pumpkin men, and more
- **Danger zones** and environmental hazards
- **Atmospheric music** that changes per world and during boss battles
- **Five worlds** with unique themes and multiple maps

### Genre
**Action-Platformer** with exploration and light Metroidvania elements

### Target Audience
**Teens and Adults** (13+) who enjoy:
- Challenging but fair platforming
- Combat with pattern recognition
- Atmospheric exploration
- Pixel-art aesthetics
- Games like Dead Cells, Hollow Knight, and Celeste

### Game Flow Summary
**Main Menu** → **Intro Cutscene** → **Chapter 1: Dungeon** → **Chapter 2: N/A** → **Chapter 3: Burntwood & Dawnspire** → **Chapter 4: Beach & Underwater Dungeon** → **Chapter 5: Otherworld Dungeon** → **Boss Fight** → **Outro**

Players progress linearly through worlds by:
1. Exploring the map
2. Collecting all coins (required)
3. Fighting enemies (optional but necessary for clearing paths)
4. Finding checkpoints to save progress
5. Interacting with NPCs for hints
6. Unlocking the portal by collecting all coins
7. Entering the portal to the next world

### Look and Feel

#### Visual Style
- **Pixel art** with detailed character animations and environmental art
- **Atmospheric lighting** with torches, ambient effects, and parallax backgrounds
- **Cozy yet mysterious** tone that balances danger with wonder

#### World Themes

**Chapter 1 - The Dungeon (Everdew)**
- Dark stone corridors with candles and torches
- Gothic castle interiors with hanging lamps
- Enemies: Slimes, mushrooms, radishes, skeletons, bats
- Atmosphere: Beginner-friendly tutorial zone with basic platforming
- Music: Calm dungeon ambience
- Boss: Chapter 1 Boss with floating movement and multi-phase combat

**Chapter 3 - Burntwood Town & Dawnspire**
- Orange-hued town with friendly NPCs
- Mystical cliffside areas
- Enemies: Worms, pumpkin men, skeletons, ghosts
- Atmosphere: Cozy town transitioning to challenging platforming
- NPCs: Villagers, the Guide (important character)
- Music: Town theme and mystical outdoor music

**Chapter 4 - Coralbay & Sunken Depths**
- **Map 1 (Beach)**: Bright coastal area with beach tilesets and water
  - Enemies: Mermen, crabs, flying creatures
  - Parallax background with boats and ocean
- **Map 2 (Underwater Dungeon)**: Dark underwater castle/dungeon
  - Gothic architecture with lava elements
  - Enemies: Water creatures, traps
- Atmosphere: Beachside serenity transitioning to eerie underwater danger
- Music: Ocean ambience to ominous dungeon themes

**Chapter 5 - The Otherworld Dungeon**
- Dark, otherworldly dimension with lava and traps
- Final area before boss confrontation
- Enemies: Knights, mimics, bats, skeletons
- Hazards: Lava drops, saw traps, arrow traps, danger zones
- Atmosphere: Ominous, mysterious, final challenge
- Music: Deep hollow drones, rhythmic ambient
- Features: Locked doors, collectible sword, no-return zones

#### Art Assets
- **Character sprites**: Attack, Death, Hurt, Idle, Walk animations
- **Enemy sprites**: Varied animations per enemy type
- **Environmental objects**: Candles, chests, torches, lamps, chandeliers
- **Backgrounds**: Multi-layered parallax for depth
- **UI**: Health and stamina bars, coin counter with animated icon, quest text

### Project Scope

#### Number of Worlds/Chapters: **5**
1. Chapter 1 - The Dungeon (2 maps: Ch1_M1, Ch1_M2)
2. Chapter 2 - [Not implemented]
3. Chapter 3 - Burntwood & Dawnspire (2 maps: Map_Town, Map_Boss)
4. Chapter 4 - Coralbay & Sunken Depths (2 maps: ch4m1, ch4m2)
5. Chapter 5 - The Otherworld (1 large map: chapfive)

#### Number of Levels: **7 main maps**
- Ch1_M1, Ch1_M2
- Map_Town, Map_Boss
- ch4m1, ch4m2
- chapfive

#### Number of NPCs: **5+ named NPCs**
- The Guide (important character in Chapter 3)
- Various villagers in Burntwood Town
- NPCs provide dialogue, hints, and world-building

#### Number of Weapons: **1 (built-in melee)**
- Knife/sword melee attack (player's default weapon)
- Optional collectible sword in Chapter 5

#### Number of Enemies: **15+ enemy types**
Including: Slimes, mushrooms, radishes, skeletons, bats, worms, ghosts, pumpkin men, knights, mermen, crabs, mimics, and boss enemies

---

## Section II - Gameplay and Mechanics

### Gameplay

#### Game Progression
Players progress through five worlds in a linear sequence. Each world contains 1-2 maps that must be completed in order. Progression is gated by **coin collection** - the player must collect all coins in a level to activate the portal to the next area.

**Progression Loop:**
1. Enter new level
2. Explore and platform through challenges
3. Fight enemies (optional but helps clear paths)
4. Collect all coins (mandatory)
5. Find checkpoints to save progress
6. Talk to NPCs for hints and lore
7. Once all coins are collected, the portal activates
8. Enter portal → proceed to next level

#### Mission/Challenge Structure

**Primary Mission:**
- **Collect all coins** in each level to unlock the portal
- Coins are scattered throughout the level, some in hard-to-reach places
- Portal displays progress: "Collect all coins! (X/Y)"

**Secondary Challenges:**
- Defeat enemies blocking paths
- Avoid environmental hazards (spikes, lava, danger zones, traps)
- Find hidden coins in secret areas
- Discover checkpoints to save progress
- Complete NPC dialogue for lore and hints
- Defeat optional mini-bosses (like Chapter 1 boss)

#### Puzzle Structure
**Parkour-Based Platforming Puzzles**

All puzzles in Mystic Vale are movement and timing challenges:
- **Variable jump height**: Hold jump longer for higher jumps
- **Dash mechanics**: Use stamina to dash through gaps or evade enemies
- **Enemy hazards**: Enemies patrol platforms, requiring precise timing
- **Moving platforms**: Time jumps between moving surfaces
- **Danger zones**: Instant death zones that require careful navigation

**Examples:**
- Slimes bouncing on platforms - time jumps to avoid contact
- Flying bats patrolling narrow ledges - dash or jump carefully
- Skeletons in corridors - combat or avoidance
- Knights that phase through walls - timing-based evasion
- Saw traps and arrow traps - pattern recognition and timing

#### Objectives

**Main Objective:**
- Collect all coins in each level to activate the portal

**Secondary Objectives:**
- Defeat world bosses (Chapter 1 boss, etc.)
- Find all checkpoints
- Talk to all NPCs for complete lore
- Survive danger zones without dying

#### Play Flow

1. **Enter Level**: Spawn at starting position or last checkpoint
2. **Explore**: Navigate platforming challenges, discover coins
3. **Combat**: Fight or avoid enemies (slimes, bats, skeletons, etc.)
4. **Checkpoint**: Find checkpoint, press E to save progress and coin count
5. **Collect Coins**: Find all coins (HUD shows X/Y collected)
6. **Portal Unlocks**: Once all coins collected, portal activates
7. **Transition**: Press E at portal to load next level
8. **Repeat**: Continue through all worlds
9. **Final Boss**: Confront the boss in the final area
10. **Ending**: Complete the game

### Mechanics

#### Core Systems

**Coin Collection System:**
- Coins are placed throughout each level
- Must collect **ALL** coins to progress
- HUD displays current/total: "5/10"
- Checkpoint saves coin count
- On death, player respawns at last checkpoint with checkpoint coin count restored
- Coins collected after checkpoint are lost on death
- Portal won't activate until all coins are collected

**Combat System:**
- **Melee Attack**: Mouse click or Enter key
- **Attack Damage**: 1 hit per attack
- **Attack Animation**: Knife slash with visual effect
- **Attack Duration**: 0.4 seconds
- **Hitbox Detection**: Enemies take damage when hit by knife hitbox
- **No Stamina Cost**: Attacking doesn't consume stamina (only dashing does)

**Health System (5-Hit System):**
- Player has **5 hits** maximum
- Each enemy hit removes 1 hit
- HUD shows health bar (100% → 80% → 60% → 40% → 20% → 0%)
- At 0 hits, player dies and respawns at last checkpoint
- Invincibility frames after taking damage (0.3 seconds)
- Health can be recovered at checkpoints or through items

**Stamina System (5-Use System):**
- Player has **5 stamina uses** maximum
- Each dash consumes 1 use
- HUD shows stamina bar (100% → 80% → 60% → 40% → 20% → 0%)
- Stamina regenerates slowly after 2 seconds of not dashing
- Regeneration rate: 1 use per second
- Cannot dash when stamina is depleted

**Save/Checkpoint System:**
- Checkpoints placed throughout levels
- Approach checkpoint, press E to save
- Saves: Player position, total coins collected, checkpoint coin state
- On death: Respawn at last checkpoint, coins revert to checkpoint state
- Visual feedback: "Progress Saved! X Coins Secured"

**Death System:**
- Death triggers from: Taking 5 hits, falling into danger zones
- Death animation plays (1 second)
- Screen respawns player at last checkpoint
- Health restored to 5 hits
- Stamina restored to 5 uses
- Coins revert to checkpoint count
- Scene coins restore to visible state (checkpoint coins stay collected)

### How Does the Physical Universe Work?

#### Movement

**General Movement:**
- **Walk/Run**: A/D keys for left/right movement
- **Speed**: 300 units/second on ground, 250 in air
- **Air Control**: Full directional control while airborne
- **Sprite Flipping**: Character faces direction of movement

**Jump System (Variable Height):**
- **Tap Jump**: Minimum height (-550 velocity)
- **Hold Jump**: Maximum height (-1100 velocity) achieved by holding for 0.3s
- **Jump Cut**: Releasing jump early cuts upward momentum (3.5x gravity multiplier)
- **Coyote Time**: 0.1 seconds grace period after leaving ground
- **Jump Buffer**: 0.12 seconds input buffering for responsive jumping

**Dash System:**
- **Activation**: Hold Shift key
- **Dash Speed**: 600 units/second
- **Dash Duration**: 0.2 seconds
- **Stamina Cost**: 1 use per dash
- **Cooldown**: 0.3 seconds between dashes
- **Direction**: Dashes in facing direction or input direction

**Gravity:**
- **Base Gravity**: 2400 units/second²
- **Fast Fall**: 1.5x gravity when falling (snappier feel)
- **Max Fall Speed**: 1600 units/second
- **Jump Cut Gravity**: 3.5x gravity when releasing jump early

#### Objects

**Coins:**
- **Collection**: Automatic on contact
- **Requirement**: All must be collected to unlock portal
- **Persistence**: Tracked by CoinManager autoload
- **Checkpoint Behavior**: Coins collected before checkpoint stay collected on respawn

**Portals:**
- **Activation**: Requires all coins collected in current scene
- **Interaction**: Press E to enter when activated
- **Function**: Transitions to next level via loading screen
- **Feedback**: Shows "Press [E] to enter" when player is in range
- **Locked State**: Shows "Collect all coins! (X/Y)" when locked

**Checkpoints:**
- **Activation**: Press E when in range
- **Function**: Saves player position, coin count, and coin collection state
- **Respawn Point**: Player respawns here on death
- **Feedback**: "Progress Saved! X Coins Secured" message appears
- **Visual**: Area2D collision shape (usually circle or rectangle)

**Danger Zones:**
- **Function**: Instant death on contact
- **Examples**: Lava, spikes, bottomless pits
- **Detection**: Area2D with "danger_zones" group
- **Effect**: Triggers player.die() immediately

**Environmental Hazards:**
- **Saw Traps**: Rotating saw blades
- **Arrow Traps**: Fire arrows at intervals
- **Lava Drops**: Falling lava projectiles
- **Falling Platforms**: Temporary platforms that disappear

#### Actions

**Combat:**
- **Attack Input**: Left mouse button or Enter key
- **Attack Range**: Short melee range (knife hitbox)
- **Attack Cooldown**: None (can spam attack)
- **Attack Animation**: "knife_attack" animation plays
- **Slash Effect**: Visual slash sprite appears
- **Sound**: Knife slash sound effect

**Interaction:**
- **Interact Input**: E key
- **Uses**: 
  - Talk to NPCs
  - Activate checkpoints
  - Enter portals
  - Interact with objects

**Pause:**
- **Pause Input**: Escape key
- **Pause Menu**: Resume, Restart, Return to Main Menu, Settings

#### Talking

**NPC Interaction:**
- Approach NPC until detection range
- Visual prompt appears: "Press [E] to talk"
- Press E to trigger dialogue
- Dialogue displays in console or dialogue box
- NPCs provide: Hints, lore, quest information, world-building

**NPC Behavior:**
- NPCs patrol back and forth in defined areas
- Idle and walk animations
- Can be found in towns and safe areas
- Some NPCs are stationary

#### Combat

**Combat Model:**

**Player Attacks:**
- **Melee (Knife)**: Primary attack, instant damage on contact with enemy hitbox
- **Damage**: 1 hit per attack
- **Hitbox**: Area2D "KnifeHitbox" positioned based on facing direction
- **Range**: Short melee range (~30-50 units)
- **Animation**: Knife attack animation (0.4 seconds)
- **Can Attack While**: Standing, walking, jumping, falling
- **Cannot Attack While**: Dashing, already attacking

**Enemy Behavior:**
Universal enemy behaviors (via UniversalEnemy.gd):

**Patrol Enemies:**
- Move back and forth in defined patrol zones
- Turn around at patrol bounds
- Play walk animation while moving
- Examples: Slimes, mushrooms, skeletons

**Chase Enemies:**
- Detect player in detection range
- Chase player with increased speed
- Face player direction
- Attack when in attack range
- Examples: Worms, pumpkin men, bats

**Flying Enemies:**
- Hover with bobbing motion
- Patrol horizontally while maintaining altitude
- Circle around patrol area
- Examples: Bats, flying creatures

**Enemy Stats (per enemy type):**
- **Health**: 1-3 hits to defeat
- **Damage**: 1 hit (20 damage in percentage) to player per attack
- **Move Speed**: 40-150 units/second
- **Chase Speed**: 150-250 units/second (when chasing)
- **Attack Range**: 50-150 units
- **Detection Range**: 200-800 units
- **Attack Cooldown**: 1.0-2.0 seconds

**Enemy Combat Patterns:**
- **Contact Damage**: Running into enemy deals 1 hit
- **Attack Animations**: Enemies play attack animation before dealing damage
- **Hurt Reaction**: Enemies flash red when hit, play hurt animation
- **Death**: Enemy plays death animation then disappears after 1.5 seconds

**Boss Fights:**

**Chapter 1 Boss (bossch1_4.gd):**
- **Health**: 150 HP
- **Phases**: 3 phases
  - Phase 1 (100-60% HP): Normal speed and aggression
  - Phase 2 (60-30% HP): Increased speed, attack range, and aggression
  - Phase 3 (30-0% HP): Maximum speed, very aggressive, wide attack range
- **Movement**: Floating/hovering with circular orbital patterns
- **Chase Behavior**: Actively pursues player across entire arena
- **Attacks**: 
  - Normal Attack: Melee strike dealing 1 hit
  - Skill1: Special attack (Phase 2+)
  - Summon: Summon minions (Phase 3)
- **Attack Range**: 150-200 units
- **Detection Range**: 800-1200 units (increases per phase)
- **Speed**: 160-250 units/second (increases per phase)
- **Battle Music**: Triggers when player enters arena, pauses background music
- **Defeat**: Boss plays death animation, battle music stops, boss disappears

#### Damage and Recovery

**Taking Damage:**
- Player takes 1 hit from enemy attacks or contact
- Invincibility frames: 0.3 seconds after being hit
- Hurt animation and sound effect play
- Health bar updates in HUD
- Visual: Player sprite flashes or plays hurt animation

**Death:**
- Triggered at 0 hits remaining or entering danger zone
- Death animation plays (~1 second)
- Death sound effect plays
- Screen respawns player at last checkpoint
- All states reset: Health = 5, Stamina = 5
- Coins revert to checkpoint count
- Physics and input disabled during death sequence

**Recovery:**
- Health regeneration: Not automatic
- Recovery sources: Checkpoints restore health (not implemented in current version)
- Stamina regeneration: Automatic after 2 seconds, 1 use per second

**Respawn System:**
- Player respawns at last saved checkpoint position
- All collected coins AFTER checkpoint are lost
- Coins collected BEFORE checkpoint remain collected
- Scene coins regenerate (except checkpoint coins)
- Enemies respawn
- Invincibility: No invincibility after respawn (immediate danger)

### Economy

**Currency: Coins**

**Primary Function:**
- **Progression Gate**: Must collect ALL coins to unlock portal
- **No Trading**: Coins are not spent, only collected
- **Checkpoint System**: Coin count saved at checkpoints

**Collection:**
- Scattered throughout levels (platforming challenges, hidden areas)
- Some coins require defeating enemies to reach
- Some coins in dangerous locations (above spikes, near hazards)
- Some coins in secret areas off the main path

**Tracking:**
- **HUD Display**: "5/10" format (collected/total)
- **Per-Scene Tracking**: Each scene has its own coin count
- **Global Tracking**: Total coins across all scenes tracked by CoinManager
- **Checkpoint Saving**: Coins saved when checkpoint activated
- **Respawn Behavior**: Revert to checkpoint count on death

---

## Section III - Screen Flow

### Screen Flow Chart

```
Splash Screen
    ↓
Intro Cutscene (with music and story panels)
    ├→ Continue Button → Chapter 1 Map 1
    └→ Menu Button → Main Menu
    
Main Menu
    ├→ Play → Chapter Select OR Chapter 1
    ├→ Chapters → Chapter Selection Menu
    │   ├→ Chapter 1 (Dungeon)
    │   ├→ Chapter 3 (Burntwood & Dawnspire)
    │   ├→ Chapter 4 (Beach & Underwater)
    │   └→ Chapter 5 (Otherworld)
    ├→ Settings → Settings Menu
    │   ├→ Audio Settings
    │   └→ Display Settings
    └→ Quit → Exit Game

In-Game
    ├→ ESC → Pause Menu
    │   ├→ Resume → Return to Game
    │   ├→ Restart → Reload Current Level
    │   └→ Main Menu → Return to Main Menu
    └→ Die → Death Screen → Respawn at Checkpoint

Level Complete (All Coins Collected)
    ↓
Portal Activated → Press E → Loading Screen → Next Level

Final Boss Defeated
    ↓
Outro Cutscene → End Credits → Main Menu
```

### Screen Descriptions

#### **Splash Screen**
- **Purpose**: Company/developer logo display
- **Duration**: 2-3 seconds
- **Transition**: Automatic to Intro Cutscene

#### **Intro Cutscene**
- **Purpose**: Story introduction and world setup
- **Contains**: 
  - Background music (Blz - January.mp3)
  - Story panels with text
  - Two buttons: Continue, Menu
- **Actions**:
  - Continue: Plays second cutscene → Chapter 1 Map 1
  - Menu: Plays menu cutscene → Main Menu

#### **Main Menu**
- **Purpose**: Central hub for game access
- **Background**: Animated background with parallax layers
- **Music**: Magic Cliffs theme
- **Options**:
  - **Play**: Start new game or continue
  - **Chapters**: Chapter selection screen
  - **Settings**: Adjust game settings
  - **Quit**: Exit to desktop

#### **Chapter Selection**
- **Purpose**: Choose which chapter to play
- **Displays**: Chapter thumbnails, names, completion status
- **Chapters Available**:
  - Chapter 1: The Dungeon
  - Chapter 3: Burntwood & Dawnspire
  - Chapter 4: Coralbay & Sunken Depths
  - Chapter 5: The Otherworld

#### **Settings Menu**
- **Purpose**: Adjust gameplay, audio, and visual settings
- **Submenus**:
  - **Audio Settings**: 
    - Master volume slider
    - Music volume slider
    - SFX volume slider
  - **Display Settings**: 
    - Fullscreen/Windowed toggle
    - Resolution selection (1280x720, 1920x1080, 2560x1920)
  - **Back Button**: Return to Main Menu

#### **Loading Screen**
- **Purpose**: Transition between levels with loading indicator
- **Contains**: 
  - "LOADING" text
  - Progress indicator or animation
  - Scene loading in background
- **Transition**: Automatic to next level when loaded

#### **In-Game HUD**
- **Purpose**: Display vital information during gameplay
- **Elements**:
  - **Health Bar**: Shows 5 hits remaining (visual bar)
  - **Stamina Bar**: Shows 5 stamina uses remaining (visual bar)
  - **Coin Counter**: "X/Y" display with animated coin icon
  - **Quest Text**: Current objective description
  - **Message Label**: Temporary messages (checkpoint saved, etc.)

#### **Pause Menu**
- **Purpose**: Pause gameplay and access options
- **Trigger**: Press Escape
- **Options**:
  - **Resume**: Return to game
  - **Restart**: Reload current level from beginning
  - **Settings**: Access settings menu
  - **Return to Main Menu**: Exit to main menu

#### **Checkpoint Message**
- **Purpose**: Confirm checkpoint save
- **Display**: Center screen, large gold text
- **Text**: "Progress Saved! X Coins Secured"
- **Duration**: 2 seconds
- **Auto-dismiss**: Fades out after duration

#### **Portal Interaction**
- **Purpose**: Indicate portal status and interaction
- **States**:
  - **Locked**: "Collect all coins! (X/Y)"
  - **Unlocked**: "Press [E] to enter" + level name
- **Visual**: Label above portal

#### **Death Screen**
- **Purpose**: Transition from death to respawn
- **Sequence**:
  1. Death animation plays
  2. Death sound effect
  3. Screen fades briefly
  4. Respawn at checkpoint
  5. Idle animation plays
- **Duration**: ~2 seconds

### Replaying and Saving

**Manual Save:**
- Available at checkpoint stations
- Press E to save
- Saves: Position, coins, checkpoint state

**Auto-Save:**
- None (player must find checkpoints)

**Respawn on Death:**
- Automatic respawn at last checkpoint
- No save file overwrite on death
- Coins revert to checkpoint count

**No Quick Save/Load:**
- Progress only saved at checkpoints
- No save slots (single save file)

### Cheats and Easter Eggs
- None implemented in current version

---

## Section IV - Story, Setting, and Character

### Story and Narrative

#### Backstory
The player awakens in a mysterious dungeon with no memory of how they arrived. The world of Mystic Vale is a forgotten realm filled with ancient magic, strange creatures, and lost souls. As the player explores deeper, they discover that they are not the first to enter this realm - and they may not be the last.

Fragments of story are revealed through:
- NPC dialogue in Burntwood Town
- Environmental storytelling (abandoned areas, mysterious portals)
- The Guide character who provides crucial information
- The final boss encounter (implied to be a fallen princess or guardian)

#### Plot Elements

**World 1 - Chapter 1: The Dungeon (Everdew)**
- Player learns basic movement and combat
- Encounters first enemies: slimes, mushrooms, skeletons
- Discovers coin system and portals
- Escapes the initial dungeon area
- **Boss**: Mysterious floating entity guards the exit

**World 2 - [Not Implemented]**

**World 3 - Chapter 3: Burntwood Town & Dawnspire**
- Player enters a populated town with friendly NPCs
- **The Guide** provides important information about the realm
- NPCs give hints about upcoming challenges
- Transition to mystical cliffside area
- More challenging platforming and enemies

**World 4 - Chapter 4: Coralbay & Sunken Depths**
- Bright coastal area with new enemy types
- Mysterious underwater dungeon entrance
- Descent into dark, gothic underwater castle
- Enemies become more dangerous
- Lava and environmental hazards increase

**World 5 - Chapter 5: The Otherworld Dungeon**
- Final area before ultimate challenge
- Otherworldly dimension with ominous atmosphere
- Difficult platforming with traps and hazards
- Locked doors and special items (collectible sword)
- Leads to final boss confrontation
- **Final Boss**: [Princess/Guardian - implied from project structure]

#### Game Progression
1. Escape the dungeon (Chapter 1)
2. Reach civilization (Chapter 3 - Town)
3. Meet the Guide and learn about the realm
4. Journey through coastal and underwater areas (Chapter 4)
5. Enter the otherworld dimension (Chapter 5)
6. Confront the final boss
7. [Ending - cutscene or outro sequence]

#### Themes
- Mystery and exploration
- Perseverance through challenges
- Forgotten realms and lost civilizations
- Light vs. darkness
- Journey of self-discovery

### Game World

#### General Look and Feel
Mystic Vale is a mysterious realm suspended between reality and dreams. Each world has distinct visual themes ranging from dark dungeons to cozy towns to ominous otherworlds. The pixel art style evokes nostalgia while maintaining modern polish with smooth animations and atmospheric effects.

#### World 1: The Dungeon (Chapter 1)

**General Description:**
Dark stone corridors with Gothic architecture. Candlelit chambers, torch-lit hallways, and mysterious enemies lurking in shadows.

**Physical Characteristics:**
- Stone walls and floors
- Hanging lamps and candles
- Chandeliers and torches
- Dungeon accessories (chests, furniture)
- Vertical and horizontal platforming sections

**Maps:**
- Ch1_M1: Initial dungeon escape
- Ch1_M2: Deeper dungeon with more enemies

**Enemies:**
- Slimes (Ground)
- Mushrooms (Ground)
- Radishes (Ground)
- Skeletons (Dungeon)
- Bats (Sky)

**Boss:**
- Chapter 1 Boss (Floating enemy with 3 phases)

**Connections:**
- Exit portal leads to [Chapter 2/3]

#### World 3: Burntwood Town & Dawnspire (Chapter 3)

**General Description:**
Orange-hued town with friendly NPCs and mystical cliffside areas. Combines cozy civilization with challenging outdoor platforming.

**Physical Characteristics:**
- Town buildings and structures
- Orange/autumn color palette
- Grass and nature elements
- Cliffside platforms
- Wind effects on cliffs

**Maps:**
- Map_Town: Town area with NPCs
- Map_Boss: Cliffside/boss area

**NPCs:**
- The Guide (important character)
- Villagers (dialogue and hints)
- Multiple patrolling NPCs

**Enemies:**
- Worms
- Pumpkin Men
- Skeletons
- Ghosts
- Witches

**Connections:**
- Town entrance from Chapter 1
- Exit to Chapter 4

#### World 4: Coralbay & Sunken Depths (Chapter 4)

**General Description:**
Coastal beach area transitioning to dark underwater dungeon. Bright outdoor section contrasts with eerie underwater gothic castle.

**Map 1 - Beach (ch4m1):**
- Blue sky and ocean background
- Beach tileset with sand
- Parallax boats in background
- Water effects
- **Enemies**: Mermen, crabs, rocks
- **Atmosphere**: Bright and open

**Map 2 - Underwater Dungeon (ch4m2):**
- Gothic castle interior
- Lava elements
- Stone and wood textures
- Dark atmosphere
- **Enemies**: Water creatures, traps
- **Hazards**: Lava, traps

**Connections:**
- Entrance from Chapter 3
- Exit to Chapter 5

#### World 5: The Otherworld Dungeon (Chapter 5)

**General Description:**
Final area before boss. Dark otherworldly dimension with lava, traps, and challenging platforming. Ominous atmosphere with "no going back" zones.

**Physical Characteristics:**
- Otherworldly dimension aesthetics
- Lava drops and lava terrain
- Trap systems (saws, arrows)
- Locked doors requiring keys
- Gothic dungeon elements
- Danger zones

**Map:**
- chapfive: Large final dungeon map

**Enemies:**
- Knights (heavily armored)
- Mimics (disguised enemies)
- Bats
- Skeletons
- [Final Boss]

**Special Features:**
- Collectible Sword
- Locked Area system
- Door Triggers
- No Going Back zones
- Stop Zones
- Transition screens

**Connections:**
- Entrance from Chapter 4
- Leads to Final Boss arena

### Characters

#### Character #1: The Player

**Name:** [Unnamed protagonist]

**Backstory:** 
A mysterious figure who awakens in the dungeon with no memory of their arrival. Their journey through Mystic Vale is one of escape and discovery.

**Personality:** 
Determined, resilient, silent protagonist. Actions speak louder than words.

**Look:**
- Pixel-art character with detailed animations
- Holds a knife/sword
- Wears adventurer clothing
- Animated sprite with:
  - Idle animation
  - Walk/Run animation
  - Jump animation
  - Fall animation
  - Attack animation (knife slash)
  - Hurt animation
  - Death animation
  - Dash animation

**Physical Characteristics:**
- Humanoid figure
- Agile movement
- Can perform variable jumps
- Can dash in any direction
- Combat-ready stance

**Special Abilities:**
- **Variable Jump**: Hold jump for higher jumps
- **Dash**: Short burst of speed (costs stamina)
- **Melee Attack**: Knife slash attack
- **Resilience**: 5-hit health system

**Relationship to Story:**
The protagonist of the journey, seeking escape from Mystic Vale while uncovering its mysteries.

**Statistics:**
- **Max Health**: 5 hits
- **Max Stamina**: 5 uses
- **Movement Speed**: 300 units/s
- **Jump Height**: 550-1100 units (variable)
- **Dash Speed**: 600 units/s
- **Attack Damage**: 1 hit

#### Character #2: The Guide

**Name:** The Guide

**Backstory:**
A mysterious figure who resides in Burntwood Town. Possesses knowledge about Mystic Vale and helps travelers who find themselves in this realm.

**Personality:**
Wise, helpful, enigmatic. Speaks in riddles but provides crucial information.

**Look:**
- NPC sprite with idle and walk animations
- Distinct appearance from other townspeople
- Positioned in important location in town

**Physical Characteristics:**
- Stationary or limited patrol area
- Non-hostile
- Interactable (Press E)

**Special Abilities:**
- Provides important lore
- Gives hints about upcoming challenges
- Explains game mechanics through dialogue

**Relevance to Game Story:**
Central lore character who explains the nature of Mystic Vale and the player's journey.

**Relationship to Other Characters:**
- Known by townspeople
- May have connection to [final boss/princess]

#### Character #3: The Boss (Chapter 1)

**Name:** [Unnamed Floating Entity]

**Backstory:**
A guardian or corrupted entity that blocks the exit from the dungeon. Its true nature is mysterious.

**Personality:**
Aggressive, relentless, phases through multiple attack patterns.

**Look:**
- Large sprite with animated attacks
- Floating/hovering movement
- Attack, Death, Hurt, Idle, Skill, Summon animations
- Glowing or ethereal appearance

**Physical Characteristics:**
- Floats and hovers
- Orbital circular movement
- Phases through 3 combat phases
- Large detection range

**Special Abilities:**
- **Phase 1**: Normal speed and attacks
- **Phase 2** (60% HP): Increased speed and aggression
- **Phase 3** (30% HP): Maximum speed, special attacks
- **Attacks**: Melee strikes, Skill1, Summon
- **Battle Music**: Triggers epic boss music

**Statistics:**
- **Health**: 150 HP
- **Damage**: 1 hit per attack
- **Speed**: 160-250 units/s (increases per phase)
- **Detection Range**: 800-1200 units

**Relevance to Game Story:**
First major challenge, guards the exit from the dungeon, sets tone for boss fights.

#### Character #4: NPCs (Townspeople)

**Names:** Various villagers in Burntwood Town

**Backstory:**
Residents of Burntwood Town who live in this mystical realm.

**Personalities:**
Friendly, helpful, provide dialogue and hints.

**Behavior:**
- Patrol back and forth in town
- Idle and walk animations
- Interactable with E key
- Provide dialogue when approached

**Dialogue Examples:**
- "Hey there, I'm patrolling around."
- [Hints about coin locations]
- [Lore about Mystic Vale]

#### Character #5: Enemies (Various)

**Types:**
- **Slimes**: Bouncing ground enemies
- **Skeletons**: Dungeon patrol enemies
- **Bats**: Flying enemies
- **Worms**: Chase enemies
- **Pumpkin Men**: Aggressive patrol enemies
- **Ghosts**: Phase enemies
- **Knights**: Armored enemies
- **Mimics**: Disguised enemies
- **Mermen**: Water enemies

**Behavior:**
- Patrol zones
- Chase player when detected
- Deal contact damage
- Play attack animations
- Take 1-3 hits to defeat

---

## Section V - Levels

### Level #1: Ch1_M1 (Chapter 1, Map 1)

**Synopsis:**
The player awakens in a dark dungeon and must find their way out by collecting coins and navigating platforming challenges.

**Introductory Material:**
- Player spawns at starting position
- Tutorial message: "Quest: Collect all coins to open the portal. Defeat enemies and find your way out."
- HUD appears showing health, stamina, and coin count

**Objectives:**
- **Primary**: Collect all coins (varies per level design)
- **Secondary**: Find checkpoint, defeat enemies

**Physical Description:**
- Stone dungeon corridors
- Candlelit chambers
- Vertical platforming sections
- Enemy patrol zones
- Hidden coin locations

**Map Features:**
- Starting area (safe)
- Platforming challenges
- Enemy encounters (slimes, mushrooms)
- Checkpoint midway through
- Portal at end (locked until coins collected)

**Encounters:**
- Slimes bouncing on platforms
- Mushroom enemies on ground
- Possible skeleton enemy

**Level Walkthrough:**
1. Spawn at start
2. Move right, learn basic movement
3. First jump challenge
4. Collect first coins
5. Encounter first slime
6. Learn combat (attack slime)
7. Continue platforming
8. Find checkpoint (press E to save)
9. More platforming challenges
10. Collect remaining coins
11. Return to portal
12. Portal activates (all coins collected)
13. Press E to enter portal
14. Transition to Ch1_M2

**Closing Material:**
- Loading screen to Ch1_M2

### Level #2: Ch1_M2 (Chapter 1, Map 2)

**Synopsis:**
Deeper dungeon with more enemies and challenging platforming. Culminates in boss fight.

**Introductory Material:**
- Loading screen
- Spawn at start of Ch1_M2
- Quest: "Quest: Collect all coins to open the portal. Clear the path ahead and escape."

**Objectives:**
- **Primary**: Collect all coins
- **Secondary**: Defeat Chapter 1 boss, find checkpoints

**Physical Description:**
- Larger dungeon area
- More vertical platforming
- Boss arena at end
- Multiple enemy types

**Encounters:**
- Slimes, mushrooms, skeletons
- Bats flying in patterns
- **Boss**: Chapter 1 Boss (floating entity)

**Level Walkthrough:**
1. Enter from Ch1_M1
2. Navigate dungeon corridors
3. Collect coins from platforming sections
4. Find checkpoint
5. Continue to boss area
6. Trigger boss battle music
7. Fight Chapter 1 Boss (3 phases)
8. Defeat boss
9. Boss disappears, music returns
10. Collect final coins if needed
11. Portal activates
12. Enter portal to next world

**Closing Material:**
- Transition to Chapter 3

### Level #3: Map_Town (Chapter 3 - Burntwood Town)

**Synopsis:**
Peaceful town area with NPCs providing lore and hints. Safe zone with no enemies.

**Introductory Material:**
- Loading screen
- Spawn at town entrance
- Quest: "Quest: Look for the townspeople and find the Guide. She may hold the answers you seek."

**Objectives:**
- **Primary**: Collect all coins in town
- **Secondary**: Talk to all NPCs, find the Guide

**Physical Description:**
- Orange-hued town buildings
- Grass and nature elements
- Town streets with NPCs
- Hidden coins in alleyways
- Checkpoint in town center

**NPCs:**
- The Guide (important character)
- Various townspeople
- Patrolling villagers

**Encounters:**
- No enemies (safe zone)
- NPC dialogues

**Level Walkthrough:**
1. Enter town
2. Explore and talk to NPCs
3. Find the Guide
4. Learn about upcoming challenges
5. Collect coins scattered in town
6. Find checkpoint and save
7. Collect all coins
8. Portal activates at town exit
9. Enter portal to Map_Boss

**Closing Material:**
- Transition to Map_Boss

### Level #4: Map_Boss (Chapter 3 - Dawnspire/Boss Area)

**Synopsis:**
Mystical cliffside area with challenging platforming and enemies.

**Introductory Material:**
- Spawn at area entrance
- Quest: "Quest: Collect all coins to open the portal. Defeat enemies and find your way out."

**Objectives:**
- **Primary**: Collect all coins
- **Secondary**: Defeat enemies, complete platforming challenges

**Physical Description:**
- Cliffside platforms
- Mystical atmosphere
- Wind effects
- Vertical challenges

**Encounters:**
- Worms
- Pumpkin Men
- Skeletons
- Ghosts

**Level Walkthrough:**
1. Enter from town
2. Navigate cliffside platforms
3. Avoid/defeat enemies
4. Collect coins from difficult locations
5. Find checkpoint
6. Complete final platforming section
7. Collect all coins
8. Portal activates
9. Enter portal to Chapter 4

**Closing Material:**
- Transition to ch4m1

### Level #5: ch4m1 (Chapter 4 - Beach)

**Synopsis:**
Bright coastal area with new water-themed enemies.

**Objectives:**
- **Primary**: Collect all coins
- **Secondary**: Defeat beach enemies

**Physical Description:**
- Beach tileset
- Blue sky and ocean background
- Parallax boats
- Sandy platforms

**Encounters:**
- Mermen
- Crabs
- Rocks (enemies)

**Closing Material:**
- Portal to ch4m2

### Level #6: ch4m2 (Chapter 4 - Underwater Dungeon)

**Synopsis:**
Dark underwater dungeon with lava and traps.

**Objectives:**
- **Primary**: Collect all coins
- **Secondary**: Avoid traps, defeat enemies

**Physical Description:**
- Gothic underwater castle
- Lava elements
- Trap systems

**Encounters:**
- Water creatures
- Saw traps
- Arrow traps

**Closing Material:**
- Portal to Chapter 5

### Level #7: chapfive (Chapter 5 - Otherworld)

**Synopsis:**
Final area with maximum difficulty. Lava, traps, locked doors, and final boss.

**Objectives:**
- **Primary**: Collect all coins
- **Secondary**: Find collectible sword, defeat final boss

**Physical Description:**
- Otherworldly dungeon
- Lava drops
- Comprehensive trap systems
- Locked areas

**Encounters:**
- Knights
- Mimics
- Bats
- Skeletons
- **Final Boss**

**Closing Material:**
- Boss defeated → Outro cutscene → Credits → Main Menu

---

## Section VI - Interface

### Visual System

#### HUD (Heads-Up Display)

**Health Bar:**
- **Position**: Top-left corner
- **Style**: Red bar with black border
- **Range**: 5 segments (5 hits = 100%, 4 hits = 80%, etc.)
- **Updates**: Real-time when taking damage

**Stamina Bar:**
- **Position**: Below health bar
- **Style**: Blue bar with black border
- **Range**: 5 segments (5 uses = 100%, 4 uses = 80%, etc.)
- **Updates**: Real-time when dashing and regenerating

**Coin Counter:**
- **Position**: Top-right corner
- **Display**: "X/Y" format (collected/total)
- **Style**: Gold text with animated coin icon
- **Icon**: Spinning coin animation
- **Updates**: Real-time when collecting coins

**Quest Text:**
- **Position**: Top-center or left side
- **Display**: Multi-line text box
- **Content**: Current objective description
- **Examples**:
  - "Quest: Collect all coins to open the portal."
  - "Quest: Defeat the boss and all the enemies."
  - "Quest: Look for the townspeople and find the Guide."

**Message Label:**
- **Position**: Center screen
- **Display**: Large gold text with black outline
- **Usage**: Temporary messages (2-3 seconds)
- **Examples**:
  - "Progress Saved! 15 Coins Secured"
  - "Checkpoint Activated"

**Interaction Prompts:**
- **Position**: Above interactable objects
- **Display**: Small white text
- **Examples**:
  - "Press [E] to save"
  - "Press [E] to talk"
  - "Press [E] to enter"
  - "Collect all coins! (5/10)"

### Menus

#### Main Menu
- **Background**: Animated parallax background
- **Buttons**: Play, Chapters, Settings, Quit
- **Style**: Pixel-art themed with hover effects
- **Music**: Main menu theme (Magic Cliffs)

#### Pause Menu
- **Trigger**: Escape key
- **Overlay**: Semi-transparent dark overlay
- **Buttons**: Resume, Restart, Settings, Return to Main Menu
- **Style**: Consistent with main menu

#### Settings Menu
- **Categories**: Audio, Display
- **Audio Controls**: Volume sliders for Master, Music, SFX
- **Display Controls**: Fullscreen toggle, resolution dropdown
- **Apply Button**: Confirm changes
- **Back Button**: Return to previous menu

#### Chapter Select Menu
- **Layout**: Grid or list of chapter thumbnails
- **Info**: Chapter name, thumbnail, completion status
- **Select Action**: Click to load chapter

### Rendering System

**Resolution**: 1280x720 (default), scalable to 1920x1080, 2560x1920

**Rendering Method**: Mobile renderer (for performance)

**Texture Filtering**: Nearest-neighbor (pixel-perfect)

**Viewport Stretch Mode**: Canvas items (maintains aspect ratio)

**Z-Index Layers:**
- Background: -100 to -1
- Game World: 0
- Enemies: 0
- Player: 1
- UI Elements: 10-100
- Messages: 100-1000

### Camera

**Camera Type**: 2D Follow Camera

**Follow Target**: Player

**Smoothing**: Enabled for smooth camera movement

**Limits**: Set per level to prevent showing areas outside map

**Zoom**: Fixed zoom level for consistent view

**Boundaries**: Defined by TileMap or level bounds

### Lighting Models

**Ambient Lighting**: Per-scene background color

**Light Sources:**
- Candles (point lights)
- Torches (point lights with flicker)
- Lamps (static lights)
- Chandeliers (multiple point lights)

**Shadows**: Not implemented (2D game)

**Effects:**
- Glow on certain objects
- Particle effects for fire
- Animated light flicker

---

## Section VII - Control System

### How Does the Player Control the Game?

**Keyboard Controls:**

**Movement:**
- **A / Left Arrow**: Move Left
- **D / Right Arrow**: Move Right
- **W / Up Arrow**: (Not used for jumping)
- **S / Down Arrow**: (Not used)

**Jump:**
- **Spacebar**: Jump (tap for short jump, hold for high jump)

**Dash:**
- **Shift**: Dash in facing direction (costs 1 stamina)

**Attack:**
- **Left Mouse Button**: Melee attack
- **Enter**: Alternate attack button

**Interact:**
- **E**: Interact (talk to NPCs, save at checkpoints, enter portals)

**Pause:**
- **Escape**: Open pause menu

**Controller Support:**
- Gamepad buttons mapped to equivalent actions
- Left stick: Movement
- A button: Jump
- B button: Attack
- X button: Dash
- Y button: Interact
- Start: Pause

### Specific Commands

| Action | Keyboard | Controller | Function |
|--------|----------|------------|----------|
| Move Left | A | Left Stick Left | Walk/run left |
| Move Right | D | Left Stick Right | Walk/run right |
| Jump | Space | A Button | Variable height jump |
| Dash | Shift | X Button | Quick burst movement |
| Attack | LMB / Enter | B Button | Melee knife attack |
| Interact | E | Y Button | Talk/save/enter portal |
| Pause | Escape | Start | Open pause menu |

---

## Section VIII - Audio

### Music

**Main Menu Music:**
- Track: "Magic Cliffs"
- Style: Mystical, atmospheric
- Loop: Yes

**Intro Music:**
- Track: "Blz - January.mp3"
- Style: Cinematic, emotional
- Loop: No (plays during cutscene)

**Chapter 1 Music:**
- Style: Calm dungeon ambience
- Mood: Mysterious, exploratory
- Loop: Yes

**Chapter 3 Music:**
- Style: Town theme (cozy), mystical outdoor
- Mood: Safe, peaceful (town), adventurous (cliffs)
- Loop: Yes

**Chapter 4 Music:**
- Style: Ocean ambience, ominous dungeon
- Mood: Serene (beach), tense (underwater)
- Loop: Yes

**Chapter 5 Music:**
- Track: "Big Deep Hollow Drone with Rhythmic Distant Elements"
- Style: Ominous, otherworldly
- Mood: Final area tension
- Loop: Yes

**Boss Battle Music:**
- Track: "09. Battle Theme II (full).mp3"
- Style: Epic, intense
- Mood: High-stakes combat
- Loop: Yes
- **Special**: Pauses background music, resumes after boss defeated

### Sound Effects

**Player SFX:**
- **Jump**: Jump sound
- **Dash**: Dash/whoosh sound
- **Attack**: Knife slash sound
- **Hurt**: Damage grunt
- **Death**: Death sound
- **Footsteps**: (Not implemented)

**Enemy SFX:**
- **Attack**: Enemy attack sounds
- **Hurt**: Hit impact sound
- **Death**: Enemy death sound
- **Ambient**: Enemy idle sounds (slimes, bats, etc.)

**Environment SFX:**
- **Coin Collect**: Coin pickup sound ("coin-recieved.mp3")
- **Checkpoint Save**: (Visual feedback only)
- **Portal Activate**: Portal sound
- **Trap Activation**: Saw/arrow trap sounds
- **Danger Zone**: (No sound, instant death)

**UI SFX:**
- **Button Click**: Menu button sound
- **Menu Navigate**: Selection change sound
- **Confirm**: Confirmation sound
- **Cancel**: Back/cancel sound

### Audio System

**Audio Buses:**
- **Master**: Main volume control
- **Music**: Background music tracks
- **SFX**: Sound effects

**Volume Control:**
- Adjustable in Settings menu
- Sliders for Master, Music, SFX
- Saved in game settings

**Audio Nodes:**
- **AudioStreamPlayer**: Background music (persists across scenes)
- **AudioStreamPlayer2D**: Positional SFX (attached to objects)
- **SFX Nodes**: One-shot sounds triggered by events

### Help System

**No Built-In Help:**
- No tutorial system beyond first level
- Learning by doing

**External Help:**
- README files in project
- Comments in code

---

## Technical Specifications

### Engine
**Godot 4.5** (Forward Plus renderer)

### Programming Language
**GDScript** (Godot's native scripting language)

### Resolution
- Default: 1280x720
- Windowed/Fullscreen modes available
- Scalable to 1920x1080, 2560x1920

### Platform
- **Primary**: Windows (PC)
- **Potential**: Linux, macOS, Web (HTML5), Mobile (Android/iOS)

### File Structure
- **Organized by chapters**: Chap1, ch-3, ch4, chapter_five
- **Shared resources**: Player.gd, GameState.gd, CoinManager.gd
- **Autoloads**: GameState, CoinManager
- **Main scenes**: splash_screen, intro, Main Menu, gameplay levels

### Autoload Singletons
1. **GameState**: Persistent game state (currency, inventory)
2. **CoinManager**: Coin tracking across all scenes

### Save System
- **Save File**: user://save_game.json
- **Contains**: Currency, inventory (GameState)
- **Checkpoint Data**: Stored in CoinManager (not persisted to disk in current version)

---

## Development Notes

### Completed Features
✓ Player movement with variable jump
✓ Dash system with stamina
✓ Combat system with melee attacks
✓ Enemy AI (patrol, chase, flying)
✓ Boss fight with 3 phases
✓ Coin collection system
✓ Checkpoint system
✓ Portal system with coin gate
✓ 5-Hit health system
✓ 5-Use stamina system
✓ Death and respawn
✓ HUD with health, stamina, coins
✓ Main menu and pause menu
✓ Settings menu
✓ Chapter select
✓ Loading screens
✓ Intro and outro cutscenes
✓ Multiple worlds (5 chapters)
✓ Multiple levels (7 maps)
✓ Multiple enemy types (15+)
✓ NPC system with dialogue
✓ Battle music system for bosses
✓ Sound effects for all actions
✓ Animated sprites for all characters

### Known Limitations
- Chapter 2 not implemented (skips to Chapter 3)
- No health pickups/recovery items
- No additional weapons (single melee attack)
- No ability upgrades or power-ups
- No shop or trading system
- No dialogue box UI (console-only for NPCs)
- Save system doesn't persist to disk on death (checkpoint-based only)

### Future Expansion Possibilities
- Chapter 2 implementation
- More boss fights
- Additional enemy types
- Weapon variety
- Ability upgrades (double jump, wall jump, etc.)
- Health/stamina pickups
- Dialogue box UI
- More NPCs with deeper story
- Expanded lore and ending
- New Game+ mode
- Speedrun timer
- Achievement system

---

## Credits

### Game Development
- **Developer**: [Your Name/Team Name]
- **Engine**: Godot 4.5
- **Project Name**: Mystic Vale

### Asset Sources
- Character sprites: Custom pixel art
- Enemy sprites: Custom pixel art
- Tileset: Custom/public domain
- Music: Various artists (see individual track credits)
- Sound effects: Various sources

---

**Document Version**: 1.0  
**Last Updated**: October 26, 2025  
**Game Version**: Current Build  

---

*This document is a living document and will be updated as the game evolves.*

