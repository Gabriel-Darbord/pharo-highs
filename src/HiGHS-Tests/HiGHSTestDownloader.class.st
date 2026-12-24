"
I am a downloader for tests: I accept the archive whose checksum the test gives.
"
Class {
	#name : 'HiGHSTestDownloader',
	#superclass : 'HiGHSDownloader',
	#instVars : [
		'checksum',
		'url'
	],
	#category : 'HiGHS-Tests-Native',
	#package : 'HiGHS-Tests',
	#tag : 'Native'
}

{ #category : 'accessing' }
HiGHSTestDownloader >> checksum [

	^ checksum ifNil: [ super checksum ]
]

{ #category : 'accessing' }
HiGHSTestDownloader >> checksum: aString [

	checksum := aString
]

{ #category : 'accessing' }
HiGHSTestDownloader >> url [

	^ url ifNil: [ super url ]
]

{ #category : 'accessing' }
HiGHSTestDownloader >> url: aString [

	url := aString
]
