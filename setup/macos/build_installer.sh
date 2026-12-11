#!/bin/bash
#
# Builds the macOS distribution of DOOM + DOOM II Recomp:
#
#   DOOM-1-2-Recomp-macOS.dmg
#     Install DOOM + DOOM II Recomp.app   installer wizard (Installer.swift) carrying
#       source/                          this project's source, including the framework - no game files
#       source/build/dxmt                DXMT (Direct3D 11 on Metal, LGPL 2.1), prebuilt
#       source/build/kosmickrisp         KosmicKrisp (Vulkan on Metal, from Mesa, MIT), prebuilt
#     License.txt
#
# The installer builds the game on the user's Mac from their own copy of DOOM + DOOM II (the Windows release from
# Steam), by running scripts/build.sh. DXMT and KosmicKrisp come prebuilt, each with its licence and the source it
# was built from: building them needs Homebrew tools and an hour of LLVM, which a player shouldn't need. The
# installer's source has DXMT's headers, which the runtime's bridge to it is compiled with.
#
# Requirements: Xcode Command Line Tools (swiftc, git), and this checkout's build/dxmt and build/kosmickrisp
# (`make dxmt kosmickrisp`). The installer's icon is docs/logo.png when the project has one, else the icon of a local
# build of the app (build/*.app, taken from your copy of the game: it stays in the DMG, never in the repository).
# Usage: setup/macos/build_installer.sh [output dir]

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SETUP="${ROOT}/setup/macos"
OUT="${1:-${ROOT}/build-macos-dist}"
STAGE="${OUT}/stage"
MIN_MACOS="26.0"   # the framework's MACOS_MIN for win64

APP_NAME="DOOM + DOOM II Recomp"
INSTALLER="${STAGE}/dmg/Install ${APP_NAME}.app"
SOURCE="${INSTALLER}/Contents/Resources/source"
DMG="${OUT}/DOOM-1-2-Recomp-macOS.dmg"

die() { echo "error: $*" >&2; exit 1; }

git -C "${ROOT}" rev-parse --is-inside-work-tree >/dev/null 2>&1 || die "run this from a git checkout"
for library in dxmt kosmickrisp; do
    [[ -f "${ROOT}/build/${library}/VERSION" ]] || die "build/${library} is missing: run make ${library} first"
done
DXMT_HEADERS="framework/third_party/dxmt/include/native"
[[ -f "${ROOT}/${DXMT_HEADERS}/directx/d3d11.h" ]] || die "${DXMT_HEADERS} is missing: run make dxmt first"
VERSION="$(git -C "${ROOT}" describe --tags --always 2>/dev/null || echo 1.0)"
VERSION="${VERSION#v}"

rm -rf "${STAGE}"
mkdir -p "${INSTALLER}/Contents/MacOS" "${SOURCE}"

# The project's own files: tracked, or new and not ignored (.gitignore keeps out game code and data), here and in the
# framework. The framework's third_party submodules aren't needed, apart from DXMT's headers (below); uninitialized,
# they are listed as bare directories, so only regular files are copied.
source_files() {
    git ls-files --cached --others --exclude-standard | grep -v "^framework$"
    git -C framework ls-files --cached --others --exclude-standard | sed "s#^#framework/#"
}
copy_into_source() {
    local file="$1"
    [[ -f "${file}" ]] || return 0
    mkdir -p "${SOURCE}/$(dirname "${file}")"
    cp -p "${file}" "${SOURCE}/${file}"
}
cd "${ROOT}"
source_files | sort -u | grep -v -E "^(docs|setup)/" | while read -r file; do
    copy_into_source "${file}"
done
find "${DXMT_HEADERS}" -type f | while read -r file; do
    copy_into_source "${file}"
done

# The prebuilt libraries, where the build looks for them: with build/dxmt/VERSION there, make doesn't build DXMT
mkdir -p "${SOURCE}/build"
cp -R "${ROOT}/build/dxmt" "${ROOT}/build/kosmickrisp" "${SOURCE}/build/"

sed -e "s/@VERSION@/${VERSION}/g" -e "s/@MIN_MACOS@/${MIN_MACOS}/g" "${SETUP}/InstallerInfo.plist" > "${INSTALLER}/Contents/Info.plist"
xcrun swiftc -O -swift-version 5 -target "arm64-apple-macos${MIN_MACOS}" "${SETUP}/Installer.swift" -o "${INSTALLER}/Contents/MacOS/installer"
[[ -f "${SETUP}/WelcomeImage.png" ]] && cp "${SETUP}/WelcomeImage.png" "${INSTALLER}/Contents/Resources/"
# The installer's icon: docs/logo.png, else the local app build's icon; without either, the default app icon
ICON_SRC=""
[[ -f "${ROOT}/docs/logo.png" ]] && ICON_SRC="${ROOT}/docs/logo.png"
[[ -z "${ICON_SRC}" ]] && ICON_SRC="$(ls "${ROOT}"/build/*.app/Contents/Resources/*.icns 2>/dev/null | head -1)"
if [[ "${ICON_SRC}" == *.icns ]]; then
    cp "${ICON_SRC}" "${INSTALLER}/Contents/Resources/AppIcon.icns"
elif [[ -n "${ICON_SRC}" ]]; then
    ICONSET="${STAGE}/AppIcon.iconset"
    rm -rf "${ICONSET}" && mkdir -p "${ICONSET}"
    for size in 16 32 128 256; do
        sips -z "${size}" "${size}" "${ICON_SRC}" --out "${ICONSET}/icon_${size}x${size}.png" >/dev/null
        if [[ ${size} -le 128 ]]; then
            sips -z $((size * 2)) $((size * 2)) "${ICON_SRC}" --out "${ICONSET}/icon_${size}x${size}@2x.png" >/dev/null
        fi
    done
    iconutil -c icns "${ICONSET}" -o "${INSTALLER}/Contents/Resources/AppIcon.icns"
fi

# Ad hoc signature: Apple Silicon only runs signed code. Distribution outside this Mac
# needs a Developer ID signature and notarization; set SIGN_ID to use one.
SIGN_ID="${SIGN_ID:--}"
SIGN_OPTS=()
[[ "${SIGN_ID}" != "-" ]] && SIGN_OPTS=(--options runtime --timestamp)
codesign --force --sign "${SIGN_ID}" "${SIGN_OPTS[@]+"${SIGN_OPTS[@]}"}" "${INSTALLER}"

cp "${ROOT}/LICENSE" "${STAGE}/dmg/License.txt"
rm -f "${DMG}"
hdiutil create -volname "${APP_NAME}" -srcfolder "${STAGE}/dmg" -ov -format UDZO "${DMG}" >/dev/null
echo "Created ${DMG}"
