Class {
	#name : 'HiGHSDownloaderTest',
	#superclass : 'TestCase',
	#instVars : [
		'directory',
		'downloader'
	],
	#category : 'HiGHS-Tests-Native',
	#package : 'HiGHS-Tests',
	#tag : 'Native'
}

{ #category : 'helpers' }
HiGHSDownloaderTest >> archive [
	"An archive with a small text in the place of each library."

	| archive stream |
	archive := ZipArchive new.
	HiGHSDownloader libraries keysAndValuesDo: [ :target :name | archive addString: ('library for ' , target) utf8Encoded as: name ].
	stream := WriteStream on: ByteArray new.
	archive writeTo: stream.
	^ stream contents
]

{ #category : 'helpers' }
HiGHSDownloaderTest >> archiveFile [

	| file |
	file := FileSystem memory root / 'archive.nupkg'.
	file binaryWriteStreamDo: [ :stream | stream nextPutAll: self archive ].
	downloader checksum: (SHA256 hashMessage: file binaryReadStream upToEnd) hex.
	^ file
]

{ #category : 'running' }
HiGHSDownloaderTest >> setUp [

	super setUp.
	directory := FileSystem memory root / 'highs'.
	downloader := HiGHSTestDownloader new
		              directory: directory;
		              target: 'Linux x64';
		              yourself
]

{ #category : 'tests' }
HiGHSDownloaderTest >> testAnotherArchiveIsRefused [

	| file |
	file := self archiveFile.
	downloader checksum: nil.
	self
		should: [ downloader install: file ]
		raise: HiGHSLibraryError
		whoseDescriptionIncludes: 'its SHA-256 is'
		description: 'It gives both checksums'.
	self deny: directory exists
]

{ #category : 'tests' }
HiGHSDownloaderTest >> testFailedDownload [
	"Nothing listens on this port of this computer."

	downloader url: 'http://127.0.0.1:9/highs.nupkg'.
	self
		should: [ downloader download ]
		raise: HiGHSLibraryError
		whoseDescriptionIncludes: 'http://127.0.0.1:9/highs.nupkg cannot be downloaded'
		description: 'It gives the address'.
	self assertEmpty: directory children
]

{ #category : 'tests' }
HiGHSDownloaderTest >> testInstall [

	| file |
	file := downloader install: self archiveFile.
	self assert: file equals: directory / 'highs.so'.
	self assert: file contents equals: 'library for Linux x64'.
	self assert: directory children size equals: 1
]

{ #category : 'tests' }
HiGHSDownloaderTest >> testInstallReplacesTheFile [

	directory ensureCreateDirectory.
	directory / 'highs.so' writeStreamDo: [ :stream | stream << 'a longer text of an older library' ].
	downloader install: self archiveFile.
	self assert: (directory / 'highs.so') contents equals: 'library for Linux x64'
]

{ #category : 'tests' }
HiGHSDownloaderTest >> testUnknownTargetIsRefused [

	downloader target: 'Linux processor 243'.
	self
		should: [ downloader download ]
		raise: HiGHSLibraryError
		whoseDescriptionIncludes: 'has no library for Linux processor 243, only for Linux arm64, Linux x64, '
		description: 'It says which systems have one'.
	self deny: directory exists
]
