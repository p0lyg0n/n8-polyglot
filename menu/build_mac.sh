#!/bin/sh
# macOS/Linux build of the menu. ORIG_CORES=1 builds the variant that starts
# the original firmware's cores (no $5000 signature test).
set -e
cd "$(dirname "$0")"
mkdir -p build
python3 tools/mk_font.py >/dev/null && python3 tools/mk_splash.py font.chr
# FONT.BIN and src/texts.inc come from the language files (lang/*.txt) and
# the fonts; the generator is kept locally - the repository has texts.inc
# and FONT.BIN is in the release.
[ -f tools/mk_fontbin.py ] && python3 tools/mk_fontbin.py build/FONT.BIN src/texts.inc
DEF=""
[ "$ORIG_CORES" = "1" ] && DEF="-D ORIG_CORES"
[ "$PERSONAL" = "1" ] && DEF="$DEF -D PERSONAL"
[ "$FDSPROBE" = "1" ] && DEF="$DEF -D FDSPROBE"
ca65 -g $DEF -o build/main.o src/main.s
ld65 -C os.cfg -o build/OS.BIN -m build/OS.map -Ln build/OS.lbl build/main.o
echo "OK: build/OS.BIN $DEF"
