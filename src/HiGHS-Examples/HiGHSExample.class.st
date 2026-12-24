"
I am a real problem, small enough to read, that is solved as a model. My subclasses hold the facts of the problem in its own words, build a HiGHSModel from them, and give the answer back in the words of the problem. Read `buildModel` of a subclass to see how a rule becomes a formula.

- HiGHSDietExample: what to eat, with numbers that need not be whole
- HiGHSRotaExample: who works when, with yes-or-no decisions
- HiGHSCuttingStockExample: how to cut rolls with little waste, where new variables are found on the way
- HiGHSDeliveriesExample: which orders to take, and which vans to use

Each one has an instance to begin with. Its numbers are invented, except those of the cutting stock:

	HiGHSDietExample example model.
	HiGHSDietExample example menu

Instance variables:
- model: the HiGHSModel, made when it is first needed
- solution: the HiGHSSolution, found when it is first needed
"
Class {
	#name : 'HiGHSExample',
	#superclass : 'Object',
	#instVars : [
		'model',
		'solution'
	],
	#category : 'HiGHS-Examples',
	#package : 'HiGHS-Examples'
}

{ #category : 'examples' }
HiGHSExample class >> example [
	"An instance with all its facts."

	self subclassResponsibility
]

{ #category : 'testing' }
HiGHSExample class >> isAbstract [

	^ self == HiGHSExample
]

{ #category : 'solving' }
HiGHSExample >> buildModel [
	"Answer a new HiGHSModel with the rules and the goal of the problem."

	self subclassResponsibility
]

{ #category : 'private' }
HiGHSExample >> factsChanged [
	"The next question makes a new model."

	model := nil.
	solution := nil
]

{ #category : 'accessing' }
HiGHSExample >> model [

	^ model ifNil: [ model := self buildModel ]
]

{ #category : 'accessing' }
HiGHSExample >> solution [
	"When the problem is impossible, this is a result that says so."

	^ solution ifNil: [ solution := self solve ]
]

{ #category : 'private' }
HiGHSExample >> solve [

	^ self model solve
]
