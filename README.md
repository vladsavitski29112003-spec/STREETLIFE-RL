# STREETLIFE RL — MTA RolePlay

Starter project for a community website and launcher targets (Windows + Android), plus a minimal MTA server resource.

## Game server
- IP: `188.127.241.74`
- Port: `1302`
- Target client: MTA 1.6

## Website
Static responsive site lives in `website/`. Enable GitHub Pages in repository Settings → Pages → Build and deployment → GitHub Actions. The `Deploy website to GitHub Pages` workflow publishes it after a push to main or manual run.

## Windows launcher
Workflow: Actions → Windows Launcher. Download artifact `STREETLIFE-RL-Windows-Launcher`. It opens the installed MTA client via `mtasa://188.127.241.74:1302`.

## Android launcher
Workflow: Actions → Android APK. Download artifact `STREETLIFE-RL-Android-APK`. It opens the server through the `mtasa://` URI handler if a compatible MTA Android client is installed.

## MTA server resource
Copy `resources/[sl]/sl_core` into `mods/deathmatch/resources/[sl]/sl_core` on your MTA server, then run `refresh` and `start sl_core` in the server console.

## Important scope and requirements
This repository contains launchers and a minimal MTA resource, not a complete GTA/MTA game client or finished roleplay gamemode. The launchers do not bundle or install MTA. A compatible MTA client must be separately installed and must support the `mtasa://` protocol. Android compatibility depends on the specific MTA Android client build; the official desktop client is not an Android APK.

The website's login and complaint forms are demo UI only. To make accounts, moderation, complaints, live server status and data persistence real, deploy a secure backend and database, configure authentication, storage and moderator roles, and add server-side API endpoints. Do not put database service-role keys or passwords in website JavaScript or the APK. Review `database/schema.sql` before applying it to a new Supabase/PostgreSQL project.

The GitHub Actions Android artifact is a debug-signed test APK, not a Play Store production release. Production release signing requires a private keystore stored in GitHub Actions secrets and a reviewed release workflow.


## New RolePlay systems

The `resources/[sl]/sl_roleplay/` resource adds a starter MTA account/economy loop: serial-bound registration/login, cash/bank balances, `/work`, `/deposit`, `/withdraw`, and `/pay`. Install it on the MTA server with `refresh` and `start sl_roleplay`. See its README for details.

The `database/gameplay.sql` file defines a separate PostgreSQL/Supabase starting schema for characters, vehicles and transactions. It is not connected to the MTA resource yet; a trusted server-side API is required before syncing game data.

The Android Actions workflow was adjusted to request explicit SDK packages instead of the deprecated default `tools` package. Check Actions for the next build result.
