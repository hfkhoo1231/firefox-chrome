# firefox-chrome

Personal Firefox UI configuration based on [Argon](https://github.com/rs4t/argon-firefox) with permanent 1-line **Compact** mode (no add-on required) and a narrower address bar (`clamp(200px, 20vw, 560px)`).

## Quick Install

**Windows (PowerShell):**
```powershell
irm https://raw.githubusercontent.com/hfkhoo1231/firefox-chrome/main/install.ps1 | iex
```

**Linux / macOS (Bash):**
```bash
curl -fsSL https://raw.githubusercontent.com/hfkhoo1231/firefox-chrome/main/install.sh | bash
```

*(On Linux/macOS, if there is extra gap on the top-right around the window buttons, adjust `--h-caption-width` in `userChrome.css`.)*

## Manual Install

1. Open `about:support` in Firefox → **Profile Folder** → **Open Folder**.
2. Clone this repo into the profile's `chrome` folder:
   ```bash
   git clone git@github.com:hfkhoo1231/firefox-chrome.git chrome
   ```
3. Copy `chrome/user.js` one level up into the profile root (next to `chrome/`).
4. **Fully restart Firefox** (close all windows, then reopen).
5. *(Optional, once)* Right-click the toolbar → **Customize Toolbar…** and remove any flexible spaces around the address bar.
