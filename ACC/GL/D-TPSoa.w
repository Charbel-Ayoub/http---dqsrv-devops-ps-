&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------

        File: acc\gl\D-TPSoa.w
 Description: Third-Party Statement of A/c
      Author: N. Salloum
     Created: 17/06/98 -  8:23 am
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

{incl\sysvar.i}
{incl\Dialog.i}

&SCOPED-DEFINE REP_NAME     "TPSOA"
&SCOPED-DEFINE REP_DESC     "Third-Party Statement of Account"
&SCOPED-DEFINE REP_TABLE    ACCOUNTS
&SCOPED-DEFINE WHERE-CLAUSE REP_TABLE    
&SCOPED-DEFINE REP_SCOPE    T
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"
&SCOPED-DEFINE PAGE_WIDTH   160
&SCOPED-DEFINE PAGE_LENGTH  80 /*request 9091*/
&SCOPED-DEFINE HEADER_SIZE  11
&SCOPED-DEFINE PATH_NAME    "acc\gl\"
&SCOPED-DEFINE PROG_NAME    "D-TPSOA.P"
&SCOPED-DEFINE REP_TEMP     "TPSOA.PRN"

/* &SCOPED-DEFINE TEST-MODE    yes   COMMENT THIS LINE TO IMPLEMENT */

/* END REPORT DEFINITION.   *****************************************/

&IF DEFINED(UIB_is_Running) NE 0 &THEN
 &IF "{&REP_SCOPE}" = "R" &THEN 
  DEF VAR P_RECID        AS RECID NO-UNDO.
  DEF VAR P_Filename     AS CHAR  NO-UNDO.
  FIND LAST {&REP_TABLE} NO-LOCK NO-ERROR.
  IF AVAILABLE {&REP_TABLE} 
     THEN P_RECID = RECID({&REP_TABLE}).
  ELSE DO: MESSAGE "NO RECORD". RETURN. END.
 &ENDIF
&ELSE
 &IF "{&REP_SCOPE}" = "R" &THEN
  DEF INPUT  PARAMETER P_RECID     AS RECID NO-UNDO.
 &ENDIF
&ENDIF

/* DEFINITIONS: *****************************************************/

DEF VAR LC_UserDir      AS CHAR                     NO-UNDO.
DEF VAR LC_RepName      AS CHAR                     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.
DEF VAR LC_RepTime      AS CHAR FORMAT "X(5)"  LABEL "Time" NO-UNDO.
DEF VAR LC_Fill         AS CHAR                     NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.
DEF VAR LC_Empty        AS CHAR NO-UNDO.
DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LL_Started      AS LOG  NO-UNDO.
DEF VAR LL_Stopped      AS LOG  NO-UNDO.
DEF VAR LI_Printed      AS INT  NO-UNDO.
DEF VAR LC_AdjustCodes  AS CHAR NO-UNDO.

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

DEF STREAM R-STREAM.

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

                                       
/* Local Variable Definitions ---                                       */

DEF VAR LC_Filename AS CHAR NO-UNDO.

/* END VARIABLES.           *****************************************/

DEF BUFFER B-GLDOCDET FOR GLDOCDET.
DEF BUFFER B-GLDOCHDR FOR GLDOCHDR.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_PrintOption LL_RunBal LL_ShowAdjust ~
LL_Unposted LD_From LD_To Bn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LC_PrintOption LL_RunBal LL_ShowAdjust ~
LL_Unposted LC_FromGL LC_FromGLD LI_FromPIN LI_FromPINSeq LC_FromPIN ~
LC_FromPINAc LI_ToPIN LI_ToPINSeq LC_ToPIN LC_ToPINAc LD_From LD_To ~
LC_UserID LC_Station LD_Today 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LC_PrintOption LL_RunBal LL_ShowAdjust LL_Unposted ~
LC_FromGL LI_FromPIN LI_FromPINSeq LI_ToPIN LI_ToPINSeq LD_From LD_To 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Print 
     LABEL "&Print":L 
     SIZE 14 BY 1.24.

DEFINE BUTTON Btn_Cancel DEFAULT 
     LABEL "Cancel":L 
     SIZE 14 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE LC_FromGL AS CHARACTER FORMAT "99-999-99.9":U INITIAL "00000000" 
     LABEL "All A/c of G/L no" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_FromGLD AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 66 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FromPIN AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 66 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FromPINAc AS CHARACTER FORMAT "X(256)":U 
     LABEL "A/c Name" 
     VIEW-AS FILL-IN 
     SIZE 66 BY 1.05
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Station AS CHARACTER FORMAT " X(256)":U 
     LABEL "Station" 
      VIEW-AS TEXT 
     SIZE 7 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ToPIN AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 66 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ToPINAc AS CHARACTER FORMAT "X(256)":U 
     LABEL "A/c Name" 
     VIEW-AS FILL-IN 
     SIZE 66 BY 1.05
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UserID AS CHARACTER FORMAT " X(256)":U 
     LABEL "User" 
      VIEW-AS TEXT 
     SIZE 22 BY .62 TOOLTIP "You are"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_From AS DATE FORMAT "99/99/9999":U 
     LABEL "From Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_To AS DATE FORMAT "99/99/9999":U 
     LABEL "To Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Today" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_FromPIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "From A/c no" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_FromPINSeq AS INTEGER FORMAT "99":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_ToPIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 99999999 
     LABEL "To A/c no" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_ToPINSeq AS INTEGER FORMAT "99":U INITIAL 99 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
      VIEW-AS TEXT 
     SIZE 71.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
      VIEW-AS TEXT 
     SIZE 71.4 BY .62
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PrintOption AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Accounts", "1",
"All Accounts of G/L no", "4",
"Only 1 Account", "2",
"Range of Accounts", "3"
     SIZE 34.2 BY 4.14 TOOLTIP "Select Option"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 107.4 BY 1.48
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 107.4 BY 13.19.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 40.4 BY 3.1.

DEFINE VARIABLE LL_RunBal AS LOGICAL INITIAL no 
     LABEL "With Running Balance" 
     VIEW-AS TOGGLE-BOX
     SIZE 26.4 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_ShowAdjust AS LOGICAL INITIAL no 
     LABEL "Show Adjustment Transactions" 
     VIEW-AS TOGGLE-BOX
     SIZE 33.8 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Unposted AS LOGICAL INITIAL no 
     LABEL "Include Unposted Documents" 
     VIEW-AS TOGGLE-BOX
     SIZE 32.4 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LC_PrintOption AT ROW 2.86 COL 3.8 NO-LABEL
     LL_RunBal AT ROW 2.86 COL 70.4
     LL_ShowAdjust AT ROW 3.76 COL 70.4
     LL_Unposted AT ROW 4.62 COL 70.4
     LC_FromGL AT ROW 7.19 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_FromGLD AT ROW 7.19 COL 40.2 COLON-ALIGNED NO-LABEL
     LI_FromPIN AT ROW 8.38 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_FromPINSeq AT ROW 8.38 COL 34.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LC_FromPIN AT ROW 8.38 COL 40.2 COLON-ALIGNED NO-LABEL
     LC_FromPINAc AT ROW 9.48 COL 40.2 COLON-ALIGNED
     LI_ToPIN AT ROW 10.62 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_ToPINSeq AT ROW 10.62 COL 34.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LC_ToPIN AT ROW 10.62 COL 40.2 COLON-ALIGNED NO-LABEL
     LC_ToPINAc AT ROW 11.71 COL 40.2 COLON-ALIGNED
     LD_From AT ROW 12.91 COL 20.4 COLON-ALIGNED HELP
          "Enter End of Month Date or Today's date" DEBLANK  AUTO-RETURN 
     LD_To AT ROW 12.91 COL 49.6 COLON-ALIGNED HELP
          "Enter End of Month Date or Today's date" DEBLANK  AUTO-RETURN 
     Bn_Print AT ROW 12.91 COL 94.2 HELP
          "Print Report"
     Btn_Cancel AT ROW 14.29 COL 94.2
     LC_UserID AT ROW 1.29 COL 7.4 COLON-ALIGNED
     LC_Station AT ROW 1.29 COL 66.6 COLON-ALIGNED
     LD_Today AT ROW 1.29 COL 92.2 COLON-ALIGNED
     REP-MSG1 AT ROW 14.24 COL 20.4 COLON-ALIGNED
     REP-MSG2 AT ROW 14.91 COL 20.4 COLON-ALIGNED
     RECT-4 AT ROW 2.52 COL 68.6
     RECT-1 AT ROW 1.14 COL 1.6
     RECT-2 AT ROW 2.52 COL 1.6
     " Options" VIEW-AS TEXT
          SIZE 8.8 BY .67 AT ROW 2.19 COL 69.6
          FONT 4
     " Print" VIEW-AS TEXT
          SIZE 5.8 BY .67 AT ROW 2.19 COL 3
          FONT 4
     SPACE(100.20) SKIP(12.85)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Third-Party Statement of Account":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN LC_FromGL IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LC_FromGLD IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FromPIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FromPINAc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LC_PrintOption IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_Station IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ToPIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ToPINAc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_UserID IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_From IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_To IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_FromPIN IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LI_FromPINSeq IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LI_ToPIN IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LI_ToPINSeq IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_RunBal IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_ShowAdjust IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Unposted IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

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
ON END-ERROR OF FRAME MAIN-FRAME /* Third-Party Statement of Account */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* Print */
DO:
   ASSIGN {&LIST-2}.
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   DISABLE {&LIST-2} Bn_Print
      WITH FRAME MAIN-FRAME.
   RUN ReportLogic.
   IF LI_Printed > 0 THEN DO:
      ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
      RUN util\ViewFilD.w (LC_RepName).
      ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   END.
   ASSIGN LL_Started = no.
   ENABLE {&LIST-2} Bn_Print
     WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO LC_PrintOption.
   IF LI_FromPIN:SENSITIVE THEN
      APPLY "ENTRY" TO LI_FromPIN.
   ELSE
      APPLY "ENTRY" TO LC_PrintOption.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   IF NOT LL_Started THEN RETURN.
   ASSIGN LL_Work = no.
   MESSAGE "Report is being Generated" SKIP(1)
           "You wish to Stop Printing?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     UPDATE LL_Work.
   IF NOT LL_WORK THEN RETURN NO-APPLY.
   ASSIGN LL_Stopped = yes.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_FromGL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FromGL MAIN-FRAME
ON HELP OF LC_FromGL IN FRAME MAIN-FRAME /* All A/c of G/L no */
DO:
   DEF VAR LC_RETURN AS CHAR   NO-UNDO.
   ASSIGN LC_RETURN = ?.
   RUN help\Chart-3.w (no, INPUT-OUTPUT LC_Return).
   IF LC_RETURN <> ? THEN DO:
      ASSIGN LC_FromGL:SCREEN-VALUE = STRING(ENTRY(1, LC_Return), "99-999-99.9")
             LC_FromGLD:SCREEN-VALUE = ENTRY(2, LC_Return).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FromGL MAIN-FRAME
ON LEAVE OF LC_FromGL IN FRAME MAIN-FRAME /* All A/c of G/L no */
DO:
   ASSIGN LC_FromGL = REPLACE(LC_FromGL:SCREEN-VALUE, "-", "")
          LC_FromGL = REPLACE(LC_FromGL, ".", "").
   IF LC_FromGL = "00000000" THEN DO:
      LC_FromGLD = "*** You Must Enter a G/L No ***".
      DISPLAY LC_FromGLD WITH FRAME MAIN-FRAME.
      RETURN.
   END.
   ELSE DO:
      FIND CHART WHERE CHART.GL_NO = LC_FromGL NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CHART THEN DO:
         MESSAGE "G/L No:" STRING(LC_FromGL,"99-999-99.9") "was Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN.
      END.
      LC_FromGLD = CHART.GL_Desc.
      DISPLAY LC_FromGLD WITH FRAME MAIN-FRAME.
      IF NOT CHART.GL_3rdParty THEN DO:
         MESSAGE "G/L No:" STRING(LC_FromGL,"99-999-99.9") "is NOT a 3rd-Party G/L A/c!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_PrintOption
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_PrintOption MAIN-FRAME
ON VALUE-CHANGED OF LC_PrintOption IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_PrintOption.
   CASE LC_PrintOption:
        WHEN "1" THEN DO:
            ASSIGN   LC_FromGL:SENSITIVE = no
                     LI_FromPIN:SENSITIVE = no
                     LI_FromPINSeq:SENSITIVE = no
                     LI_ToPIN:SENSITIVE = no
                     LI_ToPINSeq:SENSITIVE = no
                     LI_FromPIN = 0
                     LI_FromPINSeq = 0
                     LI_ToPIN = 99999999
                     LI_ToPINSeq = 99
                     LC_FromPIN:SCREEN-VALUE = ""
                     LC_FromPINAc:SCREEN-VALUE = ""
                     LC_ToPIN:SCREEN-VALUE    = ""
                     LC_ToPINAc:SCREEN-VALUE = "".
            DISPLAY  LI_FromPIN LI_FromPINSeq LI_ToPIN LI_ToPINSeq
               WITH  FRAME MAIN-FRAME.
         END.
        WHEN "2" THEN DO:
            ASSIGN   LC_FromGL:SENSITIVE = no
                     LI_FromPIN:SENSITIVE = yes
                     LI_FromPINSeq:SENSITIVE = yes
                     LI_ToPIN:SENSITIVE = no
                     LI_ToPINSeq:SENSITIVE = no
                     LI_ToPIN = 0
                     LI_ToPINSeq = 0
                     LC_ToPIN:SCREEN-VALUE    = ""
                     LC_ToPINAc:SCREEN-VALUE = "".
            DISPLAY  LI_FromPIN LI_FromPINSeq LI_ToPIN LI_ToPINSeq
               WITH  FRAME MAIN-FRAME.
         END.
        WHEN "3" THEN DO:
            ASSIGN   LC_FromGL:SENSITIVE = no
                     LI_FromPIN:SENSITIVE = yes
                     LI_FromPINSeq:SENSITIVE = yes
                     LI_ToPIN:SENSITIVE = yes
                     LI_ToPINSeq:SENSITIVE = yes.
         END.
        WHEN "4" THEN DO:
            ASSIGN   LC_FromGL:SENSITIVE = yes
                     LI_FromPIN:SENSITIVE = no
                     LI_FromPINSeq:SENSITIVE = no
                     LI_ToPIN:SENSITIVE = no
                     LI_ToPINSeq:SENSITIVE = no
                     LI_FromPIN = 0
                     LI_FromPINSeq = 0
                     LI_ToPIN = 99999999
                     LI_ToPINSeq = 99
                     LC_FromPIN:SCREEN-VALUE = ""
                     LC_FromPINAc:SCREEN-VALUE = ""
                     LC_ToPIN:SCREEN-VALUE    = ""
                     LC_ToPINAc:SCREEN-VALUE = "".
            DISPLAY  LI_FromPIN LI_FromPINSeq LI_ToPIN LI_ToPINSeq
               WITH  FRAME MAIN-FRAME.
         END.
   END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_FromPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_FromPIN MAIN-FRAME
ON HELP OF LI_FromPIN IN FRAME MAIN-FRAME /* From A/c no */
DO:
   DEF VAR LC_RETURN AS CHAR   NO-UNDO.
   ASSIGN LC_RETURN = ?.
   RUN help\Persons.w (no, "", INPUT-OUTPUT LC_RETURN).
   IF LC_RETURN <> ? THEN DO:
      ASSIGN LI_FromPIN:SCREEN-VALUE = ENTRY(1, LC_Return)
             LC_FromPIN:SCREEN-VALUE = ENTRY(2, LC_Return).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_FromPIN MAIN-FRAME
ON LEAVE OF LI_FromPIN IN FRAME MAIN-FRAME /* From A/c no */
DO:
   ASSIGN LI_FromPIN.
   IF LI_FromPIN = 0 THEN DO:
      IF LC_PrintOption = "2" THEN DO:
         MESSAGE "You Must Enter a PIN"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN LI_FromPINSeq = 0
             LI_FromPINSeq:SCREEN-VALUE = "00"
             LI_FromPINSeq:SENSITIVE = no
             LC_FromPIN:SCREEN-VALUE = ""
             LC_FromPINAc:SCREEN-VALUE = "".
   END.
   ELSE DO:
      RUN lib\GetPName.p (LI_FromPIN, yes, OUTPUT LC_FromPIN).
      DISPLAY LC_FromPIN
         WITH FRAME MAIN-FRAME.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
      IF LC_PrintOption = "2" THEN DO:
         ASSIGN LI_ToPIN = LI_FromPIN
                LI_ToPINSeq = LI_FromPINSeq
                LC_ToPIN    = LC_FromPIN
                LC_ToPINAc  = LC_FromPINAc.
         DISPLAY LI_ToPIN LI_ToPINSeq LC_ToPIN LC_ToPINAc
            WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         ASSIGN LI_FromPINSeq:SENSITIVE = yes.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_FromPINSeq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_FromPINSeq MAIN-FRAME
ON HELP OF LI_FromPINSeq IN FRAME MAIN-FRAME
DO:
   DEF VAR LC_RETURN AS CHAR   NO-UNDO.
   ASSIGN LC_RETURN = ?.
   RUN help\PIN_Seq.w (LI_FromPIN, no, INPUT-OUTPUT LC_RETURN).
   IF LC_RETURN <> ? THEN DO:
      ASSIGN LI_FromPINSeq:SCREEN-VALUE = ENTRY(1, LC_Return)
             LC_FromPINAc:SCREEN-VALUE = ENTRY(2, LC_Return).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_FromPINSeq MAIN-FRAME
ON LEAVE OF LI_FromPINSeq IN FRAME MAIN-FRAME
DO:
  ASSIGN LI_FromPINSeq.
  IF LI_FromPINSeq > 0 AND
     LI_FromPINSeq < 99 THEN DO:
     FIND ACCOUNTS WHERE ACCOUNTS.PIN = LI_FromPIN
                     AND ACCOUNTS.PIN_Seq = LI_FromPINSeq NO-LOCK NO-ERROR.
     IF NOT AVAILABLE ACCOUNTS THEN DO:
        ASSIGN LC_FromPINAc:SCREEN-VALUE = "*** A/c Not Found ***".
        RETURN NO-APPLY.
     END.
     ASSIGN LC_FromPINAc  = ACCOUNTS.Acc_Name
            LC_FromPINAc:SCREEN-VALUE = ACCOUNTS.Acc_Name.
     IF LC_PrintOption = "2" THEN DO:
        ASSIGN LI_ToPINSeq = LI_FromPINSeq
               LC_ToPINAc  = LC_FromPINAc.
        DISPLAY LI_ToPINSeq LC_ToPINAc
           WITH FRAME MAIN-FRAME.
     END.
  END.
  ELSE DO:
     IF LC_PrintOption = "2" THEN DO:
        MESSAGE "You must Specify an A/c No"
           VIEW-AS ALERT-BOX ERROR.
     END.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_ToPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_ToPIN MAIN-FRAME
ON HELP OF LI_ToPIN IN FRAME MAIN-FRAME /* To A/c no */
DO:
   DEF VAR LC_RETURN AS CHAR   NO-UNDO.
   ASSIGN LC_RETURN = ?.
   RUN help\Persons.w (no, "", INPUT-OUTPUT LC_Return).
   IF LC_RETURN <> ? THEN DO:
      ASSIGN LI_ToPIN:SCREEN-VALUE = ENTRY(1, LC_Return)
             LC_ToPIN:SCREEN-VALUE = ENTRY(2, LC_Return).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_ToPIN MAIN-FRAME
ON LEAVE OF LI_ToPIN IN FRAME MAIN-FRAME /* To A/c no */
DO:
   ASSIGN LI_ToPIN.
   IF LI_ToPIN = 99999999 THEN
      ASSIGN LI_ToPINSeq = 99
             LI_ToPINSeq:SCREEN-VALUE = "99"
             LI_ToPINSeq:SENSITIVE = no
             LC_ToPIN:SCREEN-VALUE    = ""
             LC_ToPINAc:SCREEN-VALUE = "".
   ELSE DO:
      ASSIGN LI_ToPINSeq:SENSITIVE = yes.
      RUN lib\GetPName.p (LI_ToPIN, yes, OUTPUT LC_ToPIN).
      DISPLAY LC_ToPIN
         WITH FRAME MAIN-FRAME.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_ToPINSeq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_ToPINSeq MAIN-FRAME
ON HELP OF LI_ToPINSeq IN FRAME MAIN-FRAME
DO:
   DEF VAR LC_RETURN AS CHAR   NO-UNDO.
   ASSIGN LC_RETURN = ?.
   RUN help\PIN_Seq.w (LI_FromPIN, no, INPUT-OUTPUT LC_RETURN).
   IF LC_RETURN <> ? THEN DO:
      ASSIGN LI_ToPINSeq:SCREEN-VALUE = ENTRY(1, LC_Return)
             LC_ToPINAc:SCREEN-VALUE = ENTRY(2, LC_Return).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_ToPINSeq MAIN-FRAME
ON LEAVE OF LI_ToPINSeq IN FRAME MAIN-FRAME
DO:
  ASSIGN LI_ToPINSeq.
  IF LI_ToPINSeq > 0 AND
     LI_ToPINSeq < 99 THEN DO:
     FIND ACCOUNTS WHERE ACCOUNTS.PIN = LI_ToPIN
                     AND ACCOUNTS.PIN_Seq = LI_ToPINSeq NO-LOCK NO-ERROR.
     IF NOT AVAILABLE ACCOUNTS THEN DO:
        ASSIGN LC_ToPINAc:SCREEN-VALUE = "*** A/c Not Found ***".
        RETURN NO-APPLY.
     END.
     ASSIGN LC_ToPINAc:SCREEN-VALUE = ACCOUNTS.Acc_Name.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
/* DO NOT CHANGE THIS CODE ************************/
ASSIGN LI_User          = GI_UserNo
       LC_UserID        = GC_UserID
       LD_Today         = TODAY
       LC_Station       = GC_Station
       LC_UserDir       = GC_Dir 
       LC_RepName       = LC_UserDir + {&REP_TEMP}
       LC_RepDate       = STRING(TODAY, "99/99/9999")
       LC_RepTime       = STRING(TIME, "HH:MM")
       LC_Fill          = FILL("-", 130)
       LC_AdjustCodes   = "M0,M1"
       LI_Printed       = 0.

/* Report Housekeeping Code **********************************************/


/* End of Report Housekeeping Code **************************************/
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
   /* Report Code ***********************************************/
   ASSIGN LD_From    = DATE(MONTH(TODAY),01,YEAR(TODAY))
          LD_To      = (IF MONTH(TODAY) = 12 
                           THEN DATE(12,31,YEAR(TODAY))
                           ELSE (DATE(MONTH(TODAY) + 1,01,YEAR(TODAY)) - 1))
          LL_Started = no.
   /* End of Report Code ****************************************/

   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME  _DEFAULT-ENABLE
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
  DISPLAY LC_PrintOption LL_RunBal LL_ShowAdjust LL_Unposted LC_FromGL 
          LC_FromGLD LI_FromPIN LI_FromPINSeq LC_FromPIN LC_FromPINAc LI_ToPIN 
          LI_ToPINSeq LC_ToPIN LC_ToPINAc LD_From LD_To LC_UserID LC_Station 
          LD_Today 
      WITH FRAME MAIN-FRAME.
  ENABLE LC_PrintOption LL_RunBal LL_ShowAdjust LL_Unposted LD_From LD_To 
         Bn_Print Btn_Cancel 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-FRAME 
PROCEDURE ErrorMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
  {incl\ErrorMsg.i}  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReportLogic MAIN-FRAME 
PROCEDURE ReportLogic :
/* -----------------------------------------------------------
   Purpose:     
   ----------------------------------------------------------- */
DEF VAR i           AS INT  NO-UNDO.                /* DO NOT CHANGE THIS LINE */
DEF VAR LC_STATUS   AS CHAR NO-UNDO.                /* DO NOT CHANGE THIS LINE */

DEF VAR LC_ADR1   AS CHAR NO-UNDO.
DEF VAR LC_ADR2   AS CHAR NO-UNDO.
DEF VAR LC_ADR3   AS CHAR NO-UNDO.
DEF VAR LC_POB    AS CHAR NO-UNDO.

DEF VAR LC_DEBIT  AS CHAR NO-UNDO.
DEF VAR LC_CREDIT AS CHAR NO-UNDO.
DEF VAR LC_MONTH  AS CHAR NO-UNDO.
DEF VAR LC_DBAL   AS CHAR NO-UNDO.                       
DEF VAR LC_CBAL   AS CHAR NO-UNDO.    

DEF VAR LD_DBAL   AS DEC  NO-UNDO.                       
DEF VAR LD_CBAL   AS DEC  NO-UNDO.      
DEF VAR J         AS INT  NO-UNDO.
DEF VAR LI_Page   AS INT  NO-UNDO.
DEF VAR LI_Work   AS INT  NO-UNDO.

DEF VAR LD_DEBIT  AS DEC  NO-UNDO.
DEF VAR LD_CREDIT AS DEC  NO-UNDO.

DEF VAR LL_Skip   AS LOG  NO-UNDO.

DEF VAR LC_FullName  AS CHAR        NO-UNDO.
DEF VAR LC_Note      AS CHAR        NO-UNDO.
DEF VAR LC_Libelle   AS CHAR        NO-UNDO.
DEF VAR LC_RunBal    AS CHAR        NO-UNDO.
DEF VAR LC_RunBalD   AS CHAR        NO-UNDO.
DEF VAR LD_FromBOM   AS DATE        NO-UNDO.
DEF VAR LC_Libelle1  AS CHAR        NO-UNDO.
DEF VAR LC_libelle2  AS CHAR        NO-UNDO.
DEF VAR LC_Libelle3  AS CHAR        NO-UNDO.
DEF VAR li_BPosition AS int         NO-UNDO.




/* TEMPLATE CODE ***********************/
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName) PAGED PAGE-SIZE {&PAGE_LENGTH}.
VIEW STREAM R-STREAM FRAME REP-Header.
ASSIGN LL_Started = yes
       LL_Stopped = no
       LC_Note    = (IF LL_Unposted THEN "(INCL.UNPOSTED DOC.)" ELSE "")
       LD_FromBOM = DATE(Month(LD_From), 1, Year(LD_From)).

/* END OF TEMPLATE CODE ***********************/

/* FORMS DEFINITION:    *********************************************/
   FORM HEADER
       SKIP (4) /*request 9091*/
        GC_CoName                      AT  1    FORMAT "X(40)"
        "STATEMENT OF ACCOUNT"         AT 45
          "Page:"                      TO 97
          LI_Page                      TO 101   FORMAT ">>9" SKIP
        LC_Note                        AT 45    FORMAT "X(20)" 
        LC_FullName                    AT 1     FORMAT "X(60)"
          "------- PERIOD -------"     AT 80
        LC_Adr1                        AT 1 FORMAT "X(40)"
          "From:    "                  AT 80
          LD_From                      FORMAT "99/99/9999" SKIP
        LC_Adr2                        AT 1 FORMAT "X(40)"
          "To:    "                    AT 82
          LD_To                        FORMAT "99/99/9999" SKIP
        LC_Adr3                        AT 1 FORMAT "X(40)"
        LC_POB                         AT 1 FORMAT "X(40)"
          "------ CURRENCY ------"     AT 80
          CURRENCY.Cur_Desc            AT 80
        "A/c no:"                      AT 1
           ACCOUNTS.PIN
           "-"
           ACCOUNTS.PIN_Seq
           ACCOUNTS.Acc_Name                            SKIP(1)
        " D a t e   Reference    U D  e  s  c  r  i  p  t  i  o  n          D E B I T          C R E D I T    " AT 1 
        LC_RunBal     FORMAT "X(22)"
        "---------- ------------ - ----------------------------------- ------------------- -------------------" AT 1
        LC_RunBalD    FORMAT "X(22)"
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* REPORT LOGIC STARTS HERE ********************************** */
DO WITH FRAME MAIN-FRAME:
   IF LL_RunBal THEN
      ASSIGN LC_RunBal  = "  RUNNING BALANCE/ C/Y"
             LC_RunBalD = "----------------------".
   ELSE
      ASSIGN LC_RunBal  = ""
             LC_RunBalD = "".
   SESSION:SET-WAIT-STATE("GENERAL").
   FOR EACH ACCOUNTS WHERE ACCOUNTS.PIN     >= LI_FromPIN
                       AND ACCOUNTS.PIN_Seq >= LI_FromPINSeq 
                       AND ACCOUNTS.PIN     <= LI_ToPIN 
                       AND ACCOUNTS.PIN_Seq <= LI_ToPINSeq
                       AND (LC_PrintOption <> "4" OR 
                            ACCOUNTS.GL_No = LC_FromGL) NO-LOCK,
       EACH PERSONS  WHERE PERSONS.PIN = ACCOUNTS.PIN NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.Cur_Code = ACCOUNTS.Cur_Code NO-LOCK,
       EACH GLDOCDET WHERE GLDOCDET.PIN     = ACCOUNTS.PIN 
                       AND GLDOCDET.PIN_Seq = ACCOUNTS.PIN_Seq 
                       AND GLDOCDET.Doc_Date >= LD_From
                       AND GLDOCDET.Doc_Date <= LD_To  NO-LOCK,
       EACH GLDOCHDR OF GLDOCDET NO-LOCK,
       EACH TPACCTF  WHERE TPACCTF.Fiscal_Year = STRING(YEAR(LD_From),"9999")
                       AND TPACCTF.PIN         = ACCOUNTS.PIN 
                       AND TPACCTF.PIN_Seq     = ACCOUNTS.PIN_Seq NO-LOCK
       BREAK BY ACCOUNTS.PIN
             BY ACCOUNTS.PIN_Seq
             BY GLDOCHDR.Doc_Date
             BY GLDOCHDR.Fiscal_Year 
             BY GLDOCHDR.Station_No 
             BY GLDOCHDR.Doc_No:
       
       IF FIRST-OF(ACCOUNTS.PIN) OR 
          FIRST-OF(ACCOUNTS.PIN_Seq) THEN DO: 

          FIND ADDRESS OF ACCOUNTS NO-LOCK NO-ERROR.
          IF AVAILABLE ADDRESS THEN 
             ASSIGN LC_ADR1 = ADDRESS.Adr_Line1
                    LC_ADR2 = ADDRESS.Adr_Line2
                    LC_ADR2 = ADDRESS.Adr_Line3
                    LC_POB  = ADDRESS.Adr_Pobox.
          ELSE DO:
             LI_Work = (IF PERSONS.Col_Adr = 0 THEN 1 ELSE PERSONS.Col_Adr).
             FIND FIRST ADDRESS WHERE ADDRESS.PIN = PERSONS.PIN
                                  AND ADDRESS.Adr_Seq = LI_Work NO-LOCK NO-ERROR.
             IF NOT AVAILABLE ADDRESS THEN
                ASSIGN LC_ADR1 = ""
                       LC_ADR2 = " (NO ADDRESS ON FILE)"
                       LC_ADR2 = ""
                       LC_POB  = "".
             ELSE
                ASSIGN LC_ADR1 = ADDRESS.Adr_Line1
                       LC_ADR2 = ADDRESS.Adr_Line2
                       LC_ADR2 = ADDRESS.Adr_Line3
                       LC_POB  = (IF ADDRESS.Adr_Pobox = "" THEN ""
                                     ELSE "P.O.Box: " + ADDRESS.Adr_Pobox).
          END.

          LC_FullName = {incl\FullName.i}.
          PAGE STREAM R-STREAM.
          
          /* Initialisation des totaux */          
          ASSIGN LD_DEBIT  = 0
                 LD_CREDIT = 0
                 LD_DBAL   = TPACCTF.FC_Debit[13]
                 LD_CBAL   = TPACCTF.FC_Credit[13]
                 LI_Page   = 1.
          IF MONTH(LD_From) = 1 THEN DO:
             ASSIGN LC_MONTH = "END 12" + "/" + STRING((YEAR(LD_From) - 1),"9999").          
          END.
          ELSE DO:
             ASSIGN LC_MONTH = "END " + STRING((MONTH(LD_From) - 1),"99") + "/" + STRING(YEAR(LD_From),"9999")
                    J = 1.
             DO WHILE J <= (MONTH(LD_From) - 1):
                ASSIGN LD_DBAL = LD_DBAL + TPACCTF.FC_Debit[J]
                       LD_CBAL = LD_CBAL + TPACCTF.FC_Credit[J].
                J = J + 1.       
             END.
          END. 
          /* Compute Balance until LD_From - 1 */
          IF DAY(LD_From) > 1 THEN DO:
             LC_MONTH = STRING((LD_From - 1),"99/99/9999").
             /* MESSAGE "From:" LD_FromBOM "Totals:" LD_DBal LD_CBal SKIP
                     "  To:" LD_From    "Bal:" (LD_DBAL  - LD_CBAL). */
             FOR EACH B-GLDOCDET WHERE B-GLDOCDET.PIN     = ACCOUNTS.PIN 
                                   AND B-GLDOCDET.PIN_Seq = ACCOUNTS.PIN_Seq 
                                   AND B-GLDOCDET.Doc_Date >= LD_FromBOM
                                   AND B-GLDOCDET.Doc_Date <  LD_From NO-LOCK,
                 EACH B-GLDOCHDR  OF B-GLDOCDET NO-LOCK:
                 IF NOT B-GLDOCHDR.Balanced OR
                    NOT B-GLDOCHDR.Posted THEN NEXT.
                 IF B-GLDOCDET.FC_Amount < 0 THEN 
                    ASSIGN LD_DBAL = LD_DBAL - B-GLDOCDET.FC_Amount.         
                 ELSE 
                    ASSIGN LD_CBAL = LD_CBAL + B-GLDOCDET.FC_Amount.      
             END.
             /* MESSAGE "From:" LD_FromBOM "Totals:" LD_DBal LD_CBal SKIP
                     "  To:" LD_From    "Bal:" (LD_DBAL  - LD_CBAL). */
          END.
          
          IF LD_DBAL > LD_CBAL THEN              
               ASSIGN LC_DBAL = STRING((LD_DBAL  - LD_CBAL ),">>>,>>>,>>>,>>9.99<")
                      LC_CBAL = "".   
          ELSE ASSIGN LC_DBAL = ""
                      LC_CBAL = STRING((LD_CBAL  - LD_DBAL ),">>>,>>>,>>>,>>9.99<").                  

          DISPLAY STREAM R-STREAM
                  "BALANCE AT " + LC_MONTH AT 23 FORMAT "X(39)"
                  LC_DBAL                            FORMAT "X(19)"
                  LC_CBAL                            FORMAT "X(19)" SKIP(1)
             WITH FRAME REP-BALBOP WIDTH {&PAGE_WIDTH} 
                     NO-LABELS NO-BOX STREAM-IO.
       END.  /* IF FITST-OF(ACCOUNTS.PIN... */

       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE.
       
       /* Detail Processing */
       PRINT-ONE:
       DO:
           IF NOT GLDOCHDR.Balanced THEN LEAVE PRINT-ONE.
           IF NOT GLDOCHDR.Posted THEN DO:
              IF NOT LL_Unposted THEN LEAVE PRINT-ONE.
           END.
           ASSIGN LL_Skip = no.
           IF NOT LL_ShowAdjust THEN DO:
              IF LOOKUP(GLDOCHDR.Doc_Source, LC_AdjustCodes) > 0 THEN LL_Skip = yes.
           END.
           IF NOT LL_Skip THEN DO:
              ASSIGN LI_Printed = LI_Printed + 1
                     LC_Libelle = GLDOCDET.Doc_Libelle.
              ASSIGN REP-MSG1 = "A/c: " + STRING(ACCOUNTS.PIN, ">>>>>>>9") + "-" +
                                          STRING(ACCOUNTS.PIN_Seq, "99") + " " + ACCOUNTS.Acc_Name
                     REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
              DISPLAY REP-MSG1
                      REP-MSG2
                 WITH FRAME MAIN-FRAME.
       
              IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 4) THEN DO:
                 ASSIGN LI_Page = LI_Page + 1.
                 PAGE STREAM R-STREAM.
              END.

              IF GLDOCDET.FC_Amount < 0 THEN 
                 ASSIGN LC_DEBIT  = STRING(ABSOLUTE(GLDOCDET.FC_Amount),">>>,>>>,>>>,>>9.99<")
                        LC_CREDIT = FILL(" ",19)
                        LD_DEBIT  = LD_DEBIT - GLDOCDET.FC_Amount.         
              ELSE 
                 ASSIGN LC_DEBIT  = FILL(" ",19)
                        LC_CREDIT = STRING(ABSOLUTE(GLDOCDET.FC_Amount),">>>,>>>,>>>,>>9.99<")
                        LD_CREDIT = LD_CREDIT + GLDOCDET.FC_Amount.      
              ASSIGN LC_Libelle1 = LC_Libelle
                     LC_Libelle2 = ""
                     LC_Libelle3 = "" .
              IF LENGTH(TRIM(LC_Libelle1)) > 35 THEN DO:
                  ASSIGN Li_BPosition = R-INDEX(SUBSTR(LC_libelle,1,35)," ")
                         LC_Libelle1  = SUBSTR(LC_Libelle,1,Li_Bposition)
                         LC_Libelle2  = SUBSTR(LC_Libelle,Li_Bposition + 1 ).
                  IF LENGTH(TRIM(LC_Libelle2)) > 35 THEN DO:
                      ASSIGN Li_BPosition = R-INDEX(SUBSTR(LC_libelle2,1,35)," ")
                             LC_Libelle2  = SUBSTR(LC_Libelle2,1,Li_Bposition)
                             LC_Libelle3  = SUBSTR(LC_Libelle2,Li_Bposition + 1 ).

                  END.
              END.
              DISPLAY STREAM R-STREAM
                  GLDOCDET.Doc_Date        FORMAT "99/99/9999"
                  STRING(GLDOCDET.Station_No,">>99") + "/" + STRING(GLDOCDET.Doc_No,"9999999")
                                                FORMAT "X(12)"
                  GLDOCHDR.Posted          FORMAT "/*" 
                  LC_Libelle1               FORMAT "X(35)" 
                  LC_DEBIT                 FORMAT "X(19)"  
                  LC_CREDIT                FORMAT "X(19)"  
                  ((LD_CBAL - LD_DBAL) + (LD_CREDIT - LD_DEBIT))   
                                           COLUMN-LABEL "Running Balance" FORMAT ">>>,>>>,>>>,>>9.99< DR" 
                                             WHEN LL_RunBal
                 WITH FRAME REP-Detail DOWN WIDTH {&PAGE_WIDTH} 
                         NO-LABELS NO-BOX STREAM-IO.
              IF LC_Libelle2 <> "" THEN     DO:         
                  DOWN STREAM R-Stream 1 WITH FRAME REP-Detail.
                  DISP STREAM R-Stream
                  LC_Libelle2 @ LC_Libelle1
                  
                   WITH FRAME REP-Detail DOWN
                       WIDTH {&PAGE_WIDTH}    
                          NO-LABELS NO-BOX STREAM-IO.               
              END.
              IF LC_Libelle3 <> "" THEN     DO:         
                  DOWN STREAM R-Stream 1 WITH FRAME REP-Detail.
                  DISP STREAM R-Stream
                  LC_Libelle3 @ LC_Libelle1
                  
                   WITH FRAME REP-Detail DOWN
                       WIDTH {&PAGE_WIDTH}    
                          NO-LABELS NO-BOX STREAM-IO.               
              END.

           END.
       END.
       IF LAST-OF(ACCOUNTS.PIN) OR 
          LAST-OF(ACCOUNTS.PIN_Seq) THEN DO:                              
          DISPLAY STREAM R-STREAM
                  "" SKIP
                  "TOTALS "             AT 23           FORMAT "X(39)" 
                  STRING(LD_DEBIT, ">>>,>>>,>>>,>>9.99<")   FORMAT "X(19)" 
                  STRING(LD_CREDIT,">>>,>>>,>>>,>>9.99<")   FORMAT "X(19)"
             WITH FRAME REP-TOTALS WIDTH {&PAGE_WIDTH} 
                     NO-LABELS NO-BOX STREAM-IO.
     
          ASSIGN LD_DEBIT  = LD_DEBIT  + LD_DBAL
                 LD_CREDIT = LD_CREDIT + LD_CBAL.

          IF LD_DEBIT > LD_CREDIT THEN 
             ASSIGN LC_DBAL = STRING((LD_DEBIT - LD_CREDIT),">>>,>>>,>>>,>>9.99<")
                    LC_CBAL = FILL(" ",19).
          ELSE 
              ASSIGN LC_DBAL = FILL(" ",19)
                     LC_CBAL = STRING((LD_CREDIT - LD_DEBIT),">>>,>>>,>>>,>>9.99<"). 

          DISPLAY STREAM R-STREAM
                  "BALANCE AT " + STRING(LD_To,"99/99/9999") AT 23    FORMAT "X(39)" 
                  LC_DBAL               FORMAT "X(19)" 
                  LC_CBAL               FORMAT "X(19)" SKIP 
            WITH FRAME BAL-END WIDTH {&PAGE_WIDTH} 
                    NO-LABELS NO-BOX STREAM-IO.
            PAGE STREAM R-STREAM. 
       END. /* IF LAST-OF(ACCOUNTS.PIN)... */ 
   END. /* FOR EACH... */
END.
/*** END OF REPORT MAIN-LOGIC ********************************************/

IF LL_Stopped THEN DO:
   DISPLAY STREAM R-STREAM 
           "*** REPORT CANCELLED BY USER ***"
      WITH FRAME REP-STOPPED WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
END.

/* CLOSE PRINTER FILE */
OUTPUT STREAM R-STREAM CLOSE.
SESSION:SET-WAIT-STATE("").
ASSIGN LL_Started = no
       REP-MSG1 = (IF LL_Stopped 
                      THEN "Printing was Stopped by User."
                      ELSE (IF LI_Printed > 0 
                               THEN "Printing Normally Terminated."
                               ELSE "Nothing to Print!"))
       REP-MSG2:VISIBLE = no.
DISPLAY REP-MSG1
   WITH FRAME MAIN-FRAME.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData MAIN-FRAME 
PROCEDURE ValidateData :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LD_From = ? THEN DO:
      RUN ErrorMsg ("Missing Starting Date!").
      APPLY "ENTRY" TO LD_From.
      RETURN "ERROR".
   END.
   IF LD_From > TODAY THEN DO:
      RUN ErrorMsg ("Invalid Starting Date!").
      APPLY "ENTRY" TO LD_From.
      RETURN "ERROR".
   END.
   IF LD_To = ? THEN DO:
      RUN ErrorMsg ("Missing Ending Date!").
      APPLY "ENTRY" TO LD_To.
      RETURN "ERROR".
   END.
   IF LD_To < LD_From THEN DO:
      RUN ErrorMsg ("Invalid Ending Date!").
      APPLY "ENTRY" TO LD_From.
      RETURN "ERROR".
   END.
   IF LI_FromPIN > LI_ToPIN THEN DO:
      RUN ErrorMsg ("Invalid Ending A/c no!").
      APPLY "ENTRY" TO LI_FromPIN.
      RETURN "ERROR".
   END.
   IF LC_PrintOption = "3" THEN DO:
      IF ((LI_FromPIN * 100) + LI_FromPINSeq) > 
         ((LI_ToPIN   * 100) + LI_ToPINSeq) THEN DO:
         RUN ErrorMsg ("Invalid Ending A/c no!").
         APPLY "ENTRY" TO LI_FromPIN.
         RETURN "ERROR".
      END.
   END.
   ELSE DO:
      IF LC_PrintOption = "4" THEN DO:
         IF LC_FromGL = "00000000" THEN DO:
            RUN ErrorMsg ("Invalid G/L no!").
            APPLY "ENTRY" TO LC_FromGL.
            RETURN "ERROR".
         END.
         FIND CHART WHERE CHART.GL_NO = LC_FromGL NO-LOCK NO-ERROR.
         IF NOT AVAILABLE CHART THEN DO:
            MESSAGE "G/L No:" STRING(LC_FromGL,"99-999-99.9") "was Not Found!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            APPLY "ENTRY" TO LC_FromGL.
            RETURN "ERROR".
         END.
         IF NOT CHART.GL_3rdParty THEN DO:
            MESSAGE "G/L No:" STRING(LC_FromGL,"99-999-99.9") "is NOT a 3rd-Party G/L A/c!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            APPLY "ENTRY" TO LC_FromGL.
            RETURN "ERROR".
         END.
      END.
   END.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

