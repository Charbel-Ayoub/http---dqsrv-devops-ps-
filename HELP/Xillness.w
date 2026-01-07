&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\Illness.w
  Description:  Help on Medical Illness Codes
   Parameters:  P_TABLE/INPUT    CHAR - Table Name
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    CODES
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    util\Tables.w
&SCOPED-DEFINE MAIN-TABLE       CODES
&SCOPED-DEFINE MAIN-KEY         cType + "," + CODES.Code
&SCOPED-DEFINE MAIN-DESC        REPLACE(CODES.Eng_Full,",", " ") + "," + (IF CODES.Code_Status = ? THEN "_" ELSE STRING(CODES.Code_Status,"yes/no"))
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE CODES.WordIndex CONTAINS LC_Tokens
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False
&SCOPED-DEFINE PRE-RUN          SetFrame

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.
    DEF VAR P_TABLE  AS CHAR INIT "4"    NO-UNDO.
    DEF VAR P_NEW    AS LOG  INIT True         NO-UNDO.
    DEF VAR P_RETURN AS CHAR                   NO-UNDO.
&ELSE
    {incl\sysvar.i}
    DEF INPUT  PARAMETER P_TABLE        AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER P_NEW          AS LOG  NO-UNDO.
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR i         AS INT         NO-UNDO.
DEF VAR LC_Dept   AS CHAR        NO-UNDO.
DEF VAR LC_String AS CHAR        NO-UNDO.
DEF VAR LC_Tokens AS CHAR        NO-UNDO.
DEF VAR LL_Edit   AS LOG         NO-UNDO.
DEF VAR LC_Words  AS CHAR        NO-UNDO.
DEF VAR LC_CString AS CHAR        NO-UNDO.
DEF VAR cType AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CODES

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW ~
CODES.Code +  " - "  + IF (length(CODES.Eng_Full) <= 82) THEN (CODES.Eng_Full) ELSE (Substr(CODES.Eng_Full,1,79) + "...") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define QUERY-STRING-HELP-BRW FOR EACH CODES NO-LOCK
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH CODES NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW CODES
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW CODES


/* Definitions for FRAME HELP-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Clear B_NEW B_OK B_Cancel B_Help CB_Type ~
LC_LookFor HELP-BRW LC_Description 
&Scoped-Define DISPLAYED-OBJECTS CB_Type LC_LookFor LC_Description 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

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
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Clear 
     IMAGE-UP FILE "icons/clear_u.bmp":U
     IMAGE-DOWN FILE "icons/clear_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/clear_u.bmp":U NO-FOCUS
     LABEL "Clear":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Clear"
     BGCOLOR 8 .

DEFINE BUTTON B_Help DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_NEW 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "New Unit":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Add a New Code".

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Return Selected Code"
     BGCOLOR 8 .

DEFINE VARIABLE CB_Type AS CHARACTER FORMAT "X(256)":U INITIAL "2- ICD Diagnosis" 
     LABEL "Find" 
     VIEW-AS COMBO-BOX INNER-LINES 7
     LIST-ITEMS "1- Surgical Procedures","2- ICD Diagnosis","3- Imaging Procedures","4- Laboratory Codes","5- Pathology Procedures","6- Nuclear Medicine","9- External Causes of Injury" 
     DROP-DOWN-LIST
     SIZE 36.4 BY 1 TOOLTIP "Select what to View"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Description AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 95.6 BY 3.33 TOOLTIP "Full Description"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AltCode AS CHARACTER FORMAT "X(256)":U 
     LABEL "Alternate Code" 
      VIEW-AS TEXT 
     SIZE 23.8 BY .62
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_LookFor AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 86.4 BY 1.05
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_OldCode AS CHARACTER FORMAT "X(256)":U 
     LABEL "Old System Code" 
      VIEW-AS TEXT 
     SIZE 23.8 BY .62
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 95.6 BY 1.57.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      CODES.Code +  " - "  + IF (length(CODES.Eng_Full) <= 82) THEN (CODES.Eng_Full) ELSE (Substr(CODES.Eng_Full,1,79) + "...") COLUMN-LABEL " Code - Description" FORMAT "X(91)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 95.6 BY 10.48
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_Clear AT ROW 3.43 COL 91 NO-TAB-STOP 
     B_NEW AT ROW 1.38 COL 1.6 HELP
          "Add a New User"
     B_OK AT ROW 1.38 COL 8.2 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.38 COL 14
     B_Help AT ROW 1.38 COL 91 HELP
          "Help"
     CB_Type AT ROW 1.48 COL 32.8 COLON-ALIGNED HELP
          "Select Option"
     LC_LookFor AT ROW 3.57 COL 3.8 HELP
          "Enter tokens to search for and press <Enter>" NO-LABEL DEBLANK 
     HELP-BRW AT ROW 4.81 COL 2 HELP
          "Select One Item and press Return"
     LC_Description AT ROW 15.48 COL 2 NO-LABEL
     LC_AltCode AT ROW 15.48 COL 17.8 COLON-ALIGNED
     LC_OldCode AT ROW 15.48 COL 71.8 COLON-ALIGNED
     RECT-2 AT ROW 3.19 COL 2
     " Search for" VIEW-AS TEXT
          SIZE 11.2 BY .67 AT ROW 2.86 COL 3
          FONT 4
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
         TITLE              = "Help on Medical Surgical Procedures / Medical Treatments"
         COLUMN             = 29.2
         ROW                = 4.48
         HEIGHT             = 18.19
         WIDTH              = 97.6
         MAX-HEIGHT         = 19.38
         MAX-WIDTH          = 103.6
         VIRTUAL-HEIGHT     = 19.38
         VIRTUAL-WIDTH      = 103.6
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



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW HELP-WIN
  NOT-VISIBLE,,RUN-PERSISTENT                                           */
/* SETTINGS FOR FRAME HELP-FRAME
   Size-to-Fit                                                          */
/* BROWSE-TAB HELP-BRW LC_LookFor HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR FILL-IN LC_AltCode IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_AltCode:HIDDEN IN FRAME HELP-FRAME           = TRUE.

ASSIGN 
       LC_Description:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_LookFor IN FRAME HELP-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN LC_OldCode IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_OldCode:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.CODES"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > "_<CALC>"
"CODES.Code +  "" - ""  + IF (length(CODES.Eng_Full) <= 82) THEN (CODES.Eng_Full) ELSE (Substr(CODES.Eng_Full,1,79) + ""..."")" " Code - Description" "X(91)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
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


&Scoped-define SELF-NAME B_Clear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Clear HELP-WIN
ON CHOOSE OF B_Clear IN FRAME HELP-FRAME /* Clear */
DO:
   ASSIGN LC_LookFor:SCREEN-VALUE = "".
   APPLY "LEAVE" TO LC_LookFor.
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
   RUN \dqprog\util\AddCode.w (P_Table, "Add", CODES.Code).
   HELP-BRW:REFRESH().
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


&Scoped-define SELF-NAME CB_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Type HELP-WIN
ON VALUE-CHANGED OF CB_Type IN FRAME HELP-FRAME /* Find */
DO:
   ASSIGN CB_Type
          cType = SUBSTR(CB_Type:SCREEN-VALUE,1,1)
          LC_LookFor = "___".
   CASE cType:
       WHEN "1" THEN ASSIGN LC_CString = "%MED-NSP" + "S%"
                            HELP-BRW:TOOLTIP = "Surgical Codes".
       WHEN "2" THEN ASSIGN LC_CString = "%MED-NSP" + "D%"
                            HELP-BRW:TOOLTIP = "Diagnosis Codes".
       WHEN "3" THEN ASSIGN LC_CString = "%MED-NSP-IMG" + "%"
                            HELP-BRW:TOOLTIP = "Imaging Procedures".
       WHEN "4" THEN ASSIGN LC_CString = "%MED-NSP-LAB" + "%"
                            HELP-BRW:TOOLTIP = "Laboratory Codes".
       WHEN "5" THEN ASSIGN LC_CString = "%MED-NSP-PAT" + "%"
                            HELP-BRW:TOOLTIP = "Pathology Procedures".
       WHEN "6" THEN ASSIGN LC_CString = "%MED-NSP-NUC" + "%"
                            HELP-BRW:TOOLTIP = "Nuclear Medicine".
       WHEN "9" THEN ASSIGN LC_CString = "%MED-NSP" + "X%"
                            HELP-BRW:TOOLTIP = "Injury Causes".
   END CASE.
   APPLY "LEAVE" TO LC_LookFor.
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
   APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   DEF VAR iPos AS INT NO-UNDO.
   DEF VAR i    AS INT NO-UNDO.
   IF AVAILABLE CODES THEN DO:
      ASSIGN LC_AltCode = (IF CODES.Eng_Short = "" THEN "" ELSE ENTRY(2, CODES.Eng_Short))
             LC_OldCode = CODES.Frn_Short
             LC_Description = CODES.Eng_Full + " (" + LC_AltCode + ")".
      DISPLAY /* LC_AltCode LC_OldCode */ 
              LC_Description WITH FRAME HELP-FRAME.
      ASSIGN LI_Work = NUM-ENTRIES(LC_LookFor, " ").
      IF LI_WORK > 0 THEN DO:
         DO i = 1 TO LI_Work:
            ASSIGN LC_Work = ENTRY(i, LC_LookFor, " ").
            IF LENGTH(LC_Work) < 3 OR
               LC_Work = "and" THEN NEXT.
            IF INDEX(LC_Work, "*") > 0 THEN
               LC_Work = REPLACE(LC_Work, "*", "").
            ASSIGN iPos = INDEX(LC_Description, LC_Work).
            IF iPos > 0 THEN DO:
               LC_Description:SET-SELECTION(iPos, iPos + Length(LC_Work)).
               LEAVE.
            END.
         END.
      END.
   END.
   ELSE DO:
      HIDE LC_AltCode LC_OldCode LC_Description IN FRAME HELP-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_LookFor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_LookFor HELP-WIN
ON END-ERROR OF LC_LookFor IN FRAME HELP-FRAME
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_LookFor HELP-WIN
ON LEAVE OF LC_LookFor IN FRAME HELP-FRAME
DO:
  Assign LC_WORK = LC_LookFor
         LC_LookFor.
  IF LC_WORK <> LC_LookFor OR
     LC_LookFor = "" THEN DO:
      IF LC_LookFor = "" THEN DO:
         LC_Tokens = LC_CString.
      END.
      ELSE DO:
         RUN CleanDesc (LC_LookFor, OUTPUT LC_Words).
         ASSIGN LC_Tokens  = LC_CString + " (" + LC_Words + ")".
      END.
      OPEN QUERY HELP-BRW FOR EACH CODES 
                 WHERE CODES.WordIndex CONTAINS LC_Tokens NO-LOCK.
      IF AVAILABLE CODES THEN DO:
         REPOSITION HELP-BRW TO RECID RECID(CODES).
         APPLY "ENTRY" TO HELP-BRW.
      END.
      ELSE
         ASSIGN LC_Description = "No Record was found with: " + LC_Tokens.
      DISPLAY LC_Description WITH FRAME HELP-FRAME.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_LookFor HELP-WIN
ON RETURN OF LC_LookFor IN FRAME HELP-FRAME
DO:
  APPLY "LEAVE" TO SELF.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
ASSIGN PARENT-RECID = RECID(TABLES)
       LC_CString    = "%MED-NSPD%"
       LC_Tokens    = LC_CString
       LL_NEW       = False               /* Disable Security in FH-MainB.i */
       LC_WORK      = "0,".               /* Security Vector */

IF P_NEW THEN
   SECURITY-CHECK:
   DO:
      IF GL_DEVELOP THEN DO:
            LC_WORK = "1,".
            LEAVE SECURITY-CHECK.
      END.
      IF TABLES.Modifiable THEN DO:
         IF GI_UserLevel < TABLES.User_Level OR
            NOT CAN-DO(TABLES.Users, GC_UserID)  THEN LEAVE SECURITY-CHECK.
                 
         IF NOT CAN-DO(TABLES.Units, GC_UserDept) THEN DO:
            /*** Does user have access Thru his UnitsList? ***/
            LC_WORK = "0".
            IF GC_UserUnits = "*" THEN 
               LC_WORK = "1,".
            ELSE IF GC_UserUnits <> "" THEN 
               CHECK-DEPTS:
               DO i = 1 TO NUM-ENTRIES(GC_UserUnits):
                  lc_Dept = ENTRY(i, GC_UserUnits).
                  IF CAN-DO(TABLES.Units, lc_Dept) THEN DO:
                     LC_WORK = "1,".
                     LEAVE CHECK-DEPTS.
                  END.
               END.
         END.
         ELSE 
            LC_WORK = "1,".
      END.
      ELSE
         LC_WORK = "0,".
   END.         
   ASSIGN LL_New  = (ENTRY(1,LC_Work) = "1")
          LL_Edit = (ENTRY(1,LC_Work) = "1").

{help\DFHMainB.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanDesc HELP-WIN 
PROCEDURE CleanDesc :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER IN_String  AS CHAR.
DEF OUTPUT PARAMETER OUT_String AS CHAR.

DEF VAR lc_Buffer  AS CHAR NO-UNDO.
DEF VAR lc_String  AS CHAR NO-UNDO.
DEF VAR lc_Rule    AS CHAR NO-UNDO.
DEF VAR lc_Token   AS CHAR NO-UNDO.
DEF VAR lc_char    AS CHAR NO-UNDO.
                                               
DEF VAR Noise_Char AS CHAR NO-UNDO INIT "~`!@#$%&_+={}[]\:;'<>?,.Ü".
DEF VAR li_length      AS INT NO-UNDO.
DEF VAR li_TokenLength AS INT NO-UNDO.
DEF VAR i              AS INT NO-UNDO.
DEF VAR j              AS INT NO-UNDO.
   
   ASSIGN LI_Length = LENGTH(Noise_Char)
          LC_Buffer = REPLACE(IN_String, "/", " ")       /* Case AND/OR */
          LC_Buffer = REPLACE(LC_Buffer, " and ", " ")   /* Disregard   */
          LC_Buffer = REPLACE(LC_Buffer, " or " , "^")   
          LC_Buffer = REPLACE(LC_Buffer, " et " , " ")   /* Disregard   */
          LC_Buffer = REPLACE(LC_Buffer, " ou " , "^")   
          LC_Buffer = REPLACE(LC_Buffer, "|"    , "^")   
          LC_Buffer = REPLACE(LC_Buffer, "*"    , "* ")  
          LC_Buffer = REPLACE(LC_Buffer, "^"    , " ^ ")   
          /* Special Disregards for Medical Codes */
          LC_Buffer = REPLACE(LC_Buffer, "(s)" , "")
          LC_Buffer = REPLACE(LC_Buffer, "(es)" , "")
          LC_Buffer = REPLACE(LC_Buffer, " requiring " , " ")
          LC_Buffer = REPLACE(LC_Buffer, " with " , " ")
          LC_Buffer = REPLACE(LC_Buffer, " without " , " ")
          LC_Buffer = REPLACE(LC_Buffer, " into " , " ")
          LC_Buffer = REPLACE(LC_Buffer, " per " , " ")
          LC_Buffer = REPLACE(LC_Buffer, " for " , " ")
          LC_Buffer = REPLACE(LC_Buffer, " than " , " ").

   /* Eliminate Noise characters */
   DO i = 1 TO LI_Length:
      ASSIGN LC_Char   = SUBSTR(Noise_Char, i , 1)
             LC_Buffer = REPLACE(LC_Buffer, LC_Char, "").
   END.
   
   ASSIGN 
          {incl\WIdxRule.i}
          LC_Buffer = REPLACE(LC_Buffer, "-", " ")
          LI_Length = NUM-ENTRIES(LC_BUFFER, " ")        /* #Tokens */
          LC_String = "".

   PROCESS-STRING:
   DO i = 1 TO LI_Length:                                /* For each Token */
      LC_Token = ENTRY(i, LC_BUFFER, " ").

      /* Check Minimum Token Length */
      
      IF LENGTH(LC_Token) > 3 THEN DO:
         /* Eliminate DOUBLE Letters and Last Character if {e,h or eh} AND
               LENGTH of Token > 3  */
         RUN lib\TokenAdj.p (INPUT-OUTPUT LC_Token).
      END.
      ASSIGN LC_String = LC_String + " " + LC_Token.         

   END.
            
   ASSIGN OUT_String = SUBSTR(LC_String, 2).
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI HELP-WIN  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI HELP-WIN  _DEFAULT-ENABLE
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
  DISPLAY CB_Type LC_LookFor LC_Description 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_Clear B_NEW B_OK B_Cancel B_Help CB_Type LC_LookFor HELP-BRW 
         LC_Description 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery HELP-WIN 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME HELP-FRAME:
   OPEN QUERY HELP-BRW
          FOR EACH CODES {&WHERE-CLAUSE} NO-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame HELP-WIN 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iType AS INT NO-UNDO.
DO WITH FRAME HELP-FRAME:
   ASSIGN B_NEW:SENSITIVE = LL_New
          cType = P_Table
          iType = INTEGER(cType).
   IF iType = 9 THEN iType = 7.
   CB_Type = ENTRY(iType, CB_Type:LIST-ITEMS).
   DISPLAY CB_Type WITH FRAME HELP-FRAME.
   APPLY "VALUE-CHANGED" TO CB_Type.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

