"
I build the tables that the inspector shows of a model and of an answer. Every column can be sorted, and numbers are sorted as numbers.

Example:

	| model |
	model := HiGHSModel new.
	model variable: 'x' from: 0.
	(HiGHSTableBuilder on: (SpPresenterBuilder newApplication: SpApplication new))
		addColumn: 'Name' text: [ :variable | variable name ];
		addColumn: 'Cost' number: [ :variable | variable cost ];
		items: model variables;
		table

Instance variables:
- table: the SpTablePresenter
"
Class {
	#name : 'HiGHSTableBuilder',
	#superclass : 'Object',
	#instVars : [
		'table'
	],
	#category : 'HiGHS-Inspector',
	#package : 'HiGHS-Inspector'
}

{ #category : 'instance creation' }
HiGHSTableBuilder class >> on: aPresenterBuilder [

	^ self new
		  setTable: aPresenterBuilder newTable;
		  yourself
]

{ #category : 'building' }
HiGHSTableBuilder >> addColumn: aString number: aBlock [

	self addColumn: aString showing: [ :each | HiGHSFormulaWriter stringOf: (aBlock value: each) ] sortedBy: aBlock
]

{ #category : 'private' }
HiGHSTableBuilder >> addColumn: aString showing: aBlock sortedBy: anotherBlock [

	table addColumn: (SpStringTableColumn new
			 title: aString;
			 evaluated: aBlock;
			 sortFunction: anotherBlock ascending;
			 yourself)
]

{ #category : 'building' }
HiGHSTableBuilder >> addColumn: aString text: aBlock [

	self addColumn: aString showing: aBlock sortedBy: aBlock
]

{ #category : 'accessing' }
HiGHSTableBuilder >> items: aCollection [

	table items: aCollection asArray
]

{ #category : 'initialization' }
HiGHSTableBuilder >> setTable: aPresenter [

	table := aPresenter.
	table
		addStyle: 'stList';
		beResizable
]

{ #category : 'accessing' }
HiGHSTableBuilder >> table [

	^ table
]
