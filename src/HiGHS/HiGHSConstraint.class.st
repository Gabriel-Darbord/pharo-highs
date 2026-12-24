"
I am a rule that the solution must respect: a sum of variables stays between two numbers. A model makes me from a relation. The variables are then all on the left, and the numbers on the right.

My numbers can change after a solution. The next one starts from the last, which is much faster than a new model.

Example:

	| model chairs wood |
	model := HiGHSModel new.
	chairs := model variable: 'chairs' from: 0.
	wood := model subjectTo: 2 * chairs + 5 <= 25 named: 'wood'.
	wood rightSide. ""20.0""
	model maximize: chairs.
	model solve at: chairs. ""10.0""
	wood rightSide: 30.
	model solve at: chairs ""15.0""

Instance variables:
- model: the model that holds me, or nil once it removed me
- index: my position among its constraints
- name: my name
- lower, upper: the smallest and the largest value of the sum, which can be infinite
- variables: the variables of the sum
- coefficients: the coefficient of each one
"
Class {
	#name : 'HiGHSConstraint',
	#superclass : 'Object',
	#instVars : [
		'model',
		'index',
		'name',
		'lower',
		'upper',
		'variables',
		'coefficients'
	],
	#category : 'HiGHS-Model',
	#package : 'HiGHS',
	#tag : 'Model'
}

{ #category : 'accessing' }
HiGHSConstraint >> at: aVariable [
	"The coefficient of a variable. It is zero when the variable is not in my sum."

	| position |
	position := variables identityIndexOf: aVariable.
	^ position = 0
		  ifTrue: [ 0 ]
		  ifFalse: [ coefficients at: position ]
]

{ #category : 'accessing' }
HiGHSConstraint >> at: aVariable put: aNumber [
	"Change the coefficient of a variable, which can be new in my sum."

	| position |
	self model
		changeWith: [
				self model
					checkVariable: aVariable;
					checkCoefficient: aNumber.
				position := variables identityIndexOf: aVariable.
				position = 0
					ifTrue: [
							variables := variables copyWith: aVariable.
							coefficients := coefficients copyWith: aNumber ]
					ifFalse: [ (coefficients := coefficients copy) at: position put: aNumber ] ]
		thenTell: [ :engine | engine changeCoefficientOf: aVariable in: self to: aNumber ].
	^ aNumber
]

{ #category : 'private' }
HiGHSConstraint >> beRemoved [

	self name.
	model := nil.
	index := nil
]

{ #category : 'accessing' }
HiGHSConstraint >> coefficients [

	^ coefficients
]

{ #category : 'private' }
HiGHSConstraint >> forgetVariables: aSet [

	| kept |
	(variables anySatisfy: [ :each | aSet includes: each ]) ifFalse: [ ^ self ].
	kept := (1 to: variables size) reject: [ :each | aSet includes: (variables at: each) ].
	variables := kept collect: [ :each | variables at: each ] as: Array.
	coefficients := kept collect: [ :each | coefficients at: each ] as: Array
]

{ #category : 'accessing' }
HiGHSConstraint >> index [
	"My position in the model. It changes when a constraint before me is removed."

	^ index
]

{ #category : 'private' }
HiGHSConstraint >> index: anInteger [

	index := anInteger
]

{ #category : 'testing' }
HiGHSConstraint >> isHiGHSConstraint [

	^ true
]

{ #category : 'private' }
HiGHSConstraint >> isIn: aModel [

	^ model == aModel
]

{ #category : 'accessing' }
HiGHSConstraint >> lower [

	^ lower
]

{ #category : 'changing' }
HiGHSConstraint >> lower: aNumber [

	self lower: aNumber upper: upper
]

{ #category : 'changing' }
HiGHSConstraint >> lower: aNumber upper: anotherNumber [

	self model
		changeWith: [
				self model checkLower: aNumber upper: anotherNumber.
				lower := aNumber.
				upper := anotherNumber ]
		thenTell: [ :engine | engine changeBoundsOfConstraint: self ]
]

{ #category : 'accessing' }
HiGHSConstraint >> model [

	^ model ifNil: [ HiGHSModelError signal: ('The constraint {1} was removed from its model' format: { name }) ]
]

{ #category : 'accessing' }
HiGHSConstraint >> name [
	"The name that the user gave me, or one that the model finds when it is needed."

	^ name ifNil: [ name := self model constraintNames newNameFor: self ]
]

{ #category : 'accessing' }
HiGHSConstraint >> name: aString [

	self model constraintNames rename: self from: name to: aString.
	name := aString
]

{ #category : 'printing' }
HiGHSConstraint >> printFormulaOn: aStream [

	self printFormulaOn: aStream from: lower to: upper
]

{ #category : 'printing' }
HiGHSConstraint >> printFormulaOn: aStream from: aNumber to: anotherNumber [

	(HiGHSFormulaWriter on: aStream)
		write: [ :writer | self variablesDo: [ :variable :coefficient | writer add: coefficient of: variable name ] ]
		from: aNumber
		to: anotherNumber
]

{ #category : 'printing' }
HiGHSConstraint >> printOn: aStream [

	aStream << self name << ': '.
	self printFormulaOn: aStream
]

{ #category : 'accessing' }
HiGHSConstraint >> relaxedLower [
	"A constraint is the same while variables may take broken numbers."

	^ lower
]

{ #category : 'private' }
HiGHSConstraint >> removeFrom: aModel [

	aModel removeConstraints: { self }
]

{ #category : 'accessing' }
HiGHSConstraint >> rightSide [
	"The number that my sum is compared with. A sum between two numbers has two: ask for lower and upper."

	lower = upper ifTrue: [ ^ upper ].
	lower isInfinite ifTrue: [ ^ upper ].
	upper isInfinite ifTrue: [ ^ lower ].
	self signalTwoSides
]

{ #category : 'changing' }
HiGHSConstraint >> rightSide: aNumber [

	lower = upper ifTrue: [ ^ self lower: aNumber upper: aNumber ].
	lower isInfinite ifTrue: [ ^ self upper: aNumber ].
	upper isInfinite ifTrue: [ ^ self lower: aNumber ].
	self signalTwoSides
]

{ #category : 'initialization' }
HiGHSConstraint >> setModel: aModel index: anInteger lower: aNumber upper: anotherNumber variables: anArray coefficients: anotherArray [

	model := aModel.
	index := anInteger.
	lower := aNumber.
	upper := anotherNumber.
	variables := anArray.
	coefficients := anotherArray
]

{ #category : 'private' }
HiGHSConstraint >> signalTwoSides [

	HiGHSModelError signal: ('{1} stays between two numbers: use lower and upper instead of rightSide' format: { self name })
]

{ #category : 'accessing' }
HiGHSConstraint >> upper [

	^ upper
]

{ #category : 'changing' }
HiGHSConstraint >> upper: aNumber [

	self lower: lower upper: aNumber
]

{ #category : 'evaluating' }
HiGHSConstraint >> valueWith: aBlock [
	"The value of my sum, when the block answers the value of each variable."

	| sum |
	sum := 0.
	self variablesDo: [ :variable :coefficient | sum := sum + (coefficient * (aBlock value: variable)) ].
	^ sum
]

{ #category : 'accessing' }
HiGHSConstraint >> variables [

	^ variables
]

{ #category : 'enumerating' }
HiGHSConstraint >> variablesDo: aBlock [
	"With each variable and its coefficient."

	variables with: coefficients do: aBlock
]
