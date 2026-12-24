"
I load the binding to HiGHS. My groups:

- Core: the models, the answers and the native library
- Inspector: what the inspector shows of a model and of an answer
- Examples: four examples of real problems
- Tests: the tests, with all that they need
- default: Core, Inspector and Examples
- all: everything

To load me:

	Metacello new
		baseline: 'HiGHS';
		repository: 'github://Gabriel-Darbord/pharo-highs:main/src';
		load
"
Class {
	#name : 'BaselineOfHiGHS',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfHiGHS',
	#package : 'BaselineOfHiGHS'
}

{ #category : 'baselines' }
BaselineOfHiGHS >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec
				package: 'HiGHS';
				package: 'HiGHS-Inspector' with: [ spec requires: #( 'HiGHS' ) ];
				package: 'HiGHS-Examples' with: [ spec requires: #( 'HiGHS' ) ];
				package: 'HiGHS-Tests' with: [ spec requires: #( 'HiGHS' 'HiGHS-Inspector' 'HiGHS-Examples' ) ].
			spec
				group: 'Core' with: #( 'HiGHS' );
				group: 'Inspector' with: #( 'Core' 'HiGHS-Inspector' );
				group: 'Examples' with: #( 'Core' 'HiGHS-Examples' );
				group: 'Tests' with: #( 'default' 'HiGHS-Tests' );
				group: 'default' with: #( 'Core' 'Inspector' 'Examples' );
				group: 'all' with: #( 'default' 'Tests' ) ]
]
