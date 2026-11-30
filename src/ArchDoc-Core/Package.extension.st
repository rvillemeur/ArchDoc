Extension { #name : 'Package' }

{ #category : '*ArchDoc-Core' }
Package >> archDocComponentMap [
	"Extension of Pharo's Package: the map claiming me, or nil. A package belongs to one map:
	 two maps claiming it would draw two pictures of the same classes, and a reader would have
	 no way to choose."

	^ (ArchDocComponentMap maps
		   detect: [ :each | each packageNames includes: self name ]
		   ifNone: [ nil ]) ifNotNil: [ :class | class new ]
]

{ #category : '*ArchDoc-Core' }
Package >> archDocProject [
	"Extension of Pharo's Package: the project I belong to, read as a graph of packages, or nil
	 when no declared project claims me. A package answers for its own project alone, which is
	 the rule the tabs installed here are gated by."

	^ (ArchDocProject claiming: self name) ifNotNil: [ :project |
		  ArchDocProjectModel onPrefix: project packagePrefix ]
]

{ #category : '*ArchDoc-Core' }
Package >> inspectionWhereToStart: aBuilder [
	"Extension of Pharo's Package: where a newcomer starts in this package, the classes it
	 defines weighed and ordered. The model reads the package and the graph answers the order
	 itself, so this tab is one line. It lives here, and not in the documented project's own
	 package, because a method on Pharo's Package class exists once in an image: a second
	 documented project would collide with a copy of it rather than add one."

	<inspectorPresentationOrder: 95 title: 'Where to start'>
	^ (ArchDocModel onPackage: self) graph inspectionWhereToStart: aBuilder
]

{ #category : '*ArchDoc-Core' }
Package >> inspectionWhereToStartContext: aContext [
	"Extension of Pharo's Package: the packages of a declared project alone."

	^ aContext active: self isDocumentedByThisProject
]

{ #category : '*ArchDoc-Core' }
Package >> isDocumentedByThisProject [
	"Extension of Pharo's Package: whether a project declared through ArchDocProject owns me and
	 is entitled to answer for me. Every tab ArchDoc installs here is gated by this one rule.
	 Reading another project's layering would cost a scan of every method of every package a
	 reader opens, and would claim to speak for code the declaring project does not own."

	^ (ArchDocProject claiming: self name) notNil
]
