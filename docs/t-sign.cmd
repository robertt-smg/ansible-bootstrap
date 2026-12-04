@ECHO OFF
:REM to install, run this in c:\batch
:REM curl -o t-sign.cmd https://robertt-smg.github.io/ansible-bootstrap/t-sign.cmd
SETLOCAL
:# Start airQuest Terminal Session (with RDP signing)

if not exist "C:\tmp\airQuest" mkdir -p "C:\tmp\airQuest"
curl -o C:\tmp\airQuest\airquest.ico https://robertt-smg.github.io/ansible-bootstrap/airquest.ico
curl -o C:\tmp\airQuest\get_sid.vbs https://robertt-smg.github.io/ansible-bootstrap/get_sid.vbs


setlocal enabledelayedexpansion

set "TEMPFILE=sid.tmp"

set "USER=%*"
if ["%USER%"] == [""]  (
   echo Using default user %USERNAME% as argument
   set "USER=%USERNAME%"
) else (
   echo Using passed user as argument %USER%

)
if [%LOGONSERVER%] == [\\DC1]  (
   rem SID und Username mit get_sid.vbs ermitteln
   set "SID="
   set "SAMACCOUNTNAME="
   rem SID und Username mit get_sid.vbs ermitteln
   for /f "delims=" %%A in ('cscript //nologo C:\tmp\airQuest\get_sid.vbs "%USER%"') do call %%A
)

if not defined SID (
   set "TEMPFILE=sid.tmp"

   echo SID mit whoami /user ermitteln
   set "SID="
   for /f "tokens=1,2 delims=," %%A in ('C:\Windows\System32\whoami.exe /user /nh /FO csv') do (
      set "SAMACCOUNTNAME=%%~A"
      set "SID=%%~B"
   )
)
if not [%LOGONSERVER%] == [\\DC1]  (
   echo Not in Domain
    rem Set SAMACCOUNTNAME based on SID static table
    if "%SID%"=="S-1-5-21-1214440339-1383384898-1060284298-13875" set "SAMACCOUNTNAME=robertt"
    if "%SID%"=="S-1-5-21-1214440339-1383384898-1060284298-14736" set "SAMACCOUNTNAME=alexandrarab"
    if "%SID%"=="S-1-5-21-1214440339-1383384898-1060284298-14743" set "SAMACCOUNTNAME=guidoa"
    if "%SID%"=="S-1-5-21-2118902758-2007634129-3050185254-1002" ( # lokales Konto

      set "SID=S-1-5-21-1214440339-1383384898-1060284298-13878"
      set "SAMACCOUNTNAME=sandrakr"
    )
    if "%SID%"=="S-1-5-21-1214440339-1383384898-1060284298-14735" set "SAMACCOUNTNAME=patrickde"
    if "%SID%"=="S-1-5-21-2510654446-525309667-2785132758-1002" ( # lokales Konto
      set "SID=S-1-5-21-1214440339-1383384898-1060284298-14735"
      set "SAMACCOUNTNAME=patrickde"
    )
    if "%SID%"=="S-1-5-21-1214440339-1383384898-1060284298-13194" set "SAMACCOUNTNAME=stefankr"
    if "%SID%"=="S-1-5-21-1214440339-1383384898-1060284298-13874" set "SAMACCOUNTNAME=sarahb"
    if "%SID%"=="S-1-5-21-1214440339-1383384898-1060284298-12136" set "SAMACCOUNTNAME=malter"
    if "%SID%"=="S-1-5-21-4160103547-2117186805-284825804-1005" ( # lokales Konto
      set "SID=S-1-5-21-1214440339-1383384898-1060284298-14643"
      set "SAMACCOUNTNAME=Biancag"
    )
    if "%SID%"=="S-1-5-21-1214440339-1383384898-1060284298-11201" set "SAMACCOUNTNAME=manuelat"
    if "%SID%"=="S-1-5-21-1214440339-1383384898-1060284298-13898" set "SAMACCOUNTNAME=markussc"
    if "%SID%"=="S-1-5-21-1214440339-1383384898-1060284298-13915" set "SAMACCOUNTNAME=annad"
    if "%SID%"=="S-1-5-21-1214440339-1383384898-1060284298-14771" set "SAMACCOUNTNAME=hannelorese"

    if "%SID%"=="S-1-5-21-1214440339-1383384898-1060284298-1219" set "SAMACCOUNTNAME=stefanieh"
    if "%SID%"=="S-1-5-21-1214440339-1383384898-1060284298-12592" set "SAMACCOUNTNAME=elisas"

)

if not defined SAMACCOUNTNAME (
    msg * User: '%USER%' wurde nicht gefunden, SAMACCOUNTNAME konnte nicht ermittelt werden
    goto :eof
)

if not defined SID (
    msg * User: '%USER%' wurde nicht gefunden, SID konnte nicht ermittelt werden
    goto :eof
)

if defined SID (
   echo %SID%> "%TEMPFILE%"
   set "HASH="
   for /f "skip=1 tokens=1" %%H in ('certutil -hashfile "%TEMPFILE%" MD5') do (
      if not defined HASH (
         set "HASH=%%H"
      )
   )
   set "sPass=!HASH!@SMG"

)

rem Definition of heredoc macro
setlocal DisableDelayedExpansion
set LF=^


::Above 2 blank lines are required - do not remove
set ^"\n=^^^%LF%%LF%^%LF%%LF%^^"
set heredoc=for %%n in (1 2) do if %%n==2 (%\n%
       for /F "tokens=1,2" %%a in ("!argv!") do (%\n%
          if "%%b" equ "" (call :heredoc %%a) else call :heredoc %%a^>%%b%\n%
          endlocal ^& goto %%a%\n%
       )%\n%
    ) else setlocal EnableDelayedExpansion ^& set argv=

set rdpFile="%TEMP%\airQuest.rdp"
set "sServer=%TS_SERVER%"
if [%sServer%] == []  (
    set "sServer=t01.smg-air-conso.com"
)
set "sUser=%SAMACCOUNTNAME%"


%heredoc% :rdp_file %rdpFile%
allow desktop composition:i:0
allow font smoothing:i:0
alternate shell:s:rdpinit.exe
audiocapturemode:i:0
audiomode:i:0
authentication level:i:0
autoreconnection enabled:i:1
bandwidthautodetect:i:1
bitmapcachepersistenable:i:1
compression:i:1
connection type:i:2
desktopheight:i:600
desktopwidth:i:800
disable cursor setting:i:0
disable full window drag:i:0
disable menu anims:i:0
disable themes:i:0
disable wallpaper:i:0
disableremoteappcapscheck:i:1
displayconnectionbar:i:1
drivestoredirect:s:*
enablecredsspsupport:i:1
enablerdsaadauth:i:0
enableworkspacereconnect:i:0
full address:s:!sServer!
gatewaybrokeringtype:i:0
gatewaycredentialssource:i:4
gatewayhostname:s:
gatewayprofileusagemethod:i:0
gatewayusagemethod:i:2
keyboardhook:i:0
negotiate security layer:i:1
networkautodetect:i:1
prompt for credentials on client:i:0
prompt for credentials:i:0
promptcredentialonce:i:0
redirectclipboard:i:1
redirectcomports:i:0
redirectlocation:i:0
redirectposdevices:i:0
redirectprinters:i:0
redirectsmartcards:i:0
redirectwebauthn:i:0
remoteapplicationcmdline:s:
remoteapplicationicon:s:
remoteapplicationmode:i:1
remoteapplicationprogram:s:d:\batch\aq_cli.cmd
remoteapplicationcmdline:s:-c runaq_ts
remoteappmousemoveinject:i:1
screen mode id:i:2
server port:i:3389
session bpp:i:32
shell working directory:s:d:\data
span monitors:i:0
use multimon:i:1
use redirection server name:i:0
username:s:SMG-AIRCONSO.COM\!SAMACCOUNTNAME!
domain:s:SMG-AIRCONSO.COM
videoplaybackmode:i:0
winposstr:s:0,3,0,0,800,600
:rdp_file

:rem type "%rdpFile%"

:: -----------------------------------------------------------------------
:: Download signing certificate and sign RDP file via PowerShell CMS
:: (rdpsign.exe only searches LocalMachine\My which requires elevation)
:: -----------------------------------------------------------------------
setlocal EnableDelayedExpansion
set "SIGN_CERT=%TEMP%\rdp-sign.pfx"
set "SIGN_URL=https://docela.intern.smg-air-conso.com/rdp-sign/server.pfx"
set "SIGN_TOKEN=f2264892c6180347e90@ea52daab470938043900e"
set "SIGN_PS1=%TEMP%\rdp-sign-helper.ps1"

echo Downloading signing certificate ...
curl -s -H "X-RDP-Token: %SIGN_TOKEN%" -o "%SIGN_CERT%" "%SIGN_URL%"

if not exist "%SIGN_CERT%" (
    echo WARNING: Could not download signing cert, launching unsigned RDP
    goto :launch
)

echo Writing signing helper ...
echo Add-Type -AssemblyName System.Security > "%SIGN_PS1%"
echo $pf = $env:RDP_SIGN_PFX >> "%SIGN_PS1%"
echo $rf = $env:RDP_SIGN_FILE >> "%SIGN_PS1%"
echo $cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2 -ArgumentList $pf, (New-Object System.Security.SecureString), 'EphemeralKeySet' >> "%SIGN_PS1%"
echo $store = New-Object System.Security.Cryptography.X509Certificates.X509Store -ArgumentList 'TrustedPublisher', 'CurrentUser' >> "%SIGN_PS1%"
echo $store.Open('ReadWrite'); $store.Add($cert); $store.Close() >> "%SIGN_PS1%"
echo $ansiEnc = [System.Text.Encoding]::Default >> "%SIGN_PS1%"
echo $utf16Enc = [System.Text.Encoding]::Unicode >> "%SIGN_PS1%"
echo $text = [System.IO.File]::ReadAllText($rf, $ansiEnc) >> "%SIGN_PS1%"
echo $filtered = New-Object System.Collections.Generic.List[string] >> "%SIGN_PS1%"
echo foreach ($ln in ($text.TrimEnd() -split ([char]13+[char]10))) { if ($ln -notmatch '^signature:s:') { $filtered.Add($ln) } } >> "%SIGN_PS1%"
echo $content = ($filtered -join ([char]13+[char]10)) + ([char]13+[char]10) >> "%SIGN_PS1%"
echo [System.IO.File]::WriteAllText($rf, $content, $utf16Enc) >> "%SIGN_PS1%"
echo $bytes = [System.IO.File]::ReadAllBytes($rf) >> "%SIGN_PS1%"
echo $ci = New-Object System.Security.Cryptography.Pkcs.ContentInfo -ArgumentList (,$bytes) >> "%SIGN_PS1%"
echo $cms = New-Object System.Security.Cryptography.Pkcs.SignedCms -ArgumentList $ci, $false >> "%SIGN_PS1%"
echo $sg = New-Object System.Security.Cryptography.Pkcs.CmsSigner -ArgumentList $cert >> "%SIGN_PS1%"
echo $sg.IncludeOption = 'ExcludeRoot' >> "%SIGN_PS1%"
echo $cms.ComputeSignature($sg, $false) >> "%SIGN_PS1%"
echo $sig = [Convert]::ToBase64String($cms.Encode()) >> "%SIGN_PS1%"
echo $sigBytes = $utf16Enc.GetBytes('signature:s:' + $sig + ([char]13+[char]10)) >> "%SIGN_PS1%"
echo $fs = [System.IO.File]::Open($rf, [System.IO.FileMode]::Append, [System.IO.FileAccess]::Write) >> "%SIGN_PS1%"
echo $fs.Write($sigBytes, 0, $sigBytes.Length); $fs.Close() >> "%SIGN_PS1%"
echo Write-Host "RDP signed OK: $($cert.Thumbprint)" >> "%SIGN_PS1%"

set "RDP_SIGN_PFX=%SIGN_CERT%"
set RDP_SIGN_FILE=%rdpFile:"=%
powershell -NoProfile -ExecutionPolicy Bypass -File "%SIGN_PS1%"

del "%SIGN_PS1%" >nul 2>&1
del "%SIGN_CERT%" >nul 2>&1

:launch
:: -----------------------------------------------------------------------

:: Bypass publisher warning for this server
reg add "HKCU\Software\Microsoft\Terminal Server Client\PublisherBypassList" /v "%sServer%" /t REG_SZ /d "" /f >nul 2>&1

:: Add a new connection definition method to the vault
cmdkey /generic:TERMSRV/%sServer% /user:SMG-AIRCONSO.COM\%sUser% /pass:%sPass%
echo Benutzer: %SAMACCOUNTNAME% (%SID%) wird verbunden .... bitte warten ...

:: Write auto-clicker: finds and clicks Verbinden button in mstsc warning dialog
set "CLICK_PS1=%TEMP%\rdp-autoclick.ps1"
echo Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes > "%CLICK_PS1%"
echo $deadline = [datetime]::Now.AddSeconds(20) >> "%CLICK_PS1%"
echo $btnType = [System.Windows.Automation.ControlType]::Button >> "%CLICK_PS1%"
echo $root = [System.Windows.Automation.AutomationElement]::RootElement >> "%CLICK_PS1%"
echo while ([datetime]::Now -lt $deadline) { >> "%CLICK_PS1%"
echo     $cond = New-Object System.Windows.Automation.AndCondition( >> "%CLICK_PS1%"
echo         (New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::ControlTypeProperty, $btnType)), >> "%CLICK_PS1%"
echo         (New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::NameProperty, 'Verbinden'))) >> "%CLICK_PS1%"
echo     $btn = $root.FindFirst([System.Windows.Automation.TreeScope]::Descendants, $cond) >> "%CLICK_PS1%"
echo     if ($btn) { $btn.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); exit } >> "%CLICK_PS1%"
echo     Start-Sleep -Milliseconds 300 >> "%CLICK_PS1%"
echo } >> "%CLICK_PS1%"
start /b powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "%CLICK_PS1%"

:type %rdpFile%
start mstsc %rdpFile%

C:\Windows\System32\timeout.exe /t 30
cmdkey /delete:TERMSRV/%sServer%

reg delete "HKCU\Software\Microsoft\Terminal Server Client\PublisherBypassList" /v "%sServer%" /f >nul 2>&1
del "%CLICK_PS1%" >nul 2>&1
powershell -NoProfile -Command "Get-ChildItem Cert:\CurrentUser\TrustedPublisher | Where-Object { $_.Subject -match 'rdp-sign' } | ForEach-Object { Remove-Item -Path $_.PSPath -Force }" >nul 2>&1
powershell -NoProfile -Command "Get-ChildItem Cert:\CurrentUser\My | Where-Object { $_.Subject -match 'rdp-sign' } | ForEach-Object { Remove-Item -Path $_.PSPath -Force }" >nul 2>&1

del "%TEMPFILE%"
cat "%rdpFile%"
del "%rdpFile%"

:rem ####################################################################################################### EOF
goto :eof
:heredoc label
set "skip="
for /F "delims=:" %%a in ('findstr /N "%1" "%~F0"') do (
   if not defined skip (set skip=%%a) else set /A lines=%%a-skip-1
)
for /F "skip=%skip% delims=" %%a in ('findstr /N "^" "%~F0"') do (
   set "line=%%a"
   echo(!line:*:=!
   set /A lines-=1
   if !lines! == 0 exit /B
)
exit /B
rem -------------------------

:eof
cls

: rem https://superuser.com/questions/1756354/windows-defender-credential-guard-does-not-allow-using-saved-credentials-for-r
