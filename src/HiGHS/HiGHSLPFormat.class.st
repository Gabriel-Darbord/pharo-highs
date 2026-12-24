"
I am the LP format, which people can read: it has the formulas of the model. Its names cannot hold spaces or signs of formulas, begin with a digit, or be one of its own words.
"
Class {
	#name : 'HiGHSLPFormat',
	#superclass : 'HiGHSFileFormat',
	#category : 'HiGHS-Files',
	#package : 'HiGHS',
	#tag : 'Files'
}

{ #category : 'accessing' }
HiGHSLPFormat class >> extension [

	^ 'lp'
]

{ #category : 'accessing' }
HiGHSLPFormat class >> words [
	"The words that begin a part of the file, or are a number."

	^ #( 'minimize' 'minimise' 'minimum' 'min' 'maximize' 'maximise' 'maximum' 'max' 'subject' 'such' 'st' 's.t.' 'st.' 'bounds'
	     'bound' 'general' 'generals' 'gen' 'integer' 'integers' 'binary' 'binaries' 'bin' 'semi' 'semis' 'sos' 'end' 'free' 'inf'
	     'infinity' )
]

{ #category : 'testing' }
HiGHSLPFormat >> allows: aCharacter [
	"HiGHS allows a few more signs, but other solvers do not all agree."

	^ (aCharacter asInteger < 128 and: [ aCharacter isAlphaNumeric ]) or: [ '!"#$%&().,;?@_{}~' includes: aCharacter ]
]

{ #category : 'testing' }
HiGHSLPFormat >> isReserved: aString [

	^ aString first isDigit or: [ aString first = $. or: [ self class words includes: aString asLowercase ] ]
]
