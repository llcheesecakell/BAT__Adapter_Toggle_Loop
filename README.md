# BAT__Adapter_Toggle_Loop

A small Windows script that turns a network adapter off and on again in a loop, on a timer you choose.

## What it does

- Lists your network adapters.
- You pick one.
- You choose how long it stays OFF and how long it stays ON, like `5m` or `2h` (up to `27h`).
- It keeps looping until you close it.

![demo](gif.gif)

## How to use

1. Download `BAT__Adapter_Toggle_Loop.bat`.
2. Right-click it and choose **Run as administrator**.
3. Pick your adapter by number.
4. Type how long it should stay OFF, then how long it should stay ON.
5. Press `Ctrl+C` to stop it.

## Why does it need administrator rights?

Turning a network adapter off and on changes a system-wide setting, so Windows only allows an administrator to do it. That is why you have to run the script as administrator.

## Security

Scanned on VirusTotal: 0 out of 61 security vendors flagged this file as malicious. [View the report](https://www.virustotal.com/gui/file/baef4dec83ca374cd7f548ed81c76e08636bc3473ec28edbcffa22354153e7e9).

## Licence

Proprietary use-only licence. See [LICENSE](LICENSE).
