"
I find the cheapest food for a day that gives a person all they need. There is one variable for each food: how many portions of 100 grams to eat. There is one constraint for each need. A portion need not be whole, so this is a linear model, and it has shadow prices: they say what one more unit of energy would cost.

Example:

	| diet |
	diet := HiGHSDietExample example.
	diet menu.
	diet cost.
	diet priceOfOneMore: 'energy'

A real diet has many more rules. My numbers are invented and are no advice.

Instance variables:
- prices: from each food to the price of 100 grams
- contents: from each food to a dictionary with what 100 grams of it contain
- needs: from each nutrient to the least amount for a day
- largestPortion: how many times 100 grams of one food are allowed, so that the menu is not beans alone
- portions: from each food to its variable
"
Class {
	#name : 'HiGHSDietExample',
	#superclass : 'HiGHSExample',
	#instVars : [
		'prices',
		'contents',
		'needs',
		'largestPortion',
		'portions'
	],
	#category : 'HiGHS-Examples',
	#package : 'HiGHS-Examples'
}

{ #category : 'examples' }
HiGHSDietExample class >> example [

	<sampleInstance>
	^ self new
		  addFood: 'bread' price: 0.35 containing: {
				  ('energy' -> 250).
				  ('protein' -> 9).
				  ('fibre' -> 6).
				  ('calcium' -> 40) };
		  addFood: 'milk' price: 0.12 containing: {
				  ('energy' -> 60).
				  ('protein' -> 3.3).
				  ('calcium' -> 120) };
		  addFood: 'beans' price: 0.30 containing: {
				  ('energy' -> 120).
				  ('protein' -> 8).
				  ('fibre' -> 7).
				  ('calcium' -> 50) };
		  addFood: 'potatoes' price: 0.15 containing: {
				  ('energy' -> 80).
				  ('protein' -> 2).
				  ('fibre' -> 2).
				  ('vitamin C' -> 15) };
		  addFood: 'oranges' price: 0.25 containing: {
				  ('energy' -> 50).
				  ('protein' -> 1).
				  ('fibre' -> 2).
				  ('calcium' -> 40).
				  ('vitamin C' -> 50) };
		  addFood: 'cheese' price: 1.20 containing: {
				  ('energy' -> 380).
				  ('protein' -> 25).
				  ('calcium' -> 800) };
		  need: 2000 of: 'energy';
		  need: 60 of: 'protein';
		  need: 30 of: 'fibre';
		  need: 900 of: 'calcium';
		  need: 90 of: 'vitamin C';
		  yourself
]

{ #category : 'facts' }
HiGHSDietExample >> addFood: aString price: aNumber containing: someAssociations [
	"All for 100 grams."

	prices at: aString put: aNumber.
	contents at: aString put: someAssociations asOrderedDictionary.
	self factsChanged
]

{ #category : 'solving' }
HiGHSDietExample >> buildModel [

	| diet |
	diet := HiGHSModel new
		        name: 'diet';
		        yourself.
	portions := OrderedDictionary new.
	prices keysDo: [ :food | portions at: food put: (diet variable: food from: 0 to: largestPortion) ].
	needs keysAndValuesDo: [ :nutrient :amount |
			| eaten |
			eaten := portions associations collect: [ :each | ((contents at: each key) at: nutrient ifAbsent: 0) * each value ].
			diet subjectTo: (HiGHSExpression sum: eaten) >= amount named: nutrient ].
	diet minimize: (HiGHSExpression sumOf: portions values times: prices values).
	^ diet
]

{ #category : 'answers' }
HiGHSDietExample >> cost [

	^ self solution goal
]

{ #category : 'initialization' }
HiGHSDietExample >> initialize [

	super initialize.
	prices := OrderedDictionary new.
	contents := OrderedDictionary new.
	needs := OrderedDictionary new.
	largestPortion := 4
]

{ #category : 'facts' }
HiGHSDietExample >> largestPortion: aNumber [

	largestPortion := aNumber.
	self factsChanged
]

{ #category : 'answers' }
HiGHSDietExample >> menu [
	"From each food that is eaten to the number of grams."

	| answer grams |
	answer := self solution.
	grams := OrderedDictionary new.
	portions keysAndValuesDo: [ :food :portion |
		(answer at: portion) > 0 ifTrue: [ grams at: food put: ((answer at: portion) * 100) rounded ] ].
	^ grams
]

{ #category : 'facts' }
HiGHSDietExample >> need: aNumber of: aString [

	needs at: aString put: aNumber.
	self factsChanged
]

{ #category : 'answers' }
HiGHSDietExample >> priceOfOneMore: aString [
	"How much more the cheapest menu costs when one unit more of a nutrient is needed. It is zero when the menu contains more of it than needed."

	^ self solution shadowPriceOf: (self model constraintNamed: aString)
]
