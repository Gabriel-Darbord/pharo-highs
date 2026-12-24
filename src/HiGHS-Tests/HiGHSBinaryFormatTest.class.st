Class {
	#name : 'HiGHSBinaryFormatTest',
	#superclass : 'TestCase',
	#category : 'HiGHS-Tests-Native',
	#package : 'HiGHS-Tests',
	#tag : 'Native'
}

{ #category : 'helpers' }
HiGHSBinaryFormatTest >> headerWith: aByteArray at: anOffset beginningWith: aMark [

	| header |
	header := ByteArray new: 256.
	header replaceFrom: 1 to: aMark size with: aMark.
	header replaceFrom: anOffset + 1 to: anOffset + aByteArray size with: aByteArray.
	^ header
]

{ #category : 'helpers' }
HiGHSBinaryFormatTest >> targetsOf: aByteArray [

	^ (HiGHSBinaryFormat on: aByteArray) targets asArray
]

{ #category : 'tests' }
HiGHSBinaryFormatTest >> testCutShort [

	self assertEmpty: (self targetsOf: #[ 16r7F 16r45 16r4C 16r46 ]).
	self assertEmpty: (self targetsOf: 'MZ' asByteArray)
]

{ #category : 'tests' }
HiGHSBinaryFormatTest >> testLinux [

	| mark |
	mark := #[ 16r7F 16r45 16r4C 16r46 ].
	self assert: (self targetsOf: (self headerWith: #[ 62 0 ] at: 18 beginningWith: mark)) equals: #( 'Linux x64' ).
	self assert: (self targetsOf: (self headerWith: #[ 183 0 ] at: 18 beginningWith: mark)) equals: #( 'Linux arm64' ).
	self assert: (self targetsOf: (self headerWith: #[ 243 0 ] at: 18 beginningWith: mark)) equals: #( 'Linux processor 243' )
]

{ #category : 'tests' }
HiGHSBinaryFormatTest >> testMacOS [

	| mark |
	mark := #[ 16rCF 16rFA 16rED 16rFE ].
	self assert: (self targetsOf: (self headerWith: #[ 12 0 0 1 ] at: 4 beginningWith: mark)) equals: #( 'macOS arm64' ).
	self assert: (self targetsOf: (self headerWith: #[ 7 0 0 1 ] at: 4 beginningWith: mark)) equals: #( 'macOS x64' )
]

{ #category : 'tests' }
HiGHSBinaryFormatTest >> testMacOSWithTwoProcessors [

	| header |
	header := self headerWith: #[ 1 0 0 7 ] at: 8 beginningWith: #[ 16rCA 16rFE 16rBA 16rBE 0 0 0 2 ].
	header replaceFrom: 29 to: 32 with: #[ 1 0 0 12 ].
	self assert: (self targetsOf: header) equals: #( 'macOS x64' 'macOS arm64' )
]

{ #category : 'tests' }
HiGHSBinaryFormatTest >> testNoLibrary [

	self assertEmpty: (self targetsOf: 'Hello, I am a text' utf8Encoded).
	self assertEmpty: (self targetsOf: #[  ])
]

{ #category : 'tests' }
HiGHSBinaryFormatTest >> testThisTarget [
	"The library that this image uses was built for this VM. This test can be the first one, which downloads the library."

	self timeLimit: 5 minutes.
	HiGHSTestCase ensureLibrary.
	self assert: ((HiGHSBinaryFormat readFile: HiGHSLibrary load file) targets includes: HiGHSBinaryFormat thisTarget)
]

{ #category : 'tests' }
HiGHSBinaryFormatTest >> testWindows [

	| header |
	header := self headerWith: #[ 128 0 0 0 ] at: 60 beginningWith: 'MZ' asByteArray.
	header replaceFrom: 133 to: 134 with: #[ 16r64 16r86 ].
	self assert: (self targetsOf: header) equals: #( 'Windows x64' )
]
