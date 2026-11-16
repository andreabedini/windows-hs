/* d3d10_1.h refuses to be included after d3d10.h, and includes it
   itself. */
#ifndef WINDOWS_HS_D3D10
#define WINDOWS_HS_D3D10
#include <d3d10_1.h>
#endif
#include_next <d3d10.h>
