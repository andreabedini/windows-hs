/* GDI+ headers are C++ only and need gdiplus.h first. Their types are in
   namespace Gdiplus, and the checks name them unqualified. */
#include <gdiplus.h>
#include_next <gdiplusheaders.h>
using namespace Gdiplus;
