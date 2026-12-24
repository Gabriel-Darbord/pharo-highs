# Files

HiGHS reads and writes two formats that most solvers know:

- **LP** has formulas, and people can read it.
- **MPS** is an old table, column by column. All solvers read it.

```smalltalk
model := HiGHSModel new.
chairs := model integer: 'chairs' from: 0 to: 12.
model subjectTo: 2 * chairs <= 25 named: 'wood'.
model maximize: chairs.

file := FileLocator temp / 'workshop.lp'.
model writeTo: file.
again := HiGHSModel fromFile: file.
again solve at: (again variableNamed: 'chairs').        "12"
```

The end of the file name, `.lp` or `.mps`, chooses the format. The numbers keep 17
digits, so they come back exactly as they were. A file that cannot be read or
written is a `HiGHSFileError`. An existing file is overwritten.

## Names

A name in a file cannot hold spaces, and an LP file has more rules: no signs of formulas, no
digit at the beginning, and none of the words of the format. A name that is not allowed
is changed in the file, and no two become the same. An MPS file has a few forbidden names too, such as
`NAME` and `OBJSENSE`, which begin a part of the file. `one table` becomes a name without the
space. The model in the image keeps its own names.

## What the formats lose

An LP file:

- writes a constraint with two sides, such as `between:and:`, as two constraints
- leaves out a constraint without limits, and a variable that appears nowhere
- can give the variables back in another order.

The answers stay the same. MPS keeps all of this.

Options, solutions and the last solution of the model are not written.

A model that was read from a file and is written for the first time starts afresh at the next
solve. All others keep their last solution.

A compressed file (`.gz`) must be unpacked first.

HiGHS can read a file and have doubts about it, such as a name that appears twice. It says
so in its log:

```smalltalk
job := HiGHSReadingJob on: HiGHSModel new file: file.
job result.             "the model"
job log                 "what HiGHS wrote"
```
