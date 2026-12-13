#!/bin/bash
# bazomba data preparation: build the BO1 folder from YOUR OWN Steam install.
#
# Raw Steam files do NOT work on the phone as they are. This script:
#   1. builds the preparation tools in tools/ffconv/
#      (convert: .ff -> .kbz, kbzdump: .kbz validator,
#       iwi_to_astc: BC -> ASTC texture transcoder)
#   2. converts the Campaign + Zombies zones in tools/zones-sp.txt
#      into BO1/kbz/ and validates every .kbz with kbzdump
#      (the 26 en_mp_* entries are multiplayer-only and are skipped;
#       120 listed zones - 26 multiplayer = 94 .kbz)
#   3. transcodes the textures in main/*.iwd from BC to ASTC
#      (the iPhone GPU cannot use the PC BC textures)
#   4. assembles the final BO1 folder and prints a file-count check
#
# Nothing here downloads game data. Everything is built from the Steam
# installation folder you point it at.
#
# Usage:
#   ./prepare.sh "/path/to/Steam/steamapps/common/Call of Duty Black Ops" [output BO1 folder]
#
# Windows: run this from an msys2 UCRT64 shell. One-time setup:
#   pacman -S mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-zlib \
#             mingw-w64-ucrt-x86_64-cmake mingw-w64-ucrt-x86_64-ninja \
#             mingw-w64-ucrt-x86_64-python git
# Linux: you need g++, zlib headers, cmake, python3 and git.
#
# The ASTC encoder (ARM astc-encoder, Apache-2.0) is cloned and built
# into tools/astc-encoder/ on first run if it is not already there.

set -u
cd "$(dirname "$0")"
ROOT="$PWD"

STEAM="${1:-}"
OUT="${2:-$ROOT/BO1}"
LANG_DIR="${3:-English}"

if [ -z "$STEAM" ]; then
  echo "usage: ./prepare.sh \"/path/to/Call of Duty Black Ops\" [output BO1 folder]"
  exit 2
fi
for need in "localization.txt" "main" "zone/Common" "zone/$LANG_DIR"; do
  if [ ! -e "$STEAM/$need" ]; then
    echo "ERROR: $STEAM/$need not found."
    echo "Point the script at your Steam installation folder"
    echo "(Steam -> right-click the game -> Manage -> Browse local files)."
    exit 1
  fi
done

case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) EXE=".exe" ;;
  *) EXE="" ;;
esac
BIN="$ROOT/tools/bin"
mkdir -p "$BIN" "$OUT/kbz" "$OUT/main" "$OUT/zone"

# ---- 1. build the tools -------------------------------------------------
ASTC="$ROOT/tools/astc-encoder"
if ! ls "$ASTC"/build/Source/libastcenc*-static.a >/dev/null 2>&1; then
  if [ ! -d "$ASTC" ]; then
    echo "=== cloning ARM astc-encoder (Apache-2.0) ==="
    git clone --depth 1 https://github.com/ARM-software/astc-encoder "$ASTC" || exit 1
  fi
  echo "=== building astc-encoder ==="
  GEN=""
  command -v ninja >/dev/null 2>&1 && GEN="-G Ninja"
  cmake -S "$ASTC" -B "$ASTC/build" $GEN \
        -DCMAKE_BUILD_TYPE=Release -DASTCENC_ISA_NATIVE=ON || exit 1
  cmake --build "$ASTC/build" -j 4 || exit 1
fi
ASTC_LIBS=$(ls "$ASTC"/build/Source/libastcenc*.a 2>/dev/null)
if [ -z "$ASTC_LIBS" ]; then
  echo "ERROR: astc-encoder library not found under $ASTC/build/Source"
  exit 1
fi

echo "=== building preparation tools ==="
FF="$ROOT/tools/ffconv"
g++ -O2 -std=c++17 -I"$ASTC/Source" \
  "$FF/convert.cpp" "$FF/bc_to_astc.cpp" "$FF/ios_bc_decode.cpp" \
  $ASTC_LIBS -o "$BIN/convert$EXE" -lz -lpthread || exit 1
g++ -O2 -std=c++17 -I"$ASTC/Source" \
  "$FF/iwi_to_astc.cpp" "$FF/bc_to_astc.cpp" "$FF/ios_bc_decode.cpp" \
  $ASTC_LIBS -o "$BIN/iwi_to_astc$EXE" -lpthread || exit 1
g++ -O2 -std=c++17 "$FF/kbzdump.cpp" -o "$BIN/kbzdump$EXE" || exit 1
echo "built convert, iwi_to_astc, kbzdump"

# ---- 2. convert zones .ff -> .kbz ---------------------------------------
echo "=== converting zones to .kbz ==="
ok=0; missing=0; failed=0; skipped_mp=0
missing_list=""
while read -r z || [ -n "$z" ]; do
  [ -z "$z" ] && continue
  name=$(basename "$z")
  case "$name" in
    en_mp_*) skipped_mp=$((skipped_mp + 1)); continue ;;
  esac
  ff="$STEAM/zone/$z.ff"
  kbz="$OUT/kbz/$name.kbz"
  if [ ! -f "$ff" ]; then
    echo "MISSING $z.ff (DLC you do not own?) - continuing"
    missing=$((missing + 1)); missing_list="$missing_list $name"
    continue
  fi
  if [ -f "$kbz" ] && "$BIN/kbzdump$EXE" "$kbz" >/dev/null 2>&1; then
    echo "OK   $name (already converted)"
    ok=$((ok + 1)); continue
  fi
  if "$BIN/convert$EXE" "$ff" "$kbz" >"$BIN/convert-last.log" 2>&1 \
     && "$BIN/kbzdump$EXE" "$kbz" >"$BIN/kbzdump-last.log" 2>&1; then
    echo "OK   $name"
    ok=$((ok + 1))
  else
    echo "FAIL $name - see tools/bin/convert-last.log"
    rm -f "$kbz"
    failed=$((failed + 1))
  fi
done < "$ROOT/tools/zones-sp.txt"
echo "kbz: ok=$ok missing=$missing failed=$failed multiplayer-skipped=$skipped_mp"
[ -n "$missing_list" ] && echo "missing zones:$missing_list"

# ---- 3. transcode textures main/*.iwd BC -> ASTC -------------------------
echo "=== transcoding textures in main/*.iwd to ASTC (this takes a while) ==="
PY=python3
command -v python3 >/dev/null 2>&1 || PY=python
"$PY" "$ROOT/tools/batch_iwi_astc.py" "$STEAM/main" "$OUT/main" \
  "$BIN/iwi_to_astc$EXE" || exit 1
if [ -f "$STEAM/main/fileSysCheck.cfg" ]; then
  cp "$STEAM/main/fileSysCheck.cfg" "$OUT/main/"
else
  echo "WARNING: main/fileSysCheck.cfg not found in your Steam install"
fi

# ---- 4. assemble the rest and check counts -------------------------------
cp "$STEAM/localization.txt" "$OUT/"
rm -rf "$OUT/zone/Common" "$OUT/zone/$LANG_DIR"
cp -r "$STEAM/zone/Common" "$OUT/zone/Common"
cp -r "$STEAM/zone/$LANG_DIR" "$OUT/zone/$LANG_DIR"

count() { find "$1" -maxdepth 1 -name "$2" 2>/dev/null | wc -l | tr -d ' '; }
echo
echo "=== final check: $OUT ==="
echo "localization.txt : $([ -f "$OUT/localization.txt" ] && echo yes || echo MISSING)"
echo "main/*.iwd       : $(count "$OUT/main" '*.iwd')  (expect 57 with all DLC)"
echo "main/fileSysCheck.cfg : $([ -f "$OUT/main/fileSysCheck.cfg" ] && echo yes || echo MISSING)"
echo "zone/Common/*.ff : $(count "$OUT/zone/Common" '*.ff')"
echo "zone/$LANG_DIR/*.ff : $(count "$OUT/zone/$LANG_DIR" '*.ff')"
echo "kbz/*.kbz        : $(count "$OUT/kbz" '*.kbz')  (expect 94 with all DLC;"
echo "                   fewer is normal if you do not own every DLC)"
echo
if [ "$failed" -gt 0 ]; then
  echo "Some zones FAILED to convert. Do not copy this folder to the phone yet;"
  echo "check tools/bin/convert-last.log and report it with that log."
  exit 1
fi
echo "Done. Copy the whole BO1 folder to On My iPhone/BO1/BO1"
echo "(or into the app's Documents in LiveContainer), then launch the app"
echo "and let the first-launch building finish."
