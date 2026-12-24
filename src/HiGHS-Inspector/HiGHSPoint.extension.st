Extension { #name : 'HiGHSPoint' }

{ #category : '*HiGHS-Inspector' }
HiGHSPoint >> inspectionValues: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Values'>
	^ (HiGHSTableBuilder on: aBuilder)
		  addColumn: 'Variable' text: [ :each | each name ];
		  addColumn: 'Value' number: [ :each | self at: each ];
		  items: self variables;
		  table
]
