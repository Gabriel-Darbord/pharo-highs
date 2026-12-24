"
I look at the memory of the whole process while many models are made, solved and dropped, half of them with an error. Nobody frees anything by hand. Start me in a process of its own, on Linux or macOS:

	pharo an.image eval ""HiGHSMemoryCheck run: 10000""
	pharo an.image eval ""HiGHSMemoryCheck runWithoutLog: 10000""

I look at the memory ten times, and compare the second half with the first, because a process always grows at the beginning.

The virtual machine of Pharo loses 80 bytes in each call that HiGHS makes to the image, and HiGHS makes about twenty of them for the log of a small model. So with the log the memory grows by one or two kilobytes for each model. A model that nobody frees would take much more.
"
Class {
	#name : 'HiGHSMemoryCheck',
	#superclass : 'Object',
	#category : 'HiGHS-Tests-Checks',
	#package : 'HiGHS-Tests',
	#tag : 'Checks'
}

{ #category : 'private' }
HiGHSMemoryCheck class >> allowedGrowth [
	"In kilobytes for each model. A model that is not freed takes more than 50."

	^ 4
]

{ #category : 'private' }
HiGHSMemoryCheck class >> collectGarbage [
	"The native memory is freed by another process."

	3 timesRepeat: [
			Smalltalk garbageCollect.
			(Delay forMilliseconds: 50) wait ]
]

{ #category : 'private' }
HiGHSMemoryCheck class >> failWith: aModel kind: anInteger [

	anInteger = 0 ifTrue: [ aModel options at: 'nothing' put: 1 ].
	anInteger = 1 ifTrue: [ aModel minimize: aModel variables last * aModel variables last * -1 ].
	anInteger = 2 ifTrue: [ aModel options at: 'simplex_strategy' put: 1000 ].
	aModel solve
]

{ #category : 'private' }
HiGHSMemoryCheck class >> kilobytes [
	"What the operating system counts for this process, which is the parent of the shell."

	^ (LibC resultOfCommand: 'ps -o rss= -p $PPID') trimBoth asInteger
]

{ #category : 'private' }
HiGHSMemoryCheck class >> newModel: anInteger [
	"The first ten variables are whole numbers in one model of four."

	| random model variables |
	random := Random seed: anInteger.
	model := HiGHSModel new.
	variables := (anInteger \\ 4 = 1
		              ifTrue: [ model integers: 10 from: 0 to: 10 ]
		              ifFalse: [ model variables: 10 from: 0 to: 10 ]) , (model variables: 10 from: 0 to: 10).
	10 timesRepeat: [
		model subjectTo: (HiGHSExpression sumOf: variables times: (variables collect: [ :any | random nextInteger: 20 ])) <= 500 ].
	model maximize: (HiGHSExpression sumOf: variables times: (variables collect: [ :any | random nextInteger: 20 ])).
	^ model
]

{ #category : 'checking' }
HiGHSMemoryCheck class >> run: anInteger [

	^ self run: anInteger with: [ :model |  ]
]

{ #category : 'private' }
HiGHSMemoryCheck class >> run: anInteger with: aBlock [
	"Look at the memory ten times. The block changes each model."

	| sizes growth |
	HiGHSTestCase ensureLibrary.
	sizes := (1 to: 10) collect: [ :step |
			         1 to: anInteger // 10 do: [ :each | self work: each with: aBlock ].
			         self collectGarbage.
			         self say: step * (anInteger // 10).
			         self kilobytes ].
	growth := (sizes last: 5) max - (sizes first: 5) max / (anInteger // 2).
	growth > self allowedGrowth ifTrue: [ self error: 'The memory grows' ].
	^ 'Each model of the second half left {1} KB' format: { ((growth max: 0) roundTo: 0.1) }
]

{ #category : 'checking' }
HiGHSMemoryCheck class >> runWithoutLog: anInteger [

	^ self run: anInteger with: [ :model | model options withoutLog ]
]

{ #category : 'private' }
HiGHSMemoryCheck class >> say: aNumber [

	Stdio stdout
		<< ('{1} models: {2} MB' format: {
						 aNumber.
						 (self kilobytes // 1024) });
		lf;
		flush
]

{ #category : 'private' }
HiGHSMemoryCheck class >> work: anInteger with: aBlock [
	"One model in two ends with an error: of its options, of HiGHS, or of a block."

	| model |
	model := self newModel: anInteger.
	aBlock value: model.
	anInteger odd ifTrue: [
			model solve hasSolution ifFalse: [ self error: 'The model has a solution' ].
			^ self ].
	[
		self failWith: model kind: anInteger // 2 \\ 3.
		self error: 'There was no error' ]
		on: HiGHSError
		do: [ :error | error return ]
]
