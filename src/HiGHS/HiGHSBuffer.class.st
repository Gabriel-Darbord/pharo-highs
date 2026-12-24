"
I am an array of numbers of one C type, which HiGHS reads or fills. I grow when a number is added. My subclasses know the type.

My bytes are an object of the image, and the garbage collector frees them. So nothing leaks when an error ends a call.

Example:

	(HiGHSFloatBuffer withAll: #(1 2.5)) asArray ""#(1.0 2.5)""

Instance variables:
- bytes: the numbers, as C holds them. Never empty, so that C always gets a valid address
- size: how many numbers I hold
"
Class {
	#name : 'HiGHSBuffer',
	#superclass : 'Object',
	#instVars : [
		'bytes',
		'size'
	],
	#category : 'HiGHS-Native',
	#package : 'HiGHS',
	#tag : 'Native'
}

{ #category : 'accessing' }
HiGHSBuffer class >> bytesPerNumber [
	"How many bytes a number has."

	self subclassResponsibility
]

{ #category : 'instance creation' }
HiGHSBuffer class >> copyFrom: anAddress size: anInteger [
	"The numbers that C holds at an address."

	| buffer |
	buffer := self new: anInteger.
	LibC memCopy: anAddress to: buffer bytes size: anInteger * self bytesPerNumber.
	^ buffer
]

{ #category : 'instance creation' }
HiGHSBuffer class >> new [

	^ self new: 0
]

{ #category : 'instance creation' }
HiGHSBuffer class >> new: anInteger [
	"Hold as many zeros."

	^ self basicNew
		  setSize: anInteger;
		  yourself
]

{ #category : 'instance creation' }
HiGHSBuffer class >> withAll: aCollection [

	| buffer index |
	buffer := self new: aCollection size.
	index := 0.
	aCollection do: [ :each | buffer at: (index := index + 1) put: each ].
	^ buffer
]

{ #category : 'adding' }
HiGHSBuffer >> add: aNumber [

	size * self class bytesPerNumber = bytes size ifTrue: [
			bytes := (ByteArray new: bytes size * 2)
				         replaceFrom: 1
				         to: bytes size
				         with: bytes
				         startingAt: 1;
				         yourself ].
	size := size + 1.
	self at: size put: aNumber.
	^ aNumber
]

{ #category : 'converting' }
HiGHSBuffer >> asArray [

	^ (1 to: size) collect: [ :index | self at: index ] as: Array
]

{ #category : 'accessing' }
HiGHSBuffer >> at: anIndex [

	self subclassResponsibility
]

{ #category : 'accessing' }
HiGHSBuffer >> at: anIndex put: aNumber [

	self subclassResponsibility
]

{ #category : 'accessing' }
HiGHSBuffer >> bytes [

	^ bytes
]

{ #category : 'accessing' }
HiGHSBuffer >> first [

	^ self at: 1
]

{ #category : 'testing' }
HiGHSBuffer >> isEmpty [

	^ size = 0
]

{ #category : 'printing' }
HiGHSBuffer >> printOn: aStream [

	super printOn: aStream.
	aStream
		space;
		print: self asArray
]

{ #category : 'initialization' }
HiGHSBuffer >> setSize: anInteger [

	size := anInteger.
	bytes := ByteArray new: (anInteger max: 1) * self class bytesPerNumber
]

{ #category : 'accessing' }
HiGHSBuffer >> size [

	^ size
]
