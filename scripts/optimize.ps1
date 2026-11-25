# Post-install optimisation over ADB (no root): 90 Hz, animations 0.5x, cache trim,
# speed-profile compilation of all packages, idle maintenance, fstrim, reboot.
# Usage: .\optimize.ps1 -Adb C:\platform-tools\adb.exe
param([string]$Adb = "adb")
& $Adb shell "settings put system peak_refresh_rate 90.0; settings put system min_refresh_rate 90.0"
& $Adb shell "settings put global window_animation_scale 0.5; settings put global transition_animation_scale 0.5; settings put global animator_duration_scale 0.5"
& $Adb shell "pm trim-caches 999G"
$pk = & $Adb shell pm list packages | ForEach-Object { $_ -replace '^package:','' } | Where-Object { $_ }
$ok = 0; $bad = 0
foreach ($p in $pk) { $r = & $Adb shell cmd package compile -m speed-profile $p 2>&1 | Out-String; if ($r -match 'Success') { $ok++ } else { $bad++ } }
"compile ok=$ok fail=$bad total=$($pk.Count)"
& $Adb shell "cmd activity idle-maintenance >/dev/null; sm fstrim"
& $Adb reboot
