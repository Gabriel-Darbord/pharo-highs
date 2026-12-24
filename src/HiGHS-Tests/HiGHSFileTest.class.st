"
I write models to files, read them again, and look that they are the same. I also read files that other programs wrote.
"
Class {
	#name : 'HiGHSFileTest',
	#superclass : 'HiGHSTestCase',
	#instVars : [
		'folder'
	],
	#category : 'HiGHS-Tests-Files',
	#package : 'HiGHS-Tests',
	#tag : 'Files'
}

{ #category : 'helpers' }
HiGHSFileTest >> buildModel [
	"One of each kind that a file can hold. All constraints have one side, because an LP file writes the others as two."

	| chairs price lamps boxes truck |
	chairs := model integer: 'chairs' from: 0 to: 12.
	price := model variable: 'price'.
	lamps := model semicontinuous: 'lamps' from: 2.5 to: 30.
	boxes := model semiinteger: 'boxes' from: 3 to: 9.
	truck := model binary: 'truck'.
	model subjectTo: chairs + (3 * price) + (0.1 * lamps) <= 40.25 named: 'wood'.
	model subjectTo: price - boxes >= -7 named: 'hours'.
	model subjectTo: (chairs - (5 * truck) equals: 2) named: 'load'.
	model maximize: 20 * chairs + (1 / 3 * price) - lamps + (2 * boxes) + truck + 7
]

{ #category : 'helpers' }
HiGHSFileTest >> copyThrough: aName [
	"The model after it was written and read again."

	model writeTo: folder / aName.
	^ HiGHSModel fromFile: folder / aName
]

{ #category : 'helpers' }
HiGHSFileTest >> descriptionOf: aModel [
	"All that a file must keep. The numbers become floats in it, and an LP file has its own order of variables."

	^ {
		  aModel isMaximizing.
		  aModel offset asFloat.
		  ((aModel variables collect: [ :each |
				    each name -> {
					    each kind name.
					    each lower asFloat.
					    each upper asFloat.
					    each cost asFloat } ]) sorted: #key ascending).
		  (aModel constraints collect: [ :each |
				   each name -> {
					   each lower asFloat.
					   each upper asFloat.
					   ((each variables with: each coefficients collect: [ :variable :coefficient | variable name -> coefficient asFloat ])
						    sorted: #key ascending) } ]) }
]

{ #category : 'helpers' }
HiGHSFileTest >> file: aName with: lines [

	| file |
	file := folder / aName.
	file writeStreamDo: [ :stream |
			lines do: [ :each |
					stream
						nextPutAll: each;
						lf ] ].
	^ file
]

{ #category : 'helpers' }
HiGHSFileTest >> frenchOak [
	"A name with an accent."

	^ 'ch{1}ne' format: { (Character value: 234) asString }
]

{ #category : 'helpers' }
HiGHSFileTest >> namesOf: aCollection [

	^ aCollection collect: [ :each | each name ]
]

{ #category : 'running' }
HiGHSFileTest >> setUp [

	super setUp.
	folder := FileLocator temp asFileReference / ('highs-' , UUID new asString36).
	folder ensureCreateDirectory
]

{ #category : 'running' }
HiGHSFileTest >> tearDown [

	folder ensureDeleteAll.
	super tearDown
]

{ #category : 'tests - errors' }
HiGHSFileTest >> testBrokenFile [

	self
		should: [ HiGHSModel fromFile: (self file: 'broken.lp' with: #( 'min' ' obj: x' 'st' ' c: x >= >= 1' 'end' )) ]
		raise: HiGHSFileError
		saying: 'could not read'
]

{ #category : 'tests' }
HiGHSFileTest >> testEmptyModel [

	self assert: (self copyThrough: 'model.mps') numberOfVariables equals: 0
]

{ #category : 'tests' }
HiGHSFileTest >> testFormatKeepsNamesThatOnlyResembleSections [

	self
		assert: (HiGHSMPSFormat new namesFrom: #( 'NAMES' 'name' 'rows' 'bound' 'MARKER' ))
		equals: #( 'NAMES' '_name' 'rows' 'bound' 'MARKER' )
]

{ #category : 'tests' }
HiGHSFileTest >> testLongNamesAreCut [

	| copy long |
	long := String new: 700 withAll: $x.
	model variable: long , 'a' from: 1.
	model variable: long , 'b' from: 1.
	model minimize: (HiGHSExpression sum: model variables).
	copy := self copyThrough: 'model.lp'.
	self assert: copy numberOfVariables equals: 2.
	self assert: copy solve goal equals: 2.0
]

{ #category : 'tests' }
HiGHSFileTest >> testLpKeepsTheModel [

	| copy |
	self buildModel.
	copy := self copyThrough: 'model.lp'.
	self assert: (self descriptionOf: copy) equals: (self descriptionOf: model).
	self assert: copy solve goal isNear: model solve goal
]

{ #category : 'tests - errors' }
HiGHSFileTest >> testMissingFile [

	self should: [ HiGHSModel fromFile: folder / 'none.mps' ] raise: HiGHSFileError saying: 'There is no file'
]

{ #category : 'tests - errors' }
HiGHSFileTest >> testMissingFolder [

	self should: [ model writeTo: folder / 'none' / 'model.mps' ] raise: HiGHSFileError saying: 'There is no folder'
]

{ #category : 'tests - errors' }
HiGHSFileTest >> testModelIsFreeAfterAnError [

	model variable: 'x' from: 1.
	(folder / 'model.mps') ensureCreateDirectory.
	self should: [ model writeTo: folder / 'model.mps' ] raise: HiGHSFileError saying: 'could not write'.
	self deny: model isBusy.
	self assert: model solve isOptimal
]

{ #category : 'tests' }
HiGHSFileTest >> testModelWithoutConstraints [

	| x copy |
	x := model variable: 'x' from: 1 to: 3.
	model maximize: 2 * x.
	copy := self copyThrough: 'model.mps'.
	self assert: copy numberOfConstraints equals: 0.
	self assert: copy solve goal equals: 6.0
]

{ #category : 'tests' }
HiGHSFileTest >> testMpsKeepsTheModel [

	| copy |
	self buildModel.
	copy := self copyThrough: 'model.mps'.
	self assert: (self descriptionOf: copy) equals: (self descriptionOf: model).
	self assert: copy solve goal isNear: model solve goal
]

{ #category : 'tests' }
HiGHSFileTest >> testNamesInMps [

	| copy names |
	{
		'oak wood'.
		'end'.
		self frenchOak.
		'BOUND'.
		'RHS_V' } do: [ :each | model subjectTo: 2 * (model variable: each from: 1) >= 2 named: each ].
	copy := self copyThrough: 'model.mps'.
	names := {
		         'oak_wood'.
		         'end'.
		         self frenchOak.
		         '_BOUND'.
		         '_RHS_V' }.
	self assert: (self namesOf: copy variables) equals: names.
	self assert: (self namesOf: copy constraints) equals: names
]

{ #category : 'tests' }
HiGHSFileTest >> testNamesThatTheFormatRefuses [
	"HiGHS would replace all names when one is refused, or write a file that it reads as another model."

	| names copy |
	names := #( 'oak wood' 'oak_wood' 'end' 'st' '2x' 'a*b' 'free' 'fine' ).
	names do: [ :each | model subjectTo: 2 * (model variable: each from: 1) >= 2 named: each ].
	copy := self copyThrough: 'model.lp'.
	self assert: (self namesOf: copy variables) equals: #( 'oak_wood_2' 'oak_wood' '_end' '_st' '_2x' 'a_b' '_free' 'fine' ).
	self assert: copy numberOfConstraints equals: names size.
	self assert: (self namesOf: model variables) equals: names
]

{ #category : 'tests' }
HiGHSFileTest >> testNewConstraintNamedLikeTheGoalOfAFile [
	"In an MPS file the goal is a row with a name, like the constraints."

	| read |
	read := HiGHSModel fromFile: (self
			         file: 'old.mps'
			         with:
			         #( 'NAME old' 'ROWS' ' N cost' ' G r1' 'COLUMNS' '    x r1 1 cost 2' 'RHS' '    RHS r1 5' 'QUADOBJ' '    x x 2'
			            'ENDATA' )).
	read solve.
	read subjectTo: (read variableNamed: 'x') >= 7 named: 'cost'.
	#( 'new.mps' 'new.lp' ) do: [ :each |
			| copy |
			read writeTo: folder / each.
			copy := HiGHSModel fromFile: folder / each.
			self assert: (self descriptionOf: copy) equals: (self descriptionOf: read).
			self assert: copy solve goal isNear: 63 ].
	self assert: read solve goal isNear: 63
]

{ #category : 'tests' }
HiGHSFileTest >> testOldEncoding [

	| file lines |
	file := folder / 'old.mps'.
	lines := {
		         'NAME old'.
		         'ROWS'.
		         ' N cost'.
		         ' G r1'.
		         'COLUMNS'.
		         ('    {1} r1 1 cost 2' format: { self frenchOak }).
		         'RHS'.
		         '    RHS r1 5'.
		         'ENDATA' }.
	file binaryWriteStreamDo: [ :stream |
			lines do: [ :each |
					stream
						nextPutAll: each asByteArray;
						nextPut: 10 ] ].
	self assert: (HiGHSModel fromFile: file) variables first name equals: self frenchOak
]

{ #category : 'tests' }
HiGHSFileTest >> testQuadraticGoal [

	| x y |
	x := model variable: 'x' from: 0.
	y := model variable: 'y' from: 0.
	model subjectTo: x + y >= 2.
	model minimize: x squared + (3 * y squared) + (x * y) - x.
	#( 'model.mps' 'model.lp' ) do: [ :each |
			| copy |
			copy := self copyThrough: each.
			self assert: copy goal printString equals: model goal printString.
			self assert: copy solve goal isNear: model solve goal ]
]

{ #category : 'tests' }
HiGHSFileTest >> testReadFileOfAnotherProgram [

	| read solution |
	read := HiGHSModel fromFile: (self
			         file: 'furniture.lp'
			         with:
				         #( '\\ Written by hand' 'Maximize' ' income: 20 chairs + 50 tables' 'Subject To' ' wood: chairs + 3 tables <= 40'
				            ' hours: 2 chairs + 4 tables <= 60' 'General' ' chairs tables' 'End' )).
	self assert: read name equals: 'furniture'.
	self assert: (read constraintNamed: 'wood') printString equals: 'wood: chairs + 3 tables <= 40'.
	solution := read solve.
	self assert: solution goal equals: 700.0.
	self assert: (solution at: (read variableNamed: 'chairs')) equals: 10
]

{ #category : 'tests' }
HiGHSFileTest >> testReadModelCanBeChanged [

	| read |
	self buildModel.
	read := self copyThrough: 'model.mps'.
	{
		model.
		read } do: [ :each |
			each solve.
			(each constraintNamed: 'wood') rightSide: 30.
			(each variableNamed: 'boxes') cost: -1.
			each subjectTo: (each variableNamed: 'price') + (each variable: 'new' from: 0) <= 3 ].
	self assert: read solve goal isNear: model solve goal
]

{ #category : 'tests' }
HiGHSFileTest >> testSectionsOfMpsAsNames [
	"HiGHS takes some of these for the beginning of a part of the file, in any case, and then reads another model without an error."

	| words |
	words := #( 'NAME' 'ObjSense' 'QSECTION' 'QCMATRIX' 'csection' '''MARKER''' 'ROWS' 'COLUMNS' 'RHS' 'RHS_V' 'BOUNDS' 'BOUND'
	            'RANGES' 'RANGE' 'QUADOBJ' 'QMATRIX' 'SETS' 'SOS' 'ENDATA' 'MAX' 'Obj' ).
	words do: [ :each |
			| x y copy |
			model := HiGHSModel new.
			x := model variable: each from: 0 to: 9.
			y := model integer: 'y' from: 0 to: 9.
			model subjectTo: (x + y between: 4 and: 12) named: each.
			model minimize: 2 * x + (3 * y) + 1.
			copy := self copyThrough: 'model.mps'.
			self assert: (self namesOf: copy variables) last equals: 'y'.
			self assert: copy goal printString equals: ((HiGHSMPSFormat new namesFrom: { each }) first join: #( '2 ' ' + 3 y + 1' )).
			self assert: copy solve goal equals: 9.0 ]
]

{ #category : 'tests' }
HiGHSFileTest >> testTwoSidesBecomeTwoConstraintsInLp [

	| x copy |
	x := model variable: 'x' from: -4 to: 4.
	model subjectTo: (2 * x between: 1 and: 5) named: 'middle'.
	copy := self copyThrough: 'model.lp'.
	self assert: (self namesOf: copy constraints) equals: #( 'middlelo' 'middleup' ).
	self assert: (copy constraintNamed: 'middlelo') lower equals: 1.
	self assert: (copy constraintNamed: 'middleup') upper equals: 5
]

{ #category : 'tests' }
HiGHSFileTest >> testTwoSidesInMps [

	| x copy |
	x := model variable: 'x' from: -4 to: 4.
	model subjectTo: (2 * x between: 1 and: 5) named: 'middle'.
	copy := self copyThrough: 'model.mps'.
	self assert: (copy constraintNamed: 'middle') lower equals: 1.
	self assert: (copy constraintNamed: 'middle') upper equals: 5
]

{ #category : 'tests - errors' }
HiGHSFileTest >> testUnknownFormat [

	self should: [ model writeTo: folder / 'model.txt' ] raise: HiGHSFileError saying: '.mps or .lp'.
	self should: [ HiGHSModel fromFile: folder / 'model.mps.gz' ] raise: HiGHSFileError saying: 'Unpack'
]

{ #category : 'tests' }
HiGHSFileTest >> testWritingKeepsTheLastSolution [

	| x |
	x := model variable: 'x' from: 0 to: 9.
	model subjectTo: x + (model variable: 'y' from: 0) <= 12.
	model maximize: x + (2 * model variables last).
	model solve.
	model writeTo: folder / 'model.lp'.
	self assert: model solve iterations equals: 0
]
