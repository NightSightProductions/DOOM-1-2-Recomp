// DOOM 1 + 2 on Recomp-Framework's win64 target: the game's settings (see framework/win64/runtime/game.h). Every name
// the runtime needs for this game comes from here.
#include "game.h"

const RtGame rt_game = {
    .name = "DOOM 1 + 2",
    .exe = "doom.exe",                         // the Windows executable in the game folder
    .win_dir = "C:\\Games\\DOOM12",     // where the game believes it is installed (no trailing backslash)
    .data_name = "doom-1-2-recomp",                  // ~/Library/Application Support/doom-1-2-recomp: other drives, saves, settings
    .log_name = "DOOM12-recomp",        // ~/Library/Logs/DOOM12-recomp.log
    .env_prefix = "DOOM12",           // DOOM12_GAME_DIR, DOOM12_STEAM_OFFLINE, DOOM12_CLOUD ...
    .steam_folder = "Ultimate Doom",       // steamapps/common/Ultimate Doom, for finding the game
    .steam_app_id = 2280,         // the game's Steam app ID (0: no Steam)
    // The translated code only fits the build it was made from, so any other doom.exe is refused. The game also only
    // starts with Steam running and signed in to an account that owns it (bought, or borrowed through Family Sharing).
    .exe_sha256 = "152d40b2956c41ac00996554785e72df3d61ab5d323dd7b8162c7999026b30f4",
    .steam_require_ownership = 1,
    .relaunch_prefix = "doom",        // the game starting an exe named doom* relaunches the app
    .computer_name = "MAC",
    .vk_keep_attachment_contents = 1,   // Gameface redraws only what changed: the rest must stay in its targets
    .restyle_on_resize = 1,   // SDL2's exclusive fullscreen drops the title bar without SWP_FRAMECHANGED
    .win32_cursors = 1,   // SDL2 hides the cursor in relative mouse mode (gameplay) with SetCursor(NULL)
    .virtual_cursor = 1,   // relative mode clips the cursor to one pixel: detach it rather than warp it back
    .exit_thread_signals_handle = 1,   // quitting joins the UI thread, which ends with _endthreadex
};
