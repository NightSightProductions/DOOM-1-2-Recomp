// V8 without its JIT. The game's UI (Coherent Gameface: cohtml.WindowsDesktop.dll) runs its pages' JavaScript on V8
// 9.4 (v8.dll), which normally compiles JavaScript to x86 machine code while the game runs. That code wouldn't exist
// when the DLL is translated, so it couldn't run; with --jitless, V8 interprets JavaScript with the code already in
// v8.dll, which is translated with the game (modules.mk).
//
// cohtml sets V8's flags itself (`v8::V8::SetFlagsFromString(flags, length)`, with "--noexpose_wasm"); this replaces
// that function (native_v8.txt) to set --jitless first. V8's own version is two calls, made here in the same order:
//   FlagList::SetFlagsFromString(flags, length); FlagList::EnforceFlagImplications();
#include "rt.h"
#include <string.h>

// Where v8.dll's exports are once it's translated at 0x160c00000 (modules.mk's --rebase)
static const uint64_t V8_FLAGLIST_SET_FLAGS_FROM_STRING = 0x160c29490;   // FlagList::SetFlagsFromString
static const uint64_t V8_FLAGLIST_ENFORCE_IMPLICATIONS = 0x160c3bb40;    // FlagList::EnforceFlagImplications

static void set_v8_flags(CPU *c, uint64_t flags, uint64_t length) {
    uint64_t arguments[2] = { flags, length };
    guest_call(c, V8_FLAGLIST_SET_FLAGS_FROM_STRING, 2, arguments);
}

// v8::V8::SetFlagsFromString(const char *flags, size_t length)
void N_v8_set_flags_from_string(CPU *c) {
    static const char jitless[] = "--jitless";
    uint64_t flags = A0;
    uint64_t length = A1;
    set_v8_flags(c, G(jitless), strlen(jitless));
    set_v8_flags(c, flags, length);
    guest_call(c, V8_FLAGLIST_ENFORCE_IMPLICATIONS, 0, NULL);
}
