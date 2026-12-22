# NotProton Focus

**[Download for Mac (.dmg)](https://github.com/woahitsraj/notproton-focus/releases/latest/download/NotProton-Focus.dmg)** · [ZIP](https://github.com/woahitsraj/notproton-focus/releases/latest/download/NotProton-Focus.zip) · [Release notes and checksum](https://github.com/woahitsraj/notproton-focus/releases/latest)

Bring a fullscreen or borderless Windows game to the front when Steam Big Picture stays on top. Enable it separately for each affected game. No game files or display settings need to change.

Requires Apple silicon, macOS 15 or later and a [NotProton](https://github.com/NotProtonNot/NotProton) runner. The stable download supports Rosetta. Tested with *Metaphor: ReFantazio* in Big Picture using NotProton 1.3.1 and CrossOver 26.3. Other games are untested. Native Mac games are unsupported.

**[Download the experimental FEX beta](https://github.com/woahitsraj/notproton-focus/releases/tag/v0.2.0-beta.1)** for the ARM64 runner. The plugin includes an arm64 library for [NotProton’s FEX loader](https://github.com/NotProtonNot/NotProton/blob/v1.3.2/plugin-host/npload.c). A full game launch on FEX still needs testing. When updating, replace both the **focus** folder and **plugins/notproton-focus.conf**.

## Install

1. Open **NotProton-Focus.dmg** or extract the ZIP. Quit your games and fully quit Steam.
2. In Finder press **Shift-Command-G** and open `~/Library/Application Support/notproton/`.
3. Copy the entire **focus** folder there. Leave **NotProton Focus.app** inside that folder. It runs automatically.
4. Copy **notproton-focus.conf** from the download’s **plugins** folder into the existing **plugins** folder. Create it if missing and keep your other plugins.

Your NotProton folder should now contain these files.

```text
~/Library/Application Support/notproton/
├── focus/
│   ├── NotProton Focus.app
│   └── NotProtonFocus.dylib
└── plugins/
    └── notproton-focus.conf
```

5. Reopen Steam. In **Library → game → Properties → Compatibility**, select a NotProton Rosetta runner or, for the experimental build, a FEX runner with plugin support. Under **NotProton Focus**, enable **Focus fullscreen game on launch**.
6. Launch the game from Big Picture. A helper may appear briefly in the Dock and then close.

The release helper and library are Developer ID signed and notarized by Apple. Copy the entire folder before ejecting the disk image. Use only with games that allow plugins.

## How it works

This is a workaround for [Steam Big Picture staying above Windows games](https://github.com/NotProtonNot/NotProton/issues/311). It runs during startup in both Big Picture and desktop Steam. It waits up to a minute for a visible game window covering at least 80% of the display in each dimension.

If Steam still has focus, the plugin asks macOS to bring the game forward. If needed, a helper app passes focus to the game and exits. When Big Picture hides and macOS brings a previous app forward, the plugin allows a six-second handoff unless it detects a recent key press or click.

The plugin stops once the game holds focus or five seconds after the window appears, whichever comes first. It does not handle Steam’s **Resume Game** button. For diagnostics, look for `[NotProtonFocus]` in the game’s `notproton-wine.log`.

## Disable or uninstall

Clear the checkbox and restart the game to disable it. To uninstall, quit Steam and remove only `plugins/notproton-focus.conf`, `focus/NotProtonFocus.dylib` and `focus/NotProton Focus.app`.

## Build and license

Run `./build.sh` with Apple Command Line Tools installed. The ZIP and SHA-256 checksum are written to `dist/`.

[GNU GPL version 3 only](LICENSE). The game process check is adapted from [Alloy Performance Toolkit](https://github.com/woahitsraj/alloy-performance-toolkit/blob/f8f6448e386f468fdf266db44d01c4a8e2627da7/Toolkit.m). NotProton Focus is an independent community plugin.

## Publishing

On the signing Mac, set `SIGN_ID` to your Developer ID Application identity and `NOTARY_PROFILE` to a validated notarytool Keychain profile. From a clean, published main branch, run `./scripts/release.sh VERSION` with a version such as `0.2.0`. The script signs the Mac code, submits it to Apple, attaches the ticket to the disk image and stages a GitHub draft. The tag workflow verifies the signed downloads before publication. Use a version like `0.2.0-beta.1` for a prerelease that keeps the stable download unchanged. The signing key stays on the Mac.
