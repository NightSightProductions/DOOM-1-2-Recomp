# DOOM + DOOM II Recomp

**DOOM + DOOM II Recomp** is a native Apple Silicon port of **DOOM + DOOM II** (id Software and Nightdive Studios,
2024), made by statically recompiling the original Windows release.

DOOM + DOOM II never had a Mac version. This project translates the game's own 64-bit Windows executable and its DLLs,
function by function, into C and compiles it for arm64, so the KEX engine runs natively on macOS, with no Wine, no
Rosetta and no x86 emulation at run time. The engine and game code run unchanged; the parts that talked to Windows
(windows and input, files, threads, audio, networking, Steam) are replaced with native implementations. Both of the
game's renderers run on Metal: Direct3D 11 through [DXMT](https://github.com/3Shain/dxmt), and Vulkan through
[KosmicKrisp](https://docs.mesa3d.org/drivers/kosmickrisp.html), Mesa's Vulkan driver for Apple GPUs, which the app
bundles.

This is an unofficial community project. It is not affiliated with or endorsed by id Software, Nightdive Studios,
Bethesda or ZeniMax. **You need your own copy of the game**: none of the game's code or data files are included in
this repository.

## Playing on macOS

  1. Install the **Windows** version of **DOOM + DOOM II** from Steam (with Steam for Mac, or Steam for Windows in
     [CrossOver](https://www.codeweavers.com/crossover)). Make sure the game is fully downloaded and updated.
  2. Download `DOOM-1-2-Recomp-macOS.dmg` from the
     [Releases](https://github.com/NightSightProductions/DOOM-1-2-Recomp/releases) page.
  3. Open it and run **Install DOOM + DOOM II Recomp**. The installer finds your copy of the game, checks that it is
     the supported release, and builds the game on your Mac. It needs about 4 GB of temporary disk space, an internet
     connection and Apple's Command Line Tools (the installer offers to install them).
  4. Launch **DOOM + DOOM II** from your Applications folder.

Release builds are not notarized by Apple yet, so macOS blocks the installer the first time it is opened. To allow
it, go to **System Settings > Privacy & Security** and click **Open Anyway**.

## Building from source

You need an Apple Silicon Mac, Apple's Command Line Tools (`xcode-select --install`) and the **Windows** version of
**DOOM + DOOM II** from Steam (app 2280, installed as `Ultimate Doom`), fully downloaded and updated.

```
git clone --recursive https://github.com/NightSightProductions/DOOM-1-2-Recomp.git
cd DOOM-1-2-Recomp
scripts/build.sh "/path/to/Ultimate Doom"
```

Without a path, the script looks in the Mac Steam library (`steamapps/common/Ultimate Doom`). It checks that the
game is the supported release (by the SHA-256 of `rerelease/doom.exe`), translates its code to C, compiles it and
packages `build/DOOM12.app`. `setup/macos/build_installer.sh` makes the installer.

Some things worth knowing:
  - Saved games and settings are stored in `~/Library/Application Support/doom-1-2-recomp`, and the log in
    `~/Library/Logs/DOOM12-recomp.log`. The game data is read from your installation, which is never modified.
  - The game only starts with the Steam for Mac client running and signed in to an account that owns it (bought, or
    borrowed through Family Sharing), and only with the Steam release's `doom.exe` it was built from.
    `DOOM12_STEAM_OFFLINE=1` keeps the game itself offline after that check.
  - Whichever renderer the game uses, it runs on Metal: Direct3D 11 on DXMT, Vulkan on the KosmicKrisp in the app.

## How It Works

DOOM + DOOM II Recomp is built on [Recomp-Framework](https://github.com/NightSightProductions/Recomp-Framework),
NightSightProductions' static recompiler, included as the `framework/` submodule.

  - The framework's translator reads `doom.exe` and the DLLs it loads and translates every function into C that runs
    against the original x86-64 register state, with guest memory at the addresses the game expects. Besides the
    executable, eight DLLs are translated with it (`modules.mk`): SDL2, XAudio2, Coherent Gameface (`cohtml`,
    `RenoirCore`), which draws the game's menus, and V8 with its support libraries, which runs the menus'
    JavaScript.
  - V8 normally compiles JavaScript to x86 code while the game runs, which a static translation can't run. It runs
    here with `--jitless` (`src/v8_flags.c`), interpreting JavaScript with the code already in `v8.dll`. V8's
    builtins are machine code it generated itself, not compiled C++, so `v8_builtins.txt` tells the translator where
    each one is.
  - The framework's runtime is what the translated code runs on: the CPU state, threads and synchronization, and
    native versions of the Windows APIs the game imports, from kernel32 and user32 to XInput, XAudio2 and Steam.
    Direct3D 11 goes to DXMT and Vulkan to KosmicKrisp, both built from source by the framework (`make kosmickrisp`
    builds and stages the driver the app bundles, with the framework's patches).
  - This repository holds what is specific to the game:
    - `src/game.c`: its settings for the runtime (executable, folders, Steam app ID, the opt-in behaviours it needs);
    - `src/v8_flags.c` and `native_v8.txt`: V8 without its JIT;
    - `native.txt` and `patches.txt`: functions and instructions replaced with native code;
    - `Makefile`, `modules.mk` and `scripts/build.sh`: the build;
    - `setup/macos/`: the installer, which carries this source with DXMT and KosmicKrisp prebuilt, and builds the
      game on the player's Mac.

## License

The code in this repository is licensed under the terms of the **MIT License**. You can find the entire license in
the [LICENSE](LICENSE) file.

**DOOM + DOOM II**, its executable, DLLs and data remain the property of their respective owners. The C code the
build generates from them is made on your machine from your copy, and is not covered by this license or distributed
here.
