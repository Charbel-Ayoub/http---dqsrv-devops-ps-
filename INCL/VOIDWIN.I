/*
    File: incl\VoidWin.i
 Purpose: Create Void Window
*/
&SCOPED-DEFINE WINDOW-NAME    VOID-WIN

CREATE WIDGET-POOL.

DEFINE VARIABLE VOID-WIN AS WIDGET-HANDLE NO-UNDO.

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME VOID-FRAME
  WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 70 BY 16
         FONT 8.

/* *************************  Create Window  ************************** */

IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW VOID-WIN ASSIGN
         HIDDEN           = YES
         TITLE            = ""
         COLUMN           = 8.43
         ROW              = 1.96
         HEIGHT           = 16.25
         WIDTH            = 74.72
         MAX-HEIGHT       = 16.79
         MAX-WIDTH        = 81.57
         VIRTUAL-HEIGHT   = 16.79
         VIRTUAL-WIDTH    = 81.57
         RESIZE           = yes
         SCROLL-BARS      = yes
         STATUS-AREA      = no
         BGCOLOR          = ?
         FGCOLOR          = ?
         MESSAGE-AREA     = no
         THREE-D          = yes
         SENSITIVE        = yes.
ELSE {&WINDOW-NAME} = VOID-WIN.

ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

ON CLOSE OF THIS-PROCEDURE 
DO:
  IF SESSION:DISPLAY-TYPE = "GUI":U THEN DELETE WIDGET VOID-WIN.
  IF THIS-PROCEDURE:PERSISTENT      THEN DELETE PROCEDURE THIS-PROCEDURE.
END.

ON WINDOW-CLOSE OF {&WINDOW-NAME} DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

ON ENDKEY, END-ERROR OF {&WINDOW-NAME} ANYWHERE DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.
/*
PAUSE 0 BEFORE-HIDE.
VIEW VOID-WIN.
*/

/* EOF incl\VoidWin.i */   