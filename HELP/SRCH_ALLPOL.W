&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\GL_NOD.w
  Description:  Help on CHART (Detail a/c - Single Selection)
   Parameters:  P_FILTER/INPUT    
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    srch_ctrt1
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    insur\alpcomput\soptrn.w
&SCOPED-DEFINE MAIN-TABLE       Polcom
&SCOPED-DEFINE MAIN-KEY         STRING(Polcom.policy_no)
&SCOPED-DEFINE MAIN-DESC        Polcom.Product
&SCOPED-DEFINE NO-FIND-KEY      no
&SCOPED-DEFINE WHERE-CLAUSE     WHERE POLCOM.Product = pc_prd /*can-do(PC_PRD,POLCOM.Product)*/  no-lock,~
                                EACH CURRENCY OF POLCOM NO-LOCK,~
                                EACH PRODUCT OF POLCOM  NO-LOCK,~
                                EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW    AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR P_RETURN AS CHAR            NO-UNDO.            /* DNC */
    DEF VAR PI_PIN   AS INT             NO-UNDO.
    DEF VAR PC_PRD     AS CHAR NO-UNDO.
/*    DEF VAR PC_POL     AS CHAR NO-UNDO.*/
    ASSIGN PI_PIN = 1200268
           PC_PRD = "kun"
/*           PC_POL = "1" */
           P_RETURN = "1".

&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW    AS LOG.                   /* DNC */    
    /*DEF INPUT PARAMETER  PI_PIN     AS INT  NO-UNDO.*/
    DEF INPUT PARAMETER  PC_PRD     AS CHAR INIT "*" NO-UNDO.
    /*DEF INPUT PARAMETER  PC_POL     AS CHAR  INIT "1" NO-UNDO.*/
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR INIT "1" NO-UNDO. /* DNC */
    assign PC_PRD = (if PC_PRD = "" then "*" else PC_PRD).
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */
DEF VAR LR_REC  AS RECID NO-UNDO.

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
&Scoped-define INTERNAL-TABLES POLCOM CURRENCY PRODUCT PERSONS

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW POLCOM.Policy_No POLCOM.PIN ~
PERSONS.PER_TITLE + " " +  PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family ~
CURRENCY.Cur_Short 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define QUERY-STRING-HELP-BRW FOR EACH POLCOM ~
      WHERE POLCOM.Product = pc_prd NO-LOCK, ~
      EACH CURRENCY OF POLCOM NO-LOCK, ~
      EACH PRODUCT OF POLCOM NO-LOCK, ~
      EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN ~
      AND PERSONS.PIN = polcom.pin NO-LOCK ~
    BY POLCOM.PIN
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH POLCOM ~
      WHERE POLCOM.Product = pc_prd NO-LOCK, ~
      EACH CURRENCY OF POLCOM NO-LOCK, ~
      EACH PRODUCT OF POLCOM NO-LOCK, ~
      EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN ~
      AND PERSONS.PIN = polcom.pin NO-LOCK ~
    BY POLCOM.PIN.
&Scoped-define TABLES-IN-QUERY-HELP-BRW POLCOM CURRENCY PRODUCT PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW POLCOM
&Scoped-define SECOND-TABLE-IN-QUERY-HELP-BRW CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-HELP-BRW PRODUCT
&Scoped-define FOURTH-TABLE-IN-QUERY-HELP-BRW PERSONS


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help cb_Prod HELP-BRW ~
RECT-163 
&Scoped-Define DISPLAYED-OBJECTS cb_Prod 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-5 cb_Prod 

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
     SIZE 5.6 BY 1.38 TOOLTIP "Add New G/L A/c".

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected G/L A/c"
     BGCOLOR 8 .

DEFINE VARIABLE cb_Prod AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 37 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-163
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 89.4 BY 1.76.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      POLCOM, 
      CURRENCY, 
      PRODUCT, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      POLCOM.Policy_No COLUMN-LABEL "         Policy #" FORMAT ">>>>>>>9":U
      POLCOM.PIN FORMAT ">>>>>>>9":U
      PERSONS.PER_TITLE + " " +  PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family COLUMN-LABEL "Description" FORMAT "x(55)":U
      CURRENCY.Cur_Short COLUMN-LABEL "C~\Y" FORMAT "X(4)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 89.4 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select General Ledger A/c".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.19 COL 3.8 HELP
          "Add a New User"
     B_OK AT ROW 1.19 COL 9.4 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.19 COL 15
     B_Help AT ROW 1.19 COL 84.4 HELP
          "Help"
     cb_Prod AT ROW 3.24 COL 12.2 COLON-ALIGNED
     HELP-BRW AT ROW 4.52 COL 2.2
     RECT-163 AT ROW 1.05 COL 2.2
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
         TITLE              = "Help on Policy No"
         COLUMN             = 45.4
         ROW                = 8.33
         HEIGHT             = 16.05
         WIDTH              = 91.8
         MAX-HEIGHT         = 26.62
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.62
         VIRTUAL-WIDTH      = 160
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
/* BROWSE-TAB HELP-BRW cb_Prod HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR COMBO-BOX cb_Prod IN FRAME HELP-FRAME
   5                                                                    */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.POLCOM,ims.CURRENCY OF ims.POLCOM,ims.PRODUCT OF ims.POLCOM,ims.PERSONS WHERE ims.POLCOM ..."
     _Options          = "NO-LOCK"
     _OrdList          = "ims.POLCOM.PIN|yes"
     _Where[1]         = "POLCOM.Product = pc_prd"
     _JoinCode[4]      = "PERSONS.PIN = POLCOM.PIN"
     _Where[4]         = "PERSONS.PIN = polcom.pin"
     _FldNameList[1]   > ims.POLCOM.Policy_No
"POLCOM.Policy_No" "         Policy #" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   = ims.POLCOM.PIN
     _FldNameList[3]   > "_<CALC>"
"PERSONS.PER_TITLE + "" "" +  PERSONS.FirstName + "" "" + PERSONS.Father + "" "" + PERSONS.Family" "Description" "x(55)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C\Y" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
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


&Scoped-define SELF-NAME cb_Prod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cb_Prod HELP-WIN
ON VALUE-CHANGED OF cb_Prod IN FRAME HELP-FRAME /* Product */
DO:
   ASSIGN {&SELF-NAME}.
   {incl\GETCOMBO.I pc_prd CB_PROD}.
   {&OPEN-QUERY-HELP-BRW}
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


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
 
        RUN COMBO_PRODUCT.
        /*ASSIGN LI_PIN = (PI_PIN).
        FIND PERSONS WHERE PERSONS.PIN = LI_PIN NO-LOCK NO-ERROR.
        IF NOT AVAILABLE PERSONS THEN DO:
            ASSIGN LC_PNAME = "".
        END.
        ELSE ASSIGN LC_PNAME = PERSONS.PER_TITLE + " " + {INCL\FULLNAME.I}.*/
        IF PC_PRD <> "" AND P_return <> "0" THEN RUN REPOS_BRW.

 {help\FH-MainB.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE combo_product HELP-WIN 
PROCEDURE combo_product :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DEF VAR LC_PRODC AS CHAR    NO-UNDO.
    DEF VAR LC_PRODT AS CHAR    NO-UNDO.
    
    DO WITH FRAME HELP-FRAME:
        assign LC_PRODC = ""
               LC_PRODT = "".
        FOR EACH PRODUCT NO-LOCK:
            ASSIGN LC_PRODC = LC_PRODC  + "," + PRODUCT.PRODUCT 
                   LC_PRODT = LC_PRODT  + "," + PRODUCT.Prod_Desc.
        END.
        IF LC_PRODC  <> "" THEN ASSIGN LC_PRODC = SUBSTR(LC_PRODC,2)
                                       LC_PRODT = SUBSTR(LC_PRODT,2).
        /*THEN ASSIGN LC_PRODC = "*"   + "," + SUBSTR(LC_PRODC,2)
                    LC_PRODT = "All" + "," + SUBSTR(LC_PRODT,2).*/

        ASSIGN cb_PROD:PRIVATE-DATA = LC_PRODT + "|" + LC_PRODC
               LC_PRODc = (IF PC_PRD = "" THEN "*" ELSE PC_PRD)
               {INCL\INICOMBO.I CB_PROD}
               {INCL\SETCOMBO.I lc_PRODc CB_PROD}
               CB_PROD:SCREEN-VALUE = CB_PROD.
    END.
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
  DISPLAY cb_Prod 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help cb_Prod HELP-BRW RECT-163 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE repos_brw HELP-WIN 
PROCEDURE repos_brw :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-POL    FOR POLCOM.
{&OPEN-QUERY-HELP-BRW}
FIND B-POL WHERE B-POL.Product  = PC_PRD AND
                 B-POL.Rec_Type = P_return NO-LOCK NO-ERROR.
IF AVAILABLE B-POL THEN DO:
    ASSIGN LR_REC = RECID(B-POL).
    REPOSITION HELP-BRW TO RECID LR_REC.

END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

