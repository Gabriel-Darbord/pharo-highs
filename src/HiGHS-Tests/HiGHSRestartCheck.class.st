"
I check what happens to models, solutions and runs when the image is saved, started again or left. A unit test cannot do that, so I work in steps, each in its own process. scripts/check_restart.sh starts them, on a copy of an image, with a time limit:

	pharo copy.image eval ""HiGHSRestartCheck saveAndQuit""
	pharo copy.image eval ""30 seconds wait. Smalltalk exit: 1""

	pharo copy.image eval ""HiGHSRestartCheck saveAndGoOn""
	pharo copy.image eval ""30 seconds wait. Smalltalk exit: 1""

	pharo copy.image eval ""HiGHSRestartCheck leaveBy: [ Smalltalk snapshot: false andQuit: true ]""

The first and the third one save the copy. The saved image goes on in the next process, where it was: after the save. It ends that process before the 30 seconds are over.

Class-side variables:
- model: solved before the save
- solution: its answer
- runs: more runs of hard models than HiGHS works on at once, so that the last one waits
"
Class {
	#name : 'HiGHSRestartCheck',
	#superclass : 'Object',
	#classInstVars : [
		'model',
		'solution',
		'runs'
	],
	#category : 'HiGHS-Tests-Checks',
	#package : 'HiGHS-Tests',
	#tag : 'Checks'
}

{ #category : 'checking' }
HiGHSRestartCheck class >> leaveBy: aBlock [
	"The block ends the process while HiGHS works."

	self prepare.
	self say: 'Leaving during a run'.
	aBlock value.
	self error: 'The process went on'
]

{ #category : 'private' }
HiGHSRestartCheck class >> prepare [
	"Solve a model, and start runs."

	| x |
	HiGHSTestCase ensureLibrary.
	model := HiGHSModel new.
	x := model integer: 'x' from: 0.
	model subjectTo: 2 * x <= 25.
	model maximize: x.
	solution := model solve.
	runs := (1 to: HiGHSWorkerPool maximum + 1) collect: [ :each | self startHardRun ].
	self wait: [ runs first hasImprovement ]
]

{ #category : 'checking' }
HiGHSRestartCheck class >> saveAndGoOn [
	"Save the image during a run, and go on. The saved image goes on from the same place when it is started, without the runs."

	| before |
	self prepare.
	before := Smalltalk session.
	Smalltalk snapshot: true andQuit: false.
	Smalltalk session == before ifFalse: [
			runs do: [ :each | self verifyLost: each ].
			self verifyAndLeave ].
	(runs anySatisfy: [ :each | each isFinished ]) ifTrue: [ self error: 'The save ended a run' ].
	runs do: [ :each | each stop ].
	runs first result hasSolution ifFalse: [ self error: 'The run lost its best solution' ].
	runs do: [ :each | each result ].
	self verifyModel.
	^ 'The process went on after the save'
]

{ #category : 'checking' }
HiGHSRestartCheck class >> saveAndQuit [
	"Save the image during a run, and quit. The saved image goes on from the same place when it is started. The runs were stopped before the save, so they have an answer."

	self prepare.
	Smalltalk snapshot: true andQuit: true.
	(runs allSatisfy: [ :each | each result ending isStop ]) ifFalse: [ self error: 'A run was not stopped before the save' ].
	self verifyAndLeave
]

{ #category : 'private' }
HiGHSRestartCheck class >> say: aString [

	Stdio stdout
		nextPutAll: aString;
		lf;
		flush
]

{ #category : 'private' }
HiGHSRestartCheck class >> startHardRun [

	| hard |
	hard := HiGHSModel new.
	HiGHSTestCase new makeHard: hard.
	^ hard newRun
		  start;
		  yourself
]

{ #category : 'private' }
HiGHSRestartCheck class >> verifyAndLeave [
	"What was read is still there, and the models can be solved again."

	self verifyModel.
	self verifyNewRun.
	model := solution := runs := nil.
	3 timesRepeat: [ Smalltalk garbageCollect ].
	self say: 'The restart check passed'.
	Smalltalk exit: 0
]

{ #category : 'private' }
HiGHSRestartCheck class >> verifyLost: aRun [
	"The run says that it was lost, and what to do."

	[ aRun result ]
		on: HiGHSSolveError
		do: [ :error | (error messageText includesSubstring: 'solve the model again') ifTrue: [ ^ self ] ].
	self error: 'A run does not say that it was lost'
]

{ #category : 'private' }
HiGHSRestartCheck class >> verifyModel [

	| x |
	x := model variables first.
	(solution at: x) = 12 ifFalse: [ self error: 'The solution changed' ].
	x upper: 7.
	model solve goal = 7 ifFalse: [ self error: 'The model has another answer' ].
	x upper: Float infinity
]

{ #category : 'private' }
HiGHSRestartCheck class >> verifyNewRun [
	"The model of a lost run is not busy any more."

	| run |
	run := runs first model newRun.
	run start.
	self wait: [ run hasImprovement ].
	run stop.
	run result hasSolution ifFalse: [ self error: 'The new run gave no solution' ]
]

{ #category : 'private' }
HiGHSRestartCheck class >> wait: aBlock [

	aBlock whileFalse: [ (Delay forMilliseconds: 10) wait ]
]
