# Flashes a GSI system image on top of the Hyper UI base and wipes data.
# Phone must be in FASTBOOT (bootloader). The script goes to fastbootd by itself.
#
# Usage: .\flash_gsi.ps1 -Fastboot C:\platform-tools\fastboot.exe -SystemImage C:\RedmiROM\gsi\system.img [-KeepData]
param(
  [Parameter(Mandatory)] [string]$Fastboot,
  [Parameter(Mandatory)] [string]$SystemImage,
  [switch]$KeepData
)
$fb = $Fastboot
& $fb reboot fastboot; Start-Sleep 20
if ((& $fb getvar is-userspace 2>&1 | Out-String) -notmatch 'is-userspace:\s*yes') { throw "Not in fastbootd" }
# Samsung/MIUI product and system_ext conflict with the GSI and take space in super - remove them (ignore errors if already gone)
& $fb delete-logical-partition product_a
& $fb delete-logical-partition system_ext_a
& $fb erase system_a
& $fb flash system_a $SystemImage
if ($LASTEXITCODE -ne 0) { throw "Flashing system_a failed" }
& $fb reboot bootloader; Start-Sleep 15
if (-not $KeepData) {
  # needs a fastboot build that ships make_f2fs (official platform-tools does)
  & $fb format:f2fs userdata
  & $fb erase metadata
}
& $fb set_active a
& $fb reboot
"== GSI flashed. First boot takes 4-10 minutes."
