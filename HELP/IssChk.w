&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\AccChk.w
  Description:  Help on Accepted Checks
   Parameters:  P_FILTER/INPUT    
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    CashOpr
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    lib\NotYet.p
&SCOPED-DEFINE MAIN-TABLE       CFLOWDET
&SCOPED-DEFINE MAIN-KEY         STRING(CFLOWDET.CFYear,"9999") + "," + STRING(CFLOWDET.CFDocNo,"99999999999")
&SCOPED-DEFINE MAIN-DESC        CFLOWDET.ChkNo
&SCOPED-DEFINE NO-FIND-KEY      yes
/* SCOPED-DEFINE WHERE-CLAUSE     WHERE CFLOWDET.BankNo = 0 AND CFLOWDET.CFMode = "K" NO-LOCK, EACH PERSONS WHERE PERSONS.PIN = CFLOWDET.Drawee NO-LOCK, ~
      EACH CURRENCY OF CFLOWDET */
&SCOPED-DEFINE WHERE-CLAUSE     WHERE CFLOWDET.CFMode = "K" AND CFLOWDET.BankNo = 0 USE-INDEX CHKNO NO-LOCK, EACH PERSONS WHERE PERSONS.PIN = CFLOWDET.Drawee NO-LOCK, ~
      EACH CURRENCY OF CFLOWDET
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW    AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR P_RETURN AS CHAR            NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW    AS LOG.                   /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR.            /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR LI_FromBnk AS INT  NO-UNDO.
DEF VAR LI_ToBnk   AS INT  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CFLOWDET PERSONS CURRENCY

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW CFLOWDET.Drawee CFLOWDET.Drawer ~
CFLOWDET.ChkNo ~
CURRENCY.Cur_Short +  " "  +  Trim(String(CFLOWDET.CheckAmt, "->>>,>>>,>>>,>>9.99<" )) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH CFLOWDET ~
      WHERE CFLOWDET.BankNo = 0 ~
 AND CFLOWDET.CFMode = "K" NO-LOCK, ~
      EACH PERSONS WHERE PERSONS.PIN = CFLOWDET.Drawee NO-LOCK, ~
      EACH CURRENCY OF CFLOWDET NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW CFLOWDET PERSONS CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW CFLOWDET


/* Definitions for FRAME HELP-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help LC_CheckNo ~
LD_ChkAmt LC_Cur LI_Drawee HELP-BRW LC_CFStatus 
&Scoped-Define DISPLAYED-FIELDS CFLOWDET.CFYear CFLOWDET.ChkDate ~
PERSONS.FirstName CFLOWDET.ClearSession CURRENCY.Cur_Short ~
CFLOWDET.CheckAmt CFLOWDET.ChkNo CFLOWDET.Drawer 
&Scoped-Define DISPLAYED-OBJECTS LC_CheckNo LD_ChkAmt LC_Cur LI_Drawee ~
LC_DrawnOn LC_CFStatus cFolio LC_SignedBy 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 CFLOWDET.CFYear cFolio CFLOWDET.ChkDate ~
PERSONS.FirstName CFLOWDET.ClearSession CURRENCY.Cur_Short ~
CFLOWDET.CheckAmt CFLOWDET.ChkNo CFLOWDET.Drawer LC_SignedBy 
&Scoped-define List-3 LC_CheckNo LD_ChkAmt LC_Cur LI_Drawee 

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
     SIZE 5.6 BY 1.38 TOOLTIP "Add New G/L Detail A/c".

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected G/L Detail A/c"
     BGCOLOR 8 .

DEFINE VARIABLE cFolio AS CHARACTER FORMAT "XXXX-XXXXXXX" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19.8 BY 1.05
     BGCOLOR 7 FGCOLOR 11 .

DEFINE VARIABLE LC_CheckNo AS CHARACTER FORMAT "X(20)":U 
     LABEL "Check No" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 27.8 BY 1.1 TOOLTIP "Check No beginning with"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Cur AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/Y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5 BY 1.1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_DrawnOn AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 70.2 BY 1.05
     BGCOLOR 7 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_SignedBy AS CHARACTER FORMAT "X(30)" 
     LABEL "Signed by" 
     VIEW-AS FILL-IN 
     SIZE 82.6 BY 1.05
     BGCOLOR 15 FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_ChkAmt AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Amount" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 23.6 BY 1.1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Drawee AS INTEGER FORMAT ">>>,>>>":U INITIAL 0 
     LABEL "Drawn on" 
     VIEW-AS FILL-IN 
     SIZE 12.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_CFStatus AS CHARACTER INITIAL "P" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Pending", "P":U,
"Issued", "I":U,
"Cancelled", "C":U,
"Void", "V":U
     SIZE 17.4 BY 4
     FGCOLOR 1 FONT 23.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      CFLOWDET, 
      PERSONS, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      CFLOWDET.Drawee COLUMN-LABEL "Drawn on" COLUMN-FGCOLOR 4 COLUMN-FONT 4
      CFLOWDET.Drawer COLUMN-LABEL "Order of" FORMAT "X(35)" COLUMN-FONT 4
      CFLOWDET.ChkNo
      CURRENCY.Cur_Short +  " "  +  Trim(String(CFLOWDET.CheckAmt, "->>>,>>>,>>>,>>9.99<" )) COLUMN-LABEL "Check Amount" FORMAT "X(22)"
            COLUMN-FGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 95.2 BY 8.71
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.14 COL 1.8 HELP
          "Add a New User"
     B_OK AT ROW 1.14 COL 7.6 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.14 COL 13
     B_Help AT ROW 1.14 COL 108.6 HELP
          "Help"
     LC_CheckNo AT ROW 1.33 COL 28.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_ChkAmt AT ROW 1.33 COL 71.6 COLON-ALIGNED HELP
          "Enter Check Amount you're looking for" DEBLANK  AUTO-RETURN 
     LC_Cur AT ROW 1.33 COL 100.6 COLON-ALIGNED HELP
          "Enter Check C/Y (leave empty for All)" DEBLANK  AUTO-RETURN 
     LI_Drawee AT ROW 2.81 COL 12 COLON-ALIGNED HELP
          "Looking for a Check Drawn on..." DEBLANK  AUTO-RETURN 
     LC_DrawnOn AT ROW 2.81 COL 25 COLON-ALIGNED NO-LABEL
     HELP-BRW AT ROW 4.05 COL 2
     LC_CFStatus AT ROW 4.05 COL 97.6 NO-LABEL
     CFLOWDET.CFYear AT ROW 12.91 COL 12.6 COLON-ALIGNED
          LABEL "Document"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7 BY 1.05
          BGCOLOR 7 FGCOLOR 11 
     cFolio AT ROW 12.91 COL 20.2 COLON-ALIGNED NO-LABEL
     CFLOWDET.ChkDate AT ROW 12.91 COL 80 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 15.2 BY 1.1
          BGCOLOR 7 FGCOLOR 11 
     PERSONS.FirstName AT ROW 14.1 COL 12.6 COLON-ALIGNED
          LABEL "Drawn on"
          VIEW-AS FILL-IN 
          SIZE 82.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 23
     CFLOWDET.ClearSession AT ROW 15.24 COL 12.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 12.2 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CURRENCY.Cur_Short AT ROW 15.24 COL 52.2 COLON-ALIGNED
          LABEL "Check Amount"
          VIEW-AS FILL-IN 
          SIZE 13.8 BY 1.05
          BGCOLOR 15 FGCOLOR 12 FONT 23
     CFLOWDET.CheckAmt AT ROW 15.24 COL 66.2 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 29 BY 1.05
          BGCOLOR 15 FGCOLOR 12 FONT 23
     CFLOWDET.ChkNo AT ROW 16.38 COL 52.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 43 BY 1.05
          BGCOLOR 15 FGCOLOR 4 FONT 23
     CFLOWDET.Drawer AT ROW 17.57 COL 12.6 COLON-ALIGNED
          LABEL "Order of"
          VIEW-AS FILL-IN 
          SIZE 82.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 23
     LC_SignedBy AT ROW 18.71 COL 12.6 COLON-ALIGNED HELP
          "Check Signed by"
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
         TITLE              = "Help on Issued Checks"
         COLUMN             = 28.2
         ROW                = 3.95
         HEIGHT             = 19.1
         WIDTH              = 115.2
         MAX-HEIGHT         = 30.95
         MAX-WIDTH          = 159.8
         VIRTUAL-HEIGHT     = 30.95
         VIRTUAL-WIDTH      = 159.8
         RESIZE             = no
         SCROLL-BARS        = yes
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
/* BROWSE-TAB HELP-BRW LC_DrawnOn HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR FILL-IN cFolio IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CFLOWDET.CFYear IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN CFLOWDET.CheckAmt IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CFLOWDET.ChkDate IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CFLOWDET.ChkNo IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CFLOWDET.ClearSession IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_Short IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN CFLOWDET.Drawer IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN PERSONS.FirstName IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN LC_CheckNo IN FRAME HELP-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN LC_Cur IN FRAME HELP-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN LC_DrawnOn IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_SignedBy IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ChkAmt IN FRAME HELP-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN LI_Drawee IN FRAME HELP-FRAME
   3                                                                    */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.CFLOWDET,ims.PERSONS WHERE ims.CFLOWDET ...,ims.CURRENCY OF ims.CFLOWDET"
     _Options          = "NO-LOCK"
     _Where[1]         = "CFLOWDET.BankNo = 0
 AND CFLOWDET.CFMode = ""K"""
     _JoinCode[2]      = "PERSONS.PIN = CFLOWDET.Drawee"
     _JoinCode[3]      = "PERSONS.PIN = CFLOWDET.Drawee"
     _FldNameList[1]   > ims.CFLOWDET.Drawee
"CFLOWDET.Drawee" "Drawn on" ? "integer" ? 4 4 ? ? ? no ?
     _FldNameList[2]   > ims.CFLOWDET.Drawer
"CFLOWDET.Drawer" "Order of" "X(35)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   = ims.CFLOWDET.ChkNo
     _FldNameList[4]   > "_<CALC>"
"CURRENCY.Cur_Short +  "" ""  +  Trim(String(CFLOWDET.CheckAmt, ""->>>,>>>,>>>,>>9.99<"" ))" "Check Amount" "X(22)" ? ? 12 ? ? ? ? no ?
     _Query            is NOT OPENED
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
ON ENTRY OF HELP-BRW IN FRAME HELP-FRAME
DO:
  {help\FH-Entry.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
  IF AVAILABLE CFLOWDET THEN DO:
     ASSIGN LC_SignedBy = REPLACE(CFLOWDET.SignedBy, ",", " & ")
            cFolio = STRING(CFLOWDET.CFDocNo,"99999999999")
            LC_CFStatus = CFLOWDET.CFStatus NO-ERROR.
            
     DISPLAY {&LIST-1} LC_CFStatus
        WITH FRAME HELP-FRAME.
  END.
  ELSE DO:
     HIDE {&LIST-1} LC_CFStatus
       IN FRAME HELP-FRAME.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_CFStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_CFStatus HELP-WIN
ON VALUE-CHANGED OF LC_CFStatus IN FRAME HELP-FRAME
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_CheckNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_CheckNo HELP-WIN
ON LEAVE OF LC_CheckNo IN FRAME HELP-FRAME /* Check No */
DO:
   RUN ReOpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Cur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Cur HELP-WIN
ON LEAVE OF LC_Cur IN FRAME HELP-FRAME /* C/Y */
DO:
   RUN ReOpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ChkAmt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ChkAmt HELP-WIN
ON LEAVE OF LD_ChkAmt IN FRAME HELP-FRAME /* Amount */
DO:
   ASSIGN LD_ChkAmt.
   IF LD_ChkAmt > 0 THEN DO:
      LD_ChkAmt = - LD_ChkAmt.
      DISPLAY LD_ChkAmt WITH FRAME HELP-FRAME.
   END.
   RUN ReOpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Drawee
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Drawee HELP-WIN
ON LEAVE OF LI_Drawee IN FRAME HELP-FRAME /* Drawn on */
DO:
   ASSIGN LI_Drawee.
   IF LI_Drawee = 0 THEN
      ASSIGN LC_DrawnOn:SCREEN-VALUE = "".
   ELSE DO:
      LC_DrawnOn = "Bank Not Found!".
      FIND BANKS WHERE BANKS.PIN = LI_Drawee NO-LOCK NO-ERROR.
      IF AVAILABLE BANKS THEN DO:
         RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_DrawnOn).
      END.
      ELSE LI_Drawee = 0.
      DISPLAY LC_DrawnOn WITH FRAME HELP-FRAME.
   END.
   RUN ReOpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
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
  DISPLAY LC_CheckNo LD_ChkAmt LC_Cur LI_Drawee LC_DrawnOn LC_CFStatus cFolio 
          LC_SignedBy 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE CFLOWDET THEN 
    DISPLAY CFLOWDET.CFYear CFLOWDET.ChkDate CFLOWDET.ClearSession 
          CFLOWDET.CheckAmt CFLOWDET.ChkNo CFLOWDET.Drawer 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE CURRENCY THEN 
    DISPLAY CURRENCY.Cur_Short 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE PERSONS THEN 
    DISPLAY PERSONS.FirstName 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help LC_CheckNo LD_ChkAmt LC_Cur LI_Drawee 
         HELP-BRW LC_CFStatus 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReOpenQuery HELP-WIN 
PROCEDURE ReOpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME HELP-FRAME:
   ASSIGN {&LIST-3}.
   IF LI_Drawee = 0 THEN
      ASSIGN LI_FromBnk = 1
             LI_ToBnk   = 999999999.
   ELSE
      ASSIGN LI_FromBnk = LI_Drawee
             LI_ToBnk   = LI_Drawee.

   IF LC_CheckNo <> "" THEN DO:
      IF INDEX(LC_CheckNo, "*") > 0 THEN DO:
         LC_CheckNo = REPLACE(LC_CheckNo, "*", "").
         OPEN QUERY HELP-BRW
              FOR EACH CFLOWDET WHERE CFLOWDET.CFMode = "K"
                                  AND CFLOWDET.BankNo  = 0
                                  AND CFLOWDET.ChkNo BEGINS LC_CheckNo
                                  AND CFLOWDET.Drawee >= LI_FromBnk
                                  AND CFLOWDET.Drawee <= LI_ToBnk  NO-LOCK, 
                  EACH PERSONS WHERE PERSONS.PIN = CFLOWDET.Drawee NO-LOCK,
                  EACH CURRENCY OF CFLOWDET NO-LOCK.
      END.
      ELSE DO:
         OPEN QUERY HELP-BRW
              FOR EACH CFLOWDET WHERE CFLOWDET.CFMode = "K"
                                  AND CFLOWDET.BankNo  = 0
                                  AND CFLOWDET.ChkNo = LC_CheckNo
                                  AND CFLOWDET.Drawee >= LI_FromBnk
                                  AND CFLOWDET.Drawee <= LI_ToBnk  NO-LOCK, 
                  EACH PERSONS WHERE PERSONS.PIN = CFLOWDET.Drawee NO-LOCK,
                  EACH CURRENCY OF CFLOWDET NO-LOCK.
      END.
   END.
   ELSE DO:
      IF LD_ChkAmt = 0 THEN DO:
         OPEN QUERY HELP-BRW
              FOR EACH CFLOWDET WHERE CFLOWDET.CFMode = "K"
                                  AND CFLOWDET.BankNo  = 0
                                  AND CFLOWDET.ChkNo  >= ""
                                  AND CFLOWDET.Drawee >= LI_FromBnk
                                  AND CFLOWDET.Drawee <= LI_ToBnk  NO-LOCK, 
                  EACH PERSONS WHERE PERSONS.PIN = CFLOWDET.Drawee NO-LOCK,
                  EACH CURRENCY OF CFLOWDET NO-LOCK.
      END.
      ELSE DO:
         IF LC_Cur <> "" THEN DO:
            OPEN QUERY HELP-BRW
                 FOR EACH CFLOWDET WHERE CFLOWDET.CFMode = "K"
                                     AND CFLOWDET.BankNo  = 0
                                     AND CFLOWDET.CheckAmt = LD_ChkAmt
                                     AND CFLOWDET.Cur_Code = LC_Cur
                                     AND CFLOWDET.Drawee >= LI_FromBnk
                                     AND CFLOWDET.Drawee <= LI_ToBnk  NO-LOCK, 
                     EACH PERSONS WHERE PERSONS.PIN = CFLOWDET.Drawee NO-LOCK,
                     EACH CURRENCY OF CFLOWDET NO-LOCK.
         END.
         ELSE DO:
            OPEN QUERY HELP-BRW
                 FOR EACH CFLOWDET WHERE CFLOWDET.CFMode = "K"
                                     AND CFLOWDET.BankNo = 0
                                     AND CFLOWDET.CheckAmt = LD_ChkAmt
                                     AND CFLOWDET.Drawee >= LI_FromBnk
                                     AND CFLOWDET.Drawee <= LI_ToBnk  NO-LOCK, 
                     EACH PERSONS WHERE PERSONS.PIN = CFLOWDET.Drawee NO-LOCK,
                     EACH CURRENCY OF CFLOWDET NO-LOCK.
         END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


