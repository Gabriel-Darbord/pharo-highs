Extension { #name : 'HiGHSConflict' }

{ #category : '*HiGHS-Inspector' }
HiGHSConflict >> inspectionParts: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Contradiction'>
	^ (HiGHSTableBuilder on: aBuilder)
		  addColumn: 'Name' text: [ :each | each name ];
		  addColumn: 'Rule' text: [ :each | each formula ];
		  items: self parts;
		  table
]
