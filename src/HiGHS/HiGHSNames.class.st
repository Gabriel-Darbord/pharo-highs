"
I keep the names of the variables of a model, or of its constraints. No two have the same one.

Who gives no name gets one when it is first asked for: the prefix and the position in the model, such as x12. So a large model without names costs nothing.

Instance variables:
- prefix: the beginning of the names that I make
- objects: a dictionary from a name to what has it
"
Class {
	#name : 'HiGHSNames',
	#superclass : 'Object',
	#instVars : [
		'prefix',
		'objects'
	],
	#category : 'HiGHS-Model',
	#package : 'HiGHS',
	#tag : 'Model'
}

{ #category : 'instance creation' }
HiGHSNames class >> prefix: aString [

	^ self new
		  prefix: aString;
		  yourself
]

{ #category : 'accessing' }
HiGHSNames >> at: aString ifAbsent: aBlock [

	^ objects at: aString ifAbsent: aBlock
]

{ #category : 'adding' }
HiGHSNames >> check: aString [

	(aString isString and: [ aString isNotEmpty ]) ifFalse: [
		HiGHSModelError signal: ('A name must be a string that is not empty, and not {1}' format: { aString printString }) ].
	(objects includesKey: aString) ifTrue: [
		HiGHSModelError signal: ('The name {1} is already used in this model' format: { aString }) ]
]

{ #category : 'initialization' }
HiGHSNames >> initialize [

	super initialize.
	objects := Dictionary new
]

{ #category : 'testing' }
HiGHSNames >> isFree: aString [
	"Whether something can take this name."

	^ aString isNotEmpty and: [ (objects includesKey: aString) not ]
]

{ #category : 'adding' }
HiGHSNames >> newNameFor: anObject [

	| base name count |
	base := prefix , anObject index printString.
	name := base.
	count := 1.
	[ objects includesKey: name ] whileTrue: [
			count := count + 1.
			name := '{1}_{2}' format: {
					        base.
					        count } ].
	objects at: name put: anObject.
	^ name
]

{ #category : 'initialization' }
HiGHSNames >> prefix: aString [

	prefix := aString
]

{ #category : 'removing' }
HiGHSNames >> remove: aString [

	objects removeKey: aString
]

{ #category : 'adding' }
HiGHSNames >> rename: anObject from: oldName to: aString [
	"The old name is nil when the object had none."

	aString = oldName ifTrue: [ ^ self ].
	self check: aString.
	oldName ifNotNil: [ objects removeKey: oldName ].
	objects at: aString put: anObject
]
