"
I test runs with a model that HiGHS does not finish.

Instance variables:
- misses: the expressions whose sum is the goal
"
Class {
	#name : 'HiGHSRunTest',
	#superclass : 'HiGHSTestCase',
	#instVars : [
		'misses'
	],
	#category : 'HiGHS-Tests-Solving',
	#package : 'HiGHS-Tests',
	#tag : 'Solving'
}

{ #category : 'asserting' }
HiGHSRunTest >> assertRespectsTheConstraints: aSolution [

	aSolution constraints do: [ :each |
			| sum |
			sum := each valueWith: [ :variable | aSolution at: variable ].
			self assert: (sum between: each lower - 1e-4 and: each upper + 1e-4) ]
]

{ #category : 'running' }
HiGHSRunTest >> setUp [

	super setUp.
	misses := self makeHard: model
]

{ #category : 'running' }
HiGHSRunTest >> tearDown [

	HiGHSWorkerPool
		stopAll;
		maximum: 2.
	super tearDown
]

{ #category : 'tests' }
HiGHSRunTest >> testBlockCanStopTheRun [

	| run |
	run := model newRun.
	run onImprovement: [ :each | run stop ].
	self assert: run solve ending isStop
]

{ #category : 'tests' }
HiGHSRunTest >> testBlockCannotWaitForItsRun [

	| run |
	run := model newRun.
	run onImprovement: [ :each | run result ].
	self should: [ run solve ] raise: HiGHSModelBusyError saying: 'A block of a run cannot wait for the end of the run'
]

{ #category : 'tests' }
HiGHSRunTest >> testBlockSolvesWhenThePoolIsFull [
	"The run must give its place back before it waits for its blocks: otherwise the block waits for the place, and the run for the block."

	| goals run |
	HiGHSWorkerPool maximum: 1.
	goals := OrderedCollection new.
	model options timeLimit: 0.5.
	run := model newRun.
	run onImprovement: [ :each |
			| other |
			other := HiGHSModel new.
			other maximize: (other variable: 'x' from: 0 to: 3).
			goals add: other solve goal ].
	run start.
	self waitFor: [ run isFinished ].
	self assert: run result hasSolution.
	self assert: goals asSet asArray equals: #( 3.0 )
]

{ #category : 'tests' }
HiGHSRunTest >> testBusyModelCannotChange [

	| x |
	x := model variables first.
	model solveInBackground.
	{
		[ x upper: 0 ].
		[ x cost: 1 ].
		[ model variable: 'y' ].
		[ model subjectTo: x <= 0 ].
		[ model constraints first rightSide: 1 ].
		[ model maximize: x ].
		[ model remove: x ].
		[ model release ].
		[ model solve ] } do: [ :each | self should: each raise: HiGHSModelBusyError saying: 'HiGHS works on this model' ]
]

{ #category : 'tests' }
HiGHSRunTest >> testErrorInABlockStopsTheRun [

	| run |
	run := model newRun.
	run onImprovement: [ :each | self error: 'mine' ].
	self should: [ run solve ] raise: HiGHSSolveError saying: 'mine'.
	self assert: run isFinished.
	self deny: model isBusy
]

{ #category : 'tests' }
HiGHSRunTest >> testImprovements [

	| improvements run goals |
	improvements := OrderedCollection new.
	run := model newRun.
	run onImprovement: [ :each | improvements add: each ].
	run start.
	self waitFor: [ improvements size > 2 ].
	run stop.
	run wait.
	goals := improvements collect: [ :each | each goal ].
	self assert: goals asArray equals: (goals sorted: [ :one :other | one >= other ]) asArray.
	self assert: run best identicalTo: improvements last.
	improvements do: [ :each |
			self assert: ((each valueOf: model goal) - each goal) abs < 1e-4.
			self assert: each bound <= each goal ]
]

{ #category : 'tests' }
HiGHSRunTest >> testImprovementsOfAMaximum [
	"The goal must have the sign that the user knows."

	| run |
	model maximize: (HiGHSExpression sum: misses) negated.
	run := model solveInBackground.
	self waitFor: [ run hasImprovement ].
	run stop.
	self assert: run result goal < 0.
	self assert: run best goal < 0.
	self assert: run best bound >= run best goal.
	self assert: run result bound >= run result goal
]

{ #category : 'tests' }
HiGHSRunTest >> testLogOnTheWay [

	| lines run |
	lines := OrderedCollection new.
	run := model newRun.
	run onLog: [ :each | lines add: each ].
	run start.
	self waitFor: [ lines size > 10 ].
	run stop.
	run wait.
	self assert: (String empty join: lines) equals: run log.
	self assert: (run log includesSubstring: 'Solving MIP model')
]

{ #category : 'tests' }
HiGHSRunTest >> testManyWaitForOneRun [

	| run results |
	run := model solveInBackground.
	results := OrderedCollection new.
	5 timesRepeat: [ [ results add: run result ] fork ].
	self waitFor: [ run hasImprovement ].
	run stop.
	self waitFor: [ results size = 5 ].
	self assert: results asIdentitySet size equals: 1
]

{ #category : 'tests' }
HiGHSRunTest >> testMoreThreadsThenOne [
	"HiGHS keeps its threads, and refuses to run with another number of them."

	model options
		timeLimit: 0.2;
		threads: 3.
	self assert: model solve hasSolution.
	model options threads: 1.
	self assert: model solve hasSolution.
	model options threads: 0.
	self assert: model solve hasSolution
]

{ #category : 'tests' }
HiGHSRunTest >> testOthersWait [

	| run other x second |
	HiGHSWorkerPool maximum: 1.
	run := model solveInBackground.
	self waitFor: [ run hasImprovement ].
	other := HiGHSModel new.
	x := other variable: 'x' from: 0 to: 3.
	other maximize: x.
	second := other solveInBackground.
	self assert: second isWaiting.
	run stop.
	self assert: second result goal equals: 3
]

{ #category : 'tests' }
HiGHSRunTest >> testProgress [

	| seen run |
	seen := OrderedCollection new.
	run := model newRun.
	run onProgress: [ :each | seen add: each ].
	run start.
	self waitFor: [ seen size > 3 ].
	run stop.
	self assert: run result hasSolution.
	self assert: seen last seconds > 0.
	self assert: seen last bound <= seen last goal
]

{ #category : 'tests' }
HiGHSRunTest >> testRunIsForOnce [

	| run |
	model options timeLimit: 0.1.
	run := model solveInBackground.
	self should: [ run start ] raise: HiGHSModelBusyError saying: 'already started'.
	self assert: run result identicalTo: run result
]

{ #category : 'tests' }
HiGHSRunTest >> testStopAllWaitsForTheBlocks [

	| ended run |
	ended := false.
	run := model newRun.
	run onImprovement: [ :each |
			ended := false.
			(Delay forMilliseconds: 50) wait.
			ended := true ].
	run start.
	self waitFor: [ run hasImprovement ].
	HiGHSWorkerPool stopAll.
	self assert: run isFinished.
	self assert: ended
]

{ #category : 'tests' }
HiGHSRunTest >> testStopBeforeItsTurn [

	| other run |
	HiGHSWorkerPool maximum: 1.
	model solveInBackground.
	other := HiGHSModel new.
	run := other solveInBackground.
	run stop.
	self assert: run isFinished.
	self deny: other isBusy.
	self assert: run result class equals: HiGHSUnfinishedResult.
	self assert: run result ending isStop
]

{ #category : 'tests' }
HiGHSRunTest >> testStopFromAnotherProcess [

	| run solution |
	run := model solveInBackground.
	self waitFor: [ run hasImprovement ].
	self assert: model isBusy.
	run stop.
	solution := run result.
	self assert: run isFinished.
	self deny: model isBusy.
	self assert: solution class equals: HiGHSFeasibleSolution.
	self assert: solution ending isStop.
	self assert: solution goal <= run best goal.
	self assertRespectsTheConstraints: solution
]

{ #category : 'tests' }
HiGHSRunTest >> testTerminatedProcessStopsTheRun [

	| process |
	process := [ model solve ] forkAt: Processor activePriority + 1.
	self waitFor: [ model isBusy ].
	process terminate.
	self waitFor: [ model isBusy not ]
]

{ #category : 'tests' }
HiGHSRunTest >> testTheImageGoesOn [

	| run count |
	run := model solveInBackground.
	self waitFor: [ run hasImprovement ].
	count := 0.
	50 timesRepeat: [
			(Delay forMilliseconds: 2) wait.
			count := count + 1 ].
	self deny: run isFinished.
	self assert: count equals: 50
]

{ #category : 'tests' }
HiGHSRunTest >> testTimeLimit [

	| solution |
	model options timeLimit: 0.5.
	solution := model solve.
	self assert: solution class equals: HiGHSFeasibleSolution.
	self assert: solution ending isTimeLimit.
	self assert: solution wasStopped.
	self deny: solution isOptimal.
	self assert: solution gap > 0.
	self assert: solution bound < solution goal.
	self assertRespectsTheConstraints: solution
]

{ #category : 'tests' }
HiGHSRunTest >> testTimeLimitBeforeASolution [

	| result |
	model options timeLimit: 0.
	model startAfresh.
	result := model solve.
	result hasSolution ifTrue: [ ^ self ].
	self assert: result class equals: HiGHSUnfinishedResult.
	self assert: result ending isTimeLimit.
	self should: [ result goal ] raise: HiGHSAnswerError saying: 'time limit'
]

{ #category : 'tests' }
HiGHSRunTest >> testTimeLimitIsForEachRun [
	"HiGHS adds up the time of all runs of a model."

	model options timeLimit: 0.3.
	3 timesRepeat: [ self assert: model solve seconds > 0.2 ]
]

{ #category : 'tests' }
HiGHSRunTest >> testTwoAtTheSameTime [

	| run other x |
	run := model solveInBackground.
	self waitFor: [ run hasImprovement ].
	other := HiGHSModel new.
	x := other integer: 'x' from: 0 to: 3.
	other maximize: x.
	self assert: other solve goal equals: 3.
	self deny: run isFinished
]

{ #category : 'helpers' }
HiGHSRunTest >> waitFor: aBlock [

	| deadline |
	deadline := DateAndTime now + 30 seconds.
	[ aBlock value ] whileFalse: [
			self assert: DateAndTime now < deadline.
			(Delay forMilliseconds: 10) wait ]
]
