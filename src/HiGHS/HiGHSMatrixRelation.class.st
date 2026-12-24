"
I say between which numbers each row of a matrix product stays. `HiGHSModel>>subjectTo:` makes one constraint of each row and answers them in an array.

Instance variables:
- product: the HiGHSMatrixProduct
- lowers, uppers: the smallest and the largest value of each row
"
Class {
	#name : 'HiGHSMatrixRelation',
	#superclass : 'Object',
	#instVars : [
		'product',
		'lowers',
		'uppers'
	],
	#category : 'HiGHS-Expressions',
	#package : 'HiGHS',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
HiGHSMatrixRelation class >> on: aProduct lower: someNumbers upper: otherNumbers [

	^ self new
		  setProduct: aProduct lowers: someNumbers uppers: otherNumbers;
		  yourself
]

{ #category : 'converting' }
HiGHSMatrixRelation >> addTo: aModel named: aString [
	"Answer an array of new constraints. With a name, they are called name_1, name_2, and so on.
	All is checked before the first is added."

	| variables constraints |
	self checkIn: aModel.
	aString ifNotNil: [ 1 to: lowers size do: [ :index | aModel constraintNames check: (self name: aString at: index) ] ].
	variables := product variables.
	constraints := OrderedCollection new: lowers size.
	product matrix rowsDo: [ :columns :values |
			| row |
			row := constraints size + 1.
			constraints addLast: (aModel
					 addConstraintOf: (columns collect: [ :each | variables at: each ])
					 times: values
					 from: (lowers at: row)
					 to: (uppers at: row)) ].
	aString ifNotNil: [ constraints withIndexDo: [ :each :index | each name: (self name: aString at: index) ] ].
	^ constraints asArray
]

{ #category : 'private' }
HiGHSMatrixRelation >> checkIn: aModel [

	| variables |
	variables := product variables.
	variables do: [ :each | aModel checkVariable: each ].
	variables asIdentitySet size = variables size ifFalse: [
		HiGHSModelError signal: 'A matrix cannot be multiplied by the same variable more than once' ].
	lowers with: uppers do: [ :lower :upper | aModel checkLower: lower upper: upper ].
	product matrix rowsDo: [ :columns :values | values do: [ :each | aModel checkCoefficient: each ] ]
]

{ #category : 'private' }
HiGHSMatrixRelation >> name: aString at: anInteger [

	^ '{1}_{2}' format: {
			  aString.
			  anInteger }
]

{ #category : 'initialization' }
HiGHSMatrixRelation >> setProduct: aProduct lowers: someNumbers uppers: otherNumbers [

	product := aProduct.
	lowers := someNumbers.
	uppers := otherNumbers
]
