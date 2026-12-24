"
I read or write the file of a model, in a native thread, so that the image goes on while HiGHS works on a large file.

Instance variables:
- file: the FileReference
"
Class {
	#name : 'HiGHSFileJob',
	#superclass : 'HiGHSJob',
	#instVars : [
		'file'
	],
	#category : 'HiGHS-Files',
	#package : 'HiGHS',
	#tag : 'Files'
}

{ #category : 'instance creation' }
HiGHSFileJob class >> on: aModel file: aFile [
	"A FileReference, or a string with the path."

	^ (self on: aModel)
		  setFile: aFile asFileReference asAbsolute;
		  yourself
]

{ #category : 'private - working' }
HiGHSFileJob >> checkFile [
	"HiGHS would say no more than that it failed."

	self format
]

{ #category : 'accessing' }
HiGHSFileJob >> file [

	^ file
]

{ #category : 'accessing' }
HiGHSFileJob >> format [

	^ HiGHSFileFormat of: file
]

{ #category : 'initialization' }
HiGHSFileJob >> setFile: aFileReference [

	file := aFileReference
]

{ #category : 'working' }
HiGHSFileJob >> start [

	self checkFile.
	super start
]
