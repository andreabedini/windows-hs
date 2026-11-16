/* Included first in each file of layout checks (cLayoutChecks) when
   check-win32-namespaces.sh compiles it against the Windows SDK headers
   with clang. Those files include windows.h and then, in alphabetical
   order, the header each type's documentation names.

   This file holds what has to come before windows.h. Headers that need
   another header or a macro first get it from a wrapper of the same name
   in this directory, which includes the SDK's header with #include_next. */

/* sspi.h and wsman.h refuse to compile without these. */
#define SECURITY_WIN32
#define WSMAN_API_VERSION_1_1

/* win32metadata includes the fields wincrypt.h declares only with this. */
#define CERT_CHAIN_PARA_HAS_EXTRA_FIELDS

/* windows.h includes winsock.h, which conflicts with ws2def.h and the
   rest of Winsock 2, unless winsock2.h comes first. */
#include <winsock2.h>
#include <ws2tcpip.h>
