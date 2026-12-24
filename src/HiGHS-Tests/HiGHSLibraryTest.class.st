Class {
	#name : 'HiGHSLibraryTest',
	#superclass : 'HiGHSTestCase',
	#instVars : [
		'directory'
	],
	#category : 'HiGHS-Tests-Native',
	#package : 'HiGHS-Tests',
	#tag : 'Native'
}

{ #category : 'helpers' }
HiGHSLibraryTest >> fileNamed: aName containing: aByteArray [

	| file |
	file := directory / aName.
	file parent ensureCreateDirectory.
	file binaryWriteStreamDo: [ :stream | stream nextPutAll: aByteArray ].
	^ file
]

{ #category : 'running' }
HiGHSLibraryTest >> setUp [

	super setUp.
	directory := FileReference newTempFilePrefix: 'highs' suffix: 'test'.
	directory ensureCreateDirectory
]

{ #category : 'running' }
HiGHSLibraryTest >> tearDown [

	HiGHSTestLibrary withAllSubclassesDo: [ :each | each forgetAll ].
	directory ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
HiGHSLibraryTest >> testAbsentPathIsAnError [
	"The other directories are not tried: the user asked for this one."

	self fileNamed: HiGHSLibrary fileNames first containing: #[ 1 ].
	HiGHSTestLibrary
		directories: { directory };
		path: directory / 'absent'.
	self should: [ HiGHSTestLibrary find ] raise: HiGHSLibraryNotFoundError saying: 'the path given by HiGHSLibrary path:'
]

{ #category : 'tests' }
HiGHSLibraryTest >> testAnotherLibraryAfterOneThatWasNotLoaded [
	"This one needs no new start of the image."

	HiGHSTestLibrary path: (self fileNamed: 'highs.txt' containing: 'Hello' utf8Encoded).
	self should: [ HiGHSTestLibrary load ] raise: HiGHSWrongTargetError saying: 'HiGHSLibrary path: nil'.
	HiGHSTestLibrary path: HiGHSLibrary load file.
	self assert: HiGHSTestLibrary load version equals: '1.16.1'
]

{ #category : 'tests' }
HiGHSLibraryTest >> testAnotherVersionIsRefused [

	self
		should: [ (HiGHSOldLibrary on: HiGHSLibrary load file) load ]
		raise: HiGHSWrongVersionError
		saying:
		'is HiGHS 1.15.0, and this binding works only with HiGHS 1.16.1. Download HiGHS 1.16.1 with: HiGHSDownloader new download.'
]

{ #category : 'tests' }
HiGHSLibraryTest >> testBrokenLibrary [
	"The header is right, and nothing follows it. Windows names the processor in a second header, some hundred bytes later. Linux ends the process when it loads a file cut that late, and refuses a shorter one."

	| size header |
	size := OSPlatform current isWindows
		        ifTrue: [ 1024 ]
		        ifFalse: [ 64 ].
	header := HiGHSLibrary load file binaryReadStreamDo: [ :stream | stream next: size ].
	HiGHSTestLibrary path: (self fileNamed: HiGHSLibrary fileNames first containing: header).
	2 timesRepeat: [ self should: [ HiGHSTestLibrary load ] raise: HiGHSLibraryError saying: 'cannot be used: ' ]
]

{ #category : 'tests' }
HiGHSLibraryTest >> testEnvironmentVariable [

	| file |
	file := self fileNamed: 'from-the-variable' containing: #[ 1 ].
	OSEnvironment current setEnv: HiGHSTestLibrary variableName value: file fullName.
	[
		self assert: HiGHSTestLibrary find file equals: file.
		file delete.
		self
			should: [ HiGHSTestLibrary find ]
			raise: HiGHSLibraryNotFoundError
			saying: 'the environment variable HIGHS_LIBRARY_FOR_TESTS' ] ensure: [
		OSEnvironment current removeKey: HiGHSTestLibrary variableName ]
]

{ #category : 'tests' }
HiGHSLibraryTest >> testFoundInADirectory [

	| file |
	file := self fileNamed: HiGHSLibrary fileNames last containing: #[ 1 ].
	HiGHSTestLibrary directories: {
			(directory / 'absent').
			directory }.
	self assert: HiGHSTestLibrary find file equals: file
]

{ #category : 'tests' }
HiGHSLibraryTest >> testFoundInTheDirectoryLib [

	| file |
	file := self fileNamed: 'lib/' , HiGHSLibrary fileNames first containing: #[ 1 ].
	HiGHSTestLibrary directories: { directory }.
	self assert: HiGHSTestLibrary find file equals: file
]

{ #category : 'tests' }
HiGHSLibraryTest >> testLibraryOfAnotherSystem [

	| header other |
	header := ByteArray new: 256.
	other := OSPlatform current isMacOS
		         ifTrue: [
				         header replaceFrom: 1 to: 4 with: #[ 16r7F 16r45 16r4C 16r46 ].
				         header at: 19 put: 62.
				         'Linux x64' ]
		         ifFalse: [
				         header replaceFrom: 1 to: 8 with: #[ 16rCF 16rFA 16rED 16rFE 12 0 0 1 ].
				         'macOS arm64' ].
	HiGHSTestLibrary path: (self fileNamed: 'other' containing: header).
	self should: [ HiGHSTestLibrary load ] raise: HiGHSWrongTargetError saying: 'is a library for ' , other
]

{ #category : 'tests' }
HiGHSLibraryTest >> testLoadAnswersTheSameLibrary [

	self assert: HiGHSLibrary load identicalTo: HiGHSLibrary load
]

{ #category : 'tests' }
HiGHSLibraryTest >> testNoLibrary [

	HiGHSTestLibrary path: (self fileNamed: 'highs.txt' containing: 'Hello' utf8Encoded).
	self
		should: [ HiGHSTestLibrary load ]
		raise: HiGHSWrongTargetError
		saying: 'is no native library, and this Pharo needs a library for '
]

{ #category : 'tests' }
HiGHSLibraryTest >> testNothingFound [

	HiGHSTestLibrary directories: { directory }.
	self should: [ HiGHSTestLibrary load ] raise: HiGHSLibraryNotFoundError saying: directory fullName.
	self should: [ HiGHSTestLibrary load ] raise: HiGHSLibraryNotFoundError saying: 'HiGHSDownloader new download'
]

{ #category : 'tests' }
HiGHSLibraryTest >> testNothingIsLoadedAfterARefusedLibrary [
	"The refused one stays in the process, and another HiGHS beside it crashes it. Until the image is started again, the search does not even begin."

	HiGHSOldLibrary path: HiGHSLibrary load file.
	self should: [ HiGHSOldLibrary load ] raise: HiGHSWrongVersionError saying: 'save the image and start it again'.
	self deny: HiGHSOldLibrary isLoaded.
	HiGHSOldLibrary path: nil.
	self should: [ HiGHSOldLibrary load ] raise: HiGHSLibraryError saying: 'This image has loaded ' , HiGHSLibrary load file fullName.
	self should: [ HiGHSOldLibrary load ] raise: HiGHSLibraryError saying: 'save the image and start it again'
]

{ #category : 'tests' }
HiGHSLibraryTest >> testPathCannotChangeOnceLoaded [

	| file |
	file := HiGHSLibrary load file.
	self should: [ HiGHSLibrary path: directory ] raise: HiGHSLibraryError saying: 'This image already uses ' , file fullName
]

{ #category : 'tests' }
HiGHSLibraryTest >> testPathIsADirectory [

	| file |
	file := self fileNamed: HiGHSLibrary fileNames first containing: #[ 1 ].
	HiGHSTestLibrary path: directory.
	self assert: HiGHSTestLibrary find file equals: file
]

{ #category : 'tests' }
HiGHSLibraryTest >> testPathIsAFile [

	| file |
	file := self fileNamed: 'another-name' containing: #[ 1 ].
	HiGHSTestLibrary path: file fullName.
	self assert: HiGHSTestLibrary find file equals: file
]

{ #category : 'tests' }
HiGHSLibraryTest >> testVersion [

	self assert: HiGHSLibrary load version equals: '1.16.1'.
	self assert: HiGHSLibrary isLoaded
]
