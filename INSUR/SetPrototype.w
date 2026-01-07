&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\SetPrototype.w
  Description: Set Prototype Usage
------------------------------------------------------------------------*/
/* Parameters Definitions --- */

DEF PARAMETER BUFFER POLCOM FOR POLCOM.


{incl\sysvar.i}

DEF VAR  P_Action  AS CHAR INIT "EDIT" NO-UNDO.
DEF VAR LL_Work     AS LOG   NO-UNDO.

DEF VAR LL_Add      AS LOG   NO-UNDO.
DEF VAR LL_3UWMember AS LOG   NO-UNDO.
DEF VAR LL_Cancel   AS LOG   NO-UNDO.
DEF VAR LI_Work     AS INT   NO-UNDO.
DEF VAR nNbr AS INT NO-UNDO.
DEF VAR i    AS INT NO-UNDO.
DEF VAR cEntry AS CHAR NO-UNDO.
DEF VAR LR_RecID AS RECID NO-UNDO.
DEF VAR LC_Work  AS CHAR NO-UNDO.
DEF VAR LC_List  AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LL_Stopped LL_ForceUsage cName LL_SetUsers ~
Btn_OK 
&Scoped-Define DISPLAYED-OBJECTS LL_Stopped cProduct LL_ForceUsage cName ~
LL_SetUsers 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LL_ForceUsage LL_SetUsers 
&Scoped-define List-3 SEL-First LL_AllUsers LL_Excluding 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_OK 
     LABEL "Save" 
     SIZE 15 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE cProduct AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 81.2 BY 2.33
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE cName AS CHARACTER FORMAT "X(80)":U 
     LABEL "Description" 
     VIEW-AS FILL-IN 
     SIZE 82.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cWarning AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 47.6 BY 1
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UserName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Not User" 
     VIEW-AS FILL-IN 
     SIZE 47.6 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-138
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 98.8 BY 4.14.

DEFINE VARIABLE SEL-First AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 28 BY 9.14
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LL_AllUsers AS LOGICAL INITIAL no 
     LABEL "All Users":L 
     VIEW-AS TOGGLE-BOX
     SIZE 16.6 BY .91
     FGCOLOR 9 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Excluding AS LOGICAL INITIAL no 
     LABEL "Excluding List":L 
     VIEW-AS TOGGLE-BOX
     SIZE 25 BY .91
     FGCOLOR 9 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_ForceUsage AS LOGICAL INITIAL no 
     LABEL "Force 1st and 2nd Underwriters to Use Product Prototypes Only" 
     VIEW-AS TOGGLE-BOX
     SIZE 88.4 BY .81
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_NoListFound AS LOGICAL INITIAL yes 
     LABEL "No List Exists":L 
     VIEW-AS TOGGLE-BOX
     SIZE 23.4 BY .91
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_SetUsers AS LOGICAL INITIAL no 
     LABEL "Set Prototype's Users Profile" 
     VIEW-AS TOGGLE-BOX
     SIZE 31.2 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Stopped AS LOGICAL INITIAL no 
     LABEL "Stopped" 
     VIEW-AS TOGGLE-BOX
     SIZE 14.8 BY .81
     FGCOLOR 12 FONT 23 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LL_Stopped AT ROW 1.62 COL 85
     cProduct AT ROW 1.95 COL 3.2 NO-LABEL
     LL_ForceUsage AT ROW 4.52 COL 3.2
     cName AT ROW 5.67 COL 15 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LL_SetUsers AT ROW 6.76 COL 6.4
     SEL-First AT ROW 7.76 COL 10.2 HELP
          "Underwriters List" NO-LABEL
     LL_AllUsers AT ROW 8.29 COL 41.4 HELP
          "You cannot Change this Setting"
     LL_Excluding AT ROW 9.29 COL 41.4 HELP
          "You cannot Change this Setting"
     LL_NoListFound AT ROW 10.43 COL 41.4 HELP
          "You cannot Change this Setting"
     LC_UserName AT ROW 11.67 COL 50 COLON-ALIGNED
     cWarning AT ROW 12.81 COL 50 COLON-ALIGNED NO-LABEL
     Btn_Cancel AT ROW 15.76 COL 70.2
     Btn_OK AT ROW 15.76 COL 85.8
     RECT-138 AT ROW 1.43 COL 2.2
     " Prototype of Product:" VIEW-AS TEXT
          SIZE 21.2 BY .67 AT ROW 1.1 COL 4
          FONT 4
     SPACE(76.59) SKIP(15.46)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Set Prototype Usage...".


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
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR EDITOR cProduct IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       cProduct:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cWarning IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cWarning:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_UserName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_UserName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_AllUsers IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       LL_AllUsers:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_Excluding IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       LL_Excluding:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_ForceUsage IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_NoListFound IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_NoListFound:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_SetUsers IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-138 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST SEL-First IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       SEL-First:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Set Prototype Usage... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   ASSIGN LL_Cancel = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK MAIN-FRAME
ON CHOOSE OF Btn_OK IN FRAME MAIN-FRAME /* Save */
DO:
   RUN SaveSettings.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cName MAIN-FRAME
ON LEAVE OF cName IN FRAME MAIN-FRAME /* Description */
DO:
  IF TRIM(cName:SCREEN-VALUE) = "" THEN DO:
      MESSAGE "Prototype Description is Mandatory!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN cName.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_AllUsers
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AllUsers MAIN-FRAME
ON VALUE-CHANGED OF LL_AllUsers IN FRAME MAIN-FRAME /* All Users */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Excluding
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Excluding MAIN-FRAME
ON VALUE-CHANGED OF LL_Excluding IN FRAME MAIN-FRAME /* Excluding List */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ForceUsage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ForceUsage MAIN-FRAME
ON VALUE-CHANGED OF LL_ForceUsage IN FRAME MAIN-FRAME /* Force 1st and 2nd Underwriters to Use Product Prototypes Only */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_NoListFound
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_NoListFound MAIN-FRAME
ON VALUE-CHANGED OF LL_NoListFound IN FRAME MAIN-FRAME /* No List Exists */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_SetUsers
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SetUsers MAIN-FRAME
ON VALUE-CHANGED OF LL_SetUsers IN FRAME MAIN-FRAME /* Set Prototype's Users Profile */
DO:
   ASSIGN {&SELF-NAME}.
   IF NOT {&SELF-NAME} THEN DO:
      HIDE {&LIST-3} LC_UserName LL_NoListFound IN FRAME MAIN-FRAME.
   END.
   ELSE DO:
      DISPLAY {&LIST-3} LC_UserName WITH FRAME MAIN-FRAME.
      ENABLE  {&LIST-3} WITH FRAME MAIN-FRAME.
      APPLY "VALUE-CHANGED" TO SEL-First.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Stopped
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Stopped MAIN-FRAME
ON VALUE-CHANGED OF LL_Stopped IN FRAME MAIN-FRAME /* Stopped */
DO:
   ASSIGN LL_Stopped.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-First
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-First MAIN-FRAME
ON ENTRY OF SEL-First IN FRAME MAIN-FRAME
DO:
    RUN OVC-SEL-First.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-First MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF SEL-First IN FRAME MAIN-FRAME
DO:
   DEF VAR LC_RETURN AS CHAR          NO-UNDO.
   DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
   LC_Work  = SEL-First:LIST-ITEMS.
   IF SEL-First:LIST-ITEMS = "Nobody" THEN
      SEL-First:LIST-ITEMS = "".
   ASSIGN LH_PARENT = SELF:FRAME
          LC_RETURN = SEL-First:LIST-ITEMS
          LH_PARENT:SENSITIVE = no.

  RUN help\User-Sel.w(False, INPUT-OUTPUT LC_RETURN).

  ASSIGN LH_PARENT:SENSITIVE = yes.
  IF LC_RETURN <> ? THEN DO:
     IF INDEX(LC_RETURN, "!") > 0 AND
        INDEX(LC_RETURN, "*") = 0 THEN DO:
        ASSIGN SEL-First:LIST-ITEMS = LC_WORK
               SEL-First = ENTRY(1,LC_WORK).
        MESSAGE "In order to  Exclude Users,  Either" SKIP(1)
                "- Select All Except List Option, or" SKIP
                "- just Select Users Member of Group."
           VIEW-AS ALERT-BOX ERROR.
     END.
     ELSE DO:
        ASSIGN LC_List = LC_Return
               SEL-First:LIST-ITEMS = LC_List
               SEL-First = ENTRY(1,LC_List).
        APPLY "ENTRY" TO SELF.
     END.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-First MAIN-FRAME
ON VALUE-CHANGED OF SEL-First IN FRAME MAIN-FRAME
DO:
    RUN OVC-SEL-First.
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
   IF P_Action = "View" THEN DO:
      DISABLE {&LIST-2} WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      DISPLAY Btn_Cancel WITH FRAME MAIN-FRAME.
      ENABLE Btn_Cancel {&LIST-2} WITH FRAME MAIN-FRAME.
      APPLY "VALUE-CHANGED" TO LL_SetUsers.
   END.
   WAIT-FOR CHOOSE OF Btn_OK
         OR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.
/* MESSAGE "Cancelled?" LL_Cancel SKIP(1)
        "Schedule:" PSchedule. */
IF LL_Cancel THEN RETURN "ERROR".
RETURN "".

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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DisplayUser MAIN-FRAME 
PROCEDURE DisplayUser :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LC_Work <> "" THEN DO:
      IF LC_Work = "*" THEN DO:
         ASSIGN LL_AllUsers          = yes
                LL_AllUsers:VISIBLE  = yes
                LL_Excluding:VISIBLE = no
                LC_UserName:VISIBLE  = no
                LL_NoListFound:VISIBLE  = no.
         HIDE cWarning IN FRAME MAIN-FRAME.
         DISPLAY LL_AllUsers.
      END.
      ELSE DO:
         LL_NoListFound:VISIBLE = no.
         IF SUBSTR(LC_Work,1,1) = "!" THEN DO:
            ASSIGN LL_AllUsers = yes
                   LL_Excluding = yes
                   LL_AllUsers:VISIBLE = yes
                   LL_Excluding:VISIBLE = yes
                   LC_UserName:LABEL = "Not".
            FIND USERS WHERE USERS.User_Id = SUBSTR(LC_Work,2) NO-LOCK NO-ERROR.
            IF NOT AVAILABLE USERS THEN
               LC_UserName:SCREEN-VALUE = "*** User Not Found! ***".
            ELSE
               LC_UserName:SCREEN-VALUE = USERS.User_Name.
            ASSIGN LC_UserName:VISIBLE = yes.
            DISPLAY LL_AllUsers LL_Excluding.
         END.
         ELSE DO:
            ASSIGN LL_AllUsers = no
                   LL_Excluding = no
                   LL_AllUsers:VISIBLE  = no
                   LL_Excluding:VISIBLE = no
                   LC_UserName:LABEL = "User".
            FIND USERS WHERE USERS.User_Id = LC_Work NO-LOCK NO-ERROR.
            IF NOT AVAILABLE USERS THEN
               LC_UserName:SCREEN-VALUE = "*** User Not Found! ***".
            ELSE
               LC_UserName:SCREEN-VALUE = USERS.User_Name.
            ASSIGN LC_UserName:VISIBLE = yes.
         END.
         IF AVAILABLE USERS THEN DO:
            IF USERS.Unit_ID <> PRODUCT.Issue_Unit AND
               NOT CAN-DO(GC_UserUnits, PRODUCT.Issue_Unit) THEN DO:
               cWarning = "User Cannot Operate this Product!".                DISPLAY cWarning WITH FRAME MAIN-FRAME.
            END.
            ELSE DO:
               HIDE cWarning IN FRAME MAIN-FRAME.
            END.
         END.
         ELSE DO:
            HIDE cWarning IN FRAME MAIN-FRAME.
         END.
      END.
   END.
END.

RETURN "".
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
  DISPLAY LL_Stopped cProduct LL_ForceUsage cName LL_SetUsers 
      WITH FRAME MAIN-FRAME.
  ENABLE LL_Stopped LL_ForceUsage cName LL_SetUsers Btn_OK 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-SEL-First MAIN-FRAME 
PROCEDURE OVC-SEL-First :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_Work = SEL-First:SCREEN-VALUE.
    IF LC_Work = "Nobody" THEN DO:
       ASSIGN LC_UserName:VISIBLE  = no
              LL_AllUsers:VISIBLE  = no
              LL_Excluding:VISIBLE = no
              LL_NoListFound:VISIBLE = yes              
              LL_NoListFound:SENSITIVE = yes
              LL_NoListFound:SCREEN-VALUE = "yes".
       RETURN.
    END.
    RUN DisplayUser.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveSettings MAIN-FRAME 
PROCEDURE SaveSettings :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iPos   AS INT  NO-UNDO.
DEF VAR i      AS INT  NO-UNDO.
DEF VAR cEntry AS CHAR NO-UNDO.
UPDATE-BLOCK:
DO ON ERROR  UNDO UPDATE-BLOCK, RETURN "ERROR"
   ON ENDKEY UNDO UPDATE-BLOCK, RETURN "ERROR"
   ON QUIT   UNDO UPDATE-BLOCK, RETURN "ERROR"
   ON STOP   UNDO UPDATE-BLOCK, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   FIND CURRENT CODES EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "Someone else is Changng the Same Record!" SKIP(1)
              "Please Repeat Operation sometimes later." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO UPDATE-BLOCK, RETURN "ERROR".
   END.
   IF NOT LL_SetUsers THEN DO:
      LC_List = "".
   END.
   ELSE DO:
      IF LC_List = "" THEN
         LL_SetUsers = no.
   END.
   ASSIGN CODES.Eng_Full = cName
          CODES.Arb_Short = STRING(LL_SetUsers,   "yes/no")
          CODES.Arb_Full = LC_List
          CODES.Frn_Full = "U:" + TRIM(STRING(GI_UserNo,">>>>>9")) +
                           " S:" + GC_Station +
                           " D:" + STRING(TODAY,"99/99/9999")
          CODES.Code_Status = NOT LL_Stopped
          CODES.Protected   = yes 
          CODES.WordIndex   = cName.
   FIND CURRENT CODES NO-LOCK NO-ERROR.
   FIND CODES WHERE CODES.Tbl_Name = "_PRODUCT-EXTENDED"
                AND CODES.Code = "FORCE-PRTOTYPE-USAGE" EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE CODES THEN DO:
      iPos = LOOKUP(PRODUCT.Product, CODES.Eng_Full).
      IF LL_ForceUsage THEN DO:
         IF iPos = 0 THEN
            CODES.Eng_Full = CODES.Eng_Full + "," + PRODUCT.Product.
         IF SUBSTR(CODES.Eng_Full,1,1) = "," THEN
            CODES.Eng_Full = SUBSTR(CODES.Eng_Full,2).
      END.
      ELSE DO:
         IF iPos > 0 THEN 
            ENTRY(iPos, CODES.Eng_Full) = "".
      END.
      ASSIGN iPos = NUM-ENTRIES(CODES.Eng_Full)
             LC_Work = "".
      IF iPos > 1 THEN DO:
         DO i = 1 TO iPos:
            cEntry = ENTRY(i, CODES.Eng_Full).
            IF cEntry <> "" THEN 
               LC_Work = LC_Work + "," + cEntry.
         END.
         IF SUBSTR(LC_Work,1,1) = "," THEN
            LC_Work = SUBSTR(LC_Work,2).
         CODES.Eng_Full = LC_Work.
      END.
      FIND CODES WHERE CODES.Tbl_Name = "_PRODUCT-EXTENDED"
                   AND CODES.Code = "FORCE-PRTOTYPE-USAGE" EXCLUSIVE-LOCK NO-WAIT NO-ERROR.

      /* Update PolicyName */
      FIND CURRENT POLCOM EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      ASSIGN POLCOM.PolicyName = "Prototype: " + cName.
      FIND CURRENT POLCOM NO-LOCK NO-ERROR.

   END.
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
   FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PRODUCT THEN RETURN "NO-PRODUCT".
   RUN lib\CanDoIt.p  ("UWREQ-3RD-GROUP", POLCOM.Product, OUTPUT LL_3UWMember).
   ASSIGN P_Action = (IF LL_3UWMember THEN "Edit" ELSE "View")
          LL_Cancel = no
          cProduct = PRODUCT.Prod_Desc
          LL_ForceUsage = no.
   FIND CODES WHERE CODES.Tbl_Name = "_PRODUCT-EXTENDED"
                AND CODES.Code = "FORCE-PRTOTYPE-USAGE" EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE CODES THEN DO:
      LL_ForceUsage = (LOOKUP(PRODUCT.Product,CODES.Eng_Full) > 0).
   END.
   FIND CODES WHERE CODES.Tbl_Name = "_PROTOTYPES"
                AND CODES.Code     = POLCOM.PRODUCT + "-" + 
                                     STRING(POLCOM.Pol_SerNo,"999999999")
                 NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN RETURN "NOT-FOUND".
   ASSIGN LR_RecID = RECID(CODES)
          cProduct = cProduct
          cName = CODES.Eng_Full
          LL_SetUsers = (CODES.Arb_Short = "yes")
          LL_Stopped  = NOT CODES.Code_Status
          LC_List  = CODES.Arb_Full
          SEL-First:LIST-ITEMS = (IF LC_List = "" THEN "Nobody" ELSE LC_List)
                SEL-First = ENTRY(1,SEL-First:LIST-ITEMS).          
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

