# How to Upload Mystic Vale to GitHub

## Method 1: Using Git Command Line

### Step 1: Configure Git (First Time Only)
Open Git Bash or Command Prompt and run:

```bash
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

### Step 2: Navigate to Your Project
```bash
cd "C:\Users\karla\Documents\Mystic Vale"
```

### Step 3: Initialize Git Repository
```bash
git init
```

### Step 4: Add All Files
```bash
git add .
```

### Step 5: Create First Commit
```bash
git commit -m "Initial commit - Mystic Vale game"
```

### Step 6: Connect to GitHub Repository
Replace `YOUR_USERNAME` with your GitHub username:

```bash
git remote add origin https://github.com/YOUR_USERNAME/mystic-vale.git
```

### Step 7: Push to GitHub
```bash
git branch -M main
git push -u origin main
```

**If it asks for authentication:**
- Username: Your GitHub username
- Password: Use a **Personal Access Token** (not your password)
  - Create token at: https://github.com/settings/tokens
  - Select "Generate new token (classic)"
  - Check "repo" scope
  - Copy the token and use it as password

---

## Method 2: Using GitHub Desktop (Easier!)

### Step 1: Install GitHub Desktop
- Download from: https://desktop.github.com/
- Install and sign in with your GitHub account

### Step 2: Add Your Project
1. Click **File** → **Add Local Repository**
2. Navigate to: `C:\Users\karla\Documents\Mystic Vale`
3. Click **Add Repository**
4. If it says "not a Git repository", click **Create a repository**

### Step 3: Make First Commit
1. You'll see all your files in the "Changes" tab
2. Add a commit message: "Initial commit - Mystic Vale game"
3. Click **Commit to main**

### Step 4: Publish to GitHub
1. Click **Publish repository** at the top
2. Name: `mystic-vale`
3. Description: "Pixel-art action-platformer made with Godot 4.5"
4. Choose **Private** or **Public**
5. **Uncheck** "Keep this code private" if you want it public
6. Click **Publish repository**

**Done!** Your game is now on GitHub!

---

## What Gets Uploaded?

### ✅ WILL be uploaded (tracked by Git):
- All `.gd` script files
- All `.tscn` scene files
- All `.png`, `.jpg` image files
- All `.mp3`, `.wav`, `.ogg` audio files
- All `.ttf`, `.otf` font files
- `project.godot` file
- Your new `GAME_DESIGN_DOCUMENT.md`

### ❌ Will NOT be uploaded (ignored by .gitignore):
- `.godot/` folder (Godot cache)
- `*.import` files (auto-generated)
- `*.exe` files (your built game)
- `*.pck` files (exported game data)
- Temporary files

---

## Future Updates

### To Upload New Changes:

**Using Git Command Line:**
```bash
cd "C:\Users\karla\Documents\Mystic Vale"
git add .
git commit -m "Description of changes"
git push
```

**Using GitHub Desktop:**
1. Make your changes in Godot
2. Open GitHub Desktop
3. It will show your changes
4. Write a commit message
5. Click **Commit to main**
6. Click **Push origin** at the top

---

## Troubleshooting

### Problem: "Large files detected"
GitHub has a 100MB file size limit. If you have large audio/video files:
1. Use Git LFS (Large File Storage): https://git-lfs.github.com/
2. Or compress the files
3. Or store them elsewhere (Google Drive, etc.)

### Problem: "Permission denied"
- Make sure you're using a Personal Access Token, not your password
- Create one at: https://github.com/settings/tokens

### Problem: "Repository already exists"
If you accidentally created a repo with README:
```bash
git pull origin main --allow-unrelated-histories
git push
```

### Problem: Too many files to upload
If upload is too slow:
1. Check if you included `.godot/` folder (should be ignored)
2. Consider removing large audio files temporarily
3. Upload in smaller commits

---

## Recommended Repository Settings

After uploading, consider:

1. **Add a README.md** - Create a nice project description with screenshots
2. **Add a LICENSE** - Choose MIT, GPL, or "All Rights Reserved"
3. **Add Topics** - Tag your repo: `godot`, `game-dev`, `action-platformer`, `pixel-art`
4. **Add .gitattributes** for better handling of binary files

---

## Example README for Your Repo

Create a `README.md` file like this:

```markdown
# Mystic Vale

A pixel-art action-platformer game inspired by Dead Cells and Hollow Knight.

## Features
- 5 chapters with unique worlds
- Variable jump height mechanics
- Stamina-based dash system
- Boss fights with 3-phase combat
- Coin collection progression system

## Built With
- Godot 4.5
- GDScript

## How to Play
1. Download the latest release
2. Extract the ZIP file
3. Run `Mystic Vale.exe`

## Controls
- **WASD** - Move
- **Space** - Jump
- **Shift** - Dash
- **Mouse/Enter** - Attack
- **E** - Interact

## Development
To run from source:
1. Install Godot 4.5
2. Clone this repository
3. Open `project.godot` in Godot
4. Press F5 to run

## License
[Your chosen license]
```

Save this as `README.md` in your project root.

---

## Quick Reference Card

| Task | Command |
|------|---------|
| Check status | `git status` |
| Add all changes | `git add .` |
| Commit changes | `git commit -m "message"` |
| Push to GitHub | `git push` |
| Pull from GitHub | `git pull` |
| View history | `git log` |
| Create branch | `git branch branch-name` |
| Switch branch | `git checkout branch-name` |

---

**Need help?** Check the full Git documentation: https://git-scm.com/doc

