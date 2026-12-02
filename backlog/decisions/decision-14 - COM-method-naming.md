---
id: decision-14
title: COM method naming
date: '2026-12-02T05:16:14Z'
status: accepted
---
## Context

<!-- SECTION:CONTEXT:BEGIN -->
Decided 2026-11-10. Scope: windows-bindgen (`methodPrefix` and `interfaceMethods` in `Emit`).

COM methods become top-level Haskell functions in the generated module, alongside Win32 functions. Many interfaces declare methods with the same name (`GetDesc`, `SetTitle`, `Show`), and a few interfaces overload a name within themselves (such as `ID2D1SvgElement::SetAttributeValue`). Names must not clash with each other, with Win32 functions, or with the qualified imports of generated code.
<!-- SECTION:CONTEXT:END -->

## Decision

<!-- SECTION:DECISION:BEGIN -->
A method is named `<valueName of the interface>_<method name as in the C docs>`: `iFileDialog_SetTitle`, `iModalWindow_Show`, `id3D12DescriptorHeap_GetDesc` (`valueName` lowercases a leading acronym).

The function belongs to the interface that declares the method and takes any interface deriving from it (`Core.Inherits IFileDialog this => this -> ...`), so derived interfaces reuse their bases' functions and do not get copies. A repeated method name within one interface is numbered from its second occurrence (`SetAttributeValue2`). Method names are deduplicated together with function names.

Chosen by the maintainer ("iFileDialog_SetTitle") on 2026-11-10.
<!-- SECTION:DECISION:END -->

## Consequences

<!-- SECTION:CONSEQUENCES:BEGIN -->
- Users can find a method from the C docs by name.
- Calling a base method on a derived interface uses the base's name (`iFileDialog_SetTitle` on an `IFileOpenDialog`).
- Revisit if pre-generated packages split interfaces into separate modules.

Revisions:
- 2026-11-10: created with commit 2a89dd1, "feat: generate COM interfaces with callable methods".
- 2026-12-02: moved from Hindsight to this repository.
<!-- SECTION:CONSEQUENCES:END -->

## Alternatives

<!-- SECTION:ALTERNATIVES:BEGIN -->
- A type class per interface with the methods as class members: rejected; heavier generated code and confusing errors, and inheritance is already expressed by `Inherits`.
- Bare method names in per-interface modules: rejected because generation is one module per run.
- camelCase without the underscore (`iFileDialogSetTitle`): rejected as harder to read and to map back to the docs.
<!-- SECTION:ALTERNATIVES:END -->

