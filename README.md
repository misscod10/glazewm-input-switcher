# GlazeWM Input Switcher

Switch a shared monitor between a Windows PC and a console with **Alt + Shift + X**. The PowerShell script uses ControlMyMonitor to switch the monitor’s physical input over DDC/CI.

## Requirements

- Windows with Windows PowerShell.
- A monitor that supports DDC/CI input selection (VCP code `60`) and accepts commands from the PC while the console input is active.
- [NirSoft ControlMyMonitor](https://www.nirsoft.net/utils/control_my_monitor.html), downloaded separately.
- [GlazeWM](https://github.com/glzr-io/glazewm) with `shell-exec --hide-window` support if you want the keyboard shortcut. The script also runs on its own.

## Quick start

1. Copy `ControlMyMonitor.exe` and [`SwitchInput.ps1`](SwitchInput.ps1) into `C:\Tools\ControlMyMonitor`.
2. In ControlMyMonitor, find your monitor and VCP code `60` (**Input Select**). Check the value with each input selected, then set `$monitor`, `$pcInput`, and `$consoleInput` near the top of the script.
3. With the console on, run the following command twice. The first run switches to the console and the second returns to the PC.

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\Tools\ControlMyMonitor\SwitchInput.ps1"
   ```

   The execution policy setting applies only to that PowerShell process.

4. Add the entry from [`glazewm-keybinding.yaml`](glazewm-keybinding.yaml) to the existing `keybindings:` list in `%USERPROFILE%\.glzr\glazewm\config.yaml`. Update the script path if you installed it elsewhere.
5. Reload GlazeWM and press **Alt + Shift + X** to toggle inputs.

## Tested setup

| Component | Configuration |
| --- | --- |
| PC | Windows 11 with GlazeWM |
| Monitor | ASUS TUF Gaming VG27AQ1A |
| PC input | DisplayPort (`15`) |
| Console input | Xbox Series X on HDMI 2 (`18`) |

The original two-way toggle and hidden GlazeWM shortcut were tested on this hardware. The packaged script adds configurable settings and basic error handling and is still awaiting its own Windows hardware test. Input values can vary by monitor.

## How it works

ControlMyMonitor returns the selected input as the `/GetValue` process exit code. The script compares it with the two configured values and sends `/SetValue` for the other input. An unexpected value leaves the current input selected.

Video and audio follow your existing HDMI and DisplayPort setup. The PC must stay awake to send DDC/CI commands, and the monitor may briefly go blank while switching.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| The script cannot find ControlMyMonitor | Keep `ControlMyMonitor.exe` beside `SwitchInput.ps1`. |
| The script reports an unexpected input | Check VCP code `60` and the two configured values. On a multi-monitor setup, use a unique monitor identifier. |
| Switching back to the PC fails | Use the monitor’s physical input selector to recover. Some monitors stop accepting DDC/CI commands from an inactive input. |
| The shortcut does nothing | Test the script directly, check for a keybinding conflict, and reload GlazeWM. |
| A PowerShell window flashes | Check that GlazeWM supports `shell-exec --hide-window` and that it appears in the binding. |

For details on monitor identifiers and VCP commands, see [NirSoft’s input switching guide](https://www.nirsoft.net/articles/set_monitor_input_source_command_line.html).
