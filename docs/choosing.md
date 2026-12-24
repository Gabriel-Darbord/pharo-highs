# Is it the right tool?

## It is, when

- the choices are numbers, or yes-or-no decisions
- each rule, and the goal, is a sum of the choices multiplied by fixed numbers
- you want the best answer, and a proof that it is the best one

Typical problems are rotas, transport, production, cutting, blending, the choice of
projects, and flows in networks. The number of choices can be large.

## It is not, when

| Your problem | Use instead |
| --- | --- |
| Find the minimum of a function, such as the error of a curve on some points. There are no rules, and the function is not a sum. | `PMSimplexOptimizer` or another optimizer of [PolyMath](https://github.com/PolyMathOrg/PolyMath) |
| Decide whether logical formulas can be true together, with "and", "or", "not", integers, bits or arrays. Prove something about a program. | [pharo-z3](https://github.com/guillep/pharo-z3) |
| Solve equations, without anything to optimise. | PolyMath |
| The rules hold products or powers of the choices, sines, or conditions computed by a program. | a non-linear solver, or a search written for the problem |
| The best answer is not needed, and a simple rule is good enough. | a few lines of Pharo |

**PolyMath's simplex is another simplex.** The name of `PMSimplexOptimizer` misleads.
It looks for the minimum of any function by moving a simplex, a triangle in two
dimensions, step by step (the method of Nelder and Mead). It takes no constraints
and does not prove that its answer is the best. The simplex method of HiGHS solves
linear programs. For the minimum of a function that you can only compute,
`PMSimplexOptimizer` is the right choice, and HiGHS cannot do it.

**Z3 can optimise too.** It is the better one when most rules are logical: many
cases, "exactly when", numbers that must differ from each other, or exact fractions
instead of rounded numbers. HiGHS is the better one when most rules are sums with
many variables and there is something to minimise.

## Between the two

Some problems need a trick to become sums: a choice between two rules, a fixed cost, the
larger of two values. [A first model](first-model.md#how-to-say-a-rule) lists the
usual ones. When you need many of them, look at Z3 again.
