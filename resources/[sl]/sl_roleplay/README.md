# STREETLIFE RL RolePlay starter

MTA 1.6 resource with serial-bound account registration/login, starter cash and bank balances, a cooldown-based work command, deposits, withdrawals and player-to-player transfers.

## Install
Copy this folder into `mods/deathmatch/resources/[sl]/sl_roleplay/` on the MTA server, then run in server console:

```
refresh
start sl_roleplay
```

## Commands
- `/register пароль` — creates an account associated with the player's MTA serial; password length 8–64 characters.
- `/login пароль` — logs into that serial-bound account.
- `/balance` — show cash and bank.
- `/work` — earn a starter wage (10-minute cooldown).
- `/deposit сумма` and `/withdraw сумма` — move money between cash and bank.
- `/pay ID сумма` — transfer cash to another online player.

Cash and bank values are saved in MTA account data after login. This is a prototype economy, not a finished roleplay gamemode. Before public launch, add a secure password-entry UI, rate limiting, account recovery, admin tooling, anti-cheat validation and database backups. Never share passwords.
