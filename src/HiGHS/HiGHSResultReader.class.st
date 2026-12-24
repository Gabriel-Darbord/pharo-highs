"
I read what HiGHS found about a model, after a run, and answer the HiGHSResult that says it. The result has its own copy of all numbers.

Instance variables:
- model: the model
- highs: the address of the object of HiGHS
- functions: the C functions
- log: what HiGHS wrote during the run
"
Class {
	#name : 'HiGHSResultReader',
	#superclass : 'Object',
	#instVars : [
		'model',
		'highs',
		'functions',
		'log'
	],
	#category : 'HiGHS-Native',
	#package : 'HiGHS',
	#tag : 'Native'
}

{ #category : 'instance creation' }
HiGHSResultReader class >> on: anAddress model: aModel log: aString [

	^ self new
		  setHighs: anAddress model: aModel log: aString;
		  yourself
]

{ #category : 'private' }
HiGHSResultReader >> boundOf: aSolution goal: aFloat [

	self hasWholeNumbers ifTrue: [ ^ self float: 'mip_dual_bound' ].
	^ aSolution isOptimal
		  ifTrue: [ aFloat ]
		  ifFalse: [ Float infinity * model sense negated ]
]

{ #category : 'private' }
HiGHSResultReader >> fill: aResult [

	^ aResult
		  setModel: model
		  seconds: (functions runTime: highs)
		  iterations: self iterations
		  nodes: ((self longInteger: 'mip_node_count') max: 0)
		  log: log
]

{ #category : 'private' }
HiGHSResultReader >> fillSolution: aSolution [

	| variables constraints columnValues columnDuals rowValues rowDuals goal |
	variables := model variables.
	constraints := model constraints.
	columnValues := HiGHSFloatBuffer new: variables size.
	columnDuals := HiGHSFloatBuffer new: variables size.
	rowValues := HiGHSFloatBuffer new: constraints size.
	rowDuals := HiGHSFloatBuffer new: constraints size.
	variables ifNotEmpty: [
			functions
				getSolution: highs
				colValues: columnValues bytes
				colDuals: columnDuals bytes
				rowValues: rowValues bytes
				rowDuals: rowDuals bytes ].
	goal := variables ifEmpty: [ model offset asFloat ] ifNotEmpty: [ functions objectiveValue: highs ].
	self fill: aSolution.
	aSolution
		setPoint: (HiGHSPoint variables: variables numbers: columnValues)
		goal: goal
		bound: (self boundOf: aSolution goal: goal).
	self readConstraints: constraints activities: rowValues of: aSolution.
	self hasShadowPrices ifTrue: [ aSolution setReducedCosts: columnDuals shadowPrices: rowDuals ].
	^ aSolution
]

{ #category : 'reading' }
HiGHSResultReader >> float: aName [

	| buffer |
	buffer := HiGHSFloatBuffer new: 1.
	functions float: highs info: (HiGHSEngine cString: aName) into: buffer bytes.
	^ buffer first
]

{ #category : 'private' }
HiGHSResultReader >> hasFeasiblePoint [

	^ (self integer: 'primal_solution_status') = 2
]

{ #category : 'private' }
HiGHSResultReader >> hasShadowPrices [

	^ self hasWholeNumbers not and: [ (self integer: 'dual_solution_status') = 2 ]
]

{ #category : 'private' }
HiGHSResultReader >> hasWholeNumbers [
	"Whether HiGHS solved the model by cutting it into parts, as it also does for semicontinuous variables."

	^ model variables anySatisfy: [ :each | each kind isContinuous not ]
]

{ #category : 'reading' }
HiGHSResultReader >> integer: aName [

	| buffer |
	buffer := HiGHSIntegerBuffer new: 1.
	functions integer: highs info: (HiGHSEngine cString: aName) into: buffer bytes.
	^ buffer first
]

{ #category : 'private' }
HiGHSResultReader >> iterations [

	^ #( 'simplex_iteration_count' 'ipm_iteration_count' 'crossover_iteration_count' 'pdlp_iteration_count' 'qp_iteration_count' )
		  inject: 0
		  into: [ :sum :each | sum + ((self integer: each) max: 0) ]
]

{ #category : 'reading' }
HiGHSResultReader >> longInteger: aName [

	| bytes |
	bytes := ByteArray new: 8.
	functions longInteger: highs info: (HiGHSEngine cString: aName) into: bytes.
	^ bytes int64AtOffset: 0
]

{ #category : 'private' }
HiGHSResultReader >> readConstraints: constraints activities: rowValues of: aSolution [
	"The numbers of the constraints as they were in this run."

	| lowers uppers ignored |
	lowers := HiGHSFloatBuffer new: constraints size.
	uppers := HiGHSFloatBuffer new: constraints size.
	ignored := HiGHSIntegerBuffer new: 1.
	constraints ifNotEmpty: [
			functions
				getRowBounds: highs
				from: 0
				to: constraints size - 1
				count: ignored bytes
				lower: lowers bytes
				upper: uppers bytes
				nz: ignored bytes ].
	aSolution
		setConstraints: constraints
		activities: rowValues
		lowers: lowers
		uppers: uppers
]

{ #category : 'reading' }
HiGHSResultReader >> result [

	| status |
	status := functions modelStatus: highs.
	status < 6 ifTrue: [ HiGHSSolveError signalFor: model log: log ].
	status = 6 ifTrue: [ ^ self resultWithoutVariables ].
	status = 7 ifTrue: [ ^ self fillSolution: HiGHSOptimalSolution new ].
	status = 8 ifTrue: [ ^ self fill: HiGHSInfeasibleResult new ].
	status = 9 ifTrue: [ ^ self fill: HiGHSInfeasibleOrUnboundedResult new ].
	status = 10 ifTrue: [ ^ self fill: HiGHSUnboundedResult new ].
	^ self hasFeasiblePoint
		  ifTrue: [ (self fillSolution: HiGHSFeasibleSolution new) ending: (HiGHSEnding withCode: status) ]
		  ifFalse: [ (self fill: HiGHSUnfinishedResult new) ending: (HiGHSEnding withCode: status) ]
]

{ #category : 'private' }
HiGHSResultReader >> resultWithoutVariables [
	"HiGHS does not look at the constraints of a model without variables. Each of their sums is zero."

	^ (model constraints allSatisfy: [ :each | 0 between: each lower and: each upper ])
		  ifTrue: [ self fillSolution: HiGHSOptimalSolution new ]
		  ifFalse: [ self fill: HiGHSInfeasibleResult new ]
]

{ #category : 'initialization' }
HiGHSResultReader >> setHighs: anAddress model: aModel log: aString [

	highs := anAddress.
	model := aModel.
	log := aString.
	functions := HiGHSFunctions uniqueInstance
]
