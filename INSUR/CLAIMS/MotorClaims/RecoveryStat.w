&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Frame 
/*------------------------------------------------------------------------
  File:   RecoverySTat
  Description:    Recovery Statistics : Recovery from other insurance company and To other Insurance company
  Author: Celine Daniel 
  Created: 11/01/2006
------------------------------------------------------------------------*/
{Incl\Sysvar.i}
{incl\getprog.i}
{insur\Claims\MotorClaims\MotorClm-Var.i NEW}   

/* Parameters Definitions ---                                           */

&SCOPED-DEFINE MENU_RUN     yes
&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* Local Variable Definitions ---                                       */
&SCOPED-DEFINE path_name    "Insur\claims\MotorClaims\"

DEF STREAM DataStream.
DEF VAR LI_NbrSelected   AS INT   NO-UNDO.
DEF VAR LC_WORK          AS CHAR  NO-UNDO.
DEF VAR PB_NRecords      AS INT   NO-UNDO.
DEF VAR LC_PIN           AS CHAR  NO-UNDO.
DEF VAR LD_CYRate        AS DEC   NO-UNDO.
DEF VAR LD_CCRate        AS DEC   NO-UNDO.
DEF VAR LC_ControlCy     AS CHAR  NO-UNDO.
DEF VAR LL_Stopped       AS LOG   NO-UNDO.
DEF VAR LC_Cur           AS CHAR  NO-UNDO.
DEF VAR LC_LocalCy       AS CHAR  NO-UNDO.
DEF VAR LC_CurDesc       AS CHAR  NO-UNDO.
DEF VAR LC_Program       AS CHAR  NO-UNDO.

DEF BUFFER B-ClaimDet     FOR ClaimDet.
DEF BUFFER B-RecoveryDet  FOR RecoveryDet .
DEF BUFFER B-ClaimItemTrn FOR ClaimItemTrn .

DEF TEMP-TABLE T-Selected 
    FIELD T-Code LIKE Product.Product.

DEF NEW SHARED TEMP-TABLE T-Detail
    FIELD T-ClmSerNo    AS INT 
    FIELD T-PIN         AS INT 
    FIELD T-Type        AS CHAR /*From or To*/
    FIELD T-Name        AS CHAR 
    FIELD T-ClaimNo     AS CHAR
    FIELD T-Product     AS CHAR 
    FIELD T-PolicyNo    AS INT 
    FIELD T-Occured     AS DATE
    FIELD T-Declared    AS DATE 
    FIELD T-Cur         AS CHAR
    FIELD T-Eval        AS DEC 
    FIELD T-Paid        AS DEC 
    FIELD T-CreatePaid  AS LOG 
    INDEX DetInd T-ClmSerNo T-PIN T-Type .

DEF NEW SHARED TEMP-TABLE T-Sum
    FIELD T-PIN          AS INT 
    FIELD T-Name         AS CHAR 
    FIELD T-EvalFrom     AS DEC 
    FIELD T-PaidFrom     AS DEC 
    FIELD T-EvalTo       AS DEC 
    FIELD T-PaidTo       AS DEC 
    INDEX SumInd T-PIN .

DEF TEMP-TABLE T-Recov 
    FIELD ClaimSerno AS INT
    FIELD Cover      AS CHAR 
    FIELD Pin        AS INT
    FIELD ClaimSeq   AS INT
    FIELD Product    AS CHAR 
    INDEX I-Prod Product.

{incl\ExcelDef.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Frame
&Scoped-define BROWSE-NAME PROD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODUCT T-SELECTED

/* Definitions for BROWSE PROD-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-PROD-BRW PRODUCT.Product PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-PROD-BRW 
&Scoped-define QUERY-STRING-PROD-BRW FOR EACH PRODUCT ~
      WHERE PRODUCT.TemplateCode = "AMI" OR  ~
PRODUCT.TemplateCode = "MFP" NO-LOCK
&Scoped-define OPEN-QUERY-PROD-BRW OPEN QUERY PROD-BRW FOR EACH PRODUCT ~
      WHERE PRODUCT.TemplateCode = "AMI" OR  ~
PRODUCT.TemplateCode = "MFP" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-PROD-BRW PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-PROD-BRW PRODUCT


/* Definitions for BROWSE SEL-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-SEL-BRW T-Selected.T-Code 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SEL-BRW 
&Scoped-define QUERY-STRING-SEL-BRW FOR EACH T-SELECTED NO-LOCK
&Scoped-define OPEN-QUERY-SEL-BRW OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
&Scoped-define TABLES-IN-QUERY-SEL-BRW T-SELECTED
&Scoped-define FIRST-TABLE-IN-QUERY-SEL-BRW T-SELECTED


/* Definitions for DIALOG-BOX Main-Frame                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Frame ~
    ~{&OPEN-QUERY-PROD-BRW}~
    ~{&OPEN-QUERY-SEL-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS DtO Cb_Currency iPIN cName PROD-BRW SEL-BRW ~
Li_PrintOpt Btn_OK Btn_Cancel RECT-183 RECT-186 
&Scoped-Define DISPLAYED-OBJECTS DtO Cb_Currency iPIN cName Li_PrintOpt ~
LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO 
     LABEL "Print" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON B_DeSelectAll 
     LABEL "<<" 
     SIZE 5.2 BY 1.14 TOOLTIP "Remove All"
     FONT 4.

DEFINE BUTTON B_DeSelectOne 
     LABEL "<" 
     SIZE 5.2 BY 1.14 TOOLTIP "Remove Selected"
     FONT 4.

DEFINE BUTTON B_SelectAll 
     LABEL ">>" 
     SIZE 5.2 BY 1.14 TOOLTIP "Print All"
     FONT 4.

DEFINE BUTTON B_SelectOne 
     LABEL ">" 
     SIZE 5.2 BY 1.14 TOOLTIP "Print Selected"
     FONT 4.

DEFINE VARIABLE Cb_Currency AS CHARACTER FORMAT "X(256)":U 
     LABEL "Select Currency" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 22.2 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 48.8 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE DtO AS DATE FORMAT "99/99/9999":U 
     LABEL "As At" 
     VIEW-AS FILL-IN 
     SIZE 16 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE iPIN AS INTEGER FORMAT ">>>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
     VIEW-AS FILL-IN 
     SIZE 16 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press Print to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 73.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Li_PrintOpt AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Print Excel", 1,
"Print PDF", 2
     SIZE 14.6 BY 1.62 NO-UNDO.

DEFINE RECTANGLE RECT-183
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 74.4 BY 1.43.

DEFINE RECTANGLE RECT-186
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.8 BY 1.91.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY PROD-BRW FOR 
      PRODUCT SCROLLING.

DEFINE QUERY SEL-BRW FOR 
      T-SELECTED SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PROD-BRW Main-Frame _STRUCTURED
  QUERY PROD-BRW DISPLAY
      PRODUCT.Product FORMAT "X(3)":U COLUMN-FONT 4
      PRODUCT.Prod_Desc FORMAT "X(40)":U COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 50.6 BY 6.29
         BGCOLOR 15 FGCOLOR 1 FONT 4 TOOLTIP "All Insurance Products".

DEFINE BROWSE SEL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SEL-BRW Main-Frame _STRUCTURED
  QUERY SEL-BRW DISPLAY
      T-Selected.T-Code COLUMN-LABEL "Product" FORMAT "x(3)":U
            WIDTH 7.6
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-SCROLLBAR-VERTICAL SIZE 9.4 BY 6.29
         BGCOLOR 15 FGCOLOR 9 FONT 4 TOOLTIP "Selected Products".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Frame
     DtO AT ROW 2.86 COL 7 COLON-ALIGNED
     Cb_Currency AT ROW 2.86 COL 50.2 COLON-ALIGNED
     iPIN AT ROW 4.14 COL 7 COLON-ALIGNED
     cName AT ROW 4.14 COL 23.4 COLON-ALIGNED NO-LABEL
     PROD-BRW AT ROW 5.62 COL 3
     SEL-BRW AT ROW 5.62 COL 63.4
     B_SelectAll AT ROW 5.81 COL 55.6
     B_SelectOne AT ROW 7.24 COL 55.6
     B_DeSelectOne AT ROW 9.19 COL 55.6
     B_DeSelectAll AT ROW 10.57 COL 55.6
     Li_PrintOpt AT ROW 12.81 COL 3.6 NO-LABEL
     Btn_OK AT ROW 13.24 COL 28.8
     Btn_Cancel AT ROW 13.24 COL 46.8
     LC_Status AT ROW 14.76 COL 1.2 NO-LABEL
     RECT-183 AT ROW 1.19 COL 1.4
     RECT-186 AT ROW 12.71 COL 2.6
     "RECOVERY STATISTICS" VIEW-AS TEXT
          SIZE 36.4 BY 1 AT ROW 1.38 COL 20.4
          FGCOLOR 1 FONT 23
     "Printing Options" VIEW-AS TEXT
          SIZE 15.8 BY .67 AT ROW 12.1 COL 3.2
          BGCOLOR 0 FGCOLOR 15 
     SPACE(57.19) SKIP(3.22)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Recovery Statistics"
         DEFAULT-BUTTON Btn_OK CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Frame
                                                                        */
/* BROWSE-TAB PROD-BRW cName Main-Frame */
/* BROWSE-TAB SEL-BRW PROD-BRW Main-Frame */
ASSIGN 
       FRAME Main-Frame:SCROLLABLE       = FALSE
       FRAME Main-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_DeSelectAll IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_DeSelectOne IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_SelectAll IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_SelectOne IN FRAME Main-Frame
   NO-ENABLE                                                            */
ASSIGN 
       cName:READ-ONLY IN FRAME Main-Frame        = TRUE.

/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Frame
   NO-ENABLE ALIGN-L                                                    */
ASSIGN 
       PROD-BRW:MAX-DATA-GUESS IN FRAME Main-Frame         = 50.

ASSIGN 
       SEL-BRW:PRIVATE-DATA IN FRAME Main-Frame           = 
                "SEL-BRW".

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PROD-BRW
/* Query rebuild information for BROWSE PROD-BRW
     _TblList          = "ims.PRODUCT"
     _Where[1]         = "PRODUCT.TemplateCode = ""AMI"" OR 
PRODUCT.TemplateCode = ""MFP"""
     _FldNameList[1]   > ims.PRODUCT.Product
"Product" ? ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.PRODUCT.Prod_Desc
"Prod_Desc" ? "X(40)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE PROD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SEL-BRW
/* Query rebuild information for BROWSE SEL-BRW
     _TblList          = "Temp-Tables.T-SELECTED"
     _FldNameList[1]   > "_<CALC>"
"T-Selected.T-Code" "Product" "x(3)" ? ? ? ? ? ? ? no ? no no "7.6" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE SEL-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame Main-Frame
ON WINDOW-CLOSE OF FRAME Main-Frame /* Recovery Statistics */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Frame
ON CHOOSE OF Btn_Cancel IN FRAME Main-Frame /* Cancel */
DO:
  ASSIGN LL_Stopped = YES .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Frame
ON CHOOSE OF Btn_OK IN FRAME Main-Frame /* Print */
DO:
  RUN ValidateData .
  IF RETURN-VALUE <> "" THEN RETURN "ERROR" .
  RUN PrintRecov.
  IF RETURN-VALUE <> "" THEN RETURN "ERROR".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeSelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeSelectAll Main-Frame
ON CHOOSE OF B_DeSelectAll IN FRAME Main-Frame /* << */
DO:
   FOR EACH T-SELECTED:
       DELETE T-SELECTED.
   END.
   LI_NbrSelected  = 0.
   DISABLE B_DeSelectAll B_DeSelectOne 
           WITH FRAME MAIN-FRAME.
   OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeSelectOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeSelectOne Main-Frame
ON CHOOSE OF B_DeSelectOne IN FRAME Main-Frame /* < */
DO:
   LC_Work = T-SELECTED.T-Code.
   FIND CURRENT T-SELECTED EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-SELECTED THEN DO:
       DELETE T-SELECTED.
       LI_NbrSelected  = LI_NbrSelected - 1.
       OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
       FIND LAST T-SELECTED WHERE T-SELECTED.T-Code <= LC_Work NO-LOCK NO-ERROR.
       IF AVAILABLE T-SELECTED THEN DO:
           REPOSITION SEL-BRW TO RECID RECID(T-SELECTED).
           APPLY "ENTRY" TO SEL-BRW.
      END.
      ELSE 
         DISABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SelectAll Main-Frame
ON CHOOSE OF B_SelectAll IN FRAME Main-Frame /* >> */
DO:
   RUN SelectAll.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SelectOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SelectOne Main-Frame
ON CHOOSE OF B_SelectOne IN FRAME Main-Frame /* > */
DO:
   IF NOT CAN-FIND(T-SELECTED WHERE T-SELECTED.T-Code = PRODUCT.Product NO-LOCK) THEN DO:
       CREATE T-SELECTED.
       ASSIGN T-SELECTED.T-Code = PRODUCT.Product
              LI_NbrSelected  = LI_NbrSelected + 1.
   END.
   OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Cb_Currency
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Cb_Currency Main-Frame
ON VALUE-CHANGED OF Cb_Currency IN FRAME Main-Frame /* Select Currency */
DO:
  ASSIGN {&Self-Name}.
  IF Cb_Currency = "Control Currency" THEN
      ASSIGN LC_Cur = "CC".
  ELSE
      ASSIGN LC_Cur = "LC".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME DtO
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DtO Main-Frame
ON LEAVE OF DtO IN FRAME Main-Frame /* As At */
DO:
  ASSIGN {&Self-Name} NO-ERROR.
  IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date format".
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iPIN Main-Frame
ON HELP OF iPIN IN FRAME Main-Frame /* PIN */
DO:
  DEF VAR LC_RETURN AS CHAR NO-UNDO.
  RUN help\Persons.w(TRUE, "", INPUT-OUTPUT LC_RETURN).

  IF LC_RETURN <> "" THEN DO:
     IF NUM-ENTRIES(LC_RETURN) > 1 THEN
         ASSIGN SELF:SCREEN-VALUE  = ENTRY(1,LC_RETURN)
                cName:SCREEN-VALUE = ENTRY(2,LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.    
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iPIN Main-Frame
ON LEAVE OF iPIN IN FRAME Main-Frame /* PIN */
DO:
  ASSIGN {&Self-Name}.
  IF iPIN = 0 THEN DO :
      ASSIGN LC_PIN = "All".
      RETURN "".
  END.

  ASSIGN LC_PIN = "".
  
  FIND Persons WHERE Persons.PIN = iPIN NO-LOCK NO-ERROR.
  IF AVAIL Persons THEN DO:
      ASSIGN cName:SCREEN-VALUE = {Incl\FullName.i}
             cName .
  END.
  ELSE DO:
      APPLY "Help" TO SELF .
      RETURN NO-APPLY .
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_PrintOpt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_PrintOpt Main-Frame
ON VALUE-CHANGED OF Li_PrintOpt IN FRAME Main-Frame
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PROD-BRW
&Scoped-define SELF-NAME PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW Main-Frame
ON ENTRY OF PROD-BRW IN FRAME Main-Frame
DO:
   APPLY "VALUE-CHANGED" TO PROD-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW Main-Frame
ON LEFT-MOUSE-DBLCLICK OF PROD-BRW IN FRAME Main-Frame
DO:
IF B_SelectOne:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW Main-Frame
ON RETURN OF PROD-BRW IN FRAME Main-Frame
DO:
   IF B_SelectOne:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW Main-Frame
ON VALUE-CHANGED OF PROD-BRW IN FRAME Main-Frame
DO:
   IF AVAILABLE PRODUCT THEN DO:
      ENABLE B_SelectAll WITH FRAME MAIN-Frame.
      IF CAN-FIND(T-SELECTED WHERE T-SELECTED.T-Code = PRODUCT.Product NO-LOCK) THEN
          DISABLE B_SelectOne WITH FRAME MAIN-Frame.
      ELSE
         ENABLE B_SelectOne WITH FRAME MAIN-Frame.
     
   END.
   ELSE DO:
      DISABLE B_SelectAll B_SelectOne WITH FRAME MAIN-Frame.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SEL-BRW
&Scoped-define SELF-NAME SEL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW Main-Frame
ON ENTRY OF SEL-BRW IN FRAME Main-Frame
DO:
   DISABLE B_SelectAll B_SelectOne WITH FRAME MAIN-FRAME .
   APPLY "VALUE-CHANGED" TO SEL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW Main-Frame
ON LEFT-MOUSE-DBLCLICK OF SEL-BRW IN FRAME Main-Frame
DO:
   IF B_DeSelectOne:SENSITIVE THEN
      APPLY "CHOOSE" TO B_DeSelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW Main-Frame
ON RETURN OF SEL-BRW IN FRAME Main-Frame
DO:
   IF B_DeSelectOne:SENSITIVE THEN
      APPLY "CHOOSE" TO B_DeSelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW Main-Frame
ON VALUE-CHANGED OF SEL-BRW IN FRAME Main-Frame
DO:
   IF AVAILABLE T-SELECTED THEN DO:
      ENABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-FRAME.
      FIND PRODUCT WHERE PRODUCT.Product = T-SELECTED.T-Code NO-LOCK NO-ERROR.
/*       IF AVAILABLE PRODUCT THEN DO:                      */
/*          ASSIGN LC_Desc:LABEL = "Product"                */
/*                 LC_Desc:SCREEN-VALUE = PRODUCT.Prod_Desc */
/*                 LC_Desc:TOOLTIP = "Product Description". */
/*       END.                                               */
   END.
   ELSE DO:
      DISABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PROD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Frame 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT EQ ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
    RUN enable_UI.
    RUN SetFrame.
    WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
{incl\ExclProc.i}
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Frame  _DEFAULT-DISABLE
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
  HIDE FRAME Main-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Frame  _DEFAULT-ENABLE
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
  DISPLAY DtO Cb_Currency iPIN cName Li_PrintOpt LC_Status 
      WITH FRAME Main-Frame.
  ENABLE DtO Cb_Currency iPIN cName PROD-BRW SEL-BRW Li_PrintOpt Btn_OK 
         Btn_Cancel RECT-183 RECT-186 
      WITH FRAME Main-Frame.
  VIEW FRAME Main-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Main-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel Main-Frame 
PROCEDURE ExportToExcel :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_FileName     AS CHAR NO-UNDO.
DEF VAR LI_NBR          AS INT  NO-UNDO. /*Nbr records in details sheet*/
DEF VAR LI_NB           AS INT  NO-UNDO. /*Nbr records in summary sheet*/

DO WITH FRAME Main-Frame: 
    /*Header*/
    ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "RecovHdr.TXT" 
           cSheetsList   = LC_FileName
           cDestSheetCol = "E"  
           cXLSNRec      = "1".
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    EXPORT STREAM DataStream DELIMITER ","
           GC_CoName
           GC_UserID
           "D" + STRING(TODAY,"99/99/9999")
           "T" + STRING(Time, "HH:MM").
    OUTPUT STREAM DataStream CLOSE.

    /*Details sheet records*/
    ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "RecovRec.TXT"
           cSheetsList   = cSheetsList + "," + LC_FileName
           cDestSheetCol = cDestSheetCol + ",L"   
           LI_Nbr        = 0.
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    FOR EACH T-Detail NO-LOCK BY T-Detail.T-Type :
        RUN SetProgressBar(1).
        EXPORT STREAM DataStream DELIMITER ","
            (IF T-Detail.T-Type = "F" THEN "Collect From" ELSE "Pay To")
            T-Detail.T-PIN
            T-Detail.T-Name
            T-Detail.T-ClaimNo
            T-Detail.T-Product + " / " + TRIM(STRING(T-Detail.T-PolicyNo,">>>>>>>>9"))
            " " + STRING(T-Detail.T-Occur,"99/99/9999")
            " " + STRING(T-Detail.T-Declared,"99/99/9999")
            T-Detail.T-Cur
            STRING(T-Detail.T-Eval,"->>>,>>>,>>>,>>9.99") 
            STRING(T-Detail.T-Paid,"->>>,>>>,>>>,>>9.99") 
            STRING(T-Detail.T-Eval - T-Detail.T-Paid,"->>>,>>>,>>>,>>9.99")  .
        Li_Nbr = Li_Nbr + 1 .
    END.    
    OUTPUT STREAM DataStream CLOSE.

    /*Summary Sheet Records*/
    ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "SumRecovRec.TXT"
           LI_NB = 0
           cSheetsList   = cSheetsList + "," + LC_FileName
           cDestSheetCol = cDestSheetCol + ",J".     
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    FOR EACH T-Sum NO-LOCK  BY T-Sum.T-PIN :
        RUN SetProgressBar(1).
        EXPORT STREAM DataStream DELIMITER ","
            T-Sum.T-PIN
            T-Sum.T-Name
            STRING(T-Sum.T-EvalFrom,"->>>,>>>,>>>,>>9.99")
            STRING(T-Sum.T-PaidFrom,"->>>,>>>,>>>,>>9.99")
            STRING(T-Sum.T-EvalFrom - T-Sum.T-PaidFrom,"->>>,>>>,>>>,>>9.99")
            STRING(T-Sum.T-EvalTo,"->>>,>>>,>>>,>>9.99")
            STRING(T-Sum.T-PaidTo,"->>>,>>>,>>>,>>9.99") 
            STRING(T-Sum.T-EvalTo - T-Sum.T-PaidTo,"->>>,>>>,>>>,>>9.99").
            LI_Nb = LI_Nb + 1.
    END.
    OUTPUT STREAM DataStream CLOSE.
    ASSIGN LC_Status = "".
    ASSIGN Li_NBR   = (IF LI_NBR = 0 THEN 1 ELSE LI_NBR)
           LI_Nb    = (IF LI_Nb  = 0 THEN 1 ELSE LI_Nb)
           cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9")) + "," + TRIM(STRING(LI_Nb,">>>>>>>>9")) 
           cORgXLS  = {&path_name} + "MotorRecovStat.xls"
           cXLSFile = SESSION:TEMP-DIRECTORY + "MotorRecovStat.xls"
           cXLSCaption     = "Motor Recovery Statistics"
           iXLSSetupSheet  = 4 
           iHideSheetsFrom = 3
           lXLSDelFiles    = NO
           hXLSParentHndl  = FRAME Main-Frame:HANDLE .
    RUN CreateExcel.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintRecov Main-Frame 
PROCEDURE PrintRecov :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LD_Cur      AS DEC NO-UNDO EXTENT 3.

DO WITH FRAME Main-Frame:

    /*Initialize*/
    RUN SetProgressBar(0).

    FOR EACH T-Detail:
        DELETE T-Detail.
    END.

    FOR EACH T-Sum:
        DELETE T-Sum.
    END.

    FOR EACH T-Recov:
        DELETE T-Recov.
    END.
    
    IF iPIN = 0 THEN
        ASSIGN LC_PIN = "All".
    ELSE
        ASSIGN LC_PIN = STRING(iPIN).

    ASSIGN LL_Stopped = NO
           Li_PrintOpt.

    /*If the rate is calculated every time in the loop, it takes time*/
    IF LC_Cur = "CC" THEN DO :
        RUN Lib\GetCyRat.p(TODAY, LC_ControlCy, OUTPUT LD_CCRate).
        FIND Currency WHERE Currency.Cur_Code = LC_ControlCy NO-LOCK NO-ERROR.
        IF NOT AVAIL Currency THEN DO:
            MESSAGE "Control Currency is wrong !" 
                VIEW-AS ALERT-BOX ERROR.
            RETURN "Error".
        END.
    END.                                          
    ELSE DO: /*LC*/
        RUN Lib\GetCyRat.p(TODAY, LC_LocalCy,   OUTPUT LD_CCRate).
        FIND Currency WHERE Currency.Cur_Code = LC_LocalCy NO-LOCK NO-ERROR.
        IF NOT AVAIL Currency THEN DO:
            MESSAGE "Local Currency is wrong !" 
                VIEW-AS ALERT-BOX ERROR.
            RETURN "Error".
        END.
    END.
    LC_CurDesc = Currency.Cur_Short .
    
    RUN Lib\GetCyRat.p(TODAY, "01", OUTPUT LD_Cur[1]).
    RUN Lib\GetCyRat.p(TODAY, "02", OUTPUT LD_Cur[2]).
    RUN Lib\GetCyRat.p(TODAY, "03", OUTPUT LD_Cur[3]).

    /*This was done for index purpose*/
    RECOV-LOOP:
    FOR EACH RecoveryDet NO-LOCK ,
        EACH Claims WHERE Claims.ClaimSerno = RecoveryDet.ClaimSerno NO-LOCK :
        PROCESS EVENTS.
        IF LL_Stopped THEN LEAVE RECOV-LOOP.
        CREATE T-Recov .
        ASSIGN T-Recov.ClaimSerno = RecoveryDet.ClaimSerno
               T-Recov.Cover      = RecoveryDet.CoverClass
               T-Recov.ClaimSeq   = RecoveryDet.ClaimSeq
               T-Recov.Pin        = RecoveryDet.Pin 
               T-Recov.Product    = Claims.Product.
    END.

    /* Recovery From Other Insurance Companies or Third Parties*/
    FROM-LOOP:
    FOR EACH T-Selected NO-LOCK ,
        EACH T-Recov WHERE T-Recov.Product = T-Selected.T-Code NO-LOCK ,
        EACH RecoveryDet WHERE RecoveryDet.ClaimSerno = T-Recov.ClaimSerno
                           AND RecoveryDet.CoverClass = T-Recov.Cover
                           AND RecoveryDet.Pin        = T-Recov.Pin 
                           AND RecoveryDet.ClaimSeq   = T-Recov.ClaimSeq NO-LOCK,
        FIRST ClaimDet  WHERE ClaimDet.ClaimSerNo = RecoveryDet.ClaimSerNo 
                                /*  AND Claimdet.ClaimSeq   = RecoveryDet.ClaimSeq nooooooooooo cannot be used here because we want 
                                    the last evaluation , then we will see if it is related to the recoverydet record */
                          AND ClaimDet.RecDate   <= dTo
                          AND ClaimDet.RecType    = "1"  NO-LOCK, /*first evaluation*/
        EACH Claims     WHERE Claims.ClaimSerNo   = ClaimDet.ClaimSerNo 
                          AND NOT VoidClaim NO-LOCK ,
        EACH Persons WHERE Persons.Pin = RecoveryDet.Pin NO-LOCK  BREAK BY Recoverydet.PIN:

        PROCESS EVENTS.
        IF LL_Stopped THEN LEAVE FROM-LOOP.

        IF ClaimDet.ClaimSeq <> RecoveryDet.ClaimSeq   THEN NEXT. /*Keep recoveries done in the selected period*/
        IF LC_PIN <> "All" AND RecoveryDet.PIN <> iPIN THEN NEXT .

        RUN SetProgressBar(1).

        IF LOOKUP(Claims.Cur_Code,"01,02,03") = 0  THEN
            RUN Lib\GetCyRat.p(TODAY, Claims.Cur_Code, OUTPUT LD_CYRate).
        ELSE
            ASSIGN LD_CyRate = LD_Cur[INT(Claims.Cur_Code)]. 
        
        FIND T-Sum WHERE T-Sum.T-PIN  = RecoveryDet.PIN NO-ERROR.
        IF NOT AVAIL T-Sum THEN DO:
            CREATE T-Sum.
            ASSIGN T-Sum.T-PIN  = RecoveryDet.PIN 
                   T-Sum.T-Name = {Incl\FullName.i} .
        END.

        FIND T-Detail WHERE T-Detail.T-ClmSerNo  = RecoveryDet.ClaimSerNo   
                        AND T-Detail.T-PIN       = RecoveryDet.PIN 
                        AND T-Detail.T-TYPE      = "F" NO-ERROR. /*Recovery From*/
        IF NOT AVAIL T-Detail THEN DO:
            CREATE T-Detail.
            ASSIGN T-Detail.T-ClmSerNo   = RecoveryDet.ClaimSerNo
                   T-Detail.T-PIN        = RecoveryDet.PIN    
                   T-Detail.T-TYPE       = "F" 
                   T-Detail.T-Name       = {Incl\FullName.i}
                   T-Detail.T-ClaimNo    = Claims.Sub_Journal + "/" + STRING(Claims.ClaimYear, "9999") + "/" + TRIM(STRING(Claims.ClaimNo, ">>>>>>>>9"))
                   T-Detail.T-Product    = Claims.Product
                   T-Detail.T-PolicyNo   = Claims.Policy_No  
                   T-Detail.T-Occured    = Claims.DateOccured
                   T-Detail.T-Declared   = Claims.DateDeclared
                   T-Detail.T-Cur        = LC_CurDesc.

            FOR EACH B-ClaimDet WHERE B-ClaimDet.ClaimSerNo = Claims.ClaimSerno
                                  AND B-ClaimDet.RecDate   <= dTo
                                  AND B-ClaimDet.RecType    = "5" NO-LOCK, /*recovery settled - paid by other insurance */
                EACH B-RecoveryDet WHERE B-RecoveryDet.ClaimSerNo = Claims.ClaimSerNo
                                     AND B-RecoveryDet.ClaimSeq   = B-ClaimDet.ClaimSeq 
                                     AND B-RecoveryDet.PIN        = RecoveryDet.PIN NO-LOCK :
                     ASSIGN T-Detail.T-Paid     = T-Detail.T-Paid  + ROUND(B-RecoveryDet.RecovPaid  * (LD_CYRate / LD_CCRate),2)
                            T-Sum.T-PaidFrom    = T-Sum.T-PaidFrom + ROUND(B-RecoveryDet.RecovPaid  * (LD_CYRate / LD_CCRate),2) .
            END. 
        END.
        ASSIGN T-Detail.T-Eval  = T-Detail.T-Eval  + ROUND(RecoveryDet.RecovAmt * (LD_CYRate / LD_CCRate),2) 
               T-Sum.T-EvalFrom = T-Sum.T-EvalFrom + ROUND(RecoveryDet.RecovAmt * (LD_CYRate / LD_CCRate),2) . 
    END.
    /*end from */
    
    /*to*/
    /*we cannot use claimitem table because we should find the last evaluation with recdate <= dto*/
    TO-LOOP:
    FOR EACH ClaimItemTrn WHERE ClaimItemTrn.ITEM   = LC_ItemRecov NO-LOCK,  /*Index to add Item - PIN*/
        EACH Persons      WHERE Persons.Pin         = ClaimItemTrn.Pin NO-LOCK ,
        FIRST ClaimDet    WHERE ClaimDet.ClaimSerNo = ClaimItemTrn.ClaimSerNo 
                            AND ClaimDet.RecDate   <= dTo
                            AND ClaimDet.RecType    = "1" NO-LOCK, /*first recov*/
        EACH Claims       WHERE Claims.ClaimSerNo   = ClaimItemTrn.ClaimSerNo
                            AND NOT VoidClaim NO-LOCK ,
        EACH T-Selected   WHERE T-Selected.T-Code   = Claims.Product NO-LOCK :

        PROCESS EVENTS.
        IF LL_Stopped THEN LEAVE TO-LOOP.

        IF LC_PIN <> "All" AND ClaimItemTrn.PIN <> iPIN THEN NEXT. 
        IF ClaimDet.ClaimSeq  <> ClaimItemTrn.ClaimSeq  THEN NEXT.
        RUN SetProgressBar(1).

        IF LOOKUP(Claims.Cur_Code,"01,02,03") = 0  THEN
            RUN Lib\GetCyRat.p(TODAY, Claims.Cur_Code, OUTPUT LD_CYRate).
        ELSE
            ASSIGN LD_CyRate = LD_Cur[INT(Claims.Cur_Code)]. 
        
        FIND T-Sum WHERE T-Sum.T-PIN  = ClaimItemTrn.PIN NO-ERROR.
        IF NOT AVAIL T-Sum THEN DO:
            CREATE T-Sum.
            ASSIGN T-Sum.T-PIN  = ClaimItemTrn.PIN 
                   T-Sum.T-Name = {Incl\FullName.i} .
        END.

        FIND T-Detail WHERE T-Detail.T-ClmSerNo   = ClaimItemTrn.ClaimSerNo   
                        AND T-Detail.T-PIN        = ClaimItemTrn.PIN 
                        AND T-Detail.T-TYPE       = "T" NO-ERROR.
        IF NOT AVAIL T-Detail THEN DO:
            CREATE T-Detail.
            ASSIGN T-Detail.T-ClmSerNo   = ClaimDet.ClaimSerNo
                   T-Detail.T-PIN        = ClaimItemTrn.PIN    
                   T-Detail.T-TYPE       = "T" 
                   T-Detail.T-Name       = {Incl\FullName.i}
                   T-Detail.T-ClaimNo    = Claims.Sub_Journal + "/" + STRING(Claims.ClaimYear, "9999") + "/" + TRIM(STRING(Claims.ClaimNo, ">>>>>>>>9"))
                   T-Detail.T-Product    = Claims.Product
                   T-Detail.T-PolicyNo   = Claims.Policy_No  
                   T-Detail.T-Occured    = Claims.DateOccured
                   T-Detail.T-Declared   = Claims.DateDeclared
                   T-Detail.T-Cur        = LC_CurDesc .
            FOR EACH B-ClaimDet WHERE B-ClaimDet.ClaimSerNo = Claims.ClaimSerno
                                  AND B-ClaimDet.RecDate   <= dTo
                                  AND B-ClaimDet.RecType    = "4" NO-LOCK, /*settlement*/
                EACH B-ClaimItemTrn WHERE B-ClaimItemTrn.ClaimSerNo = ClaimDet.ClaimSerNo
                                      AND B-ClaimItemTrn.ITEM       = LC_ItemRecov 
                                      AND B-ClaimItemTrn.ClaimSeq   = B-ClaimDet.ClaimSeq 
                                      AND B-ClaimItemTrn.PIN        = ClaimItemTrn.PIN NO-LOCK :
                ASSIGN T-Detail.T-Paid = T-Detail.T-Paid + ROUND(B-ClaimItemTrn.ClaimPaid  * (LD_CYRate / LD_CCRate),2)
                       T-Sum.T-PaidTo  = T-Sum.T-PaidTo  + ROUND(B-ClaimItemTrn.ClaimPaid * (LD_CYRate / LD_CCRate),2) .
            END.
        END.
                   
        ASSIGN T-Detail.T-Eval = T-Detail.T-Eval + ROUND(ClaimItemTrn.ClaimEval * (LD_CYRate / LD_CCRate),2) 
               T-Sum.T-EvalTo  = T-Sum.T-EvalTo  + ROUND(ClaimItemTrn.ClaimEval * (LD_CYRate / LD_CCRate),2) . 
    END. /*end to*/ 
END.

IF Li_PrintOpt = 2 THEN DO: /*PDF*/
    ASSIGN LC_Program = GetProgram("Insur\Claims\MotorClaims\MotorRecovStat.p",GL_Develop).
    RUN VALUE(LC_Program).
    IF RETURN-VALUE <> "" THEN RETURN "Error".
END. 
ELSE DO: /*Excel*/
    RUN ExportToExcel.
    IF RETURN-VALUE <> "" THEN RETURN "Error".
END.
ASSIGN LC_Status:SCREEN-VALUE = ""
       LC_Status. 

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SelectAll Main-Frame 
PROCEDURE SelectAll :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LI_NbrSelected  = 0.
   GET FIRST PROD-BRW NO-LOCK.
   DO WHILE AVAILABLE PRODUCT:
       IF NOT CAN-FIND(T-SELECTED WHERE T-SELECTED.T-Code = PRODUCT.Product NO-LOCK) THEN DO:
           CREATE T-SELECTED.
           ASSIGN T-SELECTED.T-Code = PRODUCT.Product
                  LI_NbrSelected  = LI_NbrSelected + 1.
      END.
      GET NEXT PROD-BRW NO-LOCK.
   END.
   OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Main-Frame 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
    FIND FIRST Product WHERE Product.TemplateCode = "AMI" NO-LOCK NO-ERROR.
    IF NOT AVAIL Product THEN RETURN "PRODUCT-ERROR".

    OPEN QUERY PROD-BRW
        FOR EACH PRODUCT WHERE Product.TemplateCode = "AMI"
                            OR Product.TemplateCode = "MFP"  NO-LOCK.

    ASSIGN PROD-BRW:TOOLTIP = "All Motor Products" .
    APPLY "VALUE-CHANGED" TO PROD-BRW.
    ASSIGN dTo:SCREEN-VALUE   = STRING(TODAY)
           dTo 
           LC_PIN             = "All"
           Cb_Currency:LIST-ITEMS   = "Control Currency,Local Currency"
           Cb_Currency:SCREEN-VALUE = "Control Currency"
           LC_Cur                   = "CC" 
           Li_PrintOpt              = 1 . /*Excel*/

    FIND LAST Sysenv  NO-LOCK NO-ERROR.
    IF NOT AVAIL Sysenv THEN RETURN "Error".
    ASSIGN LC_ControlCy = Sysenv.Budget_Cur
           LC_LocalCy   = "01" .
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Main-Frame 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAM iIncrementValue AS INT   NO-UNDO.

DO WITH FRAME Main-Frame:
   IF iIncrementValue = 0 THEN
      ASSIGN LC_STATUS   = "Wait..."
             PB_NRecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue.
      
   IF PB_NRecords MODULO 5 = 0 THEN DO:
      LC_STATUS = LC_STATUS + ">".
      DISPLAY LC_STATUS.
      IF LENGTH(LC_STATUS) > 35 THEN 
         LC_STATUS = "".
   END.
      
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData Main-Frame 
PROCEDURE ValidateData :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-FRAME :
    IF dTo = ? OR TRIM(dTo:SCREEN-VALUE) = "/  /" THEN DO:
        MESSAGE "Unknown Date!"
            VIEW-AS ALERT-BOX ERROR .
        RETURN "Error".
    END.

    IF dTo > TODAY THEN DO:
        MESSAGE "Invalid Date!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.

    FIND FIRST T-Selected NO-LOCK NO-ERROR.
    IF NOT AVAIL T-Selected  THEN DO:
       MESSAGE "No Product was Selected!" SKIP
                "Please Select Product(s) and Retry" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
        RETURN "ERROR".
    END.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

