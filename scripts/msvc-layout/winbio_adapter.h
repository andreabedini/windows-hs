/* winbio_adapter.h needs winbio.h first, and ARGUMENT_PRESENT from the
   kernel-mode ntdef.h (see ntdef.h here). */
#include <winbio.h>
#ifndef ARGUMENT_PRESENT
#define ARGUMENT_PRESENT(p) ((CHAR *)((ULONG_PTR)(p)) != (CHAR *)NULL)
#endif
#include_next <winbio_adapter.h>
