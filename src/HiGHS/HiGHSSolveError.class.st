"
I say that HiGHS refused a model or failed while it worked on it, or that a block of the user failed during a run. That a model has no solution is no error, and a HiGHSNoSolution says so.

Instance variables:
- cause: the error that I come from, or nil
"
Class {
	#name : 'HiGHSSolveError',
	#superclass : 'HiGHSError',
	#instVars : [
		'cause'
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

{ #category : 'signalling' }
HiGHSSolveError class >> signalFor: aModel log: aString [
	"HiGHS gives no reason but its log."

	(aModel isQuadratic and: [ aString includesSubstring: 'onvex' ]) ifTrue: [
			self signal: ('HiGHS solves products of variables only when the goal is {1}. This goal is not.' format: { (aModel isMaximizing
						  ifTrue: [ 'concave: when it is maximized, a squared variable needs a negative coefficient' ]
						  ifFalse: [ 'convex: when it is minimized, a squared variable needs a positive coefficient' ]) }) ].
	self signal: ('HiGHS could not solve the model. It wrote: {1}' format: { aString })
]

{ #category : 'accessing' }
HiGHSSolveError >> cause [

	^ cause
]

{ #category : 'accessing' }
HiGHSSolveError >> cause: anError [

	cause := anError
]
