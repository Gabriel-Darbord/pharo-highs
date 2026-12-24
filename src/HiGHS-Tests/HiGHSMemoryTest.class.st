"
I look that the native memory of models is freed, by hand and by the garbage collector, and that a model survives a new session of the image.
"
Class {
	#name : 'HiGHSMemoryTest',
	#superclass : 'HiGHSTestCase',
	#category : 'HiGHS-Tests-Solving',
	#package : 'HiGHS-Tests',
	#tag : 'Solving'
}

{ #category : 'helpers' }
HiGHSMemoryTest >> fillModel [

	| chairs |
	chairs := model integer: 'chairs' from: 0.
	model subjectTo: 2 * chairs <= 25.
	model maximize: chairs
]

{ #category : 'tests' }
HiGHSMemoryTest >> testConflictFreesItsCopy [

	| before |
	self fillModel.
	before := self weightAfterCollecting.
	model conflict.
	self assert: HiGHSHandle totalWeight equals: before
]

{ #category : 'tests' }
HiGHSMemoryTest >> testDroppedModelsAreFreed [

	| before |
	before := self weightAfterCollecting.
	30 timesRepeat: [
			model := HiGHSModel new.
			self fillModel.
			model solve ].
	self assert: HiGHSHandle totalWeight > before.
	model := nil.
	self assert: self weightAfterCollecting equals: before
]

{ #category : 'tests' }
HiGHSMemoryTest >> testDroppedModelsAreFreedAfterAnError [

	| before |
	before := self weightAfterCollecting.
	30 timesRepeat: [
			model := HiGHSModel new.
			self fillModel.
			model options at: 'nothing' put: 1.
			self should: [ model solve ] raise: HiGHSOptionError ].
	model := nil.
	self assert: self weightAfterCollecting equals: before
]

{ #category : 'tests' }
HiGHSMemoryTest >> testHandleOfAnotherSessionIsNotUsed [
	"As after the image was saved and started again: the address means nothing in the new process."

	| old |
	self fillModel.
	model solve.
	old := model engine handle.
	[
		old instVarNamed: 'session' put: Object new.
		self deny: old isOpen.
		self should: [ old address ] raise: HiGHSSolveError.
		self assert: model engine isNil.
		self assert: model solve goal equals: 12.
		self deny: model engine handle identicalTo: old ] ensure: [
			old instVarNamed: 'session' put: Smalltalk session.
			old close ]
]

{ #category : 'tests' }
HiGHSMemoryTest >> testLargerModelWeighsMore [

	| small |
	self fillModel.
	model solve.
	small := model engine handle weight.
	model variables: 1000 from: 0 to: 1.
	model solve.
	self assert: model engine handle weight > (small + 100000)
]

{ #category : 'tests' }
HiGHSMemoryTest >> testReleaseFreesAtOnce [

	| handle |
	self fillModel.
	model solve.
	handle := model engine handle.
	self assert: handle weight > 0.
	model release.
	self deny: handle isOpen.
	self assert: handle weight equals: 0
]

{ #category : 'tests' }
HiGHSMemoryTest >> testReleaseTwice [

	self fillModel.
	model
		solve;
		release;
		release.
	self assert: model engine isNil
]

{ #category : 'tests' }
HiGHSMemoryTest >> testReleasedModelCanBeSolved [

	self fillModel.
	model
		solve;
		release.
	self assert: model solve goal equals: 12
]

{ #category : 'tests' }
HiGHSMemoryTest >> testSolutionStaysWhenItsModelIsReleased [

	| solution |
	self fillModel.
	solution := model solve.
	model release.
	self assert: (solution at: model variables first) equals: 12
]

{ #category : 'helpers' }
HiGHSMemoryTest >> weightAfterCollecting [
	"What the living models hold, once all dead ones were finalized. This happens in another process."

	| before |
	before := -1.
	[ before = HiGHSHandle totalWeight ] whileFalse: [
			before := HiGHSHandle totalWeight.
			3 timesRepeat: [ Smalltalk garbageCollect ].
			(Delay forMilliseconds: 50) wait ].
	^ before
]
