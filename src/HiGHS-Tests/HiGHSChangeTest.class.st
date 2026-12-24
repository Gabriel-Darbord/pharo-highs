Class {
	#name : 'HiGHSChangeTest',
	#superclass : 'HiGHSTestCase',
	#category : 'HiGHS-Tests-Model',
	#package : 'HiGHS-Tests',
	#tag : 'Model'
}

{ #category : 'asserting' }
HiGHSChangeTest >> assertSameAsAfresh [
	"What HiGHS followed change by change must be the model as it is now.
	A whole number can be wrong by 0.000001 inside HiGHS, so a goal can be wrong by some times that."

	| followed afresh |
	model options relativeGap: 0.
	followed := model solve.
	model startAfresh.
	afresh := model solve.
	self assert: followed class equals: afresh class.
	followed ifSolution: [ self assert: (followed goal - afresh goal) abs <= 1e-4 ].
	^ afresh
]

{ #category : 'helpers' }
HiGHSChangeTest >> changeWith: random [

	| variable constraint number |
	number := (random nextInteger: 21) - 6.
	variable := model variables atRandom: random.
	constraint := model constraints ifEmpty: [ nil ] ifNotEmpty: [ :all | all atRandom: random ].
	({
		 [ variable cost: number ].
		 [ variable upper: number + 6 ].
		 [
			 variable isWhole
				 ifTrue: [ variable beContinuous ]
				 ifFalse: [ variable beWhole ] ].
		 [
			 model
				 addVariables: 2
				 kind: HiGHSVariableKind integer
				 from: 0
				 to: number abs ].
		 [
			 model subjectTo:
				 (HiGHSExpression sumOf: model variables times: (model variables collect: [ :any | (random nextInteger: 10) - 3 ]))
				 <= (number * 3 + 20) ].
		 [ model numberOfVariables > 3 ifTrue: [ model remove: variable ] ].
		 [ constraint ifNotNil: [ model remove: constraint ] ].
		 [ constraint ifNotNil: [ constraint rightSide: number * 2 + 12 ] ].
		 [ constraint ifNotNil: [ constraint at: variable put: number ] ].
		 [
		 model minimize:
			 (HiGHSExpression sumOf: model variables times: (model variables collect: [ :any | (random nextInteger: 10) - 5 ])) ] }
		 atRandom: random) value
]

{ #category : 'tests' }
HiGHSChangeTest >> testAddVariablesAndConstraints [

	| x y |
	x := model variable: 'x' from: 0 to: 5.
	model maximize: x.
	self assert: model solve goal equals: 5.
	y := model integer: 'y' from: 0 to: 5.5.
	y cost: 2.
	self assert: self assertSameAsAfresh goal equals: 15.
	model subjectTo: 2 * x + (2 * y) <= 9.
	self assert: self assertSameAsAfresh goal equals: 8.5.
	self assert: (model solve at: y) equals: 4
]

{ #category : 'tests' }
HiGHSChangeTest >> testChangeAConstraint [

	| x y rule |
	x := model variable: 'x' from: 0 to: 5.
	y := model variable: 'y' from: 0 to: 5.
	rule := model subjectTo: x <= 3.
	model maximize: x + y.
	self assert: model solve goal equals: 8.
	rule rightSide: 2.
	self assert: self assertSameAsAfresh goal equals: 7.
	rule at: y put: 1.
	self assert: self assertSameAsAfresh goal equals: 2.
	self assert: rule printString equals: 'c1: x + y <= 2'.
	rule at: x put: 0.
	self assert: self assertSameAsAfresh goal equals: 7.
	rule lower: 1 upper: 3.
	self assert: self assertSameAsAfresh goal equals: 8
]

{ #category : 'tests' }
HiGHSChangeTest >> testChangeBoundsAndCosts [

	| x y |
	x := model variable: 'x' from: 0 to: 5.
	y := model variable: 'y' from: 0 to: 5.
	model subjectTo: x + y <= 8.
	model maximize: 2 * x + y.
	self assert: model solve goal equals: 13.
	x upper: 7.
	self assert: self assertSameAsAfresh goal equals: 15.
	y cost: 3.
	self assert: self assertSameAsAfresh goal equals: 21.
	x fix: 1.
	self assert: self assertSameAsAfresh goal equals: 17.
	self assert: model goal printString equals: '2 x + 3 y'
]

{ #category : 'tests' }
HiGHSChangeTest >> testChangeTheGoal [

	| x y |
	x := model variable: 'x' from: 1 to: 5.
	y := model variable: 'y' from: 1 to: 5.
	model subjectTo: x + y >= 3.
	model minimize: x squared + y squared + 1.
	self assert: model solve goal isNear: 5.5.
	model minimize: x squared + (x * y) + y squared.
	self assertSameAsAfresh.
	model remove: y.
	self assert: self assertSameAsAfresh goal isNear: 9.
	model maximize: 2 * x + 1.
	self assert: self assertSameAsAfresh goal equals: 11
]

{ #category : 'tests' }
HiGHSChangeTest >> testChangeTheKind [

	| x solution |
	x := model variable: 'x' from: 0 to: 3.5.
	model maximize: x.
	self assert: model solve goal equals: 3.5.
	x beWhole.
	solution := self assertSameAsAfresh.
	self assert: (solution at: x) equals: 3.
	x beContinuous.
	solution := self assertSameAsAfresh.
	self assert: solution goal equals: 3.5.
	self assert: solution hasShadowPrices
]

{ #category : 'tests' }
HiGHSChangeTest >> testNewVariableInAnOldConstraint [

	| x y rule |
	x := model variable: 'x' from: 0 to: 5.
	rule := model subjectTo: x <= 3.
	model maximize: x.
	model solve.
	y := model variable: 'y' from: 0 to: 5.
	rule at: y put: 1.
	y cost: 4.
	self assert: self assertSameAsAfresh goal equals: 12
]

{ #category : 'tests' }
HiGHSChangeTest >> testRandomChanges [
	"After each of many changes, the model that HiGHS followed and a new copy give the same answer."

	| random |
	random := Random seed: 54.
	10 timesRepeat: [
			model := HiGHSModel new.
			model variables: 6 from: 0 to: 10.
			model maximize: (HiGHSExpression sum: model variables).
			30 timesRepeat: [
					self changeWith: random.
					self assertSameAsAfresh ] ]
]

{ #category : 'tests' }
HiGHSChangeTest >> testRelease [

	| x |
	x := model variable: 'x' from: 0 to: 5.
	model maximize: x.
	model solve.
	model release.
	model release.
	x upper: 4.
	self assert: model solve goal equals: 4
]

{ #category : 'tests' }
HiGHSChangeTest >> testRemoveFromASolvedModel [

	| variables rules |
	variables := model variables: 6 from: 0 to: #( 1 2 3 4 5 6 ).
	rules := variables collect: [ :each | model subjectTo: each + variables first <= 4 ].
	model maximize: (HiGHSExpression sum: variables).
	model solve.
	model removeConstraints: {
			rules second.
			rules last }.
	self assertSameAsAfresh.
	model removeVariables: {
			variables fifth.
			variables first }.
	self assert: self assertSameAsAfresh goal equals: 2 + 3 + 4 + 6.
	variables second cost: 10.
	self assert: self assertSameAsAfresh goal equals: 20 + 3 + 4 + 6
]

{ #category : 'tests' }
HiGHSChangeTest >> testRemoveWhatHiGHSDoesNotKnowYet [

	| x y rule |
	x := model variable: 'x' from: 0 to: 5.
	model maximize: x.
	model solve.
	y := model variable: 'y' from: 0 to: 5.
	rule := model subjectTo: x + y <= 1.
	model remove: y.
	model remove: rule.
	self assert: self assertSameAsAfresh goal equals: 5
]

{ #category : 'tests' }
HiGHSChangeTest >> testStartFromAnotherSolution [

	| x good solution |
	x := model integer: 'x' from: 0 to: 10.
	model maximize: x.
	good := model solve.
	x upper: 5.
	model startFrom: good.
	solution := model solve.
	self assert: solution goal equals: 5
]

{ #category : 'tests' }
HiGHSChangeTest >> testStartsFromTheLastSolution [
	"The simplex method needs few steps after a small change, and none when nothing changed."

	| random variables rules first again changed |
	random := Random seed: 7.
	variables := model variables: 60 from: 0 to: 10.
	rules := (1 to: 40) collect: [ :each |
			         model subjectTo: (HiGHSExpression sumOf: variables times: (variables collect: [ :any | random nextInteger: 20 ]))
				         <= (500 + (random nextInteger: 500)) ].
	model maximize: (HiGHSExpression sumOf: variables times: (variables collect: [ :any | random nextInteger: 20 ])).
	first := model solve.
	self assert: first iterations > 10.
	again := model solve.
	self assert: again iterations equals: 0.
	self assert: again goal equals: first goal.
	rules first rightSide: rules first rightSide + 1.
	changed := model solve.
	self assert: changed iterations < (first iterations / 2).
	self assert: self assertSameAsAfresh goal isNear: changed goal
]

{ #category : 'tests' }
HiGHSChangeTest >> testStartsFromTheLastWholeNumbers [

	| x y |
	x := model integer: 'x' from: 0 to: 10.
	y := model integer: 'y' from: 0 to: 10.
	model subjectTo: 7 * x + (9 * y) <= 61.
	model maximize: 4 * x + (5 * y).
	self deny: (model solve log includesSubstring: 'Assessing feasibility of MIP solution').
	self assert: (model solve log includesSubstring: 'Assessing feasibility of MIP solution').
	model startAfresh.
	self deny: (model solve log includesSubstring: 'Assessing feasibility of MIP solution')
]
