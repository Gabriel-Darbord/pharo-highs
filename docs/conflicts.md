# Impossible models

When `solve` answers a `HiGHSInfeasibleResult`, the rules contradict each other. In a
large model it is hard to see which ones. `conflict` looks for a few that cannot be
true together:

```smalltalk
model := HiGHSModel new.
chairs := model variable: 'chairs' from: 0 to: 10.
model subjectTo: 2 * chairs >= 30 named: 'order'.
model subjectTo: chairs <= 50 named: 'room'.
model solve explanation.        "'impossible: nothing respects all the constraints'"
model conflict parts.           "an Array(order: 2 chairs >= 30 chairs <= 10)"
```

The order needs 15 chairs, and there can be only 10. The room has nothing to do with it.

The set is as small as possible in this sense: when any one of its parts is taken away,
the others agree. So change at least one of them. There can be more than one conflict in
a model: solve it again after the change.

`conflict` answers a `HiGHSDiagnosis`:

| Class | Meaning |
| --- | --- |
| `HiGHSConflict` | these constraints and bounds contradict each other |
| `HiGHSNoConflict` | the rules agree, and the model is possible |
| `HiGHSNoConflictWithoutWholes` | the rules agree as long as fractions are allowed |
| `HiGHSUnfinishedDiagnosis` | HiGHS was stopped before it knew |

```smalltalk
model conflict
	ifConflict: [ :conflict | conflict constraints ]
	ifNone: [ :diagnosis | diagnosis explanation ].
```

## Whole numbers

HiGHS looks for conflicts only while whole-number variables may take fractions. When a
model is impossible *because* they must be whole, such as `2 * x equals: 5`, there is
no small set to show, and the answer is a `HiGHSNoConflictWithoutWholes`.

To find the cause, remove constraints one after the other, or let each constraint be
broken at a price: add a variable from 0 to its left side, and minimize the sum of these
variables. Those that are not zero show where the problem is.

## Time

HiGHS solves many smaller models to find a conflict, so it can take much longer than
`solve`. The time limit in the options holds for it too. `HiGHSConflictJob on: model` works
in the background, as a run does: `start`, `result` and `stop`.
