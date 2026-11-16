/* winddi.h (display drivers) declares HSEMAPHORE as a handle, strmif.h
   (DirectShow) as a DWORD_PTR. Both are 8 bytes, so winddi.h's is renamed
   when strmif.h came first. */
#ifdef __strmif_h__
#define HSEMAPHORE WINDOWS_HS_WINDDI_HSEMAPHORE
#endif
#include_next <winddi.h>
#undef HSEMAPHORE
