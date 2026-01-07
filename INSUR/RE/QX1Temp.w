&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\re\QX1Temp.w
  Description: Update Yearly QX Rates 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER PC_Action AS CHAR NO-UNDO.
DEF PARAMETER BUFFER QXTABLE FOR QXTABLE.
&ELSE
DEF VAR PC_Action AS CHAR INIT "Edit" NO-UNDO.
FIND QXTABLE WHERE QXTABLE.QXCode = "1"
               AND QXTABLE.QXTable = "A01" NO-LOCK NO-ERROR.
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR i            AS INT    NO-UNDO.
DEF VAR j            AS INT    NO-UNDO.
DEF VAR LI_Work      AS INT    NO-UNDO.
DEF VAR LL_Work      AS LOG    NO-UNDO.
DEF VAR LC_Rates     AS CHAR   NO-UNDO.
DEF VAR LC_Errors    AS CHAR   NO-UNDO.
DEF VAR PC_Rates     AS CHAR   NO-UNDO.
DEF VAR LL_Update    AS LOG    NO-UNDO.
DEF VAR LC_Family    AS CHAR   NO-UNDO.

DEF TEMP-TABLE   QXTEMP  NO-UNDO LIKE QXTEMP.

DEF STREAM D-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME QX-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES QXTEMP

/* Definitions for BROWSE QX-BRW                                        */
&Scoped-define FIELDS-IN-QUERY-QX-BRW QXTEMP.QxAge QXTEMP.R[1] ~
QXTEMP.QxAge + 20 QXTEMP.R[2] QXTEMP.QxAge + 40 QXTEMP.R[3] ~
QXTEMP.QxAge + 60 QXTEMP.R[4] QXTEMP.QxAge + 80 QXTEMP.R[5] ~
QXTEMP.QxAge + 100 QXTEMP.R[6] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-QX-BRW QXTEMP.R[1] QXTEMP.R[2] ~
QXTEMP.R[3] QXTEMP.R[4] QXTEMP.R[5] QXTEMP.R[6] 
&Scoped-define ENABLED-TABLES-IN-QUERY-QX-BRW QXTEMP
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-QX-BRW QXTEMP
&Scoped-define QUERY-STRING-QX-BRW FOR EACH QXTEMP NO-LOCK
&Scoped-define OPEN-QUERY-QX-BRW OPEN QUERY QX-BRW FOR EACH QXTEMP NO-LOCK.
&Scoped-define TABLES-IN-QUERY-QX-BRW QXTEMP
&Scoped-define FIRST-TABLE-IN-QUERY-QX-BRW QXTEMP


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS QXTABLE.QXGender 
&Scoped-define ENABLED-TABLES QXTABLE
&Scoped-define FIRST-ENABLED-TABLE QXTABLE
&Scoped-Define ENABLED-OBJECTS QX-BRW Btn_Cancel LC_Gender Btn_SumpRates ~
Btn_LoadRates Btn_Print Btn_Compute Btn_Undo Btn_Save 
&Scoped-Define DISPLAYED-FIELDS QXTABLE.QXTable QXTABLE.QXGender ~
QXTABLE.QXFemaleAge QXTABLE.QXFemaleLoading QXTABLE.QXTblDesc 
&Scoped-define DISPLAYED-TABLES QXTABLE
&Scoped-define FIRST-DISPLAYED-TABLE QXTABLE
&Scoped-Define DISPLAYED-OBJECTS LC_Gender 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24 TOOLTIP "Exit Process"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Compute 
     IMAGE-UP FILE "icons\calc-u":U
     IMAGE-DOWN FILE "icons\calc-d":U
     IMAGE-INSENSITIVE FILE "icons\calc-i":U
     LABEL "Compute Rates..." 
     SIZE 7.2 BY 1.62 TOOLTIP "Compute Rates...".

DEFINE BUTTON Btn_LoadRates 
     IMAGE-UP FILE "icons\import-u":U
     IMAGE-DOWN FILE "icons\import-d":U
     IMAGE-INSENSITIVE FILE "icons\import-i":U
     LABEL "Load Rates..." 
     SIZE 7.2 BY 1.62 TOOLTIP "Load Rates from a Text File".

DEFINE BUTTON Btn_Print 
     IMAGE-UP FILE "icons\print-u":U
     IMAGE-DOWN FILE "icons\print-d":U
     IMAGE-INSENSITIVE FILE "icons\print-i":U
     LABEL "Print Rates" 
     SIZE 7.2 BY 1.62 TOOLTIP "Print Rates".

DEFINE BUTTON Btn_Save 
     IMAGE-UP FILE "icons\save-u95":U
     LABEL "Save" 
     SIZE 7.2 BY 1.62 TOOLTIP "Save Rates"
     FONT 4.

DEFINE BUTTON Btn_SumpRates 
     IMAGE-UP FILE "icons\export-u":U
     IMAGE-DOWN FILE "icons\export-d":U
     IMAGE-INSENSITIVE FILE "icons\export-i":U
     LABEL "Dump Rates..." 
     SIZE 7.2 BY 1.62 TOOLTIP "Dump Rates to a Text File".

DEFINE BUTTON Btn_Undo 
     IMAGE-UP FILE "adeicon\cross":U
     LABEL "Undo Changes" 
     SIZE 7.2 BY 1.62 TOOLTIP "Undo Changes and Reset Table".

DEFINE VARIABLE LC_Gender AS CHARACTER INITIAL "M" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Male", "M",
"Female", "F"
     SIZE 12.2 BY 1.86 TOOLTIP "Select Table to Update"
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-20
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 122.2 BY 2.71.

DEFINE RECTANGLE RECT-21
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16 BY 2.52.

DEFINE RECTANGLE RECT-22
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 23 BY 3.76.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY QX-BRW FOR 
      QXTEMP SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE QX-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS QX-BRW MAIN-FRAME _STRUCTURED
  QUERY QX-BRW DISPLAY
      QXTEMP.QxAge FORMAT ">>9":U COLUMN-BGCOLOR 14
      QXTEMP.R[1] COLUMN-LABEL " Rate/mil" FORMAT ">>9.999":U
      QXTEMP.QxAge + 20 COLUMN-LABEL "Age" FORMAT ">>9":U COLUMN-BGCOLOR 14
      QXTEMP.R[2] COLUMN-LABEL " Rate/mil" FORMAT ">>9.999":U
      QXTEMP.QxAge + 40 COLUMN-LABEL "Age" FORMAT ">>9":U COLUMN-BGCOLOR 14
      QXTEMP.R[3] COLUMN-LABEL " Rate/mil" FORMAT ">>9.999":U
      QXTEMP.QxAge + 60 COLUMN-LABEL "Age" FORMAT ">>9":U COLUMN-BGCOLOR 14
      QXTEMP.R[4] COLUMN-LABEL " Rate/mil" FORMAT ">>9.999":U
      QXTEMP.QxAge + 80 COLUMN-LABEL "Age" FORMAT ">>9":U COLUMN-BGCOLOR 14
      QXTEMP.R[5] COLUMN-LABEL " Rate/mil" FORMAT ">>9.999":U
      QXTEMP.QxAge + 100 COLUMN-LABEL "Age" FORMAT ">>9":U COLUMN-BGCOLOR 14
      QXTEMP.R[6] COLUMN-LABEL " Rate/mil" FORMAT ">>9.999":U
  ENABLE
      QXTEMP.R[1]
      QXTEMP.R[2]
      QXTEMP.R[3]
      QXTEMP.R[4]
      QXTEMP.R[5]
      QXTEMP.R[6]
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 98.6 BY 18.14
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     QXTABLE.QXTable AT ROW 1.43 COL 7.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 16.8 BY 1.05
          BGCOLOR 14 FGCOLOR 1 FONT 8
     QXTABLE.QXGender AT ROW 1.43 COL 77.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Same for Both", "1":U,
"Seperate Tables", "2":U
          SIZE 19.8 BY 2.24 TOOLTIP "Gender Option"
          FGCOLOR 4 
     QXTABLE.QXFemaleAge AT ROW 1.43 COL 108 COLON-ALIGNED
          LABEL "Female Age" FORMAT "->9 years"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05 TOOLTIP "Female Age Adjustment"
          BGCOLOR 1 FGCOLOR 15 FONT 8
     QXTABLE.QXFemaleLoading AT ROW 2.52 COL 108 COLON-ALIGNED
          LABEL "x Loading"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05 TOOLTIP "Female Rate Loading"
          BGCOLOR 1 FGCOLOR 15 FONT 8
     QXTABLE.QXTblDesc AT ROW 2.67 COL 7 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 67.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     QX-BRW AT ROW 3.95 COL 1.6
     Btn_Cancel AT ROW 4.19 COL 118.2
     LC_Gender AT ROW 4.57 COL 102.6 NO-LABEL
     Btn_SumpRates AT ROW 7.14 COL 101.4
     Btn_LoadRates AT ROW 7.14 COL 108.6
     Btn_Print AT ROW 7.14 COL 115.8
     Btn_Compute AT ROW 8.95 COL 101.4
     Btn_Undo AT ROW 8.95 COL 108.6
     Btn_Save AT ROW 8.95 COL 115.8 HELP
          "View Rates"
     RECT-20 AT ROW 1.14 COL 1.6
     RECT-21 AT ROW 4.19 COL 100.8
     RECT-22 AT ROW 7.05 COL 100.8
     " Select Table" VIEW-AS TEXT
          SIZE 13.6 BY .62 AT ROW 3.86 COL 101.8
     SPACE(8.99) SKIP(17.65)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Age Related Table".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB QX-BRW QXTblDesc MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

ASSIGN 
       QX-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 1.

/* SETTINGS FOR FILL-IN QXTABLE.QXFemaleAge IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN QXTABLE.QXFemaleLoading IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN QXTABLE.QXTable IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN QXTABLE.QXTblDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-20 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-21 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-22 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE QX-BRW
/* Query rebuild information for BROWSE QX-BRW
     _TblList          = "ims.QXTEMP"
     _FldNameList[1]   > ims.QXTEMP.QxAge
"QXTEMP.QxAge" ? ">>9" "integer" 14 ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.QXTEMP.R[1]
"QXTEMP.R[1]" " Rate/mil" ? "decimal" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"QXTEMP.QxAge + 20" "Age" ">>9" ? 14 ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.QXTEMP.R[2]
"QXTEMP.R[2]" " Rate/mil" ? "decimal" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"QXTEMP.QxAge + 40" "Age" ">>9" ? 14 ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.QXTEMP.R[3]
"QXTEMP.R[3]" " Rate/mil" ? "decimal" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"QXTEMP.QxAge + 60" "Age" ">>9" ? 14 ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.QXTEMP.R[4]
"QXTEMP.R[4]" " Rate/mil" ? "decimal" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > "_<CALC>"
"QXTEMP.QxAge + 80" "Age" ">>9" ? 14 ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > ims.QXTEMP.R[5]
"QXTEMP.R[5]" " Rate/mil" ? "decimal" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[11]   > "_<CALC>"
"QXTEMP.QxAge + 100" "Age" ">>9" ? 14 ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[12]   > ims.QXTEMP.R[6]
"QXTEMP.R[6]" " Rate/mil" ? "decimal" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE QX-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Age Related Table */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON ENDKEY OF FRAME MAIN-FRAME /* Age Related Table */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Age Related Table */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Done */
DO:
   IF LL_Update THEN DO:
      LL_Work = yes.
      MESSAGE "Would you like to Commit Changes before Leaving?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm"
       UPDATE LL_Work.
      IF LL_Work THEN DO:
         RUN SaveRates.
         IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
      END.
   END.
   APPLY "GO" TO FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Compute
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Compute MAIN-FRAME
ON CHOOSE OF Btn_Compute IN FRAME MAIN-FRAME /* Compute Rates... */
DO:
   RUN SetRates.
   RUN insur\re\QxCalc.w (INPUT-OUTPUT LC_Rates).
   RUN CreateTable("Refresh").
   QX-BRW:REFRESH().
   LL_Update = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_LoadRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_LoadRates MAIN-FRAME
ON CHOOSE OF Btn_LoadRates IN FRAME MAIN-FRAME /* Load Rates... */
DO:
   RUN LoadRates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print MAIN-FRAME
ON CHOOSE OF Btn_Print IN FRAME MAIN-FRAME /* Print Rates */
DO:
   RUN PrintRates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Save MAIN-FRAME
ON CHOOSE OF Btn_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN SaveRates.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   MESSAGE "Rates were Saved."
         VIEW-AS ALERT-BOX INFORMATION.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_SumpRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_SumpRates MAIN-FRAME
ON CHOOSE OF Btn_SumpRates IN FRAME MAIN-FRAME /* Dump Rates... */
DO:
   RUN DumpRates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Undo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Undo MAIN-FRAME
ON CHOOSE OF Btn_Undo IN FRAME MAIN-FRAME /* Undo Changes */
DO:
   ASSIGN LL_Work = no.
   MESSAGE "All Changes made so far will be Lost" SKIP(1)
           "Sure you want to Undo All Changes?"
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm"
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   
   ASSIGN LC_Rates  = PC_Rates
          LL_Update = no.
   RUN CreateTable ("Undo").
   QX-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Gender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Gender MAIN-FRAME
ON VALUE-CHANGED OF LC_Gender IN FRAME MAIN-FRAME
DO:
   IF LL_Update THEN DO:
      LL_Work = yes.
      MESSAGE "Would you like to Commit Changes before Leaving?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm"
       UPDATE LL_Work.
      IF LL_Work THEN DO:
         RUN SaveRates.
         IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
      END.
   END.

   ASSIGN {&SELF-NAME}.
   FIND QXRATES WHERE QXRATES.QX_Code   = QXTABLE.QxCode
                  AND QXRATES.QX_Table  = QXTABLE.QxTable
                  AND QXRATES.QX_Gender = LC_Gender 
                  AND QXRATES.QX_Age    = 0 NO-LOCK NO-ERROR.
   IF NOT AVAILABLE QXRATES THEN DO:
      MESSAGE "Could not Find Table:" 
              QXTABLE.QxCode + "/" + QXTABLE.QxTable + ":" + LC_Gender
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN PC_Rates = QXRATES.QX_Rates
          LC_Rates = QXRATES.QX_Rates.
   RUN CreateTable ("Update").
   QX-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME QX-BRW
&Scoped-define SELF-NAME QX-BRW
&Scoped-define SELF-NAME QXTEMP.R[1]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTEMP.R[1] QX-BRW _BROWSE-COLUMN MAIN-FRAME
ON LEAVE OF QXTEMP.R[1] IN BROWSE QX-BRW /*  Rate/mil */
DO:
   LL_Update = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTEMP.R[2]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTEMP.R[2] QX-BRW _BROWSE-COLUMN MAIN-FRAME
ON LEAVE OF QXTEMP.R[2] IN BROWSE QX-BRW /*  Rate/mil */
DO:
   LL_Update = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTEMP.R[3]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTEMP.R[3] QX-BRW _BROWSE-COLUMN MAIN-FRAME
ON LEAVE OF QXTEMP.R[3] IN BROWSE QX-BRW /*  Rate/mil */
DO:
   LL_Update = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTEMP.R[4]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTEMP.R[4] QX-BRW _BROWSE-COLUMN MAIN-FRAME
ON LEAVE OF QXTEMP.R[4] IN BROWSE QX-BRW /*  Rate/mil */
DO:
   LL_Update = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTEMP.R[5]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTEMP.R[5] QX-BRW _BROWSE-COLUMN MAIN-FRAME
ON LEAVE OF QXTEMP.R[5] IN BROWSE QX-BRW /*  Rate/mil */
DO:
   LL_Update = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTABLE.QXGender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXGender MAIN-FRAME
ON VALUE-CHANGED OF QXTABLE.QXGender IN FRAME MAIN-FRAME /* Gender */
DO:
   {incl\NoChgRB.i}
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
   RUN enable_UI.
   RUN SetFrame.
   IF RETURN-VALUE = "ERROR" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateTable MAIN-FRAME 
PROCEDURE CreateTable :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER P_Mode AS CHAR  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF P_Mode = "New" THEN DO:
      FOR EACH QXTEMP:
          DELETE QXTEMP.
      END.
   END.
   DO i = 1 TO 20:
      IF P_Mode = "New" THEN DO:
         CREATE QXTEMP.
         ASSIGN QXTEMP.QxAge = i.
      END.
      ELSE DO:
         FIND QXTEMP WHERE QXTEMP.QxAge = i NO-ERROR.
      END.
      ASSIGN QXTEMP.R[1]  = DECIMAL(ENTRY(i +   0, LC_Rates))
             QXTEMP.R[2]  = DECIMAL(ENTRY(i +  20, LC_Rates))
             QXTEMP.R[3]  = DECIMAL(ENTRY(i +  40, LC_Rates))
             QXTEMP.R[4]  = DECIMAL(ENTRY(i +  60, LC_Rates))
             QXTEMP.R[5]  = DECIMAL(ENTRY(i +  80, LC_Rates))
             QXTEMP.R[6]  = DECIMAL(ENTRY(i + 100, LC_Rates))
             LL_Update = no.
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpRates MAIN-FRAME 
PROCEDURE DumpRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_File      AS CHAR   NO-UNDO.
DEF VAR LD_Rate      AS DEC    NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_File = CAPS("QX" + QXTABLE.QxCode + "-" + QXTABLE.QxTable + LC_Gender +
                    ".TXT").
   SYSTEM-DIALOG GET-FILE LC_File
             ASK-OVERWRITE SAVE-AS
           TITLE "Choose File where to Dump Rates ..."
             USE-FILENAME
         FILTERS "Text Files (*.TXT)"   "*.TXT"
          UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".
   RUN SaveRates.
   OUTPUT STREAM D-STREAM TO VALUE(LC_File) NO-ECHO.
   DO i = 1 TO 120:
      LD_Rate = DECIMAL(ENTRY(i,LC_Rates)).
      DISPLAY STREAM D-STREAM
              i         FORMAT ">>9"
              LD_Rate   FORMAT ">>9.999"
         WITH FRAME DUMP-FRAME DOWN 
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
      DOWN STREAM D-STREAM WITH FRAME DUMP-FRAME.
   END.
   OUTPUT STREAM D-STREAM CLOSE.
   MESSAGE "Rates were Dumped to File:" LC_File
         VIEW-AS ALERT-BOX INFORMATION.
END.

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
  DISPLAY LC_Gender 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE QXTABLE THEN 
    DISPLAY QXTABLE.QXTable QXTABLE.QXGender QXTABLE.QXFemaleAge 
          QXTABLE.QXFemaleLoading QXTABLE.QXTblDesc 
      WITH FRAME MAIN-FRAME.
  ENABLE QXTABLE.QXGender QX-BRW Btn_Cancel LC_Gender Btn_SumpRates 
         Btn_LoadRates Btn_Print Btn_Compute Btn_Undo Btn_Save 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadRates MAIN-FRAME 
PROCEDURE LoadRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_File      AS CHAR   NO-UNDO.
DEF VAR LI_Age       AS INT    NO-UNDO.
DEF VAR LD_Rate      AS DEC    NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_File = CAPS("QX" + QXTABLE.QxCode + "-" + QXTABLE.QxTable + LC_Gender +
                    ".TXT").
   SYSTEM-DIALOG GET-FILE LC_File
           TITLE "Choose Rates File to load ..."
             USE-FILENAME
         FILTERS "Text Files (*.TXT)"   "*.TXT"
      MUST-EXIST
          UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".
   RUN SaveRates.
   INPUT FROM VALUE(LC_File).
   ASSIGN LC_Errors = "".
   REPEAT WITH FRAME MAIN-FRAME:
      IMPORT DELIMITER " "
             LI_Age LD_Rate.
      IF LI_Age < 1 OR LI_Age > 120 THEN DO:
         ASSIGN LC_Errors = LC_Errors + "," + STRING(LI_Age, "999").
      END.
      ELSE DO:
         ASSIGN ENTRY(LI_Age,LC_Rates) = Trim(String(LD_Rate,">>9.999")).
      END. 
   END.
   INPUT CLOSE.

   RUN CreateTable("Refresh").
   QX-BRW:REFRESH().
   LL_Update = yes.
   IF LC_Errors <> "" THEN DO:
      ASSIGN LC_Errors = SUBSTR(LC_Errors,2).
      MESSAGE NUM-ENTRIES(LC_Errors) "Errors were found while Loading Rates!" SKIP(1)
              "The following Ages are Invalid and were IGNORED." SKIP(1)
              "Ages:" LC_Errors
         VIEW-AS ALERT-BOX ERROR.
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintRates MAIN-FRAME 
PROCEDURE PrintRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
&SCOPED-DEFINE PAGE_WIDTH   100
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE HEADER_SIZE   9

/* DEFINITIONS: *****************************************************/

DEF VAR LC_RepName      AS CHAR                     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.

/* REPORT VARIABLES:    *********************************************/

DEF VAR LD_Date         AS DATE FORMAT "99/99/9999" NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.
DEF VAR LI_Age          AS INT    EXTENT 6 NO-UNDO.
DEF VAR LD_Rate         AS DEC    EXTENT 6 NO-UNDO.
DEF VAR k               AS INT                      NO-UNDO.
DEF VAR m               AS INT                      NO-UNDO.
DEF VAR LC_Female       AS CHAR                     NO-UNDO.
DEF VAR LI_Lines        AS INT                      NO-UNDO.
DEF VAR LC_EMPTY        AS CHAR                     NO-UNDO.

/* END VARIABLES.           *****************************************/

/* REPORT LOGIC STARTS HERE *****************************************/

ASSIGN LC_RepName  = SESSION:TEMP-DIR + 
                     CAPS("QX" + QXTABLE.QxCode + "-" + QXTABLE.QxTable + LC_Gender +
                     ".PRN")
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LD_Date    = TODAY.

OUTPUT STREAM D-STREAM TO VALUE(LC_RepName)
        PAGED PAGE-SIZE {&PAGE_LENGTH}.

/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        "Age Related Rates Table"      AT  35
           "Date:"                     AT  72
            LC_RepDate                 FORMAT "X(10)"          SKIP(1)
        "Family:"                      AT 5
          LC_Family                    FORMAT "X(40)"          SKIP
        " Table:"                      AT   5
            QXTABLE.QXTable 
            " - " 
            QXTABLE.QXTblDesc
           "Page:"                     AT  72
            TRIM(STRING(PAGE-NUMBER(D-STREAM),">>9")) FORMAT "X(4)" SKIP (1)
        "Gender:"                      AT 5
           (IF QXTABLE.QXGender = "1" THEN "Both" ELSE 
               (IF LC_Gender = "M" THEN "Male" ELSE "Female"))
                                       FORMAT "X(8)"
           "(Yearly Table)"           AT 72  SKIP
        LC_Female                      AT 5 FORMAT "X(60)" SKIP(1)
        "Age  Rate/mil  Age  Rate/mil  Age  Rate/mil  Age  Rate/mil  Age  Rate/mil  Age  Rate/mil" AT 5 SKiP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        LI_Age [1]              FORMAT ">>9"   AT 5
        LD_Rate[1]              FORMAT ">>>>9.999"
        LI_Age [2]              FORMAT ">>>9"
        LD_Rate[2]              FORMAT ">>>>9.999"
        LI_Age [3]              FORMAT ">>>9"
        LD_Rate[3]              FORMAT ">>>>9.999"
        LI_Age [4]              FORMAT ">>>9"
        LD_Rate[4]              FORMAT ">>>>9.999"
        LI_Age [5]              FORMAT ">>>9"
        LD_Rate[5]              FORMAT ">>>>9.999"
        LI_Age [6]              FORMAT ">>>9"
        LD_Rate[6]              FORMAT ">>>>9.999"
   WITH FRAME REP-Detail-1 DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        LC_Empty 
   WITH FRAME REP-EMPTY DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* END OF FORMS DEFINITION:   **************************************/

IF QXTABLE.QXGender = "1" AND
   (QXTABLE.QXFemaleAge <> 0 OR
    QXTABLE.QXFemaleLoading <> 1) THEN DO:
   ASSIGN LC_Female = "  Note: For Females, " +
          (IF QXTABLE.QXFemaleAge <> 0 
              THEN ("Adjust Age by " + STRING(QXTABLE.QXFemaleAge,"->9 years"))
              ELSE "") +
          (IF QXTABLE.QXFemaleLoading <> 1 
              THEN (" x Rate by: " + STRING(QXTABLE.QXFemaleLoading,"9.999"))
              ELSE "").
END.
ELSE LC_Female = "".
SESSION:SET-WAIT-STATE("GENERAL").
VIEW STREAM D-STREAM FRAME REP-Header.    
FOR EACH QXTEMP NO-LOCK:
    DO i = 1 TO 6:
       ASSIGN LI_Age [i] = QXTEMP.QxAge + (i - 1) * 20
              LD_Rate[i] = QXTEMP.R[i].
    END.
    IF LI_Lines = 5 THEN DO:
       DISPLAY STREAM D-STREAM
               LC_Empty
          WITH FRAME REP-Empty.
       DOWN STREAM D-STREAM WITH FRAME REP-Empty.
       LI_Lines = 0.      
    END.
    DISPLAY STREAM D-STREAM
            LI_Age [1]
            LD_Rate[1]           WHEN LD_Rate[1]  > 0
            LI_Age [2]
            LD_Rate[2]           WHEN LD_Rate[2]  > 0
            LI_Age [3]
            LD_Rate[3]           WHEN LD_Rate[3]  > 0
            LI_Age [4]
            LD_Rate[4]           WHEN LD_Rate[4]  > 0
            LI_Age [5]
            LD_Rate[5]           WHEN LD_Rate[5]  > 0
            LI_Age [6]
            LD_Rate[6]           WHEN LD_Rate[6]  > 0
          WITH FRAME REP-Detail-1.
       DOWN STREAM D-STREAM  WITH FRAME REP-Detail-1.
    LI_Lines = LI_Lines + 1.
END.

/* Close Stream */
OUTPUT STREAM D-STREAM CLOSE.
SESSION:SET-WAIT-STATE("").

RUN util\ViewFilD.w (LC_RepName).

RETURN "".
END PROCEDURE.
/* REPORT DESIGN:
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....+..
                                  Age Related Rates Table              Date: dd/mm/yyyy

     Family: XXXXXXXXXXXXXXXXXXXX
      Table: XXX - XXXXXXXXXXXXXXXXXXXXXXXXXXXXXX                   Max.Age: >>9

    Age  Rate/mil  Age  Rate/mil  Age  Rate/mil  Age  Rate/mil  Age  Rate/mil  Age  Rate/mil
*/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveRates MAIN-FRAME 
PROCEDURE SaveRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN SetRates.
   RUN ValidateRates.
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

   FIND QXRATES WHERE QXRATES.QX_Code   = QXTABLE.QxCode
                  AND QXRATES.QX_Table  = QXTABLE.QxTable
                  AND QXRATES.QX_Gender = LC_Gender 
                  AND QXRATES.QX_Age    = 0 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE QXRATES THEN DO:
      IF LOCKED QXRATES THEN DO:
         MESSAGE "Table:" 
                 QXTABLE.QxCode + "/" + QXTABLE.QxTable + ":" + LC_Gender SKIP
                 "is Currently Locked by another User," SKIP
                 "Please Try Sometimes Later."
            VIEW-AS ALERT-BOX WARNING.
         RETURN "ERROR".
      END.
      ELSE DO:
         MESSAGE "Could not Find Table:" 
                 QXTABLE.QxCode + "/" + QXTABLE.QxTable + ":" + LC_Gender
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   ASSIGN QXRATES.QX_Rates = LC_Rates
          PC_Rates         = LC_Rates
          LL_Update        = no.

   FIND QXRATES WHERE QXRATES.QX_Code   = QXTABLE.QxCode
                  AND QXRATES.QX_Table  = QXTABLE.QxTable
                  AND QXRATES.QX_Gender = LC_Gender 
                  AND QXRATES.QX_Age    = 0 NO-LOCK NO-ERROR.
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
   FIND CODES WHERE CODES.Tbl_Name = "_QX-TABLES"
                AND CODES.Code     = QXTABLE.QXCode NO-LOCK NO-ERROR.
   IF AVAILABLE CODES 
      THEN LC_Family = CODES.Eng_Full.
      ELSE LC_Family = "*** Error ***".
   FIND QXRATES WHERE QXRATES.QX_Code   = QXTABLE.QxCode
                  AND QXRATES.QX_Table  = QXTABLE.QxTable
                  AND QXRATES.QX_Gender = LC_Gender 
                  AND QXRATES.QX_Age    = 0 NO-LOCK NO-ERROR.
   IF NOT AVAILABLE QXRATES THEN DO:
      MESSAGE "Could not Find Table:" 
              QXTABLE.QxCode + "/" + QXTABLE.QxTable + ":" + LC_Gender
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN PC_Rates  = QXRATES.QX_Rates
          LC_Rates  = QXRATES.QX_Rates
          LL_Update = no.
   RUN CreateTable ("New").
   IF QXTABLE.QXGender = "1" THEN
      LC_Gender:DISABLE("Female").

   IF PC_Action = "View" THEN DO:
      ASSIGN QXTEMP.R[1]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[2]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[3]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[4]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[5]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[6]:READ-ONLY IN BROWSE QX-BRW = yes
             Btn_Save:VISIBLE      = no
             Btn_Undo:VISIBLE      = no
             Btn_LoadRates:VISIBLE = no
             Btn_Compute:VISIBLE   = no.
   END.
   OPEN QUERY QX-BRW
          FOR EACH QXTEMP NO-LOCK.
   DISPLAY QX-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetRates MAIN-FRAME 
PROCEDURE SetRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Rate1   AS CHAR INIT ""  NO-UNDO.
DEF VAR LC_Rate2   AS CHAR INIT ""  NO-UNDO.
DEF VAR LC_Rate3   AS CHAR INIT ""  NO-UNDO.
DEF VAR LC_Rate4   AS CHAR INIT ""  NO-UNDO.
DEF VAR LC_Rate5   AS CHAR INIT ""  NO-UNDO.
DEF VAR LC_Rate6   AS CHAR INIT ""  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Rates = "".
   FOR EACH QXTEMP NO-LOCK:
       ASSIGN LC_Rate1 = LC_Rate1 + "," + Trim(String(QXTEMP.R[1],">>9.999"))
              LC_Rate2 = LC_Rate2 + "," + Trim(String(QXTEMP.R[2],">>9.999"))
              LC_Rate3 = LC_Rate3 + "," + Trim(String(QXTEMP.R[3],">>9.999"))
              LC_Rate4 = LC_Rate4 + "," + Trim(String(QXTEMP.R[4],">>9.999"))
              LC_Rate5 = LC_Rate5 + "," + Trim(String(QXTEMP.R[5],">>9.999"))
              LC_Rate6 = LC_Rate6 + "," + Trim(String(QXTEMP.R[6],">>9.999")).
   END.
   ASSIGN LC_Rates = SUBSTR(LC_Rate1,2) + LC_Rate2 + LC_Rate3 +
                            LC_Rate4    + LC_Rate5 + LC_Rate6.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateRates MAIN-FRAME 
PROCEDURE ValidateRates :
/*------------------------------------------------------------------------------
  Purpose:     

------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Errors = "".
   DO i = 2 TO 120:
      IF DECIMAL(ENTRY(i, LC_Rates)) < DECIMAL(ENTRY((i - 1), LC_Rates)) THEN DO:
         IF DECIMAL(ENTRY(i, LC_Rates)) > 0 THEN 
            ASSIGN LC_Errors = LC_Errors + "," + String(i,">99").
      END.
   END.
   IF LC_Errors <> "" THEN DO:
      MESSAGE "The Following Ages has Invalid Rates!" SKIP
              SUBSTR(LC_Errors,2)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

