"
I give a value to each variable of a model. I stay as I am when the model changes later.

Example:

	| model chairs point |
	model := HiGHSModel new.
	chairs := model integer: 'chairs' from: 0 to: 10.
	model maximize: chairs.
	point := model solve point.
	point at: chairs. ""10""
	point valueOf: 20 * chairs + 5 ""205""

HiGHS computes with rounded numbers, so a whole-number variable can come back as 2.9999999999. I answer 3 then, and #rawAt: answers the number that HiGHS gave.

Instance variables:
- variables: the variables of the model when I was made, in its order
- numbers: a HiGHSFloatBuffer with the value of each one
- wholes: for each variable, whether it took whole values only, or nil when none did
"
Class {
	#name : 'HiGHSPoint',
	#superclass : 'Object',
	#instVars : [
		'variables',
		'numbers',
		'wholes'
	],
	#category : 'HiGHS-Results',
	#package : 'HiGHS',
	#tag : 'Results'
}

{ #category : 'instance creation' }
HiGHSPoint class >> positionOf: anObject in: anArray [
	"The position that a variable or constraint had when the array was made, or 0. Most often it still has it."

	| index |
	index := anObject index.
	(index isNotNil and: [ index <= anArray size and: [ (anArray at: index) == anObject ] ]) ifTrue: [ ^ index ].
	^ anArray identityIndexOf: anObject
]

{ #category : 'instance creation' }
HiGHSPoint class >> variables: anArray numbers: aBuffer [

	^ self new
		  setVariables: anArray numbers: aBuffer;
		  yourself
]

{ #category : 'converting' }
HiGHSPoint >> asDictionary [
	"From the name of each variable to its value."

	| dictionary |
	dictionary := OrderedDictionary new.
	self keysAndValuesDo: [ :variable :value | dictionary at: variable name put: value ].
	^ dictionary
]

{ #category : 'accessing' }
HiGHSPoint >> at: aVariable [
	"The value of a variable: an Integer when it takes whole values, a Float otherwise."

	^ self valueAt: (self positionOf: aVariable)
]

{ #category : 'testing' }
HiGHSPoint >> hasWholeNumbers [

	^ wholes isNotNil or: [ variables anySatisfy: [ :each | each kind isSemi ] ]
]

{ #category : 'testing' }
HiGHSPoint >> includes: aVariable [

	^ (self class positionOf: aVariable in: variables) > 0
]

{ #category : 'enumerating' }
HiGHSPoint >> keysAndValuesDo: aBlock [
	"With each variable and its value."

	variables withIndexDo: [ :each :index | aBlock value: each value: (self valueAt: index) ]
]

{ #category : 'accessing' }
HiGHSPoint >> nonZeros [
	"An array of associations from a variable to its value, for the variables that are not zero: what is made, bought or sent."

	^ Array streamContents: [ :stream |
		  self keysAndValuesDo: [ :variable :value | value = 0 ifFalse: [ stream nextPut: variable -> value ] ] ]
]

{ #category : 'accessing' }
HiGHSPoint >> point [
	"A solution answers its point, and I am one."

	^ self
]

{ #category : 'private' }
HiGHSPoint >> positionOf: aVariable [

	| position |
	position := self class positionOf: aVariable in: variables.
	position = 0 ifTrue: [
		HiGHSAnswerError signal: ('The variable {1} was not in the model when it was solved' format: { aVariable name }) ].
	^ position
]

{ #category : 'printing' }
HiGHSPoint >> printOn: aStream [

	| associations |
	associations := self nonZeros.
	aStream << 'a ' << self class name << ' ('.
	(associations first: (associations size min: 10))
		do: [ :each | aStream << each key name << ' = ' << (HiGHSFormulaWriter stringOf: each value) ]
		separatedBy: [ aStream << ', ' ].
	associations size > 10 ifTrue: [ aStream << ', ...' ].
	aStream << ')'
]

{ #category : 'accessing' }
HiGHSPoint >> rawAt: aVariable [
	"The value as HiGHS computed it."

	^ numbers at: (self positionOf: aVariable)
]

{ #category : 'initialization' }
HiGHSPoint >> setVariables: anArray numbers: aBuffer [

	variables := anArray.
	numbers := aBuffer.
	wholes := (variables anySatisfy: [ :each | each isWhole ]) ifTrue: [ variables collect: [ :each | each isWhole ] ]
]

{ #category : 'private' }
HiGHSPoint >> valueAt: anInteger [

	| number |
	number := numbers at: anInteger.
	^ (wholes isNotNil and: [ wholes at: anInteger ])
		  ifTrue: [ number rounded ]
		  ifFalse: [ number ]
]

{ #category : 'accessing' }
HiGHSPoint >> valueOf: anExpression [
	"The value of a variable, a sum or a goal."

	^ anExpression asHiGHSExpression terms valueWith: [ :each | self at: each ]
]

{ #category : 'accessing' }
HiGHSPoint >> variables [

	^ variables
]
