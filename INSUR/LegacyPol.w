&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-OLDNOS NO-UNDO LIKE POLPORTF.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\AcqPortf.w
  Description: Acquired Portfolio
------------------------------------------------------------------------*/
/* Parameters Definitions ---                                           */

{incl\sysvar.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT-OUTPUT PARAMETER PI_PolSerNo  AS INT NO-UNDO.
&ELSE
 DEF VAR PI_PolSerNo AS INT NO-UNDO.
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR cWork AS CHAR NO-UNDO.
DEF VAR cCodes AS CHAR NO-UNDO.
DEF VAR cSource AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR cPolicyNo AS CHAR NO-UNDO.
DEF VAR LL_Proposal AS LOG NO-UNDO.
DEF VAR LR_Recid AS RECID NO-UNDO.
DEF VAR nOld AS INT NO-UNDO.
DEF VAR LL_CanChange AS LOG NO-UNDO.
DEF VAR LL_Work AS LOG NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES POLPORTF T-OLDNOS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW POLPORTF.SourcePolicyNo ~
IF (SUBSTR(POLPORTF.Product,1,1) = "0") THEN ("Proposal: " + TRIM(SUBSTR(POLPORTF.Product,2)) + "/") ELSE (TRIM(POLPORTF.Product) + "/" + TRIM(STRING(POLPORTF.Policy_No))) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW POLPORTF.SourcePolicyNo 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW~
 ~{&FP1}SourcePolicyNo ~{&FP2}SourcePolicyNo ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW POLPORTF
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW POLPORTF
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH POLPORTF ~
      WHERE POLPORTF.PolicySource = cSource NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW POLPORTF
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW POLPORTF


/* Definitions for BROWSE OLD-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-OLD-BRW T-OLDNOS.SourcePolicyNo 
&Scoped-define ENABLED-FIELDS-IN-QUERY-OLD-BRW T-OLDNOS.SourcePolicyNo 
&Scoped-define FIELD-PAIRS-IN-QUERY-OLD-BRW~
 ~{&FP1}SourcePolicyNo ~{&FP2}SourcePolicyNo ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-OLD-BRW T-OLDNOS
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-OLD-BRW T-OLDNOS
&Scoped-define OPEN-QUERY-OLD-BRW OPEN QUERY OLD-BRW FOR EACH T-OLDNOS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-OLD-BRW T-OLDNOS
&Scoped-define FIRST-TABLE-IN-QUERY-OLD-BRW T-OLDNOS


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-OLD-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS MAIN-BRW B_Reports B_HELP Btn_OK cPolicy ~
B_Edit OLD-BRW 
&Scoped-Define DISPLAYED-OBJECTS cPolicy 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-5 POLCOM.PIN POLCOM.Pol_SerNo POLCOM.InsPIN ~
POLCOM.Proposal POLCOM.Inception POLCOM.Expiry POLCOM.Net_Premium ~
POLCOM.Total_Premium 
&Scoped-define List-6 cIMSPolicy 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_OK 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "New":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Change 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "Change":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Change Legacy Policy No".

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Press Edit to Enable...".

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_d":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Change Old Legacy Policy Nos".

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Save Legacy Old Policy Nos".

DEFINE BUTTON B_Select 
     LABEL "Select Policy >>" 
     SIZE 18.4 BY 1.14.

DEFINE VARIABLE CB_Source AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 1
     LIST-ITEMS "Legacy Portfolio" 
     SIZE 58.8 BY 1
     BGCOLOR 14 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE cIMSPolicy AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 60.6 BY 2.33 TOOLTIP "Policy Holder"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cPolicy AS CHARACTER FORMAT "X(30)":U 
     VIEW-AS FILL-IN 
     SIZE 31.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-140
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 34.6 BY 1.67.

DEFINE RECTANGLE RECT-142
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 34.6 BY 1.91.

DEFINE RECTANGLE RECT-143
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 34.6 BY 1.71.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      POLPORTF SCROLLING.

DEFINE QUERY OLD-BRW FOR 
      T-OLDNOS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      POLPORTF.SourcePolicyNo COLUMN-LABEL " Legacy Policy no" FORMAT "X(35)"
      IF (SUBSTR(POLPORTF.Product,1,1) = "0") THEN ("Proposal: " + TRIM(SUBSTR(POLPORTF.Product,2)) + "/") ELSE (TRIM(POLPORTF.Product) + "/" + TRIM(STRING(POLPORTF.Policy_No))) COLUMN-LABEL " IMS Policy No" FORMAT "X(20)"
  ENABLE
      POLPORTF.SourcePolicyNo
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 60.6 BY 12.33.

DEFINE BROWSE OLD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS OLD-BRW MAIN-FRAME _STRUCTURED
  QUERY OLD-BRW DISPLAY
      T-OLDNOS.SourcePolicyNo COLUMN-LABEL " Legacy Policy nos"
  ENABLE
      T-OLDNOS.SourcePolicyNo HELP ""
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 34.6 BY 13.86
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     MAIN-BRW AT ROW 1.43 COL 1.2 HELP
          "Acquired Portfolio List"
     B_Change AT ROW 1.67 COL 63.4 HELP
          "Change Source / Policy No"
     B_Reports AT ROW 1.67 COL 79 HELP
          "Generate Reports"
     B_HELP AT ROW 1.67 COL 85 HELP
          "Help"
     Btn_OK AT ROW 1.67 COL 90.8
     CB_Source AT ROW 1.81 COL 2.2 NO-LABEL
     cPolicy AT ROW 3.86 COL 62 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     B_Edit AT ROW 5.48 COL 63.4 HELP
          "Change Source / Policy No"
     B_Add AT ROW 5.48 COL 69.2 HELP
          "Change Source / Policy No"
     B_Delete AT ROW 5.48 COL 75 HELP
          "Change Source / Policy No"
     B_Save AT ROW 5.48 COL 90.8 HELP
          "Change Source / Policy No"
     OLD-BRW AT ROW 7.05 COL 62.4
     cIMSPolicy AT ROW 13.95 COL 1.2 NO-LABEL
     B_Select AT ROW 19.81 COL 43.4
     POLCOM.PIN AT ROW 16.38 COL 15.2 COLON-ALIGNED
          LABEL "P/Holder PIN"
           VIEW-AS TEXT 
          SIZE 16 BY .67
          FGCOLOR 0 FONT 8
     POLCOM.Pol_SerNo AT ROW 16.38 COL 42.4 COLON-ALIGNED
          LABEL "s/n"
           VIEW-AS TEXT 
          SIZE 17.4 BY .62
          FGCOLOR 7 FONT 8
     POLCOM.InsPIN AT ROW 17.19 COL 15.2 COLON-ALIGNED
          LABEL "Insured PIN"
           VIEW-AS TEXT 
          SIZE 16 BY .67
          FGCOLOR 0 FONT 8
     POLCOM.Proposal AT ROW 17.19 COL 42.4 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 17.4 BY .62
          FONT 8
     POLCOM.Inception AT ROW 17.91 COL 15.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 16 BY .67
          FGCOLOR 0 FONT 8
     POLCOM.Expiry AT ROW 18.62 COL 15.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 16 BY .67
          FGCOLOR 0 FONT 8
     POLCOM.Net_Premium AT ROW 19.43 COL 15.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 25 BY .67 TOOLTIP "Annual Net Premium"
          FGCOLOR 0 FONT 8
     POLCOM.Total_Premium AT ROW 20.29 COL 15.2 COLON-ALIGNED
          LABEL "Total Premium"
           VIEW-AS TEXT 
          SIZE 25 BY .67 TOOLTIP "Total Annual Premium"
          FGCOLOR 0 FONT 8
     RECT-143 AT ROW 5.24 COL 62.4
     RECT-140 AT ROW 1.43 COL 62.4
     RECT-142 AT ROW 3.43 COL 62.4
     " Find Legacy Policy no" VIEW-AS TEXT
          SIZE 22.6 BY .62 AT ROW 3.14 COL 63.8
     SPACE(11.39) SKIP(17.42)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Find Legacy Policy...".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-OLDNOS T "?" NO-UNDO ims POLPORTF
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW TEXT-1 MAIN-FRAME */
/* BROWSE-TAB OLD-BRW B_Save MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Change IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "LEGACY-MAIN".

/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Select IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Select:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR COMBO-BOX CB_Source IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       CB_Source:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR EDITOR cIMSPolicy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       cIMSPolicy:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       cIMSPolicy:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       POLCOM.Expiry:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       POLCOM.Inception:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.InsPIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL                                     */
ASSIGN 
       POLCOM.InsPIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Net_Premium IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       POLCOM.Net_Premium:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.PIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL                                     */
ASSIGN 
       POLCOM.PIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Pol_SerNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL                                     */
ASSIGN 
       POLCOM.Pol_SerNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       POLCOM.Proposal:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-140 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-142 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-143 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Total_Premium IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL                                     */
ASSIGN 
       POLCOM.Total_Premium:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.POLPORTF"
     _Where[1]         = "POLPORTF.PolicySource = cSource"
     _FldNameList[1]   > ims.POLPORTF.SourcePolicyNo
"POLPORTF.SourcePolicyNo" " Legacy Policy no" "X(35)" "character" ? ? ? ? ? ? yes ?
     _FldNameList[2]   > "_<CALC>"
"IF (SUBSTR(POLPORTF.Product,1,1) = ""0"") THEN (""Proposal: "" + TRIM(SUBSTR(POLPORTF.Product,2)) + ""/"") ELSE (TRIM(POLPORTF.Product) + ""/"" + TRIM(STRING(POLPORTF.Policy_No)))" " IMS Policy No" "X(20)" ? ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE OLD-BRW
/* Query rebuild information for BROWSE OLD-BRW
     _TblList          = "Temp-Tables.T-OLDNOS"
     _FldNameList[1]   > Temp-Tables.T-OLDNOS.SourcePolicyNo
"T-OLDNOS.SourcePolicyNo" " Legacy Policy nos" ? "character" ? ? ? ? ? ? yes ""
     _Query            is OPENED
*/  /* BROWSE OLD-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Find Legacy Policy... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Find Legacy Policy... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK MAIN-FRAME
ON CHOOSE OF Btn_OK IN FRAME MAIN-FRAME /* Done */
DO:
   IF B_Save:SENSITIVE THEN DO:
      LL_Work = no.
      MESSAGE "You did not Save before Leaving," SKIP(1)
              
"   Data Changed will be Lost!" SKIP(1)
              "Sure you want to Leave Now?" SKIP(1) 
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-FRAME
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* New */
DO:
   DEF VAR LR_New AS RECID NO-UNDO.
   CREATE T-OLDNOS.
   ASSIGN T-OLDNOS.Product = ""
          nOld = nOld + 1
          T-OLDNOS.Policy_No = nOld
          T-OLDNOS.SourcePolicyNo = "NewLegacyPolicyNo"
          LR_New = RECID(T-OLDNOS).
   OPEN QUERY OLD-BRW
          FOR EACH T-OLDNOS NO-LOCK.
   REPOSITION OLD-BRW TO RECID LR_New NO-ERROR.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Change
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Change MAIN-FRAME
ON CHOOSE OF B_Change IN FRAME MAIN-FRAME /* Change */
DO:
   RUN insur\ChgLegacyPolicy.p (BUFFER POLCOM, cPolicyNo).
   FIND CURRENT POLPORTF NO-LOCK NO-ERROR.
   MAIN-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-FRAME
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   DELETE T-OLDNOS.
   OPEN QUERY OLD-BRW
          FOR EACH T-OLDNOS NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-FRAME
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   IF NOT LL_CanChange THEN DO:
      MESSAGE "Sorry, but you're not allowed to do so!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
   END.
   ASSIGN T-OLDNOS.SourcePolicyNo:READ-ONLY IN BROWSE OLD-BRW = no
          B_Edit:SENSITIVE = no
          B_Add:SENSITIVE = yes
          B_Delete:SENSITIVE = yes
          B_Save:SENSITIVE = yes
          B_Add:TOOLTIP = "Add an OLD Legacy Policy#"
          B_Delete:TOOLTIP = "Delete Selected Legacy Policy#".
          
   DISABLE MAIN-BRW B_Select B_Change B_HELP B_Reports 
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-FRAME
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   RUN PrintReport.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-FRAME
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN SaveOldNos.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Select
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Select MAIN-FRAME
ON CHOOSE OF B_Select IN FRAME MAIN-FRAME /* Select Policy >> */
DO:
   IF AVAILABLE POLCOM THEN DO:
      PI_PolSerNo = POLCOM.Pol_SerNo.
     &IF DEFINED(UIB_is_Running) NE 0 &THEN
      MESSAGE PI_PolSerNo.
     &ENDIF
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Source
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Source MAIN-FRAME
ON VALUE-CHANGED OF CB_Source IN FRAME MAIN-FRAME
DO:
   ASSIGN cWork = cSource
          i = INTEGER(SUBSTR(CB_Source:SCREEN-VALUE,1,1)).
   IF i = 0 THEN DO:
      MESSAGE "Please Source of Acquired Portfolio!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      DISPLAY CB_Source WITH FRAME MAIN-FRAME.
      RETURN "".
   END.
   ASSIGN CB_Source
          cSource = ENTRY(i, cCodes)
          cPolicy:SENSITIVE = yes.
   IF cWork <> cSource THEN DO:
      RUN OpenQuery.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cPolicy MAIN-FRAME
ON LEAVE OF cPolicy IN FRAME MAIN-FRAME
DO:
   ASSIGN cPolicy.
   cPolicy = REPLACE(cPolicy, "/*", "*").
   RUN CleanString(INPUT-OUTPUT cPolicy).
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE POLPORTF THEN DO:
      ASSIGN LL_Proposal = SUBSTR(POLPORTF.Product,1,1) = "0"
             cPolicyNo = POLPORTF.SourcePolicyNo
             T-OLDNOS.SourcePolicyNo:READ-ONLY IN BROWSE OLD-BRW = yes
             B_Save:SENSITIVE = no
             B_Add:SENSITIVE = no
             B_Delete:SENSITIVE = no
             B_Edit:SENSITIVE = yes
             LR_Recid = RECID(POLPORTF)
             B_Add:TOOLTIP = "Press Edit to Enable..."
             B_Delete:TOOLTIP = "Press Edit to Enable...".
      /* MESSAGE POLPORTF.OldPolicyNos. */
      IF LL_Proposal THEN DO:
         FIND POLCOM WHERE POLCOM.Pol_SerNo = POLPORTF.Policy_No NO-LOCK NO-ERROR.
      END.
      ELSE DO:
         FIND POLCOM WHERE POLCOM.Rec_Type = "1"
                       AND POLCOM.Product = POLPORTF.Product
                       AND POLCOM.Policy_No = POLPORTF.Policy_No NO-LOCK NO-ERROR.
      END.
      IF NOT AVAILABLE POLCOM THEN DO:
         ASSIGN cIMSPolicy = "IMS " + STRING(LL_Proposal, "Proposal/Policy") + " Not Found!"
                B_Change:SENSITIVE = no.
         HIDE {&LIST-5} IN FRAME MAIN-FRAME.
      END.
      ELSE DO:
         ASSIGN cIMSPolicy = POLCOM.PolicyName.
                B_Change:SENSITIVE = LL_CanChange.
         DISPLAY {&LIST-5} WITH FRAME MAIN-FRAME.
      END.
      RUN SetOldNos.
      DISPLAY {&LIST-6} WITH FRAME MAIN-FRAME.
      ENABLE {&LIST-6} WITH FRAME MAIN-FRAME.
      IF PI_PolSerNo = 0 THEN DO:
         DISPLAY B_Select WITH FRAME MAIN-FRAME.
         ENABLE  B_Select WITH FRAME MAIN-FRAME.
      END.
   END.
   ELSE DO:
      HIDE {&LIST-6} {&LIST-5} B_Select OLD-BRW IN FRAME MAIN-FRAME.
      ASSIGN B_Change:SENSITIVE = no
             B_Save:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME OLD-BRW
&Scoped-define SELF-NAME OLD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL OLD-BRW MAIN-FRAME
ON VALUE-CHANGED OF OLD-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-OLDNOS THEN DO:
      ASSIGN B_Delete:SENSITIVE = LL_CanChange AND B_Add:SENSITIVE.
   END.
   ELSE DO:
      ASSIGN B_Delete:SENSITIVE = no
             B_Add:SENSITIVE = LL_CanChange AND (B_Edit:SENSITIVE = no).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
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
   ASSIGN POLPORTF.SourcePolicyNo:READ-ONLY IN BROWSE MAIN-BRW = yes
          T-OLDNOS.SourcePolicyNo:READ-ONLY IN BROWSE OLD-BRW = yes
          cSource = "Legacy".
   RUN enable_UI.
   WAIT-FOR "CHOOSE" OF Btn_OK
         OR "CHOOSE" OF B_Select.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanString MAIN-FRAME 
PROCEDURE CleanString :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT-OUTPUT PARAMETER pcWork AS CHAR  NO-UNDO.
 DO WITH FRAME MAIN-FRAME:
   ASSIGN pcWork = REPLACE(pcWork, ".", "-")
          pcWork = REPLACE(pcWork, "_", "-")
          pcWork = REPLACE(pcWork, ":", "")
          pcWork = REPLACE(pcWork, ";", "")
          pcWork = REPLACE(pcWork, "^", "")
          pcWork = REPLACE(pcWork, "+", "")
          pcWork = REPLACE(pcWork, "!", "")
          pcWork = REPLACE(pcWork, "@", "")
          pcWork = REPLACE(pcWork, "#", "")
          pcWork = REPLACE(pcWork, "$", "")
          pcWork = REPLACE(pcWork, "%", "")
          pcWork = REPLACE(pcWork, "&", "")
          pcWork = REPLACE(pcWork, "(", "")
          pcWork = REPLACE(pcWork, ")", "")
          pcWork = REPLACE(pcWork, "=", "")
          pcWork = REPLACE(pcWork, "|", "")
          pcWork = REPLACE(pcWork, "\", "")
          pcWork = REPLACE(pcWork, "'", "")
          pcWork = REPLACE(pcWork, '"', "")
          pcWork = REPLACE(pcWork, "[", "")
          pcWork = REPLACE(pcWork, "]", "")
          pcWork = REPLACE(pcWork, "?", "")
          pcWork = REPLACE(pcWork, " ", "").
   REPEAT WHILE INDEX(pcWork, " ") > 0:
      pcWork = REPLACE(pcWork, " ", "").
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
  DISPLAY cPolicy 
      WITH FRAME MAIN-FRAME.
  ENABLE MAIN-BRW B_Reports B_HELP Btn_OK cPolicy B_Edit OLD-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF cPolicy = "" THEN DO:
      OPEN QUERY MAIN-BRW
             FOR EACH POLPORTF WHERE POLPORTF.PolicySource = cSource NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY MAIN-BRW
             FOR EACH POLPORTF WHERE POLPORTF.OldPolicyNos CONTAINS cPolicy NO-LOCK.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintReport MAIN-FRAME 
PROCEDURE PrintReport :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   
ASSIGN MAIN-BRW:PRIVATE-DATA = "Portfolio Acquired from: " + 
                   SUBSTR(CB_Source:SCREEN-VALUE,5) + " - " + 
                   (IF cPolicy = "" THEN "(ALL)"
                       ELSE ("Policy no: " + cPolicy)).
   RUN util\BrwSend.w (MAIN-BRW:Handle).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveOldNos MAIN-FRAME 
PROCEDURE SaveOldNos :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cWork AS CHAR NO-UNDO.
DEF VAR cList AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   cList = POLPORTF.SourcePolicyNo.
   RUN CleanString(INPUT-OUTPUT cList).
   FOR EACH T-OLDNOS NO-LOCK:
       IF T-OLDNOS.SourcePolicyNo = "" OR
          T-OLDNOS.SourcePolicyNo = "NewLegacyPolicyNo" THEN NEXT.
       ASSIGN cWork = UPPER(TRIM(T-OLDNOS.SourcePolicyNo))
              cWork = REPLACE(cWork, "*", "").
       RUN CleanString (INPUT-OUTPUT cWork).
       cList = cList + " " + cWork.
   END.
   /* MESSAGE cList. */
   FIND POLPORTF WHERE RECID(POLPORTF) = LR_RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE POLPORTF THEN DO:
      MESSAGE "Legacy Policy Nos Record is Currently Locked by Another User" SKIP(1)
              "Please try sometimes later!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
   END.
   ASSIGN POLPORTF.OldPolicyNos = cList.
   FIND POLPORTF WHERE RECID(POLPORTF) = LR_RECID NO-LOCK NO-ERROR.
   ENABLE MAIN-BRW B_Select B_Change B_HELP B_Reports.
   APPLY "ENTRY" TO MAIN-BRW.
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
   
RUN lib\CanDoIt.p ("POLCOM", "ChangeLegacy", OUTPUT LL_CanChange).
   ASSIGN cWork = " << Select Source of Business >>"
          cCodes = ""
          i = 1.
   FOR EACH CODES WHERE CODES.Tbl_Name = "_PAQS" NO-LOCK:
       ASSIGN cCodes = cCodes + "," + CODES.Code
              i = i + 1
              cWork = cWork + "," + TRIM(STRING(i)) +
                      " - " + REPLACE(CODES.Eng_Full, "-", " ").
   END.
   IF i = 0 THEN RETURN "ERROR".
   ASSIGN CB_Source:LIST-ITEMS = cWork
          CB_Source = ENTRY(1, cWork).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetOldNos MAIN-FRAME 
PROCEDURE SetOldNos :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-OLDNOS:
       DELETE T-OLDNOS.
   END.
   ASSIGN nOld = NUM-ENTRIES(POLPORTF.OldPolicyNos, " ").
   IF nOld > 1 THEN DO:
      DO i = 2 TO nOld:
         CREATE T-OLDNOS.
         ASSIGN T-OLDNOS.Product = ""
                T-OLDNOS.Policy_No = i
                T-OLDNOS.SourcePolicyNo = ENTRY(i, POLPORTF.OldPolicyNos, " ").
      END.
   END.
   OPEN QUERY OLD-BRW
          FOR EACH T-OLDNOS NO-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


