# Limits

## What HiGHS does not solve

- Products of variables in a constraint. The message `subjectTo:` refuses them.
- A quadratic goal that is not convex, or not concave when it is maximized. A
  `HiGHSSolveError` says so when the model is solved.
- A quadratic goal together with whole-number or semicontinuous variables.

## Numbers

- Numbers become 64-bit floats. A fraction such as `1/3` is rounded.
- HiGHS takes a coefficient of 0.000000001 (1e-9) or less in a constraint for zero.
  Coefficients of 1e15 and more are refused.
- A bound of 1e20 or more is infinite.
- The upper bound of a semicontinuous or semiinteger variable is at most 100,000.
- The answers are not exact fractions. [Answers](answers.md#how-exact-it-is) gives the
  tolerances.
- With whole numbers, the best solution is the best one within a gap of 0.01 percent,
  unless you ask for less.

## Time

A model with whole numbers can take seconds or years, and its size does not
say which. Always give a time limit when a person waits.

## What this project does not cover

- The functions of HiGHS for its basis matrix, its rays, and the ranges of costs and right
  sides.
- Several goals in order of importance. Give each one a weight, or solve once for each: make the
  first goal a constraint, then optimise the second.
- Constraints and cuts that your code adds during the search.
- The graphics processor.

## Systems

The library says for which systems it exists, and which of them are tested, in
[Finding the library](library.md). On Windows, the restart of an image, the memory and the
comparisons with other programs are not run. A path of a file with letters outside ASCII may fail there.

The image goes on while HiGHS works. [Runs](runs.md#how-the-image-goes-on) says when it does
not.
