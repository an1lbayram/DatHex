@echo off
:: =============================================
:: DatHex - Windows Winget Mass Upgrader
:: Author: an1lbayram
:: License: MIT
:: =============================================

title DatHex v1.4 - by an1lbayram
set "CLI_COLOR=0B"
color %CLI_COLOR%
chcp 65001 >nul
setlocal enabledelayedexpansion

:: Language selection
set "LANG=en"
:lang_select
cls
echo  +----------------------------------------------------+
echo  ^|                    DatHex v1.4                     ^|
echo  ^|                 - by an1lbayram -                  ^|
echo  +----------------------------------------------------+
echo.
echo  Lütfen dil seçiminizi yapın / Please select a language:
echo   [1] English / İngilizce
echo   [2] Türkçe / Turkish
echo.
set /p LANG_CHOICE="Seçim / Choice (1-2): "
if "!LANG_CHOICE!"=="1" (
    set "LANG=en"
    goto lang_done
)
if "!LANG_CHOICE!"=="2" (
    set "LANG=tr"
    goto lang_done
)
echo.
echo  [!] Geçersiz seçim! Lütfen 1 veya 2 girin. / Invalid selection! Please enter 1 or 2.
timeout /t 2 >nul
goto lang_select
:lang_done

:: Define localized strings
if /i "%LANG%"=="en" (
    set "MSG_NO_INTERNET=[ERROR] No internet connection detected!"
    set "MSG_CONNECT_INTERNET=[!] Please connect to the internet to perform upgrades."
    set "MSG_RUN_ADMIN=[ERROR] Please run as Administrator!"
    set "MSG_WINGET_NOT_FOUND=[X] Winget not found. Opening installer..."
    set "MSG_INSTALL_WINGET=[!] Please install Winget and then re-run this tool."
    set "MENU_HEADER=MAIN MENU"
    set "MENU_OPT1=[1] Upgrade ALL applications"
    set "MENU_OPT2=[2] List upgradable apps"
    set "MENU_OPT3=[3] Change CLI color"
    set "MENU_OPT4=[4] Exclude applications from upgrade"
    set "MENU_OPT5=[5] Exit"
    set "PROMPT_SELECT=Choose a menu option (1-5): "
    set "MSG_INVALID_SELECT=[!] Invalid selection. Please enter 1, 2, 3, 4, or 5."
    set "COLOR_TITLE=Available CLI color codes:"
    set "COLOR_PROMPT=Choose preset 1-30, enter a hex code, or M for Main Menu: "
    set "COLOR_PRESET_NOTE=Code format: [Background][Text] (e.g. 0A = black background, light green text)"
    set "COLOR_PRESETS=Presets:"
    set "COLOR_BACK_MENU=Main"
    set "COLOR_NUM_INVALID_PRESET=[!] Please select from the preset numbers 1-30 above."
    set "COLOR_NUM_RANGE_INVALID=[!] Invalid number! Please enter a number between 1 and 30."
    set "COLOR_CODE_INVALID=[!] Invalid color code! Please enter a number between 1-30 or a valid hex code."
    set "COLOR_CHANGED=[i] CLI color changed to"
    set "UPGRADE_WILL=[i] These applications will be upgraded:"
    set "PROMPT_CONFIRM_UPGRADE=Do you want to continue with the upgrade? (Y/N): "
    set "MSG_YN_INVALID=[!] Invalid input! Please press Y or N."
    set "UPGRADE_STARTING=[~] Starting upgrades... (Please wait)"
    set "UPGRADE_FAILED=[X] Upgrade failed! Possible reasons:"
    set "UPGRADE_FAILED_REASONS=- System requires reboot^&echo - Network issues^&echo - Conflicting apps"
    set "UPGRADE_DONE=[✓] All apps upgraded successfully!"
    set "UPGRADE_RESTART_INFO=[i] Some changes may require system restart."
    set "LISTING_FETCH=[i] Fetching upgradable applications..."
    set "NO_UPGRADES=[i] No upgradable applications found."
    set "MSG_TEMP_DIR_FAILED=[ERROR] Could not create a temporary working directory. Check disk space/permissions on %TEMP%."
    set "EXCLUDE_INSTR1=[i] Enter the numbers of the applications you want to EXCLUDE from upgrade."
    set "EXCLUDE_INSTR2=[i] Separate multiple numbers with spaces (e.g. 2 5 7)."
    set "EXCLUDE_INSTR3=[i] Press M to return to Main Menu without making a selection."
    set "PROMPT_EXCLUDE=Exclude (1-!count!) or M: "
    set "MSG_EXCLUDE_INVALID=[!] Invalid input! Please enter numbers between 1 and !count!."
    set "EXCLUDED_LIST=[i] Applications to be EXCLUDED from upgrade:"
    set "WILL_UPGRADE_LIST=[i] Applications to be UPGRADED:"
    set "PROMPT_CONFIRM_EXCLUDE=Do you want to proceed with the upgrade? (Y/N/M): "
    set "MSG_YNM_INVALID=[!] Invalid input! Please press Y, N, or M."
    set "UPGRADE_EXCL_START=[~] Starting upgrades (excluding selected apps)... (Please wait)"
    set "UPGRADING_ITEM=[~] Upgrading:"
    set "UPGRADE_SELECTED_DONE=[✓] Selected apps upgraded successfully!"
    set "EXITING=[i] Exiting DatHex. Goodbye!"
) else (
    set "MSG_NO_INTERNET=[HATA] İnternet bağlantısı bulunamadı!"
    set "MSG_CONNECT_INTERNET=[!] Lütfen internete bağlanın."
    set "MSG_RUN_ADMIN=[HATA] Lütfen Yönetici olarak çalıştırın!"
    set "MSG_WINGET_NOT_FOUND=[X] Winget bulunamadı. Yükleyici açılıyor..."
    set "MSG_INSTALL_WINGET=[!] Lütfen Winget'i yükleyip aracı tekrar çalıştırın."
    set "MENU_HEADER=ANA MENÜ"
    set "MENU_OPT1=[1] Tüm uygulamaları güncelle"
    set "MENU_OPT2=[2] Güncellenebilir uygulamaları listele"
    set "MENU_OPT3=[3] CLI rengini değiştir"
    set "MENU_OPT4=[4] Güncellemeden hariç tut"
    set "MENU_OPT5=[5] Çıkış"
    set "PROMPT_SELECT=Menü seçeneğini seçin (1-5): "
    set "MSG_INVALID_SELECT=[!] Geçersiz seçim. Lütfen 1, 2, 3, 4 veya 5 girin."
    set "COLOR_TITLE=Kullanılabilir CLI renk kodları:"
    set "COLOR_PROMPT=1-30 arasından seçin, hex kodu girin veya Ana Menü için M: "
    set "COLOR_PRESET_NOTE=Kod biçimi: [Arkaplan][Yazı] (örn. 0A = siyah arka plan, açık yeşil yazı)"
    set "COLOR_PRESETS=Hazır ayarlar:"
    set "COLOR_BACK_MENU=Ana"
    set "COLOR_NUM_INVALID_PRESET=[!] Lütfen yukarıdaki 1-30 ön ayar numaralarından birini seçin."
    set "COLOR_NUM_RANGE_INVALID=[!] Geçersiz sayı! 1 ile 30 arasında bir sayı girin."
    set "COLOR_CODE_INVALID=[!] Geçersiz renk kodu! 1-30 arası sayı veya geçerli hex kodu girin."
    set "COLOR_CHANGED=[i] CLI rengi değiştirildi:"
    set "UPGRADE_WILL=[i] Şu uygulamalar güncellenecek:"
    set "PROMPT_CONFIRM_UPGRADE=Güncellemeye devam edilsin mi? (E/H): "
    set "MSG_YN_INVALID=[!] Geçersiz giriş! Lütfen E veya H tuşlayın."
    set "UPGRADE_STARTING=[~] Güncellemeler başlatılıyor... (Lütfen bekleyin)"
    set "UPGRADE_FAILED=[X] Güncelleme başarısız! Muhtemel nedenler:"
    set "UPGRADE_FAILED_REASONS=- Sistem yeniden başlatma gerekiyor^&echo - Ağ sorunları^&echo - Çelişen uygulamalar"
    set "UPGRADE_DONE=[✓] Tüm uygulamalar başarıyla güncellendi!"
    set "UPGRADE_RESTART_INFO=[i] Bazı değişiklikler için sistem yeniden başlatma gerekebilir."
    set "LISTING_FETCH=[i] Güncellenebilir uygulamalar getiriliyor..."
    set "NO_UPGRADES=[i] Güncellenebilir uygulama bulunamadı."
    set "MSG_TEMP_DIR_FAILED=[HATA] Geçici çalışma dizini oluşturulamadı. %TEMP% için disk alanını/izinleri kontrol edin."
    set "EXCLUDE_INSTR1=[i] Güncellemeden hariç tutmak istediğiniz uygulamaların numaralarını girin."
    set "EXCLUDE_INSTR2=[i] Birden fazla numarayı boşlukla ayırın (örn. 2 5 7)."
    set "EXCLUDE_INSTR3=[i] Seçim yapmadan Ana Menü'ye dönmek için M tuşlayın."
    set "PROMPT_EXCLUDE=Hariç tutulacak (1-!count!) veya M: "
    set "MSG_EXCLUDE_INVALID=[!] Geçersiz giriş! Lütfen 1 ile !count! arasında sayılar girin."
    set "EXCLUDED_LIST=[i] Güncellemeden hariç tutulacak uygulamalar:"
    set "WILL_UPGRADE_LIST=[i] Güncellenecek uygulamalar:"
    set "PROMPT_CONFIRM_EXCLUDE=İşleme devam edilsin mi? (E/H/M): "
    set "MSG_YNM_INVALID=[!] Geçersiz giriş! Lütfen E, H veya M tuşlayın."
    set "UPGRADE_EXCL_START=[~] Güncellemeler başlıyor (seçili uygulamalar hariç)... (Lütfen bekleyin)"
    set "UPGRADING_ITEM=[~] Güncelleniyor:"
    set "UPGRADE_SELECTED_DONE=[✓] Seçili uygulamalar başarıyla güncellendi!"
    set "EXITING=[i] DatHex'ten çıkılıyor. Hoşça kalın!"
)

:: Internet connection check
ping -n 2 8.8.8.8 >nul 2>&1
if errorlevel 1 (
    echo %MSG_NO_INTERNET%
    echo %MSG_CONNECT_INTERNET%
    timeout /t 5 >nul
    goto exit_script
)

:: Admin check
NET SESSION >nul 2>&1
if %errorLevel% neq 0 (
    echo %MSG_RUN_ADMIN%
    timeout /t 5 >nul
    exit /b 1
)

:: Winget check
where winget >nul 2>&1 || (
    echo %MSG_WINGET_NOT_FOUND%
    start ms-appinstaller:?source=https://aka.ms/getwinget
    echo %MSG_INSTALL_WINGET%
    pause
    exit /b 1
)

:: Interactive Menu
:menu
cls
color !CLI_COLOR!
echo  +----------------------------------------------------+
echo  ^|                    DatHex v1.4                     ^|
echo  ^|                 - by an1lbayram -                  ^|
echo  +----------------------------------------------------+
echo  ^|                     %MENU_HEADER%                      ^|
echo  +----------------------------------------------------+
echo.

echo   %MENU_OPT1%
echo   %MENU_OPT2%
echo   %MENU_OPT3%
echo   %MENU_OPT4%
echo   %MENU_OPT5%
echo.
set /p choice="%PROMPT_SELECT%"

if "!choice!"=="1" goto upgrade_all
if "!choice!"=="2" goto list_apps
if "!choice!"=="3" goto change_color
if "!choice!"=="4" goto exclude_apps
if "!choice!"=="5" goto exit_script

echo.
echo %MSG_INVALID_SELECT%
timeout /t 2 >nul
goto menu

:change_color
cls
echo.
echo  +----------------------------------------------------+
echo  %COLOR_TITLE%
echo  +----------------------------------------------------+
echo  0 = Black   8 = Gray
echo  1 = Blue    9 = Light Blue
echo  2 = Green   A = Light Green
echo  3 = Aqua    B = Light Aqua
echo  4 = Red     C = Light Red
echo  5 = Purple  D = Light Purple
echo  6 = Yellow  E = Light Yellow
echo  7 = White   F = Bright White
echo.
echo  %COLOR_PRESET_NOTE%
echo.
echo  %COLOR_PRESETS%
echo  +------+------------------------------+------+------------------------------+
echo  ^| No.  ^| Preset                       ^| No.  ^| Preset                       ^|
echo  +------+------------------------------+------+------------------------------+
echo  ^| 01   ^| Main menu (0B)               ^| 16   ^| Green on White (2F)          ^|
echo  ^| 02   ^| Dark Green (0A)              ^| 17   ^| Aqua on White (3F)           ^|
echo  ^| 03   ^| Aqua (03)                    ^| 18   ^| Red on White (4F)            ^|
echo  ^| 04   ^| Red (0C)                     ^| 19   ^| Purple on Yellow (5E)        ^|
echo  ^| 05   ^| Purple (0D)                  ^| 20   ^| Yellow on White (6F)         ^|
echo  ^| 06   ^| Yellow (0E)                  ^| 21   ^| White on Light Red (7C)      ^|
echo  ^| 07   ^| Gray (08)                    ^| 22   ^| Gray on Black (80)           ^|
echo  ^| 08   ^| White on Blue (1F)           ^| 23   ^| Light Blue on Black (90)     ^|
echo  ^| 09   ^| Black on White (F0)          ^| 24   ^| Light Green on Black (A0)    ^|
echo  ^| 10   ^| Light Blue (09)              ^| 25   ^| Light Aqua on Black (B0)     ^|
echo  ^| 11   ^| Bright White (0F)            ^| 26   ^| Light Purple on Black (D0)   ^|
echo  ^| 12   ^| Black on Light Yellow (E0)   ^| 27   ^| Blue on Bright White (F1)    ^|
echo  ^| 13   ^| Black on Green (02)         ^| 28   ^| Light Red on Bright White (FC)^|
echo  ^| 14   ^| Black on White (07)          ^| 29   ^| Light Purple on Yellow (6D)  ^|
echo  ^| 15   ^| Blue on Light Yellow (1E)    ^| 30   ^| Light Yellow on Red (4E)     ^|
echo  +------+------------------------------+------+------------------------------+
echo.
set /p newcolor="%COLOR_PROMPT%"

if /i "!newcolor!"=="M" goto menu
if "!newcolor!"=="1" (set "newcolor=0B" & goto apply_color)
if "!newcolor!"=="2" (set "newcolor=0A" & goto apply_color)
if "!newcolor!"=="3" (set "newcolor=03" & goto apply_color)
if "!newcolor!"=="4" (set "newcolor=0C" & goto apply_color)
if "!newcolor!"=="5" (set "newcolor=0D" & goto apply_color)
if "!newcolor!"=="6" (set "newcolor=0E" & goto apply_color)
if "!newcolor!"=="7" (set "newcolor=08" & goto apply_color)
if "!newcolor!"=="8" (set "newcolor=1F" & goto apply_color)
if "!newcolor!"=="9" (set "newcolor=F0" & goto apply_color)
if "!newcolor!"=="10" (set "newcolor=09" & goto apply_color)
if "!newcolor!"=="11" (set "newcolor=0F" & goto apply_color)
if "!newcolor!"=="12" (set "newcolor=E0" & goto apply_color)
if "!newcolor!"=="13" (set "newcolor=02" & goto apply_color)
if "!newcolor!"=="14" (set "newcolor=07" & goto apply_color)
if "!newcolor!"=="15" (set "newcolor=1E" & goto apply_color)
if "!newcolor!"=="16" (set "newcolor=2F" & goto apply_color)
if "!newcolor!"=="17" (set "newcolor=3F" & goto apply_color)
if "!newcolor!"=="18" (set "newcolor=4F" & goto apply_color)
if "!newcolor!"=="19" (set "newcolor=5E" & goto apply_color)
if "!newcolor!"=="20" (set "newcolor=6F" & goto apply_color)
if "!newcolor!"=="21" (set "newcolor=7C" & goto apply_color)
if "!newcolor!"=="22" (set "newcolor=80" & goto apply_color)
if "!newcolor!"=="23" (set "newcolor=90" & goto apply_color)
if "!newcolor!"=="24" (set "newcolor=A0" & goto apply_color)
if "!newcolor!"=="25" (set "newcolor=B0" & goto apply_color)
if "!newcolor!"=="26" (set "newcolor=D0" & goto apply_color)
if "!newcolor!"=="27" (set "newcolor=F1" & goto apply_color)
if "!newcolor!"=="28" (set "newcolor=FC" & goto apply_color)
if "!newcolor!"=="29" (set "newcolor=6D" & goto apply_color)
if "!newcolor!"=="30" (set "newcolor=4E" & goto apply_color)

REM Numeric range check
echo !newcolor!| findstr /r "^[0-9][0-9]*$" >nul
if !errorlevel! equ 0 (
    if !newcolor! geq 1 if !newcolor! leq 30 (
        echo.
        echo %COLOR_NUM_INVALID_PRESET%
        timeout /t 2 >nul
        goto change_color
    ) else (
        echo.
        echo %COLOR_NUM_RANGE_INVALID%
        timeout /t 2 >nul
        goto change_color
    )
)

REM Allow 2-digit HEX or 1-digit HEX (auto-prefixed with 0)
echo !newcolor!| findstr /r /i "^[0-9A-F][0-9A-F]$" >nul
if !errorlevel! equ 0 goto apply_color

echo !newcolor!| findstr /r /i "^[0-9A-F]$" >nul
if !errorlevel! equ 0 (
    set "newcolor=0!newcolor!"
    goto apply_color
)

echo.
echo %COLOR_CODE_INVALID%
timeout /t 2 >nul
goto change_color

:apply_color
set "CLI_COLOR=!newcolor!"
color !CLI_COLOR!
echo.
echo %COLOR_CHANGED% !CLI_COLOR!.
timeout /t 1 >nul
goto menu

:upgrade_all
echo.
echo %UPGRADE_WILL%
winget upgrade
echo.

:confirm_upgrade
if /i "%LANG%"=="tr" (
    set "YES_KEY=E"
    set "NO_KEY=H"
) else (
    set "YES_KEY=Y"
    set "NO_KEY=N"
)
set /p confirm="%PROMPT_CONFIRM_UPGRADE%"
if /i "!confirm!"=="%YES_KEY%" goto start_upgrade
if /i "!confirm!"=="%NO_KEY%" goto menu

echo.
echo %MSG_YN_INVALID%
goto confirm_upgrade

:start_upgrade
echo.
echo %UPGRADE_STARTING%
winget upgrade --all --accept-package-agreements --accept-source-agreements --silent || (
    echo.
    echo %UPGRADE_FAILED%
    echo %UPGRADE_FAILED_REASONS%
    pause
    goto menu
)

echo.
echo %UPGRADE_DONE%
echo %UPGRADE_RESTART_INFO%
pause
goto menu

:list_apps
echo.
winget upgrade
pause
goto menu

:exclude_apps
:: Create a private, uniquely named per-run directory; never remove a
:: shared or pre-existing path. Bounded so a persistent failure (e.g. full
:: disk or no permission on %TEMP%) reports an error instead of looping forever.
set "TEMP_DIR_ATTEMPTS=0"
:make_temp_dir
set /a "TEMP_DIR_ATTEMPTS+=1"
if !TEMP_DIR_ATTEMPTS! gtr 20 (
    echo.
    echo %MSG_TEMP_DIR_FAILED%
    pause
    goto menu
)
set "TEMP_DIR=%TEMP%\DatHex_%RANDOM%_%RANDOM%"
2>nul md "%TEMP_DIR%" || goto make_temp_dir

echo.
echo %LISTING_FETCH%

:: Get upgradable apps and filter output
>"%TEMP_DIR%\raw_list.txt" winget upgrade

:: Process and number the apps
set "count=0"
(for /f "skip=3 tokens=1,2,3,4,*" %%a in ('type "%TEMP_DIR%\raw_list.txt"') do (
    if "%%a" NEQ "" (
        echo %%a | findstr /i "upgrades available" >nul || (
            echo %%a | findstr /r "^-" >nul || (
                set /a "count+=1"
                echo !count! - %%a %%b %%c %%d %%e
                if "%%c" NEQ "" (
                    echo %%c>"%TEMP_DIR%\id_!count!.txt"
                ) else (
                    echo %%b>"%TEMP_DIR%\id_!count!.txt"
                )
            )
        )
    )
)) > "%TEMP_DIR%\numbered_list.txt"

:: Display the list
type "%TEMP_DIR%\numbered_list.txt"

:: Check if there are upgradable apps
if %count%==0 (
    echo.
    echo %NO_UPGRADES%
    timeout /t 2 >nul
    rd /s /q "%TEMP_DIR%" 2>nul
    goto menu
)

:: Recompute count-dependent prompts now that !count! is known.
:: (PROMPT_EXCLUDE / MSG_EXCLUDE_INVALID were originally defined in the
:: language block above before "count" existed, so !count! must be
:: re-resolved here, after the value is actually known.)
if /i "%LANG%"=="en" (
    set "PROMPT_EXCLUDE=Exclude (1-!count!) or M: "
    set "MSG_EXCLUDE_INVALID=[!] Invalid input! Please enter numbers between 1 and !count!."
) else (
    set "PROMPT_EXCLUDE=Hariç tutulacak (1-!count!) veya M: "
    set "MSG_EXCLUDE_INVALID=[!] Geçersiz giriş! Lütfen 1 ile !count! arasında sayılar girin."
)

echo.
echo %EXCLUDE_INSTR1%
echo %EXCLUDE_INSTR2%
echo %EXCLUDE_INSTR3%
set /p exclude_nums="%PROMPT_EXCLUDE%"

if /i "!exclude_nums!"=="M" (
    rd /s /q "%TEMP_DIR%" 2>nul
    goto menu
)

:: Sanitize raw input FIRST - only digits, spaces and commas are allowed.
:: Checked via delayed expansion (!exclude_nums!) so the value can't break
:: out of this command line; only after it passes do the `for /f` loops
:: below expand it, preventing command injection via metacharacters like
:: & | ( ) ^ etc.
echo !exclude_nums!| findstr /r "^[0-9, ]*$" >nul
if not !errorlevel! equ 0 (
    echo.
    echo %MSG_EXCLUDE_INVALID%
    timeout /t 2 >nul
    rd /s /q "%TEMP_DIR%" 2>nul
    goto exclude_apps
)

:: Validate input
set "valid=1"
for /f "tokens=1-99 delims= ," %%n in ("!exclude_nums:,= !") do (
    echo %%n| findstr /r "^[0-9][0-9]*$" >nul || set "valid=0"
    if %%n lss 1 set "valid=0"
    if %%n gtr %count% set "valid=0"
)
if "!valid!"=="0" (
    echo.
echo %MSG_EXCLUDE_INVALID%
    timeout /t 2 >nul
    rd /s /q "%TEMP_DIR%" 2>nul
    goto exclude_apps
)

:: Show summary
echo.
echo %EXCLUDED_LIST%
for /f "tokens=1-99 delims= ," %%x in ("!exclude_nums:,= !") do (
    findstr /b "%%x -" "%TEMP_DIR%\numbered_list.txt"
)

echo.
echo %WILL_UPGRADE_LIST%
for /L %%i in (1,1,%count%) do (
    set "skip=0"
    for /f "tokens=1-99 delims= ," %%x in ("!exclude_nums:,= !") do (
        if %%i equ %%x set "skip=1"
    )
    if !skip! equ 0 (
        findstr /b "%%i -" "%TEMP_DIR%\numbered_list.txt"
    )
)

echo.
if /i "%LANG%"=="tr" (
    set "YES_KEY=E"
    set "NO_KEY=H"
    set "MENU_KEY=M"
) else (
    set "YES_KEY=Y"
    set "NO_KEY=N"
    set "MENU_KEY=M"
)
set /p confirm="%PROMPT_CONFIRM_EXCLUDE%"
if /i "!confirm!"=="%MENU_KEY%" (
    rd /s /q "%TEMP_DIR%" 2>nul
    goto menu
)
if /i "!confirm!"=="%NO_KEY%" (
    rd /s /q "%TEMP_DIR%" 2>nul
    goto menu
)
if /i "!confirm!"=="%YES_KEY%" goto start_upgrade_exclude

echo.
echo %MSG_YNM_INVALID%
timeout /t 2 >nul
goto exclude_apps

:start_upgrade_exclude
echo.
echo %UPGRADE_EXCL_START%

:: Upgrade non-excluded apps
for /L %%i in (1,1,%count%) do (
    set "skip=0"
    for /f "tokens=1-99 delims= ," %%x in ("!exclude_nums:,= !") do (
        if %%i equ %%x set "skip=1"
    )
    if !skip! equ 0 (
        set /p app_id=<"%TEMP_DIR%\id_%%i.txt"
        echo %UPGRADING_ITEM% !app_id!
        winget upgrade --id "!app_id!" --accept-package-agreements --accept-source-agreements --silent
    )
)

:: Cleanup
rd /s /q "%TEMP_DIR%" 2>nul

echo.
echo %UPGRADE_SELECTED_DONE%
echo %UPGRADE_RESTART_INFO%
pause
goto menu

:exit_script
echo.
echo %EXITING%
timeout /t 5 >nul
exit
