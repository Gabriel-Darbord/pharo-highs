"
I am a sum of variables, each with a coefficient, and of a number. I can also hold products of two variables, for a quadratic goal. I am written with ordinary messages, and I never change: each message answers a new expression.

Comparing me with a number or another expression answers a relation, which `HiGHSModel>>subjectTo:` makes a constraint of the model. An equality is written `equals:`, because `=` keeps its usual meaning.

Example:

	| model x y |
	model := HiGHSModel new.
	x := model variable: 'x' from: 0.
	y := model variable: 'y' from: 0.
	model subjectTo: (x - y equals: 2).
	model subjectTo: (x + y between: 1 and: 8).
	model subjectTo: 2 * x + (3 * y) - 1 <= (x + 10) ""c3: x + 3 y <= 11""

As everywhere in Pharo, `2 * x + 3 * y` means `(2 * x + 3) * y`: put the second product between parentheses.

A sum keeps what it was made of, so a long one costs nothing until a model uses it. My subclasses are the kinds of parts.
"
Class {
	#name : 'HiGHSExpression',
	#superclass : 'Object',
	#category : 'HiGHS-Expressions',
	#package : 'HiGHS',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
HiGHSExpression class >> sum: aCollection [
	"The sum of expressions and numbers. That of an empty collection is zero."

	^ HiGHSSum parts: (aCollection collect: [ :each | each asHiGHSExpression ] as: Array)
]

{ #category : 'instance creation' }
HiGHSExpression class >> sumOf: aCollection times: numbers [
	"The sum of variables or other expressions, each multiplied by its own number. With one number for all, they are all multiplied by it."

	^ HiGHSWeightedSum of: aCollection times: numbers
]

{ #category : 'arithmetic' }
HiGHSExpression >> * aNumberOrExpression [

	^ aNumberOrExpression multiplyHiGHSExpression: self
]

{ #category : 'arithmetic' }
HiGHSExpression >> + aNumberOrExpression [

	^ HiGHSSum parts: {
			  self.
			  aNumberOrExpression asHiGHSExpression }
]

{ #category : 'arithmetic' }
HiGHSExpression >> - aNumberOrExpression [

	^ self + aNumberOrExpression asHiGHSExpression negated
]

{ #category : 'arithmetic' }
HiGHSExpression >> / aNumber [

	^ aNumber asHiGHSExpression divideHiGHSExpression: self
]

{ #category : 'comparing' }
HiGHSExpression >> < aNumberOrExpression [

	^ HiGHSStrictRelation oppositeOf: self >= aNumberOrExpression
]

{ #category : 'comparing' }
HiGHSExpression >> <= aNumberOrExpression [
	"Answer a relation, for HiGHSModel>>subjectTo:."

	^ HiGHSRelation on: self - aNumberOrExpression lower: Float negativeInfinity upper: 0
]

{ #category : 'comparing' }
HiGHSExpression >> > aNumberOrExpression [

	^ HiGHSStrictRelation oppositeOf: self <= aNumberOrExpression
]

{ #category : 'comparing' }
HiGHSExpression >> >= aNumberOrExpression [
	"Answer a relation, for HiGHSModel>>subjectTo:."

	^ HiGHSRelation on: self - aNumberOrExpression lower: 0 upper: Float infinity
]

{ #category : 'converting' }
HiGHSExpression >> adaptToNumber: aNumber andCompare: aSelector [

	^ self adaptToNumber: aNumber andSend: aSelector
]

{ #category : 'converting' }
HiGHSExpression >> adaptToNumber: aNumber andSend: aSelector [
	"A number received an arithmetic message or a comparison with me as the argument: 3 * x, or 5 <= x."

	^ aNumber asHiGHSExpression perform: aSelector with: self
]

{ #category : 'private' }
HiGHSExpression >> addTo: aTerms times: aNumber [
	"Give my parts, multiplied by a number, to an object that collects them."

	self subclassResponsibility
]

{ #category : 'converting' }
HiGHSExpression >> asHiGHSExpression [

	^ self
]

{ #category : 'comparing' }
HiGHSExpression >> between: aNumber and: anotherNumber [
	"Answer a relation, for HiGHSModel>>subjectTo:."

	^ HiGHSRelation on: self lower: aNumber upper: anotherNumber
]

{ #category : 'private' }
HiGHSExpression >> divideHiGHSExpression: anExpression [
	"Only a number can divide. With a variable below, it is no formula that HiGHS knows."

	HiGHSModelError signal: ('{1} cannot be divided by {2}: HiGHS has no quotients of variables' format: {
				 anExpression.
				 self })
]

{ #category : 'comparing' }
HiGHSExpression >> equals: aNumberOrExpression [
	"Answer a relation, for HiGHSModel>>subjectTo:. I am not named =, which must keep its meaning for collections."

	^ HiGHSRelation on: self - aNumberOrExpression lower: 0 upper: 0
]

{ #category : 'private' }
HiGHSExpression >> multiplyHiGHSExpression: anExpression [

	^ HiGHSProduct of: anExpression and: self
]

{ #category : 'arithmetic' }
HiGHSExpression >> negated [

	^ HiGHSMultiple of: self times: -1
]

{ #category : 'printing' }
HiGHSExpression >> printOn: aStream [

	self terms printOn: aStream
]

{ #category : 'arithmetic' }
HiGHSExpression >> squared [

	^ self * self
]

{ #category : 'accessing' }
HiGHSExpression >> terms [
	"What I come to: each variable once with its coefficient."

	^ HiGHSTerms of: self
]
