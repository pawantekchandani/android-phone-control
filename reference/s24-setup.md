# What is already set up on Pawan's S24 Ultra (as of 2026-11-30)

## S Pen controls Camera video

- Double press of the S Pen button: start and stop recording.
- Single press: pause and resume, while recording.
- Built with Samsung Modes and Routines, Good Lock Routines+ (touch macro) and S Pen Air actions.
- Delay is about 0.3 to 0.5 seconds. Pawan accepted it.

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
