"
I say that an expression stays between two numbers. I am what `<=`, `>=`, `equals:` and `between:and:` answer when they are sent to an expression. I am not yet part of a model: `HiGHSModel>>subjectTo:` makes a constraint of me.

Example:

	| model chairs tables |
	model := HiGHSModel new.
	chairs := model integer: 'chairs' from: 0.
	tables := model integer: 'tables' from: 0.
	model subjectTo: chairs + (3 * tables) <= 40 ""c1: chairs + 3 tables <= 40""

Instance variables:
- expression: the expression
- lower: its smallest value, or negative infinity
- upper: its largest value, or infinity
"
Class {
	#name : 'HiGHSRelation',
	#superclass : 'Object',
	#instVars : [
		'expression',
		'lower',
		'upper'
	],
	#category : 'HiGHS-Expressions',
	#package : 'HiGHS',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
HiGHSRelation class >> on: anExpression lower: aNumber upper: anotherNumber [

	^ self new
		  setExpression: anExpression lower: aNumber upper: anotherNumber;
		  yourself
]

{ #category : 'converting' }
HiGHSRelation >> addTo: aModel named: aString [
	"Answer a new constraint of the model. The numbers of my expression go to the right side."

	| terms |
	terms := expression terms.
	terms isLinear ifFalse: [
			HiGHSModelError signal:
				('HiGHS has no constraints with products of variables: {1}. Note that Pharo reads 2 * x + 3 * y as (2 * x + 3) * y: write 2 * x + (3 * y).'
					 format: { self }) ].
	^ aModel
		  addConstraintOf: terms
		  from: lower - terms constant
		  to: upper - terms constant
		  named: aString
]

{ #category : 'accessing' }
HiGHSRelation >> not [

	HiGHSModelError signal:
		'The opposite of a relation is a strict inequality, which HiGHS does not have. A yes-or-no variable can choose between two constraints.'
]

{ #category : 'printing' }
HiGHSRelation >> printOn: aStream [

	| terms |
	terms := expression terms.
	(HiGHSFormulaWriter on: aStream) write: [ :writer | writer write: terms ] from: lower - terms constant to: upper - terms constant
]

{ #category : 'initialization' }
HiGHSRelation >> setExpression: anExpression lower: aNumber upper: anotherNumber [

	expression := anExpression.
	lower := aNumber.
	upper := anotherNumber
]
