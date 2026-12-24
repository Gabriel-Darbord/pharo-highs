"
I say that the model has solutions, and that the goal has no limit: for each solution there is a better one. Most often a constraint or the bound of a variable was forgotten.
"
Class {
	#name : 'HiGHSUnboundedResult',
	#superclass : 'HiGHSNoSolution',
	#category : 'HiGHS-Results',
	#package : 'HiGHS',
	#tag : 'Results'
}

{ #category : 'accessing' }
HiGHSUnboundedResult >> explanation [

	^ 'without limit: the goal can be made as good as one likes'
]

{ #category : 'testing' }
HiGHSUnboundedResult >> isUnbounded [

	^ true
]
