"
I am a solution of a model with whole numbers that HiGHS found on its way: better than those before me, and perhaps not the best one. A HiGHSRun gives me to its improvement block.

Instance variables:
- goal: the value of the goal
- bound: no solution can have a better goal than this
- seconds: when I was found, counted from the start of the run
"
Class {
	#name : 'HiGHSImprovement',
	#superclass : 'HiGHSPoint',
	#instVars : [
		'goal',
		'bound',
		'seconds'
	],
	#category : 'HiGHS-Results',
	#package : 'HiGHS',
	#tag : 'Results'
}

{ #category : 'accessing' }
HiGHSImprovement >> bound [

	^ bound
]

{ #category : 'accessing' }
HiGHSImprovement >> gap [
	"How far from the best I can be, as a part of the goal: 0.05 is five percent."

	^ HiGHSResult gapFrom: goal to: bound
]

{ #category : 'accessing' }
HiGHSImprovement >> goal [

	^ goal
]

{ #category : 'accessing' }
HiGHSImprovement >> seconds [

	^ seconds
]

{ #category : 'initialization' }
HiGHSImprovement >> setGoal: aFloat bound: anotherFloat seconds: aNumber [

	goal := aFloat.
	bound := anotherFloat.
	seconds := aNumber
]
