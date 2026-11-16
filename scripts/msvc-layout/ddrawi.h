/* ddrawi.h includes dvp.h, which defines IUnknown as void when _NO_COM is
   defined, as ddrawint.h does. That breaks every COM header after it. */
#include_next <ddrawi.h>
#undef IUnknown
