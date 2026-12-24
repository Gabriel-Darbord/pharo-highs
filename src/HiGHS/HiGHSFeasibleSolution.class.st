"
I am the best solution that HiGHS had when it was stopped. I respect all the constraints. My gap says how much better another one could be.

Instance variables:
- ending: a HiGHSEnding, why HiGHS stopped
"
Class {
	#name : 'HiGHSFeasibleSolution',
	#superclass : 'HiGHSSolution',
	#instVars : [
		'ending'
	],
	#category : 'HiGHS-Results',
	#package : 'HiGHS',
	#tag : 'Results'
}

{ #category : 'accessing' }
HiGHSFeasibleSolution >> ending [

	^ ending
]

{ #category : 'initialization' }
HiGHSFeasibleSolution >> ending: anEnding [

	ending := anEnding
]

{ #category : 'accessing' }
HiGHSFeasibleSolution >> explanation [

	^ 'goal {1}, perhaps not the best: {2}, gap {3}' format: {
			  (HiGHSFormulaWriter stringOf: goal).
			  ending text.
			  self gapText }
]

{ #category : 'printing' }
HiGHSFeasibleSolution >> gapText [

	| gap |
	gap := self gap.
	^ gap isInfinite
		  ifTrue: [ 'unknown' ]
		  ifFalse: [ '{1}%' format: { (gap * 100 printShowingDecimalPlaces: 2) } ]
]

{ #category : 'testing' }
HiGHSFeasibleSolution >> wasStopped [

	^ true
]
