/*
    File: incl\Rep-Win.i
 Purpose: Creating Report Window and Frame
*/
&SCOPED-DEFINE WINDOW-NAME    REPORT-WIN

CREATE WIDGET-POOL.

DEFINE VARIABLE REPORT-WIN AS WIDGET-HANDLE NO-UNDO.

DEFINE VARIABLE RC_Desc AS CHARACTER FORMAT "X(40)" 
     LABEL "Report Name" 
     VIEW-AS FILL-IN 
     SIZE 40 BY .88
     FGCOLOR 9 .

DEFINE VARIABLE RC_RepFile AS CHARACTER FORMAT "X(30)" 
     LABEL "Report file" 
     VIEW-AS FILL-IN 
     SIZE 30 BY .88
     FGCOLOR 9 .

DEFINE VARIABLE RC_RepName AS CHARACTER FORMAT "X(20)" 
     LABEL "Reference" 
     VIEW-AS FILL-IN 
     SIZE 20 BY .88
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 86 BY 5.50.

DEFINE RECTANGLE REP-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     BGC 8 FGC 1
     SIZE 60 BY 4.

DEFINE VARIABLE RI_Length AS INTEGER FORMAT ">,>>9" INITIAL 55 
     LABEL "Lines/Page" 
     VIEW-AS FILL-IN 
     SIZE 5 BY .88
     FGCOLOR 9 .

DEFINE VARIABLE RI_Width AS INTEGER FORMAT ">>9" INITIAL 80 
     LABEL "width/characters" 
     VIEW-AS FILL-IN 
     SIZE 5 BY .88
     FGCOLOR 9 .

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME REPORT-FRAME
       RC_Desc    AT ROW 1.42 COL 24.57 COLON-ALIGNED
       RC_RepFile AT ROW 2.42 COL 24.57 COLON-ALIGNED
       RI_Length  AT ROW 3.42 COL 24.57 COLON-ALIGNED
       RI_Width   AT ROW 4.42 COL 24.57 COLON-ALIGNED
       RC_RepName AT ROW 5.42 COL 24.57 COLON-ALIGNED
       RECT-1     AT ROW 1.13 COL 1.43
       REP-RECT   AT ROW 7   COL 1.43
       "Status:"  AT ROW 7.5 COL 3 BGCOLOR 8
       REP-MSG1   AT ROW 8.5 COL 5 FORMAT "X(50)" FGCOLOR 9 NO-LABEL
       REP-MSG2   AT ROW 9.5 COL 5 FORMAT "X(50)" FGCOLOR 9 NO-LABEL
  WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 90 BY 16.25
         FONT 8.

/* *************************  Create Window  ************************** */

IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW REPORT-WIN ASSIGN
         HIDDEN           = YES
         TITLE            = "Report Generation: " + {&REP_NAME}
         COLUMN           = 8.43
         ROW              = 1.96
         HEIGHT           = 16.25
         WIDTH            = 90
         MAX-HEIGHT       = 16.79
         MAX-WIDTH        = 101.57
         VIRTUAL-HEIGHT   = 16.79
         VIRTUAL-WIDTH    = 101.57
         RESIZE           = yes
         SCROLL-BARS      = yes
         STATUS-AREA      = no
         BGCOLOR          = ?
         FGCOLOR          = ?
         MESSAGE-AREA     = no
         THREE-D          = yes
         SENSITIVE        = yes.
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
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

ON ENDKEY, END-ERROR OF {&WINDOW-NAME} ANYWHERE DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

PAUSE 0 BEFORE-HIDE.

VIEW REPORT-WIN.

DISPLAY RC_Desc RC_RepFile RI_Length RI_Width RC_RepName 
   WITH FRAME REPORT-FRAME
     IN WINDOW REPORT-WIN.


/* EOF incl\Rep-Win.i */   
