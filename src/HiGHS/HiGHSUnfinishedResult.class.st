"
I say that HiGHS stopped before it found a solution, and before it knew whether there is one. Give it more time.

Instance variables:
- ending: a HiGHSEnding, why HiGHS stopped
"
Class {
	#name : 'HiGHSUnfinishedResult',
	#superclass : 'HiGHSNoSolution',
	#instVars : [
		'ending'
	],
	#category : 'HiGHS-Results',
	#package : 'HiGHS',
	#tag : 'Results'
}

{ #category : 'accessing' }
HiGHSUnfinishedResult >> ending [

	^ ending
]

{ #category : 'initialization' }
HiGHSUnfinishedResult >> ending: anEnding [

	ending := anEnding
]

{ #category : 'accessing' }
HiGHSUnfinishedResult >> explanation [

	^ 'no solution yet: {1}' format: { ending text }
]

{ #category : 'testing' }
HiGHSUnfinishedResult >> wasStopped [

	^ true
]
