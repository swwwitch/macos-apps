# Caps Lock protected-parent regression — 2026-12-15 JST

Host: MacBookPro13-M5-2025.local (notarization role). Base source 439b93242b4f310f53640bf7bf4c21dbdafcdac0, version3.3.19 build105 retained (unreleased candidate).

The real FeatureFlags parent is root:wheel 0700. A user process cannot traverse it. The previous app re-read the file without privilege after the privileged helper had already verified its write, so successful writes could be reported as failures and the switch reset to OFF.

The helper now returns only hidden/restored after its existing read-back verification. The app accepts only that exact result and no AppleScript error, caches the confirmed state, and uses it only while its restore backup exists if the protected file cannot be read. Directly readable system state takes precedence. A four-language notice identifies the cached-state limitation. Root directory permissions remain unchanged.

Automated PASS: CapsIndicatorStateTests (unreadable parent simulation, direct state precedence, missing backup, helper response mismatch/cancellation, hide/restore response); CapsIndicatorTests (temporary files: repeated hide, restore absent/true/false, preserve unrelated values, reject malformed plist). No system mutation by these tests.

Runtime administrator write, post-reboot effect/restore and Keynote mode switching remain pending. This checkpoint is not release-ready. No /Applications/Dropbox replacement and no PodiumAssist Release/note update.
