"
I keep the copy of a model that HiGHS has in native memory, and make it follow the model.

A change of a bound, a cost or a coefficient, and a removal, go to HiGHS at once. New variables, new constraints and a new goal wait until the model is solved, and then go together. HiGHS keeps its last solution through all this, and starts from it.

All my messages run in the thread of the image and take little time. A HiGHSWorker does the long ones.

Instance variables:
- model: the HiGHSModel
- handle: the HiGHSHandle with the native memory
- functions: the C functions
- columnCount, rowCount: how many variables and constraints of the model HiGHS knows. They are the first ones
- goalIsOld: whether HiGHS has another goal than the model
- goalHasName: whether HiGHS read the model from a file, and with it a name of the goal
"
Class {
	#name : 'HiGHSEngine',
	#superclass : 'Object',
	#instVars : [
		'model',
		'handle',
		'functions',
		'columnCount',
		'rowCount',
		'goalIsOld',
		'goalHasName'
	],
	#category : 'HiGHS-Native',
	#package : 'HiGHS',
	#tag : 'Native'
}

{ #category : 'instance creation' }
HiGHSEngine class >> cString: aString [
	"The bytes of a string as C expects them."

	^ aString utf8Encoded copyWith: 0
]

{ #category : 'instance creation' }
HiGHSEngine class >> on: aModel [

	^ self new
		  setModel: aModel;
		  yourself
]

{ #category : 'freeing' }
HiGHSEngine >> abandon [

	handle abandon
]

{ #category : 'private' }
HiGHSEngine >> addColumns [

	| added kinds |
	added := model variables allButFirst: columnCount.
	added ifEmpty: [ ^ self ].
	self
		check: (functions
				 addCols: self address
				 count: added size
				 cost: (self floats: added collect: [ :each | each cost ])
				 lower: (self floats: added collect: [ :each | each lower ])
				 upper: (self floats: added collect: [ :each | each upper ]))
		doing: 'take the new variables'.
	kinds := self kindsOf: added.
	kinds isNull ifFalse: [
			self
				check: (functions
						 changeIntegrality: self address
						 from: columnCount
						 to: columnCount + added size - 1
						 to: kinds)
				doing: 'take the kinds of the new variables' ].
	columnCount := columnCount + added size
]

{ #category : 'private' }
HiGHSEngine >> addRows [

	| added starts indexes values |
	added := model constraints allButFirst: rowCount.
	added ifEmpty: [ ^ self ].
	starts := HiGHSIntegerBuffer new.
	indexes := HiGHSIntegerBuffer new.
	values := HiGHSFloatBuffer new.
	self
		writeRows: added
		starts: starts
		indexes: indexes
		values: values.
	self
		check: (functions
				 addRows: self address
				 count: added size
				 lower: (self floats: added collect: [ :each | each lower ])
				 upper: (self floats: added collect: [ :each | each upper ])
				 nz: values size
				 starts: starts bytes
				 indexes: indexes bytes
				 values: values bytes)
		doing: 'take the new constraints'.
	rowCount := rowCount + added size
]

{ #category : 'accessing' }
HiGHSEngine >> address [

	^ handle address
]

{ #category : 'solving' }
HiGHSEngine >> applyOptions: options withProgress: aBoolean [
	"All options begin with the values of HiGHS each time, so that none is left from the last run. The clock too: a limit of time is for one run.
	Without progress, the simplex method asks after each step whether it must stop, but only once somebody wants it."

	functions resetOptions: self address.
	self
		setOption: 'log_to_console' to: false;
		setOption: 'simplex_callback_frequency' to: (aBoolean
				 ifTrue: [ 100 ]
				 ifFalse: [ 1 ]).
	aBoolean ifTrue: [ self setOption: 'mip_min_logging_interval' to: 0.5 ].
	options keysAndValuesDo: [ :name :value | self setOption: name to: value ].
	functions zeroAllClocks: self address
]

{ #category : 'following the model' }
HiGHSEngine >> changeBoundsOf: aVariable [

	aVariable index > columnCount ifTrue: [ ^ self ].
	self
		check: (functions
				 changeColBounds: self address
				 col: aVariable index - 1
				 lower: aVariable lower asFloat
				 upper: aVariable upper asFloat)
		doing: 'change the bounds of a variable'
]

{ #category : 'following the model' }
HiGHSEngine >> changeBoundsOfConstraint: aConstraint [

	aConstraint index > rowCount ifTrue: [ ^ self ].
	self
		check: (functions
				 changeRowBounds: self address
				 row: aConstraint index - 1
				 lower: aConstraint lower asFloat
				 upper: aConstraint upper asFloat)
		doing: 'change the numbers of a constraint'
]

{ #category : 'following the model' }
HiGHSEngine >> changeCoefficientOf: aVariable in: aConstraint to: aNumber [

	aConstraint index > rowCount ifTrue: [ ^ self ].
	aVariable index > columnCount ifTrue: [ self addColumns ].
	self
		check: (functions
				 changeCoefficient: self address
				 row: aConstraint index - 1
				 col: aVariable index - 1
				 to: aNumber asFloat)
		doing: 'change a coefficient'
]

{ #category : 'following the model' }
HiGHSEngine >> changeCostOf: aVariable [

	(aVariable index > columnCount or: [ goalIsOld ]) ifTrue: [ ^ self ].
	self check: (functions changeCost: self address col: aVariable index - 1 to: aVariable cost asFloat) doing: 'change a cost'
]

{ #category : 'following the model' }
HiGHSEngine >> changeGoal [

	goalIsOld := true
]

{ #category : 'following the model' }
HiGHSEngine >> changeKindOf: aVariable [

	| index |
	aVariable index > columnCount ifTrue: [ ^ self ].
	index := aVariable index - 1.
	self
		check: (functions
				 changeIntegrality: self address
				 from: index
				 to: index
				 to: (HiGHSIntegerBuffer withAll: { aVariable kind code }) bytes)
		doing: 'change the kind of a variable'
]

{ #category : 'private' }
HiGHSEngine >> check: aStatus doing: aString [
	"HiGHS answers -1 for an error, 0 when all is well, and 1 for a warning."

	aStatus = -1 ifTrue: [ HiGHSSolveError signal: ('HiGHS refused to {1}' format: { aString }) ]
]

{ #category : 'private' }
HiGHSEngine >> costOf: aVariable [

	^ aVariable cost
]

{ #category : 'private' }
HiGHSEngine >> floats: aCollection collect: aBlock [

	| buffer |
	buffer := HiGHSFloatBuffer new: aCollection size.
	aCollection withIndexDo: [ :each :index | buffer at: index put: (aBlock value: each) ].
	^ buffer bytes
]

{ #category : 'private' }
HiGHSEngine >> forgetNameOfGoal [
	"In an MPS file the goal is a row like the constraints, and one with the same name would be lost. HiGHS chooses a free name, unless it read one from a file. That one cannot be asked for or changed: only a model that is passed again is without it. Its last solution is lost then."

	goalHasName ifFalse: [ ^ self ].
	self passModel.
	goalIsOld ifTrue: [ self passGoal ].
	goalHasName := false
]

{ #category : 'accessing' }
HiGHSEngine >> handle [

	^ handle
]

{ #category : 'testing' }
HiGHSEngine >> isUsable [

	^ handle isOpen
]

{ #category : 'private' }
HiGHSEngine >> kindsOf: variables [
	"Nothing when all are continuous: then HiGHS solves the model as a linear one, and gives shadow prices."

	| buffer |
	(variables allSatisfy: [ :each | each kind isContinuous ]) ifTrue: [ ^ ExternalAddress null ].
	buffer := HiGHSIntegerBuffer new: variables size.
	variables withIndexDo: [ :each :index | buffer at: index put: each kind code ].
	^ buffer bytes
]

{ #category : 'private' }
HiGHSEngine >> lowerOf: aVariable [

	^ aVariable lower
]

{ #category : 'private' }
HiGHSEngine >> passGoal [

	| variables |
	variables := model variables.
	variables ifNotEmpty: [
			self
				check: (functions
						 changeCosts: self address
						 from: 0
						 to: variables size - 1
						 cost: (self floats: variables collect: [ :each | each cost ]))
				doing: 'take the goal' ].
	self check: (functions changeSense: self address to: model sense) doing: 'take the direction of the goal'.
	self check: (functions changeOffset: self address to: model offset asFloat) doing: 'take the number in the goal'.
	self passProducts.
	goalIsOld := false
]

{ #category : 'private' }
HiGHSEngine >> passHessian: anInteger starts: starts indexes: indexes values: values [

	self
		check: (functions
				 passHessian: self address
				 dimension: anInteger
				 nz: values size
				 starts: starts bytes
				 indexes: indexes bytes
				 values: values bytes)
		doing: 'take the products in the goal'
]

{ #category : 'private' }
HiGHSEngine >> passModel [

	| variables constraints starts indexes values |
	variables := model variables.
	constraints := model constraints.
	starts := HiGHSIntegerBuffer new.
	indexes := HiGHSIntegerBuffer new.
	values := HiGHSFloatBuffer new.
	self
		writeRows: constraints
		starts: starts
		indexes: indexes
		values: values.
	self
		check: (functions
				 passModel: self address
				 cols: variables size
				 rows: constraints size
				 nz: values size
				 sense: model sense
				 offset: model offset asFloat
				 cost: (self floats: variables collect: [ :each | self costOf: each ])
				 colLower: (self floats: variables collect: [ :each | self lowerOf: each ])
				 colUpper: (self floats: variables collect: [ :each | each upper ])
				 rowLower: (self floats: constraints collect: [ :each | each lower ])
				 rowUpper: (self floats: constraints collect: [ :each | each upper ])
				 starts: starts bytes
				 indexes: indexes bytes
				 values: values bytes
				 integrality: (self kindsOf: variables))
		doing: 'take the model'.
	columnCount := variables size.
	rowCount := constraints size.
	goalIsOld := model isQuadratic
]

{ #category : 'files' }
HiGHSEngine >> passNamesFor: aFormat [
	"HiGHS needs names only for a file."

	self forgetNameOfGoal.
	(aFormat namesFrom: (model variables collect: [ :each | each name ])) withIndexDo: [ :each :index |
		functions passColName: self address col: index - 1 name: (self class cString: each) ].
	(aFormat namesFrom: (model constraints collect: [ :each | each name ])) withIndexDo: [ :each :index |
		functions passRowName: self address row: index - 1 name: (self class cString: each) ]
]

{ #category : 'private' }
HiGHSEngine >> passProducts [
	"HiGHS wants the matrix Q of 1/2 xQx, its lower triangle, column by column."

	| starts indexes values |
	starts := HiGHSIntegerBuffer new.
	indexes := HiGHSIntegerBuffer new.
	values := HiGHSFloatBuffer new.
	model products ifNil: [
			(functions hessianNumNz: self address) = 0 ifTrue: [ ^ self ].
			^ self
				  passHessian: 0
				  starts: starts
				  indexes: indexes
				  values: values ].
	self productColumns do: [ :column |
			starts add: values size.
			column do: [ :each |
					indexes add: each key.
					values add: each value ] ].
	self
		passHessian: columnCount
		starts: starts
		indexes: indexes
		values: values
]

{ #category : 'private' }
HiGHSEngine >> productColumns [
	"For each variable, the products in which it comes first: associations from the index of the other one to a number. The other one has a larger index, or is the same.
	Half of the matrix is multiplied away on the diagonal only, so the coefficient of a square is doubled, and that of a product of two variables stands once."

	| columns |
	columns := (1 to: columnCount) collect: [ :each | SortedCollection sortBlock: [ :one :other | one key < other key ] ] as: Array.
	model products productsDo: [ :first :second :coefficient |
			(columns at: first index) add: second index - 1 -> (first == second
					 ifTrue: [ coefficient * 2 ]
					 ifFalse: [ coefficient ]) ].
	^ columns
]

{ #category : 'options' }
HiGHSEngine >> rangeOfOption: name type: anInteger [

	| smallest largest |
	anInteger = 0 ifTrue: [ ^ 'It takes true or false.' ].
	anInteger = 1 ifTrue: [
			smallest := HiGHSIntegerBuffer new: 1.
			largest := HiGHSIntegerBuffer new: 1.
			functions
				integerRange: self address
				name: name
				min: smallest bytes
				max: largest bytes.
			^ 'It takes a whole number from {1} to {2}.' format: {
					  smallest first.
					  largest first } ].
	anInteger = 2 ifTrue: [
			smallest := HiGHSFloatBuffer new: 1.
			largest := HiGHSFloatBuffer new: 1.
			functions
				floatRange: self address
				name: name
				min: smallest bytes
				max: largest bytes.
			^ 'It takes a number from {1} to {2}.' format: {
					  (HiGHSFormulaWriter stringOf: smallest first).
					  (HiGHSFormulaWriter stringOf: largest first) } ].
	^ 'It takes a text that the documentation of HiGHS names.'
]

{ #category : 'files' }
HiGHSEngine >> readModelFromFileOf: anInteger [
	"HiGHS read a file with so many bytes. Fill the empty model with what it holds now."

	(HiGHSModelReader on: self address model: model)
		read;
		readNamesWithin: anInteger.
	columnCount := functions numCols: self address.
	rowCount := functions numRows: self address.
	goalIsOld := false.
	goalHasName := true.
	self weigh
]

{ #category : 'freeing' }
HiGHSEngine >> release [

	handle close
]

{ #category : 'following the model' }
HiGHSEngine >> removeConstraints: indexes [
	"The indexes go up."

	| known |
	known := indexes select: [ :each | each <= rowCount ].
	known ifEmpty: [ ^ self ].
	self
		check: (functions
				 deleteRows: self address
				 count: known size
				 indexes: (HiGHSIntegerBuffer withAll: (known collect: [ :each | each - 1 ])) bytes)
		doing: 'remove constraints'.
	rowCount := rowCount - known size
]

{ #category : 'following the model' }
HiGHSEngine >> removeVariables: indexes [
	"The indexes go up."

	| known |
	known := indexes select: [ :each | each <= columnCount ].
	known ifEmpty: [ ^ self ].
	self
		check: (functions
				 deleteCols: self address
				 count: known size
				 indexes: (HiGHSIntegerBuffer withAll: (known collect: [ :each | each - 1 ])) bytes)
		doing: 'remove variables'.
	columnCount := columnCount - known size.
	goalIsOld := true
]

{ #category : 'solving' }
HiGHSEngine >> resultWithLog: aString [

	^ (HiGHSResultReader on: self address model: model log: aString) result
]

{ #category : 'initialization' }
HiGHSEngine >> setModel: aModel [
	"HiGHS writes on the standard output unless it is told not to."

	model := aModel.
	functions := HiGHSFunctions uniqueInstance.
	handle := HiGHSHandle open.
	self setOption: 'log_to_console' to: false.
	columnCount := 0.
	rowCount := 0.
	goalIsOld := true.
	goalHasName := false
]

{ #category : 'options' }
HiGHSEngine >> setOption: aString to: aValue [

	| name type status |
	name := self class cString: aString.
	type := HiGHSIntegerBuffer new: 1.
	(functions optionType: self address name: name into: type bytes) = 0 ifFalse: [
			HiGHSOptionError signal: ('HiGHS {1} has no option named {2}' format: {
						 HiGHSLibrary version.
						 aString }) ].
	status := self setOption: name type: type first to: aValue.
	status = 0 ifFalse: [
			HiGHSOptionError signal: ('The option {1} cannot be {2}. {3}' format: {
						 aString.
						 aValue printString.
						 (self rangeOfOption: name type: type first) }) ]
]

{ #category : 'options' }
HiGHSEngine >> setOption: name type: anInteger to: aValue [
	"Answer 0 when all is well. The types are those of HiGHS: yes or no, whole number, number, and text."

	anInteger = 0 ifTrue: [
			(#( true false ) includes: aValue) ifFalse: [ ^ -1 ].
			^ functions setBoolean: self address name: name to: aValue asBit ].
	anInteger = 1 ifTrue: [
			(aValue isInteger and: [ aValue abs < (2 raisedTo: 31) ]) ifFalse: [ ^ -1 ].
			^ functions setInteger: self address name: name to: aValue ].
	anInteger = 2 ifTrue: [
			aValue isNumber ifFalse: [ ^ -1 ].
			^ functions setFloat: self address name: name to: aValue asFloat ].
	aValue isString ifFalse: [ ^ -1 ].
	^ functions setString: self address name: name to: (self class cString: aValue)
]

{ #category : 'solving' }
HiGHSEngine >> startFrom: aPoint [
	"Only the search with whole numbers needs it: for the other models, HiGHS keeps the way to its last solution itself. The whole numbers are enough, HiGHS computes the others."

	| indexes values |
	indexes := HiGHSIntegerBuffer new.
	values := HiGHSFloatBuffer new.
	model variables do: [ :each |
			(each isWhole and: [ aPoint includes: each ]) ifTrue: [
					indexes add: each index - 1.
					values add: (aPoint at: each) ] ].
	indexes isEmpty ifTrue: [ ^ self ].
	functions
		setSolution: self address
		count: indexes size
		indexes: indexes bytes
		values: values bytes
]

{ #category : 'following the model' }
HiGHSEngine >> update [
	"Give HiGHS all that is new in the model."

	(columnCount = 0 and: [ rowCount = 0 ])
		ifTrue: [ self passModel ]
		ifFalse: [
				self
					addColumns;
					addRows ].
	goalIsOld ifTrue: [ self passGoal ].
	self weigh
]

{ #category : 'private' }
HiGHSEngine >> weigh [
	"HiGHS keeps the matrix, a copy of it after presolve, a factor of it, and vectors for the variables and the constraints."

	| numbers |
	numbers := columnCount + rowCount * 20 + ((functions numNz: self address) * 5).
	handle weight: handle emptyWeight + (numbers * 8)
]

{ #category : 'private' }
HiGHSEngine >> writeRows: constraints starts: starts indexes: indexes values: values [
	"A coefficient of zero is left out: HiGHS would do it too, with a warning."

	constraints do: [ :constraint |
			starts add: values size.
			constraint variablesDo: [ :variable :coefficient |
					coefficient = 0 ifFalse: [
							indexes add: variable index - 1.
							values add: coefficient ] ] ]
]
