"
I solve a model once. `HiGHSModel>>solve` makes me and waits for me. Make me yourself to do something else meanwhile, to see the progress, or to stop early.

Example:

	| model x run |
	model := HiGHSModel new.
	x := model integer: 'x' from: 0 to: 10.
	model maximize: x.
	run := model newRun.
	run
		onImprovement: [ :solution | Transcript crShow: solution goal ];
		start.
	(Delay forMilliseconds: 100) wait.
	run stop.
	run result goal ""10.0""

The blocks are evaluated one after the other in a process of their own, while HiGHS goes on. A slow block does not slow HiGHS down, but #result waits for it. When a block fails, I stop, and #result signals the error. To show something in a window, a block must use `defer:`.

Instance variables:
- progressBlock, improvementBlock, logBlock: what the user wants to know, each nil when nothing was asked
- events: a queue of blocks for the reporter
- reporter: the process that evaluates them, or nil
- reported: a semaphore that is signalled when the reporter is done
- startTime: when I began, in milliseconds of the clock of the image
- best: the last HiGHSImprovement, or nil
- progress: the HiGHSProgress that the reporter did not take yet, or nil. When a new one comes first, it replaces it
"
Class {
	#name : 'HiGHSRun',
	#superclass : 'HiGHSJob',
	#instVars : [
		'progressBlock',
		'improvementBlock',
		'logBlock',
		'events',
		'reporter',
		'reported',
		'startTime',
		'best',
		'progress'
	],
	#category : 'HiGHS-Solving',
	#package : 'HiGHS',
	#tag : 'Solving'
}

{ #category : 'private - working' }
HiGHSRun >> beStoppedBeforeWork [

	result := HiGHSUnfinishedResult new
		          setModel: model
		          seconds: 0
		          iterations: 0
		          nodes: 0
		          log: '';
		          ending: HiGHSEnding stopped
]

{ #category : 'accessing' }
HiGHSRun >> best [
	"The best solution until now, a HiGHSImprovement."

	^ best ifNil: [ HiGHSAnswerError signal: 'No solution was found on the way until now' ]
]

{ #category : 'private - working' }
HiGHSRun >> callHiGHSWith: aWorker [

	^ aWorker run: engine address
]

{ #category : 'private - callbacks' }
HiGHSRun >> callbackTypes [
	"4 is a better solution, 5 the progress of the search with whole numbers, and the others are the steps of the other methods."

	^ progressBlock ifNil: [ #( 0 4 ) ] ifNotNil: [ #( 0 4 5 1 2 11 12 ) ]
]

{ #category : 'private - reporting' }
HiGHSRun >> endReporter [

	reporter ifNil: [ ^ self ].
	events nextPut: nil.
	reported wait
]

{ #category : 'private - callbacks' }
HiGHSRun >> handle: aType message: message output: output [

	aType = 0 ifTrue: [ ^ self handleLog: message utf8StringFromCString ].
	aType = 4 ifTrue: [ ^ self handleImprovement: output ].
	progressBlock ifNotNil: [ self handleProgress: output isSearch: aType = 5 ]
]

{ #category : 'private - callbacks' }
HiGHSRun >> handleImprovement: output [
	"The offsets are those of the fields of HighsCallbackDataOut."

	| improvement |
	improvement := (HiGHSImprovement
		                variables: model variables
		                numbers: (HiGHSFloatBuffer copyFrom: (output pointerAtOffset: 88) size: model numberOfVariables))
		               setGoal: (output float64AtOffset: 40) bound: (output float64AtOffset: 72) seconds: self seconds;
		               yourself.
	best := improvement.
	improvementBlock ifNotNil: [ events nextPut: [ improvementBlock value: improvement ] ]
]

{ #category : 'private - callbacks' }
HiGHSRun >> handleLog: aString [

	lines addLast: aString.
	logBlock ifNotNil: [ events nextPut: [ logBlock value: aString ] ]
]

{ #category : 'private - callbacks' }
HiGHSRun >> handleProgress: output isSearch: aBoolean [
	"The offsets are those of the fields of HighsCallbackDataOut. Only the search with whole numbers fills all of them."

	| previous |
	previous := progress.
	progress := aBoolean
		            ifTrue: [
				            HiGHSProgress new
					            setSeconds: self seconds
					            iterations: (output int64AtOffset: 56)
					            nodes: (output int64AtOffset: 48)
					            goal: (output float64AtOffset: 64)
					            bound: (output float64AtOffset: 72) ]
		            ifFalse: [
				            HiGHSProgress new
					            setSeconds: self seconds
					            iterations: (#( 24 28 32 36 ) inject: 0 into: [ :sum :each | sum + ((output int32AtOffset: each) max: 0) ])
					            nodes: 0
					            goal: Float infinity * model sense
					            bound: Float infinity * model sense negated ].
	previous ifNil: [ events nextPut: [ self reportProgress ] ]
]

{ #category : 'accessing' }
HiGHSRun >> hasImprovement [
	"Whether a solution was found on the way."

	^ best isNotNil
]

{ #category : 'blocks' }
HiGHSRun >> onImprovement: aBlock [
	"Evaluate the block with each better solution that is found, a HiGHSImprovement. Only a model with whole numbers has them."

	improvementBlock := aBlock
]

{ #category : 'blocks' }
HiGHSRun >> onLog: aBlock [
	"Evaluate the block with each piece of text that HiGHS writes."

	logBlock := aBlock
]

{ #category : 'blocks' }
HiGHSRun >> onProgress: aBlock [
	"Evaluate the block with a HiGHSProgress from time to time. A small model is solved before there is one."

	progressBlock := aBlock
]

{ #category : 'private - working' }
HiGHSRun >> performWith: aWorker [

	[ super performWith: aWorker ] ensure: [ self endReporter ]
]

{ #category : 'private - working' }
HiGHSRun >> prepareWith: aWorker [

	engine applyOptions: model options withProgress: progressBlock isNotNil.
	model start ifNotNil: [ :point | engine startFrom: point ].
	aWorker useThreads: (model options at: 'threads' ifAbsent: [ 0 ]).
	self startReporter.
	startTime := Time millisecondClockValue
]

{ #category : 'private - working' }
HiGHSRun >> readResult: aStatus [

	aStatus = -1 ifTrue: [ HiGHSSolveError signalFor: model log: self log ].
	result := engine resultWithLog: self log.
	model solved: result
]

{ #category : 'private - reporting' }
HiGHSRun >> report [
	"The last event is nil."

	[
		events next ifNil: [ false ] ifNotNil: [ :event |
				self keepErrorsOf: [ error ifNil: [ event value ] ].
				true ] ] whileTrue
]

{ #category : 'private - reporting' }
HiGHSRun >> reportProgress [

	| current |
	current := progress.
	progress := nil.
	progressBlock value: current
]

{ #category : 'private' }
HiGHSRun >> seconds [

	^ (Time millisecondsSince: startTime) / 1000.0
]

{ #category : 'working' }
HiGHSRun >> solve [
	"Wait for the result. When this process is terminated meanwhile, HiGHS stops too."

	^ [ self result ] ifCurtailed: [ self stop ]
]

{ #category : 'working' }
HiGHSRun >> start [

	model checkSolvable.
	super start
]

{ #category : 'private - reporting' }
HiGHSRun >> startReporter [
	"The process belongs to the image, and not to a test that starts it."

	events := AtomicSharedQueue new.
	reported := Semaphore new.
	({
		 progressBlock.
		 improvementBlock.
		 logBlock } allSatisfy: [ :each | each isNil ]) ifTrue: [ ^ self ].
	reporter := [ [ self report ] ensure: [ reported signal ] ] newProcess.
	reporter name: 'HiGHS run blocks'.
	reporter resume
]

{ #category : 'working' }
HiGHSRun >> wait [

	Processor activeProcess == reporter ifTrue: [
		HiGHSModelBusyError signal: 'A block of a run cannot wait for the end of the run, which waits for the block' ].
	super wait
]
