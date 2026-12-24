"
I am a small set of rules that contradict each other: constraints, and bounds of variables. When one of them is taken away, the others agree. So to make the model possible, change at least one of them. A model can have several conflicts, and I am only one: look again after the change.

Example:

	| model chairs |
	model := HiGHSModel new.
	chairs := model variable: 'chairs' from: 0 to: 10.
	model subjectTo: 2 * chairs >= 30 named: 'order'.
	model subjectTo: chairs <= 50 named: 'room'.
	model conflict parts ""an Array(order: 2 chairs >= 30 chairs <= 10)""

Instance variables:
- parts: an array of HiGHSConflictPart
"
Class {
	#name : 'HiGHSConflict',
	#superclass : 'HiGHSDiagnosis',
	#instVars : [
		'parts'
	],
	#category : 'HiGHS-Conflicts',
	#package : 'HiGHS',
	#tag : 'Conflicts'
}

{ #category : 'accessing' }
HiGHSConflict >> constraints [

	^ parts select: [ :each | each isConstraint ] thenCollect: [ :each | each rule ]
]

{ #category : 'accessing' }
HiGHSConflict >> explanation [
	"All my rules, when they are not too many to read."

	^ String streamContents: [ :stream |
			  parts size = 1
				  ifTrue: [ stream << 'this rule cannot be respected: ' ]
				  ifFalse: [ stream << 'these ' << parts size printString << ' rules contradict each other: ' ].
			  (parts first: (parts size min: 20)) do: [ :each | stream print: each ] separatedBy: [ stream << '; ' ].
			  parts size > 20 ifTrue: [ stream << '; ...' ] ]
]

{ #category : 'testing' }
HiGHSConflict >> hasConflict [

	^ true
]

{ #category : 'enumerating' }
HiGHSConflict >> ifConflict: aBlock ifNone: anotherBlock [

	^ aBlock cull: self
]

{ #category : 'accessing' }
HiGHSConflict >> parts [
	"The rules, constraints first."

	^ parts
]

{ #category : 'initialization' }
HiGHSConflict >> setParts: anArray [

	parts := anArray
]

{ #category : 'accessing' }
HiGHSConflict >> variables [
	"Those whose bounds take part."

	^ parts reject: [ :each | each isConstraint ] thenCollect: [ :each | each rule ]
]
