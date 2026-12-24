Extension { #name : 'HiGHSDiagnosis' }

{ #category : '*HiGHS-Inspector' }
HiGHSDiagnosis >> inspectionExplanation: aBuilder [

	<inspectorPresentationOrder: 1 title: 'Explanation'>
	^ aBuilder newText
		  text: self explanation;
		  beNotEditable;
		  yourself
]
