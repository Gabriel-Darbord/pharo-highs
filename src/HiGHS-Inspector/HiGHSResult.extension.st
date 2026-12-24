Extension { #name : 'HiGHSResult' }

{ #category : '*HiGHS-Inspector' }
HiGHSResult >> inspectionAnswer: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Answer'>
	^ aBuilder newText
		  text: self summary;
		  beNotEditable;
		  yourself
]

{ #category : '*HiGHS-Inspector' }
HiGHSResult >> inspectionLog: aBuilder [

	<inspectorPresentationOrder: 10 title: 'Log of HiGHS'>
	^ aBuilder newText
		  text: self log;
		  beNotEditable;
		  yourself
]
