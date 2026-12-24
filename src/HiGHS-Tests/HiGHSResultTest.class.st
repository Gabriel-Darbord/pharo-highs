Class {
	#name : 'HiGHSResultTest',
	#superclass : 'HiGHSTestCase',
	#category : 'HiGHS-Tests-Model',
	#package : 'HiGHS-Tests',
	#tag : 'Model'
}

{ #category : 'tests' }
HiGHSResultTest >> testBoundsThatExcludeEachOther [

	model variable: 'x' from: 3 to: 1.
	self assert: model solve isInfeasible
]

{ #category : 'tests' }
HiGHSResultTest >> testConstraintWithoutVariables [

	| x |
	x := model variable: 'x' from: 0 to: 1.
	model subjectTo: x - x <= 1.
	self assert: model solve isOptimal.
	model subjectTo: x - x >= 1.
	self assert: model solve isInfeasible
]

{ #category : 'tests' }
HiGHSResultTest >> testIfSolution [

	| x |
	x := model variable: 'x' from: 0 to: 5.
	model maximize: x.
	self assert: (model solve ifSolution: [ :solution | solution at: x ] ifNone: [ 0 ]) equals: 5.
	model subjectTo: x >= 6.
	self
		assert: (model solve ifSolution: [ :solution | solution at: x ] ifNone: [ :result | result explanation ])
		equals: 'impossible: nothing respects all the constraints'.
	self assert: (model solve ifSolution: [ 1 ]) equals: nil
]

{ #category : 'tests' }
HiGHSResultTest >> testInfeasible [

	| x result |
	x := model variable: 'x' from: 0 to: 1.
	model subjectTo: x >= 2.
	result := model solve.
	self assert: result class equals: HiGHSInfeasibleResult.
	self assert: result isInfeasible.
	self deny: result hasSolution.
	self should: [ result at: x ] raise: HiGHSAnswerError saying: 'There is no solution to read: impossible'.
	self should: [ result goal ] raise: HiGHSAnswerError saying: 'impossible'
]

{ #category : 'tests' }
HiGHSResultTest >> testInfeasibleOrUnbounded [
	"HiGHS does not look which of both when there are whole numbers."

	| x result |
	x := model integer: 'x' from: 0.
	model maximize: x.
	result := model solve.
	self assert: result class equals: HiGHSInfeasibleOrUnboundedResult.
	self assert: result isInfeasibleOrUnbounded.
	self deny: result isInfeasible.
	self deny: result isUnbounded
]

{ #category : 'tests' }
HiGHSResultTest >> testLogOfARefusedModel [
	"The message is short, and the error keeps all that HiGHS wrote."

	| x error |
	x := model variable: 'x' from: -1 to: 1.
	model minimize: x * x * -1.
	error := [
		         model solve.
		         nil ]
		         on: HiGHSSolveError
		         do: [ :signalled | signalled ].
	self assert: (error messageText includesSubstring: 'convex').
	self assert: (error log includesSubstring: 'ERROR')
]

{ #category : 'tests' }
HiGHSResultTest >> testNonZeros [

	| variables solution |
	variables := model binaries: 5.
	model subjectTo: (HiGHSExpression sum: variables) <= 2.
	model maximize: (HiGHSExpression sumOf: variables times: #( 1 5 2 6 3 )).
	solution := model solve.
	self assert: solution nonZeros equals: {
			(variables second -> 1).
			(variables fourth -> 1) }
]

{ #category : 'tests' }
HiGHSResultTest >> testQuadraticGoal [

	| x y z sum solution |
	x := model variable: 'x' from: 0.
	y := model variable: 'y' from: 0.
	z := model variable: 'z' from: 0.
	sum := model subjectTo: x + y + z >= 4.
	model minimize: x squared + (2 * y squared) + (3 * z squared) + (x * y).
	solution := model solve.
	self assert: solution isOptimal.
	self assert: solution goal isNear: 336 / 31.
	self assert: (solution at: x) isNear: 72 / 31.
	self assert: (solution at: y) isNear: 24 / 31.
	self assert: (solution shadowPriceOf: sum) isNear: 168 / 31
]

{ #category : 'tests' }
HiGHSResultTest >> testQuadraticMaximum [

	| x solution |
	x := model variable: 'x'.
	model maximize: 4 * x - x squared + 1.
	solution := model solve.
	self assert: solution goal isNear: 5.
	self assert: (solution at: x) isNear: 2
]

{ #category : 'tests' }
HiGHSResultTest >> testSemicontinuous [

	| x y need solution |
	x := model semicontinuous: 'x' from: 3 to: 10.
	y := model variable: 'y' from: 0 to: 2.
	need := model subjectTo: x + y >= 2.5.
	model minimize: x + (1.1 * y).
	solution := model solve.
	self assert: (solution at: x) equals: 3.
	self assert: (solution at: y) equals: 0.
	need rightSide: 1.
	solution := model solve.
	self assert: (solution at: x) equals: 0.
	self assert: (solution at: y) equals: 1
]

{ #category : 'tests' }
HiGHSResultTest >> testSemiinteger [

	| x solution |
	x := model semiinteger: 'x' from: 3 to: 10.
	model subjectTo: 2 * x >= 7.
	model minimize: x.
	solution := model solve.
	self assert: (solution at: x) equals: 4.
	self assert: (solution at: x) isInteger
]

{ #category : 'tests' }
HiGHSResultTest >> testShadowPricesOfAMaximum [

	| x y first second solution |
	x := model variable: 'x' from: 0.
	y := model variable: 'y' from: 0.
	first := model subjectTo: x + y <= 4.
	second := model subjectTo: x + (3 * y) <= 6.
	model maximize: 3 * x + (2 * y).
	solution := model solve.
	self assert: solution goal equals: 12.
	self assert: (solution shadowPriceOf: first) equals: 3.
	self assert: (solution shadowPriceOf: second) equals: 0.
	self assert: (solution reducedCostOf: y) equals: -1.
	self assert: (solution slackOf: second) equals: 2.
	first rightSide: 5.
	self assert: model solve goal equals: 15
]

{ #category : 'tests' }
HiGHSResultTest >> testShadowPricesOfAMinimum [

	| x y need solution |
	x := model variable: 'x' from: 0.
	y := model variable: 'y' from: 1.
	need := model subjectTo: x + y >= 4.
	model minimize: 3 * x + (5 * y).
	solution := model solve.
	self assert: solution goal equals: 14.
	self assert: (solution shadowPriceOf: need) equals: 3.
	self assert: (solution reducedCostOf: y) equals: 2
]

{ #category : 'tests' }
HiGHSResultTest >> testSolutionStaysWhenTheModelChanges [

	| x y rule solution |
	x := model variable: 'x' from: 0 to: 5.
	y := model variable: 'y' from: 0 to: 5.
	rule := model subjectTo: x + y <= 7.
	model maximize: 2 * x + y.
	solution := model solve.
	model remove: x.
	model remove: rule.
	self assert: (solution at: x) equals: 5.
	self assert: (solution at: y) equals: 2.
	self assert: (solution slackOf: rule) equals: 0.
	self assert: (solution shadowPriceOf: rule) equals: 1
]

{ #category : 'tests' }
HiGHSResultTest >> testUnbounded [

	| x result |
	x := model variable: 'x' from: 0.
	model maximize: x.
	result := model solve.
	self assert: result class equals: HiGHSUnboundedResult.
	self assert: result isUnbounded.
	self deny: result isInfeasible
]

{ #category : 'tests' }
HiGHSResultTest >> testVariableThatIsTooNew [

	| x y solution |
	x := model variable: 'x' from: 0 to: 5.
	solution := model solve.
	y := model variable: 'y'.
	self assert: (solution at: x) equals: 0.
	self should: [ solution at: y ] raise: HiGHSAnswerError saying: 'The variable y was not in the model when it was solved'
]

{ #category : 'tests' }
HiGHSResultTest >> testWholeNumbersAreIntegers [

	| chairs tables wood hours solution |
	chairs := model integer: 'chairs' from: 0.
	tables := model integer: 'tables' from: 0.
	wood := model subjectTo: chairs + (3 * tables) <= 40 named: 'wood'.
	hours := model subjectTo: 2 * chairs + (4 * tables) <= 60 named: 'hours'.
	model maximize: 20 * chairs + (50 * tables).
	solution := model solve.
	self assert: solution isOptimal.
	self assert: solution class equals: HiGHSOptimalSolution.
	self assert: (solution at: chairs) equals: 10.
	self assert: (solution at: chairs) isInteger.
	self assert: solution goal equals: 700.
	self assert: solution gap equals: 0.
	self assert: (solution valueOf: chairs + tables) equals: 20.
	self assert: (solution slackOf: wood) isNear: 0.
	self assert: (solution activityOf: hours) isNear: 60.
	self assert: solution asDictionary associations equals: {
			('chairs' -> 10).
			('tables' -> 10) }.
	self deny: solution hasShadowPrices.
	self should: [ solution shadowPriceOf: wood ] raise: HiGHSAnswerError saying: 'whole'
]

{ #category : 'tests' }
HiGHSResultTest >> testWithoutGoal [

	| x solution |
	x := model variable: 'x' from: 0 to: 1.
	model subjectTo: 2 * x >= 1.
	solution := model solve.
	self assert: solution isOptimal.
	self assert: (solution at: x) >= 0.5
]

{ #category : 'tests' }
HiGHSResultTest >> testWithoutVariables [
	"HiGHS does not look at the constraints of such a model."

	| x |
	self assert: model solve isOptimal.
	x := model variable: 'x'.
	model subjectTo: x >= 1.
	model minimize: x + 3.
	model remove: x.
	self assert: model solve isInfeasible.
	model remove: model constraints first.
	self assert: model solve goal equals: 3
]

{ #category : 'tests' }
HiGHSResultTest >> testWrongQuadraticGoals [

	| x y |
	x := model variable: 'x' from: 0 to: 4.
	y := model variable: 'y' from: 0 to: 4.
	model minimize: x * y - x - y.
	self should: [ model solve ] raise: HiGHSSolveError saying: 'only when the goal is convex'.
	model maximize: x squared.
	self should: [ model solve ] raise: HiGHSSolveError saying: 'only when the goal is concave'.
	model minimize: x squared.
	x beWhole.
	self should: [ model solve ] raise: HiGHSModelError saying: 'Make the goal linear, or all variables continuous'.
	self deny: model isBusy.
	x beContinuous.
	self assert: model solve goal equals: 0
]
