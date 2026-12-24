"
HiGHS or the binding failed while a model was solved. This is not an answer about the model: an impossible model is a HiGHSInfeasibleResult.

HiGHS checks its own solution. When the solution breaks a rule by more than the tolerances allow, HiGHS takes it back, and I say so.

Instance variables:
- cause: the error in the image that ended the run, or nil
- log: all that HiGHS wrote, or nil. My text has only the lines that say what is wrong
"
Class {
	#name : 'HiGHSSolveError',
	#superclass : 'HiGHSError',
	#instVars : [
		'cause',
		'log'
	],
	#category : 'HiGHS-Errors',
	#package : 'HiGHS',
	#tag : 'Errors'
}

{ #category : 'instance creation' }
HiGHSSolveError class >> cause: anError [

	^ self new
		  cause: anError;
		  messageText: ('The run was ended by an error: {1}' format: { anError description });
		  yourself
]

{ #category : 'private' }
HiGHSSolveError class >> reasonIn: aLog [
	"The lines that HiGHS marks as errors, or the last ones when there are none."

	| lines errors |
	lines := aLog lines reject: [ :each | each trimBoth isEmpty ].
	lines ifEmpty: [ ^ 'nothing. Its log says why when the options are not withoutLog' ].
	errors := lines select: [ :each | each beginsWith: 'ERROR:' ] thenCollect: [ :each | (each allButFirst: 6) trimBoth ].
	^ ' ' join: (errors ifEmpty: [ lines last: (lines size min: 5) ])
]

{ #category : 'signalling' }
HiGHSSolveError class >> signalFor: aModel log: aString [
	"HiGHS gives no reason but its log."

	| reason |
	reason := (aModel isQuadratic and: [ aString includesSubstring: 'onvex' ])
		          ifTrue: [
				          'HiGHS solves products of variables only when the goal is {1}. This goal is not.' format: { (aModel isMaximizing
						           ifTrue: [ 'concave: when it is maximized, a squared variable needs a negative coefficient' ]
						           ifFalse: [ 'convex: when it is minimized, a squared variable needs a positive coefficient' ]) } ]
		          ifFalse: [ 'HiGHS could not solve the model. It wrote: {1}' format: { (self reasonIn: aString) } ].
	self new
		log: aString;
		signal: reason
]

{ #category : 'accessing' }
HiGHSSolveError >> cause [

	^ cause
]

{ #category : 'accessing' }
HiGHSSolveError >> cause: anError [

	cause := anError
]

{ #category : 'accessing' }
HiGHSSolveError >> log [

	^ log
]

{ #category : 'accessing' }
HiGHSSolveError >> log: aString [

	log := aString
]

{ #category : 'copying' }
HiGHSSolveError >> withoutContext [

	^ super withoutContext
		  log: log;
		  yourself
]
