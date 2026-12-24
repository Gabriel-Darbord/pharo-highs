"
I download the version of HiGHS that this binding is written for, and unpack its library. Nothing in this project calls me: a download happens only when you ask for it.

The archives of the HiGHS releases hold no shared library that Pharo could load. So I use the package Highs.Native, which the authors of HiGHS publish on nuget.org from the same source. It is one zip archive with a library for each system and processor.

I refuse an archive whose SHA-256 is not the one written in my code.

Once in an image is enough:

	HiGHSDownloader new download

The library is then found without a path. To put it in another place, or to use an archive that you already have:

	HiGHSDownloader new
		directory: '/opt/highs' asFileReference;
		install: '/tmp/highs.native.1.16.1.nupkg' asFileReference.
	HiGHSLibrary path: '/opt/highs'

Instance variables:
- target: the system and the processor, such as 'Linux x64'
- directory: where to put the library
"
Class {
	#name : 'HiGHSDownloader',
	#superclass : 'Object',
	#instVars : [
		'target',
		'directory'
	],
	#category : 'HiGHS-Native',
	#package : 'HiGHS',
	#tag : 'Native'
}

{ #category : 'accessing' }
HiGHSDownloader class >> defaultDirectory [

	^ FileLocator localDirectory asFileReference / 'highs' / self version
]

{ #category : 'accessing' }
HiGHSDownloader class >> libraries [
	"For each system and processor, where its library is in the archive."

	^ {
		  ('Linux arm64' -> 'runtimes/linux-arm64/native/highs.so').
		  ('Linux x64' -> 'runtimes/linux-x64/native/highs.so').
		  ('macOS arm64' -> 'runtimes/osx-arm64/native/highs.dylib').
		  ('macOS x64' -> 'runtimes/osx-x64/native/highs.dylib').
		  ('Windows arm64' -> 'runtimes/win-arm64/native/highs.dll').
		  ('Windows x64' -> 'runtimes/win-x64/native/highs.dll') } asDictionary
]

{ #category : 'accessing' }
HiGHSDownloader class >> version [
	"The only version of HiGHS that this binding works with."

	^ '1.16.1'
]

{ #category : 'private' }
HiGHSDownloader >> check: bytes from: aFile [

	| found |
	found := (SHA256 hashMessage: bytes) hex.
	found = self checksum ifFalse: [
			HiGHSLibraryError signal:
				('{1} is not the package Highs.Native {2}, or it is damaged: its SHA-256 is {3} instead of {4}.' format: {
						 aFile fullName.
						 self class version.
						 found.
						 self checksum }) ]
]

{ #category : 'accessing' }
HiGHSDownloader >> checksum [
	"The SHA-256 of the archive."

	^ 'e3195f3930d61319747d749365624fa29e93c08bcd3e672cff823de7569401a5'
]

{ #category : 'accessing' }
HiGHSDownloader >> directory [

	^ directory
]

{ #category : 'accessing' }
HiGHSDownloader >> directory: aFile [

	directory := aFile asFileReference
]

{ #category : 'downloading' }
HiGHSDownloader >> download [
	"Download the archive, check it, unpack the library for this system, and answer its file."

	| file |
	self memberName.
	directory ensureCreateDirectory.
	file := directory / 'highs.native.nupkg'.
	^ [
		  self downloadTo: file.
		  self install: file ] ensure: [ file ensureDelete ]
]

{ #category : 'private' }
HiGHSDownloader >> downloadTo: aFile [

	[
		ZnClient new
			enforceHttpSuccess: true;
			url: self url;
			downloadTo: aFile ]
		on: Error
		do: [ :error |
				HiGHSLibraryError signal: ('{1} cannot be downloaded: {2}' format: {
							 self url.
							 error description }) ]
]

{ #category : 'initialization' }
HiGHSDownloader >> initialize [

	super initialize.
	target := HiGHSBinaryFormat thisTarget.
	directory := self class defaultDirectory
]

{ #category : 'downloading' }
HiGHSDownloader >> install: anArchive [
	"Check an archive that is already on the disk, unpack the library for this system, and answer its file."

	| bytes name member file |
	name := self memberName.
	bytes := anArchive asFileReference binaryReadStreamDo: [ :stream | stream upToEnd ].
	self check: bytes from: anArchive asFileReference.
	member := (ZipArchive new readFrom: bytes readStream) memberNamed: name.
	file := directory / (name copyAfterLast: $/).
	self write: member contents asByteArray to: file.
	^ file
]

{ #category : 'private' }
HiGHSDownloader >> memberName [

	^ self class libraries at: target ifAbsent: [
			  HiGHSLibraryError signal:
				  ('The archive of HiGHS {1} has no library for {2}, only for {3}. Build the library from its source, and give its path with HiGHSLibrary path:.'
					   format: {
							   self class version.
							   target.
							   (', ' join: self class libraries keys sorted) }) ]
]

{ #category : 'accessing' }
HiGHSDownloader >> target: aString [

	target := aString
]

{ #category : 'accessing' }
HiGHSDownloader >> url [

	^ 'https://api.nuget.org/v3-flatcontainer/highs.native/{1}/highs.native.{1}.nupkg' format: { self class version }
]

{ #category : 'private' }
HiGHSDownloader >> write: bytes to: aFile [
	"The file gets its name when it is complete."

	| partial |
	aFile parent ensureCreateDirectory.
	partial := aFile parent / (aFile basename , '.part').
	partial ensureDelete.
	partial binaryWriteStreamDo: [ :stream | stream nextPutAll: bytes ].
	aFile ensureDelete.
	partial renameTo: aFile basename
]
