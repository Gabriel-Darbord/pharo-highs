"
I write sums as formulas: `3 chairs + tables - 2.5 lamps`. A whole number is written without a decimal point, and a coefficient of 1 is not written.

Example:

	String streamContents: [ :stream |
		(HiGHSFormulaWriter on: stream)
			add: 3.0 of: 'chairs';
			add: -1.0 of: 'tables' ] ""'3 chairs - tables'""

Instance variables:
- stream: where I write
- isFirst: whether nothing was written yet
"
Class {
	#name : 'HiGHSFormulaWriter',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'isFirst'
	],
	#category : 'HiGHS-Expressions',
	#package : 'HiGHS',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
HiGHSFormulaWriter class >> on: aStream [

	^ self new
		  setStream: aStream;
		  yourself
]

{ #category : 'writing' }
HiGHSFormulaWriter class >> stringOf: aNumber [
	"A number as people write it: 3 and not 3.0."

	aNumber isInfinite ifTrue: [
			^ aNumber > 0
				  ifTrue: [ 'infinity' ]
				  ifFalse: [ '-infinity' ] ].
	aNumber isNaN ifTrue: [ ^ 'nan' ].
	^ (aNumber abs < 1e15 and: [ aNumber fractionPart = 0 ])
		  ifTrue: [ aNumber asInteger printString ]
		  ifFalse: [ aNumber asFloat printString ]
]

{ #category : 'writing' }
HiGHSFormulaWriter >> add: aNumber [

	aNumber = 0 ifTrue: [ ^ self ].
	self writeSignOf: aNumber.
	stream nextPutAll: (self class stringOf: aNumber abs)
]

{ #category : 'writing' }
HiGHSFormulaWriter >> add: aNumber of: aString [
	"Write a part of a sum, with its sign. A part multiplied by zero is not written."

	aNumber = 0 ifTrue: [ ^ self ].
	self writeSignOf: aNumber.
	aNumber abs = 1 ifFalse: [
			stream
				nextPutAll: (self class stringOf: aNumber abs);
				space ].
	stream nextPutAll: aString
]

{ #category : 'writing' }
HiGHSFormulaWriter >> end [
	"A sum without parts is zero."

	isFirst ifTrue: [ stream nextPut: $0 ].
	isFirst := true
]

{ #category : 'initialization' }
HiGHSFormulaWriter >> setStream: aStream [

	stream := aStream.
	isFirst := true
]

{ #category : 'writing' }
HiGHSFormulaWriter >> write: aTerms [

	aTerms writeOn: self
]

{ #category : 'writing' }
HiGHSFormulaWriter >> write: aBlock from: lower to: upper [
	"Write what the block writes with me, and between which numbers it stays."

	lower = upper ifTrue: [
			self writeSum: aBlock.
			^ stream << ' = ' << (self class stringOf: upper) ].
	(lower isInfinite and: [ upper isInfinite ]) ifTrue: [
			self writeSum: aBlock.
			^ stream << ' is free' ].
	(lower isInfinite or: [ upper isInfinite ]) ifFalse: [ stream << (self class stringOf: lower) << ' <= ' ].
	self writeSum: aBlock.
	upper isInfinite ifFalse: [ ^ stream << ' <= ' << (self class stringOf: upper) ].
	stream << ' >= ' << (self class stringOf: lower)
]

{ #category : 'private' }
HiGHSFormulaWriter >> writeSignOf: aNumber [

	isFirst
		ifTrue: [ aNumber < 0 ifTrue: [ stream nextPut: $- ] ]
		ifFalse: [
				stream nextPutAll: (aNumber < 0
						 ifTrue: [ ' - ' ]
						 ifFalse: [ ' + ' ]) ].
	isFirst := false
]

{ #category : 'writing' }
HiGHSFormulaWriter >> writeSum: aBlock [

	aBlock value: self.
	self end
]
