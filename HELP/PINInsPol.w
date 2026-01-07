&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-POLCOM FOR POLCOM.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\group\medgulf\GrpMBSI.w
  Description: Group Member Coverages
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT  PARAMETER piPIN AS INT NO-UNDO.
&ELSE
DEF VAR piPIN AS INT NO-UNDO.
piPIN = 120126.
{incl\UIBisRun.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME INS-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES INSURED POLCOM CURRENCY CODES

/* Definitions for BROWSE INS-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-INS-BRW ~
GetPolicyNo(INSURED.Product, INSURED.Policy_No) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-INS-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-INS-BRW
&Scoped-define OPEN-QUERY-INS-BRW OPEN QUERY INS-BRW FOR EACH INSURED ~
      WHERE INSURED.PIN = piPin NO-LOCK.
&Scoped-define TABLES-IN-QUERY-INS-BRW INSURED
&Scoped-define FIRST-TABLE-IN-QUERY-INS-BRW INSURED


/* Definitions for BROWSE POL-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-POL-BRW ~
(IF POLCOM.Rec_Type = "0" THEN "<P> " ELSE "") + TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)) ~
POLCOM.Expiry ~
(IF POLCOM.Status_Code = "I" AND POLCOM.Expiry < TODAY THEN "Expired" ELSE CODES.Eng_Full) ~
POLCOM.AgencyNo 
&Scoped-define ENABLED-FIELDS-IN-QUERY-POL-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-POL-BRW
&Scoped-define OPEN-QUERY-POL-BRW OPEN QUERY POL-BRW FOR EACH POLCOM ~
      WHERE POLCOM.PIN = piPIN ~
 AND POLCOM.Rec_Type < "2" NO-LOCK, ~
      EACH CURRENCY OF POLCOM NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "_POL-STATUS"  ~
  AND CODES.Code = POLCOM.Status_Code NO-LOCK.
&Scoped-define TABLES-IN-QUERY-POL-BRW POLCOM CURRENCY CODES
&Scoped-define FIRST-TABLE-IN-QUERY-POL-BRW POLCOM


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-INS-BRW}~
    ~{&OPEN-QUERY-POL-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Help B_Done POL-BRW INS-BRW ~
lc_Editor_String 
&Scoped-Define DISPLAYED-OBJECTS lc_Editor_String iPIN cPersonName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetPolicyNo MAIN-FRAME 
FUNCTION GetPolicyNo RETURNS CHARACTER
  ( pcProduct AS CHAR, piPolicyNo AS INT )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24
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
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE lc_Editor_String AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 53.6 BY 2.76 TOOLTIP "Your Query"
     BGCOLOR 15 FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE cPersonName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 84 BY .67
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE iPIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19.4 BY 1.62.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY INS-BRW FOR 
      INSURED SCROLLING.

DEFINE QUERY POL-BRW FOR 
      POLCOM, 
      CURRENCY, 
      CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE INS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS INS-BRW MAIN-FRAME _STRUCTURED
  QUERY INS-BRW NO-LOCK DISPLAY
      GetPolicyNo(INSURED.Product, INSURED.Policy_No) COLUMN-LABEL " Policy no" FORMAT "X(37)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 41.8 BY 10.76
         BGCOLOR 8 FGCOLOR 0 FONT 4.

DEFINE BROWSE POL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS POL-BRW MAIN-FRAME _STRUCTURED
  QUERY POL-BRW NO-LOCK DISPLAY
      (IF POLCOM.Rec_Type = "0" THEN "<P> " ELSE "") + TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)) COLUMN-LABEL "   Policy No" FORMAT "X(22)"
      POLCOM.Expiry COLUMN-LABEL " Expiry  date"
      (IF POLCOM.Status_Code = "I" AND POLCOM.Expiry < TODAY THEN "Expired" ELSE CODES.Eng_Full) COLUMN-LABEL " S t a t u s" FORMAT "X(15)"
            COLUMN-FGCOLOR 12
      POLCOM.AgencyNo COLUMN-LABEL "Agc"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 60.2 BY 10.76
         FGCOLOR 9 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Print AT ROW 1.33 COL 86.2
     B_Help AT ROW 1.33 COL 92.2
     B_Done AT ROW 1.33 COL 98.2
     POL-BRW AT ROW 3.81 COL 1.8 HELP
          "Person's Insurance Portfolio"
     INS-BRW AT ROW 3.86 COL 62.6 HELP
          "Policies where Insured"
     lc_Editor_String AT ROW 14.91 COL 50.8 HELP
          "This is what was searched for..." NO-LABEL
     iPIN AT ROW 2.95 COL 4 COLON-ALIGNED
     cPersonName AT ROW 2.95 COL 18.4 COLON-ALIGNED NO-LABEL
     RECT-145 AT ROW 1.14 COL 85
     SPACE(2.39) SKIP(15.71)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Person's Insurance Portfolio".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-POLCOM B "?" ? ims POLCOM
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
   NOT-VISIBLE                                                          */
/* BROWSE-TAB POL-BRW B_Done MAIN-FRAME */
/* BROWSE-TAB INS-BRW POL-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cPersonName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       INS-BRW:HIDDEN  IN FRAME MAIN-FRAME            = TRUE.

/* SETTINGS FOR FILL-IN iPIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       lc_Editor_String:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

ASSIGN 
       POL-BRW:HIDDEN  IN FRAME MAIN-FRAME            = TRUE.

/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE INS-BRW
/* Query rebuild information for BROWSE INS-BRW
     _TblList          = "ims.INSURED"
     _Options          = "NO-LOCK"
     _Where[1]         = "INSURED.PIN = piPin"
     _FldNameList[1]   > "_<CALC>"
"GetPolicyNo(INSURED.Product, INSURED.Policy_No)" " Policy no" "X(37)" ? ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE INS-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE POL-BRW
/* Query rebuild information for BROWSE POL-BRW
     _TblList          = "ims.POLCOM,ims.CURRENCY OF ims.POLCOM,ims.CODES WHERE ims.POLCOM ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "POLCOM.PIN = piPIN
 AND POLCOM.Rec_Type < ""2"""
     _JoinCode[3]      = "CODES.Tbl_Name = ""_POL-STATUS"" 
  AND CODES.Code = POLCOM.Status_Code"
     _FldNameList[1]   > "_<CALC>"
"(IF POLCOM.Rec_Type = ""0"" THEN ""<P> "" ELSE """") + TRIM(POLCOM.Product) + ""/"" + TRIM(STRING(POLCOM.Policy_No))" "   Policy No" "X(22)" ? ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.POLCOM.Expiry
"POLCOM.Expiry" " Expiry  date" ? "date" ? ? ? ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"(IF POLCOM.Status_Code = ""I"" AND POLCOM.Expiry < TODAY THEN ""Expired"" ELSE CODES.Eng_Full)" " S t a t u s" "X(15)" ? ? 12 ? ? ? ? no ?
     _FldNameList[4]   > ims.POLCOM.AgencyNo
"POLCOM.AgencyNo" "Agc" ? "integer" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE POL-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Person's Insurance Portfolio */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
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


&Scoped-define BROWSE-NAME POL-BRW
&Scoped-define SELF-NAME POL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POL-BRW MAIN-FRAME
ON LEAVE OF POL-BRW IN FRAME MAIN-FRAME
DO:
   lc_Editor_String:SCREEN-VALUE = lc_Editor_String.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POL-BRW MAIN-FRAME
ON VALUE-CHANGED OF POL-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE POLCOM THEN DO:
      lc_Editor_String:SCREEN-VALUE = "P/H: " + POLCOM.PolicyName.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME INS-BRW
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
   WAIT-FOR CHOOSE OF B_Done.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallHelp MAIN-FRAME 
PROCEDURE CallHelp :
DO WITH FRAME MAIN-FRAME:
   IF SELF:PRIVATE-DATA = "NYD" THEN DO:
      MESSAGE "HELP IS NOT YET DEFINED!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "".
   END.
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
   APPLY "ENTRY" TO SELF.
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
  DISPLAY lc_Editor_String iPIN cPersonName 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Help B_Done POL-BRW INS-BRW lc_Editor_String 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   iPIN = piPIN.
   RUN lib\GetPName.p (piPIN, no, OUTPUT cPersonName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetPolicyNo MAIN-FRAME 
FUNCTION GetPolicyNo RETURNS CHARACTER
  ( pcProduct AS CHAR, piPolicyNo AS INT ) :
  DEF VAR cPolicyNo AS CHAR NO-UNDO.
  IF pcProduct = "_GR" THEN DO:
     FIND GROUPS WHERE GROUPS.Grp_SerNo = piPolicyNo NO-LOCK NO-ERROR.
     cPolicyNo = "Group Scheme: " + 
                 (IF AVAILABLE GROUPS THEN GROUPS.Group_ID ELSE TRIM(STRING(piPolicyNo))).
  END.
  ELSE DO:
     
cPolicyNo = TRIM(pcProduct) + "/" + TRIM(STRING(piPolicyNo)).
     
FIND PRODUCT WHERE PRODUCT.Product = pcProduct NO-LOCK NO-ERROR.
     IF AVAILABLE PRODUCT AND
        PRODUCT.Category = "H" THEN DO:
        FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = piPolicyNo NO-LOCK NO-ERROR.
        IF AVAILABLE B-POLCOM THEN DO:
           cPolicyNo = TRIM(pcProduct) + "/" + TRIM(STRING(B-POLCOM.Policy_No)).
        END.      END.
  END.
  RETURN cPolicyNo.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


