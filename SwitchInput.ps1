# Toggle the active monitor input using DDC/CI and ControlMyMonitor.
# Tested setup: ASUS VG27AQ1A, DisplayPort (15), HDMI 2 (18).
$exe = "$PSScriptRoot\ControlMyMonitor.exe"
$monitor = 'VG27AQ1A'
$pcInput = 15
$consoleInput = 18

if (-not (Test-Path -LiteralPath $exe -PathType Leaf)) {
    throw 'ControlMyMonitor.exe must be placed beside this script.'
}

$p = Start-Process $exe -ArgumentList "/GetValue `"$monitor`" 60" -Wait -PassThru

if ($p.ExitCode -eq $pcInput) {
    Start-Process $exe -ArgumentList "/SetValue `"$monitor`" 60 $consoleInput" -Wait
} elseif ($p.ExitCode -eq $consoleInput) {
    Start-Process $exe -ArgumentList "/SetValue `"$monitor`" 60 $pcInput" -Wait
} else {
    Write-Warning "Unexpected input value: $($p.ExitCode). No change made."
}
