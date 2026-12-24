"
I am a native thread beside the one of the image. I call the functions of HiGHS that can take long, one at a time, and the image goes on meanwhile.

HiGHS calls the image back while it works. My callback takes this call in the image and gives it to the current job, and my thread waits until the job returned.

I am a library for the callback: it asks me for my runner. So Pharo knows that the calls come from my thread, and answers there. A callback that is not told so before it is first used crashes the virtual machine.

HiGHSWorkerPool makes me and keeps me.

Instance variables:
- runner: the TFWorker with the thread
- callback: the FFICallback that HiGHS calls
- job: the HiGHSJob that I work for, or nil
"
Class {
	#name : 'HiGHSWorker',
	#superclass : 'Object',
	#instVars : [
		'runner',
		'callback',
		'job'
	],
	#category : 'HiGHS-Native',
	#package : 'HiGHS',
	#tag : 'Native'
}

{ #category : 'instance creation' }
HiGHSWorker class >> named: aString [

	^ self new
		  setName: aString;
		  yourself
]

{ #category : 'converting' }
HiGHSWorker >> asFFILibrary [

	^ self
]

{ #category : 'private' }
HiGHSWorker >> call: aName file: aFileName with: anAddress [
	"The bytes of the name are pinned, so the garbage collector does not move them while the thread reads them."

	| bytes |
	bytes := HiGHSEngine cString: aFileName.
	bytes pinInMemory.
	^ self
		  call: aName
		  with: {
				  anAddress.
				  bytes tfPointerAddress }
		  types: {
				  TFBasicType pointer.
				  TFBasicType pointer }
]

{ #category : 'working' }
HiGHSWorker >> call: aName with: arguments types: parameterTypes [
	"Call a function that answers an integer. Only this process of the image waits."

	^ runner
		  invokeFunction: (HiGHSLibrary load functionNamed: aName types: parameterTypes returning: TFBasicType sint)
		  withArguments: arguments
]

{ #category : 'accessing' }
HiGHSWorker >> callback [

	^ callback
]

{ #category : 'converting' }
HiGHSWorker >> callbackRunningStrategy [

	^ HiGHSFunctions uniqueInstance callbackRunningStrategy
]

{ #category : 'converting' }
HiGHSWorker >> calloutAPIClass [

	^ HiGHSFunctions uniqueInstance calloutAPIClass
]

{ #category : 'working' }
HiGHSWorker >> findConflictOf: anAddress into: buffers [
	"The buffers take how many variables and constraints there are, their positions, and their sides. The garbage collector must not move them meanwhile."

	| addresses |
	addresses := buffers collect: [ :each |
			             each bytes pinInMemory.
			             each bytes tfPointerAddress ].
	^ self
		  call: 'Highs_getIis'
		  with: { anAddress } , addresses , {
				  ExternalAddress null.
				  ExternalAddress null }
		  types: (Array new: 9 withAll: TFBasicType pointer)
]

{ #category : 'printing' }
HiGHSWorker >> printOn: aStream [

	super printOn: aStream.
	aStream << ' (' << runner name << ')'
]

{ #category : 'working' }
HiGHSWorker >> read: aFileName into: anAddress [

	^ self call: 'Highs_readModel' file: aFileName with: anAddress
]

{ #category : 'working' }
HiGHSWorker >> run: anAddress [

	^ self call: 'Highs_run' with: { anAddress } types: { TFBasicType pointer }
]

{ #category : 'accessing' }
HiGHSWorker >> runner [

	^ runner
]

{ #category : 'initialization' }
HiGHSWorker >> setName: aString [

	runner := TFWorker named: aString.
	callback := FFICallback
		            signature: #( void #( int type #, void #* message #, void #* output #, void #* input #, void #* data ) )
		            block: [ :type :message :output :input :data |
				            job ifNotNil: [ :current |
						            current
							            callback: type
							            message: message
							            output: output
							            input: input ] ].
	callback ffiLibrary: self
]

{ #category : 'working' }
HiGHSWorker >> useThreads: anInteger [
	"HiGHS keeps its threads for the next run, and refuses to run with another number of them. So let them go when the number changes. It says 0 when it has none."

	| present |
	present := self call: 'Highs_getThreadSchedulerNumThreads' with: #(  ) types: #(  ).
	(present = 0 or: [ present = anInteger ]) ifTrue: [ ^ self ].
	self call: 'Highs_resetThreadScheduler' with: #( 1 ) types: { TFBasicType sint }
]

{ #category : 'working' }
HiGHSWorker >> work: aJob [
	"Give my native thread and my callback to a job, until it is done."

	job := aJob.
	[ aJob workWith: self ] ensure: [ job := nil ]
]

{ #category : 'working' }
HiGHSWorker >> write: anAddress to: aFileName [

	^ self call: 'Highs_writeModel' file: aFileName with: anAddress
]
