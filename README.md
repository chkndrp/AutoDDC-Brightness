# AutoDDC-Brightness
A simple gnome extension to automatically adjust external monitor brightness via `DDC/CI` based on local sunrise and sunset times

## Features
- Multiple monitor support (not tested though!)
- Automatic location, and sunset/sunrise detection using `geoclue` with [sunrise-sunset.org](https://sunrise-sunset.org).
- Sunset/Sunrise toggles, and many configuration options
- Catch up feature - if you turn on your computer late

## Installation
- Visit the [releases page](https://github.com/chkndrp/AutoDDC-Brightness/releases/latest), and follow the instructions there. 
- There is also a [SourceForge mirror](https://sourceforge.net/projects/autoddc-brightness/)

[![GitHub Releases](https://img.shields.io/github/downloads/chkndrp/AutoDDC-Brightness/total?style=flat&logo=github&labelColor=black&color=black)](https://github.com/chkndrp/AutoDDC-Brightness/releases) [![SourceForge Downloads](https://img.shields.io/sourceforge/dt/autoddc-brightness?style=flat&logo=sourceforge&labelColor=black&color=black)](https://sourceforge.net/projects/autoddc-brightness/files)

## Requirements
- Gnome 49+ (earlier versions were not tested)
- `ddcutil` installed, [and configured!](https://lexruee.ch/setting-i2c-permissions-for-non-root-users.html)

## Building
I have included the `build.sh` script to compile the schema and create a ZIP
package at `build/`:

```shell
bash ./build.sh
```
```shell
# usage: build.sh [-h,--help] [-t,--test]
#
# Build the extension package. Use --test to install it and launch a
# GNOME Shell Wayland test session.
```

It also supports testing the extension with `-t`/`--test`, however it counts on
you using `Wayland`, and that `mutter-devkit` is installed
