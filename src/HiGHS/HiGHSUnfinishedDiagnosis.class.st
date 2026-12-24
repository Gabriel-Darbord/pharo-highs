"
I say that HiGHS was stopped, or had no time left, before it knew whether there is a conflict.

Instance variables:
- ending: the HiGHSEnding that says why it stopped
"
Class {
	#name : 'HiGHSUnfinishedDiagnosis',
	#superclass : 'HiGHSDiagnosis',
	#instVars : [
		'ending'
	],
	#category : 'HiGHS-Conflicts',
	#package : 'HiGHS',
	#tag : 'Conflicts'
}

{ #category : 'accessing' }
HiGHSUnfinishedDiagnosis >> ending [
	"Why HiGHS stopped."

	^ ending
]

{ #category : 'initialization' }
HiGHSUnfinishedDiagnosis >> ending: anEnding [

	ending := anEnding
]

{ #category : 'accessing' }
HiGHSUnfinishedDiagnosis >> explanation [

	^ 'no answer yet: ' , ending text
]
