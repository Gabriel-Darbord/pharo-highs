"
I run the examples in the comments of the classes, so that a reader can trust them. The code after a line `Example:` is one example. When it ends with a comment, such as `solution goal ""700.0""`, the example must answer an object that prints so.
"
Class {
	#name : 'HiGHSCommentTest',
	#superclass : 'HiGHSTestCase',
	#category : 'HiGHS-Tests-Examples',
	#package : 'HiGHS-Tests',
	#tag : 'Examples'
}

{ #category : 'helpers' }
HiGHSCommentTest >> answerExpectedBy: aString [
	"What stands in the comment at the end, or nil."

	| code |
	code := aString trimBoth.
	(code endsWith: '"') ifFalse: [ ^ nil ].
	^ code allButLast copyAfterLast: $"
]

{ #category : 'helpers' }
HiGHSCommentTest >> classesToRead [

	^ #( 'BaselineOfHiGHS' 'HiGHS' 'HiGHS-Inspector' 'HiGHS-Examples' 'HiGHS-Tests' ) flatCollect: [ :each |
		  (PackageOrganizer default packageNamed: each) definedClasses ]
]

{ #category : 'helpers' }
HiGHSCommentTest >> exampleOf: aClass [
	"The lines with a tab that follow the word, or an empty string."

	| lines start |
	lines := aClass comment lines.
	start := lines indexOf: 'Example:' ifAbsent: [ ^ '' ].
	^ String streamContents: [ :stream |
			  start + 1 to: lines size do: [ :index |
					  | line |
					  line := lines at: index.
					  (line isEmpty or: [ line first = Character tab ]) ifFalse: [ ^ stream contents ].
					  stream
						  << line;
						  cr ] ]
]

{ #category : 'tests' }
HiGHSCommentTest >> testExamples [

	| failures count |
	failures := OrderedCollection new.
	count := 0.
	self classesToRead do: [ :class |
			| code answer expected |
			code := self exampleOf: class.
			code isEmpty ifFalse: [
					count := count + 1.
					answer := [ (Smalltalk compiler evaluate: code) printString ]
						          on: Error
						          do: [ :error |
								          failures add: class name -> error description.
								          nil ].
					expected := self answerExpectedBy: code.
					(answer isNotNil and: [ expected isNotNil and: [ expected ~= answer ] ]) ifTrue: [ failures add: class name -> answer ] ] ].
	self assertEmpty: failures.
	self assert: count > 20
]
