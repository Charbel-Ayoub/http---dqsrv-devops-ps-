&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\ClrDest.w
  Description:  Help on Clearing Destinations by Currency
   Parameters:  
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    BANKCLR
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    acc\Bankclr.w
&SCOPED-DEFINE MAIN-TABLE       BANKCLR
&SCOPED-DEFINE MAIN-KEY         TRIM(STRING(BANKS.BankNo,">>9")) + "-" + TRIM(STRING(BANKCLR.ClearSession,">>>>>9"))
&SCOPED-DEFINE MAIN-DESC        REPLACE(PERSONS.FirstName, ",", "")
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE BANKCLR.Cur_Code = P_Cur_Code AND NOT BANKCLR.Stopped NO-LOCK, ~
          EACH BANKS   OF BANKCLR NO-LOCK, EACH PERSONS OF BANKS
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_Cur_Code AS CHAR INIT "02"  NO-UNDO.          /* DNC */
    DEF VAR P_NEW      AS LOG  INIT False NO-UNDO.          /* DNC */
    DEF VAR P_RETURN   AS CHAR            NO-UNDO.          /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_Cur_Code AS CHAR NO-UNDO.        /* DNC */
    DEF INPUT  PARAMETER P_NEW      AS LOG  NO-UNDO.        /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.    /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */
/*
DEF VAR P_DEFAULT   AS CHAR INIT "B"   NO-UNDO.
DEF VAR LC_LookFor  AS CHAR INIT "$B"  NO-UNDO.
DEF VAR LC_String   AS CHAR            NO-UNDO.
DEF VAR LC_Criteria AS CHAR INIT "$B"  NO-UNDO.

DEF VAR LC_Type         AS CHAR INIT "B"   NO-UNDO.
DEF VAR LL_Agent        AS LOG  INIT no    NO-UNDO.
DEF VAR LL_BlackListed  AS LOG  INIT no    NO-UNDO.
DEF VAR LL_Doctor       AS LOG  INIT no    NO-UNDO.
DEF VAR LC_Family       AS CHAR            NO-UNDO.
DEF VAR LC_Father       AS CHAR            NO-UNDO.

*/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES BANKCLR BANKS PERSONS

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW BANKCLR.BankNo PERSONS.FirstName ~
BANKCLR.ClearSession ~
(STRING (BANKS.PIN, "99999999") +  "-"  +  STRING (BANKCLR.PIN_Seq, "99" )) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH BANKCLR ~
      WHERE BANKCLR.Cur_Code = P_Cur_Code AND ~
 NOT BANKCLR.Stopped NO-LOCK, ~
      EACH BANKS OF BANKCLR NO-LOCK, ~
      EACH PERSONS OF BANKS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW BANKCLR BANKS PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW BANKCLR


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help HELP-BRW 
&Scoped-Define DISPLAYED-OBJECTS LC_Header 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Header 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancl1_u":U
     IMAGE-DOWN FILE "icons/cancl1_d":U
     IMAGE-INSENSITIVE FILE "icons/cancl1_h":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Help DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_NEW 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "New Unit":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Add New Clearing Destination".

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Clearing Destination"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "X(256)":U INITIAL "Clearing Destinations" 
     VIEW-AS FILL-IN 
     SIZE 41.8 BY 1.24
     FGCOLOR 0 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      BANKCLR, 
      BANKS, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      BANKCLR.BankNo COLUMN-LABEL "C.Bank#" FORMAT ">>>>>9" COLUMN-FGCOLOR 4 COLUMN-FONT 4
      PERSONS.FirstName COLUMN-LABEL "Bank Name" FORMAT "X(50)"
            COLUMN-FONT 4
      BANKCLR.ClearSession COLUMN-FONT 4
      (STRING (BANKS.PIN, "99999999") +  "-"  +  STRING (BANKCLR.PIN_Seq, "99" )) COLUMN-LABEL "Account No." FORMAT "X(13)"
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 88.4 BY 11.29
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Clearing Destination".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.24 COL 2.2 HELP
          "Add a New User"
     B_OK AT ROW 1.24 COL 7.8 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.24 COL 13.4
     LC_Header AT ROW 1.24 COL 23 COLON-ALIGNED NO-LABEL
     B_Help AT ROW 1.24 COL 84.8 HELP
          "Help"
     HELP-BRW AT ROW 2.67 COL 1.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1 SCROLLABLE 
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW HELP-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Help on Checks Clearing Destinations"
         COLUMN             = 21.8
         ROW                = 4.67
         HEIGHT             = 13.38
         WIDTH              = 90.2
         MAX-HEIGHT         = 22.62
         MAX-WIDTH          = 124
         VIRTUAL-HEIGHT     = 22.62
         VIRTUAL-WIDTH      = 124
         RESIZE             = no
         SCROLL-BARS        = no
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = no.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW HELP-WIN
  NOT-VISIBLE,,RUN-PERSISTENT                                           */
/* SETTINGS FOR FRAME HELP-FRAME
   Size-to-Fit                                                          */
/* BROWSE-TAB HELP-BRW B_Help HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "HLP-PERSONS".

/* SETTINGS FOR FILL-IN LC_Header IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.BANKCLR,ims.BANKS OF ims.BANKCLR,ims.PERSONS OF ims.BANKS"
     _Options          = "NO-LOCK"
     _Where[1]         = "BANKCLR.Cur_Code = P_Cur_Code AND
 NOT BANKCLR.Stopped"
     _FldNameList[1]   > ims.BANKCLR.BankNo
"BANKCLR.BankNo" "C.Bank#" ">>>>>9" "integer" ? 4 4 ? ? ? no ?
     _FldNameList[2]   > ims.PERSONS.FirstName
"PERSONS.FirstName" "Bank Name" "X(50)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.BANKCLR.ClearSession
"BANKCLR.ClearSession" ? ? "integer" ? ? 4 ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"(STRING (BANKS.PIN, ""99999999"") +  ""-""  +  STRING (BANKCLR.PIN_Seq, ""99"" ))" "Account No." "X(13)" ? ? 4 4 ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME HELP-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-FRAME HELP-WIN
ON END-ERROR OF FRAME HELP-FRAME
DO:
  HIDE FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel HELP-WIN
ON CHOOSE OF B_Cancel IN FRAME HELP-FRAME /* Cancel */
DO:
  {help\FH-Cancl.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help HELP-WIN
ON CHOOSE OF B_Help IN FRAME HELP-FRAME /* Help */
DO:
  RUN help\AppHelp.p(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_NEW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_NEW HELP-WIN
ON CHOOSE OF B_NEW IN FRAME HELP-FRAME /* New Unit */
DO:
  {help\FH-New.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK HELP-WIN
ON CHOOSE OF B_OK IN FRAME HELP-FRAME /* Select */
DO:
  APPLY "DEFAULT-ACTION" TO HELP-BRW IN FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HELP-BRW
&Scoped-define SELF-NAME HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON DEFAULT-ACTION OF HELP-BRW IN FRAME HELP-FRAME
OR ENTER OF HELP-BRW IN FRAME HELP-FRAME
DO:
  {help\FH-Deflt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE PERSONS THEN DO:
      OPEN QUERY BANKS-BRW
             FOR EACH BANKS WHERE BANKS.PIN = PERSONS.PIN NO-LOCK,
                 EACH BANKBR OF BANKS NO-LOCK.
      OPEN QUERY CLR-BRW
             FOR EACH BANKS WHERE BANKS.PIN = PERSONS.PIN NO-LOCK,
                 EACH BANKCLR  OF BANKS NO-LOCK,
                 EACH CURRENCY OF BANKCLR NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY BANKS-BRW
             FOR EACH BANKS WHERE BANKS.PIN = ? NO-LOCK,
                 EACH BANKBR OF BANKS NO-LOCK.
      OPEN QUERY CLR-BRW
             FOR EACH BANKS WHERE BANKS.PIN = ? NO-LOCK,
                 EACH BANKCLR  OF BANKS NO-LOCK,
                 EACH CURRENCY OF BANKCLR NO-LOCK.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
Assign HELP-WIN:STATUS-AREA-FONT   = 4
       HELP-BRW:NUM-LOCKED-COLUMNS = 1.
RUN lib\GetCYDes.p (P_Cur_Code, no, OUTPUT LC_Header).
ASSIGN LC_Header = " " + ENTRY(2,LC_Header) + " Clearing Destinations".

{help\FH-MainB.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI HELP-WIN _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
  THEN DELETE WIDGET HELP-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI HELP-WIN _DEFAULT-ENABLE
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
  DISPLAY LC_Header 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help HELP-BRW 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


