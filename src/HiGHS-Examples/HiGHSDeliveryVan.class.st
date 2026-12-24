"
I am a van in the HiGHSDeliveriesExample.

Instance variables:
- name: my name
- capacity: how many kilograms I carry
- cost: what I cost when I leave
- isCold: whether I keep things cold
"
Class {
	#name : 'HiGHSDeliveryVan',
	#superclass : 'Object',
	#instVars : [
		'name',
		'capacity',
		'cost',
		'isCold'
	],
	#category : 'HiGHS-Examples',
	#package : 'HiGHS-Examples'
}

{ #category : 'instance creation' }
HiGHSDeliveryVan class >> named: aString capacity: aNumber cost: anotherNumber isCold: aBoolean [

	^ self new
		  setName: aString
		  capacity: aNumber
		  cost: anotherNumber
		  isCold: aBoolean;
		  yourself
]

{ #category : 'testing' }
HiGHSDeliveryVan >> canCarry: anOrder [

	^ isCold or: [ anOrder isCold not ]
]

{ #category : 'accessing' }
HiGHSDeliveryVan >> capacity [

	^ capacity
]

{ #category : 'accessing' }
HiGHSDeliveryVan >> cost [

	^ cost
]

{ #category : 'accessing' }
HiGHSDeliveryVan >> name [

	^ name
]

{ #category : 'printing' }
HiGHSDeliveryVan >> printOn: aStream [

	aStream << name
]

{ #category : 'initialization' }
HiGHSDeliveryVan >> setName: aString capacity: aNumber cost: anotherNumber isCold: aBoolean [

	name := aString.
	capacity := aNumber.
	cost := anotherNumber.
	isCold := aBoolean
]
