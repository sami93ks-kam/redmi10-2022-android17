# Flashes the SabriniumROM Hyper UI base (stock MIUI 14.0.3 TKUTRXM firmware + Hyper UI super
# with its vendor + boot with LSM 4.19 kernel and OrangeFox + vbmeta with verification disabled).
# No KAERU, no bootloader lock, no reboot. Phone must be in FASTBOOT (Power + Volume Down).
#
# Usage: .\flash_hyperui_base.ps1 -Fastboot C:\platform-tools\fastboot.exe -Images C:\RedmiROM\SabriniumROM-HyperUI-...\images
param(
  [Parameter(Mandatory)] [string]$Fastboot,
  [Parameter(Mandatory)] [string]$Images
)
$fb = $Fastboot; $img = $Images
function Invoke-Fb { param([string[]]$a) "> fastboot $($a -join ' ')"; & $fb @a 2>&1 | ForEach-Object { "$_" }; if ($LASTEXITCODE -ne 0) { throw "FAILED: fastboot $($a -join ' ')" } }

$prod = (& $fb getvar product 2>&1 | Out-String); $prod
if ($prod -notmatch 'product:\s*(selene|eos)') { throw "Wrong device - this is ONLY for Redmi 10 / 10 2022 (selene)" }

Invoke-Fb set_active,a
Invoke-Fb flash,preloader_a,"$img\preloader_selene.bin"
Invoke-Fb flash,tee_a,"$img\tee.img"
Invoke-Fb flash,scp_a,"$img\scp.img"
Invoke-Fb flash,sspm_a,"$img\sspm.img"
Invoke-Fb flash,super,"$img\super.img"
Invoke-Fb flash,rescue,"$img\rescue.img"
Invoke-Fb flash,dtbo_a,"$img\dtbo.img"
Invoke-Fb flash,vbmeta_a,"$img\vbmeta.img"
Invoke-Fb flash,spmfw_a,"$img\spmfw.img"
Invoke-Fb flash,md1img_a,"$img\md1img.img"
Invoke-Fb flash,boot_a,"$img\boot.img"
Invoke-Fb flash,logo_a,"$img\logo.img"
Invoke-Fb erase,misc
Invoke-Fb erase,metadata
Invoke-Fb erase,md_udc
"== HYPER UI BASE DONE - now flash the GSI (see README)"
