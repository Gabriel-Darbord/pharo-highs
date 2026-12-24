"
I write a model as formulas, for people to read. A large model is cut: I write its first rules, and say how many are left. To write all of a model for another program, use `HiGHSModel>>writeTo:`.

Example:

	| model chairs tables |
	model := HiGHSModel new.
	chairs := model integer: 'chairs' from: 0.
	tables := model integer: 'tables' from: 0.
	model subjectTo: chairs + (3 * tables) <= 40 named: 'wood'.
	model maximize: 20 * chairs + (50 * tables).
	(HiGHSModelWriter on: model) text

Instance variables:
- model: the model
- stream: where I write
- lines: how many constraints, and how many variables, I write at most
- width: how many characters of one formula I write at most
"
Class {
	#name : 'HiGHSModelWriter',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'model',
		'lines',
		'width'
	],
	#category : 'HiGHS-Expressions',
	#package : 'HiGHS',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
HiGHSModelWriter class >> on: aModel [

	^ self new
		  setModel: aModel;
		  yourself
]

{ #category : 'initialization' }
HiGHSModelWriter >> initialize [

	super initialize.
	lines := 100.
	width := 1000
]

{ #category : 'accessing' }
HiGHSModelWriter >> lines: anInteger [

	lines := anInteger
]

{ #category : 'initialization' }
HiGHSModelWriter >> setModel: aModel [

	model := aModel
]

{ #category : 'writing' }
HiGHSModelWriter >> text [

	^ String streamContents: [ :aStream |
			  stream := aStream.
			  self writeGoal.
			  self write: model constraints titled: 'subject to' with: [ :constraint :line | constraint printOn: line ].
			  self write: model variables titled: 'where' with: [ :variable :line | variable printDomainOn: line ] ]
]

{ #category : 'accessing' }
HiGHSModelWriter >> width: anInteger [

	width := anInteger
]

{ #category : 'private' }
HiGHSModelWriter >> write: aCollection titled: aString with: aBlock [

	aCollection ifEmpty: [ ^ self ].
	stream
		cr;
		nextPutAll: aString.
	(aCollection first: (lines min: aCollection size)) do: [ :each | self writeLine: [ :line | aBlock value: each value: line ] ].
	aCollection size > lines ifTrue: [
		self writeLine: [ :line | line << ('... and {1} more' format: { (aCollection size - lines) }) ] ]
]

{ #category : 'private' }
HiGHSModelWriter >> writeGoal [

	stream nextPutAll: (model isMaximizing
			 ifTrue: [ 'maximize' ]
			 ifFalse: [ 'minimize' ]).
	self writeLine: [ :line | model goal printOn: line ]
]

{ #category : 'private' }
HiGHSModelWriter >> writeLine: aBlock [

	| line |
	line := String streamContents: aBlock limitedTo: width.
	stream
		cr;
		tab;
		nextPutAll: line.
	line size >= width ifTrue: [ stream nextPutAll: ' ...' ]
]
