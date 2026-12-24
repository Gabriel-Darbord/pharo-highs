"
I write a model to a file. `HiGHSModel>>writeTo:` uses me.
"
Class {
	#name : 'HiGHSWritingJob',
	#superclass : 'HiGHSFileJob',
	#category : 'HiGHS-Files',
	#package : 'HiGHS',
	#tag : 'Files'
}

{ #category : 'private - working' }
HiGHSWritingJob >> callHiGHSWith: aWorker [

	^ aWorker write: engine address to: file fullName
]

{ #category : 'private - working' }
HiGHSWritingJob >> checkFile [

	super checkFile.
	file parent isDirectory ifFalse: [ HiGHSFileError signal: ('There is no folder {1}' format: { file parent fullName }) ]
]

{ #category : 'private - working' }
HiGHSWritingJob >> prepareWith: aWorker [

	engine passNamesFor: self format
]

{ #category : 'private - working' }
HiGHSWritingJob >> readResult: aStatus [

	aStatus = -1 ifTrue: [
			HiGHSFileError signal: ('HiGHS could not write {1}. It wrote: {2}' format: {
						 file fullName.
						 self log }) ].
	result := file
]
