"
I fill an empty model of the image with one that HiGHS holds, which it read from a file.

Instance variables:
- model: the empty HiGHSModel
- highs: the address of the object of HiGHS
- functions: the C functions
- variables, constraints: what I made until now
"
Class {
	#name : 'HiGHSModelReader',
	#superclass : 'Object',
	#instVars : [
		'model',
		'highs',
		'functions',
		'variables',
		'constraints'
	],
	#category : 'HiGHS-Native',
	#package : 'HiGHS',
	#tag : 'Native'
}

{ #category : 'instance creation' }
HiGHSModelReader class >> on: anAddress model: aModel [

	^ self new
		  setHighs: anAddress model: aModel;
		  yourself
]

{ #category : 'private' }
HiGHSModelReader >> name: aCollection in: aNames with: aBlock [
	"Who has no name in the file, or one that another has too, gets a new one when it is asked for."

	aCollection do: [ :each | (aBlock value: each index - 1) ifNotNil: [ :name | (aNames isFree: name) ifTrue: [ each name: name ] ] ]
]

{ #category : 'private' }
HiGHSModelReader >> positionsOf: anInteger in: starts size: aSize do: aBlock [

	(starts at: anInteger) + 1
		to: (anInteger = starts size
				 ifTrue: [ aSize ]
				 ifFalse: [ starts at: anInteger + 1 ])
		do: aBlock
]

{ #category : 'private' }
HiGHSModelReader >> productsOf: all starts: starts indexes: indexes values: values [
	"HiGHS holds the lower triangle of the matrix Q of 1/2 xQx, column by column."

	| terms |
	terms := HiGHSTerms new.
	all withIndexDo: [ :variable :column |
			self
				positionsOf: column
				in: starts
				size: indexes size
				do: [ :position |
						| other value |
						other := all at: (indexes at: position) + 1.
						value := values at: position.
						terms addProduct: variable and: other times: (variable == other
								 ifTrue: [ value / 2 ]
								 ifFalse: [ value ]) ] ].
	^ terms productTerms
]

{ #category : 'private' }
HiGHSModelReader >> productsWithSense: sense offset: offset kinds: kinds [
	"Answer a block that makes the products once the variables are there."

	| count starts indexes values ignored |
	count := functions hessianNumNz: highs.
	starts := HiGHSIntegerBuffer new: kinds size.
	indexes := HiGHSIntegerBuffer new: count.
	values := HiGHSFloatBuffer new: count.
	ignored := (1 to: 4) collect: [ :each | (HiGHSIntegerBuffer new: 1) bytes ].
	functions
		getGoal: highs
		cols: ignored first
		rows: ignored second
		nz: ignored third
		productCount: ignored fourth
		sense: sense bytes
		offset: offset bytes
		starts: starts bytes
		indexes: indexes bytes
		values: values bytes
		kinds: kinds bytes.
	^ [ :all |
		  count = 0 ifFalse: [
				  self
					  productsOf: all
					  starts: starts
					  indexes: indexes
					  values: values ] ]
]

{ #category : 'reading' }
HiGHSModelReader >> read [
	"HiGHS checked the model when it read it, so the numbers are not checked again."

	| kinds sense offset products |
	kinds := HiGHSIntegerBuffer new: (functions numCols: highs).
	sense := HiGHSIntegerBuffer new: 1.
	offset := HiGHSFloatBuffer new: 1.
	products := self productsWithSense: sense offset: offset kinds: kinds.
	self readVariables: kinds.
	self readConstraints.
	model
		setVariables: variables
		constraints: constraints
		sense: sense first
		offset: offset first
		products: (products value: variables)
]

{ #category : 'private' }
HiGHSModelReader >> readConstraints [

	| count nonZeros lowers uppers starts indexes values ignored |
	count := functions numRows: highs.
	count = 0 ifTrue: [ ^ self ].
	nonZeros := functions numNz: highs.
	lowers := HiGHSFloatBuffer new: count.
	uppers := HiGHSFloatBuffer new: count.
	starts := HiGHSIntegerBuffer new: count.
	indexes := HiGHSIntegerBuffer new: nonZeros.
	values := HiGHSFloatBuffer new: nonZeros.
	ignored := HiGHSIntegerBuffer new: 1.
	functions
		getRows: highs
		to: count - 1
		count: ignored bytes
		lower: lowers bytes
		upper: uppers bytes
		nz: ignored bytes
		starts: starts bytes
		indexes: indexes bytes
		values: values bytes.
	constraints := (1 to: count)
		               collect: [ :index |
				               | rowVariables coefficients |
				               rowVariables := OrderedCollection new.
				               coefficients := OrderedCollection new.
				               self
					               positionsOf: index
					               in: starts
					               size: nonZeros
					               do: [ :position |
							               rowVariables addLast: (variables at: (indexes at: position) + 1).
							               coefficients addLast: (values at: position) ].
				               HiGHSConstraint new
					               setModel: model
					               index: index
					               lower: (lowers at: index)
					               upper: (uppers at: index)
					               variables: rowVariables asArray
					               coefficients: coefficients asArray;
					               yourself ]
		               as: Array
]

{ #category : 'reading' }
HiGHSModelReader >> readNamesWithin: anInteger [
	"HiGHS copies a name without looking how long the buffer is. No name of a file is longer than the file."

	| buffer |
	buffer := ByteArray new: (anInteger + 1 max: 512).
	self
		name: variables
		in: model variableNames
		with: [ :index | (functions colName: highs col: index into: buffer) = 0 ifTrue: [ self stringIn: buffer ] ].
	self
		name: constraints
		in: model constraintNames
		with: [ :index | (functions rowName: highs row: index into: buffer) = 0 ifTrue: [ self stringIn: buffer ] ]
]

{ #category : 'private' }
HiGHSModelReader >> readVariables: kinds [

	| count costs lowers uppers ignored |
	count := kinds size.
	count = 0 ifTrue: [ ^ self ].
	costs := HiGHSFloatBuffer new: count.
	lowers := HiGHSFloatBuffer new: count.
	uppers := HiGHSFloatBuffer new: count.
	ignored := HiGHSIntegerBuffer new: 1.
	functions
		getCols: highs
		to: count - 1
		count: ignored bytes
		cost: costs bytes
		lower: lowers bytes
		upper: uppers bytes
		nz: ignored bytes.
	variables := (1 to: count)
		             collect: [ :index |
				             HiGHSVariable new
					             setModel: model
					             index: index
					             kind: (HiGHSVariableKind withCode: (kinds at: index))
					             lower: (lowers at: index)
					             upper: (uppers at: index);
					             setCost: (costs at: index);
					             yourself ]
		             as: Array
]

{ #category : 'initialization' }
HiGHSModelReader >> setHighs: anAddress model: aModel [

	highs := anAddress.
	model := aModel.
	functions := HiGHSFunctions uniqueInstance.
	variables := #(  ).
	constraints := #(  )
]

{ #category : 'private' }
HiGHSModelReader >> stringIn: aByteArray [
	"A file says nothing about its encoding, and an old one may not be UTF-8."

	| bytes |
	bytes := aByteArray copyUpTo: 0.
	^ [ bytes utf8Decoded ]
		  on: ZnCharacterEncodingError
		  do: [ bytes asString ]
]
