"
I am the options of HiGHS that a model is solved with. The usual ones have a message each. All of HiGHS can be set by its name in the documentation of HiGHS (https://ergo-code.github.io/HiGHS/stable/options/definitions/). HiGHS checks names and values when the model is solved, and a HiGHSOptionError says what is wrong.

HiGHS uses one thread unless told otherwise, so it does not take the whole computer.

Example:

	| model |
	model := HiGHSModel new.
	model options
		timeLimit: 30 seconds;
		relativeGap: 0.01;
		at: 'presolve' put: 'off'

Instance variables:
- values: a dictionary from the name of an option to its value. The others keep the value that HiGHS gives them
"
Class {
	#name : 'HiGHSOptions',
	#superclass : 'Object',
	#instVars : [
		'values'
	],
	#category : 'HiGHS-Solving',
	#package : 'HiGHS',
	#tag : 'Solving'
}

{ #category : 'usual options' }
HiGHSOptions >> absoluteGap: aNumber [
	"With whole numbers, stop when the goal is proven to be this close to the best one. HiGHS uses 0.000001 when nothing is said."

	self at: 'mip_abs_gap' put: aNumber
]

{ #category : 'accessing' }
HiGHSOptions >> at: aString [

	^ self
		  at: aString
		  ifAbsent: [ HiGHSOptionError signal: ('The option {1} was not set, so HiGHS uses its own value' format: { aString }) ]
]

{ #category : 'accessing' }
HiGHSOptions >> at: aString ifAbsent: aBlock [

	^ values at: aString ifAbsent: aBlock
]

{ #category : 'accessing' }
HiGHSOptions >> at: aString put: aBooleanNumberOrString [

	^ values at: aString asString put: aBooleanNumberOrString
]

{ #category : 'initialization' }
HiGHSOptions >> initialize [

	super initialize.
	values := OrderedDictionary new.
	self threads: 1
]

{ #category : 'enumerating' }
HiGHSOptions >> keysAndValuesDo: aBlock [

	values keysAndValuesDo: aBlock
]

{ #category : 'printing' }
HiGHSOptions >> printOn: aStream [

	aStream << 'a HiGHSOptions ('.
	values associations
		do: [ :each |
				(aStream << each key)
					<< ' = ';
					print: each value ]
		separatedBy: [ aStream << ', ' ].
	aStream << ')'
]

{ #category : 'usual options' }
HiGHSOptions >> randomSeed: anInteger [
	"The same seed, options, model and computer give the same way to the solution."

	self at: 'random_seed' put: anInteger
]

{ #category : 'usual options' }
HiGHSOptions >> relativeGap: aNumber [
	"With whole numbers, stop when the goal is proven to be this close to the best one: 0.01 is one percent. HiGHS uses 0.0001 when nothing is said. Give 0 to be sure of the best one."

	self at: 'mip_rel_gap' put: aNumber
]

{ #category : 'accessing' }
HiGHSOptions >> removeKey: aString [
	"Let HiGHS use its own value."

	values removeKey: aString ifAbsent: [ ]
]

{ #category : 'usual options' }
HiGHSOptions >> threads: anInteger [
	"How many threads HiGHS can use. It uses more than one only for some large models. With 0, it takes half of the processors."

	self at: 'threads' put: anInteger
]

{ #category : 'usual options' }
HiGHSOptions >> timeLimit: aDurationOrSeconds [
	"Stop after this time, with the best solution found until then. HiGHS looks at the clock between its steps, so it can take a little longer."

	self at: 'time_limit' put: (aDurationOrSeconds isNumber
			 ifTrue: [ aDurationOrSeconds ]
			 ifFalse: [ aDurationOrSeconds asNanoSeconds / 1000000000 ])
]

{ #category : 'usual options' }
HiGHSOptions >> withoutLog [
	"HiGHS writes nothing: results have an empty log, and an error cannot say why. HiGHS hands over its log in about twenty calls for a small model, and the virtual machine of Pharo loses 80 bytes in each of them. So this is for an image that solves hundreds of thousands of models."

	self at: 'output_flag' put: false
]
