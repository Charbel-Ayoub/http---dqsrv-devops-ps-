&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-GLDOCDET FOR ims.GLDOCDET.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------

         File: acc\gl\DocDet-u.w
  Description: edit DocDet Record
  Input Param: RECID
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}

/* Parameters Definitions ---                                           */
DEF INPUT PARAMETER LR_RECID   AS RECID  NO-UNDO.

/* Local Variable Definitions ---                                       */

DEF VAR LL_Cancel       AS LOG   NO-UNDO.
DEF VAR LC_OldGLNO      AS CHAR  NO-UNDO.
DEF VAR LI_OldPIN       AS INT   NO-UNDO.
DEF VAR LI_OldPINSeq    AS INT   NO-UNDO.
DEF VAR LC_OldCurCode   AS CHAR  NO-UNDO.
DEF VAR LC_OldOrgCur    AS CHAR  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS GLDOCDET.GL_No GLDOCDET.PIN GLDOCDET.PIN_Seq ~
GLDOCDET.Doc_Libelle GLDOCDET.Org_Cur GLDOCDET.OC_Amount GLDOCDET.FC_Amount ~
GLDOCDET.LC_Amount GLDOCDET.CC_Amount 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}GL_No ~{&FP2}GL_No ~{&FP3}~
 ~{&FP1}PIN ~{&FP2}PIN ~{&FP3}~
 ~{&FP1}PIN_Seq ~{&FP2}PIN_Seq ~{&FP3}~
 ~{&FP1}Doc_Libelle ~{&FP2}Doc_Libelle ~{&FP3}~
 ~{&FP1}Org_Cur ~{&FP2}Org_Cur ~{&FP3}~
 ~{&FP1}OC_Amount ~{&FP2}OC_Amount ~{&FP3}~
 ~{&FP1}FC_Amount ~{&FP2}FC_Amount ~{&FP3}~
 ~{&FP1}LC_Amount ~{&FP2}LC_Amount ~{&FP3}~
 ~{&FP1}CC_Amount ~{&FP2}CC_Amount ~{&FP3}
&Scoped-define ENABLED-TABLES GLDOCDET
&Scoped-define FIRST-ENABLED-TABLE GLDOCDET
&Scoped-Define ENABLED-OBJECTS IMAGE-1 Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS GLDOCDET.Fiscal_Year GLDOCDET.Station_No ~
GLDOCDET.Doc_No GLDOCDET.Doc_Seq GLDOCDET.Doc_Date GLDOCDET.Third_Party ~
GLDOCDET.GL_No CHART.GL_Desc GLDOCDET.PIN GLDOCDET.PIN_Seq ~
ACCOUNTS.Acc_Name GLDOCDET.Doc_Libelle GLDOCDET.Org_Cur GLDOCDET.OC_Amount ~
GLDOCDET.Cur_Code CURRENCY.Cur_Short GLDOCDET.FC_Amount GLDOCDET.LC_Amount ~
GLDOCDET.CC_Amount 
&Scoped-Define DISPLAYED-OBJECTS LC_OCy LC_LCNo LC_LCy LC_CCNo LC_CCy 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 GLDOCDET.GL_No GLDOCDET.PIN GLDOCDET.PIN_Seq ~
GLDOCDET.Doc_Libelle GLDOCDET.Org_Cur GLDOCDET.OC_Amount GLDOCDET.FC_Amount ~
GLDOCDET.LC_Amount GLDOCDET.CC_Amount 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 18.6 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK 
     LABEL "Save" 
     SIZE 18.6 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LC_CCNo AS CHARACTER FORMAT "X(256)":U 
     LABEL "C o n t r o l" 
     VIEW-AS FILL-IN 
     SIZE 6.6 BY 1
     BGCOLOR 3 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_CCy AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 12.2 BY 1
     BGCOLOR 3 FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LC_LCNo AS CHARACTER FORMAT "X(256)":U INITIAL "01" 
     LABEL "L o c a l" 
     VIEW-AS FILL-IN 
     SIZE 6.6 BY 1
     BGCOLOR 3 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_LCy AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 12.2 BY 1
     BGCOLOR 3 FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LC_OCy AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 12.2 BY 1
     BGCOLOR 3 FGCOLOR 0  NO-UNDO.

DEFINE IMAGE IMAGE-1
     FILENAME "adeicon\advisor":U
     SIZE 31 BY 7.71 TOOLTIP "Watch-it Pal...".

DEFINE RECTANGLE RECT-28
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 106 BY 11.48.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     GLDOCDET.Fiscal_Year AT ROW 1.24 COL 10.4 COLON-ALIGNED
          LABEL "Document"
          VIEW-AS FILL-IN 
          SIZE 10.2 BY 1
          BGCOLOR 1 FGCOLOR 14 
     GLDOCDET.Station_No AT ROW 1.24 COL 21 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 5.4 BY 1
          BGCOLOR 1 FGCOLOR 14 
     GLDOCDET.Doc_No AT ROW 1.24 COL 26.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 12.6 BY 1
          BGCOLOR 1 FGCOLOR 14 
     GLDOCDET.Doc_Seq AT ROW 1.24 COL 39.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 6.2 BY 1
          BGCOLOR 1 FGCOLOR 14 
     GLDOCDET.Doc_Date AT ROW 1.24 COL 59.2 COLON-ALIGNED
          LABEL "Dated"
          VIEW-AS FILL-IN 
          SIZE 16 BY 1
          BGCOLOR 1 FGCOLOR 14 
     GLDOCDET.Third_Party AT ROW 1.38 COL 94
          VIEW-AS TOGGLE-BOX
          SIZE 12.4 BY .81
     GLDOCDET.GL_No AT ROW 2.43 COL 10.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 20 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CHART.GL_Desc AT ROW 2.43 COL 30.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 73.6 BY 1
          BGCOLOR 1 FGCOLOR 15 
     GLDOCDET.PIN AT ROW 3.62 COL 10.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 13.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     GLDOCDET.PIN_Seq AT ROW 3.62 COL 24 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 6.4 BY 1
          BGCOLOR 15 FGCOLOR 1 
     ACCOUNTS.Acc_Name AT ROW 3.62 COL 30.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 73.6 BY 1
          BGCOLOR 1 FGCOLOR 15 
     GLDOCDET.Doc_Libelle AT ROW 5 COL 10.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Libelle" FORMAT "X(100)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 94 BY 1
          FGCOLOR 1 
     GLDOCDET.Org_Cur AT ROW 6.95 COL 55 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Operation"
          VIEW-AS FILL-IN NATIVE 
          SIZE 6.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_OCy AT ROW 6.95 COL 61.8 COLON-ALIGNED NO-LABEL
     GLDOCDET.OC_Amount AT ROW 6.95 COL 74.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 30 BY 1
          FGCOLOR 1 
     GLDOCDET.Cur_Code AT ROW 8.1 COL 55 COLON-ALIGNED
          LABEL "Account"
          VIEW-AS FILL-IN 
          SIZE 6.6 BY 1
          BGCOLOR 3 FGCOLOR 15 
     CURRENCY.Cur_Short AT ROW 8.1 COL 61.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 12.2 BY 1
          BGCOLOR 3 FGCOLOR 0 
     GLDOCDET.FC_Amount AT ROW 8.1 COL 74.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 30 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_LCNo AT ROW 9.29 COL 55 COLON-ALIGNED
     LC_LCy AT ROW 9.29 COL 61.8 COLON-ALIGNED NO-LABEL
     GLDOCDET.LC_Amount AT ROW 9.29 COL 74.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 30 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_CCNo AT ROW 10.48 COL 55 COLON-ALIGNED
     LC_CCy AT ROW 10.48 COL 61.8 COLON-ALIGNED NO-LABEL
     GLDOCDET.CC_Amount AT ROW 10.48 COL 74.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 30 BY 1
          BGCOLOR 15 FGCOLOR 1 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Dialog-Frame
     Btn_OK AT ROW 13.38 COL 87
     Btn_Cancel AT ROW 14.81 COL 87
     RECT-28 AT ROW 4.76 COL 1.6
     "Currency" VIEW-AS TEXT
          SIZE 9.2 BY .62 AT ROW 6.24 COL 63.8
     "Amount" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 6.24 COL 76.4
     IMAGE-1 AT ROW 6.48 COL 12
     SPACE(65.19) SKIP(2.28)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Edit Document Detail Record".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-GLDOCDET B "?" ? ims GLDOCDET
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN ACCOUNTS.Acc_Name IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GLDOCDET.CC_Amount IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN GLDOCDET.Cur_Code IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_Short IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GLDOCDET.Doc_Date IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN GLDOCDET.Doc_Libelle IN FRAME Dialog-Frame
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN GLDOCDET.Doc_No IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GLDOCDET.Doc_Seq IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GLDOCDET.FC_Amount IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN GLDOCDET.Fiscal_Year IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN CHART.GL_Desc IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GLDOCDET.GL_No IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN GLDOCDET.LC_Amount IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_CCNo IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CCy IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_LCNo IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_LCy IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_OCy IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GLDOCDET.OC_Amount IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN GLDOCDET.Org_Cur IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN GLDOCDET.PIN IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN GLDOCDET.PIN_Seq IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-28 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GLDOCDET.Station_No IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX GLDOCDET.Third_Party IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Dialog-Frame
/* Query rebuild information for DIALOG-BOX Dialog-Frame
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Dialog-Frame */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON END-ERROR OF FRAME Dialog-Frame /* Edit Document Detail Record */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Edit Document Detail Record */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Dialog-Frame
ON CHOOSE OF Btn_Cancel IN FRAME Dialog-Frame /* Cancel */
DO:
   LL_Cancel = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* Save */
DO:
   ASSIGN {&LIST-2}.
   RUN ControlDocument.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   LL_Cancel = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCDET.GL_No
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.GL_No Dialog-Frame
ON LEAVE OF GLDOCDET.GL_No IN FRAME Dialog-Frame /* G/L No. */
DO:
   ASSIGN GLDOCDET.GL_No.
   FIND CHART WHERE CHART.GL_NO = GLDOCDET.GL_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CHART THEN DO:
      MESSAGE "Invalid G/L No - Not Found in Chart!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   DISPLAY CHART.GL_Desc WITH FRAME Dialog-Frame.
   FIND LEDGER WHERE LEDGER.Fiscal_Year = STRING(YEAR(GLDOCDET.Doc_Date),"9999")
                 AND LEDGER.GL_No = GLDOCDET.GL_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE LEDGER THEN DO:
      MESSAGE "No Ledger Record was Found for Year of Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF CHART.Cur_Code <> GLDOCDET.Cur_Code THEN DO:
      ASSIGN GLDOCDET.Cur_Code = CHART.Cur_Code.
      FIND CURRENCY OF CHART NO-LOCK NO-ERROR.
      DISPLAY GLDOCDET.Cur_Code CURRENCY.Cur_Short 
         WITH FRAME Dialog-Frame.
      MESSAGE "Account C/Y has Changed from:" LC_OldCurCode "To:" GLDOCDET.Cur_Code SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
   IF CHART.GL_3rdParty THEN DO:
      ENABLE GLDOCDET.PIN GLDOCDET.PIN_Seq WITH FRAME Dialog-Frame.
      ASSIGN GLDOCDET.Third_Party = yes.
   END.
   ELSE DO:
      DISABLE GLDOCDET.PIN GLDOCDET.PIN_Seq WITH FRAME Dialog-Frame.
      ASSIGN GLDOCDET.Third_Party = no.
   END.
   DISPLAY GLDOCDET.Third_Party WITH FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCDET.Org_Cur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.Org_Cur Dialog-Frame
ON LEAVE OF GLDOCDET.Org_Cur IN FRAME Dialog-Frame /* Operation */
DO:
   ASSIGN GLDOCDET.Org_Cur.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCDET.PIN_Seq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.PIN_Seq Dialog-Frame
ON LEAVE OF GLDOCDET.PIN_Seq IN FRAME Dialog-Frame /* A/c No */
DO:
   ASSIGN GLDOCDET.PIN
          GLDOCDET.PIN_Seq.
   FIND ACCOUNTS WHERE ACCOUNTS.PIN = GLDOCDET.PIN
                   AND ACCOUNTS.PIN_Seq = GLDOCDET.PIN_Seq NO-LOCK NO-ERROR.
   IF NOT AVAILABLE ACCOUNTS THEN DO:
      MESSAGE "Invalid PIN A/c - Not Found in ACCOUNTS!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   FIND TPACCTF WHERE TPACCTF.Fiscal_Year = STRING(YEAR(GLDOCDET.Doc_Date),"9999")
                  AND TPACCTF.PIN = GLDOCDET.PIN 
                  AND TPACCTF.PIN_Seq = GLDOCDET.PIN_Seq NO-LOCK NO-ERROR.
   IF NOT AVAILABLE TPACCTF THEN DO:
      MESSAGE "No Accoount (TPACCTF) Record was Found for Year of Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   
   FIND CHART WHERE CHART.GL_NO = ACCOUNTS.GL_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CHART THEN DO:
      MESSAGE "Invalid G/L No - Not Found in Chart!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN GLDOCDET.GL_NO = ACCOUNTS.GL_NO.
   DISPLAY GLDOCDET.GL_NO ACCOUNTS.Acc_Name CHART.GL_Desc
      WITH FRAME Dialog-Frame.
   FIND LEDGER WHERE LEDGER.Fiscal_Year = STRING(YEAR(GLDOCDET.Doc_Date),"9999")
                 AND LEDGER.GL_No = GLDOCDET.GL_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE LEDGER THEN DO:
      MESSAGE "No Ledger Record was Found for Year of Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF CHART.Cur_Code <> GLDOCDET.Cur_Code THEN DO:
      ASSIGN GLDOCDET.Cur_Code = CHART.Cur_Code.
      FIND CURRENCY OF CHART NO-LOCK NO-ERROR.
      DISPLAY GLDOCDET.Cur_Code CURRENCY.Cur_Short 
         WITH FRAME Dialog-Frame.
      MESSAGE "Account C/Y has Changed from:" LC_OldCurCode "To:" GLDOCDET.Cur_Code SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */
IF NOT GL_DEVELOP THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
     IF NOT AVAILABLE SYSENV THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_CCy).
   ASSIGN LC_CCNo = SYSENV.Budget_Cur
          LC_CCy  = ENTRY(2, LC_CCy).
   FIND GLDOCDET WHERE RECID(GLDOCDET) = LR_RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
     IF NOT AVAILABLE GLDOCDET THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   FIND GLDOCHDR OF GLDOCDET NO-LOCK NO-ERROR.
     IF NOT GLDOCHDR.Posted THEN DO:
        MESSAGE "Available Only for Posted Documents!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
        UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
     END.
   FIND CHART OF GLDOCDET NO-LOCK NO-ERROR.
     IF NOT AVAILABLE CHART THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   IF GLDOCDET.Third_Party THEN DO:
      FIND ACCOUNTS OF GLDOCDET NO-LOCK NO-ERROR.
        IF NOT AVAILABLE ACCOUNTS THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   END.
   FIND CURRENCY OF CHART NO-LOCK NO-ERROR.
     IF NOT AVAILABLE CURRENCY THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN lib\GetCYDes.p (GLDOCDET.Org_Cur, no, OUTPUT LC_OCy).
   LC_OCy = ENTRY(2, LC_OCy).
   RUN lib\GetCYDes.p ("01", no, OUTPUT LC_LCy).
   LC_LCy = ENTRY(2, LC_LCy).

   ASSIGN LL_Cancel     = yes
          LC_OldGLNO    = GLDOCDET.GL_No
          LC_OldOrgCur  = GLDOCDET.Org_Cur
          LI_OldPIN     = GLDOCDET.PIN 
          LI_OldPINSeq  = GLDOCDET.PIN_Seq
          LC_OldCurCode = GLDOCDET.Cur_Code.
   RUN enable_UI.

   IF CHART.GL_3rdParty THEN DO:
      ENABLE GLDOCDET.PIN GLDOCDET.PIN_Seq WITH FRAME Dialog-Frame.
      ASSIGN GLDOCDET.Third_Party = yes.
   END.
   ELSE DO:
      DISABLE GLDOCDET.PIN GLDOCDET.PIN_Seq WITH FRAME Dialog-Frame.
      ASSIGN GLDOCDET.Third_Party = no.
   END.

   WAIT-FOR CHOOSE OF Btn_OK
         OR CHOOSE OF Btn_Cancel.
   IF LL_Cancel THEN DO:
      UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   END.
   FIND GLDOCDET WHERE RECID(GLDOCDET) = LR_RECID NO-LOCK NO-ERROR.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ControlDocument Dialog-Frame 
PROCEDURE ControlDocument :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Error   AS LOG  NO-UNDO.
DO WITH FRAME Dialog-Frame:
   LL_Error = no.
   IF GLDOCDET.Cur_Code = "01" THEN DO:
      IF GLDOCDET.LC_Amount <> GLDOCDET.FC_Amount THEN DO:
         MESSAGE "Local and A/c Amounts are Different!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         LL_Error = yes.
      END.
   END.
   IF GLDOCDET.Org_Cur = "01" THEN DO:
      IF ABSOLUTE(GLDOCDET.LC_Amount) <> ABSOLUTE(GLDOCDET.OC_Amount) THEN DO:
         MESSAGE "Local and Original C/Y Amounts are Different!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         LL_Error = yes.
      END.
   END.
   IF GLDOCDET.Org_Cur = GLDOCDET.Cur_Code THEN DO:
      IF ABSOLUTE(GLDOCDET.OC_Amount) <> ABSOLUTE(GLDOCDET.FC_Amount) THEN DO:
         MESSAGE "Account and Original C/Y Amounts are Different!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         LL_Error = yes.
      END.
   END.
   IF NOT LL_Error THEN DO:
      RUN UpdateDocHdr.
      IF RETURN-VALUE <> "" THEN LL_Error = yes.
   END.
END.
IF LL_Error THEN RETURN "ERROR".
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame _DEFAULT-DISABLE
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
  HIDE FRAME Dialog-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame _DEFAULT-ENABLE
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
  DISPLAY LC_OCy LC_LCNo LC_LCy LC_CCNo LC_CCy 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE ACCOUNTS THEN 
    DISPLAY ACCOUNTS.Acc_Name 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE CHART THEN 
    DISPLAY CHART.GL_Desc 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE CURRENCY THEN 
    DISPLAY CURRENCY.Cur_Short 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE GLDOCDET THEN 
    DISPLAY GLDOCDET.Fiscal_Year GLDOCDET.Station_No GLDOCDET.Doc_No 
          GLDOCDET.Doc_Seq GLDOCDET.Doc_Date GLDOCDET.Third_Party GLDOCDET.GL_No 
          GLDOCDET.PIN GLDOCDET.PIN_Seq GLDOCDET.Doc_Libelle GLDOCDET.Org_Cur 
          GLDOCDET.OC_Amount GLDOCDET.Cur_Code GLDOCDET.FC_Amount 
          GLDOCDET.LC_Amount GLDOCDET.CC_Amount 
      WITH FRAME Dialog-Frame.
  ENABLE GLDOCDET.GL_No GLDOCDET.PIN GLDOCDET.PIN_Seq GLDOCDET.Doc_Libelle 
         IMAGE-1 GLDOCDET.Org_Cur GLDOCDET.OC_Amount GLDOCDET.FC_Amount 
         GLDOCDET.LC_Amount GLDOCDET.CC_Amount Btn_OK Btn_Cancel 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateDocHdr Dialog-Frame 
PROCEDURE UpdateDocHdr :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_LCDebit    AS DEC  NO-UNDO.
DEF VAR LD_LCCredit   AS DEC  NO-UNDO.
DEF VAR LD_CCDebit    AS DEC  NO-UNDO.
DEF VAR LD_CCCredit   AS DEC  NO-UNDO.
DEF VAR LI_Details    AS INT  NO-UNDO.

DO WITH FRAME Dialog-Frame:
   ASSIGN LD_LCDebit = 0  LD_LCCredit = 0
          LD_CCDebit = 0  LD_CCCredit = 0  LI_Details= 0.
   FIND GLDOCHDR OF GLDOCDET EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE GLDOCHDR THEN RETURN "ERROR".
   FOR EACH B-GLDOCDET OF GLDOCHDR NO-LOCK:
       ASSIGN LI_Details = LI_Details + 1.
       IF B-GLDOCDET.LC_Amount < 0 THEN
          ASSIGN LD_LCDebit  = LD_LCDebit  - B-GLDOCDET.LC_Amount.
       ELSE
          ASSIGN LD_LCCredit = LD_LCCredit + B-GLDOCDET.LC_Amount.
       IF B-GLDOCDET.CC_Amount < 0 THEN
          ASSIGN LD_CCDebit  = LD_CCDebit  - B-GLDOCDET.CC_Amount.
       ELSE
          ASSIGN LD_CCCredit = LD_CCCredit + B-GLDOCDET.CC_Amount.
   END.
   ASSIGN GLDOCHDR.LC_Debit    = LD_LCDebit
          GLDOCHDR.LC_Credit   = LD_LCCredit
          GLDOCHDR.Nbr_Details = LI_Details.
   FIND GLDOCHDR OF GLDOCDET NO-LOCK NO-WAIT NO-ERROR.
   IF GLDOCHDR.LC_Debit <> GLDOCHDR.LC_Credit THEN DO:
      MESSAGE "      A T T E N T I O N !" SKIP(1)
              "Total  Debit/LC:" GLDOCHDR.LC_Debit SKIP
              "       DIFFERENT FROM" SKIP
              "Total Credit/LC:" GLDOCHDR.LC_Credit SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
   IF LD_CCDebit <> LD_CCCredit THEN DO:
      MESSAGE "      A T T E N T I O N !" SKIP(1)
              "Total  Debit/CC:" LD_CCDebit SKIP
              "       DIFFERENT FROM" SKIP
              "Total Credit/CC:" LD_CCCredit SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


