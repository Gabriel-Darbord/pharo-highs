"
I decide who works in which shift of a week. For each worker, day and shift there is a yes-or-no variable: 1 when the worker is there. The rules are:

- each shift has as many people as it needs
- nobody works twice on one day
- nobody works in the morning after a night
- nobody works more than some number of days

The goal is to refuse as few wishes for a free day as possible and, after that, to share the work evenly. Two goals become one sum: a refused wish counts as much as ten days of difference.

Example:

	| rota |
	rota := HiGHSRotaExample example.
	rota asText.
	rota refusedWishes

Instance variables:
- workers: their names
- days: the names of the days, in order
- shifts: from the name of each shift, in the order of the day, to the number of people it needs
- wishes: from a worker to the days on which this person wants to be free
- longestWeek: how many days a person may work
- works: from an array with a worker, a day and a shift to the variable
"
Class {
	#name : 'HiGHSRotaExample',
	#superclass : 'HiGHSExample',
	#instVars : [
		'workers',
		'days',
		'shifts',
		'wishes',
		'longestWeek',
		'works'
	],
	#category : 'HiGHS-Examples',
	#package : 'HiGHS-Examples'
}

{ #category : 'examples' }
HiGHSRotaExample class >> example [

	<sampleInstance>
	^ self new
		  workers: #( 'Ada' 'Alan' 'Barbara' 'Dan' 'Edsger' 'Grace' 'Tony' );
		  shift: 'morning' needs: 2;
		  shift: 'evening' needs: 1;
		  shift: 'night' needs: 1;
		  worker: 'Ada' wantsToBeFreeOn: #( 'Sat' 'Sun' );
		  worker: 'Alan' wantsToBeFreeOn: #( 'Sat' 'Sun' );
		  worker: 'Barbara' wantsToBeFreeOn: #( 'Sun' );
		  worker: 'Edsger' wantsToBeFreeOn: #( 'Wed' );
		  worker: 'Grace' wantsToBeFreeOn: #( 'Fri' 'Sat' 'Sun' );
		  yourself
]

{ #category : 'private' }
HiGHSRotaExample >> addDecisionsTo: aModel [

	works := Dictionary new.
	workers do: [ :worker |
			days do: [ :day |
					shifts keysDo: [ :shift |
							works
								at: {
										worker.
										day.
										shift }
								put: (aModel binary: ('{1} {2} {3}' format: {
												  worker.
												  day.
												  shift })) ] ] ]
]

{ #category : 'private' }
HiGHSRotaExample >> addGoalTo: aModel [
	"All weeks are between the shortest and the longest one. Making the difference small brings them together."

	| refused shortest longest |
	shortest := aModel variable: 'shortest week' from: 0.
	longest := aModel variable: 'longest week' from: 0.
	workers do: [ :worker |
			aModel subjectTo: (self daysOf: worker) >= shortest.
			aModel subjectTo: (self daysOf: worker) <= longest ].
	refused := OrderedCollection new.
	wishes keysAndValuesDo: [ :worker :someDays | refused addAll: (someDays collect: [ :day | self does: worker work: day ]) ].
	aModel minimize: 10 * (HiGHSExpression sum: refused) + longest - shortest
]

{ #category : 'private' }
HiGHSRotaExample >> addNeedsTo: aModel [

	days do: [ :day |
			shifts keysAndValuesDo: [ :shift :number |
					aModel
						subjectTo: ((HiGHSExpression sum: (workers collect: [ :worker | self does: worker work: day in: shift ])) equals: number)
						named: ('people on {1} {2}' format: {
									 day.
									 shift }) ] ]
]

{ #category : 'private' }
HiGHSRotaExample >> addRestTo: aModel [

	workers do: [ :worker |
			days do: [ :day |
					aModel subjectTo: (self does: worker work: day) <= 1 named: ('one shift for {1} on {2}' format: {
								 worker.
								 day }) ].
			days overlappingPairsDo: [ :day :next |
					aModel
						subjectTo: (self does: worker work: day in: shifts keys last) + (self does: worker work: next in: shifts keys first) <= 1
						named: ('sleep of {1} after {2}' format: {
									 worker.
									 day }) ].
			aModel subjectTo: (self daysOf: worker) <= longestWeek named: ('week of {1}' format: { worker }) ]
]

{ #category : 'answers' }
HiGHSRotaExample >> asText [
	"A line for each worker and a column for each day."

	| width |
	width := (workers , shifts keys collect: [ :each | each size ]) max + 1.
	^ String streamContents: [ :stream |
			  stream next: width put: $ .
			  days do: [ :day | stream << (day padRightTo: width) ].
			  workers do: [ :worker |
					  stream
						  cr;
						  << (worker padRightTo: width).
					  days do: [ :day | stream << (((self shiftOf: worker on: day) ifNil: [ '-' ]) padRightTo: width) ] ] ]
]

{ #category : 'solving' }
HiGHSRotaExample >> buildModel [

	| rota |
	rota := HiGHSModel new
		        name: 'rota';
		        yourself.
	self addDecisionsTo: rota.
	self addNeedsTo: rota.
	self addRestTo: rota.
	self addGoalTo: rota.
	^ rota
]

{ #category : 'private' }
HiGHSRotaExample >> daysOf: aWorker [
	"How many days the person works, as a sum."

	^ HiGHSExpression sum: (days collect: [ :day | self does: aWorker work: day ])
]

{ #category : 'private' }
HiGHSRotaExample >> does: aWorker work: aDay [
	"The sum over the shifts: 1 when the person works on this day."

	^ HiGHSExpression sum: (shifts keys collect: [ :shift | self does: aWorker work: aDay in: shift ])
]

{ #category : 'private' }
HiGHSRotaExample >> does: aWorker work: aDay in: aShift [
	"The yes-or-no variable."

	^ works at: {
			  aWorker.
			  aDay.
			  aShift }
]

{ #category : 'initialization' }
HiGHSRotaExample >> initialize [

	super initialize.
	workers := #(  ).
	days := #( 'Mon' 'Tue' 'Wed' 'Thu' 'Fri' 'Sat' 'Sun' ).
	shifts := OrderedDictionary new.
	wishes := Dictionary new.
	longestWeek := 5
]

{ #category : 'facts' }
HiGHSRotaExample >> longestWeek: anInteger [

	longestWeek := anInteger.
	self factsChanged
]

{ #category : 'answers' }
HiGHSRotaExample >> numberOfDaysOf: aWorker [

	^ days count: [ :day | (self shiftOf: aWorker on: day) isNotNil ]
]

{ #category : 'answers' }
HiGHSRotaExample >> refusedWishes [
	"Associations from a worker to a day on which this person wanted to be free, and is not."

	^ wishes associations flatCollect: [ :each |
		  each value select: [ :day | (self shiftOf: each key on: day) isNotNil ] thenCollect: [ :day | each key -> day ] ]
]

{ #category : 'facts' }
HiGHSRotaExample >> shift: aString needs: anInteger [

	shifts at: aString put: anInteger.
	self factsChanged
]

{ #category : 'answers' }
HiGHSRotaExample >> shiftOf: aWorker on: aDay [
	"The name of the shift, or nil when the person is free."

	| answer |
	answer := self solution.
	^ shifts keys detect: [ :shift | (answer at: (self does: aWorker work: aDay in: shift)) = 1 ] ifNone: [ nil ]
]

{ #category : 'facts' }
HiGHSRotaExample >> worker: aString wantsToBeFreeOn: someDays [

	wishes at: aString put: someDays.
	self factsChanged
]

{ #category : 'facts' }
HiGHSRotaExample >> workers: anArray [

	workers := anArray.
	self factsChanged
]
