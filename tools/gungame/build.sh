#!/usr/bin/env bash
# Rebuilds public/games/gungame/Project_GunGame.swf from the original SWF:
#  1. compiles the RTMFP shim (shim/) with FFDec's AS3 compiler,
#  2. injects it and retargets flash.net::NetConnection/NetStream to it.
# Nothing else in the SWF changes. The compiler driver and the patcher are
# the generic ones from tools/tiny-tanks/.
# Also builds public/games/gungame/youtube-offline.swf, the stand-in served
# for YouTube's retired AS3 player (youtube-stub/).
#
# Needs: java + javac, node, and an FFDec (JPEXS) distribution directory that
# contains ffdec.jar and lib/ffdec_lib.jar (the official zip has both).
#
#   FFDEC_HOME=/opt/ffdec tools/gungame/build.sh [original.swf]
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
original="${1:-$root/dumps/gungame/Project_GunGame.original.swf}"
output="$root/public/games/gungame/Project_GunGame.swf"
stub="$root/public/games/gungame/youtube-offline.swf"
: "${FFDEC_HOME:?set FFDEC_HOME to an FFDec distribution directory (with ffdec.jar, lib/)}"

# Java on Windows (Git Bash/MSYS) wants native paths and ';' separators.
native() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else printf '%s' "$1"; fi; }
sep=':'
case "$(uname -s)" in MINGW* | MSYS* | CYGWIN*) sep=';' ;; esac

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

classpath="$(native "$FFDEC_HOME/ffdec.jar")${sep}$(native "$FFDEC_HOME/lib")/*"
javac -cp "$classpath" -d "$(native "$work")" "$(native "$root/tools/tiny-tanks/CompileAbc.java")"
# Any AS3 SWF works as compile context; use the original itself. Order
# matters: a class may only reference classes compiled before it.
java -cp "$classpath${sep}$(native "$work")" CompileAbc "$(native "$original")" "$(native "$work/shim.abc")" \
  "$(native "$here/shim/flashnet/rtmfp/MessageBytes.as")" \
  "$(native "$here/shim/flashnet/rtmfp/NetStream.as")" \
  "$(native "$here/shim/flashnet/rtmfp/NetConnection.as")"
mkdir -p "$(dirname "$output")"
node "$root/tools/tiny-tanks/patch-swf.mjs" "$original" "$work/shim.abc" "$output"
[[ -s "$output" ]] || { echo "patch-swf.mjs did not write $output" >&2; exit 1; }
echo "wrote $output"

java -cp "$classpath${sep}$(native "$work")" CompileAbc "$(native "$original")" "$(native "$work/youtube.abc")" \
  "$(native "$here/youtube-stub/flashnet/youtube/StateChangeEvent.as")" \
  "$(native "$here/youtube-stub/flashnet/youtube/YouTubeOffline.as")"
node "$here/pack-swf.mjs" "$work/youtube.abc" flashnet.youtube.YouTubeOffline "$stub"
