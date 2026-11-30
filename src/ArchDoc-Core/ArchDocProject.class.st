"
I am the declaration that a project is documented by ArchDoc.

A project declares itself by subclassing me and answering, on the class side, the prefix every one of its package names begins with. Nothing registers the subclass and nothing has to be loaded first: `ArchDocProject class >> projects` reads `allSubclasses`, the same way `ArchDocComponentMap class >> maps` finds the component maps.

The inspector tabs ArchDoc installs on Pharo's own Package class are gated on me. `Package >> isDocumentedByThisProject` asks whether a declared project claims the package, so two documented projects can live in one image without either of them defining a tab a second time — which would be a collision, not a duplicate.

My subclasses hold no state and are never instantiated. A subclass is a name and a prefix.
"
Class {
	#name : 'ArchDocProject',
	#superclass : 'Object',
	#category : 'ArchDoc-Core-Declarations',
	#package : 'ArchDoc-Core',
	#tag : 'Declarations'
}

{ #category : 'declaring' }
ArchDocProject class >> claimedPackageNames [
	"The names of the packages of this image each declared project really claims, sorted, one
	 entry per project and an empty entry for a project that claims nothing. Every package is
	 put to claiming:, so the answer is the rule the inspector tabs are gated on and cannot
	 drift from it."

	| claimed |
	claimed := Dictionary new.
	self projects do: [ :project | claimed at: project put: OrderedCollection new ].
	Smalltalk packageOrganizer packages do: [ :package |
		(self claiming: package name) ifNotNil: [ :project |
			(claimed at: project) add: package name ] ].
	^ claimed collect: [ :names | names asSortedCollection asArray ]
]

{ #category : 'declaring' }
ArchDocProject class >> claiming: aPackageName [
	"The declared project that owns the package of this name, or nil when no project does. The
	 tabs installed on Pharo's own Package class are gated on this one question: a reader opening
	 Kernel must be offered nothing, and a reader opening a documented package must be answered
	 by the project that owns it and by no other."

	^ self projects
		detect: [ :each | aPackageName beginsWith: each packagePrefix ]
		ifNone: [ nil ]
]

{ #category : 'declaring' }
ArchDocProject class >> declarationRoot [
	"The abstract declaration at the head of my hierarchy, found by position rather than by
	 name. projects and claiming: are sent to a subclass as often as to me — a reader inspects
	 a project, not the abstract class — and a subclass's own allSubclasses is empty, so the
	 registry has to be read from the root whichever class is asked."

	^ self withAllSuperclasses detect: [ :each | each superclass = Object ]
]

{ #category : 'inspecting' }
ArchDocProject class >> inspectorDeclaredProjects: aBuilder [
	"Every project this image declares, longest prefix first, with the packages each one claims
	 counted by asking the real rule rather than by restating it: every package of the image is
	 put to claiming:, so a prefix that claims nothing shows a zero and a prefix shadowed by a
	 longer one shows the packages it really keeps. Read once into locals, because a column
	 block runs per drawn row."

	<inspectorPresentationOrder: 1 title: 'Declared projects'>
	| claimed |
	claimed := self claimedPackageNames.
	^ aBuilder newTable
		items: self projects;
		addColumn: (SpStringTableColumn title: 'Project'
				 evaluated: [ :each | each name ]);
		addColumn: (SpStringTableColumn title: 'Prefix'
				 evaluated: [ :each | each packagePrefix ]);
		addColumn: ((SpStringTableColumn title: 'Packages'
				  evaluated: [ :each | (claimed at: each) size printString ])
				 width: 90);
		addColumn: (SpStringTableColumn title: 'Claims'
				 evaluated: [ :each | ', ' join: (claimed at: each) ]);
		yourself
]

{ #category : 'inspecting' }
ArchDocProject class >> inspectorDeclaredProjectsContext: aContext [
	"The table is about the image, not about one project, so it shows on the root of the
	 declaration hierarchy alone. A declaration of its own answers the same rows, which would
	 be a tab repeating the image's answer beside the tabs that project wrote about itself."

	aContext active: self = self declarationRoot
]

{ #category : 'declaring' }
ArchDocProject class >> packagePrefix [
	"The name every package of the declaring project begins with. A project answers this and
	 nothing else to be documented."

	^ self subclassResponsibility
]

{ #category : 'declaring' }
ArchDocProject class >> projects [
	"Every project this image declares as documented. Subclassing is the declaration, so nothing
	 registers and nothing has to be loaded for ArchDoc to find a project.

	 Longest prefix first: a project whose prefix extends another's claims its own packages, and
	 the answer does not depend on the order allSubclasses happens to hold."

	^ self declarationRoot allSubclasses asArray
		sorted: [ :one :other | one packagePrefix size >= other packagePrefix size ]
]
