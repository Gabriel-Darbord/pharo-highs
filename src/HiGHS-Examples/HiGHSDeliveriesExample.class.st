"
I choose which orders to deliver today, and with which vans, to earn as much as possible. A van costs money as soon as it leaves, and it carries only so much. Some orders need a cold van.

There are two kinds of yes-or-no variables: does this van leave, and does it carry this order? They are tied by one constraint for each van: the weight of what it carries is at most its capacity multiplied by whether it leaves. So a van that stays carries nothing.

Example:

	| deliveries |
	deliveries := HiGHSDeliveriesExample example.
	deliveries plan.
	deliveries refusedOrders.
	deliveries profit

Instance variables:
- orders: the HiGHSDeliveryOrders
- vans: the HiGHSDeliveryVans
- loads: from each van to a dictionary, from each order that it can carry to the variable that says whether it does
- uses: from each van to the variable that says whether it leaves
"
Class {
	#name : 'HiGHSDeliveriesExample',
	#superclass : 'HiGHSExample',
	#instVars : [
		'orders',
		'vans',
		'loads',
		'uses'
	],
	#category : 'HiGHS-Examples',
	#package : 'HiGHS-Examples'
}

{ #category : 'examples' }
HiGHSDeliveriesExample class >> example [

	<sampleInstance>
	^ self new
		  van: 'small van' capacity: 600 cost: 90;
		  van: 'large van' capacity: 1100 cost: 150;
		  coldVan: 'cold van' capacity: 500 cost: 140;
		  ordered: 'school' weight: 420 income: 130;
		  ordered: 'library' weight: 150 income: 60;
		  ordered: 'bakery' weight: 380 income: 95;
		  ordered: 'hotel' weight: 610 income: 210;
		  ordered: 'museum' weight: 240 income: 70;
		  ordered: 'theatre' weight: 330 income: 45;
		  orderedCold: 'fishmonger' weight: 260 income: 120;
		  orderedCold: 'pharmacy' weight: 40 income: 85;
		  orderedCold: 'restaurant' weight: 310 income: 100;
		  yourself
]

{ #category : 'private' }
HiGHSDeliveriesExample >> addDecisionsTo: aModel [
	"There is no variable for an order that a van cannot carry."

	uses := OrderedDictionary new.
	loads := OrderedDictionary new.
	vans do: [ :van |
			| load |
			uses at: van put: (aModel binary: ('{1} leaves' format: { van name })).
			load := loads at: van put: OrderedDictionary new.
			orders select: [ :order | van canCarry: order ] thenDo: [ :order |
					load at: order put: (aModel binary: ('{1} takes {2}' format: {
									  van name.
									  order name })) ] ]
]

{ #category : 'private' }
HiGHSDeliveriesExample >> addOrder: anOrder [

	orders add: anOrder.
	self factsChanged
]

{ #category : 'private' }
HiGHSDeliveriesExample >> addVan: aVan [

	vans add: aVan.
	self factsChanged
]

{ #category : 'solving' }
HiGHSDeliveriesExample >> buildModel [

	| deliveries |
	deliveries := HiGHSModel new
		              name: 'deliveries';
		              yourself.
	self addDecisionsTo: deliveries.
	vans do: [ :van |
			deliveries
				subjectTo: (self loadOf: van per: [ :order | order weight ]) <= (van capacity * (uses at: van))
				named: ('capacity of {1}' format: { van name }) ].
	orders do: [ :order | deliveries subjectTo: (HiGHSExpression sum: (self vansFor: order)) <= 1 named: ('one van for {1}' format: { order name }) ].
	deliveries maximize:
		(HiGHSExpression sum: (vans collect: [ :van | (self loadOf: van per: [ :order | order income ]) - (van cost * (uses at: van)) ])).
	^ deliveries
]

{ #category : 'facts' }
HiGHSDeliveriesExample >> coldVan: aString capacity: aNumber cost: anotherNumber [

	self addVan: (HiGHSDeliveryVan
			 named: aString
			 capacity: aNumber
			 cost: anotherNumber
			 isCold: true)
]

{ #category : 'initialization' }
HiGHSDeliveriesExample >> initialize [

	super initialize.
	orders := OrderedCollection new.
	vans := OrderedCollection new
]

{ #category : 'private' }
HiGHSDeliveriesExample >> loadOf: aVan per: aBlock [
	"The sum of what the van carries, when the block answers what counts of an order."

	| load |
	load := loads at: aVan.
	^ HiGHSExpression sumOf: load values times: (load keys collect: aBlock)
]

{ #category : 'facts' }
HiGHSDeliveriesExample >> ordered: aString weight: aNumber income: anotherNumber [

	self addOrder: (HiGHSDeliveryOrder
			 named: aString
			 weight: aNumber
			 income: anotherNumber
			 isCold: false)
]

{ #category : 'facts' }
HiGHSDeliveriesExample >> orderedCold: aString weight: aNumber income: anotherNumber [

	self addOrder: (HiGHSDeliveryOrder
			 named: aString
			 weight: aNumber
			 income: anotherNumber
			 isCold: true)
]

{ #category : 'answers' }
HiGHSDeliveriesExample >> plan [
	"From each van that leaves to the names of the orders it carries."

	| answer plan |
	answer := self solution.
	plan := OrderedDictionary new.
	loads keysAndValuesDo: [ :van :load |
			(answer at: (uses at: van)) = 1 ifTrue: [
				plan
					at: van name
					put: (load associations select: [ :each | (answer at: each value) = 1 ] thenCollect: [ :each | each key name ]) ] ].
	^ plan
]

{ #category : 'answers' }
HiGHSDeliveriesExample >> profit [

	^ self solution goal rounded
]

{ #category : 'answers' }
HiGHSDeliveriesExample >> refusedOrders [
	"The names of those that stay, because they earn too little for their weight."

	| carried |
	carried := self plan values flattened.
	^ orders collect: [ :order | order name ] thenReject: [ :each | carried includes: each ]
]

{ #category : 'facts' }
HiGHSDeliveriesExample >> van: aString capacity: aNumber cost: anotherNumber [

	self addVan: (HiGHSDeliveryVan
			 named: aString
			 capacity: aNumber
			 cost: anotherNumber
			 isCold: false)
]

{ #category : 'private' }
HiGHSDeliveriesExample >> vansFor: anOrder [
	"The yes-or-no variables of the vans that can carry the order."

	^ loads values select: [ :load | load includesKey: anOrder ] thenCollect: [ :load | load at: anOrder ]
]
