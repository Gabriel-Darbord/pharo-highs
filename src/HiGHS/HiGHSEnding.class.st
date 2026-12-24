"
I say why HiGHS stopped before the best solution was found and proven.

Example:

	| model x y |
	model := HiGHSModel new.
	x := model variable: 'x' from: 0.
	y := model variable: 'y' from: 0.
	model subjectTo: x + (3 * y) <= 40.
	model subjectTo: 2 * x + (4 * y) <= 60.
	model maximize: x + (2 * y).
	model options
		at: 'presolve' put: 'off';
		at: 'simplex_iteration_limit' put: 0.
	model solve ending text ""'the limit of iterations was reached'""

Instance variables:
- code: the number that HiGHS gives me
- text: what I mean, for people
"
Class {
	#name : 'HiGHSEnding',
	#superclass : 'Object',
	#instVars : [
		'code',
		'text'
	],
	#classInstVars : [
		'endings'
	],
	#category : 'HiGHS-Results',
	#package : 'HiGHS',
	#tag : 'Results'
}

{ #category : 'accessing' }
HiGHSEnding class >> endings [

	^ endings ifNil: [
			  endings := {
				             (11 -> 'it proved that the goal passes the bound of the options').
				             (12 -> 'it reached the target of the options').
				             (13 -> 'the time limit was reached').
				             (14 -> 'the limit of iterations was reached').
				             (15 -> 'HiGHS could not decide, most often because the numbers of the model are very large and very small').
				             (16 -> 'the limit of solutions or nodes was reached').
				             (17 -> 'it was stopped').
				             (18 -> 'the limit of memory was reached').
				             (19 -> 'HiGHS stopped itself') } collect: [ :each | self new setCode: each key text: each value ] ]
]

{ #category : 'accessing' }
HiGHSEnding class >> stopped [
	"Somebody sent stop to the run."

	^ self withCode: 17
]

{ #category : 'accessing' }
HiGHSEnding class >> withCode: anInteger [

	^ self endings
		  detect: [ :each | each code = anInteger ]
		  ifNone: [ HiGHSSolveError signal: ('HiGHS answered the unknown status {1}' format: { anInteger }) ]
]

{ #category : 'accessing' }
HiGHSEnding >> code [

	^ code
]

{ #category : 'testing' }
HiGHSEnding >> isStop [
	"Whether somebody stopped the run."

	^ code = 17
]

{ #category : 'testing' }
HiGHSEnding >> isTimeLimit [

	^ code = 13
]

{ #category : 'testing' }
HiGHSEnding >> isUnknown [
	"Whether HiGHS gave up without a limit or a stop."

	^ #( 15 19 ) includes: code
]

{ #category : 'printing' }
HiGHSEnding >> printOn: aStream [

	aStream << 'a HiGHSEnding (' << text << ')'
]

{ #category : 'initialization' }
HiGHSEnding >> setCode: anInteger text: aString [

	code := anInteger.
	text := aString
]

{ #category : 'accessing' }
HiGHSEnding >> text [

	^ text
]
