"
I say that the model is impossible: nothing respects all its constraints. `HiGHSModel>>conflict` finds a few that contradict each other.
"
Class {
	#name : 'HiGHSInfeasibleResult',
	#superclass : 'HiGHSNoSolution',
	#category : 'HiGHS-Results',
	#package : 'HiGHS',
	#tag : 'Results'
}

{ #category : 'accessing' }
HiGHSInfeasibleResult >> explanation [

	^ 'impossible: nothing respects all the constraints'
]

{ #category : 'testing' }
HiGHSInfeasibleResult >> isInfeasible [

	^ true
]
