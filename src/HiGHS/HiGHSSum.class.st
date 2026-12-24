"
I am the sum of any number of expressions, also of none.

Example:

	| model x y |
	model := HiGHSModel new.
	x := model variable: 'x' from: 0 to: 10.
	y := model variable: 'y' from: 0 to: 10.
	HiGHSExpression sum: { x. 2 * y. 5 } ""x + 2 y + 5""

Instance variables:
- parts: the expressions
"
Class {
	#name : 'HiGHSSum',
	#superclass : 'HiGHSExpression',
	#instVars : [
		'parts'
	],
	#category : 'HiGHS-Expressions',
	#package : 'HiGHS',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
HiGHSSum class >> parts: anArray [

	^ self new
		  parts: anArray;
		  yourself
]

{ #category : 'private' }
HiGHSSum >> addTo: aTerms times: aNumber [
	"The last one put is the first one taken, so I begin with the last: the variables keep the order in which they were written."

	parts reverseDo: [ :each | aTerms put: each times: aNumber ]
]

{ #category : 'initialization' }
HiGHSSum >> parts: anArray [

	parts := anArray
]
