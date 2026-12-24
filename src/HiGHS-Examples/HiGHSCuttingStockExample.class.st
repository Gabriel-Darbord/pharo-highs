"
I cut wide rolls of paper into the narrower ones that customers ordered, and use as few rolls as possible. A way to cut one roll is a pattern, such as two of 1820 and one of 1930. There is one variable for each pattern: how many rolls are cut in this way.

There are far too many patterns to write them all. So I begin with a few simple ones and find the others when they are useful. This is called column generation:

1. Solve the model with the patterns known so far, with rolls that need not be whole. The shadow price of a width says how many rolls one more piece of it costs.
2. Look for the pattern whose pieces are worth most at these prices. This is a small model of its own.
3. When this pattern is worth more than one roll, add it to the model and begin again. Otherwise no pattern can help any more.
4. Ask for whole rolls.

The models are changed and not made again, so each step starts from the last solution. The result of step 3 is a proof: no plan needs fewer rolls than this number. When step 4 needs just as many, rounded up, the plan is the best one.

Example:

	| cutting |
	cutting := HiGHSCuttingStockExample example.
	cutting plan.
	cutting numberOfRolls. ""73""
	cutting bound. ""73""

The example is the one of the article on the cutting stock problem in Wikipedia.

Instance variables:
- rollWidth: the width of a roll
- orders: from each width to the number of pieces ordered
- demands: from each width to its constraint
- patterns: from the variable of each pattern to a dictionary from the widths to the numbers of pieces
- patternModel: the model that looks for a new pattern
- pieces: from each width to its variable in the patternModel
- bound: no plan needs fewer rolls
"
Class {
	#name : 'HiGHSCuttingStockExample',
	#superclass : 'HiGHSExample',
	#instVars : [
		'rollWidth',
		'orders',
		'demands',
		'patterns',
		'patternModel',
		'pieces',
		'bound'
	],
	#category : 'HiGHS-Examples',
	#package : 'HiGHS-Examples'
}

{ #category : 'examples' }
HiGHSCuttingStockExample class >> example [
	"https://en.wikipedia.org/wiki/Cutting_stock_problem"

	<sampleInstance>
	^ self new
		  rollWidth: 5600;
		  order: 22 of: 1380;
		  order: 25 of: 1520;
		  order: 12 of: 1560;
		  order: 14 of: 1710;
		  order: 18 of: 1820;
		  order: 18 of: 1880;
		  order: 20 of: 1930;
		  order: 10 of: 2000;
		  order: 12 of: 2050;
		  order: 14 of: 2100;
		  order: 16 of: 2140;
		  order: 18 of: 2150;
		  order: 20 of: 2200;
		  yourself
]

{ #category : 'private' }
HiGHSCuttingStockExample >> addPattern: aSolution [

	| pattern numbers |
	pattern := model variable: 'pattern ' , (patterns size + 1) printString from: 0.
	pattern cost: 1.
	numbers := OrderedDictionary new.
	pieces keysAndValuesDo: [ :width :piece |
			| number |
			number := aSolution at: piece.
			number > 0 ifTrue: [
					numbers at: width put: number.
					(demands at: width) at: pattern put: number ] ].
	patterns at: pattern put: numbers
]

{ #category : 'private' }
HiGHSCuttingStockExample >> bestPatternAt: aSolution [
	"The shadow price of a demand is what one more piece costs. So it is the worth of this piece in a pattern."

	pieces keysAndValuesDo: [ :width :piece | piece cost: (aSolution shadowPriceOf: (demands at: width)) ].
	^ patternModel solve
]

{ #category : 'answers' }
HiGHSCuttingStockExample >> bound [
	"No plan needs fewer rolls than this."

	self solution.
	^ bound
]

{ #category : 'solving' }
HiGHSCuttingStockExample >> buildModel [
	"The first patterns have pieces of one width only."

	| cutting |
	cutting := HiGHSModel new
		           name: 'cutting stock';
		           yourself.
	demands := OrderedDictionary new.
	patterns := OrderedDictionary new.
	orders keysAndValuesDo: [ :width :number |
			| pattern |
			pattern := cutting variable: 'pattern ' , (patterns size + 1) printString from: 0.
			patterns at: pattern put: { (width -> (rollWidth // width)) } asOrderedDictionary.
			demands at: width put: (cutting subjectTo: rollWidth // width * pattern >= number named: 'pieces of ' , width printString) ].
	cutting minimize: (HiGHSExpression sum: patterns keys).
	self buildPatternModel.
	^ cutting
]

{ #category : 'private' }
HiGHSCuttingStockExample >> buildPatternModel [
	"What fits in one roll. The goal comes later, with the prices."

	patternModel := HiGHSModel new
		                name: 'one pattern';
		                yourself.
	pieces := OrderedDictionary new.
	orders keysDo: [ :width | pieces at: width put: (patternModel integer: 'pieces of ' , width printString from: 0) ].
	patternModel subjectTo: (HiGHSExpression sumOf: pieces values times: pieces keys) <= rollWidth named: 'width of the roll'.
	patternModel maximize: (HiGHSExpression sum: pieces values)
]

{ #category : 'private' }
HiGHSCuttingStockExample >> findPatterns [
	"A pattern that is worth no more than the roll it needs does not help. The small number keeps rounding from adding useless patterns for ever."

	| best |
	[
		best := self bestPatternAt: model solve.
		best goal > (1 + 1e-7) ] whileTrue: [ self addPattern: best ]
]

{ #category : 'initialization' }
HiGHSCuttingStockExample >> initialize [

	super initialize.
	orders := OrderedDictionary new
]

{ #category : 'answers' }
HiGHSCuttingStockExample >> numberOfPatterns [
	"How many patterns were found, also those that the plan does not use."

	self solution.
	^ patterns size
]

{ #category : 'answers' }
HiGHSCuttingStockExample >> numberOfRolls [

	^ self solution goal rounded
]

{ #category : 'facts' }
HiGHSCuttingStockExample >> order: anInteger of: aNumber [
	"Pieces of a width, which must fit in a roll."

	aNumber > rollWidth ifTrue: [ ^ DomainError signal: 'A piece is not wider than the roll' from: 0 to: rollWidth ].
	orders at: aNumber put: anInteger.
	self factsChanged
]

{ #category : 'answers' }
HiGHSCuttingStockExample >> plan [
	"Associations from the number of rolls to the pieces that each of them is cut into."

	| answer |
	answer := self solution.
	^ patterns associations
		  select: [ :each | (answer at: each key) > 0 ]
		  thenCollect: [ :each | (answer at: each key) -> each value ]
]

{ #category : 'facts' }
HiGHSCuttingStockExample >> rollWidth: aNumber [

	rollWidth := aNumber.
	self factsChanged
]

{ #category : 'private' }
HiGHSCuttingStockExample >> solve [

	| relaxed |
	self model.
	self findPatterns.
	relaxed := model solve.
	bound := (relaxed goal - 1e-6) ceiling.
	patterns keysDo: [ :each | each beWhole ].
	^ model solve
]
