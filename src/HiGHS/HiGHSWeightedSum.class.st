"
I am the sum of expressions, each multiplied by its own number.

Example:

	| model x y |
	model := HiGHSModel new.
	x := model variable: 'x' from: 0 to: 10.
	y := model variable: 'y' from: 0 to: 10.
	HiGHSExpression sumOf: { x. y } times: #( 3 2 ) ""3 x + 2 y""

Instance variables:
- expressions: the expressions, which are most often variables
- coefficients: a number for each one
"
Class {
	#name : 'HiGHSWeightedSum',
	#superclass : 'HiGHSExpression',
	#instVars : [
		'expressions',
		'coefficients'
	],
	#category : 'HiGHS-Expressions',
	#package : 'HiGHS',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
HiGHSWeightedSum class >> of: aCollection times: numbers [

	^ self new
		  setExpressions: (aCollection collect: [ :each | each asHiGHSExpression ] as: Array)
		  coefficients: (HiGHSMatrix numbers: numbers times: aCollection size) asArray;
		  yourself
]

{ #category : 'private' }
HiGHSWeightedSum >> addTo: aTerms times: aNumber [
	"The last one put is the first one taken, so I begin with the last: the variables keep the order in which they were written."

	expressions size to: 1 by: -1 do: [ :index | aTerms put: (expressions at: index) times: (coefficients at: index) * aNumber ]
]

{ #category : 'initialization' }
HiGHSWeightedSum >> setExpressions: anArray coefficients: anotherArray [

	expressions := anArray.
	coefficients := anotherArray
]
