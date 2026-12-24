"
I am the MPS format, a table column by column that all solvers read. Its names cannot hold spaces.
"
Class {
	#name : 'HiGHSMPSFormat',
	#superclass : 'HiGHSFileFormat',
	#category : 'HiGHS-Files',
	#package : 'HiGHS',
	#tag : 'Files'
}

{ #category : 'accessing' }
HiGHSMPSFormat class >> extension [

	^ 'mps'
]

{ #category : 'testing' }
HiGHSMPSFormat >> allows: aCharacter [

	^ aCharacter asInteger > 32 and: [ aCharacter isSeparator not ]
]

{ #category : 'testing' }
HiGHSMPSFormat >> isReserved: aString [
	"HiGHS gives these names to parts of the file, and takes a variable or a constraint for them."

	^ #( 'RHS_V' 'BOUND' 'RANGE' ) includes: aString
]
