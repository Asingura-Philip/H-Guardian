# Quick Git Installation Guide

## The Problem
You're seeing: `'git' is not recognized` - This means Git is not installed on your system.

## Solution: Install Git (5 minutes)

### Step 1: Download Git
1. Go to: **https://git-scm.com/download/win**
2. Click the download button (it will auto-detect 64-bit Windows)
3. The file will be named something like: `Git-2.xx.x-64-bit.exe`

### Step 2: Install Git
1. **Run the installer** you just downloaded
2. **Click "Next"** through all the screens (default settings are fine)
3. **Important**: Make sure "Git from the command line and also from 3rd-party software" is selected
4. Click **"Install"** and wait for it to finish
5. Click **"Finish"**

### Step 3: Restart Your Terminal
1. **Close** your current PowerShell/terminal window
2. **Open a new** PowerShell window
3. Test by typing: `git --version`
4. You should see something like: `git version 2.xx.x`

### Step 4: Configure Git (First Time Only)
Open PowerShell and run:
```powershell
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

## Alternative: GitHub Desktop (Easier GUI Option)

If you prefer a visual interface:

1. **Download GitHub Desktop**: https://desktop.github.com/
2. **Install** it (just like any Windows program)
3. **Sign in** with your GitHub account
4. **File → Add Local Repository** → Select `C:\Users\HP\Documents\auto_zim`
5. **Publish repository** button (creates repo and pushes in one click!)

## After Installation

Once Git is installed, you can:

1. **Run the batch script**: Double-click `push_to_github.bat`
2. **Or use PowerShell**:
   ```powershell
   git init
   git add .
   git commit -m "Initial commit"
   git remote add origin https://github.com/YOUR_USERNAME/REPO_NAME.git
   git push -u origin main
   ```

## Verify Installation

After installing, test in PowerShell:
```powershell
git --version
```

If you see a version number, you're good to go! ✅

---

**Need help?** The installation is straightforward - just follow the installer's default options!

