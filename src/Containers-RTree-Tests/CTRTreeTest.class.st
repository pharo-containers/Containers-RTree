"
I check `CTRTree`: searches by point and by rectangle (borders and rectangles of size 0 included), the order of the answers, adding again, removing and updating, the balance of the tree, and random rectangles against a linear scan.
"
Class {
	#name : 'CTRTreeTest',
	#superclass : 'TestCase',
	#instVars : [
		'tree'
	],
	#category : 'Containers-RTree-Tests',
	#package : 'Containers-RTree-Tests'
}

{ #category : 'helpers' }
CTRTreeTest >> addSquaresAlongTheDiagonal: aCount [
	"Add the numbers 1 to aCount, number i in the 10 by 10 square at i * 10 @ i * 10: neighbors share a corner."

	1 to: aCount do: [ :each | tree add: each bounds: (each * 10 @ (each * 10) extent: 10 @ 10) ]
]

{ #category : 'helpers' }
CTRTreeTest >> randomRectanglesFrom: aRandom count: aCount [

	^ (1 to: aCount) collect: [ :each | aRandom next * 1000 @ (aRandom next * 1000) extent: aRandom next * 60 @ (aRandom next * 60) ]
]

{ #category : 'helpers' }
CTRTreeTest >> scan: aDictionary at: aPoint [
	"Answer, sorted, the keys of aDictionary (key -> rectangle) whose rectangle holds aPoint: the linear search the tree must agree with."

	^ (aDictionary keys select: [ :each |
		   | rectangle |
		   rectangle := aDictionary at: each.
		   aPoint >= rectangle origin and: [ aPoint <= rectangle corner ] ]) asArray sort
]

{ #category : 'running' }
CTRTreeTest >> setUp [

	super setUp.
	tree := CTRTree new
]

{ #category : 'tests' }
CTRTreeTest >> testAddAnswersTheValue [

	self assert: (tree add: #a bounds: (0 @ 0 corner: 10 @ 10)) equals: #a.
	self assert: tree size equals: 1.
	self assert: (tree includes: #a)
]

{ #category : 'tests' }
CTRTreeTest >> testAddUsesTheBoundsBlock [

	tree boundsBlock: [ :each | each @ each extent: 5 @ 5 ].
	tree add: 10.
	self assert: (tree boundsOf: 10) equals: (10 @ 10 corner: 15 @ 15)
]

{ #category : 'tests' }
CTRTreeTest >> testAddingAValueAgainMovesItToTheTop [

	#( #a #b ) do: [ :each | tree add: each bounds: (0 @ 0 corner: 10 @ 10) ].
	tree add: #a bounds: (0 @ 0 corner: 20 @ 20).
	self assert: tree size equals: 2.
	self assert: (tree valuesAtPoint: 5 @ 5) asArray equals: #( #b #a )
]

{ #category : 'tests' }
CTRTreeTest >> testBoundsHoldEveryValue [

	self addSquaresAlongTheDiagonal: 20.
	self assert: tree bounds equals: (10 @ 10 corner: 210 @ 210)
]

{ #category : 'tests' }
CTRTreeTest >> testDoFollowsTheOrderTheyWereAdded [

	#( 3 1 2 ) do: [ :each | tree add: each bounds: (each @ each extent: 1 @ 1) ].
	self assert: tree asArray equals: #( 3 1 2 )
]

{ #category : 'tests' }
CTRTreeTest >> testNewTreeIsEmpty [

	self assert: tree isEmpty.
	self assert: tree size equals: 0.
	self assert: tree bounds isNil.
	self assert: (tree valuesAtPoint: 0 @ 0) isEmpty
]

{ #category : 'tests' }
CTRTreeTest >> testRandomRectanglesAgreeWithALinearScan [

	| random rectangles |
	random := Random seed: 42.
	rectangles := Dictionary new.
	(self randomRectanglesFrom: random count: 300) doWithIndex: [ :each :index |
		rectangles at: index put: each.
		tree add: index bounds: each ].
	(1 to: 300 by: 3) do: [ :each |
		tree remove: each.
		rectangles removeKey: each ].
	self assert: tree isBalanced.
	100 timesRepeat: [
		| point |
		point := random next * 1000 @ (random next * 1000).
		self assert: (tree valuesAtPoint: point) asArray equals: (self scan: rectangles at: point) ]
]

{ #category : 'tests' }
CTRTreeTest >> testRemove [

	self addSquaresAlongTheDiagonal: 20.
	tree remove: 5.
	self assert: tree size equals: 19.
	self deny: (tree includes: 5).
	self assert: (tree valuesAtPoint: 55 @ 55) isEmpty
]

{ #category : 'tests - errors' }
CTRTreeTest >> testRemoveAMissingValueRaisesError [

	self should: [ tree remove: #missing ] raise: NotFound
]

{ #category : 'tests' }
CTRTreeTest >> testRemoveShrinksTheBounds [

	self addSquaresAlongTheDiagonal: 20.
	tree remove: 20.
	self assert: tree bounds equals: (10 @ 10 corner: 200 @ 200)
]

{ #category : 'tests' }
CTRTreeTest >> testRemoveTheLastValueEmptiesTheTree [

	tree add: #a bounds: (0 @ 0 corner: 10 @ 10).
	tree remove: #a.
	self assert: tree isEmpty.
	self assert: tree bounds isNil
]

{ #category : 'tests' }
CTRTreeTest >> testTreeStaysBalancedAndShallow [

	self addSquaresAlongTheDiagonal: 1000.
	self assert: tree isBalanced.
	self assert: tree height <= 15
]

{ #category : 'tests - errors' }
CTRTreeTest >> testUpdateAMissingValueRaisesError [

	self should: [ tree update: #missing bounds: (0 @ 0 corner: 1 @ 1) ] raise: NotFound
]

{ #category : 'tests' }
CTRTreeTest >> testUpdateMovesAValueAndKeepsItsOrder [

	#( #a #b ) do: [ :each | tree add: each bounds: (0 @ 0 corner: 10 @ 10) ].
	tree update: #a bounds: (100 @ 100 corner: 110 @ 110).
	self assert: (tree valuesAtPoint: 5 @ 5) asArray equals: #( #b ).
	self assert: (tree valuesAtPoint: 105 @ 105) asArray equals: #( #a ).
	tree update: #a bounds: (0 @ 0 corner: 10 @ 10).
	self assert: (tree valuesAtPoint: 5 @ 5) asArray equals: #( #a #b )
]

{ #category : 'tests' }
CTRTreeTest >> testValueAtPointIfNone [

	self assert: (tree valueAtPoint: 5 @ 5 ifNone: [ #none ]) equals: #none
]

{ #category : 'tests' }
CTRTreeTest >> testValueAtPointIsTheTopmost [

	#( #c #a #b ) do: [ :each | tree add: each bounds: (0 @ 0 corner: 10 @ 10) ].
	self assert: (tree valueAtPoint: 5 @ 5 ifNone: [ nil ]) equals: #b
]

{ #category : 'tests' }
CTRTreeTest >> testValuesAtPoint [

	self addSquaresAlongTheDiagonal: 20.
	self assert: (tree valuesAtPoint: 55 @ 55) asArray equals: #( 5 ).
	self assert: (tree valuesAtPoint: 300 @ 0) isEmpty
]

{ #category : 'tests' }
CTRTreeTest >> testValuesAtPointAreInTheOrderTheyWereAdded [

	#( #c #a #b ) do: [ :each | tree add: each bounds: (0 @ 0 corner: 10 @ 10) ].
	self assert: (tree valuesAtPoint: 5 @ 5) asArray equals: #( #c #a #b )
]

{ #category : 'tests' }
CTRTreeTest >> testValuesAtPointFindAZeroSizedRectangle [

	tree add: #point bounds: (5 @ 5 corner: 5 @ 5).
	self assert: (tree valuesAtPoint: 5 @ 5) asArray equals: #( #point )
]

{ #category : 'tests' }
CTRTreeTest >> testValuesAtPointIncludeBorders [

	self addSquaresAlongTheDiagonal: 20.
	self assert: (tree valuesAtPoint: 60 @ 60) asArray equals: #( 5 6 )
]

{ #category : 'tests' }
CTRTreeTest >> testValuesIn [

	self addSquaresAlongTheDiagonal: 20.
	self assert: (tree valuesIn: (45 @ 45 corner: 75 @ 75)) asArray equals: #( 4 5 6 7 )
]
