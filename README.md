# Android 17 i Android 16 na Redmi 10 2022 (selene)

Jak uruchomić czysty Android 16 i **Android 17** (obrazy GSI) na **Xiaomi Redmi 10 / Redmi 10 2022** (kodowa nazwa `selene` / `eos`, MediaTek Helio G88, MT6768). Ten telefon nie ma żadnego aktualnego natywnego ROM-u AOSP, a zwykłe GSI zawieszają się na logo MI. Poniżej przepis, który działa, i wyjaśnienie, dlaczego.

> **English TL;DR:** Android 16 and 17 GSIs boot on Redmi 10 2022 (selene) **only** on top of the SabriniumROM "Hyper UI" base, which provides the 4.19 kernel together with its matching vendor partition. On stock MIUI (kernel 4.14) every GSI hangs at the MI logo. Flash the Hyper UI base, delete `product_a` and `system_ext_a` in fastbootd, flash the GSI to `system_a`, then format userdata. Tested working: **Infinity X 4.2 GAPPS 20261127 (A17, full Google apps)**, RestlessOS 17.0.0 (A17, GrapheneOS-based) and Infinity X 3.12 (A16 QPR2, GAPPS). The older Infinity X 4.2 build 20261120 does **not** boot. VoLTE works through the phh MediaTek R+ IMS package.

<p align="center"><img src="images/android17_redmi10_2022.jpg" width="420" alt="Android 17 na Redmi 10 2022: wersja Androida 17, jądro 4.19.325"></p>

<p align="center"><i>Android 17 (RestlessOS) na Redmi 10 2022, jądro 4.19 z Hyper UI. Krótki film: <a href="images/android17_redmi10_2022.mp4">images/android17_redmi10_2022.mp4</a></i></p>

⚠️ **Ostrzeżenie:** wszystko robisz na własne ryzyko. Wymagany jest odblokowany bootloader, a każda instalacja kasuje dane. **Nigdy nie blokuj bootloadera** na zmodyfikowanym systemie, bo telefon się nie uruchomi. Nie wgrywaj niczego, co jest przeznaczone dla innego modelu.

## Co działa (stan na listopad 2026)

| System | Android | Wynik |
|---|---|---|
| [RestlessOS 17.0.0-202611021750](https://github.com/cawilliamson/treble_restlessos/releases) (na bazie GrapheneOS) | 17, poprawki zabezpieczeń 2026-10-05 | ✅ działa: LTE, VoLTE, Wi-Fi, 90 Hz, odcisk palca. Google Play tylko jako „sandboxed”, bez pełnych GApps |
| [Infinity X 3.12 GAPPS (Doze-off)](https://github.com/Doze-off/ProjectInfinity-X_gsi/releases) | 16 QPR2, poprawki 2026-09-01 | ✅ działa: pełne usługi Google, VoLTE, Wi-Fi, odcisk palca |
| [Infinity X 4.2 GAPPS **20261127** (Doze-off)](https://github.com/Doze-off/ProjectInfinity-X_gsi/releases/tag/2026-11-27) | 17 QPR0, poprawki 2026-11-01 | ✅ działa na bazie Hyper UI: Sklep Play i usługi Google, LTE, VoLTE, Wi-Fi, 90 Hz |
| Infinity X 4.2 GAPPS **20261120** (Doze-off) | 17 QPR0 | ❌ zawiesza się na logo MI |
| Dowolne GSI na fabrycznym MIUI 14 (jądro 4.14) | 16 i 17 | ❌ zawiesza się na logo MI |
| SabriniumROM Hyper UI (port One UI 8.0) | 16 | działa, ale mocno laguje |

## Dlaczego zwykłe GSI nie startują

- Fabryczne jądro Xiaomi to **4.14**. Android 16 i 17 na nim nie startują.
- [SabriniumROM Hyper UI](https://xdaforums.com/t/rom-16-selene-hyper-ui-one-ui-8-0-port-for-redmi-10-10-2022-10-prime.4806829/) (autor: sabrinium0) zawiera **jądro 4.19** („LSM 4.19”, w `boot.img` razem z OrangeFox) oraz **vendor** dopasowany do tego jądra.
- Moduły jądra są na partycji vendor, więc jądro i vendor muszą pochodzić z tego samego źródła. Jądro 4.19 na vendorze z MIUI też zawiesza się na logo.
- Dlatego najpierw wgrywamy **całe Hyper UI jako bazę**, a potem podmieniamy tylko partycję `system` na GSI.
- `netbpfload` w Androidzie 16/17 zawiera komunikaty w rodzaju „Android 25Q4 requires kernel 5.10”. **To nie jest przyczyna zawieszania:** w buildach Doze-off to tylko ostrzeżenie, a RestlessOS 17 startuje na jądrze 4.19. Infinity X 4.2 z 20.11 nie startował z innego, nieustalonego powodu; wydanie z 27.11 startuje.

## Najpierw sprawdź przez DSU (bez kasowania danych)

Jeśli masz już działające GSI na bazie Hyper UI, nowy obraz możesz uruchomić jako system tymczasowy (Dynamic System Updates). Obecny system i dane zostają. Sprawdzone z RestlessOS 17 jako systemem bazowym i Infinity X 4.2 z 27.11 jako gościem. Zrób mimo to kopię ważnych danych.

1. Rozpakuj `.img.xz` do surowego `.img` i spakuj go jako gzip. Zanotuj rozmiar rozpakowanego obrazu w bajtach.
   ```bash
   xz -dkc obraz.img.xz > system.img
   stat -c %s system.img
   gzip -1 -c system.img > system.raw.gz
   ```
2. Skopiuj plik na telefon i uruchom systemowy instalator (w miejsce `ROZMIAR` wpisz liczbę z kroku 1):
   ```powershell
   adb push system.raw.gz /sdcard/Download/
   ```
   ```powershell
   adb shell am start-activity -n com.android.dynsystem/com.android.dynsystem.VerificationActivity -a android.os.image.action.START_INSTALL -d file:///storage/emulated/0/Download/system.raw.gz --el KEY_SYSTEM_SIZE ROZMIAR --el KEY_USERDATA_SIZE 8589934592
   ```
3. Potwierdź na telefonie PIN-em lub odciskiem. Postęp widać w cichym powiadomieniu.
4. Wybierz **Uruchom ponownie**. Zwykły restart (a przy zawieszeniu wymuszony) przywraca poprzedni system.
5. Po teście usuń system tymczasowy przyciskiem **Odrzuć** w powiadomieniu.

Dopiero gdy obraz startuje przez DSU, wgraj go na stałe skryptem `flash_gsi.ps1` (kasuje dane). Skrypt przyjmuje surowy `system.img`.

## Czego potrzebujesz

- Odblokowany bootloader (Mi Unlock, czas oczekiwania 168 h).
- [Android platform-tools](https://developer.android.com/tools/releases/platform-tools) (`adb` i `fastboot`). Wersja `fastboot` musi umieć `format:f2fs`, oficjalna to potrafi.
- Sterowniki USB Xiaomi.
- Paczkę **SabriniumROM Hyper UI** dla selene, tylko z oficjalnego wątku na XDA (autor prosi, żeby jej nie kopiować ani nie udostępniać dalej).
- Obraz GSI: `*.img.xz`, wariant **arm64-ab**. Rozpakuj go do `system.img`.
- Na wszelki wypadek oficjalne MIUI w wersji fastboot: **V14.0.3.0.TKUTRXM** (Turcja, Android 13). Z tej wersji pochodzi firmware, na którym bazuje Hyper UI.

## Instalacja krok po kroku

1. **Kopia zapasowa.** Wszystkie dane zostaną skasowane.
2. Wejdź do **FASTBOOT**: wyłącz telefon i przytrzymaj Zasilanie + Ciszej. Polecenie `adb reboot bootloader` z One UI potrafi się zawiesić.
3. Wgraj bazę Hyper UI:
   ```powershell
   .\scripts\flash_hyperui_base.ps1 -Fastboot C:\platform-tools\fastboot.exe -Images C:\ROM\SabriniumROM-HyperUI-...\images
   ```
4. Wgraj GSI. Skrypt przechodzi do fastbootd, usuwa `product_a` i `system_ext_a` (Samsungowe partycje kłócą się z GSI i zajmują miejsce), wgrywa `system_a`, formatuje dane i uruchamia telefon:
   ```powershell
   .\scripts\flash_gsi.ps1 -Fastboot C:\platform-tools\fastboot.exe -SystemImage C:\ROM\gsi\system.img
   ```
5. Pierwsze uruchomienie trwa **4–10 minut**. Jeśli po 15 minutach nadal widzisz logo MI, ten GSI nie działa. Wtedy wgraj inny GSI albo wróć do MIUI (`scripts\flash_miui_base.ps1`).

**Aktualizacja do nowszej wersji tego samego GSI:** `flash_gsi.ps1 ... -KeepData`. Przy zmianie na inny ROM albo zmianie wersji Androida zwykle potrzebny jest format danych.

## Po instalacji

### VoLTE (sprawdzone w Play, Polska)
W aplikacji **Phh Treble Settings / TrebleDroid Settings → IMS features**:
1. **Create IMS APN**.
2. **Install IMS APK for MediaTek R+ vendor**. Pakiet pobiera się i instaluje sam. Jeśli Play Protect go zablokuje, wybierz „Więcej szczegółów” → „Zainstaluj mimo to”. Jeśli instalator zamknie się bez efektu, zainstaluj pobrany plik `ImsService.apk` przez `adb shell pm install`.
3. Włącz **Request IMS network** i **Force the presence of 4G Calling setting**. Opcję „Use the AOSP IMS stack” zostaw **wyłączoną**.
4. Uruchom telefon ponownie i włącz **VoLTE** w ustawieniach sieci komórkowej.
5. Sprawdzenie: `adb shell "logcat -b radio -d | grep -E 'isImsRegistered|getImsRegistrationTechnology'"` powinno pokazać `isImsRegistered =true` i `getImsRegistrationTechnology =0` (LTE). W trakcie rozmowy na pasku powinno zostawać **LTE**.

### Optymalizacja (bez roota)
```powershell
.\scripts\optimize.ps1 -Adb C:\platform-tools\adb.exe
```
Skrypt ustawia stałe 90 Hz i animacje 0,5x, czyści cache, kompiluje wszystkie aplikacje (`speed-profile`), uruchamia konserwację i `fstrim`, a potem restartuje telefon. Na 4 GB RAM wolna pamięć po restarcie wzrosła z ok. 0,8 GB do ok. 2 GB.

### Problemy z internetem na GSI od Doze-off
Treble app → Misc → „Universal legacy-kernel BPF fallback” (według notatek wydania).

### Aparat: Selene Camera
Mój prosty aparat dla tego telefonu: tryby zdjęcie, wideo, noc i PRO, HDR, siatka kadru i poziomica. Nie ma uprawnienia do internetu.

**[Pobierz SeleneCamera-1.0.0.apk](https://github.com/sami93ks-kam/redmi10-2022-android17/releases/tag/camera-v1.0.0)** (Android 10 lub nowszy). To wczesna wersja, podpisana kluczem debug. Lokalizacja GPS w zdjęciach zależy od ustawienia w aplikacji.

## Diagnostyka: edycja systemu GSI przez OrangeFox

OrangeFox jest w `boot.img` Hyper UI; wejście: Zasilanie + Głośniej. Partycja system GSI to ext4 z funkcją `shared_blocks`, więc da się ją zamontować tylko do odczytu. Żeby móc w niej coś zmienić (np. włączyć ADB od początku startu w `build.prop`):
1. W fastbootd powiększ partycję: `fastboot resize-logical-partition system_a 5905580032`.
2. W recovery uruchom `scripts/recovery_make_system_rw.sh`. **Kolejność ma znaczenie:** najpierw `resize2fs`, dopiero potem `e2fsck -E unshare_blocks`.
3. Pliki systemu są wtedy w `/mnt/gsi/system/...`.

Ten telefon nie zachowuje logu jądra po restarcie (brak pstore i last_kmsg).

## Przydatne informacje

- Partycje A/B, partycje dynamiczne (super 8,5 GB), virtual A/B, Treble, VNDK 31.
- `fastboot reboot fastboot` uruchamia fastbootd, gdzie można zarządzać partycjami logicznymi.
- `scripts/ui.ps1` to mały pomocnik do klikania w interfejs telefonu przez ADB (uiautomator).

## Podziękowania

- **sabrinium0**: SabriniumROM Hyper UI (jądro 4.19 i vendor, bez których nic z tego by nie działało).
- **Doze-off**: Infinity X GSI i patche TrebleDroid.
- **cawilliamson**: RestlessOS.
- **phhusson / TrebleDroid**: GSI i IMS dla MediaTeka.
