"
I hold numbers of the C type double.
"
Class {
	#name : 'HiGHSFloatBuffer',
	#superclass : 'HiGHSBuffer',
	#category : 'HiGHS-Native',
	#package : 'HiGHS',
	#tag : 'Native'
}

{ #category : 'accessing' }
HiGHSFloatBuffer class >> bytesPerNumber [

	^ 8
]

{ #category : 'accessing' }
HiGHSFloatBuffer >> at: anIndex [

	^ bytes float64AtOffset: (anIndex - 1) * 8
]

{ #category : 'accessing' }
HiGHSFloatBuffer >> at: anIndex put: aNumber [

	^ bytes float64AtOffset: (anIndex - 1) * 8 put: aNumber asFloat
]
