# Earphone Volume Limiter

A small Windows app that protects your ears.

> **Works only on Windows (Windows 10 and Windows 11).** It does not work on Mac, Linux, Android or iPhone.

- When you use **earphones or headphones**, it stops the volume from going above a limit you choose (default **30%**).
- When you use your **laptop speakers**, there is **no limit**.
- It runs quietly as a small headphone icon on the taskbar and starts by itself when Windows starts.

> Telugu instructions are in [README_Telugu.txt](README_Telugu.txt).

---

## What you need

- A Windows 10 or Windows 11 computer.
- Nothing else. It uses PowerShell, which is already part of Windows.

---

## How to install

1. On this GitHub page, click the green **Code** button, then click **Download ZIP**.
2. Right-click the downloaded ZIP file and choose **Extract All**.
3. Open the extracted folder. Keep all the files together in the same folder.
4. Double-click **`Start.bat`**.

That's it. A **headphone icon** appears on the taskbar (near the clock).

You only need to do this once. From now on it starts by itself every time you turn on your computer.
It also puts an **Earphone Volume Limiter** shortcut on your desktop.

> If Windows shows a blue "Windows protected your PC" box, click **More info**, then **Run anyway**.
> This happens because the file was downloaded from the internet.

---

## How to use it

**The icon tells you the state:**

| Icon | Meaning |
|------|---------|
| Green headphones | Limiter is **ON** |
| Grey headphones with a red line | Limiter is **OFF** |

**Turn the limiter ON or OFF:**
- Left-click the headphone icon, **or**
- Press **Ctrl + Alt + H** on your keyboard.

**Change the settings:** right-click the headphone icon. You will see:

| Menu item | What it does |
|-----------|--------------|
| (top line) | Shows the sound device in use and the current volume |
| Max volume | Choose the limit for earphones: 10% to 100% |
| Night mode (10 PM - 6 AM) | Uses an even lower limit at night |
| Break reminder | Reminds you to rest your ears after 30, 45, 60, 90 or 120 minutes (or Off) |
| Show notifications | Turn the "earphones connected" pop-up messages on or off |
| Start with Windows | Turn auto-start on or off |
| Open Sound settings | Opens the Windows sound settings |
| Exit | Closes the app for now |

Your settings are saved and remembered after a restart.

---

## Files in this folder

| File | What it does |
|------|--------------|
| `Start.bat` | Installs (or updates) the app and starts it. Double-click once. |
| `Stop.bat` | Stops the app right now. It will start again next time Windows starts. |
| `Status.bat` | Checks if the app is installed, running and set to start with Windows. |
| `Uninstall.bat` | Removes the app completely. |
| `EarphoneLimiter.ps1` | The main program. Do not open it directly; use `Start.bat`. |
| `README_Telugu.txt` | Instructions in Telugu. |

---

## How to update

Download the new version and double-click `Start.bat` again. It replaces the old version and keeps your settings.

## How to uninstall

Double-click **`Uninstall.bat`**. It stops the app and removes it, its shortcuts and its settings.

---

## Problems?

**It does not start by itself after I restart the laptop.**
1. Double-click `Start.bat` once more. This sets up auto-start again (version from December 2026 and newer uses two ways to start, so it is more reliable).
2. Double-click `Status.bat`. Every line should say **[OK]**. If a line says **[PROBLEM]**, see below.
3. Open **Task Manager** (Ctrl + Shift + Esc), go to **Startup apps**, find **EarphoneVolumeLimiter** and make sure it says **Enabled**.
4. After a restart, wait about 30 seconds. Then check the **^** arrow near the clock, because the icon may be hidden there.

If "Windows Script Host" shows PROBLEM, your school or office may have blocked it. The app cannot start hidden then.

**I can't see the icon.**
Click the small **^** arrow on the taskbar near the clock. Drag the headphone icon down onto the taskbar.

**The limit does not work with my earphones.**
The app thinks a device is "laptop speakers" if its name contains the word **Speaker**. Some earphones also have this word in their name.
1. Right-click the icon. The top line shows your device name.
2. Open `EarphoneLimiter.ps1` in Notepad and find this line:
   ```
   $SPEAKER_WORD = "Speaker"
   ```
3. Change `"Speaker"` to a word that is in your **laptop speaker's** name but **not** in your earphones' name.
4. Save the file and double-click `Start.bat` again.

---

## How it works (short version)

Two times every second, the app checks which sound device Windows is using.
If the device name does not contain "Speaker", it treats it as earphones. If the volume is above your limit, it turns the volume down to the limit.
Everything stays on your computer. The app does not use the internet.

Files it creates are kept in `%APPDATA%\EarphoneLimiter`.
