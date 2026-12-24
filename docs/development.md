# Development

## Packages

| Package | Contents |
| --- | --- |
| `HiGHS` | the models, the answers, the runs and the native library |
| `HiGHS-Inspector` | what the inspector shows |
| `HiGHS-Examples` | the four examples |
| `HiGHS-Tests` | the tests, and the checks that run in an image of their own |

The groups of the baseline are `Core`, `Inspector`, `Examples`, `Tests`, `default` (all but the
tests) and `all`.

```smalltalk
Metacello new
	baseline: 'HiGHS';
	repository: 'github://Gabriel-Darbord/pharo-highs:main/src';
	load: 'all'.
```

The tests need the library. When the environment variable `HIGHS_DOWNLOAD` is set, the first
test downloads it. The examples in the class comments are tests too.

## Comparison with other programs

Two scripts write files with known answers. They need [uv](https://docs.astral.sh/uv/) or
Python 3.11.

```sh
python3 -I scripts/instances.py references
uv run --locked --script scripts/random_models.py references
HIGHS_REFERENCES=$PWD/references <vm> <image> test HiGHS-Tests
```

`HiGHSReferenceTest` reads them, and is skipped without this variable. It checks:

- **The 109 `.mps` and `.lp` files of the checks of HiGHS 1.16.1**, against the command
  `highs` of the same version with the same options, and against the goals that HiGHS
  writes in its `check/CMakeLists.txt`. The command refuses two of these files,
  `comment.mps` and `qcqp.lp`, and takes back its own solution of `3015.mps`. The library does
  the same.
- **20 easy models of [MIPLIB 2017](https://miplib.zib.de)**, against the best goal that the
  site gives.
- **5,000 random models**, written with formulas and again with a matrix: possible,
  impossible and without limit, with all kinds of variables and with quadratic goals. They are
  compared with `highspy` 1.16.1, the package of HiGHS for Python. When a model has few
  whole numbers, Python also tries all their values, without the search of HiGHS. Each
  solution is put into the constraints with exact fractions: none may be broken by more
  than 0.000001.

`HiGHSShadowPriceTest` moves each right side and each bound a little to both sides, solves
again, and compares the change of the goal with the price.

## Checks in an image of their own

```sh
scripts/check_restart.sh <vm> <image>
<vm> <image> eval "HiGHSMemoryCheck run: 10000"
<vm> <image> eval "HiGHSMemoryCheck runWithoutLog: 10000"
<vm> <image> eval "HiGHSSpeedCheck run"
uv run --locked --script scripts/speed.py
```

- The first one saves an image while HiGHS works, starts it again, and leaves it.
- `HiGHSMemoryCheck` makes, solves and drops models, half of them with an error, and looks at
  the memory of the process.
- `HiGHSSpeedCheck` writes and solves a model with 100,000 variables in two ways.
  `speed.py` does the same with `highspy`.

## Continuous integration

`ci.yml` runs all of the above on Linux, on Pharo 13 and 14. The job `All jobs passed` is the
one to require. `optional.yml` runs the same on Pharo 15, the development version. It also
loads the project on macOS and Windows, downloads the library there, and runs the tests without
the comparisons. A failure there blocks nothing.

## A new version of HiGHS

`HiGHSDownloader` holds the version and the checksum. Before they change, compare the header
`highs/interfaces/highs_c_api.h` and the structure `HighsCallbackDataOut` of both versions with
`HiGHSFunctions` and `HiGHSRun`: a moved field gives wrong numbers, not an error. Change the
versions in the scripts too, and run all of the above.
