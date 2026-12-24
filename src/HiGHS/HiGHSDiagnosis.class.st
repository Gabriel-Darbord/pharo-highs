"
I say why a model is impossible, or why there is no simple reason. `HiGHSModel>>conflict` answers me. Each of my subclasses is another answer:

- HiGHSConflict: these few rules contradict each other
- HiGHSNoConflict: the rules agree, so the model is possible
- HiGHSNoConflictWithoutWholes: the rules agree while whole-number variables may take broken numbers
- HiGHSUnfinishedDiagnosis: HiGHS was stopped before it knew

Example:

	| model x |
	model := HiGHSModel new.
	x := model variable: 'x' from: 0 to: 10.
	model subjectTo: 2 * x >= 30.
	model conflict
		ifConflict: [ :conflict | conflict parts ]
		ifNone: [ :diagnosis | diagnosis explanation ] ""an Array(c1: 2 x >= 30 x <= 10)""

Instance variables:
- model: the model
"
Class {
	#name : 'HiGHSDiagnosis',
	#superclass : 'Object',
	#instVars : [
		'model'
	],
	#category : 'HiGHS-Conflicts',
	#package : 'HiGHS',
	#tag : 'Conflicts'
}

{ #category : 'instance creation' }
HiGHSDiagnosis class >> on: aModel [

	^ self new
		  setModel: aModel;
		  yourself
]

{ #category : 'accessing' }
HiGHSDiagnosis >> constraints [

	^ self signalNoConflict
]

{ #category : 'accessing' }
HiGHSDiagnosis >> explanation [
	"What I mean, in a sentence."

	self subclassResponsibility
]

{ #category : 'testing' }
HiGHSDiagnosis >> hasConflict [

	^ false
]

{ #category : 'enumerating' }
HiGHSDiagnosis >> ifConflict: aBlock ifNone: anotherBlock [
	"Evaluate one of the blocks with me."

	^ anotherBlock cull: self
]

{ #category : 'accessing' }
HiGHSDiagnosis >> model [

	^ model
]

{ #category : 'accessing' }
HiGHSDiagnosis >> parts [

	^ self signalNoConflict
]

{ #category : 'printing' }
HiGHSDiagnosis >> printOn: aStream [

	aStream << 'a ' << self class name << ' (' << self explanation << ')'
]

{ #category : 'initialization' }
HiGHSDiagnosis >> setModel: aModel [

	model := aModel
]

{ #category : 'private' }
HiGHSDiagnosis >> signalNoConflict [

	HiGHSAnswerError signal: ('There is no conflict to read: {1}' format: { self explanation })
]

{ #category : 'accessing' }
HiGHSDiagnosis >> variables [

	^ self signalNoConflict
]
