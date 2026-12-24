# /// script
# requires-python = ">=3.12"
# dependencies = [
#     "highspy==1.16.1",
#     "numpy==2.4.1",
# ]
# ///
"""Write small random models with the answers of Python, for the tests of the binding.

Usage: uv run --locked --script scripts/random_models.py <directory> [<how many>]

The file models.json then holds a list of models. Each one has:

- sense: 1 to minimise, -1 to maximise
- variables: kind, lower bound, upper bound and cost of each one. The kinds
  are those of the C interface: 0 continuous, 1 integer, 2 semi-continuous, 3
  semi-integer. A bound that is null is infinite
- rows: lower side, upper side and coefficients of each constraint
- products: first variable, second variable and coefficient, for the goal
- offset: the number in the goal
- status and goal: the answer of HiGHS, called from Python
- tried: for a model with few whole numbers, the best goal among all the
  values they can have, null when none is possible. It is absent otherwise

The numbers are multiples of a tenth, so that some of them are rounded.
"""

import itertools
import json
import random
import sys
from collections import Counter
from pathlib import Path

import highspy
import numpy as np

INFINITY = highspy.kHighsInf
MOST_TRIALS = 300


def number(rng, limit):
    """A whole number most of the time, and some tenths otherwise."""
    if rng.random() < 0.8:
        return rng.randint(-limit, limit)
    return rng.randint(-10 * limit, 10 * limit) / 10


def make_variable(rng, whole):
    kind = rng.choice([1, 1, 1, 3] if whole else [0, 0, 0, 0, 0, 1, 1, 2])
    lower, upper = 0, None
    shape = rng.random()
    if kind >= 2:
        lower = rng.randint(1, 3)
        upper = lower + rng.randint(0, 4)
    elif whole or shape < 0.4:
        lower = rng.randint(-3, 2)
        upper = lower + rng.randint(0, 5)
    elif shape < 0.5:
        lower = None
    elif shape < 0.6:
        lower, upper = None, rng.randint(-2, 5)
    return [kind, lower, upper, number(rng, 9)]


def make_point(rng, variables):
    """Values that the bounds allow, near zero."""
    return [
        rng.randint(max(-9 if lower is None else lower, -9), min(9 if upper is None else upper, 9))
        for _, lower, upper, _ in variables
    ]


def make_row(rng, count, point):
    """A constraint that the point respects, when there is one."""
    coefficients = [number(rng, 5) if rng.random() < 0.7 else 0 for _ in range(count)]
    side = number(rng, 15)
    room = 0
    if point is not None:
        side = sum(round(10 * coefficient) * value for coefficient, value in zip(coefficients, point)) / 10
        room = rng.randint(0, 6)
    shape = rng.random()
    if shape < 0.45:
        sides = [None, side + room]
    elif shape < 0.8:
        sides = [side - room, None]
    elif shape < 0.9:
        sides = [side, side]
    else:
        sides = [side, side + rng.randint(1, 6)]
    return [*sides, coefficients]


def make_products(rng, count):
    """The products of a sum of squares, so that the goal has one lowest value."""
    roots = [[rng.randint(-2, 2) for _ in range(count)] for _ in range(rng.randint(1, count + 1))]
    products = []
    for i in range(count):
        for j in range(i, count):
            total = sum(root[i] * root[j] for root in roots) * (1 if i == j else 2)
            if total:
                products.append([i, j, total])
    return products


def make_model(rng):
    whole = rng.random() < 0.4
    count = rng.randint(1, 5 if whole else 7)
    variables = [make_variable(rng, whole) for _ in range(count)]
    point = make_point(rng, variables) if rng.random() < 0.7 else None
    model = {
        "sense": rng.choice([1, -1]),
        "variables": variables,
        "rows": [make_row(rng, count, point) for _ in range(rng.randint(0, 6))],
        "products": [],
        "offset": rng.choice([0, 0, number(rng, 20)]),
    }
    if all(variable[0] == 0 for variable in model["variables"]) and rng.random() < 0.4:
        sense = model["sense"]
        model["products"] = [[i, j, sense * value] for i, j, value in make_products(rng, count)]
    return model


def solver(model, variables):
    """HiGHS with a model whose variables may have other kinds and bounds."""
    count = len(variables)
    lp = highspy.HighsLp()
    lp.num_col_ = count
    lp.num_row_ = len(model["rows"])
    lp.sense_ = highspy.ObjSense.kMinimize if model["sense"] == 1 else highspy.ObjSense.kMaximize
    lp.offset_ = model["offset"]
    lp.col_cost_ = np.array([variable[3] for variable in variables], dtype=float)
    lp.col_lower_ = np.array([-INFINITY if v[1] is None else v[1] for v in variables], dtype=float)
    lp.col_upper_ = np.array([INFINITY if v[2] is None else v[2] for v in variables], dtype=float)
    lp.row_lower_ = np.array([-INFINITY if r[0] is None else r[0] for r in model["rows"]], dtype=float)
    lp.row_upper_ = np.array([INFINITY if r[1] is None else r[1] for r in model["rows"]], dtype=float)
    starts, indices, values = [0], [], []
    for _, _, coefficients in model["rows"]:
        for index, value in enumerate(coefficients):
            if value:
                indices.append(index)
                values.append(value)
        starts.append(len(indices))
    lp.a_matrix_.format_ = highspy.MatrixFormat.kRowwise
    lp.a_matrix_.start_ = np.array(starts, dtype=np.int32)
    lp.a_matrix_.index_ = np.array(indices, dtype=np.int32)
    lp.a_matrix_.value_ = np.array(values, dtype=float)
    if any(variable[0] for variable in variables):
        lp.integrality_ = [highspy.HighsVarType(variable[0]) for variable in variables]
    highs = highspy.Highs()
    highs.setOptionValue("output_flag", False)
    highs.setOptionValue("threads", 1)
    highs.setOptionValue("mip_rel_gap", 0.0)
    highs.setOptionValue("mip_abs_gap", 0.0)
    highs.setOptionValue("time_limit", 5.0)
    highs.passModel(lp)
    if model["products"]:
        columns = [[] for _ in range(count)]
        for i, j, value in model["products"]:
            columns[i].append((j, value * (2 if i == j else 1)))
        starts, indices, values = [0], [], []
        for column in columns:
            for index, value in column:
                indices.append(index)
                values.append(value)
            starts.append(len(indices))
        highs.passHessian(
            count,
            len(indices),
            int(highspy.HessianFormat.kTriangular),
            np.array(starts, dtype=np.int32),
            np.array(indices, dtype=np.int32),
            np.array(values, dtype=float),
        )
    return highs


def solve(model, variables):
    highs = solver(model, variables)
    highs.run()
    status = highs.modelStatusToString(highs.getModelStatus())
    return status, highs.getObjectiveValue() if status == "Optimal" else None


def branches(variable):
    """The values of a variable that is not continuous, or its two ranges."""
    kind, lower, upper, _ = variable
    if kind == 0:
        return [(lower, upper)]
    if lower is None or upper is None:
        return None
    if kind == 2:
        return [(0, 0), (lower, upper)]
    values = range(lower, upper + 1)
    return [(value, value) for value in (values if kind == 1 else [0, *values])]


def try_all(model):
    """The best goal over all the whole values, or None. Python counts in tenths, so this is exact."""
    choices = [branches(variable) for variable in model["variables"]]
    best = None
    for choice in itertools.product(*choices):
        if all(lower == upper and lower is not None for lower, upper in choice):
            values = [lower for lower, _ in choice]
            goal = check_values(model, values)
        else:
            fixed = [[0, *bounds, variable[3]] for variable, bounds in zip(model["variables"], choice)]
            status, goal = solve(model, fixed)
            if status == "Unbounded":
                raise ValueError("no best goal")
        if goal is not None and (best is None or goal * model["sense"] < best * model["sense"]):
            best = goal
    return best


def check_values(model, values):
    """The goal of whole values, or None when they break a constraint."""
    for lower, upper, coefficients in model["rows"]:
        total = sum(round(10 * coefficient) * value for coefficient, value in zip(coefficients, values))
        if lower is not None and total < round(10 * lower) or upper is not None and total > round(10 * upper):
            return None
    total = sum(round(10 * variable[3]) * value for variable, value in zip(model["variables"], values))
    return (total + round(10 * model["offset"])) / 10


def can_try_all(model):
    if all(variable[0] == 0 for variable in model["variables"]):
        return False
    trials = 1
    for variable in model["variables"]:
        ways = branches(variable)
        if ways is None:
            return False
        trials *= len(ways)
    return trials <= (100000 if all(variable[0] in (1, 3) for variable in model["variables"]) else MOST_TRIALS)


def main():
    directory = Path(sys.argv[1])
    directory.mkdir(parents=True, exist_ok=True)
    wanted = int(sys.argv[2]) if len(sys.argv) > 2 else 5000
    rng = random.Random(20261224)
    models, statuses, tried, differences, slow = [], Counter(), 0, 0, 0
    while len(models) < wanted:
        model = make_model(rng)
        status, goal = solve(model, model["variables"])
        if status == "Time limit reached":
            slow += 1
            continue
        model.update(status=status, goal=goal)
        if can_try_all(model):
            try:
                model["tried"] = try_all(model)
            except ValueError:
                pass
            else:
                tried += 1
                best = model["tried"]
                same = (best is None) == (goal is None) and (best is None or abs(best - goal) <= 1e-6 * max(1, abs(best)))
                if not same:
                    differences += 1
                    print("HiGHS and trying all values differ:", json.dumps(model))
        statuses[status] += 1
        models.append(model)
    (directory / "models.json").write_text(json.dumps(models))
    print(len(models), "models:", dict(statuses))
    print("with all values tried:", tried, "of which HiGHS answers", differences, "differently; left out as slow:", slow)
    print("quadratic:", sum(bool(model["products"]) for model in models))


if __name__ == "__main__":
    main()
