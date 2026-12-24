"
I look that a conflict is a real one, that nothing can be taken from it, and that the answers without a conflict differ.
"
Class {
	#name : 'HiGHSConflictTest',
	#superclass : 'HiGHSTestCase',
	#category : 'HiGHS-Tests-Conflicts',
	#package : 'HiGHS-Tests',
	#tag : 'Conflicts'
}

{ #category : 'helpers' }
HiGHSConflictTest >> assertPossible: aConflict without: aPart keeping: lower and: upper [

	self assert:
		(self isPossible:
			 ((aConflict parts copyWithout: aPart) copyWith: (HiGHSConflictPart rule: aPart rule lower: lower upper: upper)))
]

{ #category : 'helpers' }
HiGHSConflictTest >> assertSmallest: aConflict [
	"Nothing respects all the parts, and something respects them once any side of one is taken away."

	self deny: (self isPossible: aConflict parts).
	aConflict parts do: [ :part |
			part lower isInfinite ifFalse: [
					self
						assertPossible: aConflict
						without: part
						keeping: Float infinity negated
						and: part upper ].
			part upper isInfinite ifFalse: [
					self
						assertPossible: aConflict
						without: part
						keeping: part lower
						and: Float infinity ] ]
]

{ #category : 'helpers' }
HiGHSConflictTest >> isPossible: parts [
	"Whether a new model with only these rules has a solution."

	| other variables |
	other := HiGHSModel new.
	variables := IdentityDictionary new.
	parts do: [ :part |
			part isConstraint
				ifTrue: [
						| sum |
						sum := HiGHSTerms new.
						part rule variablesDo: [ :variable :coefficient |
							sum addVariable: (variables at: variable ifAbsentPut: [ other variable: variable name ]) times: coefficient ].
						other subjectTo: (sum between: part lower and: part upper) ]
				ifFalse: [ (variables at: part rule ifAbsentPut: [ other variable: part rule name ]) lower: part lower upper: part upper ] ].
	^ other solve isInfeasible not
]

{ #category : 'tests' }
HiGHSConflictTest >> testConflictStaysAsItWas [

	| x conflict order |
	x := model variable: 'x' from: 0 to: 10.
	order := model subjectTo: x >= 30 named: 'order'.
	conflict := model conflict.
	order rightSide: 5.
	self assert: conflict parts first printString equals: 'order: x >= 30'.
	self assert: model conflict class equals: HiGHSNoConflict
]

{ #category : 'tests' }
HiGHSConflictTest >> testConstraintsAndBounds [

	| chairs conflict |
	chairs := model variable: 'chairs' from: 0 to: 10.
	model subjectTo: 2 * chairs >= 30 named: 'order'.
	model subjectTo: chairs <= 50 named: 'room'.
	conflict := model conflict.
	self assert: conflict hasConflict.
	self assert: conflict constraints equals: { (model constraintNamed: 'order') }.
	self assert: conflict variables equals: { chairs }.
	self assert: (conflict parts collect: [ :each | each printString ]) equals: #( 'order: 2 chairs >= 30' 'chairs <= 10' ).
	self assertSmallest: conflict
]

{ #category : 'tests' }
HiGHSConflictTest >> testEmptyModel [

	self assert: model conflict class equals: HiGHSNoConflict
]

{ #category : 'tests' }
HiGHSConflictTest >> testLastSolutionStays [
	"The search uses its own copy of the model."

	| x |
	x := model variable: 'x' from: 0 to: 4.
	model subjectTo: x <= 3.
	model maximize: x.
	model solve.
	model conflict.
	self assert: model solve goal equals: 3.0.
	self assert: model solve iterations equals: 0
]

{ #category : 'tests' }
HiGHSConflictTest >> testModelWithoutLimit [
	"Its goal has no limit, but its rules agree."

	model maximize: (model variable: 'x' from: 0).
	model subjectTo: model variables first >= 1.
	self assert: model solve isUnbounded.
	self assert: model conflict class equals: HiGHSNoConflict
]

{ #category : 'tests' }
HiGHSConflictTest >> testNoTimeLeft [

	model variable: 'x' from: 0.
	model options timeLimit: 0.
	self assert: model conflict class equals: HiGHSUnfinishedDiagnosis.
	self assert: model conflict ending isTimeLimit
]

{ #category : 'tests' }
HiGHSConflictTest >> testOneSideOfTwo [
	"Only the side that takes part is shown."

	| x part |
	x := model variable: 'x' from: 0 to: 3.
	model subjectTo: (x between: 5 and: 8) named: 'window'.
	part := model conflict parts first.
	self assert: part formula equals: 'x >= 5'.
	self assert: part lower equals: 5.
	self assert: part upper equals: Float infinity
]

{ #category : 'tests' }
HiGHSConflictTest >> testOnlyWholeNumbersMakeItImpossible [

	| x |
	x := model integer: 'x' from: 0 to: 10.
	model subjectTo: (2 * x equals: 3).
	self assert: model solve isInfeasible.
	self assert: model conflict class equals: HiGHSNoConflictWithoutWholes.
	self
		assert: (model conflict ifConflict: [ :conflict | 'conflict' ] ifNone: [ :diagnosis | diagnosis class ])
		equals: HiGHSNoConflictWithoutWholes
]

{ #category : 'tests' }
HiGHSConflictTest >> testPossibleModel [

	| x diagnosis |
	x := model variable: 'x' from: 0.
	model subjectTo: x <= 4.
	diagnosis := model conflict.
	self assert: diagnosis class equals: HiGHSNoConflict.
	self deny: diagnosis hasConflict.
	self should: [ diagnosis parts ] raise: HiGHSAnswerError saying: 'the model is possible'
]

{ #category : 'tests' }
HiGHSConflictTest >> testRandomModels [
	"Each conflict is as small as it can be."

	| random found |
	random := Random seed: 7.
	found := 0.
	60 timesRepeat: [
			| variables |
			model := HiGHSModel new.
			variables := model variables: 4 from: 0 to: 5.
			6 timesRepeat: [
					model subjectTo:
						(HiGHSExpression sumOf: variables times: (variables collect: [ :each | (random nextInteger: 9) - 5 ]))
						>= (random nextInteger: 12) ].
			model solve isInfeasible
				ifTrue: [
						found := found + 1.
						self assertSmallest: model conflict ]
				ifFalse: [ self assert: model conflict class equals: HiGHSNoConflict ] ].
	self assert: (found between: 5 and: 55)
]

{ #category : 'tests' }
HiGHSConflictTest >> testSemicontinuousCanBeZero [
	"The lower bound of 5 is no rule for zero, so it is not to blame."

	| x |
	x := model semicontinuous: 'x' from: 5 to: 10.
	model subjectTo: x <= 3.
	self assert: model conflict class equals: HiGHSNoConflictWithoutWholes.
	model subjectTo: x >= 20 named: 'much'.
	self assert: model conflict hasConflict
]

{ #category : 'tests' }
HiGHSConflictTest >> testSeveralConstraints [

	| x y other |
	x := model variable: 'x'.
	y := model variable: 'y'.
	other := model integer: 'other' from: 0.
	model subjectTo: x + y <= 1 named: 'sum'.
	model subjectTo: x + other <= 100 named: 'far'.
	model subjectTo: x - y <= 0 named: 'order'.
	model subjectTo: x >= 1 named: 'least'.
	self assert: (model conflict parts collect: [ :each | each name ]) equals: #( 'sum' 'order' 'least' ).
	self assertSmallest: model conflict
]

{ #category : 'tests' }
HiGHSConflictTest >> testSingleRule [

	model variable: 'x' from: 3 to: 1.
	self assert: model conflict parts size equals: 1.
	self assert: model conflict explanation equals: 'this rule cannot be respected: 3 <= x <= 1'
]

{ #category : 'tests' }
HiGHSConflictTest >> testStoppedBeforeItsTurn [

	| runs job |
	model variable: 'x' from: 0.
	runs := (1 to: 3) collect: [ :each |
			        | hard |
			        hard := HiGHSModel new.
			        self makeHard: hard.
			        hard solveInBackground ].
	[
		job := HiGHSConflictJob on: model.
		job
			start;
			stop.
		self assert: job result class equals: HiGHSUnfinishedDiagnosis.
		self assert: job result ending isStop ] ensure: [
			runs do: [ :each |
					each
						stop;
						wait ] ].
	self deny: model isBusy
]
