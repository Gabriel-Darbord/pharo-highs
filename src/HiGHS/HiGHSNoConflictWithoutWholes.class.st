"
I say that the rules of a model agree while its whole-number variables may take broken numbers, and its semicontinuous ones all numbers from zero. When HiGHS says that such a model is impossible, only the whole numbers make it so. HiGHS cannot tell which rules are to blame then.

I do not say that the model is possible. Solve it to know.
"
Class {
	#name : 'HiGHSNoConflictWithoutWholes',
	#superclass : 'HiGHSDiagnosis',
	#category : 'HiGHS-Conflicts',
	#package : 'HiGHS',
	#tag : 'Conflicts'
}

{ #category : 'accessing' }
HiGHSNoConflictWithoutWholes >> explanation [

	^ 'the rules agree while broken numbers are allowed: if the model is impossible, only the whole-number or semicontinuous variables make it so'
]
