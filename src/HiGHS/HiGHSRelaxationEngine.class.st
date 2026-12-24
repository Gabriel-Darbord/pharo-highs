"
I am a copy of an easier model, which HiGHS uses to look for a conflict. It has no goal, and its variables can take broken numbers. A semicontinuous variable can take all numbers from zero to its upper bound.

When nothing respects the constraints of this model, nothing respects those of the real one.
"
Class {
	#name : 'HiGHSRelaxationEngine',
	#superclass : 'HiGHSEngine',
	#category : 'HiGHS-Native',
	#package : 'HiGHS',
	#tag : 'Native'
}

{ #category : 'solving' }
HiGHSRelaxationEngine >> applyConflictOptions: options [
	"HiGHS first solves a model that says which constraints can be to blame, and then takes away one bound after the other: 2 and 4. The limit of time has another name here. HiGHS asks after each step whether it must stop, because it solves many models of a few steps."

	self applyOptions: options withProgress: false.
	self
		setOption: 'solver' to: 'choose';
		setOption: 'iis_strategy' to: 2 + 4;
		setOption: 'iis_time_limit' to: (options at: 'time_limit' ifAbsent: [ Float infinity ])
]

{ #category : 'private' }
HiGHSRelaxationEngine >> costOf: aVariable [

	^ 0
]

{ #category : 'private' }
HiGHSRelaxationEngine >> kindsOf: variables [

	^ ExternalAddress null
]

{ #category : 'private' }
HiGHSRelaxationEngine >> lowerOf: aVariable [

	^ aVariable relaxedLower
]

{ #category : 'private' }
HiGHSRelaxationEngine >> passGoal [

	goalIsOld := false
]

{ #category : 'solving' }
HiGHSRelaxationEngine >> status [

	^ functions modelStatus: self address
]
