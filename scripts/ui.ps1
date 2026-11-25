# Tiny helper to drive the phone UI over ADB (uiautomator): list visible items, tap by text, scroll.
# Usage: .\ui.ps1 -Adb C:\platform-tools\adb.exe dump | tap "IMS features" | scroll
param([string]$Action = "dump", [string]$Arg = "", [string]$Adb = "adb")
function Get-Ui {
  $x = & $Adb shell "uiautomator dump /sdcard/ui.xml >/dev/null; cat /sdcard/ui.xml" | Out-String
  [regex]::Matches($x, '<node [^>]*?text="([^"]*)"[^>]*?content-desc="([^"]*)"[^>]*?checked="([^"]*)"[^>]*?bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"') | ForEach-Object {
    [pscustomobject]@{ T = $_.Groups[1].Value; D = $_.Groups[2].Value; C = $_.Groups[3].Value
      X = [int](([int]$_.Groups[4].Value + [int]$_.Groups[6].Value) / 2); Y = [int](([int]$_.Groups[5].Value + [int]$_.Groups[7].Value) / 2) }
  } | Where-Object { $_.T -or $_.D }
}
switch ($Action) {
  "dump"   { Get-Ui | ForEach-Object { "{0} | {1} | chk={2} @ {3},{4}" -f $_.T, $_.D, $_.C, $_.X, $_.Y } }
  "tap"    { $n = Get-Ui | Where-Object { $_.T -eq $Arg -or $_.D -eq $Arg } | Select-Object -First 1
             if ($n) { & $Adb shell input tap $n.X $n.Y; "tapped $Arg @ $($n.X),$($n.Y)" } else { "NOT FOUND: $Arg" } }
  "scroll" { & $Adb shell input swipe 540 1800 540 600 300; "scrolled" }
}
