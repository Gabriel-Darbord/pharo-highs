"
I compare the answers that Pharo gets with those of other programs, for models of others and for random models. The scripts write them:

	python3 -I scripts/instances.py <directory>
	uv run --locked --script scripts/random_models.py <directory>

The environment variable HIGHS_REFERENCES gives me the directory. Without it I am skipped, because the models are not part of the repository.
"
Class {
	#name : 'HiGHSReferenceTest',
	#superclass : 'HiGHSTestCase',
	#category : 'HiGHS-Tests-References',
	#package : 'HiGHS-Tests',
	#tag : 'References'
}

{ #category : 'helpers' }
HiGHSReferenceTest >> checkFilesIn: aString [

	| cases problems |
	cases := (self readFile: 'instances.json') select: [ :each | (each at: 'file') beginsWith: aString ].
	problems := OrderedCollection new.
	cases do: [ :each | (self problemWithFile: each) ifNotNil: [ :problem | problems add: (each at: 'file') -> problem ] ].
	self assertEmpty: problems.
	^ cases size
]

{ #category : 'helpers' }
HiGHSReferenceTest >> checkRandomModelsWith: aBlock [

	| problems |
	problems := OrderedCollection new.
	(self readFile: 'models.json') withIndexDo: [ :each :index |
			| reference |
			reference := HiGHSReferenceModel on: each.
			aBlock value: reference.
			(reference problemsWith: reference model solve) ifNotEmpty: [ :found | problems add: index -> found ] ].
	self assertEmpty: problems
]

{ #category : 'accessing' }
HiGHSReferenceTest >> defaultTimeLimit [

	^ 1 hour
]

{ #category : 'helpers' }
HiGHSReferenceTest >> directory [

	^ OSEnvironment current
		  at: 'HIGHS_REFERENCES'
		  ifPresent: [ :path | path asFileReference ]
		  ifAbsent: [ self skip: 'HIGHS_REFERENCES gives no directory with models' ]
]

{ #category : 'helpers' }
HiGHSReferenceTest >> problemWith: aResult expected: aDictionary [

	| status |
	status := aDictionary at: 'status'.
	status = 'Infeasible' ifTrue: [ ^ aResult isInfeasible ifFalse: [ aResult explanation ] ].
	status = 'Unbounded' ifTrue: [ ^ aResult isUnbounded ifFalse: [ aResult explanation ] ].
	(status = 'Optimal' and: [ aResult isOptimal ]) ifFalse: [ ^ aResult explanation ].
	({
		 (aDictionary at: 'goal').
		 (aDictionary at: 'written') } allSatisfy: [ :goal | goal isNil or: [ (aResult goal - goal) abs <= (1e-6 * (goal abs max: 1)) ] ])
		ifTrue: [ ^ nil ].
	^ aResult goal
]

{ #category : 'helpers' }
HiGHSReferenceTest >> problemWithFile: aDictionary [
	"What differs from the answer of the command, or nil. A failure is an answer too: the command fails with the same files."

	| result |
	result := [ self solveFile: self directory / (aDictionary at: 'file') ]
		          on: HiGHSFileError , HiGHSSolveError
		          do: [ :error |
				          ^ (self statusOfError: error) = (aDictionary at: 'status')
					            ifTrue: [ nil ]
					            ifFalse: [ error messageText ] ].
	^ self problemWith: result expected: aDictionary
]

{ #category : 'helpers' }
HiGHSReferenceTest >> readFile: aString [

	^ self directory / aString readStreamDo: [ :stream | STONJSON fromStream: stream ]
]

{ #category : 'helpers' }
HiGHSReferenceTest >> solveFile: aFile [

	| read |
	read := HiGHSModel fromFile: aFile.
	read options
		relativeGap: 0;
		absoluteGap: 0.
	^ [ read solve ] ensure: [ read release ]
]

{ #category : 'helpers' }
HiGHSReferenceTest >> statusOfError: anError [

	^ anError class = HiGHSFileError
		  ifTrue: [ 'unreadable' ]
		  ifFalse: [ 'Solve error' ]
]

{ #category : 'tests' }
HiGHSReferenceTest >> testFilesOfHiGHS [
	"The files of the check of HiGHS 1.16.1. Two of them must be refused."

	self assert: (self checkFilesIn: 'highs/') equals: 109
]

{ #category : 'tests' }
HiGHSReferenceTest >> testFilesOfMIPLIB [

	self assert: (self checkFilesIn: 'miplib/') equals: 20
]

{ #category : 'tests' }
HiGHSReferenceTest >> testRandomModelsRowByRow [

	self checkRandomModelsWith: [ :each | each buildRowByRow ]
]

{ #category : 'tests' }
HiGHSReferenceTest >> testRandomModelsWithMatrix [

	self checkRandomModelsWith: [ :each | each buildWithMatrix ]
]
