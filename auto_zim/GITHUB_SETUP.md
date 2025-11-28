# GitHub Setup Guide

## Step 1: Install Git

If Git is not installed on your system:

1. **Download Git for Windows**: Visit https://git-scm.com/download/win
2. **Install Git**: Run the installer with default settings
3. **Restart your terminal/IDE** after installation

## Step 2: Configure Git (First Time Only)

Open PowerShell or Command Prompt and run:

```bash
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

## Step 3: Create a GitHub Repository

1. Go to https://github.com and sign in (or create an account)
2. Click the **"+"** icon in the top right → **"New repository"**
3. Name it (e.g., `auto_zim` or `harmony-guardian`)
4. Choose **Public** or **Private**
5. **DO NOT** initialize with README, .gitignore, or license (we already have files)
6. Click **"Create repository"**

## Step 4: Initialize Git and Push

After installing Git, run these commands in your project directory:

```bash
# Navigate to your project
cd C:\Users\HP\Documents\auto_zim

# Initialize git repository
git init

# Add all files
git add .

# Create first commit
git commit -m "Initial commit: Harmony Guardian project with ESP8266 dashboard"

# Add your GitHub repository as remote (replace YOUR_USERNAME and REPO_NAME)
git remote add origin https://github.com/YOUR_USERNAME/REPO_NAME.git

# Push to GitHub
git branch -M main
git push -u origin main
```

## Alternative: Using GitHub Desktop

If you prefer a GUI:

1. **Download GitHub Desktop**: https://desktop.github.com/
2. **Install and sign in** with your GitHub account
3. **File → Add Local Repository** → Select `C:\Users\HP\Documents\auto_zim`
4. **Publish repository** to GitHub (it will create a new repo for you)

## Important Files to Include

The following key files will be pushed:
- ✅ `dashboard.html` - Web dashboard
- ✅ `harmony_guardian.ino` - ESP8266 Arduino code
- ✅ `DASHBOARD_SETUP.md` - Setup instructions
- ✅ `WIRING_DIAGRAM.md` - Hardware wiring guide
- ✅ `README.md` - Project documentation
- ✅ All Flutter/Dart source files

## Files That Will Be Ignored (from .gitignore)

- Build artifacts (`/build/`)
- IDE files (`.idea/`, `*.iml`)
- Flutter cache (`.dart_tool/`)
- Local properties (`local.properties`)

## Troubleshooting

### "git is not recognized"
- Make sure Git is installed and you've restarted your terminal
- Try using Git Bash instead of PowerShell

### Authentication Issues
- Use a Personal Access Token instead of password
- Generate token: GitHub → Settings → Developer settings → Personal access tokens → Tokens (classic)
- Use the token as your password when pushing

### Large Files
- If you have very large files (>100MB), consider using Git LFS or excluding them

---

**Need Help?** Check GitHub's official guide: https://docs.github.com/en/get-started/quickstart

