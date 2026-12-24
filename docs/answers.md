# Answers

`model solve` answers a `HiGHSResult`. Its class says what it is, so two different
things are never taken for each other:

| Class | Meaning |
| --- | --- |
| `HiGHSOptimalSolution` | the best solution |
| `HiGHSFeasibleSolution` | HiGHS was stopped: the best solution so far, with its gap |
| `HiGHSUnfinishedResult` | HiGHS was stopped before it had a solution. It is not known whether there is one |
| `HiGHSInfeasibleResult` | impossible: nothing respects all the constraints |
| `HiGHSUnboundedResult` | without limit: for each solution there is a better one |
| `HiGHSInfeasibleOrUnboundedResult` | one of these two, and HiGHS did not find out which |

For the last one, solve the model again with `model minimize: 0`. When that has a
solution, the goal has no limit.

```smalltalk
model := HiGHSModel new.
x := model variable: 'x' from: 0.
model maximize: x.
model solve
	ifSolution: [ :solution | solution at: x ]
	ifNone: [ :result | result explanation ].
	"'without limit: the goal can be made as good as one likes'"
```

There are also `hasSolution`, `isOptimal`, `isInfeasible`, `isUnbounded`,
`isInfeasibleOrUnbounded` and `wasStopped`. `explanation` says it in words. To ask an
answer without a solution for a value is a `HiGHSAnswerError`, never `nil` or zero.

An answer is not an error. A `HiGHSSolveError` means something else: HiGHS refused the
model, or failed.

## Values

```smalltalk
model := HiGHSModel new.
chairs := model variable: 'chairs' from: 0.
tables := model variable: 'tables' from: 0.
stools := model variable: 'stools' from: 0.
wood := model subjectTo: chairs + (3 * tables) + stools <= 40 named: 'wood'.
hours := model subjectTo: (2 * chairs) + (4 * tables) + (3 * stools) <= 60 named: 'hours'.
model maximize: (20 * chairs) + (50 * tables) + (10 * stools).
solution := model solve.

solution goal.                              "700.0"
solution at: chairs.                        "10.0"
solution valueOf: chairs + tables.          "20.0"
solution activityOf: wood.                  "40.0"
solution slackOf: wood.                     "0.0"
solution nonZeros.
solution asDictionary
```

- `activityOf:` is the value of the left side of a constraint. `slackOf:` is what is
  left until the nearest limit.
- `nonZeros` gives only the variables that are not zero, and is what one wants for
  many yes-or-no variables.
- `seconds`, `iterations`, `nodes` and `log` say what HiGHS did.

A solution stays as it is when the model changes later.

## Shadow prices and reduced costs

```smalltalk
solution shadowPriceOf: wood.               "10.0"
solution reducedCostOf: stools.             "-15.0"
```

The **shadow price** of a constraint is how much the goal changes when the right side
grows by one. Here, one more plank brings 10 more. It is 0 for a constraint that
leaves something over.

The **reduced cost** of a variable is how much the goal changes when the variable is
moved by one away from the bound at which it is. Each stool would cost 15 here, so
none is made. It is 0 for a variable between its bounds.

The sign is the same for `minimize:` and `maximize:`: a positive price means that the
goal grows with the right side.

Both are true for a *small* change only. At a corner, a step up and a step down can have
different prices, and HiGHS answers one between the two. To know the effect of a large
change, make it and solve again.

They do not exist when the model has whole-number or semicontinuous variables:
`hasShadowPrices` answers `false`, and asking is an error. Fix those variables to
their values with `fix:` and make them continuous with `beContinuous` to get the prices
of the rest.

## The gap

With whole numbers, HiGHS finds solutions, and it proves on the other side that none can
be better than some `bound`. The `gap` is the distance between the two, as a part of the
goal: 0.05 means at most five percent from the best.

HiGHS stops when the gap is 0.0001. So its "best" solution can be 0.01 percent
from the best one. To be sure, ask for zero before you solve:

```smalltalk
model options relativeGap: 0.
```

## How exact it is

HiGHS computes with rounded numbers. It lets a constraint be broken by 0.0000001 in a
model without whole numbers and by 0.000001 with them. A whole number can come back as
2.9999999999: `at:` answers 3 then, and `rawAt:` the number that HiGHS gave.

HiGHS checks its own solution at the end. When it breaks a rule by more, HiGHS takes it
back, and a `HiGHSSolveError` says so. This is rare. Smaller numbers in the model help
most: write thousands of euros instead of cents.
