-- | Sizes, alignments and field offsets on x64, computed from metadata the
-- way MSVC lays out C structs.
module Windows.Bindgen.Layout
  ( Layout (..)
  , typeLayout
  , defLayout
  , structFields
  ) where

import Control.Monad (foldM)
import Data.Text qualified as T
import WinMD
import Windows.Bindgen.Model

data Layout = Layout
  { layoutSize :: !Int
  , layoutAlign :: !Int
  }
  deriving stock (Eq, Show)

pointer :: Layout
pointer = Layout 8 8

-- | The layout of a value of a type.
typeLayout :: Type -> Either String Layout
typeLayout = \case
  TBool -> Right (Layout 1 1)
  TInt8 -> Right (Layout 1 1)
  TUInt8 -> Right (Layout 1 1)
  TChar -> Right (Layout 2 2)
  TInt16 -> Right (Layout 2 2)
  TUInt16 -> Right (Layout 2 2)
  TInt32 -> Right (Layout 4 4)
  TUInt32 -> Right (Layout 4 4)
  TFloat32 -> Right (Layout 4 4)
  TInt64 -> Right (Layout 8 8)
  TUInt64 -> Right (Layout 8 8)
  TFloat64 -> Right (Layout 8 8)
  TIntPtr -> Right pointer
  TUIntPtr -> Right pointer
  TPtr _ -> Right pointer
  TFnPtr _ -> Right pointer
  -- Interfaces are referenced through pointers, and delegates are function
  -- pointers.
  TClass _ -> Right pointer
  TModified _ _ t -> typeLayout t
  TArray t shape -> do
    Layout size align <- typeLayout t
    let n = product (arraySizes shape)
    Right (Layout (size * n) align)
  TValueType r ->
    resolveTarget r >>= \case
      TargetGuid -> Right (Layout 16 4)
      TargetDef d -> defLayout d
  t -> Left ("no layout for " ++ T.unpack (renderType t))

-- | The layout of a value type definition.
defLayout :: TypeDef -> Either String Layout
defLayout d = case classify d of
  KEnum -> single
  KNativeTypedef -> single
  KStruct -> fst <$> aggregate d
  KUnion -> fst <$> aggregate d
  k -> Left ("no layout for " ++ show k ++ " " ++ T.unpack (typeDefFullName d))
  where
    single = case instanceFields d of
      [f] -> typeLayout (fieldType f)
      fs -> Left (T.unpack (typeDefFullName d) ++ " has " ++ show (length fs) ++ " instance fields, expected 1")

-- | The fields of a struct or union with their offsets and layouts.
structFields :: TypeDef -> Either String [(Field, Int, Layout)]
structFields d = snd <$> aggregate d

aggregate :: TypeDef -> Either String (Layout, [(Field, Int, Layout)])
aggregate d = do
  fields <- mapM (\f -> (,) f <$> typeLayout (fieldType f)) (instanceFields d)
  let explicit = classify d == KUnion
      packing = packingOf d
      classSize = maybe 0 (fromIntegral . snd) (typeDefClassLayout d)
      -- A packing of 0 means the default, which never lowers an alignment.
      cap a = if packing == 0 then a else min a packing
      -- Packing lowers the alignment of each field to at most packing, but
      -- not below its required alignment (see requiredAlign), as MSVC does.
      fieldAlign f l = max (requiredAlign (fieldType f)) (cap (layoutAlign l))
  placed <-
    if explicit
      then pure [(f, maybe 0 fromIntegral (fieldOffset f), l) | (f, l) <- fields]
      else reverse . snd <$> foldM (place fieldAlign) (0, []) fields
  let align = maximum (declaredAlign d : 1 : [fieldAlign f l | (f, _, l) <- placed])
      end = maximum (0 : [off + layoutSize l | (_, off, l) <- placed])
      size = max classSize (roundUp align (max end (if null placed then 1 else 0)))
  pure (Layout size align, placed)
  where
    place fieldAlign (off, acc) (f, l) =
      let start = roundUp (fieldAlign f l) off
       in Right (start + layoutSize l, (f, start, l) : acc)

-- | The packing a struct or union is laid out with, 0 for the default. A
-- nested type (an anonymous union or struct in C) without its own takes
-- its enclosing type's, as @#pragma pack@ applies to it in C too:
-- win32metadata gives MINIDUMP_CALLBACK_OUTPUT a packing of 4 but not the
-- union in it, which holds a HANDLE.
packingOf :: TypeDef -> Int
packingOf d = case typeDefClassLayout d of
  Just (p, _) | p /= 0 -> fromIntegral p
  _ -> maybe 0 packingOf (typeDefEnclosingType d)

-- | The alignment a value of a type keeps whatever the packing of the struct
-- it is in: the largest 'declaredAlign' among the types it is made of.
-- MSVC never packs a field below the alignment its type is declared with
-- (@__declspec(align(n))@), and a struct containing such a field is
-- declared with that alignment in turn, packed or not: MINIDUMP_THREAD_CALLBACK
-- is packed to 4 but contains a CONTEXT, so it is aligned to 16.
requiredAlign :: Type -> Int
requiredAlign = \case
  TModified _ _ t -> requiredAlign t
  TArray t _ -> requiredAlign t
  TValueType r | Right (TargetDef d) <- resolveTarget r -> defRequiredAlign d
  _ -> 1
  where
    defRequiredAlign d =
      maximum (declaredAlign d : 1 : map (requiredAlign . fieldType) (instanceFields d))

-- | The alignment a type is declared with in C, @DECLSPEC_ALIGN(n)@,
-- when it is more than its fields need. win32metadata does not record it,
-- so the x64 cases from winnt.h, windns.h and winhvplatformdefs.h are
-- listed here.
-- Types containing these inherit their alignment, as CONTEXT does from
-- M128A. Current windows-rs gets the same information from its own
-- metadata, scraped from the headers (microsoft/windows-rs#3761).
declaredAlign :: TypeDef -> Int
declaredAlign d = case (typeDefNamespace d, typeDefName d) of
  ("Windows.Win32.System.Diagnostics.Debug", "M128A") -> 16
  ("Windows.Win32.System.Diagnostics.Debug", "XSAVE_FORMAT") -> 16
  ("Windows.Win32.System.Diagnostics.Debug", "XSAVE_AREA") -> 16
  ("Windows.Win32.System.Diagnostics.Debug", "CONTEXT") -> 16
  ("Windows.Win32.System.Diagnostics.Debug", "ARM64_NT_CONTEXT") -> 16
  ("Windows.Win32.NetworkManagement.Dns", "DNS_QUERY_CANCEL") -> 8
  ("Windows.Win32.NetworkManagement.Dns", "DNS_QUERY_RAW_CANCEL") -> 8
  ("Windows.Win32.System.Memory", "MEMORY_BASIC_INFORMATION64") -> 16
  ("Windows.Win32.System.Kernel", "SLIST_ENTRY") -> 16
  ("Windows.Win32.System.Kernel", "SLIST_HEADER") -> 16
  ("Windows.Win32.System.Hypervisor", "WHV_UINT128") -> 16
  ("Windows.Win32.System.Hypervisor", "WHV_X64_VMX_NESTED_STATE") -> 4096
  ("Windows.Win32.System.Hypervisor", "WHV_X64_SVM_NESTED_STATE") -> 4096
  _ -> 1

roundUp :: Int -> Int -> Int
roundUp a n = ((n + a - 1) `div` a) * a
