"
I am an expression multiplied by a number.

Instance variables:
- expression: the expression
- factor: the number
"
Class {
	#name : 'HiGHSMultiple',
	#superclass : 'HiGHSExpression',
	#instVars : [
		'expression',
		'factor'
	],
	#category : 'HiGHS-Expressions',
	#package : 'HiGHS',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
HiGHSMultiple class >> of: anExpression times: aNumber [

	^ self new
		  setExpression: anExpression factor: aNumber;
		  yourself
]

{ #category : 'private' }
HiGHSMultiple >> addTo: aTerms times: aNumber [

	aTerms put: expression times: factor * aNumber
]

{ #category : 'initialization' }
HiGHSMultiple >> setExpression: anExpression factor: aNumber [

	expression := anExpression.
	factor := aNumber
]
