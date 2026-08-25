/* KppBrand.h -- 7-Zip++ fork identity (K-CORP)

7-Zip++ is a fork of 7-Zip by Igor Pavlov.
The dark mode implementation comes from the Dark7zip project by ozone10,
which is built on the darkmodelib library.
The additional enhancements in this build are by K-CORP.

This header only defines names and credit strings, so unlike 7zVersion.h it is
guarded and safe to include from a precompiled header or a resource script. */

#ifndef ZIP7_INC_KPP_BRAND_H
#define ZIP7_INC_KPP_BRAND_H

#define KPP_NAME            "7-Zip++"
#define KPP_NAME_W          L"7-Zip++"
#define KPP_VER_MAJOR       1
#define KPP_VER_MINOR       1
#define KPP_VERSION         "1.1"
#define KPP_VENDOR          "K-CORP"
#define KPP_COPYRIGHT       "Enhancements Copyright (c) 2026 K-CORP"
#define KPP_BASE_CREDIT     "Based on 7-Zip by Igor Pavlov"
#define KPP_DARK_CREDIT     "Dark mode by ozone10 (Dark7zip / darkmodelib)"
#define KPP_HOMEPAGE        "https://www.7-zip.org/"

/* Dialog captions.
   The resource compiler does not concatenate adjacent string literals inside
   dialog statements (CAPTION, LTEXT, ...) the way a C compiler does, so these
   have to be spelled out as complete literals rather than built from KPP_NAME. */
#define KPP_CAPTION_ABOUT        "About 7-Zip++"
#define KPP_CAPTION_BROWSE       "7-Zip++: Browse"
#define KPP_CAPTION_BROWSE_TEMP  "7-Zip++: Browse Temp Files"
#define KPP_CAPTION_DIAG         "7-Zip++: Diagnostic messages"
#define KPP_ABOUT_FREE_SOFTWARE  "7-Zip++ is free software"
#define KPP_ABOUT_CREDITS_LABEL  "Credits"

/* Explicit AppUserModelID for the taskbar.

   This is deliberately a plain (non-packaged) identity. The sparse MSIX package
   the installer registers for the Windows 11 menu declares 7zFM.exe / 7zG.exe,
   so when those are launched from a context menu Windows would otherwise group
   them under the package and show the package logo - which comes out blank on
   some systems. Setting our own AUMID at start-up decouples the process from
   the package identity, so the taskbar falls back to the window icon instead.

   AUMIDs allow only letters, digits and dots (no '+' or spaces), so the fork's
   "++" is spelled out here. */
#define KPP_AUMID_W  L"KCORP.SevenZipPlusPlus"

#endif
