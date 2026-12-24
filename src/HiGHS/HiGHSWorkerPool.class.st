"
I give jobs to workers. Only so many jobs run at the same time, so that HiGHS does not take the whole computer: two, unless `HiGHSWorkerPool maximum:` was sent. The others wait for their turn, in the order in which they came.

Example:

	HiGHSWorkerPool current size ""0""

A job gives its worker back as soon as HiGHS is done with it, and before it waits for the blocks of the user. So such a block can solve a model of its own.

My workers belong to one process of the operating system. When the image is started again, the jobs that it was saved with are lost: they say so, and a new pool begins. Before the image quits, all jobs are stopped. Saving the image does not stop them.

Instance variables:
- guard: held while my lists change
- waiting: the jobs that did not start, the oldest first
- running: a dictionary from each job that runs to its worker
- ending: the jobs that need no worker any more, and wait for the blocks of the user
- idle: the workers without a job
- lost: the workers whose job was cut off, which may still use memory
- count: how many workers I made

Class-side variables:
- current: the pool of this session of the image, or nil
- maximum: how many jobs can run at the same time
"
Class {
	#name : 'HiGHSWorkerPool',
	#superclass : 'Object',
	#instVars : [
		'guard',
		'waiting',
		'running',
		'idle',
		'lost',
		'count',
		'ending'
	],
	#classInstVars : [
		'current',
		'maximum'
	],
	#category : 'HiGHS-Native',
	#package : 'HiGHS',
	#tag : 'Native'
}

{ #category : 'accessing' }
HiGHSWorkerPool class >> current [

	^ current ifNil: [ current := self new ]
]

{ #category : 'class initialization' }
HiGHSWorkerPool class >> initialize [

	SessionManager default registerUserClassNamed: self name
]

{ #category : 'accessing' }
HiGHSWorkerPool class >> maximum [

	^ maximum ifNil: [ maximum := 2 ]
]

{ #category : 'accessing' }
HiGHSWorkerPool class >> maximum: anInteger [
	"How many models can be solved at the same time. Each takes a thread, or more when its options say so."

	maximum := anInteger max: 1.
	self current startNext
]

{ #category : 'system startup' }
HiGHSWorkerPool class >> shutDown: isQuitting [

	isQuitting ifTrue: [ self stopAll ]
]

{ #category : 'system startup' }
HiGHSWorkerPool class >> startUp: isResuming [
	"The threads of another process are gone, and nobody must wait for them."

	| old |
	isResuming ifFalse: [ ^ self ].
	old := current.
	current := nil.
	old ifNotNil: [ old jobs do: [ :each | each beLost ] ]
]

{ #category : 'jobs' }
HiGHSWorkerPool class >> stopAll [
	"Stop all runs, and wait for their end, at most ten seconds. The image does it when it quits. Do it yourself before `Smalltalk exit:`, which ends the process without a word to anyone: a thread that works while the process ends can crash it."

	current ifNotNil: [ :pool | pool stopAllWithin: 10 seconds ]
]

{ #category : 'jobs' }
HiGHSWorkerPool >> add: aJob [

	guard critical: [ waiting addLast: aJob ].
	self startNext
]

{ #category : 'private' }
HiGHSWorkerPool >> ended: aJob [
	"A job that was cut off leaves its thread at work, so its worker takes no other one, and nothing of it is freed.
	The next job starts before this one is finished: this one can wait for a block that needs the next."

	guard critical: [
			| worker |
			worker := running removeKey: aJob.
			(aJob wasCutOff
				 ifTrue: [ lost ]
				 ifFalse: [ idle ]) addLast: worker.
			ending addLast: aJob ].
	self startNext.
	aJob
		endReports;
		finish.
	guard critical: [ ending remove: aJob ]
]

{ #category : 'initialization' }
HiGHSWorkerPool >> initialize [

	super initialize.
	guard := Mutex new.
	waiting := OrderedCollection new.
	running := IdentityDictionary new.
	ending := OrderedCollection new.
	idle := OrderedCollection new.
	lost := OrderedCollection new.
	count := 0
]

{ #category : 'testing' }
HiGHSWorkerPool >> isIdle [
	"Whether no job runs, waits or ends."

	^ guard critical: [ running isEmpty and: [ waiting isEmpty and: [ ending isEmpty ] ] ]
]

{ #category : 'accessing' }
HiGHSWorkerPool >> jobs [
	"Those that run and those that wait."

	^ guard critical: [ running keys asArray , waiting asArray ]
]

{ #category : 'private' }
HiGHSWorkerPool >> newWorker [

	count := count + 1.
	^ HiGHSWorker named: 'HiGHS ' , count printString
]

{ #category : 'jobs' }
HiGHSWorkerPool >> remove: aJob [
	"Answer whether the job was still waiting. Then it never runs."

	^ guard critical: [ (waiting remove: aJob ifAbsent: [ nil ]) isNotNil ]
]

{ #category : 'accessing' }
HiGHSWorkerPool >> size [

	^ guard critical: [ running size + waiting size ]
]

{ #category : 'private' }
HiGHSWorkerPool >> start: aJob [
	"The process belongs to the image, and not to a test that starts it: a test ends each process that it started."

	| worker |
	worker := idle ifEmpty: [ self newWorker ] ifNotEmpty: [ idle removeLast ].
	running at: aJob put: worker.
	DefaultExecutionEnvironment beActiveDuring: [
		[ [ worker work: aJob ] ensure: [ self ended: aJob ] ] forkAt: Processor activePriority named: 'HiGHS job' ]
]

{ #category : 'jobs' }
HiGHSWorkerPool >> startNext [
	"Start the jobs that have room."

	guard critical: [
		[ waiting isNotEmpty and: [ running size < self class maximum ] ] whileTrue: [ self start: waiting removeFirst ] ]
]

{ #category : 'jobs' }
HiGHSWorkerPool >> stopAllWithin: aDuration [
	"A block of a run that ends can still start a new run, so look again for those to stop."

	| deadline |
	deadline := DateAndTime now + aDuration.
	[
		self jobs reject: [ :each | each isStopRequested ] thenDo: [ :each | each stop ].
		self isIdle or: [ DateAndTime now >= deadline ] ] whileFalse: [ (Delay forMilliseconds: 5) wait ]
]
