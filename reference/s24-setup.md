# What is already set up on Pawan's S24 Ultra (as of 2026-11-30)

## S Pen controls Camera video

| S Pen button | What happens in Samsung Camera (Video mode) | Who does it |
|---|---|---|
| Double press | Start or stop recording. | Air actions > App actions > Camera > Double press = "Take picture/record video". |
| Press and hold (about 1 second) | Pause or resume recording. | Samsung Camera itself. It is fixed and has no setting. |
| Single press | Nothing. | Air actions > App actions > Camera > Single press = "Do nothing". |

No routine, macro or extra app is involved. Logs to check a test:
`adb logcat -d -v time | grep -E "onButtonEvent|AbstractRecordingModePresenter"`.
Camera logs `onRecordButtonClick`, `onRecordStopButtonClick`, `onPauseButtonClick` and `onResumeButtonClick`.

Old setup, now disabled (not deleted): the Modes and Routines routines "S Pen Video Start Stop" and
"S Pen Video Pause", with Good Lock Routines+ macros "Video Start Stop" and "Video Pause Resume".

### Why single press cannot pause and resume (checked 2026-11-30)

| Route | Result |
|---|---|
| Camera's own single press setting | Choices are only "Take picture/record video", "Switch cameras" and "Do nothing". |
| Modes and Routines S Pen trigger | It ignores the same press type twice in a row, so every second press fails. |
| Custom app using the hidden `spengestureservice` listener | `registerAirGestureListener` needs a Samsung platform signature. Other apps are refused without an error. |
| Samsung S Pen Remote SDK (1.0.2, 2019) | Its phone service `RemoteSpenService` needs `ACCESS_AIRCOMMAND`, which is `signature` level. |
| Longer hold (for example 3 seconds) to stop | The S Pen sends one `button_long_click` event with no length. Camera pauses at the start of the hold. |

## New phone videos copy to the Mac by themselves

| Item | Value |
|---|---|
| Tool | Syncthing. Mac: `brew services` syncthing, GUI and API at 127.0.0.1:8384. Phone: Syncthing-Fork (package `com.github.catfriend1.syncthingandroid`). |
| Folder ID | `2lnj4-0817n` |
| Phone side | `/sdcard/DCIM/Camera`, Send Only, watcher delay 1 second. |
| Mac side | `~/Movies/S24 Camera`, Receive Only, ignoreDelete on. |
| What syncs | Only new `.mp4` files. `.stignore` lists the 213 old video names, then `(?i)!*.mp4` and `*`. |
| Mac API key | In `~/Library/Application Support/Syncthing/config.xml`. Secret. |
| Phone API key | Shown in the app: Settings > Syncthing Options. Secret. |
| Speed | A 1 MB video reaches the Mac about 6 seconds after recording stops. |
| Needs | Phone and Mac on the same Wi-Fi. No cable needed. |

Fixes already applied: "Respect Android battery saving setting" is off in the phone app, and the app is on the battery whitelist.

Why not LocalSend: it has no auto-send or watch-folder feature.
