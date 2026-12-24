"
I am a number that the solver chooses: how many chairs to make, or whether a lorry leaves. A model makes me. I am also an expression, so I can be added, multiplied by a number and compared.

My bounds, my kind and my cost can change after a solution. The next one starts from the last, which is much faster than a new model.

Example:

	| model chairs |
	model := HiGHSModel new.
	chairs := model integer: 'chairs' from: 0 to: 12.
	model maximize: 20 * chairs.
	model solve at: chairs. ""12""
	chairs upper: 10.
	model solve at: chairs ""10""

Instance variables:
- model: the model that made me, or nil once it removed me
- index: my position among its variables
- name: my name
- kind: which values I can take between my bounds
- lower, upper: my bounds, which can be infinite
- cost: my coefficient in the goal
"
Class {
	#name : 'HiGHSVariable',
	#superclass : 'HiGHSExpression',
	#instVars : [
		'model',
		'index',
		'name',
		'kind',
		'lower',
		'upper',
		'cost'
	],
	#category : 'HiGHS-Model',
	#package : 'HiGHS',
	#tag : 'Model'
}

{ #category : 'private' }
HiGHSVariable >> addTo: aTerms times: aNumber [

	aTerms addVariable: self times: aNumber
]

{ #category : 'changing' }
HiGHSVariable >> beContinuous [
	"Take any number from now on. A model whose whole-number variables became continuous is called its relaxation: it is easier, and its goal is at least as good."

	self setKind: (HiGHSVariableKind whole: false semi: kind isSemi) lower: lower upper: upper
]

{ #category : 'private' }
HiGHSVariable >> beRemoved [

	self name.
	model := nil.
	index := nil
]

{ #category : 'changing' }
HiGHSVariable >> beWhole [
	"Take only whole numbers from now on."

	self setKind: (HiGHSVariableKind whole: true semi: kind isSemi) lower: lower upper: upper
]

{ #category : 'accessing' }
HiGHSVariable >> cost [
	"My coefficient in the goal. The products of a quadratic goal are not part of it."

	^ cost
]

{ #category : 'changing' }
HiGHSVariable >> cost: aNumber [
	"Change my coefficient in the goal."

	self model
		changeWith: [
				self model checkCoefficient: aNumber.
				cost := aNumber ]
		thenTell: [ :engine | engine changeCostOf: self ]
]

{ #category : 'changing' }
HiGHSVariable >> fix: aNumber [
	"Let me have only this value."

	self lower: aNumber upper: aNumber
]

{ #category : 'accessing' }
HiGHSVariable >> index [
	"My position in the model. It changes when a variable before me is removed."

	^ index
]

{ #category : 'private' }
HiGHSVariable >> index: anInteger [

	index := anInteger
]

{ #category : 'testing' }
HiGHSVariable >> isBinary [
	"Whether I say yes or no: 1 or 0."

	^ kind isWhole and: [ lower = 0 and: [ upper = 1 ] ]
]

{ #category : 'testing' }
HiGHSVariable >> isHiGHSConstraint [

	^ false
]

{ #category : 'private' }
HiGHSVariable >> isIn: aModel [

	^ model == aModel
]

{ #category : 'testing' }
HiGHSVariable >> isWhole [

	^ kind isWhole
]

{ #category : 'accessing' }
HiGHSVariable >> kind [

	^ kind
]

{ #category : 'accessing' }
HiGHSVariable >> lower [

	^ lower
]

{ #category : 'changing' }
HiGHSVariable >> lower: aNumber [

	self lower: aNumber upper: upper
]

{ #category : 'changing' }
HiGHSVariable >> lower: aNumber upper: anotherNumber [

	self setKind: kind lower: aNumber upper: anotherNumber
]

{ #category : 'accessing' }
HiGHSVariable >> model [

	^ model ifNil: [ HiGHSModelError signal: ('The variable {1} was removed from its model' format: { name }) ]
]

{ #category : 'accessing' }
HiGHSVariable >> name [
	"The name that the user gave me, or one that the model finds when it is needed."

	^ name ifNil: [ name := self model variableNames newNameFor: self ]
]

{ #category : 'accessing' }
HiGHSVariable >> name: aString [

	self model variableNames rename: self from: name to: aString.
	name := aString
]

{ #category : 'printing' }
HiGHSVariable >> printDomainOn: aStream [
	"Which values I can take: 0 <= chairs <= 12, whole."

	self printFormulaOn: aStream from: lower to: upper.
	kind isSemi ifTrue: [ aStream << ', or 0' ].
	kind isWhole ifTrue: [ aStream << ', whole' ]
]

{ #category : 'printing' }
HiGHSVariable >> printFormulaOn: aStream from: aNumber to: anotherNumber [

	(HiGHSFormulaWriter on: aStream) write: [ :writer | writer add: 1 of: self name ] from: aNumber to: anotherNumber
]

{ #category : 'printing' }
HiGHSVariable >> printOn: aStream [

	aStream nextPutAll: self name
]

{ #category : 'accessing' }
HiGHSVariable >> relaxedLower [
	"The smallest value that I can take when I need not jump from zero to my lower bound."

	^ kind isSemi
		  ifTrue: [ lower min: 0 ]
		  ifFalse: [ lower ]
]

{ #category : 'private' }
HiGHSVariable >> removeFrom: aModel [

	aModel removeVariables: { self }
]

{ #category : 'private' }
HiGHSVariable >> setCost: aNumber [
	"The model changes the whole goal, and tells its engine once."

	cost := aNumber
]

{ #category : 'private' }
HiGHSVariable >> setKind: aKind lower: aNumber upper: anotherNumber [

	| kindChanges |
	kindChanges := kind ~~ aKind.
	self model
		changeWith: [
				self model checkLower: aNumber upper: anotherNumber.
				aKind checkFrom: aNumber to: anotherNumber.
				kind := aKind.
				lower := aNumber.
				upper := anotherNumber ]
		thenTell: [ :engine |
				engine changeBoundsOf: self.
				kindChanges ifTrue: [ engine changeKindOf: self ] ]
]

{ #category : 'initialization' }
HiGHSVariable >> setModel: aModel index: anInteger kind: aKind lower: aNumber upper: anotherNumber [

	model := aModel.
	index := anInteger.
	kind := aKind.
	lower := aNumber.
	upper := anotherNumber.
	cost := 0
]

{ #category : 'accessing' }
HiGHSVariable >> upper [

	^ upper
]

{ #category : 'changing' }
HiGHSVariable >> upper: aNumber [

	self lower: lower upper: aNumber
]
