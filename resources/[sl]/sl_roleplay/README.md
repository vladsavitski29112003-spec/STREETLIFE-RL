# STREETLIFE RL RolePlay starter

MTA 1.6 resource with serial-bound account registration/login, persistent RP characters, starter cash and bank balances, a cooldown-based work command, deposits, withdrawals, player-to-player transfers and local RP chat.

## Install
Back up the server first. Copy this folder into `mods/deathmatch/resources/[sl]/sl_roleplay/` on the MTA server, then run in server console:

```text
refresh
start sl_roleplay
```

## Commands
- `/register пароль` — creates an account associated with the player's MTA serial; password length 8–64 characters.
- `/login пароль` — logs into that serial-bound account.
- `/character Ivan_Ivanov 25` — create one character; Latin `First_Last` format, age 18–80.
- `/mychar` — show saved character details.
- `/me действие` — local action chat within 20 metres.
- `/do описание` — local scene description within 20 metres.
- `/b текст` — local out-of-character chat within 20 metres.
- `/balance` — show cash and bank.
- `/work` — earn a starter wage (10-minute cooldown).
- `/deposit сумма` and `/withdraw сумма` — move money between cash and bank.
- `/pay ID сумма` — transfer cash to another online character.
- `/slhelp` — show the command list.
- `/carshop` — show the starter vehicle catalog and prices.
- `/buycar ID` — buy a catalog vehicle using cash; garage limit is five.
- `/cars` — list owned vehicles.
- `/carspawn номер` — spawn an owned vehicle and enter it.
- `/carstore` — store the currently spawned personal vehicle.
- `/jobs` — list civilian jobs.
- `/job courier|builder|farmer|taxi` — choose a profession.
- `/jobwork` — complete a paid shift (job-specific cooldown).
- `/factions` and `/myfaction` — view organizations and your membership.
- `/f сообщение` — organization chat.
- `/setfaction ID игрока ID организации ранг` — Admin ACL only; use organization ID `0` to remove membership.
- `/sladminhelp` — show administrator commands (Admin ACL only).
- `/slannounce текст`, `/slkick ID причина`, `/slwarn ID причина`, `/slsetcash ID сумма` — administrator tools.

Character, cash and bank values are saved in MTA account data. This is a prototype economy and character system, not a finished roleplay gamemode. Before public launch, add a secure password-entry UI, rate limiting, account recovery, admin tooling, anti-cheat validation and database backups. Never share passwords. The website login is not connected to these MTA accounts.