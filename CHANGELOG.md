# Changelog

## Unreleased

- Find HiGHS 1.16.1 at a given path, in an environment variable or in the usual directories.
  `HiGHSDownloader` downloads it when asked, and checks it. Another version is refused with an
  error that names both.
- Write a model with formulas: continuous, whole-number, yes-or-no, semicontinuous and
  semiinteger variables, constraints with names, and a linear or convex quadratic goal. Write a
  large one with a matrix.
- Answer a different object for the best solution, the best one so far, an impossible model, a
  goal without limit, and a run that ended without an answer. Read values, slacks, shadow prices
  and reduced costs by variable and constraint.
- Change a solved model, and solve it again from the last solution.
- Solve in the background while the image goes on: a time limit, a stop, progress, and each
  better solution as it is found. By default HiGHS uses one thread, and solves two models at a time.
- Read and write MPS and LP files.
- Find a small set of constraints and bounds that contradict each other.
- Show models, solutions and conflicts in the inspector.
- Add four examples: a diet, a rota of shifts, a cutting stock and a choice of deliveries.
