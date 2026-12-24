"
I hold numbers of the C type HighsInt, which has 32 bits in the library that this binding uses.
"
Class {
	#name : 'HiGHSIntegerBuffer',
	#superclass : 'HiGHSBuffer',
	#category : 'HiGHS-Native',
	#package : 'HiGHS',
	#tag : 'Native'
}

{ #category : 'accessing' }
HiGHSIntegerBuffer class >> bytesPerNumber [

	^ 4
]

{ #category : 'accessing' }
HiGHSIntegerBuffer >> at: anIndex [

	^ bytes int32AtOffset: (anIndex - 1) * 4
]

{ #category : 'accessing' }
HiGHSIntegerBuffer >> at: anIndex put: anInteger [

	^ bytes int32AtOffset: (anIndex - 1) * 4 put: anInteger
]
