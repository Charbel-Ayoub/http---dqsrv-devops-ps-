
/*  File: winapi\DisplayCaps.p
 Purpose: How many colors can be displayed on screen?
*/
{winapi\windows.i}
&GLOBAL-DEFINE BITSPIXEL 12
 
DEFINE VARIABLE ncolors AS INTEGER NO-UNDO.
DEFINE VARIABLE txt AS CHAR NO-UNDO.
RUN GetDisplayCaps( INPUT {&BITSPIXEL}, OUTPUT ncolors). 
 
  CASE ncolors :
     WHEN  1 THEN txt = "16 colors".
     WHEN  8 THEN txt = "256 colors".
     WHEN 16 THEN txt = "High Color (16 bits per pixel)".
     WHEN 24 THEN txt = "True Color (24 bits per pixel)".
     WHEN 32 THEN txt = "True Color (32 bits per pixel)".
     OTHERWISE    txt = "an unusual color depth!".
  END CASE.
 
MESSAGE "your display is configured for " txt
          VIEW-AS ALERT-BOX.
 
PROCEDURE GetDisplayCaps :
  /* Wrapper for GetDeviceCaps when Device=display   */
  DEFINE INPUT PARAMETER  cap-index  AS INTEGER NO-UNDO.
  DEFINE OUTPUT PARAMETER capability AS INTEGER NO-UNDO.
 
  DEFINE VARIABLE hdc AS INTEGER NO-UNDO.
  DEFINE VARIABLE OK  AS INTEGER NO-UNDO.
  RUN GetDC IN hpApi(INPUT DEFAULT-WINDOW:HWND, OUTPUT hdc).
  RUN GetDeviceCaps IN hpApi(INPUT hdc,INPUT cap-index, OUTPUT capability). 
  RUN ReleaseDC IN hpApi(INPUT DEFAULT-WINDOW:HWND, INPUT hdc, OUTPUT OK).
END PROCEDURE.
  

 
