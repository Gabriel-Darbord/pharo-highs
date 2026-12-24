"
I compare shadow prices and reduced costs with what happens: I move the limits of a constraint or the bounds of a variable a little to each side, solve again, and look at the goal.

A step to one side can change the goal more than the same step to the other side. The price is then between the two changes. When both are the same, the price must be that change.
"
Class {
	#name : 'HiGHSShadowPriceTest',
	#superclass : 'HiGHSTestCase',
	#category : 'HiGHS-Tests-Solving',
	#package : 'HiGHS-Tests',
	#tag : 'Solving'
}

{ #category : 'asserting' }
HiGHSShadowPriceTest >> assertPrice: aPrice of: aRow from: aGoal [

	| slopes margin |
	margin := 1e-4.
	slopes := {
		          (self slopeWhen: aRow movesBy: self step negated from: aGoal).
		          (self slopeWhen: aRow movesBy: self step from: aGoal) } reject: [ :each | each isNil ].
	slopes size = 2 ifFalse: [ ^ self ].
	self assert: (aPrice between: slopes min - margin and: slopes max + margin) description: [
			'{1} has the price {2}, and the goal changes by {3}' format: {
					aRow.
					aPrice.
					slopes } ]
]

{ #category : 'asserting' }
HiGHSShadowPriceTest >> assertPricesOf: aSolution [

	model constraints do: [ :each | self assertPrice: (aSolution shadowPriceOf: each) of: each from: aSolution goal ].
	model variables do: [ :each | self assertPrice: (aSolution reducedCostOf: each) of: each from: aSolution goal ]
]

{ #category : 'helpers' }
HiGHSShadowPriceTest >> buildWith: random [
	"Make a model that has a solution, because zero for each variable is one. Answer a sum to use as its goal."

	| variables |
	model := HiGHSModel new.
	variables := model variables: 5 from: 0 to: 10.
	variables last lower: -5 upper: 5.
	4 timesRepeat: [
			| sum |
			sum := HiGHSExpression sumOf: variables times: (variables collect: [ :any | (random nextInteger: 10) - 4 ]).
			model subjectTo: (sum between: -30 and: (random nextInteger: 25)) ].
	^ HiGHSExpression sumOf: variables times: (variables collect: [ :any | (random nextInteger: 21) - 11 ])
]

{ #category : 'helpers' }
HiGHSShadowPriceTest >> slopeWhen: aRow movesBy: aNumber from: aGoal [
	"How much the goal changes for each unit, or nil when nothing respects the moved limits."

	| lower upper moved |
	lower := aRow lower.
	upper := aRow upper.
	aRow lower: lower + aNumber upper: upper + aNumber.
	moved := model solve.
	aRow lower: lower upper: upper.
	^ moved hasSolution ifTrue: [ moved goal - aGoal / aNumber ]
]

{ #category : 'helpers' }
HiGHSShadowPriceTest >> step [

	^ 1 / 1024
]

{ #category : 'tests' }
HiGHSShadowPriceTest >> testPricesOfRandomModels [

	| random |
	random := Random seed: 16.
	50 timesRepeat: [
			| goal |
			goal := self buildWith: random.
			model minimize: goal.
			self assertPricesOf: model solve.
			model maximize: goal.
			self assertPricesOf: model solve ]
]

{ #category : 'tests' }
HiGHSShadowPriceTest >> testPricesWithAQuadraticGoal [

	| random |
	random := Random seed: 17.
	25 timesRepeat: [
			| goal |
			goal := self buildWith: random.
			model minimize: goal + model variables first squared + (2 * model variables second squared).
			self assertPricesOf: model solve ]
]
