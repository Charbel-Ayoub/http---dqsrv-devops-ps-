/* ==============================================================
   file    : printscreen.p
   by      : Jurjen Dijkstra
   dd      : 05/16/1999
   purpose : draw a window to the default printer.
   usage   : RUN printscreen.p ({&WINDOW-NAME}:HWND, YES).
   parms   : hWindow (integer)
                HWND of the 'widget' to be drawn
             GetParent (logical)
               -Use YES if HWND is a Progress window widget
                so printscreen.p will draw the border/titlebar.
               -Use NO for all other widgets.

   problems yet to solve:
      - maximized windows are drawn with 4 pixels garbage on each side
        (because GetWindowRect lies)
      - perhaps brush misalignment on 'section boundaries'
      - sloooow when window is large (probably due to memory paging?)
      - light brush (used in scrollbars) doesn't look good

   test-environment:
        Windows 95/98,
        display mode 800x600, color depth 16 bit or 24 bit,
        HP Laserjet 4 (300 dpi)
   ============================================================== */

DEFINE INPUT PARAMETER hWindow   AS INTEGER.  /* HWND                        */
DEFINE INPUT PARAMETER GetParent AS LOGICAL.  /* hWindow=GetParent(hWindow)? */

RUN MakeDocument.

/* API definitions used in this proc have been moved to printscreen.i */
{util\printscreen.i}

PROCEDURE MakeDocument :
/*------------------------------------------------------------------------------
  Purpose:     
	Last change: JD 11/2/2001 11:31:37 PM
------------------------------------------------------------------------------*/

  DEF VAR hDC         AS INTEGER NO-UNDO.
  DEF VAR lpDocInfo   AS MEMPTR NO-UNDO.
  DEF VAR lpDocName   AS MEMPTR NO-UNDO.
  DEF VAR ReturnValue AS INTEGER NO-UNDO.

  RUN CreateDCA ( "WINSPOOL",
                  SESSION:PRINTER-NAME,
                  0,
                  0,
                  OUTPUT hDC) .
  IF hDC=0 THEN DO:
      MESSAGE "Error during CreateDCA in PrintScreen procedure" 
              view-as alert-box.
      RETURN.
  END.


  SET-SIZE  (lpDocName)   = LENGTH("PrintScreen") + 1.
  PUT-STRING(lpDocName,1) = "PrintScreen".

  SET-SIZE  (lpDocInfo)   = 12.
  PUT-LONG  (lpDocInfo,1) = 12.
  PUT-LONG  (lpDocInfo,5) = GET-POINTER-VALUE(lpDocName).
  PUT-LONG  (lpDocInfo,9) = 0.


  RUN StartDocA ( hDC,
                  GET-POINTER-VALUE(lpDocInfo),
                  OUTPUT ReturnValue).
  IF ReturnValue < 1 THEN
     MESSAGE "Error during StartDoc in PrintScreen procedure" 
             view-as alert-box.
  ELSE DO:

     RUN StartPage (hDC, OUTPUT ReturnValue).
     IF ReturnValue < 1 THEN
        MESSAGE "Error during StartPage in PrintScreen procedure" 
                view-as alert-box.
     ELSE DO:
        RUN PrintWindow (hDC, hWindow).
        RUN EndPage     (hDC, OUTPUT ReturnValue).
     END.

     RUN EndDoc   (hDC, OUTPUT ReturnValue).
  END.

  /* cleanup */
  RUN DeleteDC (hDC, OUTPUT ReturnValue).
  SET-SIZE(lpDocInfo) = 0.
  SET-SIZE(lpDocName) = 0.

END PROCEDURE. /* MakeDocument */


PROCEDURE PrintWindow :
/*------------------------------------------------------------------------------
  Notes: a couple of extra parameters would be nice, like:
         input  leftmargin, rightmargin, Ytop
         output Ybottom
------------------------------------------------------------------------------*/
  define input parameter hdcDest as integer.  /* hdc document                    */
  define input parameter hWin    as integer.  /* HWND                            */

  def var hdcWin        as integer no-undo.   /* hdc window                      */
  def var PrintHorzRes  as integer no-undo.   /* printer resolution              */
  def var PrintVertRes  as integer no-undo.
  def var WinHorzRes    as integer no-undo.   /* display resolution              */
  def var WinVertRes    as integer no-undo.
  def var hdcComp       as integer no-undo.   /* hdc memory                      */
  def var hbmpComp      as integer no-undo.   /* bitmap in memory                */
  def var hbmpDest      as integer no-undo.   /* bitmap on paper                 */
  DEF VAR WinWidth      as INTEGER NO-UNDO.   /* dimensions of window            */
  DEF VAR WinHeight     as INTEGER NO-UNDO.
  def var PictureWidth  as integer no-undo.   /* dimensions of picture on paper  */
  def var PictureHeight as integer no-undo.
  def var Scale         as integer no-undo.
  DEF VAR xMargin       as INTEGER NO-UNDO.   /* center picture horizontally     */
  def var numrows       as integer no-undo.   /* split large pics into rows/cols */
  def var numcols       as integer no-undo.
  def var rw            as integer no-undo.
  def var cl            as integer no-undo.
  DEF VAR lpRect        as MEMPTR  NO-UNDO.
  def var ReturnValue   as integer no-undo.
  DEF VAR lpOrigin      as MEMPTR  NO-UNDO.

  IF GetParent THEN 
     RUN GetParent(hWin, OUTPUT hWin).

  /* how large do we want the picture to be? 
     I assume a maximized window should fit the page
     (but of course must keep its aspect ratio)
     A smaller window should be the same scale as a maximized window */
  /* it looks best when Scale is truncated to an integer */

  /* get the window resolution */
  run GetDC (hWin, output hdcWin).
  run GetDeviceCaps(hdcWin,  8 /* = HorzRes */, output WinHorzRes).
  run GetDeviceCaps(hdcWin, 10 /* = VertRes */, output WinVertRes).
  
  /* get the printer resolution */
  run GetDeviceCaps(hdcDest,  8 /* = HorzRes */, output PrintHorzRes).
  run GetDeviceCaps(hdcDest, 10 /* = VertRes */, output PrintVertRes).

  /* determine dimensions of the window */
  /* Also determine the coordinates of the upper-left corner. 
     This is (0,0) for a client window, but will be somewhere around (-4,-20) for
     a window with titlebar  */
  SET-SIZE (lpOrigin)   =  8.
  SET-SIZE (lpRect)     = 16.
  RUN GetWindowRect     (hWin, GET-POINTER-VALUE(lpRect) , OUTPUT ReturnValue).
  WinWidth              = GET-LONG(lpRect, 9) - GET-LONG(lpRect, 1).
  WinHeight             = GET-LONG(lpRect,13) - GET-LONG(lpRect, 5).
  PUT-LONG(lpOrigin, 1) = GET-LONG(lpRect, 1).
  PUT-LONG(lpOrigin, 5) = GET-LONG(lpRect, 5).
  RUN ScreenToClient    (hWin, GET-POINTER-VALUE(lpOrigin), OUTPUT ReturnValue).
  SET-SIZE (lpRect)     = 0.

  Scale         = MINIMUM( TRUNCATE(PrintHorzRes / WinHorzRes,0),
                           TRUNCATE(PrintVertRes / WinVertRes,0)).
  IF Scale<1 THEN Scale=1.
  PictureWidth  = Scale * WinWidth.
  PictureHeight = Scale * WinHeight.
  xMargin       = INTEGER((PrintHorzRes - PictureWidth) / 2).

  /* if you stretch the bitmap from screen to printer directly, you get
     very poor color results (huge black/white pixels instead gray).
     It's smoother to first stretch the picture in a memory DC that is
     compatible with the SVGA screen (keeps true grayscale) and next
     copy that image to the printer. So, we need to create a compatible DC, 
     and create a bitmap for that DC.
     uses much memory though. */
  
  /* the difficult part:
     300 dpi printer has too many pixels, it's impossible to create a CompatibleBitmap
     that large. We have to split the picture into smaller sections and glue them 
     together. Must fit exactly: there must be no gaps or overlap between those sections!
     I guess I am a pixel off, or I am suffering from brush misalignment because I still 
     see thin lines.
     Assume maximal bitmap size as large as monitor (is no accurate assumption) */


  numrows = integer(PictureHeight / WinVertRes).
  if numrows * WinVertRes < PictureHeight then numrows = numrows + 1.
  numcols = integer(PictureWidth / WinHorzRes).
  if numcols * WinHorzRes < PictureWidth then numcols = numcols + 1.
  
  /* how large are the sections now? */
  def var sectionwidth as integer no-undo.
  def var sectionheight as integer no-undo.
  sectionwidth  = integer(WinWidth / numcols).
  sectionheight = integer(WinHeight / numrows).
  
  run CreateCompatibleDC     (hdcWin, output hdcComp).
  run CreateCompatibleBitmap (hdcWin, 
                              SectionWidth  * Scale,
                              SectionHeight * Scale, 
                              output hbmpComp).
  run CreateCompatibleBitmap (hdcDest, 
                              SectionWidth  * Scale,
                              SectionHeight * Scale, 
                              output hbmpDest).
  run SelectObject (hdcComp, hbmpComp, output ReturnValue).
  run SelectObject (hdcDest, hbmpDest, output ReturnValue).

  do rw=1 to numrows :
    do cl=1 to numcols :
       /* do we need to adjust brush alignment now? */
       run StretchBlt (hdcComp,
                       0,
                       0,
                       sectionwidth  * Scale,
                       sectionHeight * Scale,
                       hdcWin,
                       (cl - 1) * sectionwidth  + GET-LONG(lpOrigin,1),
                       (rw - 1) * sectionheight + GET-LONG(lpOrigin,5),
                       sectionwidth,
                       sectionheight,
                       13369376,  /* = SRCCOPY */
                       output ReturnValue).
                       
       run BitBlt     (hdcDest,
                       xMargin + (cl - 1) * Scale * sectionwidth,
                       (rw - 1) * Scale * sectionHeight,
                       sectionwidth  * Scale,
                       sectionHeight * Scale,
                       hdcComp,
                       0,
                       0,
                       13369376,  /* = SRCCOPY */
                       output ReturnValue).

    end. /* do cl= */
  end. /* do rw= */

  /* cleanup */
  run ReleaseDC    (hWin, hdcWin, output ReturnValue).
  run DeleteDC     (hdcComp, output ReturnValue).
  run DeleteObject (hbmpComp, output ReturnValue).
  run DeleteObject (hbmpDest, output ReturnValue).
  SET-SIZE(lpOrigin)=0.
  
END PROCEDURE. /* PrintWindow */



