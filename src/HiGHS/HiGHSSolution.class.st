"
I hold values for the variables that respect all the constraints. My subclasses say whether they are the best ones.

Example:

	| model chairs tables wood solution |
	model := HiGHSModel new.
	chairs := model variable: 'chairs' from: 0.
	tables := model variable: 'tables' from: 0.
	wood := model subjectTo: chairs + (3 * tables) <= 40.
	model subjectTo: 2 * chairs + (4 * tables) <= 60.
	model maximize: 20 * chairs + (50 * tables).
	solution := model solve.
	solution goal. ""700.0""
	solution at: chairs. ""10.0""
	solution valueOf: chairs + tables. ""20.0""
	solution slackOf: wood. ""0.0""
	solution shadowPriceOf: wood ""10.0""

The shadow price of a constraint says how much the goal changes when its right side grows by one. The reduced cost of a variable says the same for the bound at which the variable is. Both hold for a small change, and exist only when all the variables are continuous.

HiGHS lets a constraint be broken by 0.0000001 for linear models, and by 0.000001 for models with whole numbers, because it computes with rounded numbers.

Instance variables:
- point: the HiGHSPoint with the values
- goal: the value of the goal
- bound: no solution can have a better goal than this
- constraints: the constraints of the model when it was solved
- reducedCosts: one for each variable, or nil
- activities: the value of the sum of each constraint
- shadowPrices: one for each constraint, or nil
- lowers, uppers: between which numbers each sum had to stay
"
Class {
	#name : 'HiGHSSolution',
	#superclass : 'HiGHSResult',
	#instVars : [
		'point',
		'goal',
		'bound',
		'constraints',
		'reducedCosts',
		'activities',
		'shadowPrices',
		'lowers',
		'uppers'
	],
	#category : 'HiGHS-Results',
	#package : 'HiGHS',
	#tag : 'Results'
}

{ #category : 'accessing' }
HiGHSSolution >> activityOf: aConstraint [
	"The value of the sum of the constraint."

	^ activities at: (self positionOf: aConstraint)
]

{ #category : 'converting' }
HiGHSSolution >> asDictionary [
	"From the name of each variable to its value."

	^ point asDictionary
]

{ #category : 'accessing' }
HiGHSSolution >> at: aVariable [
	"The value of a variable: an Integer when it takes whole values, a Float otherwise."

	^ point at: aVariable
]

{ #category : 'accessing' }
HiGHSSolution >> bound [
	"No solution can have a better goal than this."

	^ bound
]

{ #category : 'private' }
HiGHSSolution >> checkShadowPrices [

	self hasShadowPrices ifTrue: [ ^ self ].
	HiGHSAnswerError signal: (point hasWholeNumbers
			 ifTrue: [
				 'A model with whole numbers or semicontinuous variables has no shadow prices and no reduced costs. Make its variables continuous with #beContinuous to have those of the easier model.' ]
			 ifFalse: [ 'HiGHS stopped before it had shadow prices and reduced costs' ])
]

{ #category : 'accessing' }
HiGHSSolution >> constraints [
	"Those of the model when it was solved."

	^ constraints
]

{ #category : 'accessing' }
HiGHSSolution >> gap [
	"How much better another solution could be, as a part of the goal: 0.05 is five percent."

	^ self class gapFrom: goal to: bound
]

{ #category : 'accessing' }
HiGHSSolution >> goal [
	"The value of the goal."

	^ goal
]

{ #category : 'testing' }
HiGHSSolution >> hasShadowPrices [
	"Whether there are shadow prices and reduced costs. A model with whole numbers has none, and HiGHS may have been stopped before it had them."

	^ shadowPrices isNotNil
]

{ #category : 'testing' }
HiGHSSolution >> hasSolution [

	^ true
]

{ #category : 'enumerating' }
HiGHSSolution >> ifSolution: aBlock ifNone: anotherBlock [

	^ aBlock cull: self
]

{ #category : 'accessing' }
HiGHSSolution >> nonZeros [
	"An array of associations from a variable to its value, for the variables that are not zero."

	^ point nonZeros
]

{ #category : 'accessing' }
HiGHSSolution >> point [

	^ point
]

{ #category : 'private' }
HiGHSSolution >> positionOf: aConstraint [

	| position |
	position := HiGHSPoint positionOf: aConstraint in: constraints.
	position = 0 ifTrue: [
		HiGHSAnswerError signal: ('The constraint {1} was not in the model when it was solved' format: { aConstraint name }) ].
	^ position
]

{ #category : 'accessing' }
HiGHSSolution >> rawAt: aVariable [
	"The value as HiGHS computed it."

	^ point rawAt: aVariable
]

{ #category : 'accessing' }
HiGHSSolution >> reducedCostOf: aVariable [
	"How much the goal changes when the variable is made larger by one, although the solver left it at a bound. It is zero for a variable between its bounds."

	self checkShadowPrices.
	^ reducedCosts at: (point positionOf: aVariable)
]

{ #category : 'initialization' }
HiGHSSolution >> setConstraints: anArray activities: someNumbers lowers: someLowers uppers: someUppers [

	constraints := anArray.
	activities := someNumbers.
	lowers := someLowers.
	uppers := someUppers
]

{ #category : 'initialization' }
HiGHSSolution >> setPoint: aPoint goal: aFloat bound: anotherFloat [

	point := aPoint.
	goal := aFloat.
	bound := anotherFloat
]

{ #category : 'initialization' }
HiGHSSolution >> setReducedCosts: someNumbers shadowPrices: otherNumbers [

	reducedCosts := someNumbers.
	shadowPrices := otherNumbers
]

{ #category : 'accessing' }
HiGHSSolution >> shadowPriceOf: aConstraint [
	"How much the goal changes when the right side of the constraint grows by one. It holds for small changes. It is zero when there is room left."

	self checkShadowPrices.
	^ shadowPrices at: (self positionOf: aConstraint)
]

{ #category : 'accessing' }
HiGHSSolution >> slackOf: aConstraint [
	"How much room is left until the constraint stops the sum. It is zero when all is used, and can be a very small negative number because HiGHS computes with rounded numbers."

	| position activity |
	position := self positionOf: aConstraint.
	activity := activities at: position.
	^ activity - (lowers at: position) min: (uppers at: position) - activity
]

{ #category : 'accessing' }
HiGHSSolution >> valueOf: anExpression [
	"The value of a sum of variables."

	^ point valueOf: anExpression
]

{ #category : 'accessing' }
HiGHSSolution >> variables [
	"Those of the model when it was solved."

	^ point variables
]

{ #category : 'printing' }
HiGHSSolution >> writeSummaryOn: aStream [

	super writeSummaryOn: aStream.
	aStream
		cr;
		<< ('No goal can be better than: {1}' format: { (HiGHSFormulaWriter stringOf: bound) })
]
