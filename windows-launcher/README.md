# Windows launcher

A small Windows 10/11 launcher for STREETLIFE RL. It starts the installed MTA client using the registered `mtasa://188.127.241.74:1302` protocol handler.

## Build locally
Install .NET 8 SDK on Windows, then run:
```powershell
dotnet publish .\StreetlifeLauncher.csproj -c Release -r win-x64 --self-contained true /p:PublishSingleFile=true
```
The executable is written under `bin/Release/net8.0-windows/win-x64/publish`.

**Important:** this launcher does not contain or redistribute the MTA game client. Players must install a compatible MTA client separately.
