# Rescue: flashes official MIUI 14.0.3 TKUTRXM (fastboot ROM) WITHOUT locking the bootloader.
# Same commands as Xiaomi's flash_all.bat (not flash_all_lock). Userdata is not flashed - format it afterwards.
# Phone must be in FASTBOOT (Power + Volume Down).
#
# Usage: .\flash_miui_base.ps1 -Fastboot C:\platform-tools\fastboot.exe -Images C:\RedmiROM\miui\selene_tr_global_images_V14.0.3.0.TKUTRXM_13.0\images
param(
  [Parameter(Mandatory)] [string]$Fastboot,
  [Parameter(Mandatory)] [string]$Images
)
$fb = $Fastboot; $img = $Images
function Invoke-Fb { param([string[]]$a) "> fastboot $($a -join ' ')"; & $fb @a 2>&1 | ForEach-Object { "$_" }; if ($LASTEXITCODE -ne 0) { throw "FAILED: fastboot $($a -join ' ')" } }

$prod = (& $fb getvar product 2>&1 | Out-String); $prod
if ($prod -notmatch 'product:\s*(selene|eos)') { throw "Wrong device - this is ONLY for Redmi 10 / 10 2022 (selene)" }

Invoke-Fb set_active,a
Invoke-Fb erase,boot
Invoke-Fb flash,preloader_a,"$img\preloader_selene.bin"
Invoke-Fb flash,lk_a,"$img\lk.img"
Invoke-Fb flash,logo_a,"$img\logo.bin"
Invoke-Fb flash,tee_a,"$img\tee.img"
Invoke-Fb flash,scp_a,"$img\scp.img"
Invoke-Fb flash,sspm_a,"$img\sspm.img"
Invoke-Fb flash,super,"$img\super.img"
Invoke-Fb flash,dtbo_a,"$img\dtbo.img"
Invoke-Fb flash,rescue,"$img\rescue.img"
Invoke-Fb flash,vbmeta_a,"$img\vbmeta.img"
Invoke-Fb flash,spmfw_a,"$img\spmfw.img"
Invoke-Fb flash,md1img_a,"$img\md1img.img"
Invoke-Fb flash,vbmeta_system_a,"$img\vbmeta_system.img"
Invoke-Fb flash,vbmeta_vendor_a,"$img\vbmeta_vendor.img"
Invoke-Fb flash,cust,"$img\cust.img"
Invoke-Fb flash,boot_a,"$img\boot.img"
Invoke-Fb erase,misc
Invoke-Fb erase,metadata
Invoke-Fb erase,md_udc
Invoke-Fb set_active,a
"== MIUI BASE DONE - run: fastboot format:f2fs userdata ; fastboot reboot"
