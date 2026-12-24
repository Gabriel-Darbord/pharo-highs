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
	"HiGHS takes the first word of a line for the beginning of a part of the file, whatever its case, when it is one of these five. The others are words that HiGHS writes in a line, and does not tell from a name."

	^ (#( 'NAME' 'OBJSENSE' 'QSECTION' 'QCMATRIX' 'CSECTION' ) includes: aString asUppercase) or: [
		  #( 'RHS_V' 'BOUND' 'RANGE' '''MARKER''' ) includes: aString ]
]
