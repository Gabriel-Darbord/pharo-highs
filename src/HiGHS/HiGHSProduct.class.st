"
I am the product of two expressions. Only a goal can hold products of two variables, and nothing can hold products of three.

Instance variables:
- left, right: the expressions
"
Class {
	#name : 'HiGHSProduct',
	#superclass : 'HiGHSExpression',
	#instVars : [
		'left',
		'right'
	],
	#category : 'HiGHS-Expressions',
	#package : 'HiGHS',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
HiGHSProduct class >> of: anExpression and: anotherExpression [

	^ self new
		  setLeft: anExpression right: anotherExpression;
		  yourself
]

{ #category : 'private' }
HiGHSProduct >> addTo: aTerms times: aNumber [

	aTerms addProductOf: left terms and: right terms times: aNumber
]

{ #category : 'initialization' }
HiGHSProduct >> setLeft: anExpression right: anotherExpression [

	left := anExpression.
	right := anotherExpression
]
