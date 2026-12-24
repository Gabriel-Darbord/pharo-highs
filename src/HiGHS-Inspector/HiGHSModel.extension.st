Extension { #name : 'HiGHSModel' }

{ #category : '*HiGHS-Inspector' }
HiGHSModel >> inspectionConstraints: aBuilder [

	<inspectorPresentationOrder: 2 title: 'Constraints'>
	^ (HiGHSTableBuilder on: aBuilder)
		  addColumn: 'Name' text: [ :each | each name ];
		  addColumn: 'Formula' text: [ :each | String streamContents: [ :stream | each printFormulaOn: stream ] limitedTo: 1000 ];
		  items: self constraints;
		  table
]

{ #category : '*HiGHS-Inspector' }
HiGHSModel >> inspectionFormulas: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Formulas'>
	^ aBuilder newText
		  text: self formulas;
		  beNotEditable;
		  yourself
]

{ #category : '*HiGHS-Inspector' }
HiGHSModel >> inspectionVariables: aBuilder [

	<inspectorPresentationOrder: 1 title: 'Variables'>
	^ (HiGHSTableBuilder on: aBuilder)
		  addColumn: 'Name' text: [ :each | each name ];
		  addColumn: 'Values' text: [ :each | String streamContents: [ :stream | each printDomainOn: stream ] ];
		  addColumn: 'In the goal' number: [ :each | each cost ];
		  items: self variables;
		  table
]
