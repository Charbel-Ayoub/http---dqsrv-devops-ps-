&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\PINPol.w
  Description:  Help on PIN Policies
   Parameters:  P_PIN/INPUT    INT - Oerson's PIN
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    POLCOM
&SCOPED-DEFINE CALLED-BUTTON    ADD  
&SCOPED-DEFINE CALL-SEQUENCE    insur\PolCom.w
&SCOPED-DEFINE CALL-PARAM       
&SCOPED-DEFINE MAIN-TABLE       POLCOM
&SCOPED-DEFINE MAIN-KEY         TRIM(String(POLCOM.Pol_SerNo, ">>>>>>>>9"))
&SCOPED-DEFINE MAIN-DESC        POLCOM.Product
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE POLCOM.PIN = P_PIN AND POLCOM.Rec_Type = LC_RecType ~
 AND POLCOM.Product >= LC_FromProd AND POLCOM.Product <= LC_ToProd NO-LOCK, EACH CURRENCY OF POLCOM 
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_PIN     AS INT  INIT 3289         NO-UNDO.        
    DEF VAR P_Product AS CHAR INIT ""        NO-UNDO.        
    DEF VAR P_RecType AS CHAR INIT ""        NO-UNDO.        
    DEF VAR P_NEW     AS LOG  INIT True      NO-UNDO.       /* DNC */
    DEF VAR P_RETURN  AS CHAR                NO-UNDO.       /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_PIN     AS INT    NO-UNDO.
    DEF INPUT  PARAMETER P_Product AS CHAR   NO-UNDO.
    DEF INPUT  PARAMETER P_RecType AS CHAR   NO-UNDO.
    DEF INPUT  PARAMETER P_NEW     AS LOG    NO-UNDO.       /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR.            /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR LC_FromProd AS CHAR   NO-UNDO.
DEF VAR LC_ToProd   AS CHAR   NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME COVER-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES POLATM COVERAGE POLCOM CURRENCY

/* Definitions for BROWSE COVER-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-COVER-BRW COVERAGE.Eng_Desc POLATM.SI_Amt ~
POLATM.Prm_Rate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-COVER-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-COVER-BRW
&Scoped-define OPEN-QUERY-COVER-BRW OPEN QUERY COVER-BRW FOR EACH POLATM ~
      WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK, ~
      EACH COVERAGE OF POLATM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-COVER-BRW POLATM COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-COVER-BRW POLATM


/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW POLCOM.Product POLCOM.Policy_No ~
POLCOM.ChargesPct CURRENCY.Cur_Short POLCOM.Net_Premium ~
POLCOM.Total_Premium 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH POLCOM ~
      WHERE POLCOM.PIN = P_PIN ~
 AND POLCOM.Rec_Type = LC_RecType ~
 AND POLCOM.Product >= LC_FromProd ~
 AND POLCOM.Product <= LC_ToProd NO-LOCK, ~
      EACH CURRENCY OF POLCOM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW POLCOM CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW POLCOM


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help LC_RecType ~
HELP-BRW COVER-BRW 
&Scoped-Define DISPLAYED-OBJECTS LC_Header LC_Product LC_RecType lc_Name ~
LC_ProductName LC_Currency LC_Prototype 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Header lc_Name LC_Currency LC_Prototype 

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
     LABEL "New Branch":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Policy / Proposal"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Currency AS CHARACTER FORMAT "X(50)":U 
     LABEL "C/Y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "X(256)":U INITIAL "  Policies of" 
     VIEW-AS FILL-IN 
     SIZE 20.8 BY 1.24
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE VARIABLE lc_Name AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 65.8 BY 1.05
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(3)":U 
     LABEL "&Show Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.2 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_ProductName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 64.6 BY 1.05
     BGCOLOR 7 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Prototype AS CHARACTER FORMAT "X(40)":U 
     LABEL "Description" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 66.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_RecType AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Pr&oposals", "0",
"&Policies", "1"
     SIZE 13.2 BY 1.67
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY COVER-BRW FOR 
      POLATM, 
      COVERAGE SCROLLING.

DEFINE QUERY HELP-BRW FOR 
      POLCOM, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE COVER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS COVER-BRW HELP-WIN _STRUCTURED
  QUERY COVER-BRW NO-LOCK DISPLAY
      COVERAGE.Eng_Desc COLUMN-LABEL "Coverage Description" COLUMN-FONT 4
      POLATM.SI_Amt COLUMN-FONT 4
      POLATM.Prm_Rate COLUMN-LABEL "Rate/mil" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 80.4 BY 7
         BGCOLOR 15 FGCOLOR 4 FONT 8 TOOLTIP "Seleted Policy/Proposal Coverages".

DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      POLCOM.Product COLUMN-LABEL "Prod" FORMAT "X(4)" COLUMN-FGCOLOR 4 COLUMN-FONT 4
      POLCOM.Policy_No COLUMN-LABEL "Refer No." COLUMN-FGCOLOR 4 COLUMN-FONT 4
      POLCOM.ChargesPct COLUMN-LABEL "Chargs" FORMAT ">>9 %" COLUMN-FONT 4
      CURRENCY.Cur_Short COLUMN-LABEL " C / Y" FORMAT "X(7)" COLUMN-FONT 4
      POLCOM.Net_Premium COLUMN-LABEL "Annual Net Prem." COLUMN-FONT 4
      POLCOM.Total_Premium COLUMN-LABEL "Total Ann.Premium" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 80 BY 6.14
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Policy / Proposal".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.19 COL 1.6 HELP
          "Add a New User"
     B_OK AT ROW 1.19 COL 7.2 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.19 COL 12.6
     B_Help AT ROW 1.19 COL 76.4 HELP
          "Help"
     LC_Header AT ROW 1.24 COL 21 COLON-ALIGNED NO-LABEL
     LC_Product AT ROW 1.33 COL 62.2 COLON-ALIGNED HELP
          "Enter Product Code, Leave Empty for All" DEBLANK  AUTO-RETURN 
     LC_RecType AT ROW 2.67 COL 68 HELP
          "Select Records to View" NO-LABEL
     lc_Name AT ROW 3.33 COL 1.6 NO-LABEL
     HELP-BRW AT ROW 4.48 COL 1.8
     LC_ProductName AT ROW 10.76 COL 1.8 NO-LABEL
     LC_Currency AT ROW 10.76 COL 69.8 COLON-ALIGNED
     LC_Prototype AT ROW 11.91 COL 13.6 COLON-ALIGNED
     COVER-BRW AT ROW 13.05 COL 1.6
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
         TITLE              = "Policy Selection"
         COLUMN             = 65
         ROW                = 1.62
         HEIGHT             = 19.33
         WIDTH              = 82.2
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
/* BROWSE-TAB HELP-BRW lc_Name HELP-FRAME */
/* BROWSE-TAB COVER-BRW LC_Prototype HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR FILL-IN LC_Currency IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Header IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN lc_Name IN FRAME HELP-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ProductName IN FRAME HELP-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Prototype IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE COVER-BRW
/* Query rebuild information for BROWSE COVER-BRW
     _TblList          = "ims.POLATM,ims.COVERAGE OF ims.POLATM"
     _Options          = "NO-LOCK"
     _Where[1]         = "POLATM.Pol_SerNo = POLCOM.Pol_SerNo"
     _FldNameList[1]   > ims.COVERAGE.Eng_Desc
"COVERAGE.Eng_Desc" "Coverage Description" ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > ims.POLATM.SI_Amt
"POLATM.SI_Amt" ? ? "decimal" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.POLATM.Prm_Rate
"POLATM.Prm_Rate" "Rate/mil" ? "decimal" ? ? 4 ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE COVER-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.POLCOM,ims.CURRENCY OF ims.POLCOM"
     _Options          = "NO-LOCK"
     _Where[1]         = "POLCOM.PIN = P_PIN
 AND POLCOM.Rec_Type = LC_RecType
 AND POLCOM.Product >= LC_FromProd
 AND POLCOM.Product <= LC_ToProd"
     _FldNameList[1]   > ims.POLCOM.Product
"POLCOM.Product" "Prod" "X(4)" "character" ? 4 4 ? ? ? no ?
     _FldNameList[2]   > ims.POLCOM.Policy_No
"POLCOM.Policy_No" "Refer No." ? "integer" ? 4 4 ? ? ? no ?
     _FldNameList[3]   > ims.POLCOM.ChargesPct
"POLCOM.ChargesPct" "Chargs" ">>9 %" "decimal" ? ? 4 ? ? ? no ?
     _FldNameList[4]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C / Y" "X(7)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[5]   > ims.POLCOM.Net_Premium
"POLCOM.Net_Premium" "Annual Net Prem." ? "decimal" ? ? 4 ? ? ? no ?
     _FldNameList[6]   > ims.POLCOM.Total_Premium
"POLCOM.Total_Premium" "Total Ann.Premium" ? "decimal" ? ? 4 ? ? ? no ?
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
ON CHOOSE OF B_NEW IN FRAME HELP-FRAME /* New Branch */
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
  ASSIGN LC_Product:SENSITIVE = (P_Product = "")
         LC_RecType:SENSITIVE = (P_RecType = "" AND P_PIN <> 0).
  {help\FH-Entry.i}
  /*APPLY "VALUE-CHANGED" TO SELF.*/
      {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE POLCOM THEN DO:
      ASSIGN LC_Currency          = CURRENCY.Cur_Short
             LC_Prototype:VISIBLE = (P_PIN <> 0).
      FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODUCT THEN
         ASSIGN LC_ProductName = "*** Error - Product Not Found! ***".
      ELSE 
         ASSIGN LC_ProductName = PRODUCT.Prod_Desc.
      OPEN QUERY COVER-BRW
             FOR EACH POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK,
                 EACH COVERAGE OF POLATM NO-LOCK.
      IF P_PIN = 0 THEN DO:
         RUN lib\GetFull.p ("_PROTOTYPES", 
                            POLCOM.PRODUCT + "-" + STRING(POLCOM.Pol_SerNo,"999999999"),
                            "0", no,
                            OUTPUT LC_Prototype).
         DISPLAY LC_Prototype
            WITH FRAME HELP-FRAME.
      END.
   END.
   ELSE DO:
      ASSIGN LC_ProductName       = ""
             LC_Currency          = ""
             LC_Prototype:VISIBLE = no.
      OPEN QUERY COVER-BRW
             FOR EACH POLATM WHERE POLATM.Pol_SerNo = ? NO-LOCK,
                 EACH COVERAGE OF POLATM NO-LOCK.
   END.
   DISPLAY LC_ProductName
           LC_Currency
      WITH FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product HELP-WIN
ON LEAVE OF LC_Product IN FRAME HELP-FRAME /* Show Product */
DO:
   ASSIGN {&SELF-NAME} = CAPS({&SELF-NAME}:SCREEN-VALUE)
          {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
   IF {&SELF-NAME} = "" THEN
      ASSIGN LC_FromProd = ""
             LC_ToProd   = "ZZZ".
   ELSE
      ASSIGN LC_FromProd = LC_Product
             LC_ToProd   = LC_Product.
   OPEN QUERY HELP-BRW 
          FOR EACH POLCOM {&WHERE-CLAUSE} NO-LOCK.
   GET FIRST HELP-BRW NO-LOCK.
   IF AVAILABLE POLCOM THEN DO:
      REPOSITION HELP-BRW TO RECID RECID(POLCOM)  NO-ERROR.
      APPLY "ENTRY" TO HELP-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product HELP-WIN
ON RETURN OF LC_Product IN FRAME HELP-FRAME /* Show Product */
DO:
   APPLY "ENTRY" TO HELP-BRW.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_RecType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_RecType HELP-WIN
ON RETURN OF LC_RecType IN FRAME HELP-FRAME
DO:
   APPLY "TAB" TO SELF.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_RecType HELP-WIN
ON VALUE-CHANGED OF LC_RecType IN FRAME HELP-FRAME
DO:
   ASSIGN LC_RecType
          LC_Header = (IF LC_RecType = "1" 
                          THEN "  Policies "
                          ELSE "  Proposals ") +
                      (IF P_PIN <> 0 
                          THEN "of"
                          ELSE "as")
          LC_Header:SCREEN-VALUE = LC_Header.
          
   OPEN QUERY HELP-BRW 
          FOR EACH POLCOM {&WHERE-CLAUSE} NO-LOCK.
   GET FIRST HELP-BRW NO-LOCK.
   IF AVAILABLE POLCOM THEN DO:
      REPOSITION HELP-BRW TO RECID RECID(POLCOM)  NO-ERROR.
      APPLY "ENTRY" TO HELP-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COVER-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */

IF P_Product = "" THEN 
   ASSIGN LC_FromProd          = ""
          LC_ToProd            = "ZZZ".
ELSE
   ASSIGN LC_FromProd          = P_Product
          LC_ToProd            = P_Product
          LC_Product           = P_Product.

IF P_RecType = "" THEN 
   ASSIGN LC_RecType           = "1"
          LC_Header            = "  Policies ".
ELSE
   ASSIGN LC_RecType           = P_RecType
          LC_Header            = (IF P_RecType = "1" 
                                     THEN "  Policies "
                                     ELSE "  Proposals ").

IF P_PIN <> 0 THEN DO:
   FIND PERSONS WHERE PERSONS.PIN = P_PIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN DO:
      MESSAGE "Person's PIN " + string(P_PIN, ">>>>>>>9") + " was not Found!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN.
   END.
   ASSIGN LC_Name   = {incl\FullName.i}
          LC_Header = LC_Header + "of".
END.
ELSE
   ASSIGN LC_Name              = CAPS("           S t o r e d      P r o t o t y p e s")
          LC_RecType           = "0"
          LC_Header            = " Proposals as".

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
  DISPLAY LC_Header LC_Product LC_RecType lc_Name LC_ProductName LC_Currency 
          LC_Prototype 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help LC_RecType HELP-BRW COVER-BRW 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


