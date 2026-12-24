"
I am a library for tests: I look only in the directories that a test gives, and my path is not the one of the real library.
"
Class {
	#name : 'HiGHSTestLibrary',
	#superclass : 'HiGHSLibrary',
	#classInstVars : [
		'directories'
	],
	#category : 'HiGHS-Tests-Native',
	#package : 'HiGHS-Tests',
	#tag : 'Native'
}

{ #category : 'finding' }
HiGHSTestLibrary class >> directories [

	^ directories ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
HiGHSTestLibrary class >> directories: aCollection [

	directories := aCollection
]

{ #category : 'initialization' }
HiGHSTestLibrary class >> forgetAll [
	"Begin like an image that loaded nothing."

	path := nil.
	directories := nil.
	current := nil.
	refused := nil
]

{ #category : 'finding' }
HiGHSTestLibrary class >> variableName [

	^ 'HIGHS_LIBRARY_FOR_TESTS'
]
