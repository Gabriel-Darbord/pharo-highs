"
I say that the model is impossible, or that its goal has no limit, and that HiGHS did not find out which. To know it, solve the model with the goal 0: when that has a solution, the goal has no limit.
"
Class {
	#name : 'HiGHSInfeasibleOrUnboundedResult',
	#superclass : 'HiGHSNoSolution',
	#category : 'HiGHS-Results',
	#package : 'HiGHS',
	#tag : 'Results'
}

{ #category : 'accessing' }
HiGHSInfeasibleOrUnboundedResult >> explanation [

	^ 'impossible or without limit: HiGHS did not find out which'
]

{ #category : 'testing' }
HiGHSInfeasibleOrUnboundedResult >> isInfeasibleOrUnbounded [

	^ true
]
