# HiGHS for Pharo

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-highs/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-highs/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Find the best decision that respects all the rules, from Pharo.

Which shifts, routes, cuts or investments cost the least? Such a question can
often be written as a *linear program*: some numbers to choose, rules that they
must respect, and a sum to make as small or as large as possible.
[HiGHS](https://highs.dev) is a fast and free solver for these programs. With
this project you write one with Pharo objects, HiGHS solves it inside the
image, and the inspector explains the answer.

## Install

Load the project in Pharo 13, 14 or 15:

```smalltalk
Metacello new
	baseline: 'HiGHS';
	repository: 'github://Gabriel-Darbord/pharo-highs:main/src';
	load.
```

The solver itself is not in this repository. This downloads it, checks it, and
puts it in the directory `pharo-local` of your image. You need no compiler:

```smalltalk
HiGHSDownloader new download.
```

[Finding the library](docs/library.md) says which systems work, and how to use a
library that you already have.

## Example

A workshop makes chairs and tables. It has 40 planks and 60 hours. How many of
each bring the most money?

```smalltalk
| model chairs tables solution |
model := HiGHSModel new.
chairs := model integer: 'chairs' from: 0.
tables := model integer: 'tables' from: 0.
model subjectTo: chairs + (3 * tables) <= 40 named: 'planks'.
model subjectTo: (2 * chairs) + (4 * tables) <= 60 named: 'hours'.
model maximize: (20 * chairs) + (50 * tables).

solution := model solve.
solution goal.        "700.0"
solution at: chairs.  "10"
solution at: tables.  "10"
```

Inspect the model to read it as formulas, and the solution to see each value.

You never wrote such a model? Begin with [A first model](docs/first-model.md).
Four problems are solved in the package `HiGHS-Examples`: a diet, a rota of
shifts, the cutting of rolls, and a choice of deliveries. For instance, inspect
`HiGHSRotaExample example`. [Examples](docs/examples.md) explains them.

## What it does

- Continuous, whole-number, yes-or-no and semicontinuous variables, and convex
  quadratic goals.
- Models written as formulas, or as whole matrices when they are large.
- Answers that say what they are: the best solution, the best one so far,
  impossible, or without limit. With reduced costs and shadow prices.
- Changes to a solved model, which is then solved again from the last solution.
- Runs in the background, with a time limit, a stop, and news on the way. The
  image goes on while HiGHS works.
- MPS and LP files.
- The rules that contradict each other in an impossible model, by name.

## What it does not do

- The rules must be sums. A product of two variables is allowed only in the goal,
  only when the goal is convex, and only without whole numbers.
- It is not the right tool for every search. [Is it the right tool?](docs/choosing.md)
  names better ones, such as `PMSimplexOptimizer` of PolyMath for the minimum of
  any function, and pharo-z3 for logical formulas.
- It works with one version of HiGHS, 1.16.1, and refuses the others.

[Limits](docs/limits.md) gives the details.

## Documentation

- [A first model](docs/first-model.md): for someone who never wrote one, with the
  usual ways to say a rule.
- [Is it the right tool?](docs/choosing.md)
- [Models](docs/models.md): variables, sums, constraints, goals, matrices, and
  changes.
- [Answers](docs/answers.md): each kind of answer, prices, and exactness.
- [Runs](docs/runs.md): options, the background, stopping, threads, and what
  happens when the image is saved.
- [Impossible models](docs/conflicts.md): which rules contradict each other.
- [Files](docs/files.md): MPS and LP.
- [Examples](docs/examples.md): the four problems.
- [Finding the library](docs/library.md): the download, the systems and the
  errors.
- [Limits](docs/limits.md)
- [Development](docs/development.md): the packages, the tests, and how the answers
  are compared with those of other programs.
- [Changelog](CHANGELOG.md)

## Licence

This project has the [MIT](LICENSE) licence, and so has
[HiGHS](https://github.com/ERGO-Code/HiGHS/blob/v1.16.1/LICENSE.txt). The orders of
the cutting example come from the article
[Cutting stock problem](https://en.wikipedia.org/wiki/Cutting_stock_problem) of
Wikipedia.
