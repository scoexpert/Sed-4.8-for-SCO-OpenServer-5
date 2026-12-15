# GNU sed 4.8 for SCO OpenServer 5

A working build of [GNU sed 4.8](https://www.gnu.org/software/sed/)
(January 2020) for **SCO OpenServer 5.0.7**. Installed as `gsed` so it
doesn't shadow SCO's stock `/bin/sed`.

```
$ gsed --version
sed (GNU sed) 4.8

$ echo "hello world" | gsed 's/world/SCO/'
hello SCO

$ gsed -i 's/old/new/g' config.txt           # in-place edit
$ gsed -E 's/([a-z]+)([0-9]+)/\2-\1/' words  # extended regex with captures
$ gsed -i.bak 's/old/new/' file              # in-place + .bak backup
$ gsed -n '5,10p' largefile.txt              # print only lines 5-10
```

## Why?

SCO's `/bin/sed` is the original SVR4 sed — no `-i` (in-place edit),
no `-E`/`-r` (extended regex), no `-z` (NUL-separated), nothing the
modern Unix scripting world takes for granted. Every shell script
written in the last 20 years that uses `sed -i` or `sed -E` breaks
on SCO. This is the obvious gap-filler next to grep/findutils/gawk.

## Install

> **Fresh SCO box?** Install [curl with TLS](https://github.com/scoexpert/curl-7.88.1-for-SCO-OpenServer-5)
> and [GNU tar](https://github.com/scoexpert/Tar-1.34-for-SCO-OpenServer-5) first.
> OpenServer's own `tar` cannot read a gzipped archive in one step.

### As a native package

`sed-4.8-vols.tar.gz` on the
[releases page](https://github.com/scoexpert/Sed-4.8-for-SCO-OpenServer-5/releases)
is a **VOLs distribution**, the format OpenServer's own `custom`(ADM) and
Software Manager install.

Unpack it and copy the `VOL.000.*` files to the box, into any directory, then:

```sh
/etc/custom -i -z /tmp/sed-vols -p Scoexpert:GSED
gsed --version
```

It installs to `/opt/K/Scoexpert/GSED/4.8/` and exports `gsed` to
`/usr/local/bin`, which is on the stock `PATH`, with its manual page. The info
manual is installed under the component root but not exported, and is read
with `info -f /opt/K/Scoexpert/GSED/4.8/share/info/sed.info`.

Because it is registered software, you also get:

```sh
/etc/custom -p Scoexpert:GSED -l          # every file it owns
/etc/custom -p Scoexpert:GSED -v strict   # verify mode, owner, size, checksum
/etc/custom -p Scoexpert:GSED -r          # remove it, symlink included
```

`custom` lives at `/etc/custom` and is not on the default `PATH` in a
non-login shell, so use the full path in scripts.

### By hand

```sh
# On the SCO box:
/usr/local/bin/curl -LO https://github.com/scoexpert/Sed-4.8-for-SCO-OpenServer-5/releases/download/v1.1.0/sed-4.8-sco.tar.gz
gtar xzf sed-4.8-sco.tar.gz
mv install /usr/local/sed-4.8
PATH=/usr/local/sed-4.8/bin:$PATH
export PATH
gsed --version
```

`PATH` is set in two statements because OpenServer's `/bin/sh` is the original
Bourne shell, whose `export` takes names only: `export PATH=...` fails there
with `is not an identifier`. Both statements work in every shell.

To reach it as `sed` (alongside SCO's `/bin/sed`), alias it in `~/.profile`:

```sh
alias sed=gsed
```

That needs `ksh` or `bash`. The Bourne shell has no `alias` at all, and it is
root's login shell on a stock box, so there either change the shell or call
`gsed` by name.

## Building from source

```sh
cd sed-sco
./build.sh
```

Or with a non-default GCC:

```sh
GCC=/path/to/gcc-3.4 ./build.sh
```

### What the patches do

`patches/sed-4.8-sco.patch` is a 22-line diff with two hunks in gnulib:

1. **`lib/unistd.in.h`** — skip gnulib's `gethostname` redeclaration.
   Gnulib uses POSIX-2001 `size_t len`; SCO has the older SVR4
   `int len`. Just defer to SCO's native declaration.
2. **`lib/getprogname.c`** — replace the `#error` for unrecognised OSes
   with a `return "?"` fallback.

Same patches as our other gnulib-based builds (tar, coreutils, grep,
findutils). Sed doesn't use `gethostname()` itself; the unistd.in.h
patch is just so the compile gets past the gnulib redeclaration.

## Repository layout

```
patches/
  sed-4.8-sco.patch            22 lines, 2 hunks
build.sh                       Native-build script (run on SCO)
LICENSE                        MIT (covers patch + build script)
README.md                      This file
```

The prebuilt 140 KB tarball ships via the
**[Releases](../../releases)** page.

## License

GNU sed is © Free Software Foundation, distributed under
[GPLv3+](https://www.gnu.org/licenses/gpl-3.0.html). The prebuilt
binary is unmodified upstream sed 4.8 with the patches in this repo
applied. The patches and build script are released under MIT.

## See also

- [curl-7.88.1 for SCO](https://github.com/scoexpert/curl-7.88.1-for-SCO-OpenServer-5)
  — the natural first install on a fresh SCO box.
- [GNU coreutils 8.32 for SCO](https://github.com/scoexpert/Coreutils-8.32-for-SCO-OpenServer-5),
  [GNU grep 3.7 for SCO](https://github.com/scoexpert/Grep-3.7-for-SCO-OpenServer-5),
  [GNU findutils 4.8 for SCO](https://github.com/scoexpert/Findutils-4.8.0-for-SCO-OpenServer-5),
  [GNU gawk 5.1.1 for SCO](https://github.com/scoexpert/Gawk-5.1.1-for-SCO-OpenServer-5)
  — the rest of the GNU text-processing toolkit.
- [More SCO OpenServer 5 binaries](https://scoexpert.com/guides/sco-openserver-5-binaries/)
  — the hub.
