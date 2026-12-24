Extension { #name : 'HiGHSSolution' }

{ #category : '*HiGHS-Inspector' }
HiGHSSolution >> inspectionConstraints: aBuilder [

	<inspectorPresentationOrder: 2 title: 'Constraints'>
	| builder |
	builder := (HiGHSTableBuilder on: aBuilder)
		           addColumn: 'Constraint' text: [ :each | each name ];
		           addColumn: 'Sum' number: [ :each | self activityOf: each ];
		           addColumn: 'Room left' number: [ :each | self slackOf: each ];
		           yourself.
	self hasShadowPrices ifTrue: [ builder addColumn: 'Shadow price' number: [ :each | self shadowPriceOf: each ] ].
	^ builder
		  items: self constraints;
		  table
]

{ #category : '*HiGHS-Inspector' }
HiGHSSolution >> inspectionValues: aBuilder [

	<inspectorPresentationOrder: 1 title: 'Values'>
	| builder |
	builder := (HiGHSTableBuilder on: aBuilder)
		           addColumn: 'Variable' text: [ :each | each name ];
		           addColumn: 'Value' number: [ :each | self at: each ];
		           yourself.
	self hasShadowPrices ifTrue: [ builder addColumn: 'Reduced cost' number: [ :each | self reducedCostOf: each ] ].
	^ builder
		  items: self variables;
		  table
]
