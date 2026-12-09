# STREETLIFE RL — Android Launcher

Native Android launcher project for Android 6.0+ (including Android 10).

## Server
- Address: `188.127.241.74`
- Port: `1302`
- Client target: MTA 1.6

## Build APK
GitHub Actions builds a debug APK automatically on pushes to `main`, pull requests, or manual runs.

1. Open the **Actions** tab.
2. Select **Android APK**.
3. Open the latest successful run.
4. Download the `STREETLIFE-RL-Android-APK` artifact.

For a tagged release, push a tag such as `v1.0.0`; the workflow attaches the APK to a GitHub Release.

## Current scope
The app provides a native launcher screen and attempts to open the server using the `mtasa://` URI scheme. A compatible MTA Android client must already be installed and register that URI scheme.

This repository does not include an MTA game client, authentication backend, server status API, or signed in-app updater. Those require the actual client distribution and server-side endpoints. The APK produced by Actions is a debug-signed test build, not a Play Store release.
