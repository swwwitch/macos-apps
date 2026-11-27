# PodiumAssist 3.3.19 (103) — 2026-11-25

Added the Keynote tab with a Play heading and Fullscreen / Window radio buttons. Reads and operates only the two playback-mode menu items, never the Start Slideshow command. Supports com.apple.Keynote (Creator Studio) and com.apple.iWork.Keynote. Reads the current menu checkmark and verifies it after a change; unavailable state stays unselected. Refreshes on activation and via Refresh Status. No preferences are guessed or written directly.

Primary specification: https://support.apple.com/en-lb/guide/keynote/tan72233051/mac . Confirmed Japanese menu titles in the installed Keynote Creator Studio menu via CUA, and Japanese/Korean/Chinese titles in its MainMenu.strings. Existing presentation was not edited or played.

Isolated NO_DEPLOY build, four-language checks and ad-hoc deep/strict signature verification passed. Unrelated dirty SettingsSync.swift was preserved, with HEAD used only in the validation copy. Earlier uncommitted Caps Lock feature102 is included.

Launched build103, opened Keynote tab, and verified both radio buttons. Accessibility is not granted to this validation build, so controls are correctly disabled and permission guidance is visible. Actual mode reads/writes, playback-state behavior and older Keynote compatibility remain UNVERIFIED. No permission switches changed. No notarization, deployment or commit/push.

Artifact: /Users/takano/.codex/visualizations/2026/10/22/01a1623f-15b9-7b33-bfb7-c21089c70e80/PodiumAssist-validation-103/PodiumAssist.app
