#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
UPDATER_ROOT="$PWD/../../Shared/Updater"
source "$UPDATER_ROOT/build-support.sh"
STAGING=$(mktemp -d /private/tmp/podiumassist-build.XXXXXX)
trap 'rm -rf "$STAGING"' EXIT
APP="$STAGING/PodiumAssist.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
xcrun swiftc Sources/Toki/AppSwitchHider.swift Sources/Toki/ExcludedApps.swift Sources/Toki/AppSurface.swift Sources/Toki/StartupWindow.swift Sources/Toki/SettingsSection.swift Sources/Toki/MenuBarPresence.swift "${UPDATE_SWIFT_FLAGS[@]}" Sources/Toki/UpdateSupport.swift Sources/Toki/AccessibilityPermission.swift Sources/Toki/QuitApps.swift Sources/Toki/LaunchApps.swift Sources/Toki/PointerSize.swift Sources/Toki/SystemSettingsSwitch.swift Sources/Toki/KeynotePlayback.swift Sources/Toki/ZoomSettings.swift Sources/Toki/CapsLockIndicator.swift Sources/Toki/KeyboardBacklight.swift Sources/Toki/BrowserHistory.swift Sources/Toki/DisplayResolution.swift Sources/Toki/NetworkSpeed.swift Sources/Toki/PresetSaveSheet.swift Sources/Toki/SettingsSync.swift -parse-as-library Sources/Toki/HelpDocument.swift Sources/Toki/LocalHelp.swift Sources/Toki/TokiApp.swift Sources/Toki/Localization.swift Sources/Toki/LoginAtLaunch.swift Sources/Toki/WindowActivationPolicy.swift Sources/Toki/AboutSection.swift -sdk "$(xcrun --sdk macosx --show-sdk-path)" -target "$(uname -m)-apple-macosx13.0" -module-cache-path "$STAGING/module-cache" -O -o "$APP/Contents/MacOS/Toki"
xcrun swiftc -parse-as-library Tools/CapsIndicatorHelper.swift -O -o "$APP/Contents/MacOS/CapsIndicatorHelper"
codesign --force --sign "${PODIUMASSIST_SIGNING_IDENTITY:-301A41C0A37B6B578B7477229015992E8AA34E44}" "$APP/Contents/MacOS/CapsIndicatorHelper"
cp Resources/Info.plist "$APP/Contents/Info.plist"
cp ../Assets/PodiumAssist.icns "$APP/Contents/Resources/PodiumAssist.icns"
cp -R Localizations/*.lproj "$APP/Contents/Resources/"
python3 Tests/check-localization.py --app "$APP"
embed_updates "$APP"
"$UPDATER_ROOT/../AppIcon/apply-app-icon.sh" "$APP"
xattr -cr "$APP"
# A certificate-backed identity (team PL9S9PXX96) so Accessibility / Automation grants follow the app
# rather than a changing ad-hoc hash (same as KakkoReplace / MightyEdit).
SIGNING_IDENTITY="${PODIUMASSIST_SIGNING_IDENTITY:-301A41C0A37B6B578B7477229015992E8AA34E44}"
codesign --force --sign "$SIGNING_IDENTITY" --timestamp=none "$APP"
codesign --verify --deep --strict "$APP"
python3 ../../Shared/BuildTools/publish_latest.py "$APP"
backup="../Backups/before-build-$(date +%Y%m%d-%H%M%S)-$$"
mkdir -p "$backup"
if [[ -d ../PodiumAssist.app ]]; then mv ../PodiumAssist.app "$backup/"; fi
ditto "$APP" ../PodiumAssist.app
codesign --verify --deep --strict ../PodiumAssist.app
printf 'Built and published: PodiumAssist.app\n'
