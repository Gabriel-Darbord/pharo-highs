Class {
	#name : 'HiGHSOptionsTest',
	#superclass : 'HiGHSTestCase',
	#category : 'HiGHS-Tests-Model',
	#package : 'HiGHS-Tests',
	#tag : 'Model'
}

{ #category : 'tests' }
HiGHSOptionsTest >> testOneThreadByDefault [

	self assert: (model options at: 'threads') equals: 1
]

{ #category : 'tests' }
HiGHSOptionsTest >> testOptionsDoNotStayInHiGHS [

	| x |
	x := model integer: 'x' from: 0 to: 5.
	model maximize: x.
	model options relativeGap: 0.25.
	model solve.
	model options removeKey: 'mip_rel_gap'.
	self assert: (model solve log includesSubstring: 'tolerance: 0.01%')
]

{ #category : 'tests' }
HiGHSOptionsTest >> testOptionsReachHiGHS [

	| x y solution |
	x := model integer: 'x' from: 0 to: 5.
	y := model integer: 'y' from: 0 to: 5.
	model subjectTo: 7 * x + (9 * y) <= 61.
	model maximize: 4 * x + (5 * y).
	model options
		relativeGap: 0.25;
		threads: 2.
	solution := model solve.
	self assert: (solution log includesSubstring: 'tolerance: 25%').
	self assert: (solution log includesSubstring: 'across 2 threads')
]

{ #category : 'tests' }
HiGHSOptionsTest >> testTimeLimitTakesADuration [

	model options timeLimit: 2 minutes.
	self assert: (model options at: 'time_limit') equals: 120.
	model options timeLimit: 0.5.
	self assert: (model options at: 'time_limit') equals: 0.5
]

{ #category : 'tests' }
HiGHSOptionsTest >> testUnknownOption [

	model options at: 'time_limits' put: 3.
	self should: [ model solve ] raise: HiGHSOptionError saying: 'HiGHS 1.16.1 has no option named time_limits'.
	self deny: model isBusy
]

{ #category : 'tests' }
HiGHSOptionsTest >> testWithoutLog [

	| x |
	x := model variable: 'x' from: -1 to: 1.
	model maximize: x.
	self denyEmpty: model solve log.
	model options withoutLog.
	self assertEmpty: model solve log.
	self assert: model solve goal equals: 1.
	model minimize: x * x * -1.
	self should: [ model solve ] raise: HiGHSSolveError saying: 'withoutLog'
]

{ #category : 'tests' }
HiGHSOptionsTest >> testWrongValues [

	model options threads: -3.
	self
		should: [ model solve ]
		raise: HiGHSOptionError
		saying: 'The option threads cannot be -3. It takes a whole number from 0 to 2147483647.'.
	model options
		threads: 1;
		relativeGap: 'small'.
	self should: [ model solve ] raise: HiGHSOptionError saying: 'It takes a number from 0 to infinity'.
	model options
		relativeGap: 0;
		at: 'presolve' put: 'perhaps'.
	self should: [ model solve ] raise: HiGHSOptionError saying: 'The option presolve cannot be ''perhaps'''.
	model options
		at: 'presolve' put: 'off';
		at: 'output_flag' put: 1.
	self should: [ model solve ] raise: HiGHSOptionError saying: 'It takes true or false'
]
