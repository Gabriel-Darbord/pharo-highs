"
I test the four examples of real problems: their answers respect the rules of the problem, checked in the words of the problem and not with the model.
"
Class {
	#name : 'HiGHSExampleTest',
	#superclass : 'HiGHSTestCase',
	#category : 'HiGHS-Tests-Examples',
	#package : 'HiGHS-Tests',
	#tag : 'Examples'
}

{ #category : 'tests' }
HiGHSExampleTest >> testCuttingStock [

	| cutting pieces |
	cutting := HiGHSCuttingStockExample example.
	self assert: cutting numberOfRolls equals: 73.
	self assert: cutting bound equals: 73.
	self assert: (cutting plan sum: [ :each | each key ]) equals: 73.
	pieces := Dictionary new.
	cutting plan do: [ :each |
			self assert: (each value associations sum: [ :cut | cut key * cut value ]) <= 5600.
			each value keysAndValuesDo: [ :width :number | pieces at: width put: (pieces at: width ifAbsent: 0) + (each key * number) ] ].
	#( 1380 22 1520 25 1560 12 1710 14 1820 18 1880 18 1930 20 2000 10 2050 12 2100 14 2140 16 2150 18 2200 20 ) pairsDo: [
		:width
		:number | self assert: (pieces at: width) >= number ]
]

{ #category : 'tests' }
HiGHSExampleTest >> testDeliveries [
	"Another program tried all the plans, and the best of them earns as much."

	| deliveries |
	deliveries := HiGHSDeliveriesExample example.
	self assert: deliveries profit equals: 340.
	self
		assertCollection: deliveries plan values flattened , deliveries refusedOrders
		hasSameElements: #( 'school' 'library' 'bakery' 'hotel' 'museum' 'theatre' 'fishmonger' 'pharmacy' 'restaurant' ).
	deliveries plan keysAndValuesDo: [ :van :orders |
		(orders includes: 'fishmonger') ifTrue: [ self assert: van equals: 'cold van' ] ]
]

{ #category : 'tests' }
HiGHSExampleTest >> testDiet [

	| diet cheaper |
	diet := HiGHSDietExample example.
	self assert: diet solution isOptimal.
	self assert: diet menu values max <= 400.
	cheaper := HiGHSDietExample example.
	cheaper need: 1999 of: 'energy'.
	self assert: diet cost - cheaper cost isNear: (diet priceOfOneMore: 'energy')
]

{ #category : 'tests' }
HiGHSExampleTest >> testImpossibleDiet [

	| diet |
	diet := HiGHSDietExample example.
	diet largestPortion: 1.
	self assert: diet solution isInfeasible.
	self should: [ diet menu ] raise: HiGHSAnswerError saying: 'impossible'.
	self assert: (diet model conflict parts anySatisfy: [ :each | each name = 'energy' ])
]

{ #category : 'tests' }
HiGHSExampleTest >> testRota [

	| rota workers days |
	rota := HiGHSRotaExample example.
	workers := #( 'Ada' 'Alan' 'Barbara' 'Dan' 'Edsger' 'Grace' 'Tony' ).
	days := #( 'Mon' 'Tue' 'Wed' 'Thu' 'Fri' 'Sat' 'Sun' ).
	days do: [ :day |
			self
				assertCollection: (workers collect: [ :worker | rota shiftOf: worker on: day ] thenSelect: [ :shift | shift isNotNil ])
				hasSameElements: #( 'morning' 'morning' 'evening' 'night' ) ].
	days overlappingPairsDo: [ :day :next |
			workers do: [ :worker |
				self deny: ((rota shiftOf: worker on: day) = 'night' and: [ (rota shiftOf: worker on: next) = 'morning' ]) ] ].
	workers do: [ :worker | self assert: (rota numberOfDaysOf: worker) equals: 4 ].
	self assert: rota refusedWishes size equals: 1.
	self assert: rota asText lines size equals: 8
]
