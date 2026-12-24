"
I am the root of the errors of this library. Handle me to handle them all.

Example:

	[ HiGHSLibrary load ]
		on: HiGHSError
		do: [ :error | error messageText ]
"
Class {
	#name : 'HiGHSError',
	#superclass : 'Error',
	#category : 'HiGHS-Errors',
	#package : 'HiGHS',
	#tag : 'Errors'
}

{ #category : 'copying' }
HiGHSError >> withoutContext [
	"The same error, to be signalled again in another process. It holds nothing of the process that signalled me."

	^ self class new
		  messageText: messageText;
		  yourself
]
