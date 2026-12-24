# Models

A `HiGHSModel` holds variables, constraints and a goal. It is an object of the
image: it needs no native library until it is solved.

## Variables

| Message | The variable takes |
| --- | --- |
| `variable: 'x'` | any value, also a negative one |
| `variable: 'x' from: 0` | this value or a larger one |
| `variable: 'x' from: 0 to: 10` | a value between the two, both included |
| `integer:`, `integer:from:`, `integer:from:to:` | the same, but whole values only |
| `binary: 'x'` | 1 or 0: yes or no |
| `semicontinuous: 'x' from: 20 to: 100` | 0, or a value between the two |
| `semiinteger: 'x' from: 10 to: 50` | 0, or a whole value between the two |

Each message goes to the model and answers a new `HiGHSVariable`. Two variables of a
model cannot have the same name. `variableNamed:` finds one again.

The two last kinds need an upper bound, which HiGHS limits to 100,000.

Many variables at once need no names:

```smalltalk
model := HiGHSModel new.
x := model variables: 1000 from: 0 to: 10.
open := model binaries: 20.
counts := model integers: 3 from: 0 to: #( 5 10 15 ).
```

Each message answers an array. A bound is one number for all, or a collection with one
for each. A variable without a name gets one when it is asked for, such as `x12`.

## Sums

A variable is an expression, and so is all that is made of it with `+`, `-`, `*` and
`/` and numbers:

```smalltalk
cost := (3 * x first) + (x second / 2) - 7.
```

An expression never changes: each message answers a new one. Two messages make
long sums, and are faster than a loop with `+`:

```smalltalk
all := HiGHSExpression sum: x.
weighted := HiGHSExpression sumOf: x times: (1 to: 1000).
```

Pharo reads from left to right, so `2 * a + 3 * b` means `(2 * a + 3) * b`. Put
each product between parentheses.

## Constraints

Compare two expressions, or an expression and a number, and give the relation to
the model:

```smalltalk
model subjectTo: x first + x second <= 8.
model subjectTo: x third >= (2 * x first).
model subjectTo: (all equals: 100).
model subjectTo: (weighted between: 10 and: 20000) named: 'weight'.
```

`subjectTo:` answers a `HiGHSConstraint`. An equality is written `equals:`, because `=`
must keep its usual meaning. `<` and `>` are refused: a solver cannot tell them from
`<=` and `>=`.

## The goal

```smalltalk
model minimize: cost.
model maximize: all - (5 * (HiGHSExpression sum: open)).
```

The last goal replaces the one before. A model without a goal is allowed: any solution
that respects the constraints is then a best one.

A goal can hold products of two variables, when all variables are continuous:

```smalltalk
model := HiGHSModel new.
a := model variable: 'a' from: 0.
b := model variable: 'b' from: 0.
model subjectTo: a + b >= 4.
model minimize: a squared + (a * b) + (2 * b squared).
model solve goal
```

HiGHS solves it only when the goal is *convex*, as a sum of squares is: it has one
valley. When it is maximized, it must be concave: one hill. Otherwise a
`HiGHSSolveError` says so when the model is solved.

## Large models

Formulas are the clearest way. For a large model, a matrix is faster to write: one row
for each constraint and one column for each variable. Only the coefficients that are
not zero are kept.

```smalltalk
model := HiGHSModel new.
x := model variables: 100000 from: 0 to: 10.
matrix := HiGHSMatrix columns: 100000.
matrix addRowWith: #( 1 700 99999 ) values: #( 1 -1 5 ).
matrix addRowWith: #( 2 3 ) values: #( 1 1 ).
rows := model subjectTo: (matrix * x between: #( 0 1 ) and: #( 20 8 )).
```

The answer is an array with a constraint for each row. `<=`, `>=` and `equals:` work
too, with one number or a collection. `HiGHSMatrix rows:` takes whole rows, zeros
included, for a small matrix.

## Changes

A model can change after it was solved. HiGHS follows the changes and starts from the
last solution, which most often is much faster than a new start.

```smalltalk
model := HiGHSModel new.
chairs := model variable: 'chairs' from: 0 to: 12.
tables := model variable: 'tables' from: 0.
wood := model subjectTo: chairs + (3 * tables) <= 40 named: 'wood'.
model maximize: (20 * chairs) + (50 * tables).
model solve.

chairs upper: 10.                   "a bound"
tables cost: 70.                    "a coefficient of the goal"
wood rightSide: 45.                 "the right side"
wood at: tables put: 4.             "a coefficient of a constraint"
lamps := model variable: 'lamps' from: 0 to: 5.
wood at: lamps put: 2.              "a new variable in an old constraint"
lamps cost: 45.
chairs beWhole.                     "another kind"
model solve.
model remove: lamps.
model solve goal
```

- `lower:upper:` changes both sides at once, and `fix:` gives a variable one value.
- `removeVariables:` and `removeConstraints:` are faster than one `remove:` after the
  other. A removed variable leaves the constraints and the goal too.
- With whole numbers, HiGHS starts from the last whole numbers when they can still
  be completed. `startFrom:` gives others, from any solution or point of this model.
- `startAfresh` forgets the last solution.

A model cannot change while HiGHS works on it: a `HiGHSModelBusyError` says so.

## See the model

`model formulas` answers the model as text. The inspector shows it, with a table of the
variables and one of the constraints. The end of a very long model is left out.
