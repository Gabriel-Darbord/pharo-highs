"
I hold the address of one object of HiGHS, which owns all the native memory of a model. I free it once: when I am told to, or when the garbage collector finds that nobody uses me.

The garbage collector does not see native memory, so it would let many dropped models pile up. My class adds up roughly how much the living ones hold, and collects garbage before it makes a new one when that is too much.

An address is only good in the process of the operating system that gave it. After the image was started again, I do nothing.

Instance variables:
- address: the address, or nil after it was freed
- session: the session of the image in which I was made
- weight: roughly how many bytes of native memory I hold

Class-side variables:
- totalWeight: the sum for all that were not freed
- limit: above it, garbage is collected first
"
Class {
	#name : 'HiGHSHandle',
	#superclass : 'Object',
	#instVars : [
		'address',
		'session',
		'weight'
	],
	#classInstVars : [
		'totalWeight',
		'limit'
	],
	#category : 'HiGHS-Native',
	#package : 'HiGHS',
	#tag : 'Native'
}

{ #category : 'private' }
HiGHSHandle class >> addWeight: anInteger [
	"The process that finalizes and the one of a user both come here. No message is sent between reading and writing, so neither interrupts the other."

	totalWeight ifNil: [ totalWeight := 0 ].
	totalWeight := totalWeight + anInteger
]

{ #category : 'class initialization' }
HiGHSHandle class >> initialize [

	SessionManager default registerUserClassNamed: self name
]

{ #category : 'private' }
HiGHSHandle class >> makeRoom [
	"When much is still used after a collection, wait until there is twice as much: collecting takes time."

	self totalWeight > (limit ifNil: [ self smallestLimit ]) ifFalse: [ ^ self ].
	Smalltalk garbageCollect.
	limit := self totalWeight * 2 max: self smallestLimit
]

{ #category : 'instance creation' }
HiGHSHandle class >> open [
	"A new object of HiGHS, without a model."

	self makeRoom.
	^ self new
		  open;
		  yourself
]

{ #category : 'accessing' }
HiGHSHandle class >> smallestLimit [
	"In bytes."

	^ 256 * 1024 * 1024
]

{ #category : 'system startup' }
HiGHSHandle class >> startUp: isResuming [
	"The memory of another process is gone."

	isResuming ifFalse: [ ^ self ].
	totalWeight := 0.
	limit := nil
]

{ #category : 'accessing' }
HiGHSHandle class >> totalWeight [
	"Roughly how many bytes of native memory the models hold."

	^ totalWeight ifNil: [ totalWeight := 0 ]
]

{ #category : 'freeing' }
HiGHSHandle >> abandon [
	"Forget the address without freeing the memory, because a thread may still use it."

	address := nil
]

{ #category : 'accessing' }
HiGHSHandle >> address [

	self isOpen ifFalse: [ HiGHSSolveError signal: 'The native memory of this model was freed' ].
	^ address
]

{ #category : 'freeing' }
HiGHSHandle >> close [
	"Free the memory. It is no error to do it again."

	| old |
	self isOpen ifFalse: [ ^ self ].
	old := address.
	address := nil.
	self weight: 0.
	HiGHSFunctions uniqueInstance destroy: old
]

{ #category : 'accessing' }
HiGHSHandle >> emptyWeight [
	"What HiGHS takes for a model of a few variables that was solved."

	^ 64 * 1024
]

{ #category : 'finalization' }
HiGHSHandle >> finalize [

	self close
]

{ #category : 'testing' }
HiGHSHandle >> isOpen [

	^ address isNotNil and: [ session == Smalltalk session ]
]

{ #category : 'initialization' }
HiGHSHandle >> open [

	weight := 0.
	address := HiGHSFunctions uniqueInstance create.
	address isNull ifTrue: [ HiGHSSolveError signal: 'HiGHS found no memory for a new model' ].
	session := Smalltalk session.
	self weight: self emptyWeight.
	FinalizationRegistry default add: self
]

{ #category : 'accessing' }
HiGHSHandle >> weight [

	^ weight
]

{ #category : 'accessing' }
HiGHSHandle >> weight: anInteger [

	self class addWeight: anInteger - weight.
	weight := anInteger
]
