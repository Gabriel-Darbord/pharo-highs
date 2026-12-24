"
I am an order in the HiGHSDeliveriesExample.

Instance variables:
- name: who wants it
- weight: in kilograms
- income: what is earned when it is delivered
- isCold: whether it needs a cold van
"
Class {
	#name : 'HiGHSDeliveryOrder',
	#superclass : 'Object',
	#instVars : [
		'name',
		'weight',
		'income',
		'isCold'
	],
	#category : 'HiGHS-Examples',
	#package : 'HiGHS-Examples'
}

{ #category : 'instance creation' }
HiGHSDeliveryOrder class >> named: aString weight: aNumber income: anotherNumber isCold: aBoolean [

	^ self new
		  setName: aString
		  weight: aNumber
		  income: anotherNumber
		  isCold: aBoolean;
		  yourself
]

{ #category : 'accessing' }
HiGHSDeliveryOrder >> income [

	^ income
]

{ #category : 'testing' }
HiGHSDeliveryOrder >> isCold [

	^ isCold
]

{ #category : 'accessing' }
HiGHSDeliveryOrder >> name [

	^ name
]

{ #category : 'printing' }
HiGHSDeliveryOrder >> printOn: aStream [

	aStream << name
]

{ #category : 'initialization' }
HiGHSDeliveryOrder >> setName: aString weight: aNumber income: anotherNumber isCold: aBoolean [

	name := aString.
	weight := aNumber.
	income := anotherNumber.
	isCold := aBoolean
]

{ #category : 'accessing' }
HiGHSDeliveryOrder >> weight [

	^ weight
]
