# Examples

The package `HiGHS-Examples` solves four real problems, small enough to read. Each class
holds the facts in the words of the problem, builds a model in `buildModel`, and gives
the answer back in the same words. Inspect `HiGHSDietExample example model` to read the
formulas.

The numbers are invented, except those of the cutting stock.

## A diet: `HiGHSDietExample`

Which food gives a person all that is needed, at the lowest price? One continuous variable
for each food, one constraint for each need.

```smalltalk
diet := HiGHSDietExample example.
diet menu.                          "from each food to its grams"
diet cost.
diet priceOfOneMore: 'energy'.      "what one more unit of energy costs"
```

*Learn from it:* a linear model and its shadow prices.

## A rota of shifts: `HiGHSRotaExample`

Who works when, so that each shift has enough people, nobody works in the morning after a
night, and few wishes for a free day are refused?

```smalltalk
rota := HiGHSRotaExample example.
rota asText.
rota refusedWishes.
```

*Learn from it:* one yes-or-no variable for each worker, day and shift; rules that forbid two
things together; and two goals in one, where the first counts more.

## Cutting stock: `HiGHSCuttingStockExample`

How to cut wide rolls of paper into the widths that customers ordered, with as few rolls as
possible? There are too many ways to cut a roll to write them all.

```smalltalk
cutting := HiGHSCuttingStockExample example.
cutting plan.
cutting numberOfRolls.              "73"
cutting bound.                      "73"
```

*Learn from it:* column generation. The model begins with a few ways, its shadow prices say
what a new one must be worth, and a second model finds it. The model changes and is solved
again many times, each time from the last solution. The bound proves that 73 is the
best.

## A choice of deliveries: `HiGHSDeliveriesExample`

Which orders to deliver, with which vans? A van that leaves costs money, it carries only so
much, and some orders need a cold one.

```smalltalk
deliveries := HiGHSDeliveriesExample example.
deliveries plan.
deliveries refusedOrders.
deliveries profit.                  "340"
```

*Learn from it:* a fixed cost. "The load is at most the capacity multiplied by whether the van
leaves" ties two kinds of decisions together.
