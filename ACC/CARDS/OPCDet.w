&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: acc\cards\OPCDet.w
  Description: One-Pay Check Collection Fee Details
------------------------------------------------------------------------*/
/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT  PARAMETER PC_ReferCode LIKE UNPAID.ReferCode NO-UNDO.
 DEF INPUT  PARAMETER PI_SerialNo  LIKE UNPAID.SerialNo  NO-UNDO.
 DEF OUTPUT PARAMETER PC_RetRefer  LIKE UNPAID.ReferCode NO-UNDO. 
 DEF OUTPUT PARAMETER PI_RetSerial LIKE UNPAID.SerialNo  NO-UNDO. 
&ELSE
 DEF VAR PC_ReferCode LIKE UNPAID.ReferCode NO-UNDO.
 DEF VAR PI_SerialNo  LIKE UNPAID.SerialNo  NO-UNDO.
 DEF VAR PC_RetRefer  LIKE UNPAID.ReferCode NO-UNDO. 
 DEF VAR PI_RetSerial LIKE UNPAID.SerialNo  NO-UNDO. 
 FIND FIRST UNPDET NO-LOCK.
 ASSIGN PC_ReferCode = UNPDET.ReferCode
        PI_SerialNo = UNPDET.SerialNo.
&ENDIF

/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES UNPDET UNPAID

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW UNPDET.DetSeq ~
UNPAID.ReferCode +  " "  + TRIM(STRING(UNPAID.SerialNo, ">>>,>>>,>>9")) ~
(IF UNPAID.Product = "" THEN "" ELSE (UNPAID.Product +  "/"  +  TRIM(STRING(UNPAID.Policy_No)))) ~
UNPAID.DueDate UNPDET.TotalFC ~
ENTRY(INDEX("UPWC",UNPAID.Prm_Status) + 1, "**Error**,Unpaid,Paid,Waiting,Cancelled") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH UNPDET ~
      WHERE UNPDET.ReferCode = PC_ReferCode ~
 AND UNPDET.SerialNo = PI_SerialNo NO-LOCK, ~
      EACH UNPAID WHERE UNPAID.ReferCode = UNPDET.DetReferCode ~
  AND UNPAID.SerialNo = UNPDET.DetSerialNo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW UNPDET UNPAID
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW UNPDET


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Bn_Close MAIN-BRW 
&Scoped-Define DISPLAYED-OBJECTS cReferCode cCurrency 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_Seek 
     LABEL "Seek Selected Record" 
     SIZE 29.2 BY 1.14.

DEFINE VARIABLE cCurrency AS CHARACTER FORMAT " X(256)":U 
     LABEL "C/Y" 
      VIEW-AS TEXT 
     SIZE 35.8 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cReferCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "Reference" 
     VIEW-AS FILL-IN 
     SIZE 20 BY 1
     BGCOLOR 1 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-147
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 92.6 BY 1.71.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      UNPDET, 
      UNPAID SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      UNPDET.DetSeq COLUMN-LABEL " Seq#"
      UNPAID.ReferCode +  " "  + TRIM(STRING(UNPAID.SerialNo, ">>>,>>>,>>9")) COLUMN-LABEL " Referece" FORMAT "X(15)"
      (IF UNPAID.Product = "" THEN "" ELSE (UNPAID.Product +  "/"  +  TRIM(STRING(UNPAID.Policy_No)))) COLUMN-LABEL " Policy No" FORMAT "X(15)"
      UNPAID.DueDate COLUMN-LABEL " D u e   date"
      UNPDET.TotalFC COLUMN-LABEL "Due Amount /FC"
      ENTRY(INDEX("UPWC",UNPAID.Prm_Status) + 1, "**Error**,Unpaid,Paid,Waiting,Cancelled") COLUMN-LABEL "  S t a t u s" FORMAT "X(15)"
            COLUMN-FONT 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 1
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 92.6 BY 10.48
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Bn_Close AT ROW 1.62 COL 88
     Bn_Seek AT ROW 1.67 COL 54.6
     cReferCode AT ROW 1.76 COL 14.2 COLON-ALIGNED
     MAIN-BRW AT ROW 4 COL 1.6
     cCurrency AT ROW 3.19 COL 52.4 COLON-ALIGNED
     RECT-147 AT ROW 1.38 COL 1.8
     " Collection Fee" VIEW-AS TEXT
          SIZE 14.8 BY .62 AT ROW 1.1 COL 3.2
     SPACE(77.39) SKIP(12.94)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Collection Fee Details".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW cReferCode MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Seek IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cCurrency IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cReferCode IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-147 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.UNPDET,ims.UNPAID WHERE ims.UNPDET ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "UNPDET.ReferCode = PC_ReferCode
 AND UNPDET.SerialNo = PI_SerialNo"
     _JoinCode[2]      = "UNPAID.ReferCode = UNPDET.DetReferCode
  AND UNPAID.SerialNo = UNPDET.DetSerialNo"
     _FldNameList[1]   > ims.UNPDET.DetSeq
"UNPDET.DetSeq" " Seq#" ? "integer" ? ? ? ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"UNPAID.ReferCode +  "" ""  + TRIM(STRING(UNPAID.SerialNo, "">>>,>>>,>>9""))" " Referece" "X(15)" ? ? ? ? ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"(IF UNPAID.Product = """" THEN """" ELSE (UNPAID.Product +  ""/""  +  TRIM(STRING(UNPAID.Policy_No))))" " Policy No" "X(15)" ? ? ? ? ? ? ? no ?
     _FldNameList[4]   > ims.UNPAID.DueDate
"UNPAID.DueDate" " D u e   date" ? "date" ? ? ? ? ? ? no ?
     _FldNameList[5]   > ims.UNPDET.TotalFC
"UNPDET.TotalFC" "Due Amount /FC" ? "decimal" ? ? ? ? ? ? no ?
     _FldNameList[6]   > "_<CALC>"
"ENTRY(INDEX(""UPWC"",UNPAID.Prm_Status) + 1, ""**Error**,Unpaid,Paid,Waiting,Cancelled"")" "  S t a t u s" "X(15)" ? ? ? 4 1 15 ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Collection Fee Details */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Seek
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Seek MAIN-FRAME
ON CHOOSE OF Bn_Seek IN FRAME MAIN-FRAME /* Seek Selected Record */
DO:
   ASSIGN PC_RetRefer  = UNPDET.DetReferCode
          PI_RetSerial = UNPDET.DetSerialNo.
   APPLY "CHOOSE" TO Bn_Close.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF Bn_Seek:SENSITIVE THEN
      APPLY "CHOOSE" TO Bn_Seek.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE UNPDET THEN DO:
      ASSIGN Bn_Seek:SENSITIVE = yes.
   END.
   ELSE DO:
      ASSIGN Bn_Seek:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
ASSIGN cReferCode = PC_ReferCode + " " + TRIM(STRING(PI_SerialNo,">>>,>>>,>>9")).
FIND FIRST UNPDET WHERE UNPDET.ReferCode = PC_ReferCode
                    AND UNPDET.SerialNo = PI_SerialNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE UNPDET THEN DO:
   MESSAGE "No Details were Found!" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
FIND UNPAID WHERE UNPAID.ReferCode = UNPDET.DetReferCode
              AND UNPAID.SerialNo = UNPDET.DetSerialNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE UNPAID THEN DO:
   MESSAGE "Cannot Find First Detail Unpaid Record!" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
FIND CURRENCY WHERE CURRENCY.Cur_Code = UNPAID.Cur_Code NO-LOCK NO-ERROR.
IF NOT AVAILABLE CURRENCY THEN RETURN "ERROR".
cCurrency = CURRENCY.Cur_Desc.

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Bn_Close.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) NE 0 &THEN
 MESSAGE "Returned:" PC_RetRefer PI_RetSerial.
&ENDIF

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
  DISPLAY cReferCode cCurrency 
      WITH FRAME MAIN-FRAME.
  ENABLE Bn_Close MAIN-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


