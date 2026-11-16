/* Replaces the SDK's ntlsa.h in the layout checks. NTSecAPI.h and parts
   of ntsecpkg.h are cut from ntlsa.h (see its end_ntsecapi and
   end_ntsecpkg markers) and redefine its types, so it cannot be included
   with them. The types the checks name are all declared by those two. */
