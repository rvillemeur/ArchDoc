"
I am the project declaration the suite tests against: ArchDoc documenting itself.

My prefix is 'ArchDoc', so the tabs installed on Pharo's own Package class are offered for ArchDoc's own packages while this test package is loaded. That is deliberate — the library is then an example of itself — and it is also what lets `ArchDocProjectTest` assert against a package that really exists rather than against an invented name.
"
Class {
	#name : 'ArchDocDeclaredProject',
	#superclass : 'ArchDocProject',
	#category : 'ArchDoc-Tests',
	#package : 'ArchDoc-Tests'
}

{ #category : 'declaring' }
ArchDocDeclaredProject class >> packagePrefix [
	"ArchDoc's own packages. The library documents itself while the suite is loaded."

	^ 'ArchDoc'
]
