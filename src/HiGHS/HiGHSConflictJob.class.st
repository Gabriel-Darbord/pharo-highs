"
I look for the rules of a model that contradict each other. `HiGHSModel>>conflict` makes me and waits for me. HiGHS solves many small models for it, so it can take much longer than to solve the model. The limit of time in the options of the model holds for me too.

HiGHS works on a copy that is mine, so the last solution of the model stays.

Example:

	| model x job |
	model := HiGHSModel new.
	x := model variable: 'x' from: 0 to: 10.
	model subjectTo: 2 * x >= 30.
	job := HiGHSConflictJob on: model.
	job start.
	job result hasConflict ""true""

Instance variables:
- variablePositions, constraintPositions: the rules that HiGHS found, counted from zero
- variableSides, constraintSides: which side of each takes part
- variableCount, constraintCount: buffers for how many there are
- startTime: when I began, in milliseconds of the clock of the image
"
Class {
	#name : 'HiGHSConflictJob',
	#superclass : 'HiGHSJob',
	#instVars : [
		'variablePositions',
		'variableSides',
		'constraintPositions',
		'constraintSides',
		'variableCount',
		'constraintCount',
		'startTime'
	],
	#category : 'HiGHS-Conflicts',
	#package : 'HiGHS',
	#tag : 'Conflicts'
}

{ #category : 'private - working' }
HiGHSConflictJob >> beStoppedBeforeWork [

	result := self unfinished: HiGHSEnding stopped
]

{ #category : 'private - working' }
HiGHSConflictJob >> callHiGHSWith: aWorker [

	^ aWorker findConflictOf: engine address into: {
			  variableCount.
			  constraintCount.
			  variablePositions.
			  constraintPositions.
			  variableSides.
			  constraintSides }
]

{ #category : 'private - callbacks' }
HiGHSConflictJob >> callbackTypes [
	"HiGHS passes the question whether to stop to the small models that it solves only when it was asked for from the beginning."

	^ #( 0 1 )
]

{ #category : 'private' }
HiGHSConflictJob >> collect: anInteger of: rules at: positions sides: sides into: parts [
	"HiGHS says 2 for the lower side, 3 for the upper one and 4 for both. A variable without bounds stands there with 1."

	1 to: anInteger do: [ :index |
			| rule side |
			rule := rules at: (positions at: index) + 1.
			side := sides at: index.
			side > 1 ifTrue: [
					parts addLast: (HiGHSConflictPart
							 rule: rule
							 lower: (side = 3
									  ifTrue: [ Float infinity negated ]
									  ifFalse: [ rule relaxedLower ])
							 upper: (side = 2
									  ifTrue: [ Float infinity ]
									  ifFalse: [ rule upper ])) ] ]
]

{ #category : 'private' }
HiGHSConflictJob >> diagnosisFor: aStatus [

	| parts |
	parts := self parts.
	parts ifNotEmpty: [
			^ (HiGHSConflict on: model)
				  setParts: parts;
				  yourself ].
	self relaxationIsPossible ifFalse: [
		HiGHSSolveError signal: ('HiGHS could not look for a conflict. It wrote: {1}' format: { self log }) ].
	^ (model hasOnlyContinuousVariables
		   ifTrue: [ HiGHSNoConflict ]
		   ifFalse: [ HiGHSNoConflictWithoutWholes ]) on: model
]

{ #category : 'private - callbacks' }
HiGHSConflictJob >> handle: aType message: message output: output [

	aType = 0 ifTrue: [ super handle: aType message: message output: output ]
]

{ #category : 'private' }
HiGHSConflictJob >> isOutOfTime [

	^ (Time millisecondsSince: startTime) / 1000 >= (model options at: 'time_limit' ifAbsent: [ Float infinity ])
]

{ #category : 'private' }
HiGHSConflictJob >> parts [

	| parts |
	parts := OrderedCollection new.
	self
		collect: constraintCount first
		of: model constraints
		at: constraintPositions
		sides: constraintSides
		into: parts.
	self
		collect: variableCount first
		of: model variables
		at: variablePositions
		sides: variableSides
		into: parts.
	^ parts asArray
]

{ #category : 'private - working' }
HiGHSConflictJob >> prepareWith: aWorker [

	| variables constraints |
	engine applyConflictOptions: model options.
	aWorker useThreads: (model options at: 'threads' ifAbsent: [ 0 ]).
	variables := model numberOfVariables.
	constraints := model numberOfConstraints.
	variableCount := HiGHSIntegerBuffer new: 1.
	constraintCount := HiGHSIntegerBuffer new: 1.
	variablePositions := HiGHSIntegerBuffer new: variables.
	variableSides := HiGHSIntegerBuffer new: variables.
	constraintPositions := HiGHSIntegerBuffer new: constraints.
	constraintSides := HiGHSIntegerBuffer new: constraints.
	startTime := Time millisecondClockValue
]

{ #category : 'private - working' }
HiGHSConflictJob >> readResult: aStatus [
	"When HiGHS was stopped, what it answers may be too large a set."

	result := stopRequested
		          ifTrue: [ self unfinished: HiGHSEnding stopped ]
		          ifFalse: [
				          self isOutOfTime
					          ifTrue: [ self unfinished: (HiGHSEnding withCode: 13) ]
					          ifFalse: [ self diagnosisFor: aStatus ] ].
	engine release
]

{ #category : 'private' }
HiGHSConflictJob >> relaxationIsPossible [
	"HiGHS says 7 when it solved the model. It solves none when there are no constraints or no variables, and then it looked at their numbers."

	^ engine status = 7 or: [ model numberOfVariables = 0 or: [ model numberOfConstraints = 0 ] ]
]

{ #category : 'private - working' }
HiGHSConflictJob >> takeEngine [
	"The model keeps its own copy, with the last solution."

	| relaxation |
	model checkIdle.
	relaxation := HiGHSRelaxationEngine on: model.
	relaxation update.
	model beBusyWith: self.
	^ relaxation
]

{ #category : 'private' }
HiGHSConflictJob >> unfinished: anEnding [

	^ (HiGHSUnfinishedDiagnosis on: model)
		  ending: anEnding;
		  yourself
]
