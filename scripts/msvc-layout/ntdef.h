/* Replaces the SDK's ntdef.h in the layout checks against the MSVC
   headers (see prelude.h). ntdef.h is a kernel-mode header: it defines
   LIST_ENTRY, LARGE_INTEGER and other types that winnt.h also defines, so
   it cannot be included after windows.h. */
