@echo off
REM Creates the signing key ONCE (needs Java: install "Temurin JDK 17" from adoptium.net). Back up keystore\galaxy.jks and the password!
cd /d "%~dp0"
if not exist keystore mkdir keystore
if exist keystore\galaxy.jks ( echo keystore\galaxy.jks already exists - not overwriting. & pause & exit /b 1 )
set /p PW=Choose a password for the signing key (6+ characters): 
keytool -genkeypair -v -storetype PKCS12 -keystore keystore\galaxy.jks -alias galaxy -keyalg RSA -keysize 2048 -validity 36500 -storepass "%PW%" -keypass "%PW%" -dname "CN=GalaxyAutomation, O=GalaxyAutomation, C=IN"
echo.
echo For GitHub Actions add two secrets (Settings ^> Secrets and variables ^> Actions):
echo   ANDROID_KEYSTORE_PASSWORD = the password you just typed
echo   ANDROID_KEYSTORE_B64      = the text saved in keystore\galaxy_b64.txt
certutil -encode keystore\galaxy.jks keystore\galaxy_b64_raw.txt >nul
powershell -NoProfile -Command "[Convert]::ToBase64String([IO.File]::ReadAllBytes('keystore\galaxy.jks')) | Set-Content -NoNewline keystore\galaxy_b64.txt"
del keystore\galaxy_b64_raw.txt
pause
