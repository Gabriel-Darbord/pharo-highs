# A first model

This page is for someone who never wrote a linear program. It needs no
mathematics beyond sums.

## Three questions

A model answers three questions about a problem:

1. **What can I choose?** Each choice becomes a *variable*: a number that the
   solver finds. How many chairs to make, how many litres to buy, whether a lorry
   leaves (1) or not (0).
2. **What must be respected?** Each rule becomes a *constraint*: a sum of
   variables, each multiplied by a fixed number, that stays below, above or at some
   number.
3. **What is better?** The *goal* is one such sum, to make as small or as large as
   possible.

The word *linear* means that everything is such a sum. `3 * tables` is allowed.
`chairs * tables` is not.

## A workshop

A workshop makes chairs and tables. A chair needs 1 plank and 2 hours, and brings
20 euros. A table needs 3 planks and 4 hours, and brings 50 euros. There are 40
planks and 60 hours. What should the workshop make?

*What can I choose?* The number of chairs and of tables. They are whole numbers, and
not below zero:

```smalltalk
model := HiGHSModel new.
chairs := model integer: 'chairs' from: 0.
tables := model integer: 'tables' from: 0.
```

*What must be respected?* The planks and the hours. The names are optional, but
messages and the inspector are easier to read with them:

```smalltalk
model subjectTo: chairs + (3 * tables) <= 40 named: 'planks'.
model subjectTo: (2 * chairs) + (4 * tables) <= 60 named: 'hours'.
```

Mind the parentheses. Pharo reads from left to right, so `2 * chairs + 4 * tables`
means `(2 * chairs + 4) * tables`. The library refuses this product in a
constraint, and says so.

*What is better?* More money:

```smalltalk
model maximize: (20 * chairs) + (50 * tables).
```

Now solve it:

```smalltalk
solution := model solve.
solution goal.                      "700.0"
solution at: chairs.                "10"
solution at: tables.                "10"
```

No other plan brings more than 700 euros. This is not a guess: HiGHS proves it.

Inspect `model` to see what you wrote as formulas, and `solution` to see the values
and what is left of each resource.

## What is one more plank worth?

Allow half chairs for a moment, with variables that need not be whole. Then each
constraint has a *shadow price*: how much the goal changes when its right side
grows by one.

```smalltalk
model := HiGHSModel new.
chairs := model variable: 'chairs' from: 0.
tables := model variable: 'tables' from: 0.
planks := model subjectTo: chairs + (3 * tables) <= 40 named: 'planks'.
hours := model subjectTo: (2 * chairs) + (4 * tables) <= 60 named: 'hours'.
model maximize: (20 * chairs) + (50 * tables).
solution := model solve.
solution shadowPriceOf: planks.     "10.0"
solution shadowPriceOf: hours.      "5.0"
```

One more plank brings 10 euros, and one more hour 5. So a plank at 8 euros is a good
buy, as long as the change is small. Try it:

```smalltalk
planks rightSide: 41.
model solve goal.                   "710.0"
```

## How to say a rule

Many rules do not look like sums at first. These are the usual ways to write them.

| Rule | Formula |
| --- | --- |
| at most, at least | `x <= 10`, `x >= 3` |
| exactly | `x + y equals: 10` |
| between two numbers | `x + y between: 3 and: 10` |
| yes or no | `open := model binary: 'open'` |
| at most one of these | `a + b + c <= 1` |
| if a then b | `a <= b` |
| a or b, or both | `a + b >= 1` |
| nothing is made when it is closed | `made <= (500 * open)` |
| zero, or between 20 and 100 | `model semicontinuous: 'speed' from: 20 to: 100` |
| the larger of two sums, as small as possible | `most >= first. most >= second. model minimize: most` |
| the difference between two sums, as small as possible | `more - less equals: first - second`, both from 0, and minimize `more + less` |

Here `a`, `b`, `c` and `open` are yes-or-no variables: they are 1 or 0. In
`made <= (500 * open)`, take the smallest number that is always enough instead of
500. A very large one makes the model slow, and the answer less exact.

`x < 10` is refused: a solver cannot tell "less than 10" from "at most 10". For a
whole number, write `x <= 9`.

## Whole numbers have a price

Without whole numbers, HiGHS solves models with very many variables quickly. With
them it must try cases, and a small model can need hours. So:

- Use a whole number only where a fraction makes no sense. For 12,000 screws,
  round the answer.
- Give a time limit, and accept a solution that is proven to be close to the best.
  [Runs](runs.md) says how.

## When it goes wrong

- *Impossible*: your rules contradict each other. [Impossible
  models](conflicts.md) finds which ones.
- *Without limit*: a rule is missing, most often a bound. If a workshop can earn
  without end, you forgot the planks.
- *A strange plan that is right*: the solver respects what you wrote and nothing
  else. When it leaves all the work to one person, a rule about fairness is missing.

Next, read [Models](models.md) for all that can be written, or
[Examples](examples.md) for larger problems.
