Class {
	#name : 'ArchDocProjectTest',
	#superclass : 'TestCase',
	#category : 'ArchDoc-Tests',
	#package : 'ArchDoc-Tests'
}

{ #category : 'running' }
ArchDocProjectTest >> declaredProjectsTabIsActiveOn: aDeclaration [
	"Ask the context method the inspector asks, rather than restating what it decides. A context
	 starts active, so a method that refuses the tab has to say so."

	| context |
	context := StInspectionContext new
		           inspectedObject: aDeclaration;
		           methodSelector: #inspectorDeclaredProjects:;
		           beActive;
		           yourself.
	aDeclaration inspectorDeclaredProjectsContext: context.
	^ context isActive
]

{ #category : 'tests' }
ArchDocProjectTest >> testADocumentedPackageAnswersACheckerOfItself [
	"The reading of one package, reached from the package itself. An example of a project that
	 documents itself must be able to answer a checker without naming a class of this library,
	 or its examples package would stop loading in an image where this library is absent.
	 A package no declared project claims answers no checker, by the same rule as the tabs."

	| core kernel |
	core := Smalltalk packageOrganizer packageNamed: 'ArchDoc-Core'.
	kernel := Smalltalk packageOrganizer packageNamed: 'Kernel'.
	self assert: core archDocChecker packageName equals: 'ArchDoc-Core'.
	self assert: kernel archDocChecker isNil
]

{ #category : 'tests' }
ArchDocProjectTest >> testADocumentedPackageAnswersAModelOfItself [
	"The declarations of one package, reached from the package itself, for the same reason as the
	 checker: an example of a project that documents itself must reach the relations of its own
	 package without naming a class of this library, or its examples package would stop loading
	 in an image where this library is absent.

	 ArchDoc-Core declares no relation of its own — this library is read by its fixtures, not by
	 pragmas on itself — so the model that holds something is the one of ArchDoc-Examples. A
	 package no declared project claims answers no model, by the same rule as the tabs."

	| core examples kernel |
	core := Smalltalk packageOrganizer packageNamed: 'ArchDoc-Core'.
	examples := Smalltalk packageOrganizer packageNamed: 'ArchDoc-Examples'.
	kernel := Smalltalk packageOrganizer packageNamed: 'Kernel'.
	self assert: core archDocModel packageName equals: 'ArchDoc-Core'.
	self deny: examples archDocModel relations isEmpty.
	self assert: kernel archDocModel isNil
]

{ #category : 'tests' }
ArchDocProjectTest >> testADocumentedPackageAnswersTheProjectThatClaimsIt [
	"The two questions every tab installed on Pharo's own Package class is gated by. A package
	 of a declared project is entitled to an answer and reads its own project's graph; a package
	 of no declared project is entitled to none, because a picture of code nobody declared would
	 be a claim to speak for another project's layering."

	| core kernel |
	core := Smalltalk packageOrganizer packageNamed: 'ArchDoc-Core'.
	kernel := Smalltalk packageOrganizer packageNamed: 'Kernel'.
	self assert: core isDocumentedByThisProject.
	self deny: kernel isDocumentedByThisProject.
	self assert: core archDocProject title equals: 'ArchDoc'.
	self assert: kernel archDocProject isNil
]

{ #category : 'tests' }
ArchDocProjectTest >> testAProjectClaimsThePackagesWithItsPrefix [
	"A declared project answers for the packages whose name begins with its prefix, and for no
	 other. The tabs installed on Pharo's own Package class are gated by this one question, so a
	 project that claimed a package it does not own would draw a picture of code nobody declared."

	self
		assert: (ArchDocProject claiming: 'ArchDoc-Core')
		equals: ArchDocDeclaredProject.
	self
		assert: (ArchDocProject claiming: 'ArchDoc-Roassal')
		equals: ArchDocDeclaredProject.
	self assert: (ArchDocProject claiming: 'Kernel') isNil
]

{ #category : 'tests' }
ArchDocProjectTest >> testTheAbstractDeclarationIsNoProject [
	"ArchDocProject declares nothing itself: it is read through allSubclasses, so it is never
	 among the projects, and asking it for a prefix is the subclass's responsibility rather than
	 a prefix that would claim every package in the image."

	self deny: (ArchDocProject projects includes: ArchDocProject).
	self should: [ ArchDocProject packagePrefix ] raise: Error
]

{ #category : 'tests' }
ArchDocProjectTest >> testTheDeclaredProjectsTableCountsThePackagesEachProjectClaims [
	"The table is a reader's only sight of the registry, so it must show the real claim and not
	 the prefix alone. Built on the example, which answers a subclass: the tab is inherited, so
	 a reader who inspects one project sees every declaration. Built the way the inspector
	 builds it, and the cells are read per row, because a column block runs only when a row is
	 drawn."

	| context presenter rows ours |
	context := StInspectionContext new
		           inspectedObject:
		           ArchDocProjectExamples declaredProjectOfTheCorePackage;
		           methodSelector: #inspectorDeclaredProjects:;
		           yourself.
	presenter := context basicNewInspectionPresenter:
		             (SpPresenterBuilder newApplication: SpApplication new).
	rows := presenter items collect: [ :item |
		        presenter columns collect: [ :column |
			        column evaluation value: item ] ].
	ours := rows detect: [ :row | row first = 'ArchDocDeclaredProject' ].
	self assert: ours second equals: 'ArchDoc'.
	self assert: ours third asNumber >= 2.
	self assert: (ours fourth includesSubstring: 'ArchDoc-Core')
]

{ #category : 'tests' }
ArchDocProjectTest >> testTheDeclaredProjectsTableShowsOnTheAbstractDeclarationAlone [
	"The table lists every project of the image, so it says the same thing on every declaration
	 that inherits it. It belongs on the root, where a reader asks what the image declares; on a
	 project's own declaration it is a tab that repeats what the tab beside it already said, and
	 it crowds out the view that project wrote about itself."

	self assert: (self declaredProjectsTabIsActiveOn: ArchDocProject).
	self deny: (self declaredProjectsTabIsActiveOn: ArchDocDeclaredProject)
]

{ #category : 'tests' }
ArchDocProjectTest >> testTheLongestPrefixClaimsThePackage [
	"Two projects can declare prefixes where one extends the other — a project and a project
	 built on one of its packages. The longer prefix owns the package, and the answer does not
	 depend on the order allSubclasses happens to hold, which is why projects sorts."

	| narrower |
	narrower := (ArchDocProject << #ArchDocNarrowerProjectUnderTest
		             package: 'ArchDoc-Tests') install.
	[
	narrower class
		compile: 'packagePrefix ^ ''ArchDoc-Roassal'''
		classified: 'declaring'.
	self
		assert: (ArchDocProject claiming: 'ArchDoc-Roassal')
		equals: narrower.
	self
		assert: (ArchDocProject claiming: 'ArchDoc-Core')
		equals: ArchDocDeclaredProject ] ensure: [ narrower removeFromSystem ]
]

{ #category : 'tests' }
ArchDocProjectTest >> testTheTabsOnPharoPackageBelongToArchDocAndNotToADocumentedProject [
	"A method on Pharo's own Package class exists once in an image. While a documented project
	 defined these tabs itself, a second documented project loaded beside it would not duplicate
	 them, it would collide with them — the last package loaded would win, and its gate would
	 answer for the other project's packages. So the tabs belong to ArchDoc, the Roassal ones in
	 the Roassal package, and a project declares a prefix and nothing else."

	| expected |
	expected := Dictionary newFrom: {
			            (#inspectionWhereToStart: -> 'ArchDoc-Core').
			            (#inspectionWhereToStartContext: -> 'ArchDoc-Core').
			            (#isDocumentedByThisProject -> 'ArchDoc-Core').
			            (#archDocProject -> 'ArchDoc-Core').
			            (#archDocComponentMap -> 'ArchDoc-Core').
			            (#inspectionNeighbours: -> 'ArchDoc-Roassal').
			            (#inspectionNeighboursContext: -> 'ArchDoc-Roassal').
			            (#inspectionComponents: -> 'ArchDoc-Roassal').
			            (#inspectionComponentsContext: -> 'ArchDoc-Roassal').
			            (#inspectionArchitecture: -> 'ArchDoc-Roassal').
			            (#inspectionArchitectureContext: -> 'ArchDoc-Roassal') }.
	expected keysAndValuesDo: [ :selector :packageName |
		self
			assert: (Package >> selector) package name
			equals: packageName ]
]
