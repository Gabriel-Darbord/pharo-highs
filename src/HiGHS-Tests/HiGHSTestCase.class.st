"
I am a test that needs the library of HiGHS. When it is absent, the tests say how to get it. When the environment variable HIGHS_DOWNLOAD is set, as on the machines of the continuous integration, the first of them downloads it.

Instance variables:
- model: an empty HiGHSModel
"
Class {
	#name : 'HiGHSTestCase',
	#superclass : 'TestCase',
	#instVars : [
		'model'
	],
	#category : 'HiGHS-Tests-Model',
	#package : 'HiGHS-Tests',
	#tag : 'Model'
}

{ #category : 'accessing' }
HiGHSTestCase class >> ensureLibrary [

	HiGHSLibrary isLoaded ifTrue: [ ^ self ].
	(OSEnvironment current includesKey: 'HIGHS_DOWNLOAD') ifTrue: [
			[ HiGHSLibrary find ]
				on: HiGHSLibraryNotFoundError
				do: [ HiGHSDownloader new download ] ].
	HiGHSLibrary load
]

{ #category : 'testing' }
HiGHSTestCase class >> isAbstract [

	^ self == HiGHSTestCase
]

{ #category : 'asserting' }
HiGHSTestCase >> assert: aNumber isNear: anotherNumber [

	self assert: (aNumber - anotherNumber) abs <= 1e-6 description: [
			'{1} is not near {2}' format: {
					aNumber.
					anotherNumber } ]
]

{ #category : 'accessing' }
HiGHSTestCase >> defaultTimeLimit [
	"The first test can have to download the library."

	^ 5 minutes
]

{ #category : 'running' }
HiGHSTestCase >> setUp [

	super setUp.
	self class ensureLibrary.
	model := HiGHSModel new
]

{ #category : 'asserting' }
HiGHSTestCase >> should: aBlock raise: anErrorClass saying: aString [

	self
		should: aBlock
		raise: anErrorClass
		whoseDescriptionIncludes: aString
		description: 'The error says what is wrong'
]
