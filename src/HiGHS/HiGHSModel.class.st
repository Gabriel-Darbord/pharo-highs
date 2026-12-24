"
I am a problem for HiGHS: variables, constraints that they must respect, and a goal to make as small or as large as possible.

Example:

	| model chairs tables solution |
	model := HiGHSModel new.
	chairs := model integer: 'chairs' from: 0.
	tables := model integer: 'tables' from: 0.
	model subjectTo: chairs + (3 * tables) <= 40 named: 'wood'.
	model subjectTo: 2 * chairs + (4 * tables) <= 60 named: 'hours'.
	model maximize: 20 * chairs + (50 * tables).
	solution := model solve.
	solution goal. ""700.0""
	solution at: chairs. ""10""
	solution at: tables ""10""

I can be changed after a solution and solved again: HiGHS starts from the last one. While HiGHS works on me, I cannot be changed.

What I know is in objects of the image. HiGHS has its copy in native memory, made when I am first solved. The garbage collector frees it with me, and #release frees it at once. After the image was saved and started again, a new copy is made when it is needed.

Instance variables:
- name: my name, for people and files
- variables, constraints: in the order in which they were added
- variableNames, constraintNames: the HiGHSNames that keep names unique
- sense: 1 when the goal is to be small, -1 when it is to be large
- offset: the number in the goal that no variable changes
- products: the HiGHSTerms with the products of variables in the goal, or nil
- options: the HiGHSOptions
- engine: the copy that HiGHS has of me, or nil
- run: the HiGHSJob that works on me now, or nil
- start: a dictionary from variables to values, to begin the next run with, or nil
"
Class {
	#name : 'HiGHSModel',
	#superclass : 'Object',
	#instVars : [
		'name',
		'variables',
		'constraints',
		'variableNames',
		'constraintNames',
		'sense',
		'offset',
		'products',
		'options',
		'engine',
		'run',
		'start'
	],
	#category : 'HiGHS-Model',
	#package : 'HiGHS',
	#tag : 'Model'
}

{ #category : 'instance creation' }
HiGHSModel class >> fromFile: aFile [
	"A model that is written in a file whose name ends with .mps or .lp. This process waits, and the others go on."

	^ (HiGHSReadingJob on: self new file: aFile) result
]

{ #category : 'private' }
HiGHSModel >> addConstraintOf: aTerms from: aNumber to: anotherNumber named: aString [

	| constraint |
	aTerms variablesDo: [ :variable :coefficient |
			self checkVariable: variable.
			self checkCoefficient: coefficient ].
	aString ifNotNil: [ constraintNames check: aString ].
	constraint := self
		              addConstraintOf: aTerms variables
		              times: aTerms coefficients
		              from: aNumber
		              to: anotherNumber.
	aString ifNotNil: [ constraint name: aString ].
	^ constraint
]

{ #category : 'private' }
HiGHSModel >> addConstraintOf: anArray times: coefficients from: aNumber to: anotherNumber [
	"The variables and the coefficients were checked."

	self checkIdle.
	self checkLower: aNumber upper: anotherNumber.
	^ constraints addLast: (HiGHSConstraint new
			   setModel: self
			   index: constraints size + 1
			   lower: aNumber
			   upper: anotherNumber
			   variables: anArray
			   coefficients: coefficients;
			   yourself)
]

{ #category : 'private' }
HiGHSModel >> addVariableNamed: aString kind: aKind from: aNumber to: anotherNumber [

	| variable |
	variableNames check: aString.
	self checkLower: aNumber upper: anotherNumber.
	variable := (self
		             addVariables: 1
		             kind: aKind
		             from: aNumber
		             to: anotherNumber) first.
	variable name: aString.
	^ variable
]

{ #category : 'private' }
HiGHSModel >> addVariables: anInteger kind: aKind from: lower to: upper [

	| lowers uppers |
	self checkIdle.
	lowers := HiGHSMatrix numbers: lower times: anInteger.
	uppers := HiGHSMatrix numbers: upper times: anInteger.
	lowers with: uppers do: [ :first :second |
			self checkLower: first upper: second.
			aKind checkFrom: first to: second ].
	^ (1 to: anInteger)
		  collect: [ :position |
				  variables addLast: (HiGHSVariable new
						   setModel: self
						   index: variables size + 1
						   kind: aKind
						   lower: (lowers at: position)
						   upper: (uppers at: position);
						   yourself) ]
		  as: Array
]

{ #category : 'private' }
HiGHSModel >> beBusyWith: aJob [
	"I belong to the job until it is finished."

	self checkIdle.
	run := aJob
]

{ #category : 'variables - many' }
HiGHSModel >> binaries: anInteger [
	"An array of new variables that say yes or no."

	^ self integers: anInteger from: 0 to: 1
]

{ #category : 'variables' }
HiGHSModel >> binary: aString [
	"A new variable that says yes or no: it is 1 or 0."

	^ self integer: aString from: 0 to: 1
]

{ #category : 'private' }
HiGHSModel >> changeWith: aBlock thenTell: anotherBlock [
	"Change my objects, then the copy that HiGHS has. When that fails, the copy is no longer true: the next run makes a new one."

	self checkIdle.
	aBlock value.
	self engine ifNotNil: [ :current |
			[ anotherBlock value: current ]
				on: HiGHSSolveError
				do: [ :error | self release ] ]
]

{ #category : 'checking' }
HiGHSModel >> checkCoefficient: aNumber [
	"HiGHS refuses a matrix with larger numbers, without a word about where they are."

	(aNumber isNumber and: [ aNumber isNaN not and: [ aNumber abs < 1e15 ] ]) ifFalse: [
		HiGHSModelError signal: ('A coefficient must be a number between -1e15 and 1e15, and not {1}' format: { aNumber printString }) ]
]

{ #category : 'checking' }
HiGHSModel >> checkConstraint: aConstraint [

	(aConstraint isIn: self) ifFalse: [
		HiGHSModelError signal: ('The constraint {1} is not in this model' format: { aConstraint name }) ]
]

{ #category : 'checking' }
HiGHSModel >> checkIdle [

	run ifNotNil: [
			HiGHSModelBusyError signal:
				'HiGHS works on this model. Wait for the end of the run, or stop it, before you change the model or solve it again.' ]
]

{ #category : 'checking' }
HiGHSModel >> checkLower: aNumber upper: anotherNumber [
	"A lower bound above the upper one is allowed: it makes the model impossible, and HiGHS says so."

	{
		aNumber.
		anotherNumber } do: [ :each |
			(each isNumber and: [ each isNaN not ]) ifFalse: [
				HiGHSModelError signal: ('A bound must be a number, and not {1}' format: { each printString }) ] ].
	(aNumber >= 1e20 or: [ anotherNumber <= -1e20 ]) ifTrue: [
			HiGHSModelError signal: ('No number is between {1} and {2}: HiGHS takes 1e20 for infinite' format: {
						 aNumber.
						 anotherNumber }) ]
]

{ #category : 'checking' }
HiGHSModel >> checkSolvable [
	"HiGHS would refuse it too, and say it in its log only."

	(self isQuadratic and: [ self hasOnlyContinuousVariables not ]) ifTrue: [
			HiGHSModelError signal:
				'HiGHS cannot solve a goal with products of variables together with whole-number or semicontinuous variables. Make the goal linear, or all variables continuous.' ]
]

{ #category : 'checking' }
HiGHSModel >> checkVariable: aVariable [

	(aVariable isIn: self) ifFalse: [ HiGHSModelError signal: ('The variable {1} is not in this model' format: { aVariable name }) ]
]

{ #category : 'solving' }
HiGHSModel >> conflict [
	"Look for a small set of rules that contradict each other, and answer a HiGHSDiagnosis. It is for a model that #solve found impossible, and can take much longer than #solve. This process waits, and the others go on."

	| job |
	job := HiGHSConflictJob on: self.
	^ [ job result ] ifCurtailed: [ job stop ]
]

{ #category : 'accessing' }
HiGHSModel >> constraintNamed: aString [

	^ self
		  constraintNamed: aString
		  ifAbsent: [ HiGHSModelError signal: ('This model has no constraint named {1}' format: { aString }) ]
]

{ #category : 'accessing' }
HiGHSModel >> constraintNamed: aString ifAbsent: aBlock [
	"The names that nobody asked for do not exist yet, so they are made when nothing else has this one."

	^ constraintNames at: aString ifAbsent: [
			  constraints do: [ :each | each name ].
			  constraintNames at: aString ifAbsent: aBlock ]
]

{ #category : 'private' }
HiGHSModel >> constraintNames [

	^ constraintNames
]

{ #category : 'accessing' }
HiGHSModel >> constraints [

	^ constraints asArray
]

{ #category : 'private' }
HiGHSModel >> engine [
	"The copy that HiGHS has of me. Nil when there is none, or when it was made before the image was started again."

	(engine isNotNil and: [ engine isUsable not ]) ifTrue: [ engine := nil ].
	^ engine
]

{ #category : 'private' }
HiGHSModel >> engineFor: aJob [
	"Answer the copy for HiGHS, with all that is new. From now on the model belongs to the job."

	self checkIdle.
	self engine ifNil: [ engine := HiGHSEngine on: self ].
	[ engine update ]
		on: Error
		do: [ :error |
				self release.
				error pass ].
	self beBusyWith: aJob.
	^ engine
]

{ #category : 'printing' }
HiGHSModel >> formulas [
	"All of me as text that people can read. The end of a large model is left out."

	^ (HiGHSModelWriter on: self) text
]

{ #category : 'goal' }
HiGHSModel >> goal [
	"What is to be as small or as large as possible: the terms of a sum."

	| terms |
	terms := HiGHSTerms new.
	products ifNotNil: [ terms addAll: products times: 1 ].
	variables do: [ :each | each cost = 0 ifFalse: [ terms addVariable: each times: each cost ] ].
	terms addConstant: offset.
	^ terms
]

{ #category : 'testing' }
HiGHSModel >> hasOnlyContinuousVariables [

	^ variables allSatisfy: [ :each | each kind isContinuous ]
]

{ #category : 'initialization' }
HiGHSModel >> initialize [

	super initialize.
	name := 'model'.
	variables := OrderedCollection new.
	constraints := OrderedCollection new.
	variableNames := HiGHSNames prefix: 'x'.
	constraintNames := HiGHSNames prefix: 'c'.
	sense := 1.
	offset := 0.
	options := HiGHSOptions new
]

{ #category : 'variables' }
HiGHSModel >> integer: aString [
	"A new variable that can take any whole value, also a negative one."

	^ self integer: aString from: Float infinity negated to: Float infinity
]

{ #category : 'variables' }
HiGHSModel >> integer: aString from: aNumber [
	"A new variable that takes whole values only: this one or larger ones."

	^ self integer: aString from: aNumber to: Float infinity
]

{ #category : 'variables' }
HiGHSModel >> integer: aString from: aNumber to: anotherNumber [
	"A new variable that takes whole values only, between two numbers, both included."

	^ self
		  addVariableNamed: aString
		  kind: HiGHSVariableKind integer
		  from: aNumber
		  to: anotherNumber
]

{ #category : 'variables - many' }
HiGHSModel >> integers: anInteger from: lower to: upper [
	"An array of new variables with whole values. Each bound is a number for all of them, or a collection with one for each."

	^ self
		  addVariables: anInteger
		  kind: HiGHSVariableKind integer
		  from: lower
		  to: upper
]

{ #category : 'testing' }
HiGHSModel >> isBusy [
	"Whether HiGHS works on me, or will as soon as other models are solved."

	^ run isNotNil
]

{ #category : 'goal' }
HiGHSModel >> isMaximizing [

	^ sense = -1
]

{ #category : 'goal' }
HiGHSModel >> isQuadratic [
	"Whether the goal has products of variables."

	^ products isNotNil
]

{ #category : 'private' }
HiGHSModel >> jobEnded: aJob [

	run == aJob ifTrue: [ run := nil ]
]

{ #category : 'goal' }
HiGHSModel >> maximize: anExpression [
	"Look for the largest value. The expression can hold products of two variables when the goal is concave, as the negative of a sum of squares is."

	self setGoal: anExpression sense: -1
]

{ #category : 'goal' }
HiGHSModel >> minimize: anExpression [
	"Look for the smallest value. The expression can hold products of two variables when the goal is convex, as a sum of squares is."

	self setGoal: anExpression sense: 1
]

{ #category : 'accessing' }
HiGHSModel >> name [

	^ name
]

{ #category : 'accessing' }
HiGHSModel >> name: aString [

	name := aString
]

{ #category : 'solving' }
HiGHSModel >> newRun [
	"A run that did not begin: tell it what you want to know on the way, then start it."

	^ HiGHSRun on: self
]

{ #category : 'accessing' }
HiGHSModel >> numberOfConstraints [

	^ constraints size
]

{ #category : 'accessing' }
HiGHSModel >> numberOfVariables [

	^ variables size
]

{ #category : 'private' }
HiGHSModel >> offset [

	^ offset
]

{ #category : 'options' }
HiGHSModel >> options [

	^ options
]

{ #category : 'printing' }
HiGHSModel >> printOn: aStream [

	(aStream << 'a HiGHSModel (')
		<< name;
		<< ': ';
		print: variables size;
		<< ' variables, ';
		print: constraints size;
		<< ' constraints)'
]

{ #category : 'private' }
HiGHSModel >> products [

	^ products
]

{ #category : 'solving' }
HiGHSModel >> release [
	"Free the native memory now. The next run makes a new copy."

	self checkIdle.
	self engine ifNotNil: [ :current | current release ].
	engine := nil
]

{ #category : 'removing' }
HiGHSModel >> remove: aVariableOrConstraint [
	"A variable leaves the constraints and the goal too."

	aVariableOrConstraint removeFrom: self
]

{ #category : 'private' }
HiGHSModel >> remove: aSet from: aCollection names: aNames [

	aSet do: [ :each |
			each beRemoved.
			aNames remove: each name ].
	aCollection removeAllSuchThat: [ :each | aSet includes: each ].
	aCollection withIndexDo: [ :each :index | each index: index ]
]

{ #category : 'removing' }
HiGHSModel >> removeConstraints: aCollection [
	"Faster than one after the other."

	| removed indexes |
	aCollection do: [ :each | self checkConstraint: each ].
	removed := aCollection asIdentitySet.
	indexes := (removed collect: [ :each | each index ] as: Array) sort.
	self
		changeWith: [ self remove: removed from: constraints names: constraintNames ]
		thenTell: [ :theEngine | theEngine removeConstraints: indexes ]
]

{ #category : 'removing' }
HiGHSModel >> removeVariables: aCollection [
	"Faster than one after the other. They leave the constraints and the goal too."

	| removed indexes |
	aCollection do: [ :each | self checkVariable: each ].
	removed := aCollection asIdentitySet.
	indexes := (removed collect: [ :each | each index ] as: Array) sort.
	self
		changeWith: [
				constraints do: [ :each | each forgetVariables: removed ].
				products ifNotNil: [ products := (products withoutVariables: removed) productTerms ].
				self remove: removed from: variables names: variableNames ]
		thenTell: [ :theEngine | theEngine removeVariables: indexes ]
]

{ #category : 'variables' }
HiGHSModel >> semicontinuous: aString from: aNumber to: anotherNumber [
	"A new variable that is zero, or between two numbers. A machine that is off, or runs at 20 to 100 per hour."

	^ self
		  addVariableNamed: aString
		  kind: HiGHSVariableKind semicontinuous
		  from: aNumber
		  to: anotherNumber
]

{ #category : 'variables' }
HiGHSModel >> semiinteger: aString from: aNumber to: anotherNumber [
	"A new variable that is zero, or a whole number between two numbers. An order of none, or of 10 to 50 pieces."

	^ self
		  addVariableNamed: aString
		  kind: HiGHSVariableKind semiinteger
		  from: aNumber
		  to: anotherNumber
]

{ #category : 'private' }
HiGHSModel >> sense [

	^ sense
]

{ #category : 'private' }
HiGHSModel >> setGoal: anExpression sense: anInteger [

	| terms |
	terms := anExpression asHiGHSExpression terms.
	terms variablesDo: [ :variable :coefficient |
			self checkVariable: variable.
			self checkCoefficient: coefficient ].
	terms productsDo: [ :first :second :coefficient |
			self checkVariable: first.
			self checkVariable: second.
			self checkCoefficient: coefficient ].
	self checkCoefficient: terms constant.
	self
		changeWith: [
				variables do: [ :each | each setCost: 0 ].
				terms variablesDo: [ :variable :coefficient | variable setCost: coefficient ].
				products := terms productTerms.
				offset := terms constant.
				sense := anInteger ]
		thenTell: [ :theEngine | theEngine changeGoal ]
]

{ #category : 'private' }
HiGHSModel >> setVariables: anArray constraints: anotherArray sense: anInteger offset: aNumber products: aTerms [

	variables := anArray asOrderedCollection.
	constraints := anotherArray asOrderedCollection.
	sense := anInteger.
	offset := aNumber.
	products := aTerms
]

{ #category : 'solving' }
HiGHSModel >> solve [
	"Look for the best solution and answer a HiGHSResult. This process waits, and the others go on."

	^ self newRun solve
]

{ #category : 'solving' }
HiGHSModel >> solveInBackground [
	"Begin to look for the best solution, and answer the HiGHSRun at once. Ask it for the result, or stop it."

	^ self newRun
		  start;
		  yourself
]

{ #category : 'private' }
HiGHSModel >> solved: aResult [
	"The next run begins with this solution."

	aResult ifSolution: [ :solution | start := solution point ]
]

{ #category : 'private' }
HiGHSModel >> start [

	^ start
]

{ #category : 'solving' }
HiGHSModel >> startAfresh [
	"Forget the last solution, so that the next run begins with nothing."

	self release.
	start := nil
]

{ #category : 'solving' }
HiGHSModel >> startFrom: aSolutionOrPoint [
	"Begin the next run with these whole numbers instead of those of the last solution. HiGHS completes them when it can, and otherwise begins without them."

	self checkIdle.
	start := aSolutionOrPoint point
]

{ #category : 'constraints' }
HiGHSModel >> subjectTo: aRelation [
	"Add a rule that every solution respects, and answer the new constraint. A relation of a matrix gives an array of them."

	^ aRelation addTo: self named: nil
]

{ #category : 'constraints' }
HiGHSModel >> subjectTo: aRelation named: aString [
	"Add a rule with a name, by which the solution and a conflict show it."

	^ aRelation addTo: self named: aString
]

{ #category : 'variables' }
HiGHSModel >> variable: aString [
	"A new variable that can take any value, also a negative one."

	^ self variable: aString from: Float infinity negated to: Float infinity
]

{ #category : 'variables' }
HiGHSModel >> variable: aString from: aNumber [
	"A new variable that has this value or a larger one."

	^ self variable: aString from: aNumber to: Float infinity
]

{ #category : 'variables' }
HiGHSModel >> variable: aString from: aNumber to: anotherNumber [
	"A new variable between two values, both included."

	^ self
		  addVariableNamed: aString
		  kind: HiGHSVariableKind continuous
		  from: aNumber
		  to: anotherNumber
]

{ #category : 'accessing' }
HiGHSModel >> variableNamed: aString [

	^ self variableNamed: aString ifAbsent: [ HiGHSModelError signal: ('This model has no variable named {1}' format: { aString }) ]
]

{ #category : 'accessing' }
HiGHSModel >> variableNamed: aString ifAbsent: aBlock [
	"The names that nobody asked for do not exist yet, so they are made when nothing else has this one."

	^ variableNames at: aString ifAbsent: [
			  variables do: [ :each | each name ].
			  variableNames at: aString ifAbsent: aBlock ]
]

{ #category : 'private' }
HiGHSModel >> variableNames [

	^ variableNames
]

{ #category : 'accessing' }
HiGHSModel >> variables [

	^ variables asArray
]

{ #category : 'variables - many' }
HiGHSModel >> variables: anInteger from: lower to: upper [
	"An array of new variables. Each bound is a number for all of them, or a collection with one for each."

	^ self
		  addVariables: anInteger
		  kind: HiGHSVariableKind continuous
		  from: lower
		  to: upper
]

{ #category : 'files' }
HiGHSModel >> writeTo: aFile [
	"Write me to a file whose name ends with .mps or .lp, over what it holds. Names that the format does not allow are changed in the file. This process waits, and the others go on."

	^ (HiGHSWritingJob on: self file: aFile) result
]
