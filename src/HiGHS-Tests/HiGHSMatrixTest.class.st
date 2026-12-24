Class {
	#name : 'HiGHSMatrixTest',
	#superclass : 'HiGHSTestCase',
	#category : 'HiGHS-Tests-Model',
	#package : 'HiGHS-Tests',
	#tag : 'Model'
}

{ #category : 'tests' }
HiGHSMatrixTest >> testEquality [

	| variables solution |
	variables := model variables: 2 from: 0 to: Float infinity.
	model subjectTo: ((HiGHSMatrix rows: #( #( 1 1 ) #( 1 -1 ) )) * variables equals: #( 10 4 )).
	solution := model solve.
	self assert: (variables collect: [ :each | solution at: each ]) equals: #( 7.0 3.0 )
]

{ #category : 'tests' }
HiGHSMatrixTest >> testNothingIsAddedAfterAnError [

	| variables |
	variables := model variables: 2 from: 0 to: 1.
	self
		should: [
				model subjectTo: (HiGHSMatrix rows: {
							 #( 1 1 ).
							 {
								 1.
								 Float nan } }) * variables <= 3 ]
		raise: HiGHSModelError
		saying: 'A coefficient must be a number'.
	self
		should: [
				model subjectTo: (HiGHSMatrix rows: #( #( 1 1 ) )) * {
						variables first.
						variables first } <= 3 ]
		raise: HiGHSModelError
		saying: 'more than once'.
	self assertEmpty: model constraints
]

{ #category : 'tests' }
HiGHSMatrixTest >> testRowsBecomeConstraints [

	| variables constraints |
	variables := model variables: 3 from: 0 to: 10.
	constraints := model subjectTo: (HiGHSMatrix rows: #( #( 1 0 2 ) #( 0 3 0 ) )) * variables <= #( 4 5 ) named: 'row'.
	self assert: (constraints collect: [ :each | each printString ]) equals: #( 'row_1: x1 + 2 x3 <= 4' 'row_2: 3 x2 <= 5' ).
	self assert: (model constraintNamed: 'row_2') identicalTo: constraints second
]

{ #category : 'tests' }
HiGHSMatrixTest >> testSolvesLikeOrdinaryMessages [

	| variables other others solution |
	variables := model variables: 3 from: 0 to: #( 40 100 70 ).
	model subjectTo: (HiGHSMatrix rows: #( #( 1 2 1 ) #( 3 0 2 ) )) * variables <= #( 100 150 ).
	model maximize: (HiGHSExpression sumOf: variables times: #( 5 4 3 )).
	solution := model solve.
	other := HiGHSModel new.
	others := {
		          (other variable: 'a' from: 0 to: 40).
		          (other variable: 'b' from: 0 to: 100).
		          (other variable: 'c' from: 0 to: 70) }.
	other subjectTo: others first + (2 * others second) + others third <= 100.
	other subjectTo: 3 * others first + (2 * others third) <= 150.
	other maximize: 5 * others first + (4 * others second) + (3 * others third).
	self assert: solution goal equals: other solve goal
]

{ #category : 'tests' }
HiGHSMatrixTest >> testSparseRows [

	| variables matrix constraints |
	variables := model variables: 1000 from: 0 to: 10.
	matrix := HiGHSMatrix columns: 1000.
	matrix
		addRowWith: #( 2 1000 ) values: #( 1 -1 );
		addRowWith: #( 7 3 ) values: #( 1 2 ).
	self assert: matrix numberOfCoefficients equals: 4.
	constraints := model subjectTo: (matrix * variables between: -1 and: #( 0 8 )).
	self
		assert: (constraints collect: [ :each | each printString ])
		equals: #( 'c1: -1 <= x2 - x1000 <= 0' 'c2: -1 <= x7 + 2 x3 <= 8' )
]

{ #category : 'tests' }
HiGHSMatrixTest >> testWrongSizesAreErrors [

	| variables matrix |
	variables := model variables: 2 from: 0 to: 1.
	matrix := HiGHSMatrix rows: #( #( 1 1 ) #( 1 -1 ) ).
	self should: [ HiGHSMatrix rows: #( #( 1 1 ) #( 1 ) ) ] raise: HiGHSModelError saying: '2'.
	self
		should: [ matrix * (variables first: 1) ]
		raise: HiGHSModelError
		saying: 'This matrix has 2 columns, and there are 1 variables'.
	self should: [ matrix * variables <= #( 1 2 3 ) ] raise: HiGHSModelError saying: '3'.
	self should: [ matrix addRowWith: #( 3 ) values: #( 1 ) ] raise: HiGHSModelError saying: 'There is no column 3'.
	self should: [ matrix addRowWith: #( 1 ) values: #( 1 2 ) ] raise: HiGHSModelError saying: 'There are 1 columns and 2 values'.
	self should: [ matrix addRowWith: #( 2 1 2 ) values: #( 1 2 3 ) ] raise: HiGHSModelError saying: 'the same column twice'
]
