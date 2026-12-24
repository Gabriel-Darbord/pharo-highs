# Finding the library

HiGHS is a native library, written in C++. This project works with one version of it,
**1.16.1**, and with no other: it knows the exact order of the arguments and fields of
this version.

## Download

```smalltalk
HiGHSDownloader new download.
```

It downloads the package [Highs.Native](https://www.nuget.org/packages/Highs.Native/1.16.1),
which the authors of HiGHS publish on nuget.org, and compares its SHA-256 with the one in
the source of this project. Then it unpacks the library for your system into the directory
`pharo-local/highs` beside the image. Nothing is downloaded unless you ask.

The releases of HiGHS on GitHub cannot be used: they hold only a static library, which Pharo
cannot load.

| System | Processor | Tested |
| --- | --- | --- |
| Linux, with glibc 2.29 or later | x64 | the whole test suite, on GitHub Actions |
| Linux, with glibc 2.29 or later | arm64 | no |
| macOS | arm64 | the whole test suite |
| macOS | x64 | no |
| Windows | x64 | the download and a first solution, on GitHub Actions |
| Windows | arm64 | no |

A Linux with musl, such as Alpine, needs a library of its own.

## A library that you have

The library is looked for in this order:

1. the path given with `HiGHSLibrary path: '/path/to/libhighs.so'`, a file or a directory
2. the environment variable `HIGHS_LIBRARY`, also a file or a directory
3. where `HiGHSDownloader` puts it
4. the usual directories of the system, such as those of Homebrew on macOS

A path that is given and does not work is an error: the search does not go on.

To install without the network, download the package on another computer, and then:

```smalltalk
HiGHSDownloader new install: '/path/to/highs.native.1.16.1.nupkg' asFileReference.
```

## Errors

Each one says what to do.

| Error | Meaning |
| --- | --- |
| `HiGHSLibraryNotFoundError` | there is no library in these places |
| `HiGHSWrongVersionError` | it is another version of HiGHS. Both versions are named |
| `HiGHSWrongTargetError` | it was built for another system or processor |
| `HiGHSLibraryError` | it cannot be loaded, or the archive is not the right one |

All are kinds of `HiGHSLibraryError`, and all errors of this project are kinds of
`HiGHSError`.

## One library for each image

An image cannot give back a library that it loaded. To use another one, save the image, start
it again, and give the path before anything is solved. Do not load a second copy of HiGHS
into the same image by other means: the two would share their global data, and the image can
crash.
