&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: Insur\ComAdjst.w
Description: Input Commission Adjustment
 Parameters: Input  BUFFER AGENTS Record
             Output PL_Cancel
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
{incl\sysvar.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF PARAMETER    BUFFER AGENTS FOR AGENTS.
DEF OUTPUT       PARAMETER PL_Cancel AS LOG  NO-UNDO.
&ELSE
FIND AGENTS WHERE AGENTS.Agt_Code = "B019" NO-LOCK NO-ERROR.
DEF VAR PL_Cancel AS LOG  INIT no       NO-UNDO.
&ENDIF

RUN util\SesSetup.p.

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Rate     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LI_LCDec    AS INT  NO-UNDO.
DEF VAR LI_CurDec   AS INT  NO-UNDO.
DEFINE VARIABLE LL_LNLCFLow AS LOGICAL    NO-UNDO.

DEF BUFFER B-COMADV FOR COMADV.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES AGENTS CHART

/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define FIELDS-IN-QUERY-Main-Dlg AGENTS.Agt_Code AGENTS.PIN ~
AGENTS.Agt_Status AGENTS.Agt_Tax 
&Scoped-define ENABLED-FIELDS-IN-QUERY-Main-Dlg AGENTS.Agt_Status ~
AGENTS.Agt_Tax 
&Scoped-define ENABLED-TABLES-IN-QUERY-Main-Dlg AGENTS
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-Main-Dlg AGENTS
&Scoped-define QUERY-STRING-Main-Dlg FOR EACH AGENTS SHARE-LOCK, ~
      EACH CHART WHERE TRUE /* Join to AGENTS incomplete */ SHARE-LOCK
&Scoped-define OPEN-QUERY-Main-Dlg OPEN QUERY Main-Dlg FOR EACH AGENTS SHARE-LOCK, ~
      EACH CHART WHERE TRUE /* Join to AGENTS incomplete */ SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-Main-Dlg AGENTS CHART
&Scoped-define FIRST-TABLE-IN-QUERY-Main-Dlg AGENTS
&Scoped-define SECOND-TABLE-IN-QUERY-Main-Dlg CHART


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS AGENTS.Agt_Status AGENTS.Agt_Tax 
&Scoped-define ENABLED-TABLES AGENTS
&Scoped-define FIRST-ENABLED-TABLE AGENTS
&Scoped-Define ENABLED-OBJECTS LC_AdjSign CB_Type LC_AdjDetails LC_GLNo ~
LC_Cur_Code LD_FC_Advance Btn_OK Btn_Cancel Btn_Help RECT-4 
&Scoped-Define DISPLAYED-FIELDS AGENTS.Agt_Code AGENTS.PIN ~
AGENTS.Agt_Status AGENTS.Agt_Tax 
&Scoped-define DISPLAYED-TABLES AGENTS
&Scoped-define FIRST-DISPLAYED-TABLE AGENTS
&Scoped-Define DISPLAYED-OBJECTS LC_AgtName LC_AgtType LC_AdjSign ~
LC_AgtArea LI_AdvSerNo LD_Today CB_Type LC_AdjDetails LC_GLNo LC_GLDesc ~
LI_DueMonth LI_DueYear LC_CYDesc LC_Cur_Code LC_CYLong LD_FC_Advance 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LC_AdjSign CB_Type LC_AdjDetails LC_GLNo LI_DueYear ~
LC_Cur_Code LD_FC_Advance 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 14.8 BY 1.14 TOOLTIP "Cancel Transaction"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_Help DEFAULT 
     LABEL "&Help":L 
     SIZE 14.8 BY 1.14 TOOLTIP "Get Help"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "Save":L 
     SIZE 14.8 BY 1.14 TOOLTIP "Save Transaction"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE CB_Type AS CHARACTER FORMAT "X(256)":U 
     LABEL "Adj. Type" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEM-PAIRS "Life","L",
                     "Non Life","N"
     DROP-DOWN-LIST
     SIZE 21.8 BY 1 TOOLTIP "Choose a type [Life/Non Life] for the Adjustment"
     BGCOLOR 14 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LC_AdjDetails AS CHARACTER FORMAT "X(50)" 
     LABEL "&Details" 
     VIEW-AS FILL-IN 
     SIZE 78.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LC_AgtArea AS CHARACTER FORMAT "X(256)":U 
     LABEL "Area" 
     VIEW-AS FILL-IN 
     SIZE 35 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgtName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 67.4 BY 1.05
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgtType AS CHARACTER FORMAT "X(256)":U 
     LABEL "Type" 
     VIEW-AS FILL-IN 
     SIZE 35 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Cur_Code AS CHARACTER FORMAT "99" 
     LABEL "&Currency" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LC_CYDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 11 BY 1.05
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LC_CYLong AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 45 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_GLDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 63.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_GLNo AS CHARACTER FORMAT "X(11)" 
     LABEL "CREDIT G/L No" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_FC_Advance AS DECIMAL FORMAT ">>>,>>>,>>9.99<" INITIAL 0 
     LABEL "&Amount" 
     VIEW-AS FILL-IN 
     SIZE 21.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999" 
     LABEL "Dated" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 4 .

DEFINE VARIABLE LI_AdvSerNo AS INTEGER FORMAT ">>>,>>>,>>>" INITIAL 0 
     LABEL "Serial No" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LI_DueMonth AS INTEGER FORMAT "99" INITIAL 0 
     LABEL "&Bordereau of" 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 9 .

DEFINE VARIABLE LI_DueYear AS INTEGER FORMAT "9999" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1.05
     BGCOLOR 15 FGCOLOR 9 .

DEFINE VARIABLE LC_AdjSign AS CHARACTER INITIAL "2" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&We Pay the Agent", "1",
"the Agent &Pays us", "2"
     SIZE 28.4 BY 2 TOOLTIP "Who is Paying?"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 107.8 BY 5.14.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 107.8 BY 7.95.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 36.4 BY 2.62.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Main-Dlg FOR 
      AGENTS, 
      CHART SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     AGENTS.Agt_Code AT ROW 1.48 COL 8.6 COLON-ALIGNED
          LABEL "Agent"
          VIEW-AS FILL-IN 
          SIZE 9.6 BY 1.05
          BGCOLOR 1 FGCOLOR 14 
     LC_AgtName AT ROW 1.48 COL 18.6 COLON-ALIGNED NO-LABEL
     AGENTS.PIN AT ROW 1.48 COL 92.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          BGCOLOR 1 FGCOLOR 14 
     AGENTS.Agt_Status AT ROW 2.71 COL 20.6
          VIEW-AS TOGGLE-BOX
          SIZE 15.4 BY .95
          FGCOLOR 4 FONT 23
     AGENTS.Agt_Tax AT ROW 2.71 COL 68
          VIEW-AS TOGGLE-BOX
          SIZE 20 BY .95
          FGCOLOR 4 FONT 23
     LC_AgtType AT ROW 3.95 COL 18.6 COLON-ALIGNED
     LC_AdjSign AT ROW 3.95 COL 68 HELP
          "Select Option" NO-LABEL
     LC_AgtArea AT ROW 5.05 COL 18.6 COLON-ALIGNED
     LI_AdvSerNo AT ROW 6.67 COL 18.6 COLON-ALIGNED
     LD_Today AT ROW 6.67 COL 83 COLON-ALIGNED HELP
          "Operation Date" DEBLANK  AUTO-RETURN 
     CB_Type AT ROW 7.67 COL 18.6 COLON-ALIGNED
     LC_AdjDetails AT ROW 8.86 COL 18.6 COLON-ALIGNED HELP
          "Adjustment Details (Reason)" DEBLANK  AUTO-RETURN 
     LC_GLNo AT ROW 10.1 COL 18.6 COLON-ALIGNED HELP
          "General Ledger Account No." DEBLANK  AUTO-RETURN 
     LC_GLDesc AT ROW 10.1 COL 33.4 COLON-ALIGNED NO-LABEL
     LI_DueMonth AT ROW 11.57 COL 18.6 COLON-ALIGNED HELP
          "Repayment Month"
     LI_DueYear AT ROW 11.57 COL 25 COLON-ALIGNED HELP
          "Repayment Year" NO-LABEL
     LC_CYDesc AT ROW 11.86 COL 83 COLON-ALIGNED NO-LABEL
     LC_Cur_Code AT ROW 12.95 COL 18.6 COLON-ALIGNED HELP
          "Currency Code" DEBLANK  AUTO-RETURN 
     LC_CYLong AT ROW 12.95 COL 25 COLON-ALIGNED NO-LABEL
     LD_FC_Advance AT ROW 12.95 COL 83 COLON-ALIGNED HELP
          "Advance Amount in Currency" AUTO-RETURN 
     Btn_OK AT ROW 14.57 COL 34
     Btn_Cancel AT ROW 14.57 COL 56.8
     Btn_Help AT ROW 14.57 COL 94.8 HELP
          "Get Help about Process"
     RECT-3 AT ROW 6.48 COL 1.8
     RECT-2 AT ROW 1.19 COL 1.8
     RECT-4 AT ROW 11.67 COL 73.2
     SPACE(0.99) SKIP(1.65)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN AGENTS.Agt_Code IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL                                                  */
ASSIGN 
       Btn_Help:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "COMADJ-FORM".

/* SETTINGS FOR COMBO-BOX CB_Type IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_AdjDetails IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR RADIO-SET LC_AdjSign IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_AgtArea IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_AgtName IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_AgtType IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Cur_Code IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_CYDesc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CYLong IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_GLDesc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_GLNo IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_FC_Advance IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_AdvSerNo IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_DueMonth IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_DueYear IN FRAME Main-Dlg
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN AGENTS.PIN IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _TblList          = "ims.AGENTS,ims.CHART WHERE ims.AGENTS ..."
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg
DO:
  APPLY "CHOOSE" TO Btn_Cancel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg
DO:
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   ASSIGN PL_Cancel = no.
   RUN CreateRecord.
   IF RETURN-VALUE = "ERROR" THEN 
      ASSIGN PL_Cancel = yes.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PL_Cancel.
  &ENDIF
   RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME AGENTS.Agt_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.Agt_Status Main-Dlg
ON VALUE-CHANGED OF AGENTS.Agt_Status IN FRAME Main-Dlg /* Stopped */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME AGENTS.Agt_Tax
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.Agt_Tax Main-Dlg
ON VALUE-CHANGED OF AGENTS.Agt_Tax IN FRAME Main-Dlg /* Deduce Tax */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
  ASSIGN PL_Cancel = yes.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PL_Cancel.
  &ENDIF
   RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Help Main-Dlg
ON CHOOSE OF Btn_Help IN FRAME Main-Dlg /* Help */
OR HELP OF FRAME {&FRAME-NAME}
DO:
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Dlg
ON CHOOSE OF Btn_OK IN FRAME Main-Dlg /* Save */
DO:
   /*
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   RUN CreateRecord.
   IF RETURN-VALUE = "ERROR" THEN 
      ASSIGN PL_Cancel = yes.
   */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Type Main-Dlg
ON LEAVE OF CB_Type IN FRAME Main-Dlg /* Adj. Type */
DO:
  IF cb_type = "" THEN RETURN NO-APPLY .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Type Main-Dlg
ON VALUE-CHANGED OF CB_Type IN FRAME Main-Dlg /* Adj. Type */
DO:
  ASSIGN {&self-name} .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_AdjDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_AdjDetails Main-Dlg
ON LEAVE OF LC_AdjDetails IN FRAME Main-Dlg /* Details */
DO:
   ASSIGN LC_AdjDetails = REPLACE(LC_AdjDetails:SCREEN-VALUE, "|", "/")
          LC_AdjDetails:SCREEN-VALUE = LC_AdjDetails.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_AdjSign
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_AdjSign Main-Dlg
ON VALUE-CHANGED OF LC_AdjSign IN FRAME Main-Dlg
DO:
   ASSIGN LC_AdjSign.
   IF LC_AdjSign = "1" THEN 
      LC_GLNo:LABEL = "DEBIT G/L No".
   ELSE
      LC_GLNo:LABEL = "CREDIT G/L No".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Cur_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Cur_Code Main-Dlg
ON HELP OF LC_Cur_Code IN FRAME Main-Dlg /* Currency */
DO:
   LC_Work = "".
   RUN help\Cur_Code.w(False, INPUT-OUTPUT LC_WORK).
   IF LC_WORK <> "" THEN DO:
      ASSIGN LC_Cur_Code:SCREEN-VALUE = ENTRY(1,LC_WORK)
             LC_CYLong:SCREEN-VALUE   = ENTRY(2,LC_WORK).   
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Cur_Code Main-Dlg
ON LEAVE OF LC_Cur_Code IN FRAME Main-Dlg /* Currency */
DO:
   ASSIGN LC_Cur_Code.
   RUN lib\GetCYDes.p (LC_Cur_Code, no, OUTPUT LC_WORK).
   ASSIGN LC_CYLong = ENTRY(1, LC_Work)
          LC_CYDesc = ENTRY(2, LC_Work)
          LI_CurDec = INTEGER(ENTRY(3, LC_Work))
          LD_Date   = DATE(ENTRY(4,LC_Work)).
   DISPLAY LC_CYLong
           LC_CYDesc
      WITH FRAME {&FRAME-NAME}.
   IF LD_Date < TODAY THEN DO:
      MESSAGE "C/Y Rates were Last Updated on " + STRING(LD_Date,"99/99/9999") SKIP
              "Operation will not be Completed!"
         VIEW-AS ALERT-BOX WARNING.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_GLNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GLNo Main-Dlg
ON HELP OF LC_GLNo IN FRAME Main-Dlg /* CREDIT G/L No */
DO:
   LC_Work = "".
   RUN help\Chart-d.w(False, INPUT-OUTPUT LC_WORK).
   IF LC_WORK <> "" THEN DO:
      ASSIGN LC_GLNo:SCREEN-VALUE = STRING(ENTRY(1,LC_WORK),"99-999-99.9")
             LC_GLDesc:SCREEN-VALUE  = ENTRY(2,LC_WORK).   
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GLNo Main-Dlg
ON LEAVE OF LC_GLNo IN FRAME Main-Dlg /* CREDIT G/L No */
DO:
   ASSIGN {&SELF-NAME}.
   RUN CheckGL.
   IF RETURN-VALUE = "NOT-FOUND" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FC_Advance
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FC_Advance Main-Dlg
ON LEAVE OF LD_FC_Advance IN FRAME Main-Dlg /* Amount */
DO:
   ASSIGN LD_FC_Advance
          LD_FC_Advance = ROUND(LD_FC_Advance, LI_CurDec).
   /*DISPLAY LD_FC_Advance WITH FRAME MAIN-FRAME. */
   DISPLAY LD_FC_Advance WITH FRAME Main-Dlg .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN lib\GetAName.p (AGENTS.Agt_Code, no, Output LC_AgtName).
   RUN lib\GetFull.p  ("Agent Type", AGENTS.Agt_Type, "0", no, OUTPUT LC_AgtType).
   RUN lib\GetFull.p  ("Agent Area", AGENTS.Agt_Area, "0", no, OUTPUT LC_AgtArea).
   RUN lib\SysParam.p ("_SYSTEM.INI", "LNLCFLOW", OUTPUT LC_Work).
   IF RETURN-VALUE <> "" THEN LL_LNLCFLow = NO.
   ELSE LL_LNLCFLow = (LC_Work = "yes").
   FIND LAST B-COMADV NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-COMADV THEN
      ASSIGN LI_Work = 1.
   ELSE
      ASSIGN LI_Work = B-COMADV.AdvSerNo + 1.
   RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
    IF RETURN-VALUE = "ERROR" THEN RETURN "NO-LC-CY".
   ASSIGN LI_LCDec = INTEGER(ENTRY(3,LC_Work))
          FRAME Main-Dlg:TITLE = "Creating Commission Adjustment Record"
          LC_AdjDetails        = ""
          LC_Cur_Code          = ""
          LC_CYDesc            = ""
          LC_CYLong            = ""
          LD_FC_Advance        = 0.00
          LD_Today             = TODAY
          LI_AdvSerNo          = LI_Work
          LI_DueMonth          = MONTH(TODAY)
          LI_DueYear           = YEAR(TODAY).
   RUN enable_UI.
   IF NOT LL_LNLCFLow  THEN 
      CB_Type:HIDDEN = TRUE  .

   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckGL Main-Dlg 
PROCEDURE CheckGL :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   ASSIGN LC_GLNO
          LC_GLNO = REPLACE(LC_GLNO, "-", "")
          LC_GLNO = REPLACE(LC_GLNO, ".", "").
   FIND CHART WHERE CHART.GL_No = LC_GLNO NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CHART THEN DO:
      MESSAGE "Invalid G/L Account!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   LC_GLDesc = CHART.GL_Desc.
   DISPLAY LC_GLDesc WITH FRAME Main-Dlg.
   IF NOT CHART.GL_Detail THEN DO:
      MESSAGE "G/L No must be a Detail A/c!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF CHART.Cur_Code <> "01" THEN DO:
      MESSAGE "G/L No must be in Local C/Y!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateRecord Main-Dlg 
PROCEDURE CreateRecord :
/* -----------------------------------------------------------
     Purpose:     
-------------------------------------------------------------*/
DEF VAR LC_LogMsg     AS CHAR         NO-UNDO.

DO TRANSACTION
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME Main-Dlg:
   FIND LAST B-COMADV EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-COMADV THEN
      ASSIGN LI_Work = 1.
   ELSE
      ASSIGN LI_Work = B-COMADV.AdvSerNo + 1.
   CREATE COMADV.
   ASSIGN COMADV.AdvSerNo    = LI_Work
          COMADV.Agt_Code    = AGENTS.Agt_Code
          COMADV.AdjDetails  = LC_AdjDetails + "|" + LC_GLNO + IF LL_LNLCFLow THEN  "|" + CB_Type ELSE "" 
          COMADV.AdvDate     = TODAY
          COMADV.RecType     = "1"    /* Adjustment */
          COMADV.AdvStatus   = "U"
          COMADV.Cur_Code    = LC_Cur_Code
          COMADV.DueMonth    = LI_DueMonth
          COMADV.DueYear     = LI_DueYear
          COMADV.FC_Advance  = (IF LC_AdjSign = "1" 
                                   THEN LD_FC_Advance
                                   ELSE - LD_FC_Advance)
          COMADV.LC_Advance  = ROUND(COMADV.FC_Advance * LD_Rate, LI_LCDec).

   CREATE COMFILE.
   ASSIGN COMFILE.Agt_Code    = COMADV.Agt_Code
          COMFILE.ComValue    = (COMADV.DueYear * 100) + COMADV.DueMonth
          COMFILE.Cur_Code    = COMADV.Cur_Code
          COMFILE.RecType     = "3"    /* Adjustment */
          COMFILE.ComSerNo    = COMADV.AdvSerNo
          COMFILE.ComStatus   = "U"
          COMFILE.FC_ComAmt   = COMADV.FC_Advance
          COMFILE.LC_ComAmt   = COMADV.LC_Advance
          COMFILE.FC_Discount = 0.00
          COMFILE.LC_Discount = 0.00
          COMFILE.ComRate     = 0.00
          COMFILE.OvrRate     = 0.00
          COMFILE.IntRate     = 0.00
          COMFILE.AppliedRate = 0.00
          COMFILE.PolYear     = -1
          COMFILE.PolDuration = 0
          COMFILE.ComType     = ""
          COMFILE.SrcAgt      = COMADV.Agt_Code.

   ASSIGN LC_LogMsg = "Adjustment/Com. for (" + AGENTS.Agt_Code + ") Amount: " +
                      LC_CYDesc + " " + Trim(String(LD_FC_Advance,">>>>>>>>9.99<")) + 
                      " Value: " + STRING(COMADV.DueMonth,"99") + "/" + STRING(COMADV.DueYear,"9999") + 
                      " Details: " + REPLACE(LC_AdjDetails, ",", " ") + 
                      " G/L:" + STRING(LC_GLNO,"99-999-99.9").
   RUN DBSysLog IN DQ-LIB1 ("ACC", "ADJUST-COM", 20, LC_LogMsg).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg  _DEFAULT-DISABLE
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
  HIDE FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg  _DEFAULT-ENABLE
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
  DISPLAY LC_AgtName LC_AgtType LC_AdjSign LC_AgtArea LI_AdvSerNo LD_Today 
          CB_Type LC_AdjDetails LC_GLNo LC_GLDesc LI_DueMonth LI_DueYear 
          LC_CYDesc LC_Cur_Code LC_CYLong LD_FC_Advance 
      WITH FRAME Main-Dlg.
  IF AVAILABLE AGENTS THEN 
    DISPLAY AGENTS.Agt_Code AGENTS.PIN AGENTS.Agt_Status AGENTS.Agt_Tax 
      WITH FRAME Main-Dlg.
  ENABLE AGENTS.Agt_Status AGENTS.Agt_Tax LC_AdjSign CB_Type LC_AdjDetails 
         LC_GLNo LC_Cur_Code LD_FC_Advance Btn_OK Btn_Cancel Btn_Help RECT-4 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData Main-Dlg 
PROCEDURE ValidateData :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LL_OK     AS LOG   NO-UNDO.
DEF VAR LC_Errors AS CHAR  NO-UNDO.
DEF VAR LC_CRLF   AS CHAR  NO-UNDO.

DO WITH FRAME Main-Dlg:  
   ASSIGN LC_CRLF   = chr(13) + chr(10)
          LL_OK     = yes
          LC_Errors = ""
          {&LIST-2}.
   
   /* Validate Entered Data */
   
   IF LC_AdjDetails = "" THEN 
      ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- Details Description is Mandatory"
             LL_OK     = no.

   RUN lib\GetCYDes.p (LC_Cur_Code, no, OUTPUT LC_Work).
   IF RETURN-VALUE = "ERROR" THEN
      ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- Invalid Currency Code"
             LL_OK     = no.
   ELSE DO:
      RUN lib\GetCYRat.p (TODAY, LC_Cur_Code, OUTPUT LD_Rate).
      IF RETURN-VALUE = "ERROR" THEN 
         ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- C/Y Rates are not up-to-date"
                LL_OK     = no.
   END.

   IF LD_FC_Advance = 0 THEN 
      ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- Adjustment Amount is NIL"
             LL_OK     = no.
   RUN CheckGL.
   IF RETURN-VALUE <> "" THEN
      ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- Invalid G/L Account no."
             LL_OK = no.
   IF CB_Type  = "" AND LL_LNLCFLow THEN 
      ASSIGN LC_Errors = LC_Errors + LC_CRLF + "- Adjustment Type Life/Non Life Should be Specified"
             LL_OK     = no.

   IF NOT LL_OK THEN DO:
      ASSIGN LC_ERRORS = SUBSTR(LC_Errors,3).
      MESSAGE LC_Errors
         VIEW-AS ALERT-BOX ERROR
        TITLE "Please Correct Error(s) and Retry".
      RETURN "ERROR".
   END.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

