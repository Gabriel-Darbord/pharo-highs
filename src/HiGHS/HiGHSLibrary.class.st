"
I am the native library of HiGHS: a file that I check before I use it. I say what to do when it is absent, was built for another system or processor, or is another version than the one that this binding is written for.

My class finds the file, in this order:
1. the path given to `HiGHSLibrary path:`
2. the path in the environment variable HIGHS_LIBRARY
3. the directory where HiGHSDownloader puts it
4. the directories of the system where package managers put libraries

The first two are the user's choice: when nothing is there, it is an error, and the next ones are not tried. The library is loaded when it is first needed.

A library tells its version only after it was loaded, and a process cannot give it back. Two copies of HiGHS in one process crash it. So after one was refused, no other is loaded until the image is started again.

Example:

	HiGHSLibrary load version ""'1.16.1'""

To use a library of your own, say so before anything is solved:

	HiGHSLibrary path: '/opt/highs/highs.dylib'

Instance variables:
- file: the file of the library
- session: the session of the image in which I was loaded, or nil

Class-side variables:
- path: the path that the user gave, or nil
- current: the library that this image uses, or nil
- refused: the last library that was loaded and then refused, or nil
"
Class {
	#name : 'HiGHSLibrary',
	#superclass : 'Object',
	#instVars : [
		'file',
		'session'
	],
	#classInstVars : [
		'path',
		'current',
		'refused'
	],
	#category : 'HiGHS-Native',
	#package : 'HiGHS',
	#tag : 'Native'
}

{ #category : 'finding' }
HiGHSLibrary class >> advice [
	"A path that the user gave is looked at first, also after a download."

	^ 'Download HiGHS {1} with: HiGHSDownloader new download.{2} Or give the path of its library with: HiGHSLibrary path: ''/path/to/{3}''.'
		  format: {
				  self version.
				  (path ifNil: [ '' ] ifNotNil: [ ' Then forget the path that you gave with: HiGHSLibrary path: nil.' ]).
				  self fileNames first }
]

{ #category : 'private' }
HiGHSLibrary class >> checkNoneRefused [
	"A second HiGHS beside a refused one crashes the process."

	(refused isNotNil and: [ refused isLoaded ]) ifTrue: [
			HiGHSLibraryError signal: ('This image has loaded {1}, which this binding refuses. {2} {3}' format: {
						 refused file fullName.
						 self advice.
						 self restartAdvice }) ]
]

{ #category : 'finding' }
HiGHSLibrary class >> directories [
	"Where to look when the user gave no path."

	^ { HiGHSDownloader defaultDirectory } , (self systemDirectories collect: [ :each | each asFileReference ])
]

{ #category : 'private' }
HiGHSLibrary class >> fileAt: aFile [

	^ aFile isDirectory
		  ifTrue: [ self fileIn: aFile ]
		  ifFalse: [ aFile exists ifTrue: [ aFile ] ]
]

{ #category : 'private' }
HiGHSLibrary class >> fileIn: aDirectory [
	"The library in a directory, or in its directory lib. Nil when there is none."

	{
		aDirectory.
		(aDirectory / 'lib') } do: [ :directory |
		self fileNames do: [ :fileName | (directory / fileName) exists ifTrue: [ ^ directory / fileName ] ] ].
	^ nil
]

{ #category : 'finding' }
HiGHSLibrary class >> fileNames [
	"The names of the library on this system: the one that HiGHSDownloader writes, and those of package managers."

	OSPlatform current isMacOS ifTrue: [ ^ #( 'highs.dylib' 'libhighs.dylib' 'libhighs.1.dylib' ) ].
	OSPlatform current isWindows ifTrue: [ ^ #( 'highs.dll' 'libhighs.dll' ) ].
	^ #( 'highs.so' 'libhighs.so' 'libhighs.so.1' )
]

{ #category : 'finding' }
HiGHSLibrary class >> find [
	"The library to use, or an error that says where I looked."

	path ifNotNil: [ :given | ^ self libraryAt: given chosenBy: 'HiGHSLibrary path:' ].
	OSEnvironment current
		at: self variableName
		ifPresent: [ :given | ^ self libraryAt: given asFileReference chosenBy: 'the environment variable ' , self variableName ].
	self directories do: [ :directory | (self fileIn: directory) ifNotNil: [ :file | ^ self on: file ] ].
	HiGHSLibraryNotFoundError signal: ('There is no library of HiGHS in: {1}. {2}' format: {
				 (', ' join: (self directories collect: [ :each | each fullName ])).
				 self advice })
]

{ #category : 'loading' }
HiGHSLibrary class >> isLoaded [

	^ current isNotNil and: [ current isLoaded ]
]

{ #category : 'private' }
HiGHSLibrary class >> libraryAt: aFile chosenBy: aString [

	^ self on: ((self fileAt: aFile) ifNil: [
				   HiGHSLibraryNotFoundError signal: ('There is no library of HiGHS at {1}, the path given by {2}. {3}' format: {
							    aFile fullName.
							    aString.
							    self advice }) ])
]

{ #category : 'loading' }
HiGHSLibrary class >> load [
	"Answer the library that this image uses, after finding, checking and loading it when that was not done since the image started."

	| library |
	self isLoaded ifTrue: [ ^ current ].
	current := nil.
	self checkNoneRefused.
	library := self find.
	[ library load ]
		on: HiGHSLibraryError
		do: [ :error |
				refused := library.
				error pass ].
	^ current := library
]

{ #category : 'instance creation' }
HiGHSLibrary class >> on: aFile [

	^ self new
		  file: aFile asFileReference;
		  yourself
]

{ #category : 'finding' }
HiGHSLibrary class >> path [

	^ path
]

{ #category : 'finding' }
HiGHSLibrary class >> path: aFileOrNil [
	"Use this library: a file, or a directory that holds it. With nil, look for it again.
	A process cannot give back a library that it loaded, and the models that were solved hold memory of it. So another one is only possible before the first is loaded, or after a restart of the image."

	| given |
	given := aFileOrNil ifNotNil: [ :file | file asFileReference ].
	self isLoaded ifTrue: [
			(given isNotNil and: [ (self fileAt: given) = current file ]) ifFalse: [
					HiGHSLibraryError signal:
						('This image already uses {1}. Save it and start it again, then give the path before anything is solved.' format:
							 { current file fullName }) ] ].
	path := given
]

{ #category : 'finding' }
HiGHSLibrary class >> restartAdvice [

	^ 'Then save the image and start it again, because it cannot give back the library that it has loaded.'
]

{ #category : 'finding' }
HiGHSLibrary class >> systemDirectories [

	OSPlatform current isMacOS ifTrue: [ ^ #( '/opt/homebrew/lib' '/usr/local/lib' ) ].
	OSPlatform current isWindows ifTrue: [ ^ #(  ) ].
	^ #( '/usr/local/lib' '/usr/lib' '/usr/lib64' ) , (HiGHSBinaryFormat thisTarget = 'Linux x64'
		   ifTrue: [ #( '/usr/lib/x86_64-linux-gnu' ) ]
		   ifFalse: [ #( '/usr/lib/aarch64-linux-gnu' ) ])
]

{ #category : 'finding' }
HiGHSLibrary class >> variableName [

	^ 'HIGHS_LIBRARY'
]

{ #category : 'accessing' }
HiGHSLibrary class >> version [
	"The version of HiGHS that this binding is written for."

	^ HiGHSDownloader version
]

{ #category : 'private' }
HiGHSLibrary >> addressOf: aName [

	^ [ ExternalAddress loadSymbol: aName module: file fullName ]
		  on: Error
		  do: [ self refuseFor: ('it lacks the function {1}, or a library that it needs is absent' format: { aName }) ]
]

{ #category : 'private' }
HiGHSLibrary >> advice [

	self isLoaded ifFalse: [ ^ self class advice ].
	^ '{1} {2}' format: {
			  self class advice.
			  self class restartAdvice }
]

{ #category : 'private' }
HiGHSLibrary >> call: aName with: arguments types: parameterTypes returning: aType [

	^ TFSameThreadRunner uniqueInstance
		  invokeFunction: (self functionNamed: aName types: parameterTypes returning: aType)
		  withArguments: arguments
]

{ #category : 'private' }
HiGHSLibrary >> checkIntegerSize [
	"HiGHS can be built with indices of 32 or 64 bits, and this binding passes 32."

	| size |
	size := self
		        call: 'Highs_getSizeofHighsInt'
		        with: { ExternalAddress null }
		        types: { TFBasicType pointer }
		        returning: TFBasicType sint.
	size = 4 ifFalse: [ self refuseFor: ('it was built with indices of {1} bits instead of 32' format: { (size * 8) }) ]
]

{ #category : 'private' }
HiGHSLibrary >> checkTarget [
	"Loading a library of another system or processor fails without a reason: say it before."

	| targets |
	targets := (HiGHSBinaryFormat readFile: file) targets.
	(targets includes: HiGHSBinaryFormat thisTarget) ifTrue: [ ^ self ].
	HiGHSWrongTargetError signal: ('{1} is {2}, and this Pharo needs a library for {3}. {4}' format: {
				 file fullName.
				 (targets ifEmpty: [ 'no native library' ] ifNotEmpty: [ 'a library for ' , (targets joinUsing: ' and ') ]).
				 HiGHSBinaryFormat thisTarget.
				 self class advice })
]

{ #category : 'private' }
HiGHSLibrary >> checkVersion [
	"The binding knows the position of each argument and field of one version. With another one it could read wrong memory."

	| version |
	version := self version.
	version = self class version ifFalse: [
			HiGHSWrongVersionError signal: ('{1} is HiGHS {2}, and this binding works only with HiGHS {3}. {4}' format: {
						 file fullName.
						 version.
						 self class version.
						 self advice }) ]
]

{ #category : 'accessing' }
HiGHSLibrary >> file [

	^ file
]

{ #category : 'initialization' }
HiGHSLibrary >> file: aFileReference [

	file := aFileReference
]

{ #category : 'functions' }
HiGHSLibrary >> functionNamed: aName types: parameterTypes returning: aType [

	^ TFExternalFunction
		  fromAddress: (self addressOf: aName)
		  definition: (TFFunctionDefinition parameterTypes: parameterTypes returnType: aType)
]

{ #category : 'testing' }
HiGHSLibrary >> isLoaded [
	"Whether I am in this process, which I was not before the image was started again."

	^ session == Smalltalk session
]

{ #category : 'loading' }
HiGHSLibrary >> load [
	"Check the file, load it, check its version, and answer me. When the version is wrong, I am loaded all the same."

	self checkTarget.
	self open.
	session := Smalltalk session.
	self checkVersion.
	self checkIntegerSize
]

{ #category : 'private' }
HiGHSLibrary >> loaderFlags [
	"RTLD_NOW, so that all is found now or the loading fails, and RTLD_LOCAL, so that nothing else sees the functions of this library."

	^ OSPlatform current isMacOS
		  ifTrue: [ 2 bitOr: 4 ]
		  ifFalse: [ 2 ]
]

{ #category : 'private' }
HiGHSLibrary >> loaderFunction: aName with: parameterTypes [

	^ TFExternalFunction
		  fromAddress: (ExternalAddress loadSymbol: aName)
		  definition: (TFFunctionDefinition parameterTypes: parameterTypes returnType: TFBasicType pointer)
]

{ #category : 'private' }
HiGHSLibrary >> open [
	"On Linux and macOS I call the loader of the system myself, to know why a library cannot be loaded. The VM does not say it: it looks for the function in the libraries loaded before, and could answer the one of another HiGHS.
	The functions are found first: finding one makes the loader forget its last error.
	On Windows, the VM loads the library when it looks for a function."

	| pointer open reason path |
	OSPlatform current isWindows ifTrue: [ ^ self addressOf: 'Highs_version' ].
	pointer := TFBasicType pointer.
	open := self loaderFunction: 'dlopen' with: {
			        pointer.
			        TFBasicType sint }.
	reason := self loaderFunction: 'dlerror' with: #(  ).
	path := file fullName utf8Encoded copyWith: 0.
	(self run: open with: {
			 path tfPointerAddress.
			 self loaderFlags }) isNull ifTrue: [ self refuseFor: (self run: reason with: #(  )) utf8StringFromCString ]
]

{ #category : 'printing' }
HiGHSLibrary >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: file fullName;
		nextPut: $)
]

{ #category : 'private' }
HiGHSLibrary >> refuseFor: aReason [

	HiGHSLibraryError signal: ('{1} cannot be used: {2}. {3}' format: {
				 file fullName.
				 aReason.
				 self advice })
]

{ #category : 'private' }
HiGHSLibrary >> run: aFunction with: arguments [

	^ TFSameThreadRunner uniqueInstance invokeFunction: aFunction withArguments: arguments
]

{ #category : 'accessing' }
HiGHSLibrary >> version [
	"The version that the library itself gives."

	^ (self
		   call: 'Highs_version'
		   with: #(  )
		   types: #(  )
		   returning: TFBasicType pointer) utf8StringFromCString
]
