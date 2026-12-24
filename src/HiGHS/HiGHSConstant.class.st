"
I am a number used as an expression.

Example:

	5 asHiGHSExpression

Instance variables:
- number: the number
"
Class {
	#name : 'HiGHSConstant',
	#superclass : 'HiGHSExpression',
	#instVars : [
		'number'
	],
	#category : 'HiGHS-Expressions',
	#package : 'HiGHS',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
HiGHSConstant class >> on: aNumber [

	^ self new
		  number: aNumber;
		  yourself
]

{ #category : 'arithmetic' }
HiGHSConstant >> * aNumberOrExpression [

	^ number multiplyHiGHSExpression: aNumberOrExpression asHiGHSExpression
]

{ #category : 'comparing' }
HiGHSConstant >> <= aNumberOrExpression [
	"5 <= x is x >= 5: so the constraint reads as it was meant, and its right side is 5."

	^ HiGHSRelation on: aNumberOrExpression asHiGHSExpression - self lower: 0 upper: Float infinity
]

{ #category : 'comparing' }
HiGHSConstant >> >= aNumberOrExpression [
	"5 >= x is x <= 5: so the constraint reads as it was meant, and its right side is 5."

	^ HiGHSRelation on: aNumberOrExpression asHiGHSExpression - self lower: Float infinity negated upper: 0
]

{ #category : 'private' }
HiGHSConstant >> addTo: aTerms times: aNumber [

	aTerms addConstant: number * aNumber
]

{ #category : 'private' }
HiGHSConstant >> divideHiGHSExpression: anExpression [

	^ HiGHSMultiple of: anExpression times: 1 / number
]

{ #category : 'private' }
HiGHSConstant >> multiplyHiGHSExpression: anExpression [

	^ number multiplyHiGHSExpression: anExpression
]

{ #category : 'initialization' }
HiGHSConstant >> number: aNumber [

	number := aNumber
]
