&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\claims\BurnCost.w
  Description: Medical Burning Cost Analysis
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&ELSE
{incl\UIBisRUN.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LC_CCDesc   AS CHAR NO-UNDO.
DEF VAR LC_CCShort  AS CHAR NO-UNDO.
DEF VAR iCur        AS INT  NO-UNDO.

DEF VAR LL_Stopped  AS LOG  NO-UNDO.
DEF VAR cMedicalJournal AS CHAR NO-UNDO.

DEF VAR LC_CCCur    AS CHAR NO-UNDO.
DEF VAR LD_CYRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CCRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CurRate  AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LI_CCDec    AS INT  NO-UNDO.

DEF VAR LD_FromDate AS DATE  NO-UNDO.
DEF VAR LD_ToDate   AS DATE  NO-UNDO.
DEF VAR LC_Note     AS CHAR  NO-UNDO.
DEF VAR LC_Scope    AS CHAR  NO-UNDO.
DEF VAR cReceived   AS CHAR  NO-UNDO.
DEF VAR dReceived   AS DATE  NO-UNDO.
DEF VAR iStarted    AS INT   NO-UNDO.

DEF VAR cString       AS CHAR  NO-UNDO.

DEF VAR LL_Skip       AS LOG   NO-UNDO.

DEF VAR cGroupBusList AS CHAR  NO-UNDO.
DEF VAR cIndivBusList AS CHAR  NO-UNDO.
DEF VAR cBothBusList  AS CHAR  NO-UNDO.
DEF VAR cBusScope     AS CHAR  NO-UNDO.

DEF VAR i             AS INT   NO-UNDO. 
DEF VAR j             AS INT   NO-UNDO. 
DEF VAR iYear         AS INT   NO-UNDO. 
DEF VAR nRead         AS INT   NO-UNDO. 
DEF VAR oYear         AS INT   NO-UNDO. 
DEF VAR oMonth        AS INT   NO-UNDO. 

DEF VAR dIBNRNbr        AS INT  NO-UNDO. 
DEF VAR dIBNRClaims     AS DEC  NO-UNDO. 
DEF VAR dOSNbr          AS INT  NO-UNDO. 
DEF VAR dOSClaims       AS DEC  NO-UNDO. 
DEF VAR iStillInNbr     AS INT  NO-UNDO.
DEF VAR dStillInClaims  AS DEC  NO-UNDO.
DEF VAR iTotPaidNbr     AS INT  NO-UNDO.
DEF VAR dTotPaidAmt     AS DEC  NO-UNDO.
DEF VAR iMonthPaidNbr   AS INT  NO-UNDO.
DEF VAR dMonthPaidAmt   AS DEC  NO-UNDO.
DEF VAR iHCPPaidNbr     AS INT  NO-UNDO.
DEF VAR dHCPPaidAmt     AS DEC  NO-UNDO.

DEF VAR cFileName    AS CHAR NO-UNDO.
DEF VAR iXLSNRec     AS INT  NO-UNDO.

{incl\ExcelDef.i}

DEF VAR LC_Files    AS CHAR NO-UNDO.
DEF VAR iXNRec      AS INT  NO-UNDO.

DEF STREAM X-STREAM.

DEF TEMP-TABLE T-CLMREP
    FIELD OccYear    AS INT  LABEL "Year" FORMAT "9999"
    FIELD OccMonth   AS INT  LABEL "Month" FORMAT "99"
    FIELD NbrClaims  AS INT  LABEL "#Claims" FORMAT ">>>,>>9" EXTENT 12 
    FIELD NetClaims  AS DEC  LABEL "Net Claim /CC"  FORMAT ">>>,>>>,>>>,>>9.99<" EXTENT 12 
    FIELD NbrPaid    AS INT  LABEL "#Claims" FORMAT ">>>,>>9" EXTENT 12 
    FIELD PaidClaims AS DEC  LABEL "Paid Claim /CC" FORMAT ">>>,>>>,>>>,>>9.99<" EXTENT 12 
    FIELD NbrOS      AS INT  LABEL "#Claims" FORMAT ">>>,>>9" EXTENT 12 
    FIELD OSClaims   AS DEC  LABEL "Paid Claim /CC" FORMAT ">>>,>>>,>>>,>>9.99<" EXTENT 12 
    INDEX T-CLMREP OccMonth DESCENDING OccYear ASCENDING.

DEF STREAM Z-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LD_RepDate RB_Scope RB_Unpaid RB_ClaimAmount ~
B_Help B_Done 
&Scoped-Define DISPLAYED-OBJECTS LD_RepDate RB_Scope RB_Unpaid ~
RB_ClaimAmount LL_AllHCP RB_Status RB_PrintWhat 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 B_Stop 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24 TOOLTIP "Close Process"
     BGCOLOR 8 .

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "Help" 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24 TOOLTIP "Print Results".

DEFINE BUTTON B_Start 
     IMAGE-UP FILE "icons\run-u":U
     IMAGE-DOWN FILE "icons\run-d":U
     IMAGE-INSENSITIVE FILE "icons\run-i":U
     LABEL "Run" 
     SIZE 7.2 BY 1.62 TOOLTIP "Start Processing".

DEFINE BUTTON B_Stop 
     IMAGE-UP FILE "icons\stop-u":U
     IMAGE-DOWN FILE "icons\stop-d":U
     LABEL "Stop" 
     SIZE 7.2 BY 1.62 TOOLTIP "Stop Processing".

DEFINE VARIABLE cEnded AS CHARACTER FORMAT "X(10)":U 
     LABEL "Ended at" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 0 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE cHCPName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 63.6 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cMsg1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
      VIEW-AS TEXT 
     SIZE 76.2 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cMsg2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
      VIEW-AS TEXT 
     SIZE 76.2 BY .62
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE cStarted AS CHARACTER FORMAT "X(10)":U 
     LABEL "Started at" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 0 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE cTime AS CHARACTER FORMAT "X(10)":U 
     LABEL "Time" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 0 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE iHCPPin AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "H/CP Pin" 
     VIEW-AS FILL-IN 
     SIZE 12.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_RepDate AS DATE FORMAT "99/99/9999":U 
     LABEL "Analyze Claims as at" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE nClaims AS INTEGER FORMAT ">>>,>>>":U INITIAL 0 
     LABEL "#Claims" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 0 FGCOLOR 11 FONT 8 NO-UNDO.

DEFINE VARIABLE RB_ClaimAmount AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "(a) = Net Claim Amount", "1",
"(b) = (a) + Claim Fees", "2",
"(c) = (b) - Recovered Amount", "3"
     SIZE 31.8 BY 2.71 TOOLTIP "How to Compute Claim Amounts"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE RB_PrintWhat AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Amounts", "1",
"Numbers", "2"
     SIZE 13 BY 1.76 TOOLTIP "Select what to Print"
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE RB_Scope AS CHARACTER INITIAL "A" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Business", "A",
"Group Business", "G",
"Individual Business", "I",
"Other Business", "O"
     SIZE 22.4 BY 2.86
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE RB_Status AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Claims", "1",
"Paid Claims", "2",
"Outstanding Claims", "3"
     SIZE 22 BY 3.05 TOOLTIP "Select what to Print"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE RB_Unpaid AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Paid", "1",
"Outstanding", "2"
     SIZE 15.8 BY 2.1 TOOLTIP "How to consider Released but Still Unpaid Claims"
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27.8 BY 4.91.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 25.6 BY 7.1.

DEFINE RECTANGLE RECT-12
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.8 BY 3.91.

DEFINE RECTANGLE RECT-13
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27.8 BY 3.29.

DEFINE RECTANGLE RECT-146
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 88.4 BY 1.81.

DEFINE RECTANGLE RECT-147
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 40.4 BY 1.52.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.6 BY 1.52.

DEFINE VARIABLE LL_AllHCP AS LOGICAL INITIAL yes 
     LABEL "ALL H/C Providers" 
     VIEW-AS TOGGLE-BOX
     SIZE 22.4 BY .81 TOOLTIP "Check to Analyze Only One H/C Provider Bills"
     FGCOLOR 4  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LD_RepDate AT ROW 1.43 COL 25.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     RB_Scope AT ROW 3.67 COL 29.6 NO-LABEL
     RB_Unpaid AT ROW 3.67 COL 65.2 NO-LABEL
     RB_ClaimAmount AT ROW 7.33 COL 29.6 NO-LABEL
     LL_AllHCP AT ROW 9.81 COL 3.4
     iHCPPin AT ROW 10.71 COL 11.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     RB_Status AT ROW 3.67 COL 4.6 NO-LABEL
     RB_PrintWhat AT ROW 6.62 COL 8.4 NO-LABEL
     B_Start AT ROW 1.1 COL 43.4
     B_Stop AT ROW 1.1 COL 55.8
     B_Print AT ROW 1.29 COL 72.4
     B_Help AT ROW 1.29 COL 78.4
     B_Done AT ROW 1.29 COL 84.2
     cHCPName AT ROW 10.71 COL 24.2 COLON-ALIGNED NO-LABEL
     nClaims AT ROW 7.24 COL 73.8 COLON-ALIGNED
     cStarted AT ROW 8.1 COL 73.8 COLON-ALIGNED
     cEnded AT ROW 8.76 COL 73.8 COLON-ALIGNED
     cTime AT ROW 9.38 COL 73.8 COLON-ALIGNED
     cMsg1 AT ROW 12.1 COL 11.6 COLON-ALIGNED
     cMsg2 AT ROW 12.76 COL 11.6 COLON-ALIGNED
     RECT-10 AT ROW 3.14 COL 62.6
     RECT-11 AT ROW 3.14 COL 2
     RECT-12 AT ROW 3.14 COL 27.2
     RECT-13 AT ROW 6.95 COL 62.6
     RECT-146 AT ROW 10.14 COL 2
     RECT-147 AT ROW 1.14 COL 2
     RECT-9 AT ROW 1.14 COL 71.8
     " Print" VIEW-AS TEXT
          SIZE 6 BY .62 AT ROW 2.86 COL 3.4
     " Scope of Analysis" VIEW-AS TEXT
          SIZE 18.6 BY .62 AT ROW 2.86 COL 28.6
     " Consider Unpaid Claims" VIEW-AS TEXT
          SIZE 23.8 BY .62 AT ROW 2.86 COL 64
     " Compute Claim Amount as" VIEW-AS TEXT
          SIZE 26 BY .62 AT ROW 6.62 COL 28.6
     SPACE(36.79) SKIP(6.27)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Medical Claims Received Report".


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
   Custom                                                               */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "MCLRECV-MAIN".

/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Start IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Stop IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
ASSIGN 
       B_Stop:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cEnded IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cEnded:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cHCPName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cHCPName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cMsg1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cMsg1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cMsg2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cMsg2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cStarted IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cStarted:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cTime IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cTime:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN iHCPPin IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       iHCPPin:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_AllHCP IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN nClaims IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR RADIO-SET RB_PrintWhat IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET RB_Status IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-10 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-11 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-12 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-13 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-146 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-147 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Medical Claims Received Report */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Medical Claims Received Report */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-FRAME
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
   RUN CallHelp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print MAIN-FRAME
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN ExportToExcel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Start
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Start MAIN-FRAME
ON CHOOSE OF B_Start IN FRAME MAIN-FRAME /* Run */
DO:
   RUN ProcessLogic.
   ASSIGN B_Print:SENSITIVE = CAN-FIND(FIRST T-CLMREP NO-LOCK)
          LD_RepDate:SENSITIVE = yes
          RB_Status:SENSITIVE = B_Print:SENSITIVE
          RB_PrintWhat:SENSITIVE = B_Print:SENSITIVE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Stop
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Stop MAIN-FRAME
ON CHOOSE OF B_Stop IN FRAME MAIN-FRAME /* Stop */
DO:
   RUN StopProcess.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iHCPPin
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iHCPPin MAIN-FRAME
ON HELP OF iHCPPin IN FRAME MAIN-FRAME /* H/CP Pin */
DO:
  ASSIGN LC_Work = "".
  RUN help\Persons.w (no, "H", INPUT-OUTPUT LC_Work).
  IF LC_Work <> "" THEN DO:
     ASSIGN iHCPPin:SCREEN-VALUE = ENTRY(1, LC_Work)
            iHCPPin = INTEGER(ENTRY(1, LC_Work)).
  END.
  APPLY "ENTRY" TO SELF.
  APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iHCPPin MAIN-FRAME
ON LEAVE OF iHCPPin IN FRAME MAIN-FRAME /* H/CP Pin */
DO:
   ASSIGN iHCPPIN.
   FIND HOSPITAL WHERE HOSPITAL.PIN = iHCPPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE HOSPITAL THEN DO:
      cHCPName = "Invalid H/C Provider PIN!".
   END.
   ELSE DO:
      RUN lib\GetPName.p (iHCPPIN, no, OUTPUT cHCPName).
   END.
   DISPLAY cHCPName WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_RepDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_RepDate MAIN-FRAME
ON LEAVE OF LD_RepDate IN FRAME MAIN-FRAME /* Analyze Claims as at */
DO:
   ASSIGN LD_RepDate NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Report Date - Please Retry." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
   DISPLAY LD_RepDate WITH FRAME MAIN-FRAME.
   ASSIGN RB_Unpaid:SENSITIVE = yes
          RB_ClaimAmount:SENSITIVE = yes
          B_Start:SENSITIVE = yes
          LL_AllHCP:SENSITIVE = yes
          RB_Scope:SENSITIVE = yes.
   APPLY "VALUE-CHANGED" TO LL_AllHCP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_AllHCP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AllHCP MAIN-FRAME
ON VALUE-CHANGED OF LL_AllHCP IN FRAME MAIN-FRAME /* ALL H/C Providers */
DO:
   ASSIGN LL_AllHCP.
   IF NOT LL_AllHCP THEN DO:
      DISPLAY iHCPPin cHCPName WITH FRAME MAIN-FRAME.
      ENABLE iHCPPin WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO iHCPPin.
   END.
   ELSE DO:
      HIDE cHCPName iHCPPin IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_ClaimAmount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_ClaimAmount MAIN-FRAME
ON VALUE-CHANGED OF RB_ClaimAmount IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_PrintWhat
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_PrintWhat MAIN-FRAME
ON VALUE-CHANGED OF RB_PrintWhat IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Scope
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Scope MAIN-FRAME
ON VALUE-CHANGED OF RB_Scope IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_Scope.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Status MAIN-FRAME
ON VALUE-CHANGED OF RB_Status IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Unpaid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Unpaid MAIN-FRAME
ON VALUE-CHANGED OF RB_Unpaid IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   APPLY "ENTRY" TO LD_RepDate.
   WAIT-FOR CHOOSE OF B_Done.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel MAIN-FRAME 
PROCEDURE CallExcel :
DO WITH FRAME MAIN-FRAME:
   ASSIGN cMsg1 = "Waiting for Excel, Please Wait...".
   DISPLAY cMsg1 WITH FRAME MAIN-FRAME.
   /* Right Before Calling CreateExcel */
   ASSIGN cOrgXLS     = GetProgram ("insur\claims\ClaimRecv.xls", GL_Develop)
          cXLSFile    = GC_Dir + "ClaimRecv.xls"
          cXLSCaption = "Medical Claims Received as at: " + STRING(LD_RepDate,"99/99/9999")
          iXLSSetupSheet  = 5
          iHideSheetsFrom = 3
          lXLSDelFiles    = no.
   RUN CreateExcel.
   ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = FRAME MAIN-FRAME:PARENT.
   HIDE cMsg1 IN FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallHelp MAIN-FRAME 
PROCEDURE CallHelp :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
   APPLY "ENTRY" TO SELF.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanTempTables MAIN-FRAME 
PROCEDURE CleanTempTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-CLMREP:
       DELETE T-CLMREP.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
  DISPLAY LD_RepDate RB_Scope RB_Unpaid RB_ClaimAmount LL_AllHCP RB_Status 
          RB_PrintWhat 
      WITH FRAME MAIN-FRAME.
  ENABLE LD_RepDate RB_Scope RB_Unpaid RB_ClaimAmount B_Help B_Done 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel MAIN-FRAME 
PROCEDURE ExportToExcel :
DEF VAR iXnHdr      AS INT  NO-UNDO.
DEF VAR dTotalPaid  AS DEC  NO-UNDO.
DEF VAR dTotalOS    AS DEC  NO-UNDO.
DEF VAR iNbrPaid    AS INT  NO-UNDO.
DEF VAR iNbrOS      AS INT  NO-UNDO.
DEF VAR cHCPNote    AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cMsg1 = "Exporting Files to Excel, Please Wait..."
          cHCPNote = "".
   DISPLAY cMsg1 WITH FRAME MAIN-FRAME.   
   ASSIGN cFileName = GC_Dir + "ClaimRecv.txt"
          LC_Files = cFileName
          cSheetsList = cFileName
          iXNRec = 0.
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   SESSION:SET-WAIT-STATE ("GENERAL").
   FOR EACH T-CLMREP NO-LOCK:    
       CASE RB_Status:
            WHEN "1" THEN DO:
                 IF RB_PrintWhat = "1" THEN 
                    EXPORT STREAM X-STREAM DELIMITER ","
                           T-CLMREP.OccYear
                           T-CLMREP.OccMonth
                           T-CLMREP.NetClaims.
                 ELSE
                    EXPORT STREAM X-STREAM DELIMITER ","
                           T-CLMREP.OccYear
                           T-CLMREP.OccMonth
                           T-CLMREP.NbrClaims.
             END.
            WHEN "2" THEN DO:
                 IF RB_PrintWhat = "1" THEN 
                    EXPORT STREAM X-STREAM DELIMITER ","
                           T-CLMREP.OccYear
                           T-CLMREP.OccMonth
                           T-CLMREP.PaidClaims.
                 ELSE
                    EXPORT STREAM X-STREAM DELIMITER ","
                           T-CLMREP.OccYear
                           T-CLMREP.OccMonth
                           T-CLMREP.NbrPaid.
             END.
            WHEN "3" THEN DO:
                 IF RB_PrintWhat = "1" THEN 
                    EXPORT STREAM X-STREAM DELIMITER ","
                           T-CLMREP.OccYear
                           T-CLMREP.OccMonth
                           T-CLMREP.OSClaims.
                 ELSE
                    EXPORT STREAM X-STREAM DELIMITER ","
                           T-CLMREP.OccYear
                           T-CLMREP.OccMonth
                           T-CLMREP.NbrOS.
             END.
       END CASE.
       iXnRec = iXnRec + 1.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cFileName = GC_Dir + "CLRcvHdr.txt".
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   EXPORT STREAM X-STREAM DELIMITER ","     /* Hdr# 1 */
          CAPS(GC_CoName)
          GC_UserID
          "d" + STRING(TODAY,"99/99/9999")
          "t" + STRING(TIME, "HH:MM").
   CASE RB_Status:
        WHEN "1" THEN LC_Work = "ALL".
        WHEN "2" THEN LC_Work = "PAID".
        WHEN "3" THEN LC_Work = "OUTSTANDING".
   END CASE.
   LC_Work = LC_Work + cBusScope.
   EXPORT STREAM X-STREAM DELIMITER ","     /* Hdr# 2 */
          ""
          LC_Work
          (IF RB_PrintWhat = "1" THEN LC_CCShort ELSE "(#Claims)")
          YEAR(LD_RepDate)
          "d" + STRING(LD_RepDate,"99/99/9999")
          LC_CCShort
          LC_Scope.
   ASSIGN iNbrPaid   = 0
          dTotalPaid = 0
          iNbrOS     = 0
          dTotalOS   = 0.
   FOR EACH T-CLMREP NO-LOCK:
       DO i = 1 TO 12:
          ASSIGN dTotalPaid = dTotalPaid + T-CLMREP.PaidClaim[i]
                 iNbrPaid   = iNbrPaid   + T-CLMREP.NbrPaid[i]
                 dTotalOS   = dTotalOS   + T-CLMREP.OSClaim[i]
                 iNbrOS     = iNbrOS     + T-CLMREP.NbrOS[i].
       END.
   END.
   IF NOT LL_AllHCP AND
      iHCPPaidNbr > 0 THEN DO:
      cHCPNote = cHCPNote + "   (4) Paid to H/C: " +
                 TRIM(STRING(iHCPPaidNbr,">>>,>>9")) + " Claims = " +
                 LC_CCShort + "" + TRIM(STRING(dHCPPaidAmt,">>>>>>>>>>>9.99<")).
   END.
   EXPORT STREAM X-STREAM DELIMITER ","     /* Hdr# 3 */
          LC_Note
          cHCPNote
          nClaims.
   EXPORT STREAM X-STREAM DELIMITER ","     /* Hdr# 4 */
          "Total Paid Inv. Rec. this year"
          iNbrPaid dTotalPaid.
   EXPORT STREAM X-STREAM DELIMITER ","     /* Hdr# 5 */
          "Total O/S Rec. this year"
          iNbrOS   dTotalOS.
   EXPORT STREAM X-STREAM DELIMITER ","     /* Hdr# 6 */
          "Outstanding prior to Jan.1, RunYear"          
          dOSNbr   dOSClaims.
   EXPORT STREAM X-STREAM DELIMITER ","     /* Hdr# 7 */
          "Total IBNR"
          dIBNRNbr dIBNRClaims
          iStillInNbr dStillInClaims.
   EXPORT STREAM X-STREAM DELIMITER ","     /* Hdr# 8 */
          "Total Paid (All / RunMonth)"
          iTotPaidNbr dTotPaidAmt
          iMonthPaidNbr dMonthPaidAmt
          iHCPPaidNbr dHCPPaidAmt.          
   iXnHdr = 8.
   OUTPUT STREAM X-STREAM CLOSE.   
   HIDE cMsg1 IN FRAME MAIN-FRAME.
   ASSIGN cSheetsList    = GC_Dir + "CLRcvHdr.txt" + "," + 
                           cSheetsList
          cDestSheetCol  = "W,O" /* Destination Sheet Column */
          cXLSNRec       = TRIM(String(iXnHdr,">>>>>9")) + "," +
                           TRIM(String(iXnRec,">>>>>9")).
          hXLSParentHndl = FRAME MAIN-FRAME:Handle.   
   SESSION:SET-WAIT-STATE ("").
   RUN CallExcel.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetDate MAIN-FRAME 
PROCEDURE GetDate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
{insur\claims\GetDate.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetIBNRClaims MAIN-FRAME 
PROCEDURE GetIBNRClaims :
/*------------------------------------------------------------------------------
  Purpose:
------------------------------------------------------------------------------*/
DEF VAR cDischarged    AS CHAR NO-UNDO.
DEF VAR cClaimType     AS CHAR NO-UNDO.
DEF VAR LL_StillIn     AS LOG  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   cString = "CT$2I".
   IF NOT LL_AllHCP THEN DO:
      cString = "HC$" + TRIM(STRING(iHCPPin)) + " CT$2I".
   END.
   ASSIGN dIBNRNbr = 0
          dIBNRClaims = 0
          iStillInNbr = 0
          dStillInClaims = 0
          LL_Stopped = no.
   IBNR-LOOP:
   FOR EACH CLAIMS WHERE CLAIMS.MedIndex CONTAINS cString NO-LOCK:
       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE IBNR-LOOP.
       ASSIGN LL_Skip = no
              nRead = nRead + 1
              cMsg1 = "Reading IBNR Claims..." +
                      " - Read so far: " + TRIM(STRING(nRead,">>>,>>9"))
              cMsg2 = (IF LENGTH(TRIM(cMsg2)) < 60 THEN cMsg2 + ">" ELSE ">").
       DISPLAY cMsg1 cMsg2 WITH FRAME MAIN-FRAME.
       IF CLAIMS.ClaimEval[1] = 0 AND
          CLAIMS.FeesEval[1]  = 0 THEN NEXT IBNR-LOOP.
       IF RB_Scope <> "A" THEN DO:
          CASE RB_Scope:
               WHEN "G" THEN LL_Skip = (LOOKUP(CLAIMS.Product, cGroupBusList) = 0).
               WHEN "I" THEN LL_Skip = (LOOKUP(CLAIMS.Product, cIndivBusList) = 0).
               OTHERWISE     LL_Skip = (LOOKUP(CLAIMS.Product, cBothBusList)  > 0).
          END.
          IF LL_Skip THEN NEXT IBNR-LOOP.
       END.
       ASSIGN cDischarged = SUBSTR(ENTRY(5,CLAIMS.MedIndex, " "),4)
              cClaimType  = SUBSTR(ENTRY(8,CLAIMS.MedIndex, " "),5)
              dIBNRNbr    = dIBNRNbr + 1
              dIBNRClaims = dIBNRClaims + CLAIMS.ClaimEval[iCur]
              LL_StillIn  = (cDischarged = "_" AND cClaimType  = "I").
       IF LL_StillIn THEN
          ASSIGN iStillInNbr = iStillInNbr + 1
                 dStillInClaims = dStillInClaims + CLAIMS.ClaimEval[iCur].
       IF RB_ClaimAmount = "2" THEN DO:
          dIBNRClaims = dIBNRClaims + CLAIMS.FeesEval[iCur].
          IF LL_StillIn THEN
             dStillInClaims = dStillInClaims + CLAIMS.FeesEval[iCur].
       END.
       ELSE DO:
          IF RB_ClaimAmount = "3" THEN DO:
             dIBNRClaims = dIBNRClaims + CLAIMS.FeesEval[iCur] - CLAIMS.RecoveryAmt[iCur].
             IF LL_StillIn THEN
                dStillInClaims = dStillInClaims + CLAIMS.FeesEval[iCur] - CLAIMS.RecoveryAmt[iCur].
          END.
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetOSClaims MAIN-FRAME 
PROCEDURE GetOSClaims :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DEF VAR n           AS INT  NO-UNDO.
DEF VAR cQueryList  AS CHAR NO-UNDO.
DEF VAR nQueries    AS INT  NO-UNDO.
DEF VAR dJan1st     AS DATE NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cQueryList = "CS$1*"
          dJan1st    = DATE(1,1, YEAR(LD_RepDate))
          cMsg1 = "".
   DISPLAY cMsg1 WITH FRAME MAIN-FRAME.
   IF RB_Unpaid = "2" THEN
      cQueryList = cQueryList + ",CS$2".
   ASSIGN dOSNbr = 0
          dOSClaims = 0
          nQueries = NUM-ENTRIES(cQueryList)
          LL_Stopped = no.
   OSCLAIMS-LOOP:
   DO n = 1 TO nQueries:
      cString = ENTRY(n, cQueryList).
      IF NOT LL_AllHCP THEN DO:
         cString = "HC$" + TRIM(STRING(iHCPPin)) + " " + cString.
      END.
      OS-LOOP:
      FOR EACH CLAIMS WHERE CLAIMS.MedIndex CONTAINS cString NO-LOCK:
          PROCESS EVENTS.
          IF LL_Stopped THEN LEAVE OSCLAIMS-LOOP.
          ASSIGN LL_Skip = no
                 nRead = nRead + 1
                 cMsg1 = "Reading O/S Claims..." +
                         " - Read so far: " + TRIM(STRING(nRead,">>>,>>9"))
                 cMsg2 = (IF LENGTH(TRIM(cMsg2)) < 60 THEN cMsg2 + ">" ELSE ">").
          DISPLAY cMsg1 cMsg2 WITH FRAME MAIN-FRAME.
          
          IF CLAIMS.DateOccured > LD_RepDate THEN NEXT OS-LOOP.
          
          IF CLAIMS.ClaimEval[1] = 0 AND
             CLAIMS.FeesEval[1]  = 0 THEN NEXT OS-LOOP.
          IF RB_Scope <> "A" THEN DO:
             CASE RB_Scope:
                  WHEN "G" THEN LL_Skip = (LOOKUP(CLAIMS.Product, cGroupBusList) = 0).
                  WHEN "I" THEN LL_Skip = (LOOKUP(CLAIMS.Product, cIndivBusList) = 0).
                  OTHERWISE     LL_Skip = (LOOKUP(CLAIMS.Product, cBothBusList)  > 0).
             END.
             IF LL_Skip THEN NEXT OS-LOOP.
          END.
          
          ASSIGN LC_Work =  SUBSTR(ENTRY(15,CLAIMS.MedIndex, " "),4)
                 cReceived = ENTRY(1,LC_Work,"$").
          RUN GetDate (cReceived, OUTPUT dReceived).
          IF dReceived = ? OR
             dReceived >= dJan1st THEN NEXT OS-LOOP.
          
          ASSIGN dOSNbr    = dOSNbr + 1
                 dOSClaims = dOSClaims + CLAIMS.ClaimEval[iCur] - CLAIMS.ClaimPaid[iCur].
          IF RB_ClaimAmount = "2" THEN DO:
             dOSClaims = dOSClaims + CLAIMS.FeesEval[iCur].
          END.
          ELSE DO:
             IF RB_ClaimAmount = "3" THEN DO:
                dOSClaims = dOSClaims + CLAIMS.FeesEval[iCur] - CLAIMS.RecoveryAmt[iCur].
             END.
          END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetPaidClaims MAIN-FRAME 
PROCEDURE GetPaidClaims :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR dJan1st     AS DATE NO-UNDO.
DEF VAR dMonth1st   AS DATE NO-UNDO.
DEF VAR dAmount     AS DEC  NO-UNDO.
DEF VAR iPrvSerNo   AS INT  NO-UNDO.
DEF VAR LL_Unpaid   AS LOG  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   OUTPUT STREAM Z-STREAM TO VALUE(GC_Dir + "ClmRcv.txt").
   ASSIGN iTotPaidNbr = 0
          dTotPaidAmt = 0
          iMonthPaidNbr = 0
          dMonthPaidAmt = 0
          iHCPPaidNbr = 0
          dHCPPaidAmt = 0
          nRead       = 0
          dJan1st     = DATE(1,1, YEAR(LD_RepDate))
          dMonth1st   = DATE(MONTH(LD_RepDate),1, YEAR(LD_RepDate))
          LL_Stopped  = no
          cMsg1 = "Preparing to Read Paid Claims, Please wait..."
          cTime   = STRING(TIME - iStarted, "HH:MM:SS")
          iPrvSerNo = 0.
   DISPLAY cTime cMsg1 WITH FRAME MAIN-FRAME.
   PAID-LOOP:
   FOR EACH CLAIMDET WHERE CLAIMDET.RecDate >= dJan1st
                       AND CLAIMDET.RecDate <= LD_RepDate
                       AND CLAIMDET.RecType = "4" 
                       AND CLAIMDET.Cancelled = no
                       AND CLAIMDET.CancelSerial = 0 USE-INDEX CLMTRNDATE NO-LOCK,
       EACH CLAIMS WHERE CLAIMS.ClaimSerNo = CLAIMDET.ClaimSerNo 
                     AND CLAIMS.Sub_Journal = cMedicalJournal NO-LOCK:
       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE PAID-LOOP.
       ASSIGN nRead = nRead + 1
              cMsg1 = "Reading Paid Claims..." +
                      " - Read so far: " + TRIM(STRING(nRead,">>>,>>9"))
              cMsg2 = (IF LENGTH(TRIM(cMsg2)) < 60 THEN cMsg2 + ">" ELSE ">").
       DISPLAY cMsg1 cMsg2 WITH FRAME MAIN-FRAME.
       

       /* WRONG Assumption - Prevent Add Same Claim more than once due to Multiple Payments 
       IF iPrvSerNo = CLAIMS.ClaimSerNo THEN NEXT PAID-LOOP. */
       LL_Skip = no.
       IF RB_Scope <> "A" THEN DO:
          CASE RB_Scope:
               WHEN "G" THEN LL_Skip = (LOOKUP(CLAIMS.Product, cGroupBusList) = 0).
               WHEN "I" THEN LL_Skip = (LOOKUP(CLAIMS.Product, cIndivBusList) = 0).
               OTHERWISE     LL_Skip = (LOOKUP(CLAIMS.Product, cBothBusList)  > 0).
          END.
          IF LL_Skip THEN NEXT PAID-LOOP.
       END.
       
       IF CLAIMS.ClaimEval[1] = 0 AND
          CLAIMS.FeesEval[1]  = 0 THEN NEXT PAID-LOOP.

       IF CLAIMS.ClaimStatus = "2" AND 
          CLAIMS.ClaimPaid[iCur] = CLAIMS.ClaimEval[iCur] AND
          RB_Unpaid = "2" THEN NEXT.

       IF NOT LL_AllHCP THEN DO:
          LI_Work = INTEGER(SUBSTR(ENTRY(1,CLAIMS.MedIndex, " "),4)).
          IF LI_Work <> iHCPPin THEN NEXT PAID-LOOP.
       END.

       ASSIGN iPrvSerNo   = CLAIMS.ClaimSerNo
              iTotPaidNbr = iTotPaidNbr + 1
              dTotPaidAmt = dTotPaidAmt + CLAIMDET.CC_Amount /* CLAIMS.ClaimPaid[iCur] */ .
              dAmount = 0.

       IF RB_ClaimAmount = "2" THEN DO:
          ASSIGN dAmount     = CLAIMS.XFeesPaid[iCur] + CLAIMS.LFeesPaid[iCur].
                 dTotPaidAmt = dTotPaidAmt + dAmount.
       END.
       ELSE DO:
          IF RB_ClaimAmount = "3" THEN DO:
             ASSIGN dAmount = CLAIMS.XFeesPaid[iCur] + CLAIMS.LFeesPaid[iCur] - CLAIMS.RecoveryAmt[iCur]
             dTotPaidAmt = dTotPaidAmt + dAmount.
          END.
       END.
       IF CLAIMDET.RecDate >= dMonth1st THEN DO:
          ASSIGN iMonthPaidNbr = iMonthPaidNbr + 1
                 dMonthPaidAmt = dMonthPaidAmt + CLAIMDET.CC_Amount /* CLAIMS.ClaimPaid[iCur] */ + dAmount.
          DISPLAY STREAM Z-STREAM
                  CLAIMS.ClaimYear
                  CLAIMS.ClaimNo
                  CLAIMDET.RecDate
                  CLAIMDET.RecType
                  CLAIMS.ClaimPaid[iCur]
                  CLAIMDET.CC_Amount
                  CLAIMDET.FC_Amount 
                  CLAIMDET.OC_Amount
             WITH FRAME XXX DOWN STREAM-IO WIDTH 240.
       END.
       IF NOT LL_AllHCP AND 
          CLAIMDET.PIN = iHCPPin THEN DO:
          ASSIGN iHCPPaidNbr = iHCPPaidNbr + 1
                 dHCPPaidAmt = dHCPPaidAmt + CLAIMS.ClaimPaid[iCur].
       END.
   END.
   OUTPUT STREAM Z-STREAM CLOSE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProcessLogic MAIN-FRAME 
PROCEDURE ProcessLogic :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Unpaid AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_RepDate NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Report Date - Please Retry." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF LD_RepDate > TODAY THEN DO:
      MESSAGE "Sorry" GC_UserID + "," "but Forecasting on what you're Going" SKIP(1)
              "to Receive in the Coming Future is somehow difficult!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   CASE RB_Scope:
        WHEN "A" THEN cBusScope = "".
        WHEN "G" THEN cBusScope = " Group Business".
        WHEN "I" THEN cBusScope = " Individual Business".
        OTHERWISE     cBusScope = " Other Business".
   END CASE.
   LC_Scope = "".
   IF NOT LL_AllHCP THEN DO:
      ASSIGN iHCPPIN.
      FIND HOSPITAL WHERE HOSPITAL.PIN = iHCPPIN NO-LOCK NO-ERROR.
      IF NOT AVAILABLE HOSPITAL THEN DO:
         MESSAGE "Invalid H/C Provider PIN:" iHCPPIN SKIP(1)
                 "Press F1 for Help." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO iHCPPin.
         RETURN "ERROR".
      END.
      LC_Scope = TRIM(STRING(iHCPPin)) + " - " + cHCPName.
   END.
   /* SESSION:SET-WAIT-STATE ("GENERAL"). */
   ASSIGN LD_RepDate:SENSITIVE = no
          B_Start:SENSITIVE = no
          RB_Status:SENSITIVE = no
          RB_Unpaid:SENSITIVE = no
          RB_Scope:SENSITIVE = no
          RB_ClaimAmount:SENSITIVE = no
          RB_PrintWhat:SENSITIVE = no
          LL_AllHCP:SENSITIVE = no
          LD_FromDate = DATE(1, 1, YEAR(LD_RepDate))
          iStarted = TIME
          cStarted = STRING(iStarted,"HH:MM:SS")
          cEnded   = ""
          cTime = ""
          LC_Note = "(1) Unpaid Claims were Considered as " +
                    (IF RB_Unpaid = "1" THEN "Paid" ELSE "Outstanding") +
                    "    (2) Amounts = ".
   ENABLE  B_Stop WITH FRAME MAIN-FRAME.
   IF iHCPPIN:VISIBLE THEN
      iHCPPin:SENSITIVE = no.
   CASE RB_ClaimAmount:
        WHEN "1" THEN LC_Note = LC_Note + "Net Claim Amount.".
        WHEN "2" THEN LC_Note = LC_Note + "Net Claim Amount + Claim Fees.".
        WHEN "3" THEN LC_Note = LC_Note + "Net Claim Amount + Claim Fees - Recovered Amount.".
   END CASE.
   DISPLAY cStarted cEnded cTime WITH FRAME MAIN-FRAME.
   RUN lib\SubMth.p (INPUT-OUTPUT LD_FromDate, 13).
   
   RUN CleanTempTables.
   
   CREATE T-CLMREP.
   ASSIGN T-CLMREP.OccYear  = 0
          T-CLMREP.OccMonth = 99.
   DO i = 1 TO 24:
      RUN lib\AddMth.p (INPUT-OUTPUT LD_FromDate, 1).
      CREATE T-CLMREP.
      ASSIGN T-CLMREP.OccYear  = YEAR(LD_FromDate)
             T-CLMREP.OccMonth = MONTH(LD_FromDate).
   END.
   ASSIGN LD_FromDate = DATE(1, 1, YEAR(LD_RepDate) - 1)
          iYear = YEAR(LD_RepDate)
          nRead = 0
          nClaims = 0
          LL_Stopped = no.
   
   PROCESS-LOOP:
   DO i = 1 TO MONTH(LD_RepDate):
      j = i.
      ASSIGN cString = "IR$" + STRING(iYear,"9999") + ENTRY(j,"Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec") + "*"
             cTime   = STRING(TIME - iStarted, "HH:MM:SS").
      DISPLAY cTime WITH FRAME MAIN-FRAME.
      IF NOT LL_AllHCP THEN DO:
         cString = "HC$" + TRIM(STRING(iHCPPin)) + " " + cString.
      END.
      CLAIM-LOOP:
      FOR EACH CLAIMS WHERE CLAIMS.MedIndex CONTAINS cString NO-LOCK:
          PROCESS EVENTS.
          IF LL_Stopped THEN LEAVE PROCESS-LOOP.
          ASSIGN LL_Skip = no
                 nRead = nRead + 1
                 cMsg1 = "Claims Received in: " + STRING(i,"99") + "/" + STRING(iYear,"9999") +
                         " - Read so far: " + TRIM(STRING(nRead,">>>,>>9"))
                 cMsg2 = (IF LENGTH(TRIM(cMsg2)) < 60 THEN cMsg2 + ">" ELSE ">").
          DISPLAY cMsg1 cMsg2 WITH FRAME MAIN-FRAME.
          IF RB_Scope <> "A" THEN DO:
             CASE RB_Scope:
                  WHEN "G" THEN LL_Skip = (LOOKUP(CLAIMS.Product, cGroupBusList) = 0).
                  WHEN "I" THEN LL_Skip = (LOOKUP(CLAIMS.Product, cIndivBusList) = 0).
                  OTHERWISE     LL_Skip = (LOOKUP(CLAIMS.Product, cBothBusList)  > 0).
             END.
             IF LL_Skip THEN NEXT CLAIM-LOOP.
          END.
          IF CLAIMS.ClaimEval[1] = 0 AND
             CLAIMS.FeesEval[1] = 0 THEN NEXT CLAIM-LOOP.

          ASSIGN LC_Work =  SUBSTR(ENTRY(15,CLAIMS.MedIndex, " "),4)
                 cReceived = ENTRY(1,LC_Work,"$").
          RUN GetDate (cReceived, OUTPUT dReceived).
          IF dReceived > LD_RepDate THEN NEXT CLAIM-LOOP.

          ASSIGN nClaims = nClaims + 1.
          DISPLAY nClaims WITH FRAME MAIN-FRAME.
          IF CLAIMS.DateOccured < LD_FromDate THEN 
             ASSIGN oYear  = 0
                    oMonth = 99.
          ELSE
             ASSIGN oYear  = YEAR(CLAIMS.DateOccured)
                    oMonth = MONTH(CLAIMS.DateOccured).
          FIND T-CLMREP WHERE T-CLMREP.OccYear  = oYear
                          AND T-CLMREP.OccMonth = oMonth NO-LOCK NO-ERROR.
          
          IF AVAILABLE T-CLMREP THEN DO:
             ASSIGN T-CLMREP.NbrClaims [j] = T-CLMREP.NbrClaims [j] + 1
                    T-CLMREP.NetClaims [j] = T-CLMREP.NetClaims [j] + CLAIMS.ClaimEval[iCur].
             IF RB_ClaimAmount = "2" THEN
                T-CLMREP.NetClaims [j] = T-CLMREP.NetClaims [j] + CLAIMS.FeesEval[iCur].
             ELSE
                IF RB_ClaimAmount = "3" THEN
                   T-CLMREP.NetClaims [j] = T-CLMREP.NetClaims [j] + CLAIMS.FeesEval[iCur] - CLAIMS.RecoveryAmt[iCur].

             /* Consider as PAID if:
                - CLOSED  OR
                - SETTLED and (Consider Unpaid as PAID) OR
                - PENDING and (CLAIM Amount is PAID) */
             IF CLAIMS.ClaimStatus = "3" OR
                (CLAIMS.ClaimStatus = "2" AND
                 RB_Unpaid = "1") OR
                (CLAIMS.ClaimStatus = "1" AND 
                 CLAIMS.ClaimPaid[iCur] > 0) /* = CLAIMS.ClaimEval[iCur]) */ THEN DO:
                ASSIGN T-CLMREP.NbrPaid   [j] = T-CLMREP.NbrPaid    [j] + 1
                       T-CLMREP.PaidClaims[j] = T-CLMREP.PaidClaims [j] + CLAIMS.ClaimPaid[iCur].
                IF RB_ClaimAmount = "2" THEN
                   T-CLMREP.PaidClaims [j] = T-CLMREP.PaidClaims [j] + CLAIMS.XFeesPaid[iCur] + CLAIMS.LFeesPaid[iCur].
                ELSE
                   IF RB_ClaimAmount = "3" THEN
                      T-CLMREP.PaidClaims [j] = T-CLMREP.PaidClaims[j] + CLAIMS.XFeesPaid[iCur] + CLAIMS.LFeesPaid[iCur] - CLAIMS.RecoveryAmt[iCur].
             END.
             /* Consider as O/S if:
                - PENDING AND (CLAIM.OS > 0) OR
                - PENDING and CLAIM OS = 0 AND (Consider Unpaid as OS) */
             
             IF (CLAIMS.ClaimStatus = "1" AND
                 CLAIMS.ClaimEval[iCur] <> CLAIMS.ClaimPaid[iCur]) OR
                (CLAIMS.ClaimStatus = "2" AND 
                 CLAIMS.ClaimPaid[iCur] = CLAIMS.ClaimEval[iCur] AND
                 RB_Unpaid = "2") THEN DO:
                ASSIGN T-CLMREP.NbrOS   [j] = T-CLMREP.NbrOS    [j] + 1
                       T-CLMREP.OSClaims[j] = T-CLMREP.OSClaims [j] + (CLAIMS.ClaimEval[iCur] - CLAIMS.ClaimPaid[iCur])
                       LL_Unpaid = (CLAIMS.ClaimStatus = "2" AND 
                                    CLAIMS.ClaimPaid[iCur] = CLAIMS.ClaimEval[iCur] AND
                                    RB_Unpaid = "2").
                IF LL_Unpaid THEN
                    T-CLMREP.OSClaims[j] = T-CLMREP.OSClaims [j] + CLAIMS.ClaimPaid[iCur].
                IF RB_ClaimAmount = "2" THEN DO:
                   T-CLMREP.OSClaims [j] = T-CLMREP.OSClaims [j] + (CLAIMS.FeesEval[iCur] - (CLAIMS.XFeesPaid[iCur] + CLAIMS.LFeesPaid[iCur])).
                   IF LL_Unpaid THEN
                      T-CLMREP.OSClaims [j] = T-CLMREP.OSClaims [j] + ((CLAIMS.XFeesPaid[iCur] + CLAIMS.LFeesPaid[iCur])).
                END.
                ELSE DO:
                   IF RB_ClaimAmount = "3" THEN DO:
                      T-CLMREP.OSClaims [j] = T-CLMREP.OSClaims [j] + (CLAIMS.FeesEval[iCur] - (CLAIMS.XFeesPaid[iCur] + CLAIMS.LFeesPaid[iCur])) - CLAIMS.RecoveryAmt[iCur].
                      IF LL_Unpaid THEN
                         T-CLMREP.OSClaims [j] = T-CLMREP.OSClaims [j] + ((CLAIMS.XFeesPaid[iCur] + CLAIMS.LFeesPaid[iCur])) - CLAIMS.RecoveryAmt[iCur].
                   END.
                END.
             END.
          END.
      END.
   END.
   IF NOT LL_Stopped THEN DO:
      RUN GetIBNRClaims.
      IF NOT LL_Stopped THEN DO:
         RUN GetOSClaims.
         IF NOT LL_Stopped THEN
             RUN GetPaidClaims.
      END.
   END.
   ASSIGN cEnded  = STRING(TIME, "HH:MM:SS")
          cTime   = STRING(TIME - iStarted, "HH:MM:SS").
   DISPLAY cEnded cTime WITH FRAME MAIN-FRAME.
   IF LL_Stopped THEN DO:
      RUN CleanTempTables.
   END.
   HIDE cMsg1 cMsg2 B_Stop IN FRAME MAIN-FRAME.
   /* SESSION:SET-WAIT-STATE (""). */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN lib\CanDoIt.p ("MClRecv", "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   FIND FIRST SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN DO:
      MESSAGE "Could Not Find Company:" GC_CoNo "System Record!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   LC_CCCur = SYSENV.Budget_Cur.
   FIND CURRENCY WHERE CURRENCY.Cur_Code = LC_CCCur NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN DO:
      MESSAGE "Could Not Find Control C/Y:" LC_CCCur SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LC_CCDesc  = CURRENCY.Cur_Desc
          LC_CCShort = CURRENCY.Cur_Short
          LI_CCDec   = CURRENCY.Nbr_Dec
          LD_RepDate = TODAY
          iCur = 3.
   CASE GC_CoDir:
        WHEN "NISR" THEN iCur = 1.
   END CASE.
   ASSIGN cGroupBusList = ""
          cIndivBusList = "".
DEF VAR cBothBusList  AS CHAR  NO-UNDO.
   FOR EACH PRODUCT NO-LOCK:
       IF PRODUCT.Group_Pol AND
          PRODUCT.Category = "H" THEN 
          cGroupBusList = cGroupBusList + "," + TRIM(PRODUCT.Product).
       ELSE 
          IF PRODUCT.Category = "H" THEN
             cIndivBusList = cIndivBusList + "," + TRIM(PRODUCT.Product).
   END.
   IF cGroupBusList <> "" THEN
      cGroupBusList = SUBSTR(cGroupBusList,2).
   IF cIndivBusList <> "" THEN
      cIndivBusList = SUBSTR(cIndivBusList,2).
   cBothBusList = cGroupBusList + (IF cIndivBusList <> ""
                                      THEN ("," + cIndivBusList)
                                      ELSE "").
   IF cBothBusList = "" THEN DO:
      MESSAGE "No Medical Product was Found!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LC_Work = ENTRY(1, cBothBusList)
          cMedicalJournal = "".
   FIND PRODUCT WHERE PRODUCT.Product = LC_Work NO-LOCK NO-ERROR.
   IF AVAILABLE PRODUCT THEN DO:
      FIND BRANCH WHERE BRANCH.Br_Code = PRODUCT.Br_Code NO-LOCK NO-ERROR.
      IF AVAILABLE BRANCH THEN DO:
         cMedicalJournal = BRANCH.Sub_Journal.
      END.
   END.
   IF cMedicalJournal = "" THEN DO:
      MESSAGE "No Medical Claim Hournal was Found!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE StopProcess MAIN-FRAME 
PROCEDURE StopProcess :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Stopped = no.
   MESSAGE "ATTENTION" GC_UserID + "," SKIP(1)
           "This will STOP the Process and" SKIP
           "  Delete All Extracted Data." SKIP(1)
           "Sure you want to Stop this Process?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Stopped.
    IF LL_Stopped THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


