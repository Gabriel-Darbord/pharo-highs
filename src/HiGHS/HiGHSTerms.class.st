"
I am what an expression comes to: each variable once with its coefficient, each product of two variables once with its coefficient, and one number. An expression adds its parts to me, and a model reads me.

I go through the parts with a list of those that are left, and not by recursion, so a sum of a million parts is no problem.

Example:

	| model x y |
	model := HiGHSModel new.
	x := model variable: 'x' from: 0 to: 10.
	y := model variable: 'y' from: 0 to: 10.
	(HiGHSTerms of: x + (3 * y) - x + 5) coefficients ""#(0 3)""

Instance variables:
- variables: the variables, in the order in which they were met
- coefficients: the coefficient of each one
- positions: a dictionary from a variable to its index, only when there are many
- products: a dictionary from a variable to a dictionary from a variable to a coefficient, or nil
- constant: the number
- pending: the parts to add, each followed by its factor
"
Class {
	#name : 'HiGHSTerms',
	#superclass : 'HiGHSExpression',
	#instVars : [
		'variables',
		'coefficients',
		'positions',
		'products',
		'constant',
		'pending'
	],
	#category : 'HiGHS-Expressions',
	#package : 'HiGHS',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
HiGHSTerms class >> of: anExpression [

	^ self new
		  add: anExpression;
		  yourself
]

{ #category : 'adding' }
HiGHSTerms >> add: anExpression [

	| factor |
	self put: anExpression times: 1.
	[ pending isEmpty ] whileFalse: [
			factor := pending removeLast.
			pending removeLast addTo: self times: factor ]
]

{ #category : 'private' }
HiGHSTerms >> addAll: aTerms times: aNumber [

	aTerms variablesDo: [ :variable :coefficient | self addVariable: variable times: coefficient * aNumber ].
	aTerms productsDo: [ :variable :other :coefficient | self addProduct: variable and: other times: coefficient * aNumber ].
	self addConstant: aTerms constant * aNumber
]

{ #category : 'adding' }
HiGHSTerms >> addConstant: aNumber [

	constant := constant + aNumber
]

{ #category : 'private' }
HiGHSTerms >> addProduct: aVariable and: anotherVariable times: aNumber [
	"The product of two variables is the same in both orders: the first in the model comes first."

	| first second others |
	aVariable index <= anotherVariable index
		ifTrue: [
				first := aVariable.
				second := anotherVariable ]
		ifFalse: [
				first := anotherVariable.
				second := aVariable ].
	products ifNil: [ products := OrderedDictionary new ].
	others := products at: first ifAbsentPut: [ OrderedDictionary new ].
	others at: second put: (others at: second ifAbsent: 0) + aNumber
]

{ #category : 'adding' }
HiGHSTerms >> addProductOf: aTerms and: otherTerms times: aNumber [

	aTerms isConstant ifTrue: [ ^ self addAll: otherTerms times: aTerms constant * aNumber ].
	otherTerms isConstant ifTrue: [ ^ self addAll: aTerms times: otherTerms constant * aNumber ].
	(aTerms isLinear and: [ otherTerms isLinear ]) ifFalse: [ HiGHSModelError signal: 'HiGHS has no products of three variables' ].
	aTerms variablesDo: [ :variable :coefficient |
			otherTerms variablesDo: [ :other :otherCoefficient |
				self addProduct: variable and: other times: coefficient * otherCoefficient * aNumber ].
			self addVariable: variable times: coefficient * otherTerms constant * aNumber ].
	otherTerms variablesDo: [ :variable :coefficient | self addVariable: variable times: coefficient * aTerms constant * aNumber ].
	self addConstant: aTerms constant * otherTerms constant * aNumber
]

{ #category : 'private' }
HiGHSTerms >> addTo: aTerms times: aNumber [

	aTerms addAll: self times: aNumber
]

{ #category : 'adding' }
HiGHSTerms >> addVariable: aVariable times: aNumber [

	| position |
	position := self positionOf: aVariable.
	position = 0 ifFalse: [ ^ coefficients at: position put: (coefficients at: position) + aNumber ].
	variables addLast: aVariable.
	coefficients addLast: aNumber.
	positions ifNotNil: [ positions at: aVariable put: variables size ]
]

{ #category : 'enumerating' }
HiGHSTerms >> allVariablesDo: aBlock [

	variables do: aBlock.
	self productsDo: [ :first :second :coefficient |
			aBlock value: first.
			aBlock value: second ]
]

{ #category : 'accessing' }
HiGHSTerms >> coefficients [

	^ coefficients asArray
]

{ #category : 'accessing' }
HiGHSTerms >> constant [

	^ constant
]

{ #category : 'initialization' }
HiGHSTerms >> initialize [

	super initialize.
	variables := OrderedCollection new.
	coefficients := OrderedCollection new.
	pending := OrderedCollection new.
	constant := 0
]

{ #category : 'testing' }
HiGHSTerms >> isConstant [

	^ products isNil and: [ variables isEmpty ]
]

{ #category : 'testing' }
HiGHSTerms >> isLinear [

	^ products isNil
]

{ #category : 'private' }
HiGHSTerms >> positionOf: aVariable [
	"Its index, or 0. Looking through a few variables is faster than a dictionary."

	positions ifNotNil: [ ^ positions at: aVariable ifAbsent: 0 ].
	1 to: variables size do: [ :index | (variables at: index) == aVariable ifTrue: [ ^ index ] ].
	variables size >= 16 ifTrue: [
			positions := IdentityDictionary new.
			variables withIndexDo: [ :each :index | positions at: each put: index ] ].
	^ 0
]

{ #category : 'printing' }
HiGHSTerms >> printOn: aStream [

	(HiGHSFormulaWriter on: aStream)
		write: self;
		add: constant;
		end
]

{ #category : 'accessing' }
HiGHSTerms >> productTerms [
	"My products alone, or nil when there are none."

	| terms |
	products ifNil: [ ^ nil ].
	terms := self class new.
	self productsDo: [ :first :second :coefficient |
		coefficient = 0 ifFalse: [ terms addProduct: first and: second times: coefficient ] ].
	^ terms isLinear ifTrue: [ nil ] ifFalse: [ terms ]
]

{ #category : 'enumerating' }
HiGHSTerms >> productsDo: aBlock [
	"With the two variables of each product and its coefficient."

	products ifNotNil: [
			products keysAndValuesDo: [ :first :others |
				others keysAndValuesDo: [ :second :coefficient | aBlock value: first value: second value: coefficient ] ] ]
]

{ #category : 'adding' }
HiGHSTerms >> put: anExpression times: aNumber [
	"Keep a part for later."

	pending
		addLast: anExpression;
		addLast: aNumber
]

{ #category : 'evaluating' }
HiGHSTerms >> valueWith: aBlock [
	"My value, when the block answers the value of each variable."

	| sum |
	sum := constant.
	self variablesDo: [ :variable :coefficient | sum := sum + (coefficient * (aBlock value: variable)) ].
	self productsDo: [ :first :second :coefficient | sum := sum + (coefficient * (aBlock value: first) * (aBlock value: second)) ].
	^ sum
]

{ #category : 'accessing' }
HiGHSTerms >> variables [

	^ variables asArray
]

{ #category : 'enumerating' }
HiGHSTerms >> variablesDo: aBlock [
	"With each variable and its coefficient, also when it is zero."

	variables with: coefficients do: aBlock
]

{ #category : 'accessing' }
HiGHSTerms >> withoutVariables: aSet [

	| terms |
	terms := self class new.
	self variablesDo: [ :variable :coefficient |
		(aSet includes: variable) ifFalse: [ terms addVariable: variable times: coefficient ] ].
	self productsDo: [ :first :second :coefficient |
		((aSet includes: first) or: [ aSet includes: second ]) ifFalse: [ terms addProduct: first and: second times: coefficient ] ].
	terms addConstant: constant.
	^ terms
]

{ #category : 'printing' }
HiGHSTerms >> writeOn: aWriter [
	"Write all but the constant."

	self productsDo: [ :first :second :coefficient |
			aWriter add: coefficient of: (first == second
					 ifTrue: [ '{1}^2' format: { first name } ]
					 ifFalse: [
							 '{1} * {2}' format: {
									 first name.
									 second name } ]) ].
	self variablesDo: [ :variable :coefficient | aWriter add: coefficient of: variable name ]
]
