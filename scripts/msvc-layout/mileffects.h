/* dwmapi.h defines MilMatrix3x2D too, without the MILTYPES_DEFINED guard
   that mileffects.h checks, so mileffects.h's is renamed after dwmapi.h.
   The two have the same fields. */
#ifdef _DWMAPI_H_
#define MilMatrix3x2D WINDOWS_HS_MILEFFECTS_MilMatrix3x2D
#endif
#include_next <mileffects.h>
#undef MilMatrix3x2D
