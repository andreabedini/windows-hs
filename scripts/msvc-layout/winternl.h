/* winternl.h redefines STRING and UNICODE_STRING, which SubAuth.h already
   defined; it is then left out, and its own types are unchecked. */
#ifndef _NTSUBAUTH_
#include_next <winternl.h>
#endif
