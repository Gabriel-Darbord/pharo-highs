"
I say how far a run is. A HiGHSRun gives me to its progress block.

Example:

	| model x |
	model := HiGHSModel new.
	x := model integer: 'x' from: 0 to: 10.
	model maximize: x.
	model newRun
		onProgress: [ :progress | Transcript crShow: progress gap ];
		start;
		result

Instance variables:
- seconds: the time since the start of the run
- iterations: how many steps the methods for linear and quadratic models took
- nodes: how many parts of the problem were looked at, when there are whole numbers
- goal: the goal of the best solution until now. It is infinite while there is none, and always for a model without whole numbers
- bound: no solution can have a better goal than this. It is infinite while HiGHS does not know one
"
Class {
	#name : 'HiGHSProgress',
	#superclass : 'Object',
	#instVars : [
		'seconds',
		'iterations',
		'nodes',
		'goal',
		'bound'
	],
	#category : 'HiGHS-Results',
	#package : 'HiGHS',
	#tag : 'Results'
}

{ #category : 'accessing' }
HiGHSProgress >> bound [

	^ bound
]

{ #category : 'accessing' }
HiGHSProgress >> gap [
	"How far from the best the goal can be, as a part of it: 0.05 is five percent. It is infinite while there is no solution."

	^ HiGHSResult gapFrom: goal to: bound
]

{ #category : 'accessing' }
HiGHSProgress >> goal [

	^ goal
]

{ #category : 'accessing' }
HiGHSProgress >> iterations [

	^ iterations
]

{ #category : 'accessing' }
HiGHSProgress >> nodes [

	^ nodes
]

{ #category : 'printing' }
HiGHSProgress >> printOn: aStream [

	aStream << ('a HiGHSProgress ({1} s, {2} steps, {3} nodes, goal {4}, bound {5})' format: {
			 (seconds printShowingDecimalPlaces: 1).
			 iterations.
			 nodes.
			 (HiGHSFormulaWriter stringOf: goal).
			 (HiGHSFormulaWriter stringOf: bound) })
]

{ #category : 'accessing' }
HiGHSProgress >> seconds [

	^ seconds
]

{ #category : 'initialization' }
HiGHSProgress >> setSeconds: aNumber iterations: anInteger nodes: anotherInteger goal: aFloat bound: anotherFloat [

	seconds := aNumber.
	iterations := anInteger.
	nodes := anotherInteger.
	goal := aFloat.
	bound := anotherFloat
]
