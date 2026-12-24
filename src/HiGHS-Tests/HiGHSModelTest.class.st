Class {
	#name : 'HiGHSModelTest',
	#superclass : 'HiGHSTestCase',
	#category : 'HiGHS-Tests-Model',
	#package : 'HiGHS-Tests',
	#tag : 'Model'
}

{ #category : 'tests' }
HiGHSModelTest >> testBoundsAreChecked [

	| x |
	x := model variable: 'x' from: 0 to: 1.
	self should: [ model variable: 'y' from: 'a' ] raise: HiGHSModelError saying: 'A bound must be a number, and not ''a'''.
	self should: [ model variable: 'y' from: Float nan ] raise: HiGHSModelError saying: 'A bound must be a number'.
	self should: [ model variable: 'y' from: Float infinity ] raise: HiGHSModelError saying: 'HiGHS takes 1e20 for infinite'.
	self should: [ x upper: nil ] raise: HiGHSModelError saying: 'A bound must be a number'.
	self assert: x upper equals: 1.
	self assert: model numberOfVariables equals: 1
]

{ #category : 'tests' }
HiGHSModelTest >> testCoefficientsAreChecked [

	| x |
	x := model variable: 'x'.
	self
		should: [ model subjectTo: 1e15 * x <= 1 ]
		raise: HiGHSModelError
		saying: 'A coefficient must be a number between -1e15 and 1e15'.
	self should: [ model minimize: Float nan * x ] raise: HiGHSModelError saying: 'A coefficient'.
	self should: [ x cost: 1e16 ] raise: HiGHSModelError saying: 'A coefficient'
]

{ #category : 'tests' }
HiGHSModelTest >> testDomainsAreWrittenAsFormulas [

	| domains |
	model variable: 'a'.
	model variable: 'b' from: 2.
	model integer: 'c' from: 0 to: 7.
	model binary: 'd'.
	model semicontinuous: 'e' from: 3 to: 9.5.
	model semiinteger: 'f' from: 3 to: 9.
	domains := model variables collect: [ :each | String streamContents: [ :stream | each printDomainOn: stream ] ].
	self
		assert: domains
		equals: #( 'a is free' 'b >= 2' '0 <= c <= 7, whole' '0 <= d <= 1, whole' '3 <= e <= 9.5, or 0' '3 <= f <= 9, or 0, whole' )
]

{ #category : 'tests' }
HiGHSModelTest >> testFindNamesThatNobodyGave [

	| variables constraint |
	variables := model variables: 3 from: 0 to: 1.
	constraint := model subjectTo: variables first <= 1.
	self assert: (model variableNamed: 'x2') identicalTo: variables second.
	self assert: (model constraintNamed: 'c1') identicalTo: constraint.
	self assert: (model constraintNamed: 'other' ifAbsent: [ 0 ]) equals: 0
]

{ #category : 'tests' }
HiGHSModelTest >> testGoalIsAnExpression [

	| x y |
	x := model variable: 'x'.
	y := model variable: 'y'.
	self assert: model goal printString equals: '0'.
	model maximize: 2 * x - y + 4 - (x * y).
	self assert: model goal printString equals: '-x * y + 2 x - y + 4'.
	self assert: model isMaximizing.
	self assert: model isQuadratic.
	model minimize: x.
	self assert: model goal printString equals: 'x'.
	self deny: model isMaximizing.
	self deny: model isQuadratic
]

{ #category : 'tests' }
HiGHSModelTest >> testNameThatAnotherOneWouldGet [

	| unnamed |
	unnamed := (model variables: 1 from: 0 to: 1) first.
	model variable: 'x1'.
	self assert: unnamed name equals: 'x1_2'
]

{ #category : 'tests' }
HiGHSModelTest >> testNamesAreUnique [

	model variable: 'x'.
	self should: [ model integer: 'x' ] raise: HiGHSModelError saying: 'The name x is already used in this model'.
	self should: [ model variable: '' ] raise: HiGHSModelError saying: 'A name must be a string that is not empty'.
	self should: [ model variable: nil ] raise: HiGHSModelError saying: 'A name must be a string'.
	self assert: model numberOfVariables equals: 1
]

{ #category : 'tests' }
HiGHSModelTest >> testOtherModelsVariableIsRefused [

	| x other |
	x := model variable: 'x'.
	other := HiGHSModel new.
	other variable: 'y'.
	self should: [ other subjectTo: x <= 1 ] raise: HiGHSModelError saying: 'The variable x is not in this model'.
	self should: [ other maximize: x ] raise: HiGHSModelError saying: 'The variable x is not in this model'.
	self should: [ other remove: x ] raise: HiGHSModelError saying: 'The variable x is not in this model'
]

{ #category : 'tests' }
HiGHSModelTest >> testPrinting [

	model variable: 'x'.
	model name: 'diet'.
	self assert: model printString equals: 'a HiGHSModel (diet: 1 variables, 0 constraints)'
]

{ #category : 'tests' }
HiGHSModelTest >> testRemoveAConstraint [

	| x first second |
	x := model variable: 'x'.
	first := model subjectTo: x >= 3.
	second := model subjectTo: x >= 1.
	model remove: first.
	self assert: model constraints equals: { second }.
	self assert: second index equals: 1.
	self should: [ first rightSide: 3 ] raise: HiGHSModelError saying: 'The constraint c1 was removed from its model'
]

{ #category : 'tests' }
HiGHSModelTest >> testRemoveAVariable [

	| x y rule |
	x := model variable: 'x'.
	y := model variable: 'y'.
	rule := model subjectTo: x + (2 * y) >= 3.
	model minimize: x + y squared.
	model remove: x.
	self assert: rule printString equals: 'c1: 2 y >= 3'.
	self assert: model goal printString equals: 'y^2'.
	self assert: y index equals: 1.
	self should: [ x upper: 3 ] raise: HiGHSModelError saying: 'The variable x was removed from its model'.
	model variable: 'x'
]

{ #category : 'tests' }
HiGHSModelTest >> testRename [

	| x |
	x := model variable: 'x'.
	x name: 'y'.
	self assert: (model variableNamed: 'y') identicalTo: x.
	self should: [ model variableNamed: 'x' ] raise: HiGHSModelError saying: 'This model has no variable named x'.
	model variable: 'x'
]

{ #category : 'tests' }
HiGHSModelTest >> testRightSide [

	| x |
	x := model variable: 'x'.
	self assert: (model subjectTo: x + 1 <= 4) rightSide equals: 3.
	self assert: (model subjectTo: x + 1 >= 4) rightSide equals: 3.
	self assert: (model subjectTo: (x equals: 4)) rightSide equals: 4.
	self
		should: [ (model subjectTo: (x between: 1 and: 4)) rightSide ]
		raise: HiGHSModelError
		saying: 'c4 stays between two numbers: use lower and upper'
]

{ #category : 'tests' }
HiGHSModelTest >> testSemicontinuousBoundsAreChecked [

	self
		should: [ model semicontinuous: 'x' from: 1 to: Float infinity ]
		raise: HiGHSModelError
		saying: 'The upper bound of a semicontinuous variable must be given, and be at most 100000'.
	self
		should: [ model semiinteger: 'x' from: -1 to: 5 ]
		raise: HiGHSModelError
		saying: 'The lower bound of a semiinteger variable cannot be negative'
]
