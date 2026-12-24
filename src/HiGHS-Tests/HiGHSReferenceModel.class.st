"
I am one of the random models that scripts/random_models.py wrote, with the answers of Python. I build it with the messages of this library, and compare an answer with those of Python and with the rules of the model.

The rules are checked with fractions, which are never rounded, so the only rounded numbers are those of HiGHS. HiGHS says that it lets a rule be broken by 0.0000001, and by 0.000001 in a model with whole numbers. I allow 0.000001 for both.

Instance variables:
- description: a dictionary with the numbers of the model and the answers. The script says what each key means
- model: the HiGHSModel
- variables: its variables
"
Class {
	#name : 'HiGHSReferenceModel',
	#superclass : 'Object',
	#instVars : [
		'description',
		'model',
		'variables'
	],
	#category : 'HiGHS-Tests-References',
	#package : 'HiGHS-Tests',
	#tag : 'References'
}

{ #category : 'instance creation' }
HiGHSReferenceModel class >> on: aDictionary [

	^ self new
		  setDescription: aDictionary;
		  yourself
]

{ #category : 'private' }
HiGHSReferenceModel >> addBrokenRulesOf: aSolution to: problems [

	| violation |
	violation := self largestViolationOf: aSolution.
	violation > self tolerance ifTrue: [ problems add: ('A rule is broken by {1}' format: { violation asFloat }) ].
	variables do: [ :each |
		(each isWhole and: [ (aSolution at: each) isInteger not ]) ifTrue: [ problems add: ('{1} is not whole' format: { each name }) ] ]
]

{ #category : 'private' }
HiGHSReferenceModel >> addProblemsWithGoalOf: aSolution to: problems [

	| goal exact |
	goal := description at: 'goal'.
	(goal isNotNil and: [ self is: aSolution goal near: goal ]) ifFalse: [
			problems add: ('The goal is {1}, and that of Python {2}' format: {
						 aSolution goal.
						 goal }) ].
	exact := self exactGoalOf: aSolution.
	(self is: aSolution goal near: exact) ifFalse: [
			problems add: ('The goal is {1}, and the values give {2}' format: {
						 aSolution goal.
						 exact asFloat }) ]
]

{ #category : 'private' }
HiGHSReferenceModel >> buildGoal [

	| goal |
	goal := (self sumOf: self costs) + (description at: 'offset').
	(description at: 'products') do: [ :each |
		goal := goal + (each third * (variables at: each first + 1) * (variables at: each second + 1)) ].
	(description at: 'sense') = 1
		ifTrue: [ model minimize: goal ]
		ifFalse: [ model maximize: goal ]
]

{ #category : 'building' }
HiGHSReferenceModel >> buildRowByRow [
	"Each kind of relation is used, with numbers and variables on both sides."

	self buildVariables.
	self rows withIndexDo: [ :row :index | model subjectTo: (self relationFor: row plain: index odd) ].
	self buildGoal
]

{ #category : 'private' }
HiGHSReferenceModel >> buildVariables [

	model := HiGHSModel new.
	model options
		relativeGap: 0;
		absoluteGap: 0.
	variables := (description at: 'variables') collectWithIndex: [ :each :index |
			             | kind |
			             kind := #( #variable:from:to: #integer:from:to: #semicontinuous:from:to: #semiinteger:from:to: ) at:
				                     each first + 1.
			             model perform: kind withArguments: {
					             ('x' , index printString).
					             (self lowerOf: each at: 2).
					             (self upperOf: each at: 3) } ]
]

{ #category : 'building' }
HiGHSReferenceModel >> buildWithMatrix [

	| matrix |
	self buildVariables.
	matrix := HiGHSMatrix columns: variables size.
	self rows do: [ :row | matrix addRow: row third ].
	self rows ifNotEmpty: [
			model subjectTo: (matrix * variables
					 between: (self rows collect: [ :row | self lowerOf: row at: 1 ])
					 and: (self rows collect: [ :row | self upperOf: row at: 2 ])) ].
	self buildGoal
]

{ #category : 'accessing' }
HiGHSReferenceModel >> costs [

	^ (description at: 'variables') collect: [ :each | each fourth ]
]

{ #category : 'private' }
HiGHSReferenceModel >> exactGoalOf: aSolution [

	| values goal |
	values := self exactValuesOf: aSolution.
	goal := (description at: 'offset') asFraction + (self exactSumOf: self costs with: values).
	(description at: 'products') do: [ :each |
		goal := goal + (each third asFraction * (values at: each first + 1) * (values at: each second + 1)) ].
	^ goal
]

{ #category : 'private' }
HiGHSReferenceModel >> exactSumOf: someNumbers with: values [

	| sum |
	sum := 0.
	someNumbers with: values do: [ :number :value | sum := sum + (number asFraction * value) ].
	^ sum
]

{ #category : 'private' }
HiGHSReferenceModel >> exactValuesOf: aSolution [

	^ variables collect: [ :each | (aSolution rawAt: each) asFraction ]
]

{ #category : 'comparing' }
HiGHSReferenceModel >> is: aNumber near: anotherNumber [

	^ (aNumber - anotherNumber) abs <= (self tolerance * (anotherNumber abs max: 1))
]

{ #category : 'comparing' }
HiGHSReferenceModel >> largestViolationOf: aSolution [
	"By how much the rule that is broken most is broken, as a fraction. Zero when all are respected."

	| values largest |
	values := self exactValuesOf: aSolution.
	largest := 0.
	self rows do: [ :row |
		largest := largest max: (self violationOf: (self exactSumOf: row third with: values) from: row first to: row second) ].
	(description at: 'variables') with: values do: [ :each :value |
			| violation |
			violation := self violationOf: value from: each second to: each third.
			each first >= 2 ifTrue: [ violation := violation min: value abs ].
			each first odd ifTrue: [ violation := violation max: (value - value rounded) abs ].
			largest := largest max: violation ].
	^ largest
]

{ #category : 'private' }
HiGHSReferenceModel >> lowerOf: anArray at: anInteger [
	"Null stands for no bound."

	^ (anArray at: anInteger) ifNil: [ Float infinity negated ]
]

{ #category : 'accessing' }
HiGHSReferenceModel >> model [

	^ model
]

{ #category : 'comparing' }
HiGHSReferenceModel >> problemsWith: aResult [
	"What is wrong with an answer, in words. It is empty for a right one."

	| problems |
	problems := OrderedCollection new.
	(self statusOf: aResult) = (description at: 'status') ifFalse: [
			problems add: ('{1}, and Python says {2}' format: {
						 aResult explanation.
						 (description at: 'status') }) ].
	aResult ifSolution: [ :solution | self addProblemsWithGoalOf: solution to: problems ].
	description at: 'tried' ifPresent: [ :best |
			best isNil = aResult hasSolution ifTrue: [ problems add: 'Trying all the values says otherwise: ' , aResult explanation ].
			(best isNotNil and: [ aResult hasSolution and: [ (self is: aResult goal near: best) not ] ]) ifTrue: [
					problems add: ('The goal is {1}, and trying all the values gives {2}' format: {
								 aResult goal.
								 best }) ] ].
	aResult ifSolution: [ :solution | self addBrokenRulesOf: solution to: problems ].
	^ problems
]

{ #category : 'building' }
HiGHSReferenceModel >> relationFor: row plain: aBoolean [
	"A relation can be written in several ways, and the plain one is only one of them."

	| sum lower upper |
	sum := self sumOf: row third.
	lower := row first.
	upper := row second.
	lower ifNil: [
			^ aBoolean
				  ifTrue: [ sum <= upper ]
				  ifFalse: [ variables first >= (sum + variables first - upper) ] ].
	upper ifNil: [
			^ aBoolean
				  ifTrue: [ sum >= lower ]
				  ifFalse: [ sum negated <= lower negated ] ].
	^ lower = upper
		  ifTrue: [ sum equals: upper ]
		  ifFalse: [ sum between: lower and: upper ]
]

{ #category : 'accessing' }
HiGHSReferenceModel >> rows [

	^ description at: 'rows'
]

{ #category : 'initialization' }
HiGHSReferenceModel >> setDescription: aDictionary [

	description := aDictionary
]

{ #category : 'comparing' }
HiGHSReferenceModel >> statusOf: aResult [
	"In the words of Python."

	aResult isOptimal ifTrue: [ ^ 'Optimal' ].
	aResult isInfeasible ifTrue: [ ^ 'Infeasible' ].
	aResult isUnbounded ifTrue: [ ^ 'Unbounded' ].
	aResult isInfeasibleOrUnbounded ifTrue: [ ^ 'Primal infeasible or unbounded' ].
	^ aResult explanation
]

{ #category : 'private' }
HiGHSReferenceModel >> sumOf: someNumbers [
	"A long way to write a sum, on purpose."

	| sum |
	sum := 0 asHiGHSExpression.
	variables with: someNumbers do: [ :variable :number | sum := sum + (number * variable) ].
	^ sum
]

{ #category : 'accessing' }
HiGHSReferenceModel >> tolerance [

	^ 1 / 1000000
]

{ #category : 'private' }
HiGHSReferenceModel >> upperOf: anArray at: anInteger [

	^ (anArray at: anInteger) ifNil: [ Float infinity ]
]

{ #category : 'private' }
HiGHSReferenceModel >> violationOf: aNumber from: lower to: upper [
	"Nil stands for no limit."

	| violation |
	violation := 0.
	lower ifNotNil: [ violation := violation max: lower asFraction - aNumber ].
	upper ifNotNil: [ violation := violation max: aNumber - upper asFraction ].
	^ violation
]
