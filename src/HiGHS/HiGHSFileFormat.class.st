"
I know which names a kind of file can hold. HiGHS chooses the kind by the end of the name of the file, and so do I.

HiGHS would replace all names of a model by others when a single one is not allowed. So I change only those that must change, and tell the names apart again.

Example:

	(HiGHSFileFormat of: 'model.lp' asFileReference) namesFrom: #( 'oak wood' 'oak_wood' 'end' )
	""#('oak_wood_2' 'oak_wood' '_end')""

My subclasses are the two kinds of files that HiGHS reads and writes.
"
Class {
	#name : 'HiGHSFileFormat',
	#superclass : 'Object',
	#category : 'HiGHS-Files',
	#package : 'HiGHS',
	#tag : 'Files'
}

{ #category : 'accessing' }
HiGHSFileFormat class >> extension [

	self subclassResponsibility
]

{ #category : 'accessing' }
HiGHSFileFormat class >> longestName [
	"HiGHS cuts a longer line of an LP file in the middle of a name."

	^ 200
]

{ #category : 'instance creation' }
HiGHSFileFormat class >> of: aFileReference [
	"The format that HiGHS uses for this file."

	^ self subclasses
		  detect: [ :each | each extension = aFileReference extension asLowercase ]
		  ifFound: [ :each | each new ]
		  ifNone: [
				  HiGHSFileError signal:
					  ('HiGHS reads and writes files that end with .mps or .lp, and not {1}. Unpack a compressed file first.' format:
						   { aFileReference basename }) ]
]

{ #category : 'testing' }
HiGHSFileFormat >> allows: aCharacter [

	self subclassResponsibility
]

{ #category : 'private' }
HiGHSFileFormat >> clean: aString [

	| name |
	name := aString collect: [ :each |
			        (self allows: each)
				        ifTrue: [ each ]
				        ifFalse: [ $_ ] ].
	name size > self class longestName ifTrue: [ name := name first: self class longestName ].
	^ (self isReserved: name)
		  ifTrue: [ '_' , name ]
		  ifFalse: [ name ]
]

{ #category : 'testing' }
HiGHSFileFormat >> isReserved: aString [
	"Whether this name means something else to HiGHS when it reads the file."

	self subclassResponsibility
]

{ #category : 'private' }
HiGHSFileFormat >> nameLike: aString notIn: aSet [

	| name count |
	name := aString.
	count := 1.
	[ aSet includes: name ] whileTrue: [
			count := count + 1.
			name := '{1}_{2}' format: {
					        aString.
					        count } ].
	^ name
]

{ #category : 'names' }
HiGHSFileFormat >> namesFrom: aCollection [
	"One name for each, in the same order. No two are the same, and one that is allowed stays as it is."

	| used cleaned |
	cleaned := aCollection collect: [ :each | self clean: each ] as: Array.
	used := Set new.
	aCollection with: cleaned do: [ :name :other | name = other ifTrue: [ used add: name ] ].
	^ (1 to: cleaned size)
		  collect: [ :index |
				  (cleaned at: index) = (aCollection at: index)
					  ifTrue: [ cleaned at: index ]
					  ifFalse: [ used add: (self nameLike: (cleaned at: index) notIn: used) ] ]
		  as: Array
]
