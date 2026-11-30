Extension { #name : 'Package' }

{ #category : '*ArchDoc-Roassal' }
Package >> inspectionArchitecture: aBuilder [
	"Extension of Pharo's Package: a reader asks a package what it holds, so the tab belongs on
	 the package and not on a class of ours. It is here, in ArchDoc's own Roassal package,
	 because Pharo's package class is not ours to edit and a documented project must not have to
	 define the tab a second time."

	<inspectorPresentationOrder: 90 title: 'Architecture'>
	^ aBuilder newRoassal
		canvas: (ArchDocGraphRenderer onPackageNamed: self name) canvas;
		yourself
]

{ #category : '*ArchDoc-Roassal' }
Package >> inspectionArchitectureContext: aContext [
	"Extension of Pharo's Package: the packages of a declared project alone. Deciding by reading
	 a package's declarations would cost a scan of every method of every package a reader opens,
	 and ArchDoc is only entitled to answer for a project that declared itself."

	^ aContext active: self isDocumentedByThisProject
]

{ #category : '*ArchDoc-Roassal' }
Package >> inspectionComponents: aBuilder [
	"Extension of Pharo's Package: the component altitude of a package, before the class one,
	 because a reader asking what a package is wants six parts and not twenty class names. The
	 picture is drawn by the map that claims the package."

	<inspectorPresentationOrder: 85 title: 'Components'>
	^ aBuilder newRoassal
		canvas: (ArchDocComponentRenderer onMap: self archDocComponentMap) canvas;
		yourself
]

{ #category : '*ArchDoc-Roassal' }
Package >> inspectionComponentsContext: aContext [
	"Extension of Pharo's Package: offer the components tab where a map claims the package, and
	 nowhere else. A package no map claims has no parts to draw."

	^ aContext active: self archDocComponentMap notNil
]

{ #category : '*ArchDoc-Roassal' }
Package >> inspectionNeighbours: aBuilder [
	"Extension of Pharo's Package: the widest altitude, before the parts and the classes,
	 because the first question asked of a package is where it sits. The project the package
	 belongs to is drawn whole with this package filled apart from the rest, and a forbidden
	 arrow is drawn in red."

	<inspectorPresentationOrder: 80 title: 'Neighbours'>
	^ aBuilder newRoassal
		canvas: (ArchDocPackageRenderer
				 onProject: self archDocProject
				 focusing: self) canvas;
		yourself
]

{ #category : '*ArchDoc-Roassal' }
Package >> inspectionNeighboursContext: aContext [
	"Extension of Pharo's Package: the packages of a declared project alone, the same rule the
	 architecture tab is gated by. Drawing a project nobody declared would claim to speak for
	 code no declaration covers."

	^ aContext active: self isDocumentedByThisProject
]
