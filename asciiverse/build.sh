#!/bin/sh
# Builds edigotia into out/ with upstream's Makefile. The compiler, flags and
# curses library come from the environment, so one script serves every
# target (see .github/workflows/release.yml):
#
#   asciiverse/build.sh                                         # Debian, Ubuntu
#   LIBS=-lncursesw LDFLAGS="-static -s" asciiverse/build.sh    # Alpine, static
#   CXXFLAGS="-O2 -arch arm64" LDFLAGS="-arch arm64" asciiverse/build.sh  # macOS
#
# Windows (MSYS2, CXX set): against PDCurses in the console
# (asciiverse/win-pdcurses.sh), linked statically, with asciiverse/win/
# standing in for upstream's missing catacurse.h; out/edigotia.exe.
#
# Only the game is built; upstream's interface editor (cussed) and its test
# program are not part of the catalog title.
set -eu
cd "$(dirname "$0")/.."
CXX="${CXX:-c++}"
CXXFLAGS="${CXXFLAGS:--O2}"
LDFLAGS="${LDFLAGS:-}"
LIBS="${LIBS:--lncurses}"
exe=
if [ -n "${MSYSTEM:-}" ]; then
  sh asciiverse/win-pdcurses.sh
  pdc=$(cygpath -m "$PWD/build/pdcurses")
  CXX="$CXX -DPDC_WIDE -DPDC_FORCE_UTF8 -I$pdc -I$(cygpath -m "$PWD/asciiverse/win")"
  LIBS="$pdc/pdcurses.a"
  LDFLAGS="-static -s $LDFLAGS"
  exe=.exe
fi
rm -rf obj edigotia edigotia.exe
mkdir -p out
make -j"${JOBS:-2}" edigotia \
  CXX="$CXX" WARNINGS= DEBUG= OTHERS="$CXXFLAGS" LDFLAGS="$LDFLAGS $LIBS"
mv "edigotia$exe" "out/edigotia$exe"
echo "built edigotia$exe"
