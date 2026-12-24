"
I fill an empty model from a file. `HiGHSModel class>>fromFile:` uses me.
"
Class {
	#name : 'HiGHSReadingJob',
	#superclass : 'HiGHSFileJob',
	#category : 'HiGHS-Files',
	#package : 'HiGHS',
	#tag : 'Files'
}

{ #category : 'private - working' }
HiGHSReadingJob >> callHiGHSWith: aWorker [

	^ aWorker read: file fullName into: engine address
]

{ #category : 'private - working' }
HiGHSReadingJob >> checkFile [

	super checkFile.
	file isFile ifFalse: [ HiGHSFileError signal: ('There is no file {1}' format: { file fullName }) ]
]

{ #category : 'private - working' }
HiGHSReadingJob >> readResult: aStatus [

	aStatus = -1 ifTrue: [
			HiGHSFileError signal: ('HiGHS could not read {1}. It wrote: {2}' format: {
						 file fullName.
						 self log }) ].
	model name: file basenameWithoutExtension.
	engine readModelFromFileOf: file size.
	result := model
]
