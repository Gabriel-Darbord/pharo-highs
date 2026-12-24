"
I am a matrix of coefficients: one row for each constraint and one column for each variable. I keep only the coefficients that are not zero, so a large model stays small. Multiply me by the variables, compare the product with one number for each row, and give the relation to a model.

Example:

	| model x matrix |
	model := HiGHSModel new.
	x := model variables: 3 from: 0 to: 10.
	matrix := HiGHSMatrix rows: #( #( 1 2 0 ) #( 0 1 4 ) ).
	model subjectTo: matrix * x <= #( 10 20 ).
	model maximize: (HiGHSExpression sumOf: x times: #( 1 1 1 )).
	model solve goal ""14.5""

A large matrix is written row by row, with the columns that are not zero:

	(HiGHSMatrix columns: 100000)
		addRowWith: #( 1 700 99999 ) values: #( 1 -1 5 )

Instance variables:
- columnCount: how many columns I have
- starts: for each row, the position of its first coefficient, and then the position after the last one
- columns: the column of each coefficient, counted from 1
- values: each coefficient
"
Class {
	#name : 'HiGHSMatrix',
	#superclass : 'Object',
	#instVars : [
		'columnCount',
		'starts',
		'columns',
		'values'
	],
	#category : 'HiGHS-Expressions',
	#package : 'HiGHS',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
HiGHSMatrix class >> columns: anInteger [
	"A matrix without rows: add them with addRowWith:values:."

	^ self new
		  setColumnCount: anInteger;
		  yourself
]

{ #category : 'converting' }
HiGHSMatrix class >> numbers: aNumberOrCollection times: anInteger [
	"One number for each: the same for all, or those of a collection of the right size."

	aNumberOrCollection isCollection ifFalse: [ ^ Array new: anInteger withAll: aNumberOrCollection ].
	aNumberOrCollection size = anInteger ifTrue: [ ^ aNumberOrCollection ].
	HiGHSModelError signal: ('Here {1} numbers are needed, and not {2}' format: {
				 anInteger.
				 aNumberOrCollection size })
]

{ #category : 'instance creation' }
HiGHSMatrix class >> rows: aCollection [
	"A matrix from all its numbers: a collection of rows of the same size."

	| matrix |
	matrix := self columns: (aCollection ifEmpty: [ 0 ] ifNotEmpty: [ :rows | rows anyOne size ]).
	aCollection do: [ :each | matrix addRow: each ].
	^ matrix
]

{ #category : 'arithmetic' }
HiGHSMatrix >> * someVariables [
	"One sum for each row. Compare it, then give it to HiGHSModel>>subjectTo:."

	someVariables size = columnCount ifFalse: [
			HiGHSModelError signal: ('This matrix has {1} columns, and there are {2} variables' format: {
						 columnCount.
						 someVariables size }) ].
	^ HiGHSMatrixProduct of: self and: someVariables asArray
]

{ #category : 'adding' }
HiGHSMatrix >> addRow: aCollection [
	"Add a row from all its numbers."

	aCollection size = columnCount ifFalse: [
			HiGHSModelError signal: ('This matrix has {1} columns, and the row has {2} numbers' format: {
						 columnCount.
						 aCollection size }) ].
	aCollection withIndexDo: [ :each :index | each = 0 ifFalse: [ self addValue: each at: index ] ].
	starts addLast: values size + 1
]

{ #category : 'adding' }
HiGHSMatrix >> addRowWith: someColumns values: someValues [
	"Add a row from the numbers that are not zero: their columns, counted from 1, and their values."

	someColumns size = someValues size ifFalse: [
			HiGHSModelError signal: ('There are {1} columns and {2} values' format: {
						 someColumns size.
						 someValues size }) ].
	self checkColumns: someColumns.
	someColumns with: someValues do: [ :column :value | self addValue: value at: column ].
	starts addLast: values size + 1
]

{ #category : 'private' }
HiGHSMatrix >> addValue: aNumber at: anInteger [

	columns addLast: anInteger.
	values addLast: aNumber
]

{ #category : 'private' }
HiGHSMatrix >> checkColumns: someColumns [
	"HiGHS refuses a whole matrix when a row has the same column twice. When they go up, no set is needed to see it."

	| previous isAscending |
	previous := 0.
	isAscending := true.
	someColumns do: [ :each |
			(each between: 1 and: columnCount) ifFalse: [
					HiGHSModelError signal: ('There is no column {1} in a matrix of {2} columns' format: {
								 each.
								 columnCount }) ].
			isAscending := isAscending and: [ each > previous ].
			previous := each ].
	(isAscending or: [ someColumns asSet size = someColumns size ]) ifFalse: [
		HiGHSModelError signal: 'A row cannot have the same column twice' ]
]

{ #category : 'accessing' }
HiGHSMatrix >> columnCount [

	^ columnCount
]

{ #category : 'private' }
HiGHSMatrix >> copy: aCollection from: first to: last [

	| array |
	array := Array new: last - first + 1.
	first to: last do: [ :index | array at: index - first + 1 put: (aCollection at: index) ].
	^ array
]

{ #category : 'accessing' }
HiGHSMatrix >> numberOfCoefficients [
	"How many are not zero."

	^ values size
]

{ #category : 'printing' }
HiGHSMatrix >> printOn: aStream [

	super printOn: aStream.
	aStream << (' ({1} rows, {2} columns, {3} coefficients)' format: {
			 self rowCount.
			 columnCount.
			 self numberOfCoefficients })
]

{ #category : 'accessing' }
HiGHSMatrix >> rowCount [

	^ starts size - 1
]

{ #category : 'enumerating' }
HiGHSMatrix >> rowsDo: aBlock [
	"With the columns and the values of each row, as arrays."

	1 to: self rowCount do: [ :row |
			| first last |
			first := starts at: row.
			last := (starts at: row + 1) - 1.
			aBlock value: (self copy: columns from: first to: last) value: (self copy: values from: first to: last) ]
]

{ #category : 'initialization' }
HiGHSMatrix >> setColumnCount: anInteger [

	columnCount := anInteger.
	starts := OrderedCollection with: 1.
	columns := OrderedCollection new.
	values := OrderedCollection new
]
