# GlazeWM Input Switcher

Switch between a Windows PC and a console connected to the same monitor with one keyboard shortcut. No capture card, Remote Play, streaming compression or additional always-running service.

## Tested setup

| Component | Configuration |
| --- | --- |
| OS | Windows 11 |
| Window manager | GlazeWM |
| Monitor | ASUS TUF Gaming VG27AQ1A |
| PC input | DisplayPort (`15`) |
| Console | Xbox Series X, HDMI 2 (`18`) |
| Shortcut | `Alt + Shift + X` |

The original two-way toggle and hidden GlazeWM command were tested successfully on this setup. The repository script adds configurable variables and basic error handling; that packaging has not been separately tested on Windows. Other monitors and consoles may work, provided DDC/CI commands remain accessible from the PC while another input is selected.

## Requirements

- Windows and Windows PowerShell.
- A monitor supporting DDC/CI input selection (VCP code `60`) on both inputs.
- [NirSoft ControlMyMonitor](https://www.nirsoft.net/utils/control_my_monitor.html), downloaded separately from its author.
- [GlazeWM](https://github.com/glzr-io/glazewm) with support for `shell-exec --hide-window` (optional if you only need the script).

## Setup

1. Extract ControlMyMonitor to `C:\Tools\ControlMyMonitor` and place `SwitchInput.ps1` alongside `ControlMyMonitor.exe`.
2. Open ControlMyMonitor, locate VCP code `60` (Input Select) and check your monitor identifier and supported input values. Change `$monitor`, `$pcInput` and `$consoleInput` in the script if necessary. The tested monitor reports DisplayPort `15`, HDMI 1 `17` and HDMI 2 `18`; other models can differ.
3. Turn on the console and test the script from PowerShell:

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\Tools\ControlMyMonitor\SwitchInput.ps1"
   ```

   Run it once to switch to the console, and again to return to the PC. Keep the monitor's physical controls accessible if switching back fails.
4. Back up your GlazeWM configuration (normally `%USERPROFILE%\.glzr\glazewm\config.yaml`). Add the entry below to the existing `keybindings:` list, checking for shortcut conflicts:

   ```yaml
     - commands: ['shell-exec --hide-window powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File C:\Tools\ControlMyMonitor\SwitchInput.ps1']
       bindings: ['alt+shift+x']
   ```

5. Save and reload GlazeWM (default `Alt + Shift + R`). Press `Alt + Shift + X` to toggle between inputs.

`ExecutionPolicy Bypass` applies to the launched PowerShell process only. Review the script before running it; no system-wide policy change is necessary.

## How it works

ControlMyMonitor `/GetValue` returns the currently selected input in the process exit code. The script checks that value and sends `/SetValue` with the other input. It makes no change if the input is unexpected. GlazeWM's `--hide-window` prevents the PowerShell terminal from flashing onscreen.

The direct HDMI and DisplayPort connections carry video as usual. The PC must remain awake to send commands, and the console must be on to display an image. This is not a capture or streaming solution: Windows cannot overlay applications on the console image, and audio routing is separate. The monitor may take a moment to switch inputs.

## Troubleshooting

- If the console appears but the monitor cannot return to the PC, use the monitor's physical input selector. Some monitors do not accept DDC/CI commands on inactive inputs.
- If `/SwitchValue` fails, this script uses separate `/GetValue` and `/SetValue` calls instead, which worked on the tested setup.
- If testing a sequence interactively, separate PowerShell commands with semicolons to avoid accidental concatenation during pasting.
- If a console window briefly appears, verify that your GlazeWM version supports `shell-exec --hide-window`.
- For a multi-monitor setup, use a unique monitor identifier rather than a shared model name.

## References

- [ControlMyMonitor documentation](https://www.nirsoft.net/utils/control_my_monitor.html)
- [NirSoft input switching guide](https://www.nirsoft.net/articles/set_monitor_input_source_command_line.html)
- [GlazeWM releases](https://github.com/glzr-io/glazewm/releases/)

ControlMyMonitor is a third-party utility and is not included in this repository.
