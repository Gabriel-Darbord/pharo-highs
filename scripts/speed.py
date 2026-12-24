# /// script
# requires-python = ">=3.11"
# dependencies = ["highspy==1.16.1", "numpy==2.4.1"]
# ///
"""Measures how long Python takes to write and solve the model of HiGHSSpeedCheck.

    uv run --locked --script scripts/speed.py

It is a model with 100 depots, 1000 customers and 100,000 variables: how much
each depot sends to each customer. It is written in two ways, like in Pharo:
with formulas, and with whole columns and a matrix. HiGHS uses one thread, as
in Pharo.
"""

import time

import highspy
import numpy

DEPOTS = 100
CUSTOMERS = 1000
CAPACITY = CUSTOMERS * 6 // DEPOTS


def cost(depot, customer):
    """Counted from 1. HiGHSSpeedCheck has the same formula."""
    return (depot * 37 + customer * 91 + depot * customer % 101) % 100 + 1


def need(customer):
    return customer % 9 + 1


def new_model():
    model = highspy.Highs()
    model.setOptionValue("output_flag", False)
    model.setOptionValue("threads", 1)
    return model


def with_formulas():
    model = new_model()
    sent = [
        [
            model.addVariable(lb=0, name=f"from_{depot}_to_{customer}")
            for customer in range(1, CUSTOMERS + 1)
        ]
        for depot in range(1, DEPOTS + 1)
    ]
    for row in sent:
        model.addConstr(model.qsum(row) <= CAPACITY)
    for customer in range(1, CUSTOMERS + 1):
        model.addConstr(model.qsum(row[customer - 1] for row in sent) == need(customer))
    goal = model.qsum(
        cost(depot, customer) * sent[depot - 1][customer - 1]
        for depot in range(1, DEPOTS + 1)
        for customer in range(1, CUSTOMERS + 1)
    )
    model.setObjective(goal, highspy.ObjSense.kMinimize)
    return model


def with_matrix():
    model = new_model()
    count = DEPOTS * CUSTOMERS
    infinity = highspy.kHighsInf
    depots, customers = numpy.divmod(numpy.arange(count), CUSTOMERS)
    needs = numpy.arange(1, CUSTOMERS + 1) % 9 + 1

    lp = highspy.HighsLp()
    lp.num_col_ = count
    lp.num_row_ = DEPOTS + CUSTOMERS
    lp.col_cost_ = cost(depots + 1, customers + 1).astype(float)
    lp.col_lower_ = numpy.zeros(count)
    lp.col_upper_ = numpy.full(count, infinity)
    lp.row_lower_ = numpy.concatenate([numpy.full(DEPOTS, -infinity), needs])
    lp.row_upper_ = numpy.concatenate([numpy.full(DEPOTS, float(CAPACITY)), needs])
    lp.a_matrix_.format_ = highspy.MatrixFormat.kColwise
    lp.a_matrix_.start_ = numpy.arange(0, 2 * count + 1, 2)
    lp.a_matrix_.index_ = numpy.column_stack([depots, DEPOTS + customers]).ravel()
    lp.a_matrix_.value_ = numpy.ones(2 * count)
    model.passModel(lp)
    return model


def measure(name, build):
    start = time.perf_counter()
    model = build()
    built = time.perf_counter()
    model.run()
    values = model.getSolution().col_value
    solved = time.perf_counter()
    assert len(values) == DEPOTS * CUSTOMERS
    print(
        f"{name}: {(built - start) * 1000:.0f} ms to write, "
        f"{(solved - built) * 1000:.0f} ms to solve, "
        f"goal {model.getInfo().objective_function_value}"
    )


measure("formulas", with_formulas)
measure("matrix", with_matrix)
