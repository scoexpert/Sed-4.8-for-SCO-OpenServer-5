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
> first.

```sh
# On the SCO box:
/usr/local/bin/curl -LO https://github.com/scoexpert/Sed-4.8-for-SCO-OpenServer-5/releases/download/v1.0.0/sed-4.8-sco.tar.gz
gtar xzf sed-4.8-sco.tar.gz
mv install /usr/local/sed-4.8
export PATH=/usr/local/sed-4.8/bin:$PATH
gsed --version
```

To use `sed` as the default name (alongside SCO's `/bin/sed`), alias in
`~/.profile`:

```sh
alias sed=gsed
```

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
