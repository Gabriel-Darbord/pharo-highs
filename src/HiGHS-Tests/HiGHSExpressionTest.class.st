Class {
	#name : 'HiGHSExpressionTest',
	#superclass : 'HiGHSTestCase',
	#category : 'HiGHS-Tests-Model',
	#package : 'HiGHS-Tests',
	#tag : 'Model'
}

{ #category : 'tests' }
HiGHSExpressionTest >> testDivision [

	| x |
	x := HiGHSModel new variable: 'x'.
	self assert: (x / 4) printString equals: '0.25 x'.
	self assert: (x + 6 / 2) printString equals: '0.5 x + 3'.
	self assert: (x / 4 asHiGHSExpression) printString equals: '0.25 x'.
	self should: [ x / 0 ] raise: ZeroDivide
]

{ #category : 'tests' }
HiGHSExpressionTest >> testDivisionByAVariableIsRefused [

	| x y |
	x := model variable: 'x'.
	y := model variable: 'y'.
	{
		[ 5 / x ].
		[ 2.5 / x ].
		[ 1 / 2 / x ].
		[ x / y ].
		[ x + 1 / (y + 2) ] } do: [ :each | self should: each raise: HiGHSModelError saying: 'cannot be divided by' ]
]

{ #category : 'tests' }
HiGHSExpressionTest >> testEachVariableIsOnceInTheTerms [

	| x terms |
	x := model variable: 'x'.
	terms := (x + (2 * x) + 3 + (x + 1 * 2)) terms.
	self assert: terms variables equals: { x }.
	self assert: terms coefficients equals: #( 5 ).
	self assert: terms constant equals: 5
]

{ #category : 'tests' }
HiGHSExpressionTest >> testExpressionsDoNotChange [

	| x sum |
	x := model variable: 'x'.
	sum := x + 1.
	sum + x.
	sum * 3.
	self assert: sum printString equals: 'x + 1'
]

{ #category : 'tests' }
HiGHSExpressionTest >> testLongSumIsNotDeep [
	"A sum made by inject:into: holds a chain of 100,000 sums."

	| variables sum |
	variables := model variables: 100000 from: 0 to: 1.
	sum := variables inject: 0 into: [ :all :each | all + each ].
	self assert: sum terms variables size equals: 100000
]

{ #category : 'tests' }
HiGHSExpressionTest >> testNumberOnTheLeftOfAComparison [
	"Pharo computes 5.0 <= x as (5.0 > x) not, for some numbers."

	| x |
	x := model variable: 'x'.
	{
		5.
		5.0.
		(10 / 2).
		5.0s2 } do: [ :five |
			self assert: (five <= x) printString equals: 'x >= 5'.
			self assert: (five >= x) printString equals: 'x <= 5' ]
]

{ #category : 'tests' }
HiGHSExpressionTest >> testProductInAConstraintIsRefused [

	| x y |
	x := model variable: 'x'.
	y := model variable: 'y'.
	self should: [ model subjectTo: 2 * x + 3 * y <= 4 ] raise: HiGHSModelError saying: 'write 2 * x + (3 * y)'
]

{ #category : 'tests' }
HiGHSExpressionTest >> testProductOfThreeVariablesIsRefused [

	| x |
	x := model variable: 'x'.
	self should: [ model minimize: x * x * x ] raise: HiGHSModelError saying: 'product'
]

{ #category : 'tests' }
HiGHSExpressionTest >> testRelationsPutVariablesOnTheLeft [

	| x y |
	x := model variable: 'x'.
	y := model variable: 'y'.
	self assert: (2 * x + (3 * y) - 1 <= (x + 10)) printString equals: 'x + 3 y <= 11'.
	self assert: (x + 1 >= y) printString equals: 'x - y >= -1'.
	self assert: (x + 1 equals: y * 2) printString equals: 'x - 2 y = -1'.
	self assert: (x + y + 1 between: 2 and: 5) printString equals: '1 <= x + y <= 4'
]

{ #category : 'tests' }
HiGHSExpressionTest >> testSquaresAndProducts [

	| x y |
	x := model variable: 'x'.
	y := model variable: 'y'.
	self assert: (x + y) squared printString equals: 'x^2 + 2 x * y + y^2'.
	self assert: (x - 1 * (y + 2)) printString equals: 'x * y + 2 x - y - 2'
]

{ #category : 'tests' }
HiGHSExpressionTest >> testStrictInequalityIsRefused [

	| x |
	x := model variable: 'x'.
	{
		(x < 5).
		(x > 5).
		(5 > x) } do: [ :each |
		self should: [ model subjectTo: each ] raise: HiGHSModelError saying: 'A solver cannot tell "less than 5" from "at most 5"' ].
	self assertEmpty: model constraints
]

{ #category : 'tests' }
HiGHSExpressionTest >> testSumOfMany [

	| variables |
	variables := model variables: 3 from: 0 to: 1.
	self assert: (HiGHSExpression sum: variables) printString equals: 'x1 + x2 + x3'.
	self assert: (HiGHSExpression sumOf: variables times: #( 1 2 3 )) printString equals: 'x1 + 2 x2 + 3 x3'.
	self assert: (HiGHSExpression sumOf: variables times: 4) printString equals: '4 x1 + 4 x2 + 4 x3'.
	self assert: (HiGHSExpression sum: #(  )) printString equals: '0'.
	self should: [ HiGHSExpression sumOf: variables times: #( 1 2 ) ] raise: HiGHSModelError saying: '2'
]

{ #category : 'tests' }
HiGHSExpressionTest >> testSumsAreWrittenAsFormulas [

	| x y |
	x := model variable: 'x'.
	y := model variable: 'y'.
	self assert: (2 * x + (3 * y) - 1) printString equals: '2 x + 3 y - 1'.
	self assert: (x - y) printString equals: 'x - y'.
	self assert: (x * 2.5 - (y / 4)) printString equals: '2.5 x - 0.25 y'.
	self assert: (x - x) printString equals: '0'.
	self assert: x negated printString equals: '-x'
]
