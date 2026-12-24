"
I am the kind of a variable: which values between its bounds it can take. There are four of me:

- continuous: any number
- integer: a whole number
- semicontinuous: zero, or any number between the bounds
- semiinteger: zero, or a whole number between the bounds

Example:

	HiGHSVariableKind integer isWhole ""true""

Instance variables:
- name: my name
- code: the number that the C interface of HiGHS gives me
- isWhole: whether the value must be a whole number
- isSemi: whether the value can also be zero
"
Class {
	#name : 'HiGHSVariableKind',
	#superclass : 'Object',
	#instVars : [
		'name',
		'code',
		'isWhole',
		'isSemi'
	],
	#classInstVars : [
		'kinds'
	],
	#category : 'HiGHS-Model',
	#package : 'HiGHS',
	#tag : 'Model'
}

{ #category : 'accessing' }
HiGHSVariableKind class >> continuous [

	^ self withCode: 0
]

{ #category : 'accessing' }
HiGHSVariableKind class >> integer [

	^ self withCode: 1
]

{ #category : 'accessing' }
HiGHSVariableKind class >> kinds [
	"In the order of their codes."

	^ kinds ifNil: [
			  kinds := {
				           (self new
					            setName: 'continuous'
					            code: 0
					            isWhole: false
					            isSemi: false).
				           (self new
					            setName: 'integer'
					            code: 1
					            isWhole: true
					            isSemi: false).
				           (self new
					            setName: 'semicontinuous'
					            code: 2
					            isWhole: false
					            isSemi: true).
				           (self new
					            setName: 'semiinteger'
					            code: 3
					            isWhole: true
					            isSemi: true) } ]
]

{ #category : 'accessing' }
HiGHSVariableKind class >> largestSemiUpper [
	"HiGHS changes a larger upper bound of a semicontinuous variable to this one."

	^ 1e5
]

{ #category : 'accessing' }
HiGHSVariableKind class >> semicontinuous [

	^ self withCode: 2
]

{ #category : 'accessing' }
HiGHSVariableKind class >> semiinteger [

	^ self withCode: 3
]

{ #category : 'accessing' }
HiGHSVariableKind class >> whole: aBoolean semi: anotherBoolean [

	^ self kinds detect: [ :each | each isWhole = aBoolean and: [ each isSemi = anotherBoolean ] ]
]

{ #category : 'accessing' }
HiGHSVariableKind class >> withCode: anInteger [

	^ self kinds at: anInteger + 1
]

{ #category : 'checking' }
HiGHSVariableKind >> checkFrom: lower to: upper [
	"HiGHS changes or refuses some bounds of semicontinuous variables, and says so only in its log."

	isSemi ifFalse: [ ^ self ].
	lower < 0 ifTrue: [ HiGHSModelError signal: ('The lower bound of a {1} variable cannot be negative' format: { name }) ].
	upper > self class largestSemiUpper ifTrue: [
			HiGHSModelError signal: ('The upper bound of a {1} variable must be given, and be at most {2}' format: {
						 name.
						 (HiGHSFormulaWriter stringOf: self class largestSemiUpper) }) ]
]

{ #category : 'accessing' }
HiGHSVariableKind >> code [

	^ code
]

{ #category : 'testing' }
HiGHSVariableKind >> isContinuous [

	^ code = 0
]

{ #category : 'testing' }
HiGHSVariableKind >> isSemi [

	^ isSemi
]

{ #category : 'testing' }
HiGHSVariableKind >> isWhole [

	^ isWhole
]

{ #category : 'accessing' }
HiGHSVariableKind >> name [

	^ name
]

{ #category : 'printing' }
HiGHSVariableKind >> printOn: aStream [

	aStream << name
]

{ #category : 'initialization' }
HiGHSVariableKind >> setName: aString code: anInteger isWhole: aBoolean isSemi: anotherBoolean [

	name := aString.
	code := anInteger.
	isWhole := aBoolean.
	isSemi := anotherBoolean
]
