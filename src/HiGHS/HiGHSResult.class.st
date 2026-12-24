"
I am what HiGHS answers about a model. Each of my subclasses is another answer, so two answers that both have no solution are never taken for each other:

- HiGHSOptimalSolution: this is the best solution
- HiGHSFeasibleSolution: HiGHS was stopped, and this is the best it had. The gap says how far from the best it can be
- HiGHSInfeasibleResult: nothing respects all the constraints
- HiGHSUnboundedResult: the goal can be made as good as one likes, so a constraint is missing
- HiGHSInfeasibleOrUnboundedResult: one of the last two, and HiGHS did not look which
- HiGHSUnfinishedResult: HiGHS was stopped before it knew

The first two are kinds of HiGHSSolution, the others of HiGHSNoSolution. Asking an answer without a solution for a value is an error that says what the answer is. I stay as I am when the model changes later.

Example:

	| model x |
	model := HiGHSModel new.
	x := model variable: 'x' from: 0.
	model maximize: x.
	model solve
		ifSolution: [ :solution | solution at: x ]
		ifNone: [ :result | result explanation ] ""'without limit: the goal can be made as good as one likes'""

Instance variables:
- model: the model
- seconds: how long HiGHS worked
- iterations: how many steps the methods for linear and quadratic models took
- nodes: how many parts of the problem were looked at, when there are whole numbers
- log: what HiGHS wrote while it worked
"
Class {
	#name : 'HiGHSResult',
	#superclass : 'Object',
	#instVars : [
		'model',
		'seconds',
		'iterations',
		'nodes',
		'log'
	],
	#category : 'HiGHS-Results',
	#package : 'HiGHS',
	#tag : 'Results'
}

{ #category : 'computing' }
HiGHSResult class >> gapFrom: aGoal to: aBound [
	"The distance to the bound as a part of the goal, computed as HiGHS does it. It is infinite when nothing is known."

	aGoal = aBound ifTrue: [ ^ 0.0 ].
	(aGoal = 0 or: [ aGoal isInfinite or: [ aBound isInfinite ] ]) ifTrue: [ ^ Float infinity ].
	^ (aGoal - aBound) abs / aGoal abs
]

{ #category : 'accessing' }
HiGHSResult >> activityOf: aConstraint [

	^ self signalNoSolution
]

{ #category : 'converting' }
HiGHSResult >> asDictionary [

	^ self signalNoSolution
]

{ #category : 'accessing' }
HiGHSResult >> at: aVariable [

	^ self signalNoSolution
]

{ #category : 'accessing' }
HiGHSResult >> bound [

	^ self signalNoSolution
]

{ #category : 'accessing' }
HiGHSResult >> explanation [
	"What I mean, in a sentence."

	self subclassResponsibility
]

{ #category : 'accessing' }
HiGHSResult >> gap [

	^ self signalNoSolution
]

{ #category : 'accessing' }
HiGHSResult >> goal [

	^ self signalNoSolution
]

{ #category : 'testing' }
HiGHSResult >> hasSolution [
	"Whether there are values for the variables, the best ones or not."

	^ false
]

{ #category : 'enumerating' }
HiGHSResult >> ifSolution: aBlock [

	^ self ifSolution: aBlock ifNone: [ :result | nil ]
]

{ #category : 'enumerating' }
HiGHSResult >> ifSolution: aBlock ifNone: anotherBlock [
	"Evaluate one of the blocks with me."

	self subclassResponsibility
]

{ #category : 'testing' }
HiGHSResult >> isInfeasible [

	^ false
]

{ #category : 'testing' }
HiGHSResult >> isInfeasibleOrUnbounded [
	"Whether it is one of both, and HiGHS did not look which."

	^ false
]

{ #category : 'testing' }
HiGHSResult >> isOptimal [

	^ false
]

{ #category : 'testing' }
HiGHSResult >> isUnbounded [

	^ false
]

{ #category : 'accessing' }
HiGHSResult >> iterations [

	^ iterations
]

{ #category : 'accessing' }
HiGHSResult >> log [

	^ log
]

{ #category : 'accessing' }
HiGHSResult >> model [

	^ model
]

{ #category : 'accessing' }
HiGHSResult >> nodes [

	^ nodes
]

{ #category : 'accessing' }
HiGHSResult >> nonZeros [

	^ self signalNoSolution
]

{ #category : 'accessing' }
HiGHSResult >> point [

	^ self signalNoSolution
]

{ #category : 'printing' }
HiGHSResult >> printOn: aStream [

	aStream << 'a ' << self class name << ' (' << self explanation << ')'
]

{ #category : 'accessing' }
HiGHSResult >> rawAt: aVariable [

	^ self signalNoSolution
]

{ #category : 'accessing' }
HiGHSResult >> reducedCostOf: aVariable [

	^ self signalNoSolution
]

{ #category : 'accessing' }
HiGHSResult >> seconds [

	^ seconds
]

{ #category : 'initialization' }
HiGHSResult >> setModel: aModel seconds: aNumber iterations: anInteger nodes: anotherInteger log: aString [

	model := aModel.
	seconds := aNumber.
	iterations := anInteger.
	nodes := anotherInteger.
	log := aString
]

{ #category : 'accessing' }
HiGHSResult >> shadowPriceOf: aConstraint [

	^ self signalNoSolution
]

{ #category : 'private' }
HiGHSResult >> signalNoSolution [

	HiGHSAnswerError signal: ('There is no solution to read: {1}' format: { self explanation })
]

{ #category : 'accessing' }
HiGHSResult >> slackOf: aConstraint [

	^ self signalNoSolution
]

{ #category : 'printing' }
HiGHSResult >> summary [
	"My meaning and the figures of the work, a line for each."

	^ String streamContents: [ :stream | self writeSummaryOn: stream ]
]

{ #category : 'accessing' }
HiGHSResult >> valueOf: anExpression [

	^ self signalNoSolution
]

{ #category : 'testing' }
HiGHSResult >> wasStopped [
	"Whether a limit or somebody stopped HiGHS before it was done."

	^ false
]

{ #category : 'printing' }
HiGHSResult >> writeSummaryOn: aStream [

	aStream
		<< self explanation capitalized;
		cr;
		<< ('Time: {1} seconds' format: { (seconds printShowingDecimalPlaces: 3) });
		cr;
		<< ('Steps: {1}' format: { iterations });
		cr;
		<< ('Parts of the problem looked at: {1}' format: { nodes })
]
