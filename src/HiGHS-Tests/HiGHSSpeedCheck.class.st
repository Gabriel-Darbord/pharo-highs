"
I measure how long it takes to write and solve a large model: which depot sends how much to which customer, at the lowest cost. With 100 depots and 1000 customers it has 100,000 variables. scripts/speed.py measures the same model in Python.

	pharo an.image eval ""HiGHSSpeedCheck run""

I write the model in two ways: with one message for each variable and one formula for each rule, and with whole columns and a matrix.

Instance variables:
- depots, customers: how many there are
- model: the HiGHSModel
"
Class {
	#name : 'HiGHSSpeedCheck',
	#superclass : 'Object',
	#instVars : [
		'depots',
		'customers',
		'model'
	],
	#category : 'HiGHS-Tests-Checks',
	#package : 'HiGHS-Tests',
	#tag : 'Checks'
}

{ #category : 'instance creation' }
HiGHSSpeedCheck class >> depots: anInteger customers: anotherInteger [

	^ self new
		  setDepots: anInteger customers: anotherInteger;
		  yourself
]

{ #category : 'checking' }
HiGHSSpeedCheck class >> run [

	HiGHSTestCase ensureLibrary.
	^ (self depots: 100 customers: 1000) run
]

{ #category : 'building' }
HiGHSSpeedCheck >> buildWithFormulas [

	| sent goal |
	model := HiGHSModel new.
	sent := (1 to: depots) collect: [ :depot |
			        (1 to: customers) collect: [ :customer |
					        model
						        variable: ('from {1} to {2}' format: {
									         depot.
									         customer })
						        from: 0 ] ].
	sent do: [ :each | model subjectTo: (HiGHSExpression sum: each) <= self capacity ].
	1 to: customers do: [ :customer |
		model subjectTo: ((HiGHSExpression sum: (sent collect: [ :each | each at: customer ])) equals: (self needOf: customer)) ].
	goal := HiGHSExpression sumOf: (sent flatCollect: [ :each | each ]) times: self costs.
	model minimize: goal
]

{ #category : 'building' }
HiGHSSpeedCheck >> buildWithMatrix [

	| sent matrix needs |
	model := HiGHSModel new.
	sent := model variables: depots * customers from: 0 to: Float infinity.
	matrix := HiGHSMatrix columns: sent size.
	1 to: sent size by: customers do: [ :first |
	matrix addRowWith: (first to: first + customers - 1) values: (Array new: customers withAll: 1) ].
	1 to: customers do: [ :customer |
	matrix addRowWith: (customer to: sent size by: customers) values: (Array new: depots withAll: 1) ].
	needs := (1 to: customers) collect: [ :customer | self needOf: customer ].
	model subjectTo: (matrix * sent
			 between: (Array new: depots withAll: Float infinity negated) , needs
			 and: (Array new: depots withAll: self capacity) , needs).
	model minimize: (HiGHSExpression sumOf: sent times: self costs)
]

{ #category : 'private' }
HiGHSSpeedCheck >> capacity [

	^ customers * 6 // depots
]

{ #category : 'private' }
HiGHSSpeedCheck >> costFrom: depot to: customer [
	"Counted from 1. The script in Python has the same formula."

	^ depot * 37 + (customer * 91) + (depot * customer \\ 101) \\ 100 + 1
]

{ #category : 'private' }
HiGHSSpeedCheck >> costs [

	^ Array streamContents: [ :stream |
		  1 to: depots do: [ :depot | 1 to: customers do: [ :customer | stream nextPut: (self costFrom: depot to: customer) ] ] ]
]

{ #category : 'private' }
HiGHSSpeedCheck >> measure: aString with: aBlock on: aStream [
	"The time of the solution is that of the whole message, with the copy of the model to HiGHS and of the values back. The number in brackets is what HiGHS needed itself."

	| building start solution solving |
	Smalltalk garbageCollect.
	building := aBlock timeToRun.
	start := Time millisecondClockValue.
	solution := model solve.
	solving := Time millisecondsSince: start.
	aStream
		<< ('{1}: {2} ms to write, {3} ms to solve ({4} s in HiGHS), goal {5}' format: {
						 aString.
						 building asMilliSeconds.
						 solving.
						 (solution seconds roundTo: 0.01).
						 solution goal });
		lf
]

{ #category : 'accessing' }
HiGHSSpeedCheck >> model [

	^ model
]

{ #category : 'private' }
HiGHSSpeedCheck >> needOf: customer [

	^ customer \\ 9 + 1
]

{ #category : 'checking' }
HiGHSSpeedCheck >> run [

	^ String streamContents: [ :stream |
			  self measure: 'formulas' with: [ self buildWithFormulas ] on: stream.
			  self measure: 'matrix' with: [ self buildWithMatrix ] on: stream ]
]

{ #category : 'initialization' }
HiGHSSpeedCheck >> setDepots: anInteger customers: anotherInteger [

	depots := anInteger.
	customers := anotherInteger
]
