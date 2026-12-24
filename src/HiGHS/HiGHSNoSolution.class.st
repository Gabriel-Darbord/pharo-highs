"
I am an answer without values for the variables. My subclasses say why there are none. Asking me for a value is an error that repeats it.
"
Class {
	#name : 'HiGHSNoSolution',
	#superclass : 'HiGHSResult',
	#category : 'HiGHS-Results',
	#package : 'HiGHS',
	#tag : 'Results'
}

{ #category : 'enumerating' }
HiGHSNoSolution >> ifSolution: aBlock ifNone: anotherBlock [

	^ anotherBlock cull: self
]
