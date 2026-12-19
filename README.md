# NotProton Focus

A per-game workaround for [Steam Big Picture staying above Windows games](https://github.com/NotProtonNot/NotProton/issues/311). Requires Apple silicon, macOS 15 or later and a NotProton Rosetta runner.

Quit Steam. Copy the entire `focus` folder and place `notproton-focus.conf` in the `plugins` folder under `~/Library/Application Support/notproton/`. Create missing folders and keep your other plugins.

Open Steam and choose **Library → game → Properties → Compatibility → NotProton Focus → Focus fullscreen game on launch**. Enable it for affected games only. Restart the game to apply changes.

The plugin runs at launch in both Big Picture and desktop Steam. It looks for a visible game window covering at least 80% of the display in each dimension, then requests keyboard focus if Steam is still in front. If Big Picture hides and macOS brings a previous app forward, it also allows a six-second handoff unless it detects a recent key press or click. If the game stays behind Steam, a small helper app briefly appears in the Dock, passes focus to the game and exits. The plugin stops after the game holds focus or the launch timeout expires. It leaves display settings alone. It does not handle Steam’s Resume Game button.

To disable it, clear the checkbox and restart the game. To uninstall, quit Steam and remove the plugin configuration and its `focus` folder. Build with `./build.sh` using Apple Command Line Tools.
