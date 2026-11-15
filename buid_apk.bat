@echo off
cd /d C:\dev\gas_guard
echo === Cleaning ===
call flutter clean
echo === Getting packages ===
call flutter pub get
echo === Building APK ===
call flutter build apk --release
echo.
if exist "android\app\build\outputs\apk\release\app-release.apk" (
    echo BUILD OK
    echo APK: C:\dev\gas_guard\android\app\build\outputs\apk\release\app-release.apk
) else (
    echo BUILD FAILED - APK not found. Copy the red error above.
)
pause