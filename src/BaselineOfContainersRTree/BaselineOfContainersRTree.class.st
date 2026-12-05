"
I am the baseline of Containers-RTree, an R-tree of rectangles based on the R-tree of Roassal. Load with:

```
Metacello new
	baseline: 'ContainersRTree';
	repository: 'github://pharo-containers/Containers-RTree/src';
	load
```
"
Class {
	#name : 'BaselineOfContainersRTree',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfContainersRTree',
	#package : 'BaselineOfContainersRTree'
}

{ #category : 'baselines' }
BaselineOfContainersRTree >> baseline: spec [

	<baseline>
	spec for: #common do: [
		spec
			package: 'Containers-RTree';
			package: 'Containers-RTree-Tests' with: [ spec requires: #( 'Containers-RTree' ) ].
		spec
			group: 'Core' with: #( 'Containers-RTree' );
			group: 'Tests' with: #( 'Containers-RTree-Tests' );
			group: 'default' with: #( 'Core' 'Tests' ) ]
]
