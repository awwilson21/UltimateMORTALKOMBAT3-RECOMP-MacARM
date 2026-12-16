Ultimate Mortal Kombat 3 Recomp

A focused guide to this Ultimate Mortal Kombat 3 build. It combines the original arcade game implementation with this build's launcher, controller, DIP switch, and rendering changes.

This build

• Launch Ultimate Mortal Kombat 3 from the game menu or directly with --game umk3.
• Navigate menus with the keyboard, game controller, or mouse.
• Configure gameplay rendering with a 4K minimum internal target, or 2x/4x supersampling based on the current window or fullscreen output. The rendered image is resolved to the selected output dimensions.
• Gameplay frames use two Scale2x edge-reconstruction passes and nearest-neighbour output. Image filters and their thumbstick-click shortcuts are disabled. Reconstruction can smooth the appearance of pixel edges, but cannot add artwork detail that is not present in the original game data.
• Open the original DIP SWITCHES service menu from the out-of-game Machine settings. DIP settings are stored with the game's nonvolatile memory.
• The launcher credit appears at the bottom of its menu.
• macOS packaging is provided by tools/macos/make_app.sh in the source checkout.
The game runs from the original ROM data at its native arcade resolution. A 4K render target and supersampling affect GPU rendering and output quality; they do not replace the original game graphics with newly authored 4K assets.

Running

This project does not include game ROMs. Provide your own MAME UMK3 ROM set (umk3.zip) in the roms/ folder. The application detects supported ROM data and starts the game when its required files are present.
Use the launch option below to open UMK3 directly:
sh
MKRecomp --game umk3
Use code with caution.
Settings are stored alongside the application in mk_recomp.ini. See the upstream project information below for build and recompilation details.

---------------------------------------------------------------------------------------------------------------------
---Original project information

The application is based on Mortal Kombat Recomp, which brings the Midway arcade games Mortal Kombat, Mortal Kombat II, Mortal Kombat 3, and Ultimate Mortal Kombat 3 together in one application. The original project builds on NBA JAM Recomp and emulates Midway's T-Unit and Wolf Unit arcade boards.

UMK3 arcade implementation

Ultimate Mortal Kombat 3 (1995, revisions 1.2, 1.1, and 1.0) runs on the Wolf Unit board with DCS 8K sound. The supported MAME ROM set is umk3.zip. The original project reports the game as playable with sound and tested through attract mode and fights.
The Wolf Unit implementation includes the simulated security PIC (prefix 528), DCS 8K sound, UMK3 graphics mapping (u110-u113), and the palette ring-buffer adjustment used to avoid incorrect colors. UMK3 supports six buttons per player and its own Wolf Unit input layout.

Recompilation and game data

The original game code is copyrighted and is not included. With a user's own ROMs, tools/build_recomp.sh can statically recompile the TMS34010 program. The project loads the generated module at runtime and falls back to the interpreter for code that has not yet been recompiled. Generated modules contain code derived from copyrighted ROMs and should not be shared or uploaded.
Use your own umk3.zip in roms/. The application identifies ROM files by CRC32, including files found in subfolders and ZIP archives.

UMK3 cheats

The original project includes cheats checked against the ROM: unlock Mileena, Ermac, and Classic Sub-Zero; infinite energy for either player; and infinite run for either player. Unlocks are stored in the board CMOS with its checksum fixed. Cheats are unavailable in online games.

Original controls

The arcade panel uses high punch, block, and high kick on the top row; low punch, run, and low kick on the bottom row. Keyboard and controller bindings can be changed in Settings > Controls or in mk_recomp.ini.

Input	Move	HP	BL	HK	LP	Run	LK	Start	Coin
P1
	Arrows	A	S	D	Z	X	C	1	5
P2
	I J K L	R	T	Y	F	G	H	2	6
Pad
	D-Pad / Stick	Y	RB / RT	B	X	LB / LT	A	Start	Back


Building

The original source project documents Linux and Windows builds through its Makefile and provides tools/macos/make_app.sh for macOS app packaging. tools/build_recomp.sh builds recompiled game modules from ROMs supplied by the user. Consult the source checkout's Makefile and build scripts for platform-specific commands and dependencies.

License and credits

The project's code is released under the BSD 3-Clause license. Third-party components include CPU cores and board logic based on MAME (BSD 3-Clause), ymfm (BSD 3-Clause), miniz (MIT / Unlicense), stb_truetype (public domain / MIT), SDL2 (zlib), and the Nosifer, Metal Mania, and Oswald fonts (SIL Open Font License).
Mortal Kombat is a trademark of Warner Bros. Entertainment; Midway is a trademark of its owners. This is a non-profit fan project and is not affiliated with them.
Original project credits:
• Pocket_lucho — original project creator. Support: buymeacoffee.com/pocket_lucho
• Claude (Anthropic) — credited by the original project
• Midway Games — the original games
• The MAME team — including Alex Pasadyn, Zsolt Vasvari, Ernesto Corvi, Aaron Giles, and many others
• Aaron Giles — ymfm
• NBA JAM Recomp — application base
