# STREETLIFE RL — MTA RolePlay

Starter project for a community website and launcher targets (Windows + Android), plus MTA server resources.

## Game server
- IP: `188.127.241.74`
- Port: `1302`
- Target client: MTA 1.6

## Website
The responsive website is in `website/`. Enable GitHub Pages in repository Settings → Pages → Build and deployment → GitHub Actions. The Pages workflow publishes it after a push to main or a manual run. Login and complaint forms are demo UI only until a trusted backend and database are deployed.

## Launchers
- Windows: Actions → Windows Launcher. The launcher opens the installed MTA client via `mtasa://188.127.241.74:1302`.
- Android: Actions → Android APK. The APK opens the server through the `mtasa://` URI handler if a compatible MTA Android client is installed.

The launchers do not bundle or install the MTA game client. Android compatibility depends on the specific third-party/client build; the official desktop client is not an Android APK. The Android workflow produces a debug-signed test APK, not a Play Store production release.

## MTA server resources
Back up your server first. Copy both `resources/[sl]/sl_core` and `resources/[sl]/sl_roleplay` into `mods/deathmatch/resources/[sl]/` on the MTA server, then run in server console:

```text
refresh
start sl_core
start sl_roleplay
```

### Starter gameplay commands
- `/register пароль` and `/login пароль` — serial-bound MTA account.
- `/character Ivan_Ivanov 25` and `/mychar` — create/show a persistent RP character.
- `/me действие`, `/do описание`, `/b текст` — local RP/OOC chat.
- `/balance`, `/work`, `/deposit сумма`, `/withdraw сумма`, `/pay ID сумма` — starter economy.
- `/slhelp` — command list.

Character, cash and bank data are stored in MTA account data. See `resources/[sl]/sl_roleplay/README.md` for full instructions. This is a prototype foundation, not a complete commercial RP gamemode.

## Production requirements
A secure backend and database are still required for website accounts, complaints, moderation, live server status and website-to-game account linking. Never put database service-role keys or passwords in website JavaScript or the APK. The gameplay SQL starter schema is separate and is not yet synced to the MTA resource. Production release signing also requires a private keystore stored in GitHub Actions secrets.
