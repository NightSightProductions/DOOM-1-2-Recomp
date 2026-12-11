# Written by `recomp modules`: the game's DLLs that are translated with it (framework/win64/win64.mk,
# MODULES). Change the list with that command; it writes this file again.
MODULES = sdl2 xaudio2_9redist cohtml.windowsdesktop renoircore.windowsdesktop v8 v8_libplatform v8_libbase v8_zlib
sdl2_FILE = SDL2.dll
sdl2_OPTS = --rebase 160000000
xaudio2_9redist_FILE = xaudio2_9redist.dll
xaudio2_9redist_OPTS = --rebase 160200000
cohtml.windowsdesktop_FILE = cohtml.WindowsDesktop.dll
cohtml.windowsdesktop_OPTS = --rebase 160300000
renoircore.windowsdesktop_FILE = RenoirCore.WindowsDesktop.dll
renoircore.windowsdesktop_OPTS = --rebase 160a00000
v8_FILE = v8.dll
v8_OPTS = --rebase 160c00000
v8_libplatform_FILE = v8_libplatform.dll
v8_libplatform_OPTS = --rebase 162300000
v8_libbase_FILE = v8_libbase.dll
v8_libbase_OPTS = --rebase 162400000
v8_zlib_FILE = v8_zlib.dll
v8_zlib_OPTS = --rebase 162500000
