"
I am what `<` and `>` answer when they are sent to an expression. A solver works with numbers that it rounds, so it cannot tell ""less than 5"" from ""at most 5"". So a model refuses me and says what to write.

I exist, rather than an error at once, because Pharo computes `5.0 <= x` as `(5.0 > x) not`: my opposite is the relation that was meant.

Instance variables:
- opposite: the relation that holds when I do not
"
Class {
	#name : 'HiGHSStrictRelation',
	#superclass : 'Object',
	#instVars : [
		'opposite'
	],
	#category : 'HiGHS-Expressions',
	#package : 'HiGHS',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
HiGHSStrictRelation class >> oppositeOf: aRelation [

	^ self new
		  setOpposite: aRelation;
		  yourself
]

{ #category : 'converting' }
HiGHSStrictRelation >> addTo: aModel named: aString [

	HiGHSModelError signal:
		'A solver cannot tell "less than 5" from "at most 5". Write <= or >=. For whole numbers, x < 5 is x <= 4; for others, choose a small distance: x <= 4.999.'
]

{ #category : 'accessing' }
HiGHSStrictRelation >> not [

	^ opposite
]

{ #category : 'initialization' }
HiGHSStrictRelation >> setOpposite: aRelation [

	opposite := aRelation
]
