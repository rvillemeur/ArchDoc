# ArchDoc

ArchDoc documents the architecture of a Pharo project from the project's own code, so that the
documentation cannot drift away from what the code does.

A project declares its relations where the code already is: a pragma on the accessor that reads the
instance variable, or — for a class that deliberately exposes no accessor — a class-side table. The
declarations cost the declaring package no dependency, because a pragma is a literal.

From those declarations ArchDoc generates:

- a class diagram of a package, with the declared holdings drawn as edges and the undeclared static
  references drawn as inferred uses;
- an object graph of a live instance, read through slot reflection;
- a checker, whose findings are the material of an architecture test: declarations that resolve to
  nothing, opposites that are missing or not reciprocal, sample instances whose actual holdings
  contradict their declarations, and forbidden dependencies between packages.

## Packages

| Package | Holds |
|---|---|
| `ArchDoc-Core` | The model: relations, edges, graphs, the object graph and the checker. The project declaration, and the gates and the *Where to start* tab on Pharo's `Package`. No graphics library. |
| `ArchDoc-Roassal` | The renderers of the class diagram, the component diagram and the object graph, and the three drawn tabs on Pharo's `Package`. |
| `ArchDoc-Examples` | One `<sampleInstance>` example per class of the library. |
| `ArchDoc-Tests` | The suite. |

## Declaring a project

A project is documented by subclassing `ArchDocProject` and answering the prefix its package names
share. That is the whole declaration: ArchDoc finds it through `allSubclasses`, so nothing has to be
registered and nothing has to be loaded first.

```smalltalk
ArchDocProject << #MyProjectDocumentation
	package: 'MyProject-Documentation'
```

```smalltalk
MyProjectDocumentation class >> packagePrefix

	^ 'MyProject'
```

With that in the image, every package whose name begins with `MyProject` offers four tabs in the
inspector:

| Order | Tab | Reads |
|---|---|---|
| 80 | *Neighbours* | the project drawn whole, this package filled apart from the rest, a forbidden edge in red |
| 85 | *Components* | the parts the component map claiming this package declares |
| 90 | *Architecture* | the declarations of this package, class by class |
| 95 | *Where to start* | those classes in reading order, the manifest's entry points at the head |

The tabs are ArchDoc's own extension methods on Pharo's `Package` — three in `ArchDoc-Roassal`,
*Where to start* in `ArchDoc-Core`. A documented project must not define them itself: a method on
`Package` exists once in an image, so a second project defining one would collide with it rather
than add one, and the gate of whichever package loaded last would answer for both projects.

Two packages are documented in one image by declaring two projects. `ArchDocProject class >>
projects` sorts the longest prefix first, so a project whose prefix extends another's claims its own
packages. Inspect `ArchDocProject` and read its *Declared projects* tab to see which declarations an
image holds and the packages each one really claims.

A package no declared project claims is offered nothing at all, which is why opening `Kernel` shows
no ArchDoc tab.

## Loading

```smalltalk
Metacello new
	baseline: 'ArchDoc';
	repository: 'github://rvillemeur/ArchDoc:main/src';
	load
```

`load` alone loads the `default` group: the model and the Roassal renderers. The other groups are
loaded by name.

```smalltalk
"the model alone, with no graphics library"
Metacello new
	baseline: 'ArchDoc';
	repository: 'github://rvillemeur/ArchDoc:main/src';
	load: 'core'.

"the examples and the suite as well"
Metacello new
	baseline: 'ArchDoc';
	repository: 'github://rvillemeur/ArchDoc:main/src';
	load: #( 'default' 'examples' 'tests' )
```

| Group | Loads |
|---|---|
| `core` | `ArchDoc-Core` alone. No graphics library is fetched. |
| `default` | `ArchDoc-Core` and `ArchDoc-Roassal`, which pulls Roassal. |
| `examples` | `ArchDoc-Examples`. |
| `tests` | `ArchDoc-Tests`. |

Roassal is pinned by this baseline alone, at `github://pharo-graphics/Roassal:master`. A project
that loads ArchDoc must not pin Roassal a second time in the same load: two pins of one project
build a Metacello conflict.

### From a local checkout

```smalltalk
Metacello new
	baseline: 'ArchDoc';
	repository: 'gitlocal:///path/to/ArchDoc/src';
	onConflictUseIncoming;
	load
```

### From another project's baseline

```smalltalk
spec
	baseline: 'ArchDoc'
	with: [ spec repository: 'github://rvillemeur/ArchDoc:main/src'; loads: #( 'default' ) ]
```
