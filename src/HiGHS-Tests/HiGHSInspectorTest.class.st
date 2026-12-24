"
I test what the inspector shows of a model and of its answers, without opening a window.
"
Class {
	#name : 'HiGHSInspectorTest',
	#superclass : 'HiGHSTestCase',
	#category : 'HiGHS-Tests-Examples',
	#package : 'HiGHS-Tests',
	#tag : 'Examples'
}

{ #category : 'helpers' }
HiGHSInspectorTest >> buildFurniture [

	| chairs tables |
	chairs := model variable: 'chairs' from: 0.
	tables := model variable: 'tables' from: 0.
	model subjectTo: chairs + (3 * tables) <= 40 named: 'wood'.
	model subjectTo: 2 * chairs + (4 * tables) <= 60 named: 'hours'.
	model maximize: 20 * chairs + (50 * tables)
]

{ #category : 'helpers' }
HiGHSInspectorTest >> builder [

	^ SpPresenterBuilder newApplication: SpApplication new
]

{ #category : 'helpers' }
HiGHSInspectorTest >> rowsOf: aTable [
	"The titles, then the texts of each row."

	^ { (aTable columns collect: [ :each | each title ] as: Array) }
	  , (aTable items collect: [ :item | aTable columns collect: [ :column | column readObject: item ] as: Array ])
]

{ #category : 'tests' }
HiGHSInspectorTest >> testAnswer [

	| solution |
	self buildFurniture.
	solution := model solve.
	self assert: ((solution inspectionAnswer: self builder) text asString beginsWith: 'The best goal is 700').
	self assert: ((solution inspectionLog: self builder) text asString includesSubstring: 'Optimal')
]

{ #category : 'tests' }
HiGHSInspectorTest >> testFormulas [

	self buildFurniture.
	self assert: (model inspectionFormulas: self builder) text asString equals: (String cr join:
			 { 'maximize'. '	20 chairs + 50 tables'. 'subject to'. '	wood: chairs + 3 tables <= 40'. '	hours: 2 chairs + 4 tables <= 60'.
			 'where'. '	chairs >= 0'. '	tables >= 0' })
]

{ #category : 'tests' }
HiGHSInspectorTest >> testFormulasOfALargeModelAreCut [

	| variables text |
	variables := model variables: 5000 from: 0 to: 1.
	model subjectTo: (HiGHSExpression sum: variables) <= 10.
	model minimize: (HiGHSExpression sum: variables).
	text := model formulas.
	self assert: text size < 5000.
	self assert: (text endsWith: '... and 4900 more')
]

{ #category : 'tests' }
HiGHSInspectorTest >> testImpossibleModel [

	| result conflict |
	model subjectTo: (model variable: 'chairs' from: 0 to: 10) >= 15 named: 'order'.
	result := model solve.
	self assert: ((result inspectionAnswer: self builder) text asString beginsWith: 'Impossible').
	conflict := model conflict.
	self
		assert: (self rowsOf: (conflict inspectionParts: self builder))
		equals: #( #( 'Name' 'Rule' ) #( 'order' 'chairs >= 15' ) #( 'chairs' 'chairs <= 10' ) ).
	self assert: (conflict inspectionExplanation: self builder) text asString equals: conflict explanation
]

{ #category : 'tests' }
HiGHSInspectorTest >> testSolutionWithWholeNumbersHasNoPrices [

	| solution |
	self buildFurniture.
	model variables do: [ :each | each beWhole ].
	solution := model solve.
	self assert: (self rowsOf: (solution inspectionValues: self builder)) first equals: #( 'Variable' 'Value' ).
	self assert: (self rowsOf: (solution inspectionConstraints: self builder)) first equals: #( 'Constraint' 'Sum' 'Room left' ).
	self
		assert: (self rowsOf: (solution point inspectionValues: self builder))
		equals: #( #( 'Variable' 'Value' ) #( 'chairs' '10' ) #( 'tables' '10' ) )
]

{ #category : 'tests' }
HiGHSInspectorTest >> testTablesOfAModel [

	self buildFurniture.
	self
		assert: (self rowsOf: (model inspectionVariables: self builder))
		equals: #( #( 'Name' 'Values' 'In the goal' ) #( 'chairs' 'chairs >= 0' '20' ) #( 'tables' 'tables >= 0' '50' ) ).
	self
		assert: (self rowsOf: (model inspectionConstraints: self builder))
		equals: #( #( 'Name' 'Formula' ) #( 'wood' 'chairs + 3 tables <= 40' ) #( 'hours' '2 chairs + 4 tables <= 60' ) )
]

{ #category : 'tests' }
HiGHSInspectorTest >> testTablesOfASolution [

	| solution |
	self buildFurniture.
	solution := model solve.
	self
		assert: (self rowsOf: (solution inspectionValues: self builder))
		equals: #( #( 'Variable' 'Value' 'Reduced cost' ) #( 'chairs' '10' '0' ) #( 'tables' '10' '0' ) ).
	self
		assert: (self rowsOf: (solution inspectionConstraints: self builder))
		equals: #( #( 'Constraint' 'Sum' 'Room left' 'Shadow price' ) #( 'wood' '40' '0' '10' ) #( 'hours' '60' '0' '5' ) )
]
