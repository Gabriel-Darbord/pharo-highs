# Runs

## Options

```smalltalk
model := HiGHSModel new.
model options
	timeLimit: 30 seconds;
	relativeGap: 0.01;
	threads: 4.
```

- `timeLimit:` stops after this time, with the best solution so far. HiGHS looks
  at the clock between its steps, so it can take a little longer.
- `relativeGap:` stops when the solution is proven to be this close to the best: 0.01
  is one percent. It often saves most of the time.
- `threads:` is explained [below](#threads).
- `randomSeed:` gives another way to the solution.
- `withoutLog` is explained [below](#memory).
- `at:put:` sets [any option of HiGHS](https://ergo-code.github.io/HiGHS/stable/options/definitions/)
  by its name, such as `at: 'presolve' put: 'off'`.

HiGHS checks the names and the values when the model is solved. A `HiGHSOptionError` says
which one is wrong.

## In the background

`model solve` makes only its own process of Pharo wait. The others go on: windows can
be used, and web servers answer. But the process of the windows waits when you
evaluate `solve` there. To keep it free, start a run:

```smalltalk
model := HiGHSModel new.
x := model integer: 'x' from: 0 to: 10.
model maximize: x.
run := model solveInBackground.
run isFinished.
run result goal.        "10.0"
```

`result` waits for the end, and answers what `solve` would answer. When something went
wrong, the error is signalled there.

`stop` ends the run early, from any process. The result is then the best
solution so far, a `HiGHSFeasibleSolution`, or a `HiGHSUnfinishedResult` when there was
none.

## News on the way

Give the blocks before the start:

```smalltalk
model startAfresh.
run := model newRun.
run
	onImprovement: [ :solution | Transcript crShow: solution goal; show: ' gap '; show: solution gap ];
	onProgress: [ :progress | Transcript crShow: progress seconds; show: ' s, gap '; show: progress gap ];
	onLog: [ :text | Transcript show: text ];
	start.
run result
```

- `onImprovement:` gets each better solution, with its values, while the search with
  whole numbers goes on. `run best` answers the last one at any moment.
- `onProgress:` gets the time, the goal, the bound and the gap. HiGHS calls often: when
  the block is slow, it gets only the newest news.
- `onLog:` gets the text that HiGHS writes.

The blocks run one after the other in a process of their own. They do not slow HiGHS down,
but `result` waits for the last one. A block can solve another model. When as many models as
allowed are being solved, it waits until HiGHS is done with one of them. To change a window from a block, use `defer:`. An
error in a block stops the run, and `result` signals it.

A small model is often solved before there is any news.

## Threads

HiGHS uses **one thread** for each model, and at most **two models** are solved at the
same time. Others wait for their turn. So by default HiGHS does not take the whole
computer.

- `model options threads: 4` allows more threads for a model. HiGHS uses them only for
  some large models, and four threads are rarely four times faster.
- `HiGHSWorkerPool maximum: 4` allows more models at a time.

## How the image goes on

HiGHS runs in a native thread beside that of the virtual machine. It calls the image back
for its log, its news, and to ask whether it must stop. The virtual machine hands these
calls over to the thread of the image, which answers them quickly, and HiGHS waits
meanwhile. So no code of the image ever runs in a thread of the solver.

The image is not free in two moments: while it copies a large model to HiGHS, and while
it copies the values back.

A primitive or a call that blocks the whole image, such as a long call to another native
library, makes HiGHS wait too as soon as it calls back.

## When the image is saved

- *Save and go on*: the runs go on.
- *Quit*, with or without a save: all runs are stopped first. This takes at most ten seconds.
- `Smalltalk exit: 0` and `Smalltalk exitSuccess` end the process at once, and tell no one.
  So does the command `eval --save` in Pharo 14 and 15. If HiGHS works at that moment, the process
  can crash while it ends. In a script, wait for the `result` of each run, or send
  `HiGHSWorkerPool stopAll` first.
- *Start the saved image again*: a run that went on during the save is lost, because its
  thread is gone. Its `result` signals a `HiGHSSolveError` that says to solve the
  model again.
- Models and solutions are kept. A model makes its native copy again when it is solved.

## Memory

A model that was solved has a copy in native memory. It is freed when the garbage
collector takes the model, also after an error. `model release` frees it at once. The model
can still be used, and makes a new copy when it is solved again.

The virtual machines of Pharo 13, 14 and 15 lose 80 bytes each time HiGHS calls the image.
HiGHS does it for each piece of its log, about twenty times for a small model.
That is one or two megabytes for a thousand models. An image that solves hundreds of
thousands of models should turn the log off:

```smalltalk
model options withoutLog.
```

The `log` of the results is then empty, and an error cannot say why HiGHS refused a model.
