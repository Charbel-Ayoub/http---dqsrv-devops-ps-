&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-INSURED FOR INSURED.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
     File: insur\Insureds.w
  Purpose: Insured's Policies
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\GetProg.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT  PARAMETER PI_InsPIN   AS INT  NO-UNDO.
DEF INPUT  PARAMETER WH-Window   AS WIDGET-HANDLE NO-UNDO.
&ELSE
DEF VAR PI_InsPIN       AS INT  NO-UNDO.
DEF VAR WH-Window       AS WIDGET-HANDLE NO-UNDO.
FIND FIRST PERSONS WHERE PERSONS.PIN = 315840 NO-LOCK NO-ERROR.
PI_InsPIN = PERSONS.PIN.
{incl\UIBisRun.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work             AS CHAR         NO-UNDO.
DEF VAR LI_Work             AS INT          NO-UNDO.
DEF VAR LD_Work             AS DEC          NO-UNDO.
DEF VAR LL_Work             AS LOG          NO-UNDO.
DEF VAR LD_Date             AS DATE         NO-UNDO.
DEF VAR i                   AS INT          NO-UNDO.
DEF VAR LC_Program          AS CHAR         NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME GRP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES B-INSURED GROUPS PERSONS INSURED POLCOM ~
CURRENCY

/* Definitions for BROWSE GRP-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-GRP-BRW ~
ENTRY (Integer(GROUPS.Rec_type) + 1 ,"Offer,,History") GROUPS.Group_ID ~
GROUPS.PIN PERSONS.FirstName 
&Scoped-define ENABLED-FIELDS-IN-QUERY-GRP-BRW 
&Scoped-define QUERY-STRING-GRP-BRW FOR EACH B-INSURED ~
      WHERE B-INSURED.PIN = LI_InsPIN ~
 AND B-INSURED.Product = "_GR" NO-LOCK, ~
      EACH GROUPS WHERE GROUPS.Grp_SerNo = B-INSURED.Policy_No NO-LOCK, ~
      EACH PERSONS OF GROUPS NO-LOCK
&Scoped-define OPEN-QUERY-GRP-BRW OPEN QUERY GRP-BRW FOR EACH B-INSURED ~
      WHERE B-INSURED.PIN = LI_InsPIN ~
 AND B-INSURED.Product = "_GR" NO-LOCK, ~
      EACH GROUPS WHERE GROUPS.Grp_SerNo = B-INSURED.Policy_No NO-LOCK, ~
      EACH PERSONS OF GROUPS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-GRP-BRW B-INSURED GROUPS PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-GRP-BRW B-INSURED
&Scoped-define SECOND-TABLE-IN-QUERY-GRP-BRW GROUPS
&Scoped-define THIRD-TABLE-IN-QUERY-GRP-BRW PERSONS


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
INSURED.Product +  "/"  +  TRIM (String(INSURED.Policy_No,">>>>>>>9")) ~
POLCOM.PolicyName POLCOM.Inception POLCOM.Expiry CURRENCY.Cur_Short ~
POLCOM.Total_Premium POLCOM.Status_Code INSURED.Dep_no 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH INSURED ~
      WHERE INSURED.PIN = LI_InsPIN NO-LOCK, ~
      EACH POLCOM WHERE POLCOM.Rec_Type = LC_RecType ~
  AND POLCOM.Product=INSURED.Product ~
  AND POLCOM.Policy_No = INSURED.Policy_No NO-LOCK, ~
      EACH CURRENCY OF POLCOM NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH INSURED ~
      WHERE INSURED.PIN = LI_InsPIN NO-LOCK, ~
      EACH POLCOM WHERE POLCOM.Rec_Type = LC_RecType ~
  AND POLCOM.Product=INSURED.Product ~
  AND POLCOM.Policy_No = INSURED.Policy_No NO-LOCK, ~
      EACH CURRENCY OF POLCOM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW INSURED POLCOM CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW INSURED
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW POLCOM
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-GRP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_RecType Btn_View Btn_Print Btn_Help ~
Btn_Close MAIN-BRW GRP-BRW 
&Scoped-Define DISPLAYED-OBJECTS LI_InsPIN LC_Insured LC_RecType 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Insured 
&Scoped-define List-3 LI_InsPIN 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24 TOOLTIP "Close Process"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "Help" 
     SIZE 5.6 BY 1.24 TOOLTIP "Get Help"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24 TOOLTIP "Print"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_View 
     IMAGE-UP FILE "icons\view_u":U
     IMAGE-DOWN FILE "icons\view_d":U
     IMAGE-INSENSITIVE FILE "icons\view_h":U
     LABEL "View" 
     SIZE 5.6 BY 1.24 TOOLTIP "Open Policy"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_Insured AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 90 BY 1.05 TOOLTIP "Insured Name"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_InsPIN AS INTEGER FORMAT ">>>>>>>9" INITIAL 0 
     LABEL "Insured" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 1 FGCOLOR 14 .

DEFINE VARIABLE LC_RecType AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Most Recent", "1",
"History Records", "2"
     SIZE 65 BY 1
     FGCOLOR 1 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY GRP-BRW FOR 
      B-INSURED, 
      GROUPS, 
      PERSONS SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      INSURED, 
      POLCOM, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE GRP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS GRP-BRW MAIN-FRAME _STRUCTURED
  QUERY GRP-BRW NO-LOCK DISPLAY
      ENTRY (Integer(GROUPS.Rec_type) + 1 ,"Offer,,History") COLUMN-LABEL "Record" FORMAT "X(10)":U
            COLUMN-FONT 4
      GROUPS.Group_ID FORMAT "X(20)":U COLUMN-FONT 4
      GROUPS.PIN COLUMN-LABEL "Pol. Holder" FORMAT ">>>>>>>9":U
      PERSONS.FirstName COLUMN-LABEL "Policy Holder" FORMAT "X(60)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 108 BY 4.29
         BGCOLOR 15 FGCOLOR 4 FONT 4.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      INSURED.Product +  "/"  +  TRIM (String(INSURED.Policy_No,">>>>>>>9")) COLUMN-LABEL "Policy No." FORMAT "X(17)":U
            COLUMN-FONT 4
      POLCOM.PolicyName COLUMN-LABEL "Policy Holder" FORMAT "X(50)":U
            COLUMN-FONT 4
      POLCOM.Inception COLUMN-LABEL "Inception date" FORMAT "99/99/9999":U
      POLCOM.Expiry COLUMN-LABEL "Expiry date" FORMAT "99/99/9999":U
      CURRENCY.Cur_Short COLUMN-LABEL " C/Y" FORMAT "X(5)":U COLUMN-FONT 4
      POLCOM.Total_Premium COLUMN-LABEL "Total Premium" FORMAT ">,>>>,>>>,>>9.99<":U
            COLUMN-FONT 4
      POLCOM.Status_Code COLUMN-LABEL "St" FORMAT "X(1)":U
      INSURED.Dep_no COLUMN-LABEL "D#" FORMAT ">>":U COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 129 BY 8.33
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LI_InsPIN AT ROW 1.1 COL 10.8 COLON-ALIGNED
     LC_Insured AT ROW 1.1 COL 25 COLON-ALIGNED NO-LABEL
     LC_RecType AT ROW 2.43 COL 13 NO-LABEL
     Btn_View AT ROW 2.43 COL 109
     Btn_Print AT ROW 2.43 COL 114.8 HELP
          "Save Claim Record"
     Btn_Help AT ROW 2.43 COL 120.4
     Btn_Close AT ROW 2.43 COL 125.8 HELP
          "Cancel Changes"
     MAIN-BRW AT ROW 3.81 COL 2
     GRP-BRW AT ROW 12.43 COL 2
     "View:" VIEW-AS TEXT
          SIZE 6 BY 1 AT ROW 2.43 COL 6
     SPACE(119.99) SKIP(13.51)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Insured Policies".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-INSURED B "?" ? ims INSURED
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Btn_Close MAIN-FRAME */
/* BROWSE-TAB GRP-BRW MAIN-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

ASSIGN 
       Btn_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "INSURED-FORM".

/* SETTINGS FOR FILL-IN LC_Insured IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_InsPIN IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE GRP-BRW
/* Query rebuild information for BROWSE GRP-BRW
     _TblList          = "ims.B-INSURED,ims.GROUPS WHERE ims.B-INSURED ...,ims.PERSONS OF ims.GROUPS"
     _Options          = "NO-LOCK"
     _Where[1]         = "B-INSURED.PIN = LI_InsPIN
 AND B-INSURED.Product = ""_GR"""
     _JoinCode[2]      = "ims.GROUPS.Grp_SerNo = B-INSURED.Policy_No"
     _FldNameList[1]   > "_<CALC>"
"ENTRY (Integer(GROUPS.Rec_type) + 1 ,""Offer,,History"")" "Record" "X(10)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.GROUPS.Group_ID
"ims.GROUPS.Group_ID" ? ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.GROUPS.PIN
"ims.GROUPS.PIN" "Pol. Holder" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.PERSONS.FirstName
"ims.PERSONS.FirstName" "Policy Holder" ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE GRP-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.INSURED,ims.POLCOM WHERE ims.INSURED ...,ims.CURRENCY OF ims.POLCOM"
     _Options          = "NO-LOCK"
     _Where[1]         = "ims.INSURED.PIN = LI_InsPIN"
     _JoinCode[2]      = "ims.POLCOM.Rec_Type = LC_RecType
  AND ims.POLCOM.Product=INSURED.Product
  AND ims.POLCOM.Policy_No = INSURED.Policy_No"
     _FldNameList[1]   > "_<CALC>"
"INSURED.Product +  ""/""  +  TRIM (String(INSURED.Policy_No,"">>>>>>>9""))" "Policy No." "X(17)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.POLCOM.PolicyName
"POLCOM.PolicyName" "Policy Holder" "X(50)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.POLCOM.Inception
"POLCOM.Inception" "Inception date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.POLCOM.Expiry
"POLCOM.Expiry" "Expiry date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C/Y" "X(5)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.POLCOM.Total_Premium
"POLCOM.Total_Premium" "Total Premium" ? "decimal" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.POLCOM.Status_Code
"POLCOM.Status_Code" "St" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.INSURED.Dep_no
"INSURED.Dep_no" "D#" ? "integer" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Insured Policies */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Insured Policies */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_View
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_View MAIN-FRAME
ON CHOOSE OF Btn_View IN FRAME MAIN-FRAME /* View */
DO:
   RUN OpenPolicy.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME GRP-BRW
&Scoped-define SELF-NAME GRP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRP-BRW MAIN-FRAME
ON ENTRY OF GRP-BRW IN FRAME MAIN-FRAME
DO:
  /* APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRP-BRW MAIN-FRAME
ON VALUE-CHANGED OF GRP-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE INSURED THEN DO:
      ENABLE Btn_View WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      DISABLE Btn_View WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_RecType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_RecType MAIN-FRAME
ON VALUE-CHANGED OF LC_RecType IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_RecType.
   IF LC_RecType = "1" THEN
      ASSIGN MAIN-BRW:TOOLTIP = "Most Recent Policies".
   ELSE
      ASSIGN MAIN-BRW:TOOLTIP = "History Policies".
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  /* APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE INSURED THEN DO:
      ENABLE Btn_View WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      DISABLE Btn_View WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME GRP-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
FIND PERSONS WHERE PERSONS.PIN = PI_InsPIN NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN LI_InsPIN = PI_InsPIN
          LC_Insured = {incl\FullName.i}.
   RUN enable_UI.
   RUN SetFrame.
   WAIT-FOR CHOOSE OF Btn_Close IN FRAME {&FRAME-NAME}.
END.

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
  DISPLAY LI_InsPIN LC_Insured LC_RecType 
      WITH FRAME MAIN-FRAME.
  ENABLE LC_RecType Btn_View Btn_Print Btn_Help Btn_Close MAIN-BRW GRP-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenGrpQuery MAIN-FRAME 
PROCEDURE OpenGrpQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY GRP-BRW
          FOR EACH B-INSURED WHERE B-INSURED.PIN     = LI_InsPIN
                               AND B-INSURED.Product =  "_GR" NO-LOCK,
              EACH GROUPS WHERE GROUPS.Grp_SerNo     = B-INSURED.Policy_No NO-LOCK,
              EACH PERSONS OF GROUPS NO-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenPolicy MAIN-FRAME 
PROCEDURE OpenPolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF INSURED.Product <> "_GR" AND
      AVAILABLE POLCOM THEN DO:
      ASSIGN FRAME MAIN-FRAME:VISIBLE = no
             LC_Program = GetProgram("insur\PolMain.w", GL_Develop).
      RUN VALUE(LC_Program) (BUFFER POLCOM, "View", WH-Window).
      ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
      APPLY "ENTRY" TO GRP-BRW.
   END.
   ELSE DO:
      IF AVAILABLE GROUPS THEN DO:
         ASSIGN FRAME MAIN-FRAME:VISIBLE = no
                LC_Program = GetProgram("insur\group\Groups.w", GL_Develop).
         RUN VALUE(LC_Program) (POLCOM.PIN).
         ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
         APPLY "ENTRY" TO GRP-BRW.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY MAIN-BRW
          FOR EACH INSURED WHERE INSURED.PIN     = LI_InsPIN NO-LOCK,
              EACH POLCOM WHERE POLCOM.Rec_Type  = LC_RecType
                            AND POLCOM.Product   =INSURED.Product
                            AND POLCOM.Policy_No = INSURED.Policy_No NO-LOCK,
              EACH CURRENCY OF POLCOM NO-LOCK.
   DISPLAY MAIN-BRW
      WITH FRAME MAIN-FRAME.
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

   RUN OpenQuery.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

