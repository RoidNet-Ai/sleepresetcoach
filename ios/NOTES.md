# Runner Xcode project notes

## The Arabic app name is registered by hand and is unproven (2026-12-16)

`Runner/ar.lproj/InfoPlist.strings` carries this app's Arabic name, and it is
wired into `Runner.xcodeproj` by hand: a `InfoPlist.strings` variant group with
the `ar` child, an entry in the Runner target's Resources phase, and `ar` added
to `knownRegions`. Before this, the file existed but was not in the project at
all, so an Arabic phone fell back to the English name in `Info.plist`.

No iOS build has been run since. On the first real iOS build, check three
things:

1. The project opens in Xcode without a repair prompt.
2. An Arabic device shows «نافذة النوم» under the icon and in Settings.
3. An English device shows "Bedtime Window".

If the project does not open cleanly, restore the previous
`ios/Runner.xcodeproj/project.pbxproj` from commit `6b2161d` rather than
patching forward.
