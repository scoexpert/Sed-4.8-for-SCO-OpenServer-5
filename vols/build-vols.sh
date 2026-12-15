#!/bin/sh
# Build the VOLs distribution for GNU sed 4.8 on SCO OpenServer 5.
#
# Runs ON THE SCO BOX, where CDMT lives. Needs prebuilt/sed-4.8-sco.tar.gz,
# which is gitignored and comes from the releases page.
#
#   MKVOL=/u1/mkvol.sh sh vols/build-vols.sh
#
# Written for the original Bourne shell: backticks, no $(...).

# Root's umask on the build box is 0077, and a non-login shell never reads
# /etc/profile, where SCO sets it to 022. Anything built and tarred here comes
# out unreadable to every user but root unless this is set.
umask 022

VERSION=4.8
CODE=GSED
VENDOR=Scoexpert

MKVOL=${MKVOL:-/u1/mkvol.sh}
OUT=${OUT:-/u1/vols/$CODE}
STAGE=${STAGE:-/u1/stage/sed}

here=`dirname $0`
REPO=`cd $here/.. && pwd`

[ -f "$MKVOL" ] || { echo "build-vols.sh: no mkvol.sh at $MKVOL (set \$MKVOL)" >&2; exit 1; }
TARBALL=$REPO/prebuilt/sed-4.8-sco.tar.gz
[ -f "$TARBALL" ] || { echo "build-vols.sh: $TARBALL missing" >&2; exit 1; }

# The binary is already g-prefixed by the build, so nothing is renamed here:
# gsed never shadows SCO's own /bin/sed.
rm -rf $STAGE $STAGE.export
mkdir -p `dirname $STAGE`
cd `dirname $STAGE` || exit 1
gzip -dc $TARBALL | tar xf - || { echo "build-vols.sh: unpack failed" >&2; exit 1; }
mv install `basename $STAGE`
cd $STAGE || exit 1

# Public: the three commands and their manual pages. Not public: share/info,
# whose dir file is a shared index that would collide with the next package
# to ship one.
find ./bin -type f -print | sort >  $STAGE.export
find ./share/man/man1 -type f -print | sort >> $STAGE.export

/bin/sh $MKVOL \
	-c $CODE \
	-V $VERSION \
	-v $VENDOR \
	-t $STAGE \
	-e $STAGE.export \
	-o $OUT \
	-D sed \
	-d "Scoexpert GNU sed, adds -i and -r"
