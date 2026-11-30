"
I hold the one-click examples of a project declaration.

Each of my class-side methods rebuilds its subject and asserts nothing, so a reader runs it from the browser and inspects what comes back. My subject is `ArchDocProject` and its subclasses: the declaration that says a project is documented by ArchDoc, which is not the same thing as `ArchDocProjectModel`, the package graph of one project.
"
Class {
	#name : 'ArchDocProjectExamples',
	#superclass : 'Object',
	#category : 'ArchDoc-Examples-Examples',
	#package : 'ArchDoc-Examples',
	#tag : 'Examples'
}

{ #category : 'examples' }
ArchDocProjectExamples class >> declaredProjectOfTheCorePackage [
	"One click: the project that claims ArchDoc-Core, found the way the inspector tabs find it.
	 Open the Declared projects tab to read every declaration this image holds, its prefix, and
	 the packages it really claims."

	<sampleInstance>
	^ ArchDocProject claiming: 'ArchDoc-Core'
]
