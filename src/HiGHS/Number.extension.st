Extension { #name : 'Number' }

{ #category : '*HiGHS' }
Number >> asHiGHSExpression [

	^ HiGHSConstant on: self
]

{ #category : '*HiGHS' }
Number >> multiplyHiGHSExpression: anExpression [

	^ HiGHSMultiple of: anExpression times: self
]
