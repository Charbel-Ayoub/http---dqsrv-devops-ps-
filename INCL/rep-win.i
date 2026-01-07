/*
    File: incl\Rep-Win.i
 Purpose: Creating Report Window and Frame
*/
&SCOPED-DEFINE WINDOW-NAME    REPORT-WIN

CREATE WIDGET-POOL.

DEFINE VAR REPORT-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE VARIABLE RC_Desc AS CHARACTER FORMAT "X(256)":U 
     LABEL "Report" 
     VIEW-AS FILL-IN 
     SIZE 50 BY 1
     BGCOLOR 9 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE RC_RepFile AS CHARACTER FORMAT "X(256)":U 
     LABEL "O/File" 
     VIEW-AS FILL-IN 
     SIZE 50 BY 1
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE RC_RepName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Reference" 
     VIEW-AS FILL-IN 
     SIZE 25 BY 1
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE RI_Length AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "#Lines" 
     VIEW-AS FILL-IN 
     SIZE 7.6 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE RI_Width AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "Width" 
     VIEW-AS FILL-IN 
     SIZE 7.6 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 79.6 BY 2.71.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME REPORT-FRAME
     RC_Desc AT ROW 1.24 COL 12 COLON-ALIGNED
     RC_RepFile AT ROW 2.29 COL 12 COLON-ALIGNED
     RI_Length AT ROW 2.29 COL 72.4 COLON-ALIGNED
     RC_RepName AT ROW 3.43 COL 12 COLON-ALIGNED
     RI_Width AT ROW 3.43 COL 72.4 COLON-ALIGNED
     REP-MSG1 AT ROW 5.43 COL 1.6 COLON-ALIGNED NO-LABEL
              FORMAT "X(256)":U VIEW-AS FILL-IN 
                     SIZE 77.2 BY 1
                     BGCOLOR 15 FGCOLOR 1
     REP-MSG2 AT ROW 6.38 COL 1.6 COLON-ALIGNED NO-LABEL
              FORMAT "X(256)":U VIEW-AS FILL-IN 
                     SIZE 77.2 BY 1
                     BGCOLOR 15 FGCOLOR 1
     " Status" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 4.67 COL 6
     RECT-1 AT ROW 5.05 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 82.6 BY 7.14.


/* *************************  Create Window  ************************** */

IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW REPORT-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Printing..."
         COLUMN             = 35.4
         ROW                = 9.48
         HEIGHT             = 7.14
         WIDTH              = 82.6
         MAX-HEIGHT         = 16
         MAX-WIDTH          = 94.6
         VIRTUAL-HEIGHT     = 16
         VIRTUAL-WIDTH      = 94.6
         RESIZE             = no
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = REPORT-WIN.

ASSIGN RC_Desc    = {&REP_DESC}
       RC_RepFile = LC_RepName
       RI_Length  = {&PAGE_LENGTH}
       RI_Width   = {&PAGE_WIDTH}
       RC_RepName = {&REP_NAME}
      &IF DEFINED(TEST-MODE) &THEN
       GL_DEVELOP = yes
       GI_UserNo  = 1
      &ENDIF
       CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

ON CLOSE OF THIS-PROCEDURE 
DO:
  IF SESSION:DISPLAY-TYPE = "GUI":U THEN DELETE WIDGET REPORT-WIN.
  IF THIS-PROCEDURE:PERSISTENT      THEN DELETE PROCEDURE THIS-PROCEDURE.
END.

ON WINDOW-CLOSE OF {&WINDOW-NAME} DO:
  /* APPLY "CLOSE":U TO THIS-PROCEDURE. */
  RETURN NO-APPLY.
END.
/*
ON ENDKEY, END-ERROR OF {&WINDOW-NAME} ANYWHERE DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.
*/
PAUSE 0 BEFORE-HIDE.

VIEW REPORT-WIN.

DISPLAY RC_Desc RC_RepFile RI_Length RI_Width RC_RepName 
   WITH FRAME REPORT-FRAME
     IN WINDOW REPORT-WIN.


/* EOF incl\Rep-Win.i */   
