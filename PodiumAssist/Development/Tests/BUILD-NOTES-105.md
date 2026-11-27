# PodiumAssist 3.3.19 (105) development validation — 2026-11-28 JST

Development host: MacBook-Pro-14-2024-sw (7). Isolated branch codex/podiumassist-final-20261128, based on origin/main fa898887. Public GitHub latest confirmed as 3.3.19 (101). Candidate 105 does not decrease released numbering.

## Scope and preservation

Includes builds 102–104: Caps Lock indicator setting and helper, Keynote playback radio buttons and menu validation fix. Removes build-time repository-wide sync scripts so the committed sources are the sources compiled. Helper and app use the same certificate identity by default. Updates the four-language permission explanation to include zoom and Keynote.

Original dirty tracked changes and PodiumAssist untracked files preserved at /private/tmp/podium-final-20261128-backup. Unrelated app changes and SettingsSync.swift excluded. Original checkout remains untouched except the task-start queue entry.

## Automated verification

- CapsIndicatorTests: PASS (temporary files only; restore absent/true/false/empty state, repeat hide, preserve unrelated fields, reject malformed plist).
- LogicTests: PASS (linked times, scheduled countdown, expiry, serialization, selective presets).
- SettingsSharingTests: PASS (merge keeps this Mac's presets and values).
- ZoomAutoFactorsTests: PASS (automatic factors and slider geometry).
- Four-language localization checker, NO_DEPLOY build and deep/strict signature: PASS. Team PL9S9PXX96. Existing compiler warnings remain; not a Swift 6 migration.

## Runtime verification

- Old build103 was still running and blocked launching a different copy. Closed it with its Quit button, then launched workspace build105.
- Header 3.3.19 (105), Basic toggle and explanation confirmed.
- Caps Lock confirmation Cancel: toggle remains OFF; no privileged write performed.
- Zoom retained 3.78 / 1.89 and F1 / F2 / F3; fixed endpoints 1 / 15 visible.
- Window close followed by reopen displayed the zoom tab again. Continuous residency during close was not independently verified.
- Quit button terminated Toki (process check), then relaunch succeeded and selected tab / zoom values persisted.
- Before/after preferences comparison: preset JSON semantically identical despite encoding byte changes. Changed keys only selected tab, presets serialization and existing settings-sync bookkeeping. No preset saved or applied in UI testing.
- Settings opened in front of main. Permission state correctly shown as not authorized.

## Outstanding validation — not release-ready

Keynote state reading and mode switch round-trip remain BLOCKED pending Accessibility permission for this certificate-signed validation app. User asked to grant it. No permission changed by agent. Caps Lock administrator-authenticated write and post-reboot visual effect remain UNVERIFIED. Full settings minimize/click ordering, login/reboot, two-copy race tests remain unverified. No notarization, public release, or /Applications / Dropbox deployment.

Remote source SHA is the commit containing this record (obtain with git log); an external delivery record will contain its exact SHA and artifact manifest.
