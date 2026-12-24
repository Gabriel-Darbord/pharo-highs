"
I am a matrix multiplied by variables: one sum for each row. Compare me with a number for all rows, or with a collection that has one for each.

Instance variables:
- matrix: the HiGHSMatrix
- variables: a variable for each of its columns
"
Class {
	#name : 'HiGHSMatrixProduct',
	#superclass : 'Object',
	#instVars : [
		'matrix',
		'variables'
	],
	#category : 'HiGHS-Expressions',
	#package : 'HiGHS',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
HiGHSMatrixProduct class >> of: aMatrix and: variables [

	^ self new
		  setMatrix: aMatrix variables: variables;
		  yourself
]

{ #category : 'comparing' }
HiGHSMatrixProduct >> <= aNumberOrCollection [

	^ self between: Float infinity negated and: aNumberOrCollection
]

{ #category : 'comparing' }
HiGHSMatrixProduct >> >= aNumberOrCollection [

	^ self between: aNumberOrCollection and: Float infinity
]

{ #category : 'comparing' }
HiGHSMatrixProduct >> between: aNumberOrCollection and: anotherNumberOrCollection [

	^ HiGHSMatrixRelation
		  on: self
		  lower: (HiGHSMatrix numbers: aNumberOrCollection times: matrix rowCount)
		  upper: (HiGHSMatrix numbers: anotherNumberOrCollection times: matrix rowCount)
]

{ #category : 'comparing' }
HiGHSMatrixProduct >> equals: aNumberOrCollection [

	^ self between: aNumberOrCollection and: aNumberOrCollection
]

{ #category : 'accessing' }
HiGHSMatrixProduct >> matrix [

	^ matrix
]

{ #category : 'initialization' }
HiGHSMatrixProduct >> setMatrix: aMatrix variables: someVariables [

	matrix := aMatrix.
	variables := someVariables
]

{ #category : 'accessing' }
HiGHSMatrixProduct >> variables [

	^ variables
]
