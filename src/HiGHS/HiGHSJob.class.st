"
I am a piece of work that HiGHS does for a model, in a native thread beside the image. The image goes on meanwhile. My subclasses solve a model, read or write its file, and look for a conflict.

I am started once. Then #result waits for the end and answers what came out, or signals the error that ended me. #stop ends me early.

While I work, the model cannot be changed.

Instance variables:
- model: the model
- engine: the HiGHSEngine whose native memory I use
- guard: held while my state changes
- state: #new, #waiting, #working, #ending or #finished
- stopRequested: whether somebody sent #stop
- error: the error that ended me, or nil
- done: a semaphore that is signalled when I am finished
- lines: what HiGHS wrote
- result: what came out, or nil before that
"
Class {
	#name : 'HiGHSJob',
	#superclass : 'Object',
	#instVars : [
		'model',
		'engine',
		'guard',
		'state',
		'stopRequested',
		'error',
		'done',
		'lines',
		'result'
	],
	#category : 'HiGHS-Solving',
	#package : 'HiGHS',
	#tag : 'Solving'
}

{ #category : 'instance creation' }
HiGHSJob class >> on: aModel [

	^ self new
		  setModel: aModel;
		  yourself
]

{ #category : 'private - working' }
HiGHSJob >> beLost [
	"The image was started again, and my thread is not there any more: nothing can be told to HiGHS."

	state := #ending.
	self fail: (HiGHSSolveError new messageText: 'The image was saved while HiGHS worked, and started again: solve the model again').
	self finish
]

{ #category : 'private - working' }
HiGHSJob >> beStoppedBeforeWork [

	self fail: (HiGHSSolveError new messageText: 'The work was stopped before it began')
]

{ #category : 'private - working' }
HiGHSJob >> callHiGHSWith: aWorker [
	"Answer the status that HiGHS gives."

	self subclassResponsibility
]

{ #category : 'private - callbacks' }
HiGHSJob >> callback: aType message: message output: output input: input [
	"HiGHS calls from its thread, and waits. I must answer quickly and without an error."

	self keepErrorsOf: [ self handle: aType message: message output: output ].
	(stopRequested and: [ input isNull not ]) ifTrue: [ input int32AtOffset: 0 put: 1 ]
]

{ #category : 'private - callbacks' }
HiGHSJob >> callbackTypes [
	"The kinds of calls that I want from the beginning. 0 is a line of the log."

	^ #( 0 )
]

{ #category : 'private - callbacks' }
HiGHSJob >> endCallbacks [
	"HiGHS must not call the image while the image calls it: both would wait forever."

	HiGHSFunctions uniqueInstance setCallback: engine address to: ExternalAddress null data: ExternalAddress null
]

{ #category : 'private - working' }
HiGHSJob >> endReports [
	"HiGHS is done, and another job may already have my worker. Wait here for what the user does with my news, before I am finished."

	
]

{ #category : 'private - working' }
HiGHSJob >> fail: anError [
	"The first error is the one that counts. It makes me stop."

	error ifNil: [ error := anError ].
	self requestStop
]

{ #category : 'private - working' }
HiGHSJob >> finish [

	self wasCutOff ifTrue: [
			self fail: (HiGHSSolveError new messageText: 'The process of this work was terminated').
			engine abandon ].
	state := #finished.
	model jobEnded: self.
	done signal
]

{ #category : 'private - callbacks' }
HiGHSJob >> handle: aType message: message output: output [

	aType = 0 ifTrue: [ lines addLast: message utf8StringFromCString ]
]

{ #category : 'initialization' }
HiGHSJob >> initialize [

	super initialize.
	guard := Mutex new.
	state := #new.
	stopRequested := false.
	done := Semaphore new.
	lines := OrderedCollection new
]

{ #category : 'private - callbacks' }
HiGHSJob >> interrupt [
	"Switch on the calls that ask whether to stop. They are off until then, because they are many."

	self startCallbackTypes: self interruptTypes
]

{ #category : 'private - callbacks' }
HiGHSJob >> interruptTypes [
	"HiGHS asks with these whether it must stop: in the simplex method, the interior point method, the search with whole numbers, and the methods for quadratic models and for very large ones."

	^ #( 1 2 6 11 12 )
]

{ #category : 'testing' }
HiGHSJob >> isFinished [

	^ state = #finished
]

{ #category : 'testing' }
HiGHSJob >> isStopRequested [

	^ stopRequested
]

{ #category : 'testing' }
HiGHSJob >> isWaiting [
	"Whether other models are solved first."

	^ state = #waiting
]

{ #category : 'private - working' }
HiGHSJob >> keepErrorsOf: aBlock [

	[
		aBlock
			on: HiGHSError
			do: [ :signalled | self fail: signalled withoutContext ] ]
		on: Error
		do: [ :signalled | self fail: (HiGHSSolveError cause: signalled) ]
]

{ #category : 'accessing' }
HiGHSJob >> log [
	"What HiGHS wrote until now."

	^ String streamContents: [ :stream | lines do: [ :each | stream nextPutAll: each ] ]
]

{ #category : 'accessing' }
HiGHSJob >> model [

	^ model
]

{ #category : 'private - working' }
HiGHSJob >> performWith: aWorker [
	"The state is #working exactly while the native thread is inside HiGHS, for only then can it be interrupted."

	| status |
	self prepareWith: aWorker.
	guard critical: [
			self startCallbacks: self callbackTypes with: aWorker callback.
			stopRequested ifTrue: [ self interrupt ].
			state := #working ].
	status := self callHiGHSWith: aWorker.
	guard critical: [
			state := #ending.
			self endCallbacks ].
	self readResult: status
]

{ #category : 'private - working' }
HiGHSJob >> prepareWith: aWorker [

	
]

{ #category : 'printing' }
HiGHSJob >> printOn: aStream [

	super printOn: aStream.
	aStream << ' (' << state << ')'
]

{ #category : 'private - working' }
HiGHSJob >> readResult: aStatus [

	self subclassResponsibility
]

{ #category : 'private - working' }
HiGHSJob >> requestStop [

	stopRequested := true.
	guard critical: [ state = #working ifTrue: [ self interrupt ] ]
]

{ #category : 'working' }
HiGHSJob >> result [
	"Wait until I am finished, and answer what came out. When an error ended me, signal it here."

	self wait.
	error ifNotNil: [ error copy signal ].
	^ result
]

{ #category : 'initialization' }
HiGHSJob >> setModel: aModel [

	model := aModel
]

{ #category : 'working' }
HiGHSJob >> start [
	"Begin, and answer at once."

	state = #new ifFalse: [ HiGHSModelBusyError signal: 'This run was already started. Make a new one.' ].
	engine := self takeEngine.
	state := #waiting.
	HiGHSWorkerPool current add: self
]

{ #category : 'private - callbacks' }
HiGHSJob >> startCallbackTypes: types [

	types do: [ :each | HiGHSFunctions uniqueInstance startCallback: engine address type: each ]
]

{ #category : 'private - callbacks' }
HiGHSJob >> startCallbacks: types with: aCallback [

	HiGHSFunctions uniqueInstance setCallback: engine address to: aCallback data: ExternalAddress null.
	self startCallbackTypes: types
]

{ #category : 'working' }
HiGHSJob >> stop [
	"End early. HiGHS looks for it between its steps, so it takes a moment, and longer for a very large model. #result then answers the best that was found."

	(HiGHSWorkerPool current remove: self) ifTrue: [
			self beStoppedBeforeWork.
			^ self finish ].
	self requestStop
]

{ #category : 'private - working' }
HiGHSJob >> takeEngine [
	"Answer the copy of the model that HiGHS works on, and make the model busy."

	^ model engineFor: self
]

{ #category : 'working' }
HiGHSJob >> wait [
	"Wait until I am finished. The other processes of the image go on."

	state = #new ifTrue: [ self start ].
	[ self isFinished ] whileFalse: [
			done wait.
			done signal ]
]

{ #category : 'testing' }
HiGHSJob >> wasCutOff [
	"Whether my process was terminated while the native thread worked."

	^ state = #working
]

{ #category : 'private - working' }
HiGHSJob >> workWith: aWorker [
	"Called in a process of my own. An error waits for who asks for the result."

	self keepErrorsOf: [ self performWith: aWorker ]
]
