#!/bin/sh
# Build GNU sed 4.8 natively on SCO OpenServer 5.0.7.
#
# Output: ./install/bin/gsed — g-prefixed to coexist with SCO's stock /bin/sed.

set -e

# Root's umask on the build box is 0077, and a non-login shell never reads
# /etc/profile, where SCO sets it to 022. Anything built and tarred here comes
# out unreadable to every user but root unless this is set.
umask 022

SCRIPT_DIR=`cd \`dirname "$0"\` && pwd`
VERSION=4.8
TARBALL=sed-${VERSION}.tar.gz
SRCDIR=sed-${VERSION}

CC="${GCC:-${CC:-gcc}}"
export CC
PATH=/usr/gnu/bin:/usr/ccs/bin:/usr/bin:/bin
export PATH

if [ ! -f "$TARBALL" ]; then
    if which wget >/dev/null 2>&1; then
        wget --no-check-certificate "https://ftp.gnu.org/gnu/sed/${TARBALL}"
    elif which curl >/dev/null 2>&1; then
        curl -kLO "https://ftp.gnu.org/gnu/sed/${TARBALL}"
    else
        echo "ERROR: drop $TARBALL next to this script" >&2; exit 1
    fi
fi

if [ ! -d "$SRCDIR" ]; then
    /usr/bin/gunzip -c "$TARBALL" | /usr/bin/tar xf -
fi

cd "$SRCDIR"

if [ ! -f .sco_patched ]; then
    echo "Applying SCO compatibility patch..."
    /usr/bin/patch -p1 < "$SCRIPT_DIR/patches/sed-${VERSION}-sco.patch"
    touch .sco_patched
fi

SHELL_BIN=`which bash 2>/dev/null`
if [ -z "$SHELL_BIN" ]; then
    echo "ERROR: bash required as configure shell." >&2; exit 1
fi

echo "Configuring..."
FORCE_UNSAFE_CONFIGURE=1 CONFIG_SHELL=$SHELL_BIN $SHELL_BIN configure \
    --prefix="$SCRIPT_DIR/install" \
    --program-prefix=g \
    --disable-nls \
    CC="$CC" \
    CFLAGS="-O2 -std=gnu99"

# The patch modifies lib/unistd.in.h; force regen of lib/unistd.h.
rm -f lib/unistd.h

echo "Compiling..."
gmake

echo "Installing to $SCRIPT_DIR/install/..."
gmake install

echo "Stripping..."
find "$SCRIPT_DIR/install" -type f -perm -u+x -exec strip {} \; 2>/dev/null || true

ls -l "$SCRIPT_DIR/install/bin/"
echo
echo "Test it:"
echo "  $SCRIPT_DIR/install/bin/gsed --version"
echo "  echo 'hello world' | $SCRIPT_DIR/install/bin/gsed 's/world/SCO/'"
echo "  echo abc123 | $SCRIPT_DIR/install/bin/gsed -E 's/([a-z]+)([0-9]+)/[\\1] [\\2]/'"
echo
echo "To package: gtar czf sed-${VERSION}-sco.tar.gz install"
