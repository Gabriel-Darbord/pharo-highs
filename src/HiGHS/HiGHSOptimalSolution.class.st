"
I am the best solution: no other one has a better goal. With whole numbers, ""best"" means within the gap of the options, which is 0.01 percent when nothing is said. See `HiGHSOptions>>relativeGap:`.
"
Class {
	#name : 'HiGHSOptimalSolution',
	#superclass : 'HiGHSSolution',
	#category : 'HiGHS-Results',
	#package : 'HiGHS',
	#tag : 'Results'
}

{ #category : 'accessing' }
HiGHSOptimalSolution >> explanation [

	^ 'the best goal is {1}' format: { (HiGHSFormulaWriter stringOf: goal) }
]

{ #category : 'testing' }
HiGHSOptimalSolution >> isOptimal [

	^ true
]
