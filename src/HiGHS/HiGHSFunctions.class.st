"
I am the functions of the C interface of HiGHS (highs_c_api.h) that take little time. Each of my methods calls one of them, in the thread of the image. HiGHSWorker calls the others, which can take hours.

An array is an instance of HiGHSBuffer, and I pass its bytes. Rows and columns count from zero, as in C.

Example:

	| functions highs |
	functions := HiGHSFunctions uniqueInstance.
	highs := functions create.
	functions numCols: highs. ""0""
	functions destroy: highs
"
Class {
	#name : 'HiGHSFunctions',
	#superclass : 'FFILibrary',
	#category : 'HiGHS-Native',
	#package : 'HiGHS',
	#tag : 'Native'
}

{ #category : 'model' }
HiGHSFunctions >> addCols: highs count: count cost: cost lower: lower upper: upper [
	"Columns without coefficients: the rows that come later bring them."

	^ self ffiCall: #( int Highs_addCols #( void * highs , int count , void * cost , void * lower , void * upper , #( int ) 0 , nil , nil , nil ) )
]

{ #category : 'model' }
HiGHSFunctions >> addRows: highs count: count lower: lower upper: upper nz: numNz starts: starts indexes: indexes values: values [

	^ self ffiCall: #( int Highs_addRows #( void * highs , int count , void * lower , void * upper , int numNz , void * starts , void * indexes , void * values ) )
]

{ #category : 'model' }
HiGHSFunctions >> changeCoefficient: highs row: row col: col to: value [

	^ self ffiCall: #( int Highs_changeCoeff #( void * highs , int row , int col , double value ) )
]

{ #category : 'model' }
HiGHSFunctions >> changeColBounds: highs col: col lower: lower upper: upper [

	^ self ffiCall: #( int Highs_changeColBounds #( void * highs , int col , double lower , double upper ) )
]

{ #category : 'model' }
HiGHSFunctions >> changeCost: highs col: col to: cost [

	^ self ffiCall: #( int Highs_changeColCost #( void * highs , int col , double cost ) )
]

{ #category : 'model' }
HiGHSFunctions >> changeCosts: highs from: first to: last cost: cost [

	^ self ffiCall: #( int Highs_changeColsCostByRange #( void * highs , int first , int last , void * cost ) )
]

{ #category : 'model' }
HiGHSFunctions >> changeIntegrality: highs from: first to: last to: integrality [

	^ self ffiCall: #( int Highs_changeColsIntegralityByRange #( void * highs , int first , int last , void * integrality ) )
]

{ #category : 'model' }
HiGHSFunctions >> changeOffset: highs to: offset [

	^ self ffiCall: #( int Highs_changeObjectiveOffset #( void * highs , double offset ) )
]

{ #category : 'model' }
HiGHSFunctions >> changeRowBounds: highs row: row lower: lower upper: upper [

	^ self ffiCall: #( int Highs_changeRowBounds #( void * highs , int row , double lower , double upper ) )
]

{ #category : 'model' }
HiGHSFunctions >> changeSense: highs to: sense [

	^ self ffiCall: #( int Highs_changeObjectiveSense #( void * highs , int sense ) )
]

{ #category : 'life' }
HiGHSFunctions >> clearSolver: highs [

	^ self ffiCall: #( int Highs_clearSolver #( void * highs ) )
]

{ #category : 'names' }
HiGHSFunctions >> colName: highs col: col into: name [
	"HiGHS does not look how long the buffer is."

	^ self ffiCall: #( int Highs_getColName #( void * highs , int col , void * name ) )
]

{ #category : 'life' }
HiGHSFunctions >> create [

	^ self ffiCall: #( void * Highs_create #( ) )
]

{ #category : 'model' }
HiGHSFunctions >> deleteCols: highs count: count indexes: indexes [

	^ self ffiCall: #( int Highs_deleteColsBySet #( void * highs , int count , void * indexes ) )
]

{ #category : 'model' }
HiGHSFunctions >> deleteRows: highs count: count indexes: indexes [

	^ self ffiCall: #( int Highs_deleteRowsBySet #( void * highs , int count , void * indexes ) )
]

{ #category : 'life' }
HiGHSFunctions >> destroy: highs [

	self ffiCall: #( void Highs_destroy #( void * highs ) )
]

{ #category : 'answer' }
HiGHSFunctions >> float: highs info: name into: value [

	^ self ffiCall: #( int Highs_getDoubleInfoValue #( void * highs , void * name , void * value ) )
]

{ #category : 'options' }
HiGHSFunctions >> floatRange: highs name: name min: min max: max [

	^ self ffiCall: #( int Highs_getDoubleOptionValues #( void * highs , void * name , nil , void * min , void * max , nil ) )
]

{ #category : 'model' }
HiGHSFunctions >> getCols: highs to: last count: count cost: cost lower: lower upper: upper nz: numNz [
	"Without the matrix."

	^ self ffiCall: #( int Highs_getColsByRange #( void * highs , #( int ) 0 , int last , void * count , void * cost , void * lower , void * upper , void * numNz , nil , nil , nil ) )
]

{ #category : 'model' }
HiGHSFunctions >> getGoal: highs cols: numCol rows: numRow nz: numNz productCount: productCount sense: sense offset: offset starts: starts indexes: indexes values: values kinds: kinds [
	"The parts of a model that no other function gives. HiGHS fills the starts without the last one."

	^ self ffiCall: #( int Highs_getModel #( void * highs , #( int ) 1 , #( int ) 1 , void * numCol , void * numRow , void * numNz , void * productCount , void * sense , void * offset , nil , nil , nil , nil , nil , nil , nil , nil , void * starts , void * indexes , void * values , void * kinds ) )
]

{ #category : 'model' }
HiGHSFunctions >> getRowBounds: highs from: first to: last count: count lower: lower upper: upper nz: numNz [

	^ self ffiCall: #( int Highs_getRowsByRange #( void * highs , int first , int last , void * count , void * lower , void * upper , void * numNz , nil , nil , nil ) )
]

{ #category : 'model' }
HiGHSFunctions >> getRows: highs to: last count: count lower: lower upper: upper nz: numNz starts: starts indexes: indexes values: values [

	^ self ffiCall: #( int Highs_getRowsByRange #( void * highs , #( int ) 0 , int last , void * count , void * lower , void * upper , void * numNz , void * starts , void * indexes , void * values ) )
]

{ #category : 'answer' }
HiGHSFunctions >> getSolution: highs colValues: colValues colDuals: colDuals rowValues: rowValues rowDuals: rowDuals [

	^ self ffiCall: #( int Highs_getSolution #( void * highs , void * colValues , void * colDuals , void * rowValues , void * rowDuals ) )
]

{ #category : 'model' }
HiGHSFunctions >> hessianNumNz: highs [

	^ self ffiCall: #( int Highs_getHessianNumNz #( void * highs ) )
]

{ #category : 'answer' }
HiGHSFunctions >> integer: highs info: name into: value [

	^ self ffiCall: #( int Highs_getIntInfoValue #( void * highs , void * name , void * value ) )
]

{ #category : 'options' }
HiGHSFunctions >> integerRange: highs name: name min: min max: max [

	^ self ffiCall: #( int Highs_getIntOptionValues #( void * highs , void * name , nil , void * min , void * max , nil ) )
]

{ #category : 'accessing' }
HiGHSFunctions >> libraryName [
	"The library was checked before a function of it is looked for."

	^ HiGHSLibrary load file fullName
]

{ #category : 'answer' }
HiGHSFunctions >> longInteger: highs info: name into: value [

	^ self ffiCall: #( int Highs_getInt64InfoValue #( void * highs , void * name , void * value ) )
]

{ #category : 'answer' }
HiGHSFunctions >> modelStatus: highs [

	^ self ffiCall: #( int Highs_getModelStatus #( void * highs ) )
]

{ #category : 'model' }
HiGHSFunctions >> numCols: highs [

	^ self ffiCall: #( int Highs_getNumCol #( void * highs ) )
]

{ #category : 'model' }
HiGHSFunctions >> numNz: highs [

	^ self ffiCall: #( int Highs_getNumNz #( void * highs ) )
]

{ #category : 'model' }
HiGHSFunctions >> numRows: highs [

	^ self ffiCall: #( int Highs_getNumRow #( void * highs ) )
]

{ #category : 'answer' }
HiGHSFunctions >> objectiveValue: highs [

	^ self ffiCall: #( double Highs_getObjectiveValue #( void * highs ) )
]

{ #category : 'options' }
HiGHSFunctions >> optionType: highs name: name into: type [

	^ self ffiCall: #( int Highs_getOptionType #( void * highs , void * name , void * type ) )
]

{ #category : 'names' }
HiGHSFunctions >> passColName: highs col: col name: name [

	^ self ffiCall: #( int Highs_passColName #( void * highs , int col , void * name ) )
]

{ #category : 'model' }
HiGHSFunctions >> passHessian: highs dimension: dimension nz: numNz starts: starts indexes: indexes values: values [
	"The lower triangle of the matrix, column by column."

	^ self ffiCall: #( int Highs_passHessian #( void * highs , int dimension , int numNz , #( int ) 1 , void * starts , void * indexes , void * values ) )
]

{ #category : 'model' }
HiGHSFunctions >> passModel: highs cols: numCols rows: numRows nz: numNz sense: sense offset: offset cost: cost colLower: colLower colUpper: colUpper rowLower: rowLower rowUpper: rowUpper starts: starts indexes: indexes values: values integrality: integrality [
	"The matrix goes row by row. There is no quadratic part."

	^ self ffiCall: #( int Highs_passMip #( void * highs , int numCols , int numRows , int numNz , #( int ) 2 , int sense , double offset , void * cost , void * colLower , void * colUpper , void * rowLower , void * rowUpper , void * starts , void * indexes , void * values , void * integrality ) )
]

{ #category : 'names' }
HiGHSFunctions >> passRowName: highs row: row name: name [

	^ self ffiCall: #( int Highs_passRowName #( void * highs , int row , void * name ) )
]

{ #category : 'options' }
HiGHSFunctions >> resetOptions: highs [

	^ self ffiCall: #( int Highs_resetOptions #( void * highs ) )
]

{ #category : 'names' }
HiGHSFunctions >> rowName: highs row: row into: name [
	"HiGHS does not look how long the buffer is."

	^ self ffiCall: #( int Highs_getRowName #( void * highs , int row , void * name ) )
]

{ #category : 'answer' }
HiGHSFunctions >> runTime: highs [

	^ self ffiCall: #( double Highs_getRunTime #( void * highs ) )
]

{ #category : 'options' }
HiGHSFunctions >> setBoolean: highs name: name to: value [

	^ self ffiCall: #( int Highs_setBoolOptionValue #( void * highs , void * name , int value ) )
]

{ #category : 'callbacks' }
HiGHSFunctions >> setCallback: highs to: callback data: data [

	^ self ffiCall: #( int Highs_setCallback #( void * highs , void * callback , void * data ) )
]

{ #category : 'options' }
HiGHSFunctions >> setFloat: highs name: name to: value [

	^ self ffiCall: #( int Highs_setDoubleOptionValue #( void * highs , void * name , double value ) )
]

{ #category : 'options' }
HiGHSFunctions >> setInteger: highs name: name to: value [

	^ self ffiCall: #( int Highs_setIntOptionValue #( void * highs , void * name , int value ) )
]

{ #category : 'answer' }
HiGHSFunctions >> setSolution: highs count: count indexes: indexes values: values [

	^ self ffiCall: #( int Highs_setSparseSolution #( void * highs , int count , void * indexes , void * values ) )
]

{ #category : 'options' }
HiGHSFunctions >> setString: highs name: name to: value [

	^ self ffiCall: #( int Highs_setStringOptionValue #( void * highs , void * name , void * value ) )
]

{ #category : 'callbacks' }
HiGHSFunctions >> startCallback: highs type: type [

	^ self ffiCall: #( int Highs_startCallback #( void * highs , int type ) )
]

{ #category : 'life' }
HiGHSFunctions >> zeroAllClocks: highs [

	^ self ffiCall: #( int Highs_zeroAllClocks #( void * highs ) )
]
