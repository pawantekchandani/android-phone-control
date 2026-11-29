---
name: android-phone-control
description: See and control Pawan's Samsung S24 Ultra (or any Android phone) from the Mac over adb - screenshots, reading on-screen text, taps, swipes, typing, opening apps, installing from Play Store, changing settings, recording video, and editing app settings through their local API. Use when Pawan asks to do anything on his phone, change a phone setting, set up a phone app, or check the S Pen camera controls or the phone-to-Mac video sync.
---

# Android phone control over adb

The phone is connected to the Mac by USB with USB debugging on. All control goes through `adb`.

## 1. Before the first action

```bash
adb devices -l            # the phone must show "device", not "unauthorized"
adb shell wm size         # S24 Ultra: 1080x2340
```

- "unauthorized": ask Pawan to tap Allow on the phone.
- If a screenshot shows the lock screen, ask Pawan to unlock it. Never try to enter a PIN.

## 2. How to see the screen

| Need | Tool | Notes |
|---|---|---|
| Exact text, buttons, toggle state, tap points | `scripts/ui.sh [filter]` | Fast and cheap. Prints `tap=(x,y)` in real phone pixels. |
| What is really on screen | `scripts/shot.sh <scratchpad>` then Read `s1.png` | Prints the scale factor. Multiply image x,y by it before tapping (about 2 on the S24 Ultra). |

`ui.sh` gives old data on the lock screen, inside Camera and in some full-screen apps. When its output looks wrong, take a screenshot instead.

`ui.sh` also reads text that is hidden behind an overlay, for example an API key shown in an app's settings. Do not print secrets in replies.

## 3. How to act

```bash
adb shell input tap X Y
adb shell input swipe 540 1800 540 700 400      # scroll down
adb shell input text "pen"                       # no spaces; use %s for a space
adb shell input keycombination 113 29            # Ctrl+A (select all in a field)
adb shell input keyevent 67                      # Delete
adb shell input keyevent 4                       # Back
adb shell input keyevent 3                       # Home
adb shell input keyevent KEYCODE_WAKEUP
```

Work in a loop: look, act once or twice, look again. Batch several taps in one Bash call only when the screen is already known.

## 4. Opening apps

```bash
adb shell monkey -p <package> -c android.intent.category.LAUNCHER 1
adb shell cmd package resolve-activity --brief <package>     # when monkey fails
adb shell am start -n <package>/<activity>
adb shell pm list packages | grep -i <word>
adb shell am start -a android.media.action.VIDEO_CAMERA        # Camera in video mode
```

Known case: Samsung Routines does not open with monkey. Use
`adb shell am start -n com.samsung.android.app.routines/.ui.main.RoutineLaunchActivity`.

## 5. Installing an app from the Play Store

```bash
adb shell am start -a android.intent.action.VIEW -d "market://details?id=<package>"
adb shell am start -a android.intent.action.VIEW -d "market://search?q=<words>&c=apps"   # if the id page is not found
```

Then tap Install with `ui.sh install`. The installed package name can differ from the store id: check with `pm list packages`.

## 6. Giving an app what it needs to run in the background

```bash
adb shell appops set <package> MANAGE_EXTERNAL_STORAGE allow
adb shell pm grant <package> android.permission.POST_NOTIFICATIONS
adb shell dumpsys deviceidle whitelist +<package>          # no battery optimisation
```

## 7. Changing an app's settings through its local web API

Faster and safer than tapping. Example from Syncthing-Fork:

```bash
adb forward tcp:8385 tcp:8384
# API key: read it from the app screen with ui.sh, never print it
curl -sk -H "X-API-Key: $K" https://127.0.0.1:8385/rest/config/folders
curl -sk -X PATCH -H "X-API-Key: $K" -d '{"fsWatcherDelayS":1}' https://127.0.0.1:8385/rest/config/folders/<id>
```

## 8. Files on the phone

```bash
adb shell 'ls -t /sdcard/DCIM/Camera | head'
adb pull /sdcard/DCIM/Camera/<file> <mac-dir>
```

## 9. Rules

- Ask Pawan before deleting, paying, accepting terms or signing in. Never type passwords or PINs.
- Report only the outcome to Pawan, in short simple sentences.
- Current setup on Pawan's phone (S Pen camera controls, phone-to-Mac video sync): see `reference/s24-setup.md`.
