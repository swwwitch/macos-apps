# PodiumAssist 3.3.19 (102) — 2026-11-18

Added the Caps Lock indicator toggle to Basic / Distractions. Uses the undocumented system-wide UIKit redesigned_text_cursor.Enabled override. The UI discloses administrator authentication, restart requirements, and effects on other text cursor indicators. Not included in presets.

The fixed-purpose helper accepts only hide/restore and fixed paths. It checks root ownership, symlinks and writable permissions, backs up the target value and its absence state, and restores it on OFF while preserving unrelated keys. Existing external overrides without our backup are not overwritten from the UI.

PASS: temporary-plist tests covering absent/true/false/empty flag, repeated hide, restore, unrelated values and malformed plist rejection. Isolated NO_DEPLOY build, four-language check and ad-hoc deep/strict signature verification passed. Unrelated dirty SettingsSync.swift was preserved; the validation copy uses its HEAD version.

Launched workspace build102 and confirmed the new OFF toggle and explanation in the Basic tab via AX. No system flag was changed. Administrator-authenticated writes and indicator disappearance after a Mac restart remain UNVERIFIED. No notarization, distribution, commit or push performed.

Artifact: /Users/takano/.codex/visualizations/2026/10/22/01a1623f-15b9-7b33-bfb7-c21089c70e80/PodiumAssist-validation-102/PodiumAssist.app

Primary implementation reference: https://github.com/fuji-mak/Capsomnia/blob/main/SECURITY.md
Apple cursor documentation: https://developer.apple.com/documentation/appkit/adopting-the-system-text-cursor-in-custom-text-views
