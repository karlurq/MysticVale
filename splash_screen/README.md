# Splash Screen Setup Instructions

## What is this?
This splash screen displays before your main menu when the game starts. It's perfect for showing:
- Studio logos
- Game logos
- Publisher logos
- Any startup branding

## Setup Instructions

### Step 1: Add Your Logo Image
1. Place your logo image (PNG recommended) in the `splash_screen` folder
2. Name it something like `logo.png` or `studio_logo.png`

### Step 2: Configure the Logo in Godot Editor
1. Open `splash_screen/splash_screen.tscn` in Godot
2. Select the `Logo` node in the scene tree
3. In the Inspector, find the **Texture** property
4. Drag your logo image into that property
5. Adjust the size if needed by changing the offset values

### Step 3: Customize the Text (Optional)
1. Select the `PressAnyKeyLabel` node
2. Change the **Text** property to whatever you want
3. Change **Font Size** or add a custom font if desired

### Step 4: Set as Main Scene
You have two options:

#### Option A: Using Godot Editor (Recommended)
1. In Godot, go to **Project** → **Project Settings**
2. Under **Application** → **Run**, find **Main Scene**
3. Click the folder icon and select `splash_screen/splash_screen.tscn`
4. Click **Close**

#### Option B: Manual Edit (Advanced)
1. Open `project.godot` in a text editor
2. Find the line that says `run/main_scene=`
3. Change it to: `run/main_scene="res://splash_screen/splash_screen.tscn"`
4. Save the file

### Step 5: Test It!
1. Press **F5** or click the **Play** button in Godot
2. You should see your splash screen first
3. Press any key or wait 5 seconds
4. It should transition to your main menu

## Customization Options

### Change Timing
In `splash_screen.gd`, find this line:
```gdscript
await get_tree().create_timer(5.0).timeout
```
Change `5.0` to however many seconds you want before auto-skip.

### Change Fade Speed
In the `fade_in_logo()` function:
```gdscript
tween.tween_property(logo, "modulate:a", 1.0, 1.5)
```
Change `1.5` to adjust fade-in speed (in seconds).

### Add Multiple Logos
If you want to show multiple logos in sequence:
1. Duplicate the `Logo` node in the scene
2. Rename them (Logo1, Logo2, etc.)
3. Modify the script to fade them in/out in sequence

### Add Sound
Add an AudioStreamPlayer node and play a sound effect on startup!

## Troubleshooting

**Splash screen doesn't show:**
- Make sure you set it as the main scene (Step 4)
- Check the console for errors

**Can't skip with keyboard:**
- Make sure the scene is running (check console)
- Try clicking with mouse instead

**Main menu path is wrong:**
- Check the path in `splash_screen.gd` at the end of the script
- Update it to match your main menu location

