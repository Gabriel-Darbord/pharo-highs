"
I am one rule of a conflict: a constraint, or the bounds of a variable. When only one side of it takes part in the conflict, I show that side only. I stay as I am when the model changes later.

Instance variables:
- rule: the HiGHSConstraint or the HiGHSVariable
- lower, upper: the sides that take part. The other one is infinite
- formula: the text that shows them
"
Class {
	#name : 'HiGHSConflictPart',
	#superclass : 'Object',
	#instVars : [
		'rule',
		'lower',
		'upper',
		'formula'
	],
	#category : 'HiGHS-Conflicts',
	#package : 'HiGHS',
	#tag : 'Conflicts'
}

{ #category : 'instance creation' }
HiGHSConflictPart class >> rule: aVariableOrConstraint lower: aNumber upper: anotherNumber [

	^ self new
		  setRule: aVariableOrConstraint lower: aNumber upper: anotherNumber;
		  yourself
]

{ #category : 'accessing' }
HiGHSConflictPart >> formula [

	^ formula
]

{ #category : 'testing' }
HiGHSConflictPart >> isConstraint [
	"Whether I am a constraint, and not the bounds of a variable."

	^ rule isHiGHSConstraint
]

{ #category : 'accessing' }
HiGHSConflictPart >> lower [

	^ lower
]

{ #category : 'accessing' }
HiGHSConflictPart >> name [

	^ rule name
]

{ #category : 'printing' }
HiGHSConflictPart >> printOn: aStream [

	self isConstraint ifTrue: [ aStream << self name << ': ' ].
	aStream << formula
]

{ #category : 'accessing' }
HiGHSConflictPart >> rule [

	^ rule
]

{ #category : 'initialization' }
HiGHSConflictPart >> setRule: aVariableOrConstraint lower: aNumber upper: anotherNumber [

	rule := aVariableOrConstraint.
	lower := aNumber.
	upper := anotherNumber.
	formula := String streamContents: [ :stream | rule printFormulaOn: stream from: lower to: upper ]
]

{ #category : 'accessing' }
HiGHSConflictPart >> upper [

	^ upper
]
