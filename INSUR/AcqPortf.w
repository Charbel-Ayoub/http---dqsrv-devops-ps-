&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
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

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES POLPORTF POLCOM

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


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH POLCOM SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME POLCOM


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Reports B_HELP Btn_OK CB_Source MAIN-BRW 
&Scoped-Define DISPLAYED-OBJECTS CB_Source cPolicy 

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

DEFINE BUTTON B_Change 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "Change":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Change Source / Policy No".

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

DEFINE BUTTON B_Select 
     LABEL "Select Policy >>" 
     SIZE 20.2 BY 1.14.

DEFINE VARIABLE CB_Source AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 58.8 BY 1
     BGCOLOR 14 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE cIMSPolicy AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 65.2 BY 2.33 TOOLTIP "Policy Holder"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cPolicy AS CHARACTER FORMAT "X(30)":U 
     VIEW-AS FILL-IN 
     SIZE 31.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-140
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33.2 BY 1.67.

DEFINE RECTANGLE RECT-141
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 61 BY 1.67.

DEFINE RECTANGLE RECT-142
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 67 BY 1.67.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      POLPORTF SCROLLING.

DEFINE QUERY MAIN-FRAME FOR 
      POLCOM SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      POLPORTF.SourcePolicyNo COLUMN-LABEL " Source Policy no" FORMAT "X(35)"
      IF (SUBSTR(POLPORTF.Product,1,1) = "0") THEN ("Proposal: " + TRIM(SUBSTR(POLPORTF.Product,2)) + "/") ELSE (TRIM(POLPORTF.Product) + "/" + TRIM(STRING(POLPORTF.Policy_No))) COLUMN-LABEL " IMS Policy No" FORMAT "X(20)"
  ENABLE
      POLPORTF.SourcePolicyNo
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 60.6 BY 10.67.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Change AT ROW 1.67 COL 97 HELP
          "Change Source / Policy No"
     B_Reports AT ROW 1.67 COL 110.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.67 COL 116.8 HELP
          "Help"
     Btn_OK AT ROW 1.67 COL 122.6
     CB_Source AT ROW 1.81 COL 3.4 NO-LABEL
     cPolicy AT ROW 1.86 COL 62 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     MAIN-BRW AT ROW 3.19 COL 1.6 HELP
          "Acquired Portfolio List"
     cIMSPolicy AT ROW 3.19 COL 64.2 NO-LABEL
     B_Select AT ROW 12.71 COL 109.2
     POLCOM.PIN AT ROW 5.62 COL 77 COLON-ALIGNED
          LABEL "P/Holder PIN"
           VIEW-AS TEXT 
          SIZE 16 BY .67
          FGCOLOR 0 FONT 8
     POLCOM.Pol_SerNo AT ROW 5.76 COL 109.6 COLON-ALIGNED
          LABEL "s/n"
           VIEW-AS TEXT 
          SIZE 17.4 BY .62
          FGCOLOR 7 FONT 8
     POLCOM.InsPIN AT ROW 6.43 COL 77 COLON-ALIGNED
          LABEL "Insured PIN"
           VIEW-AS TEXT 
          SIZE 16 BY .67
          FGCOLOR 0 FONT 8
     POLCOM.Proposal AT ROW 6.57 COL 109.6 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 17.4 BY .62
          FONT 8
     POLCOM.Inception AT ROW 7.14 COL 77 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 16 BY .67
          FGCOLOR 0 FONT 8
     POLCOM.Expiry AT ROW 7.86 COL 77 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 16 BY .67
          FGCOLOR 0 FONT 8
     POLCOM.Net_Premium AT ROW 8.67 COL 77 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 25 BY .67 TOOLTIP "Annual Net Premium"
          FGCOLOR 0 FONT 8
     POLCOM.Total_Premium AT ROW 9.52 COL 77 COLON-ALIGNED
          LABEL "Total Premium"
           VIEW-AS TEXT 
          SIZE 25 BY .67 TOOLTIP "Total Annual Premium"
          FGCOLOR 0 FONT 8
     RECT-141 AT ROW 1.43 COL 1.8
     RECT-140 AT ROW 1.43 COL 96.2
     RECT-142 AT ROW 1.43 COL 62.4
     " Find Policy no" VIEW-AS TEXT
          SIZE 14.6 BY .62 AT ROW 1.1 COL 63.2
     " Acquired from" VIEW-AS TEXT
          SIZE 14.6 BY .62 AT ROW 1.1 COL 2.8
     SPACE(112.59) SKIP(12.37)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Acquired Portfolio...".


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
                                                                        */
/* BROWSE-TAB MAIN-BRW cPolicy MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Change IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ACQPORTF-MAIN".

/* SETTINGS FOR BUTTON B_Select IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Select:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR COMBO-BOX CB_Source IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR EDITOR cIMSPolicy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       cIMSPolicy:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       cIMSPolicy:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cPolicy IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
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
/* SETTINGS FOR RECTANGLE RECT-141 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-142 IN FRAME MAIN-FRAME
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
"POLPORTF.SourcePolicyNo" " Source Policy no" "X(35)" "character" ? ? ? ? ? ? yes ?
     _FldNameList[2]   > "_<CALC>"
"IF (SUBSTR(POLPORTF.Product,1,1) = ""0"") THEN (""Proposal: "" + TRIM(SUBSTR(POLPORTF.Product,2)) + ""/"") ELSE (TRIM(POLPORTF.Product) + ""/"" + TRIM(STRING(POLPORTF.Policy_No)))" " IMS Policy No" "X(20)" ? ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _TblList          = "ims.POLCOM"
     _Options          = "SHARE-LOCK"
     _Query            is OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Acquired Portfolio... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Acquired Portfolio... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Change
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Change MAIN-FRAME
ON CHOOSE OF B_Change IN FRAME MAIN-FRAME /* Change */
DO:
   RUN insur\ChgPortfSrc.p (BUFFER POLCOM, cSource, cPolicyNo).
   
FIND CURRENT POLPORTF NO-LOCK NO-ERROR.
   IF POLPORTF.PolicySource = cSource THEN DO:
      IF POLPORTF.SourcePolicyNo = cPolicyNo THEN RETURN "".
      MAIN-BRW:REFRESH().
      RETURN "".
   END.
   ASSIGN cPolicy = "".
   RUN OpenQuery.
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
      
       cPolicyNo = POLPORTF.SourcePolicyNo.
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
                B_Change:SENSITIVE = yes.
         DISPLAY {&LIST-5} WITH FRAME MAIN-FRAME.
      END.
      DISPLAY {&LIST-6} WITH FRAME MAIN-FRAME.
      ENABLE {&LIST-6} WITH FRAME MAIN-FRAME.
      IF PI_PolSerNo = 0 THEN DO:
         DISPLAY B_Select WITH FRAME MAIN-FRAME.
         ENABLE  B_Select WITH FRAME MAIN-FRAME.
      END.
   END.
   ELSE DO:
      HIDE {&LIST-6} {&LIST-5} B_Select IN FRAME MAIN-FRAME.
      B_Change:SENSITIVE = no.
   END.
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
   POLPORTF.SourcePolicyNo:READ-ONLY IN BROWSE MAIN-BRW = yes.
   RUN enable_UI.
   WAIT-FOR "CHOOSE" OF Btn_OK
         OR "CHOOSE" OF B_Select.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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

  {&OPEN-QUERY-MAIN-FRAME}
  GET FIRST MAIN-FRAME.
  DISPLAY CB_Source cPolicy 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Reports B_HELP Btn_OK CB_Source MAIN-BRW 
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
      i = INDEX(cPolicy, "*"). 
      IF i > 1 THEN DO:
         cWork = SUBSTR(cPolicy, 1, (i - 1)).
         OPEN QUERY MAIN-BRW
                FOR EACH POLPORTF WHERE POLPORTF.PolicySource = cSource 
                                    AND POLPORTF.SourcePolicyNo BEGINS cWork NO-LOCK.
      END.
      ELSE DO:
         OPEN QUERY MAIN-BRW
                FOR EACH POLPORTF WHERE POLPORTF.PolicySource = cSource 
                                    AND POLPORTF.SourcePolicyNo = cPolicy NO-LOCK.
      END.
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN cWork = " << Select Portfolio Source >>"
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


