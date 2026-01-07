&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-NEWCODES NO-UNDO LIKE CODES.
DEFINE TEMP-TABLE T-SYSINI NO-UNDO LIKE CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------

  File: 

  Description: 

  Input Parameters:
      <none>

  Output Parameters:
      <none>

  Author: 

  Created: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEF STREAM I-STREAM.

DEF SHARED VAR GC_Dir AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CODES T-SYSINI T-NEWCODES

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CODES.Repl_With CODES.Code ~
CODES.Eng_Full CODES.Arb_Short T-SYSINI.Repl_With T-SYSINI.Arb_Short 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = "_SYSTEM.INI" NO-LOCK, ~
      EACH T-SYSINI OF CODES NO-LOCK ~
    BY CODES.Repl_With.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CODES T-SYSINI
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CODES


/* Definitions for BROWSE MISS-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MISS-BRW T-NEWCODES.Code T-NEWCODES.Eng_Full ~
T-NEWCODES.Repl_With T-NEWCODES.Arb_Short 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MISS-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MISS-BRW
&Scoped-define OPEN-QUERY-MISS-BRW OPEN QUERY MISS-BRW FOR EACH T-NEWCODES NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MISS-BRW T-NEWCODES
&Scoped-define FIRST-TABLE-IN-QUERY-MISS-BRW T-NEWCODES


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-MISS-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS MAIN-BRW MISS-BRW B_Update Btn_OK 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_OK AUTO-GO 
     LABEL "Close" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON B_Update 
     LABEL "Update Parameters" 
     SIZE 25.2 BY 1.14.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      CODES, 
      T-SYSINI SCROLLING.

DEFINE QUERY MISS-BRW FOR 
      T-NEWCODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CODES.Repl_With COLUMN-LABEL "Order" FORMAT "X(10)"
      CODES.Code COLUMN-LABEL "Parameter" FORMAT "X(30)"
      CODES.Eng_Full COLUMN-LABEL "Label = Value" FORMAT "X(60)"
      CODES.Arb_Short COLUMN-LABEL "Format" FORMAT "X(15)"
      T-SYSINI.Repl_With COLUMN-LABEL "New Order" FORMAT "X(10)"
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      T-SYSINI.Arb_Short COLUMN-LABEL "Format" FORMAT "X(15)" LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 150 BY 9.86.

DEFINE BROWSE MISS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MISS-BRW MAIN-FRAME _STRUCTURED
  QUERY MISS-BRW NO-LOCK DISPLAY
      T-NEWCODES.Code COLUMN-LABEL "Parameter" FORMAT "X(30)"
      T-NEWCODES.Eng_Full COLUMN-LABEL "Label = Value" FORMAT "X(60)"
      T-NEWCODES.Repl_With COLUMN-LABEL "Order" FORMAT "X(10)"
      T-NEWCODES.Arb_Short COLUMN-LABEL "Format" FORMAT "X(15)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 122.8 BY 7.43.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     MAIN-BRW AT ROW 1.86 COL 2.2
     MISS-BRW AT ROW 12.57 COL 2.8
     B_Update AT ROW 12.67 COL 127
     Btn_OK AT ROW 18.86 COL 137.2
     SPACE(0.79) SKIP(0.32)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Update System.ini table..."
         DEFAULT-BUTTON Btn_OK.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-NEWCODES T "?" NO-UNDO ims CODES
      TABLE: T-SYSINI T "?" NO-UNDO ims CODES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW 1 MAIN-FRAME */
/* BROWSE-TAB MISS-BRW MAIN-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CODES,Temp-Tables.T-SYSINI OF ims.CODES"
     _Options          = "NO-LOCK"
     _OrdList          = "ims.CODES.Repl_With|yes"
     _Where[1]         = "ims.CODES.Tbl_Name = ""_SYSTEM.INI"""
     _FldNameList[1]   > ims.CODES.Repl_With
"CODES.Repl_With" "Order" "X(10)" "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.CODES.Code
"CODES.Code" "Parameter" "X(30)" "character" ? ? ? ? ? ? no ?
     _FldNameList[3]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Label = Value" "X(60)" "character" ? ? ? ? ? ? no ?
     _FldNameList[4]   > ims.CODES.Arb_Short
"CODES.Arb_Short" "Format" "X(15)" "character" ? ? ? ? ? ? no ?
     _FldNameList[5]   > Temp-Tables.T-SYSINI.Repl_With
"T-SYSINI.Repl_With" "New Order" "X(10)" "character" ? ? ? 12 15 ? no ?
     _FldNameList[6]   > Temp-Tables.T-SYSINI.Arb_Short
"T-SYSINI.Arb_Short" "Format" "X(15)" "character" ? ? ? 12 15 ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MISS-BRW
/* Query rebuild information for BROWSE MISS-BRW
     _TblList          = "Temp-Tables.T-NEWCODES"
     _Options          = "NO-LOCK"
     _TblOptList       = ", FIRST OUTER"
     _FldNameList[1]   > Temp-Tables.T-NEWCODES.Code
"T-NEWCODES.Code" "Parameter" "X(30)" "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > Temp-Tables.T-NEWCODES.Eng_Full
"T-NEWCODES.Eng_Full" "Label = Value" "X(60)" "character" ? ? ? ? ? ? no ?
     _FldNameList[3]   > Temp-Tables.T-NEWCODES.Repl_With
"T-NEWCODES.Repl_With" "Order" "X(10)" "character" ? ? ? ? ? ? no ?
     _FldNameList[4]   > Temp-Tables.T-NEWCODES.Arb_Short
"T-NEWCODES.Arb_Short" "Format" "X(15)" "character" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MISS-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Update System.ini table... */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Update
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Update MAIN-FRAME
ON CHOOSE OF B_Update IN FRAME MAIN-FRAME /* Update Parameters */
DO:
   RUN UpdateTable.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
RUN LoadFile.

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN enable_UI.
  WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Hide all frames. */
  HIDE FRAME MAIN-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
PROCEDURE enable_UI :
/*------------------------------------------------------------------------------
  Purpose:     ENABLE the User Interface
  Parameters:  <none>
  Notes:       Here we display/view/enable the widgets in the
               user-interface.  In addition, OPEN all queries
               associated with each FRAME and BROWSE.
               These statements here are based on the "Other 
               Settings" section of the widget Property Sheets.
------------------------------------------------------------------------------*/
  ENABLE MAIN-BRW MISS-BRW B_Update Btn_OK 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadFile MAIN-FRAME 
PROCEDURE LoadFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   INPUT STREAM I-STREAM FROM VALUE("c:\ims\System.ini") NO-ECHO.
   REPEAT:
      CREATE T-SYSINI.
      IMPORT STREAM I-STREAM 
             T-SYSINI.
   END.
   INPUT STREAM I-STREAM CLOSE.
   FOR EACH T-SYSINI WHERE T-SYSINI.Tbl_Name = "":
       DELETE T-SYSINI.
   END.
   FOR EACH T-SYSINI NO-LOCK:
       IF NOT CAN-FIND(CODES WHERE CODES.Tbl_Name = T-SYSINI.Tbl_Name
                               AND CODES.Code = T-SYSINI.Code NO-LOCK) THEN DO:
          CREATE T-NEWCODES.
          BUFFER-COPY T-SYSINI
                   TO T-NEWCODES.
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateTable MAIN-FRAME 
PROCEDURE UpdateTable :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   CLOSE QUERY MAIN-BRW.
   FOR EACH CODES WHERE ims.CODES.Tbl_Name = "_SYSTEM.INI",
       EACH T-SYSINI OF ims.CODES NO-LOCK:
       ASSIGN CODES.Arb_Full  = T-SYSINI.Arb_Full 
              CODES.Repl_With = T-SYSINI.Repl_With.
   END.
   FOR EACH T-NEWCODES NO-LOCK:
       CREATE CODES.
       BUFFER-COPY T-NEWCODES
                TO CODES.
   END.
   OPEN QUERY MAIN-FRW
          FOR EACH CODES WHERE ims.CODES.Tbl_Name = "_SYSTEM.INI" NO-LOCK,
              EACH T-SYSINI OF ims.CODES NO-LOCK.
   DISPLAY MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


