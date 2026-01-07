/*   File: util\PrnScrn.p 
           Actually this is PrintWindow  but I think you can easily change it to
           printscreen 
*/


PROCEDURE GetForegroundWindow EXTERNAL "USER32.DLL":
    DEFINE RETURN PARAMETER intHandle AS LONG.
END PROCEDURE.

PROCEDURE PrintWindow EXTERNAL "dibapi32.dll":
    define input parameter hWnd as long.
    define input parameter fPrintArea as long.
    define input parameter fPrintOpt as long.
    def input parameter xWscale as long.
    def input parameter yWscale as long.
    def input parameter jono as  char.
    define return parameter oret as long.
END.



DEFINE VARIABLE intHandle AS int NO-UNDO.
def var fprintarea as int no-undo init 1.   /* look for these values from instructions below */
def var fprintopt  as int no-undo init 1. 
def var xWscale    as int no-undo init 0.
def var yWscale    as int no-undo init 0.
def var jono       as char no-undo init "Prtscr".
def var oret       as int no-undo.


RUN GetForegroundWindow(OUTPUT intHandle).
RUN PrintWindow (intHandle,
                 fprintarea,
                 fprintopt,
                 xwscale,
                 ywscale,
                 jono,
                 output oret) no-error.

/* ------------- instructions 

INTRODUCTION:
=============
The following sample code shows how to call the Win32 API function
called GetForegroundWindow.  This function returns the handle of the
window the user is currently working with.  This is called the
foreground window, and the system assigns a slightly higher priority
to the thread that the foreground window is in.

 NB: This code has been tested on Windows NT 4.0 Workstation only.


DEFINE VARIABLE intHandle AS INTEGER NO-UNDO.

PROCEDURE GetForegroundWindow EXTERNAL "USER32.DLL":
    DEFINE RETURN PARAMETER intHandle AS LONG.
END PROCEDURE.

RUN GetForegroundWindow(OUTPUT intHandle).

MESSAGE "Foreground Window Handle is " intHandle VIEW-AS ALERT-BOX.

Progress Software Technical Support Note # 17596
----------
PrintWindowSyntax WORD PrintWindow(hWnd, fPrintArea, fPrintOpt, wXScale,
 wYScale, szJobName) 

This function prints an entire window or its client area on the current
default printer. Banding is used if the printer driver supports it.

 Parameter  Type    Description

 hWnd       HWND    Specifies the window to be printed. 
 fPrintArea WORD    Specifies the area(s) of the window to be printed. See below
                    for a listing of the possible values for this parameter.
 fPrintOpt  WORD    Species the printing options. See below for a listing of the
                    possible values for this parameter.
 wXScale    WORD    Specifies the x-axis scaling factor for the printed window.
                    The x and y scaling factors are only used if the PW_SCALE
                    option below is selected.
 wYScale    WORD    Specifies the y-axis scaling factor.
 szJobName  LPSTR   Specifies the name of the print job.  This string is used in
                    the job name sent to the print spooler, as well as in the
                    print dialog box.

 The fPrintArea parameter must be set to one of the following:
          Value             Meaning
          -----             -------
          PW_WINDOW         Print the entire window.
          PW_CLIENT         Print the client area of the window.

 The fPrintOpt parameter must be set to one of the following:
          Value             Meaning
          -----             -------
          PW_BESTFIT        Fits the printed screen on the page in as large of 
                            a area as possible while still retaining the correct
                            screen aspect ratio.  The wXScale and wYScale 
                            parameters are not used if this option is selected.
                            This is the default value.

          PW_STRETCHTOPAGE  Stretches the printed screen to fill up the entire 
                            printed page.
                            The wXScale and wYScale parameters are not used if 
                            this option is selected.

          PW_SCALE          Scales the printed screen by the integer scaling 
                            factors specified in the wXScale and wYScale
                            parameters.  If the scaling is set too large, the 
                            screen may extend off the printed page and will be 
                            clipped.

Return Value    0 if successful, or one of: 
                ERR_DIBFUNCTION,
                ERR_INVALIDHANDLE, 
                ERR_LOCK, 
                ERR_SETABORTPROC,
                ERR_STARTDOC, 
                ERR_NEWFRAME, 
                ERR_ENDDOC, 
                ERR_GETDC,
                ERR_STRETCHDIBITS.  
                These constants are defined in errors.h.

This is http://www.candleweb.no/~gunnar/candle/include/windows/dibapi.h


/*    PortTool v2.2     dibapi.h          */

/*
 *  dibapi.h
 *
 *  ** Win32 Version **
 *
 *  Copyright (C) 1991-1995 Microsoft Corporation. All rights reserved
 *
 *  Header file for Device-Independent Bitmap (DIB) API.  Provides
 *  function prototypes and constants for the following functions:
 *
 *  BitmapToDIB()        - Creates a DIB from a bitmap
 *  ChangeBitmapFormat() - Changes a bitmap to a specified DIB format
 *  ChangeDIBFormat()    - Changes a DIB's BPP and/or compression format
 *  CopyScreenToBitmap() - Copies entire screen to a standard Bitmap
 *  CopyScreenToDIB()    - Copies entire screen to a DIB
 *  CopyWindowToBitmap() - Copies a window to a standard Bitmap
 *  CopyWindowToDIB()    - Copies a window to a DIB
 *  CreateDIBPalette()   - Creates a palette from a DIB
 *  CreateDIB()          - Creates a new DIB
 *  DestroyDIB()         - Deletes DIB when finished using it
 *  DIBError()           - Displays message box with error message
 *  DIBHeight()          - Gets the DIB height
 *  DIBNumColors()       - Calculates number of colors in the DIB's color table
 *  DIBToBitmap()        - Creates a bitmap from a DIB
 *  DIBWidth()           - Gets the DIB width
 *  FindDIBBits()        - Sets pointer to the DIB bits
 *  GetSystemPalette()   - Gets the current palette
 *  LoadDIB()            - Loads a DIB from a file
 *  PaintBitmap()        - Displays standard bitmap in the specified DC
 *  PaintDIB()           - Displays DIB in the specified DC
 *  PalEntriesOnDevice() - Gets the number of palette entries
 *  PaletteSize()        - Calculates the buffer size required by a palette
 *  PrintDIB()           - Prints the specified DIB
 *  PrintScreen()        - Prints the entire screen
 *  PrintWindow()        - Prints all or part of a window
 *  SaveDIB()            - Saves the specified dib in a file
 *
 * See the file DIBAPI.TXT for more information about these functions.
 *
 */


/* Handle to a DIB */
#define HDIB HANDLE


/* Print Area selection */
#define PW_WINDOW        1
#define PW_CLIENT        2


/* Print Options selection */
#define PW_BESTFIT       1
#define PW_STRETCHTOPAGE 2
#define PW_SCALE         3

/* DIB Macros*/

// WIDTHBYTES performs DWORD-aligning of DIB scanlines.  The "bits"
// parameter is the bit count for the scanline (biWidth * biBitCount),
// and this macro returns the number of DWORD-aligned bytes needed 
// to hold those bits.

#define WIDTHBYTES(bits)    (((bits) + 31) / 32 * 4)

/* Error constants */
enum {
      ERR_MIN = 0,                     // All error #s >= this value
      ERR_NOT_DIB = 0,                 // Tried to load a file, NOT a DIB!
      ERR_MEMORY,                      // Not enough memory!
      ERR_READ,                        // Error reading file!
      ERR_LOCK,                        // Error on a GlobalLock()!
      ERR_OPEN,                        // Error opening a file!
      ERR_CREATEPAL,                   // Error creating palette.
      ERR_GETDC,                       // Couldn't get a DC.
      ERR_CREATEDDB,                   // Error create a DDB.
      ERR_STRETCHBLT,                  // StretchBlt() returned failure.
      ERR_STRETCHDIBITS,               // StretchDIBits() returned failure.
      ERR_SETDIBITSTODEVICE,           // SetDIBitsToDevice() failed.
      ERR_STARTDOC,                    // Error calling StartDoc().
      ERR_NOGDIMODULE,                 // Couldn't find GDI module in memory.
      ERR_SETABORTPROC,                // Error calling SetAbortProc().
      ERR_STARTPAGE,                   // Error calling StartPage().
      ERR_NEWFRAME,                    // Error calling NEWFRAME escape.
      ERR_ENDPAGE,                     // Error calling EndPage().
      ERR_ENDDOC,                      // Error calling EndDoc().
      ERR_SETDIBITS,                   // Error calling SetDIBits().
      ERR_FILENOTFOUND,                // Error opening file in GetDib()
      ERR_INVALIDHANDLE,               // Invalid Handle
      ERR_DIBFUNCTION,                 // Error on call to DIB function
      ERR_MAX                          // All error #s < this value
     };



/* Function prototypes */

HDIB BitmapToDIB (HBITMAP hBitmap, HPALETTE hPal);
HDIB ChangeBitmapFormat (HBITMAP	hBitmap,
                         WORD     wBitCount,
                         DWORD    dwCompression,
                         HPALETTE hPal);
HDIB ChangeDIBFormat (HDIB hDIB, WORD wBitCount,
                      DWORD dwCompression);
HBITMAP CopyScreenToBitmap (LPRECT);
HDIB CopyScreenToDIB (LPRECT);
HBITMAP CopyWindowToBitmap (HWND, WORD);
HDIB CopyWindowToDIB (HWND, WORD);
HPALETTE CreateDIBPalette (HDIB);
HDIB CreateDIB(DWORD, DWORD, WORD);
WORD DestroyDIB (HDIB);
void DIBError (int ErrNo);
DWORD DIBHeight (LPSTR lpDIB);
WORD DIBNumColors (LPSTR lpDIB);
HBITMAP DIBToBitmap (HDIB hDIB, HPALETTE hPal);
DWORD DIBWidth (LPSTR lpDIB);
LPSTR FindDIBBits (LPSTR lpDIB);
HPALETTE GetSystemPalette (void);
HDIB LoadDIB (LPSTR);
BOOL PaintBitmap (HDC, LPRECT, HBITMAP, LPRECT, HPALETTE);
BOOL PaintDIB (HDC, LPRECT, HDIB, LPRECT, HPALETTE);
int PalEntriesOnDevice (HDC hDC);
WORD PaletteSize (LPSTR lpDIB);
WORD PrintDIB (HDIB, WORD, WORD, WORD, LPSTR);
WORD PrintScreen (LPRECT, WORD, WORD, WORD, LPSTR);
WORD PrintWindow (HWND, WORD, WORD, WORD, WORD, LPSTR);
WORD SaveDIB (HDIB, LPSTR);

----------------------------------------------- */
