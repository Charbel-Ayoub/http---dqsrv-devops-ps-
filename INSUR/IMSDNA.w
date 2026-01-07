&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-BANKAC FOR BANKAC.
DEFINE BUFFER B-CODES FOR CODES.
DEFINE BUFFER B-COVERAGE FOR COVERAGE.
DEFINE BUFFER B-LOCATION FOR LOCATION.
DEFINE BUFFER B-UNITS FOR UNITS.
DEFINE BUFFER C-CODES FOR CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\IMSDNA.w
  Description: Generate IMS DNA Structure
        Notes: Missing Data ANTIDICT, FRQCHG, GBENEFIT, GBOPTION, RIEQLIM,
                            SMAFIELD
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}

/* Local Variable Definitions ---                                       */

DEF VAR hSelected AS INT NO-UNDO.
DEF VAR hNode AS INT NO-UNDO.
DEF VAR hNodeNo AS INT NO-UNDO.
DEF VAR hProductsNode AS INT NO-UNDO.
DEF VAR A AS CHAR NO-UNDO.
DEF VAR iNode AS INT NO-UNDO.
DEF VAR j AS INT NO-UNDO.
DEF VAR cTab AS CHAR INIT "~t" NO-UNDO.
DEF VAR cSavedNodeInfo AS CHAR NO-UNDO.
DEF VAR LI_Work AS INT NO-UNDO.
DEF VAR LC_Work AS CHAR NO-UNDO.
DEF VAR LL_Work AS LOG NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR cEntry AS CHAR NO-UNDO.
DEF VAR LL_Smart AS LOG NO-UNDO.
DEF VAR cCodes AS CHAR NO-UNDO.
DEF VAR cValues AS CHAR NO-UNDO.
DEF VAR cFormat AS CHAR NO-UNDO.
DEF VAR LL_InstallParam AS LOG NO-UNDO.

DEF VAR PC_ProdKey AS CHAR NO-UNDO.
DEF VAR LC_Format AS CHAR NO-UNDO.
DEF VAR LC_Section AS CHAR NO-UNDO.
DEF VAR LC_StrKey  AS CHAR NO-UNDO.
DEF VAR cCategory AS CHAR INIT "L" NO-UNDO.
DEF VAR cCurDesc AS CHAR NO-UNDO.
DEF VAR iPage AS INT NO-UNDO.
DEF VAR iSelectedLevel AS INT NO-UNDO.
DEF VAR cSelectedLabel AS CHAR NO-UNDO.
DEF VAR lSelectedhasChildren AS LOG  NO-UNDO.
DEF VAR cParents AS CHAR EXTENT 30 NO-UNDO.
DEF VAR cTopLevel AS CHAR NO-UNDO.
DEF VAR cHiddenTables AS CHAR NO-UNDO.
DEF VAR cSystemTables AS CHAR NO-UNDO.

DEF VAR kk AS INT NO-UNDO.
DEF VAR dPrvLimit AS DEC NO-UNDO.
DEF VAR nPaths AS INT NO-UNDO.
DEF VAR LL_ShortPerDays AS LOG NO-UNDO.

DEF BUFFER B-MVISTR FOR CODES LABEL "Product Strategy".

DEF TEMP-TABLE T-TMP
    FIELD Work  AS CHAR
    FIELD Code  AS CHAR
    INDEX T-TMP IS PRIMARY Work.

DEF VAR cFileName AS CHAR NO-UNDO.
DEF STREAM R-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Bn_LoadDNA Bn_Close LL_License LL_SysParam ~
LL_Security LL_Entities LL_SystemTables LL_Branches LL_Journals LL_AccDest ~
LL_Covers LL_Classes LL_Pyramid LL_UWReq LL_AgeRates LL_RIPaths LL_Products 
&Scoped-Define DISPLAYED-OBJECTS LL_License LL_SysParam LL_Security ~
LL_Entities LL_EntitiesDetails LL_SystemTables LL_TablesDetails LL_Branches ~
LL_Journals LL_AccDest LL_Covers LL_Classes LL_Pyramid LL_UWReq LL_AgeRates ~
LL_RIPaths LL_AllRIPaths LL_Products LL_AllStrategies cMessage cCopyright 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LL_License LL_SysParam LL_Security LL_Entities ~
LL_EntitiesDetails LL_SystemTables LL_TablesDetails LL_Branches LL_Journals ~
LL_AccDest LL_Covers LL_Classes LL_Pyramid LL_UWReq LL_AgeRates LL_RIPaths ~
LL_AllRIPaths LL_Products LL_AllStrategies 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of handles for OCX Containers                            */
DEFINE VARIABLE CtrlFrame AS WIDGET-HANDLE NO-UNDO.
DEFINE VARIABLE chCtrlFrame AS COMPONENT-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_LoadDNA 
     LABEL "Load DNA Structure..." 
     SIZE 31.8 BY 1.14.

DEFINE BUTTON Bn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE cCopyright AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 44 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE cMessage AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 71.2 BY .62
     FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-91
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 123.8 BY 1.62.

DEFINE RECTANGLE RECT-92
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33 BY 21.24.

DEFINE VARIABLE LL_AccDest AS LOGICAL INITIAL no 
     LABEL "Accounting Destinations" 
     VIEW-AS TOGGLE-BOX
     SIZE 27.2 BY .62 NO-UNDO.

DEFINE VARIABLE LL_AgeRates AS LOGICAL INITIAL no 
     LABEL "Age Related Tables" 
     VIEW-AS TOGGLE-BOX
     SIZE 23 BY .62 NO-UNDO.

DEFINE VARIABLE LL_AllRIPaths AS LOGICAL INITIAL no 
     LABEL "All Underwriting Years" 
     VIEW-AS TOGGLE-BOX
     SIZE 24.8 BY .62
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LL_AllStrategies AS LOGICAL INITIAL no 
     LABEL "With All Strategies" 
     VIEW-AS TOGGLE-BOX
     SIZE 21.4 BY .62
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LL_Branches AS LOGICAL INITIAL no 
     LABEL "Insurance Branches" 
     VIEW-AS TOGGLE-BOX
     SIZE 23.2 BY .62 NO-UNDO.

DEFINE VARIABLE LL_Classes AS LOGICAL INITIAL no 
     LABEL "Classes of Business" 
     VIEW-AS TOGGLE-BOX
     SIZE 23 BY .62 NO-UNDO.

DEFINE VARIABLE LL_Covers AS LOGICAL INITIAL no 
     LABEL "Insurance Covers" 
     VIEW-AS TOGGLE-BOX
     SIZE 21 BY .62 NO-UNDO.

DEFINE VARIABLE LL_Entities AS LOGICAL INITIAL no 
     LABEL "System Entities" 
     VIEW-AS TOGGLE-BOX
     SIZE 18.2 BY .62 NO-UNDO.

DEFINE VARIABLE LL_EntitiesDetails AS LOGICAL INITIAL no 
     LABEL "with Details" 
     VIEW-AS TOGGLE-BOX
     SIZE 14.8 BY .62
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LL_Journals AS LOGICAL INITIAL no 
     LABEL "Subscription Journals" 
     VIEW-AS TOGGLE-BOX
     SIZE 24.2 BY .62 NO-UNDO.

DEFINE VARIABLE LL_License AS LOGICAL INITIAL yes 
     LABEL "License Information" 
     VIEW-AS TOGGLE-BOX
     SIZE 30.4 BY .62 NO-UNDO.

DEFINE VARIABLE LL_Products AS LOGICAL INITIAL no 
     LABEL "Insurance Products" 
     VIEW-AS TOGGLE-BOX
     SIZE 22.6 BY .62 NO-UNDO.

DEFINE VARIABLE LL_Pyramid AS LOGICAL INITIAL no 
     LABEL "Commissions Pyramid" 
     VIEW-AS TOGGLE-BOX
     SIZE 25.2 BY .62 NO-UNDO.

DEFINE VARIABLE LL_RIPaths AS LOGICAL INITIAL no 
     LABEL "Reinsurance Paths" 
     VIEW-AS TOGGLE-BOX
     SIZE 22.2 BY .62 NO-UNDO.

DEFINE VARIABLE LL_Security AS LOGICAL INITIAL no 
     LABEL "Security Information" 
     VIEW-AS TOGGLE-BOX
     SIZE 23 BY .62 NO-UNDO.

DEFINE VARIABLE LL_SysParam AS LOGICAL INITIAL no 
     LABEL "System Parameters" 
     VIEW-AS TOGGLE-BOX
     SIZE 22.2 BY .62 NO-UNDO.

DEFINE VARIABLE LL_SystemTables AS LOGICAL INITIAL no 
     LABEL "System Codes" 
     VIEW-AS TOGGLE-BOX
     SIZE 18.2 BY .62 NO-UNDO.

DEFINE VARIABLE LL_TablesDetails AS LOGICAL INITIAL no 
     LABEL "with Details" 
     VIEW-AS TOGGLE-BOX
     SIZE 14.8 BY .62
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LL_UWReq AS LOGICAL INITIAL no 
     LABEL "Documents Requirements" 
     VIEW-AS TOGGLE-BOX
     SIZE 28.6 BY .62 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Bn_LoadDNA AT ROW 1.24 COL 2
     Bn_Print AT ROW 1.43 COL 144.6
     Bn_Close AT ROW 1.43 COL 150.4
     LL_License AT ROW 3.29 COL 3.4
     LL_SysParam AT ROW 4.1 COL 3.4
     LL_Security AT ROW 4.91 COL 3.4
     LL_Entities AT ROW 5.67 COL 3.4
     LL_EntitiesDetails AT ROW 6.43 COL 7.2
     LL_SystemTables AT ROW 7.19 COL 3.4
     LL_TablesDetails AT ROW 7.95 COL 7.2
     LL_Branches AT ROW 8.86 COL 3.4
     LL_Journals AT ROW 9.67 COL 3.4
     LL_AccDest AT ROW 10.52 COL 3.4
     LL_Covers AT ROW 11.38 COL 3.4
     LL_Classes AT ROW 12.19 COL 3.4
     LL_Pyramid AT ROW 12.95 COL 3.4
     LL_UWReq AT ROW 13.76 COL 3.4
     LL_AgeRates AT ROW 14.52 COL 3.4
     LL_RIPaths AT ROW 15.33 COL 3.4
     LL_AllRIPaths AT ROW 16.19 COL 7.2
     LL_Products AT ROW 16.95 COL 3.4
     LL_AllStrategies AT ROW 17.81 COL 7.2
     cMessage AT ROW 23.38 COL 36 NO-LABEL
     cCopyright AT ROW 23.38 COL 112.2 COLON-ALIGNED NO-LABEL
     " Load" VIEW-AS TEXT
          SIZE 6.6 BY .62 AT ROW 2.48 COL 3
          FONT 4
     "The Insurance Book of Business" VIEW-AS TEXT
          SIZE 43.6 BY .86 AT ROW 1.52 COL 36.4
          FONT 23
     RECT-92 AT ROW 2.76 COL 2
     RECT-91 AT ROW 1.24 COL 34.6
     SPACE(0.99) SKIP(21.32)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "IMS DNA Structure - The Insurance Book of Business".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-BANKAC B "?" ? ims BANKAC
      TABLE: B-CODES B "?" ? ims CODES
      TABLE: B-COVERAGE B "?" ? ims COVERAGE
      TABLE: B-LOCATION B "?" ? ims LOCATION
      TABLE: B-UNITS B "?" ? ims UNITS
      TABLE: C-CODES B "?" ? ims CODES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cCopyright IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cMessage IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_AccDest IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_AgeRates IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_AllRIPaths IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_AllStrategies IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Branches IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Classes IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Covers IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Entities IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_EntitiesDetails IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Journals IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_License IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Products IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Pyramid IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_RIPaths IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Security IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_SysParam IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_SystemTables IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_TablesDetails IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_UWReq IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-91 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-92 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 



/* **********************  Create OCX Containers  ********************** */

&ANALYZE-SUSPEND _CREATE-DYNAMIC

&IF "{&OPSYS}" = "WIN32":U AND "{&WINDOW-SYSTEM}" NE "TTY":U &THEN

CREATE CONTROL-FRAME CtrlFrame ASSIGN
       FRAME        = FRAME MAIN-FRAME:HANDLE
       ROW          = 3.05
       COLUMN       = 36
       HEIGHT       = 20.1
       WIDTH        = 122.2
       HIDDEN       = no
       SENSITIVE    = yes.
      CtrlFrame:NAME = "CtrlFrame":U .
/* CtrlFrame OCXINFO:CREATE-CONTROL from: {6C00BE45-F188-11D2-8CE6-00A0D21A0A6B} type: TreeView4GL */
      CtrlFrame:MOVE-AFTER(Bn_Close:HANDLE IN FRAME MAIN-FRAME).

&ENDIF

&ANALYZE-RESUME /* End of _CREATE-DYNAMIC */


/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* IMS DNA Structure - The Insurance Book of Business */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* IMS DNA Structure - The Insurance Book of Business */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_LoadDNA
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_LoadDNA MAIN-FRAME
ON CHOOSE OF Bn_LoadDNA IN FRAME MAIN-FRAME /* Load DNA Structure... */
DO:
   RUN Validate.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   Bn_Print:SENSITIVE = no.
   SESSION:SET-WAIT-STATE ("GENERAL").
   chCtrlFrame:TreeView4GL:Enabled = False.
   RUN SetFrame.
   chCtrlFrame:TreeView4GL:Enabled = true.
   chCtrlFrame:TreeView4GL:TreeRefresh = true.
   cMessage:VISIBLE = no.
   APPLY "ENTRY" TO CtrlFrame.   
   chCtrlFrame:TreeView4GL:GoToNode( 0 ).
   LC_Work = chCtrlFrame:TreeView4GL:GetSelectedNode().
   hNode = INTEGER(ENTRY(2,LC_Work,chr(1))).
   chCtrlFrame:TreeView4GL:Expanded(hNode) = True.
   SESSION:SET-WAIT-STATE ("").
   Bn_Print:SENSITIVE = GL_Develop.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN PrintStructure.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CtrlFrame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CtrlFrame MAIN-FRAME
PROCEDURE CtrlFrame.TreeView4GL.OnChange .
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  Required for OCX.
    NodeInfo
  Notes:       
------------------------------------------------------------------------------*/
DEFINE INPUT PARAMETER p-NodeInfo AS CHARACTER NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cSavedNodeInfo = p-NodeInfo
          hSelected = INTEGER(ENTRY(1,p-NodeInfo,chr(1)))
          hNode = INTEGER(ENTRY(2,p-NodeInfo,chr(1)))
          LC_Work = ENTRY(3, p-NodeInfo, chr(1))
          iSelectedLevel = INTEGER(ENTRY(1, LC_Work, "~t"))
          cSelectedLabel = ENTRY(2, LC_Work, "~t")
          lSelectedhasChildren = (chCtrlFrame:TreeView4GL:FirstChild(hNode) > 0).
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CtrlFrame MAIN-FRAME
PROCEDURE CtrlFrame.TreeView4GL.OnKeyPress .
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  Required for OCX.
    Key
  Notes:       
------------------------------------------------------------------------------*/
DEFINE INPUT-OUTPUT PARAMETER p-Key AS INTEGER NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF p-Key = 13 THEN DO:
      chCtrlFrame:TreeView4GL:Expanded(hNode) = 
         NOT chCtrlFrame:TreeView4GL:Expanded(hNode).
      RETURN.
   END.
   ELSE DO:
      RETURN NO-APPLY.
   END.
END.
RETURN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Entities
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Entities MAIN-FRAME
ON VALUE-CHANGED OF LL_Entities IN FRAME MAIN-FRAME /* System Entities */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN
      LL_EntitiesDetails:SENSITIVE = yes.
   ELSE
      ASSIGN LL_EntitiesDetails = no
             LL_EntitiesDetails:SCREEN-VALUE = "no"
             LL_EntitiesDetails:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Products
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Products MAIN-FRAME
ON VALUE-CHANGED OF LL_Products IN FRAME MAIN-FRAME /* Insurance Products */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN
      LL_AllStrategies:SENSITIVE = yes.
   ELSE
      ASSIGN LL_AllStrategies = no
             LL_AllStrategies:SCREEN-VALUE = "no"
             LL_AllStrategies:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_RIPaths
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_RIPaths MAIN-FRAME
ON VALUE-CHANGED OF LL_RIPaths IN FRAME MAIN-FRAME /* Reinsurance Paths */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN
      LL_AllRIPaths:SENSITIVE = yes.
   ELSE
      ASSIGN LL_AllRIPaths = no
             LL_AllRIPaths:SCREEN-VALUE = "no"
             LL_AllRIPaths:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_SystemTables
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SystemTables MAIN-FRAME
ON VALUE-CHANGED OF LL_SystemTables IN FRAME MAIN-FRAME /* System Codes */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN
      LL_TablesDetails:SENSITIVE = yes.
   ELSE
      ASSIGN LL_TablesDetails= no
             LL_TablesDetails:SCREEN-VALUE = "no"
             LL_TablesDetails:SENSITIVE = no.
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
   RUN SetTables.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   ASSIGN cCopyright = chr(169) + " 1998, Data Quest sal. All Rights Reserved."
          cSystemTables = "_CANCEL-REASONS,_TECH-SHEET,_PRINTING,_MOTOR_TYPE,_MOTOR-USAGE,_MOTOR-PSGR-OPT,_MOTOR-OCCUP," +
                          "_MED-SYSTEMS,_MED-IDATA,_MED-ODATA,_MED-EXCLUSIONS,_MED-CLAIM,_MED-BURNCOST-AGES," +
                          "_FIR-RATING,_FIR-PACKING,_FIR-LIGHTING,_FIR-GNR-FUEL-LOC,_FIR-BLD-STRUCTURE," +
                          "_CRG-VALUATION,_CRG-PACKING,_CRG-OC-TYPE,_CRG-MEANS,_CRG-LPORTS,_CRG-DEDUCTIBLE"
          cHiddenTables = "_POL-STATUS,_PRODUCT-EXTENDED,_PROD-ALLOW-EXTERNAL,_NT-ENDORSEMENTS,_LIFE-PRODUCTS,_QX-TABLES,_SUB-STATUS,_SUB-TYPES," +
                          "_RI-PATH-STATUS,_ACCUM,_RI-CESSION-TYPE,_RI-CESSION-SIGN,_RI-REPORTS,_RI-CESSION-STATUS," +
                          "_SPECIAL-FACULT,_FACULT-CESS-STATUS,_FACOB-STATUS," +
                          "_OLD-SYSTEM-PRODUCT,_MEDINDEX," +
                          "_SEMAPHORES,_EOM-PROCEDURE,_EOM-SEMAPHORES,_DEFAULTS,_COLLECTORS," +
                          "_ID-CARDS,_GRP-STATUS,_GRP-RECTYPE,_GRP-BENEFIT,_CLAIMS,_CAL-ACTIONS".
   RUN enable_UI.
   chCtrlFrame:TreeView4GL:ReplaceImage(4, "icons\Male.ico").
   chCtrlFrame:TreeView4GL:ReplaceImage(6, "icons\Gender.ico").
   chCtrlFrame:TreeView4GL:ReplaceImage(7, "icons\Apptl.ico").
   chCtrlFrame:TreeView4GL:ReplaceImage(8, "icons\Run.ico").
   chCtrlFrame:TreeView4GL:ReplaceImage(9, "icons\Female.ico").
   WAIT-FOR CHOOSE OF Bn_Close.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE control_load MAIN-FRAME _CONTROL-LOAD
PROCEDURE control_load :
/*------------------------------------------------------------------------------
  Purpose:     Load the OCXs    
  Parameters:  <none>
  Notes:       Here we load, initialize and make visible the 
               OCXs in the interface.                        
------------------------------------------------------------------------------*/

&IF "{&OPSYS}" = "WIN32":U AND "{&WINDOW-SYSTEM}" NE "TTY":U &THEN
DEFINE VARIABLE UIB_S    AS LOGICAL    NO-UNDO.
DEFINE VARIABLE OCXFile  AS CHARACTER  NO-UNDO.

OCXFile = SEARCH( "IMSDNA.wrx":U ).
IF OCXFile = ? THEN
  OCXFile = SEARCH(SUBSTRING(THIS-PROCEDURE:FILE-NAME, 1,
                     R-INDEX(THIS-PROCEDURE:FILE-NAME, ".":U), "CHARACTER":U) + "wrx":U).

IF OCXFile <> ? THEN
DO:
  ASSIGN
    chCtrlFrame = CtrlFrame:COM-HANDLE
    UIB_S = chCtrlFrame:LoadControls( OCXFile, "CtrlFrame":U)
  .
  RUN initialize-controls IN THIS-PROCEDURE NO-ERROR.
END.
ELSE MESSAGE "IMSDNA.wrx":U SKIP(1)
             "The binary control file could not be found. The controls cannot be loaded."
             VIEW-AS ALERT-BOX TITLE "Controls Not Loaded".

&ENDIF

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
  RUN control_load.
  DISPLAY LL_License LL_SysParam LL_Security LL_Entities LL_EntitiesDetails 
          LL_SystemTables LL_TablesDetails LL_Branches LL_Journals LL_AccDest 
          LL_Covers LL_Classes LL_Pyramid LL_UWReq LL_AgeRates LL_RIPaths 
          LL_AllRIPaths LL_Products LL_AllStrategies cMessage cCopyright 
      WITH FRAME MAIN-FRAME.
  ENABLE Bn_LoadDNA Bn_Close LL_License LL_SysParam LL_Security LL_Entities 
         LL_SystemTables LL_Branches LL_Journals LL_AccDest LL_Covers 
         LL_Classes LL_Pyramid LL_UWReq LL_AgeRates LL_RIPaths LL_Products 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadParents MAIN-FRAME 
PROCEDURE LoadParents :
/*------------------------------------------------------------------------------
  Purpose:
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER hSelNode AS INT NO-UNDO.
DEF INPUT PARAMETER iSelLevel AS INT NO-UNDO.

DEF VAR iCurLevel AS INT NO-UNDO.
DEF VAR cNodeInfo AS CHAR NO-UNDO.
DEF VAR hParent AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF iSelLevel = 1 THEN RETURN "".
   hParent = hSelNode.
   REPEAT:
      cNodeInfo = chCtrlFrame:TreeView4GL:GetParent(hParent).
      ASSIGN LC_Work = ENTRY(3,cNodeInfo,chr(1))
             iCurLevel = INTEGER(ENTRY(1,LC_Work,"~t"))
             cParents[iCurLevel] = ENTRY(2,LC_Work,"~t").
      IF iCurLevel = 1 THEN DO:
         cParents[iCurLevel] = "[+] " + CAPS(cParents[iCurLevel]).
         LEAVE.
      END.
      cParents[iCurLevel] = (IF iCurLevel > 2 THEN FILL(" ",(iCurLevel - 2) * 2 ) ELSE "") +
                            FILL(" ", (iCurLevel)* 2) + "|__" + /* FILL("_", iCurLevel) +
                            FILL(" ", iCurLevel) + "[+] " + */
                            " " + cParents[iCurLevel].
      hParent = INTEGER(ENTRY(2,cNodeInfo,chr(1))).
   END.
   /* RUN ViewParents. */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintStructure MAIN-FRAME 
PROCEDURE PrintStructure :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iNodeNo AS INT  NO-UNDO.
DEF VAR iLevel  AS INT  NO-UNDO.
DEF VAR iHandle AS INT  NO-UNDO.
DEF VAR hasChildren AS LOG NO-UNDO.
DEF VAR cMargin AS CHAR NO-UNDO.
DEF VAR cHeader AS CHAR NO-UNDO.
DEF VAR iLine  AS INT  NO-UNDO.
DEF VAR iPrvLevel  AS INT INIT 1 NO-UNDO.
DEF VAR kk AS INT NO-UNDO.
DEF VAR OneNodeOnly AS LOG NO-UNDO.
DEF VAR iFromNodeNo AS INT NO-UNDO.
DEF VAR hNextSibling AS INT NO-UNDO.
DEF VAR hLastChild AS INT NO-UNDO.
DEF VAR iPageLength AS INT NO-UNDO.
DEF VAR lFirstTime AS LOG NO-UNDO.

FORM HEADER
        CAPS(GC_CoName) AT 5 FORMAT "X(70)"
          "Date:" TO 129
          TODAY   TO 140   FORMAT "99/99/9999"     SKIP
          "IMS - INSURANCE MANAGEMENT SYSTEM DNA STRUCTURE" AT 60
          "-----------------------------------------------" AT 60
          "Page:" TO 129
          iPage TO 140 FORMAT ">>>,>>9" 
          cCopyright FORMAT "X(80)" AT 62 SKIP(1)
     WITH FRAME REP-Header PAGE-TOP WIDTH 240
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cTopLevel = ""   cParents = ""   lFirstTime = yes.
   IF lSelectedhasChildren AND
      hSelected > 0 THEN DO:
      OneNodeOnly = ?.
      MESSAGE "Print" cSelectedLabel "Node Only?" SKIP(1)
              "Note: Answering NO to this Question" SKIP
              "         will Print the WHOLE STRUCTURE!" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
        TITLE "Select What to Print..."
       UPDATE OneNodeOnly.
      IF OneNodeOnly = ? THEN RETURN "ERROR".
      IF OneNodeOnly THEN DO:
         ASSIGN iFromNodeNo = hSelected
                hNextSibling = chCtrlFrame:TreeView4GL:NextSibling(hNode)
                hLastChild = 0.
         IF hNextSibling = 0 THEN DO:
            hLastChild = chCtrlFrame:TreeView4GL:LastChild(hNode).
            REPEAT:
              IF chCtrlFrame:TreeView4GL:FirstChild(hLastChild) > 0 THEN 
                 hLastChild = chCtrlFrame:TreeView4GL:LastChild(hLastChild).
              IF chCtrlFrame:TreeView4GL:FirstChild(hLastChild) = 0 THEN LEAVE.
            END.
         END.
         RUN LoadParents (hNode, iSelectedLevel).
         cHeader = cParents[1].
      END.
   END.
   ELSE DO:
      LL_Work = no.
      MESSAGE "Since the Seclected Node have No Children," SKIP
              "then the WHOLE Structure will be Printed." SKIP(1)
              "        Sure you want to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN "ERROR".
      ASSIGN OneNodeOnly = no
             lFirstTime= no.
   END.
   SESSION:SET-WAIT-STATE("GENERAL").
   ASSIGN cFileName = GC_Dir + "IMSDNA.prn"
          LI_Work = chCtrlFrame:TreeView4GL:ChildrenNumber(0)
          iLine = 0
          iPage = 0       iPageLength = 60
          cMessage = "".
   OUTPUT STREAM R-STREAM TO VALUE(cFileName) PAGED PAGE-SIZE 80.
   VIEW STREAM R-STREAM FRAME REP-Header.
   VIEW cMessage IN FRAME MAIN-FRAME.
   DO i = 2 TO LI_Work:
      ASSIGN LC_Work = chCtrlFrame:TreeView4GL:GetNode(i - 1)
             iNodeNo = INTEGER(ENTRY(1, LC_Work, chr(1)))
             iHandle = INTEGER(ENTRY(2, LC_Work, chr(1)))
             LC_Work = ENTRY(3, LC_Work, chr(1))
             iLevel = INTEGER(ENTRY(1, LC_Work, "~t"))
             cEntry = ENTRY(2, LC_Work, "~t")
             hasChildren = (chCtrlFrame:TreeView4GL:FirstChild(iHandle) > 0).
      
      IF OneNodeOnly THEN DO:
         IF cMessage:SCREEN-VALUE <> "Scanning Tree..." 
            THEN cMessage:SCREEN-VALUE = "Scanning Tree...".
         IF iNodeNo < iFromNodeNo THEN NEXT.
         IF hNextSibling > 0 AND
            iHandle = hNextSibling THEN LEAVE.
      END.
      IF iLevel < 2 THEN DO:
         IF NOT hasChildren THEN NEXT.
         cHeader = cEntry.
         cMessage = "Printing Page: " + TRIM(STRING(iPage,">>>,>>9")) + " - " + cHeader. 
         DISPLAY cMessage WITH FRAME MAIN-FRAME.
         ASSIGN iPage = iPage + 1
                iLine = 0.
         PAGE STREAM R-STREAM.
      END.

      IF iLevel > 1 THEN DO:
         ASSIGN cMargin = (IF iLevel > 2 THEN FILL(" ",(iLevel - 2) * 2 ) ELSE "") +
                          FILL(" ", (iLevel) * 2) + "|__" /* + FILL("_", iLevel) + 
                          (IF hasChildren 
                              THEN (FILL(" ",iLevel) + "[+] ") 
                              ELSE (FILL(".",iLevel) + "    ")) */
                cEntry = cMargin + " " + cEntry.
      END.
      ELSE DO:
         ASSIGN cEntry = "[+] " + CAPS(cEntry)
                cTopLevel = cEntry.
      END.
      IF iLevel > 0 AND
         hasChildren THEN
         cParents[iLevel] = cEntry.

      IF iLine > iPageLength OR
         (OneNodeOnly AND lFirstTime) THEN DO:
         IF NOT lFirstTime THEN DO:
            PAGE STREAM R-STREAM.
            iPage = iPage + 1.
         END.
         ASSIGN iLine = 0
                cMessage = "Printing Page: " + TRIM(STRING(iPage,">>>,>>9")) + " - " + cHeader.
         DISPLAY cMessage WITH FRAME MAIN-FRAME.
         /* RUN ViewParents. */
         /*
         IF cTopLevel <> "" THEN DO:
            DISPLAY STREAM R-STREAM
                    cTopLevel AT 5 FORMAT "X(200)" 
               WITH FRAME HDR-FRAME NO-BOX NO-LABELS STREAM-IO WIDTH 240.
            DOWN STREAM R-STREAM WITH FRAME HDR-FRAME.
            iLine = iLine + 1.
         END.
         */
         IF iLevel > 1 THEN DO:
            DO kk = 1 TO (iLevel - 1):
               IF cParents[kk] = "" THEN NEXT.
               DISPLAY STREAM R-STREAM
                       cParents[kk] AT 5 FORMAT "X(200)"
                  WITH FRAME HDR-FRAME NO-BOX NO-LABELS STREAM-IO WIDTH 240.
               DOWN STREAM R-STREAM WITH FRAME HDR-FRAME.
               iLine = iLine + 1.
            END.
         END.
         lFirstTime= no.
      END.
      ELSE DO:
         IF iLevel < iPrvLevel THEN DO:
            DISPLAY STREAM R-STREAM
                    "" @ cEntry
               WITH FRAME DET-FRAME NO-BOX NO-LABELS STREAM-IO WIDTH 240.
            DOWN STREAM R-STREAM WITH FRAME DET-FRAME.
            iLine = iLine + 1.
         END.
      END.
      DISPLAY STREAM R-STREAM
              cEntry AT 5 FORMAT "X(200)"
         WITH FRAME DET-FRAME NO-BOX NO-LABELS STREAM-IO WIDTH 240.
      DOWN STREAM R-STREAM WITH FRAME DET-FRAME.
      ASSIGN iLine = iLine + 1.
      iPrvLevel = iLevel.
      IF OneNodeOnly THEN DO:
         IF hLastChild > 0 AND
            iHandle = hLastChild THEN LEAVE.
      END.
      
   END.
   OUTPUT STREAM R-STREAM CLOSE.
   SESSION:SET-WAIT-STATE("").
   HIDE cMessage IN FRAME MAIN-FRAME.
   RUN util\ViewFilD.w (cFileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetAccDest MAIN-FRAME 
PROCEDURE SetAccDest :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN SetLoading ("Accounting Destinations").
   FOR EACH ACCDEST NO-LOCK,
       EACH PRODUCT OF ACCDEST NO-LOCK
       BREAK BY ACCDEST.Acc_Dest
             BY PRODUCT.Product:
       IF FIRST-OF(ACCDEST.Acc_Dest) THEN DO:
          ASSIGN A = "2" + cTab + 
                 ACCDEST.Dest_Name + " (" + ACCDEST.Acc_Dest + ")" +
                 cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
       END.
       ASSIGN A = "3" + cTab + 
              PRODUCT.Prod_Desc + " (" + PRODUCT.Product + ")" +
              cTab + "0~t0~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetActivities MAIN-FRAME 
PROCEDURE SetActivities :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN SetLoading("Activities").
   FOR EACH CODES WHERE CODES.Tbl_Name = "Activity" NO-LOCK
       BREAK BY SUBSTR(CODES.Code,1,2)
             BY SUBSTR(CODES.Code,3,1):
       IF FIRST-OF(SUBSTR(CODES.Code,1,2)) THEN DO:
          A = "5" + cTab + CODES.Eng_Full + " (" + CODES.Code + ")" +
               cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
       END.
       IF FIRST-OF(SUBSTR(CODES.Code,3,1)) THEN DO:
          A = "6" + cTab + CODES.Eng_Full + " (" + CODES.Code + ")" +
               cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          NEXT. 
       END.
       A = "7" + cTab + CODES.Eng_Full + " (" + CODES.Code + ")" +
            cTab + "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetAgencies MAIN-FRAME 
PROCEDURE SetAgencies :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR kk AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   RUN SetLoading ("Agencies").
   ASSIGN A = "2" + cTab + 
          "Agencies..."  +
          cTab + "29~t29~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
      FOR EACH AGENCY NO-LOCK:
          ASSIGN A = "3" + cTab + 
                 AGENCY.AgencyName + " (" + TRIM(STRING(AGENCY.AgencyNo,">999")) + ")" +
                 cTab + 
                 (IF AGENCY.AgencyStatus = "0"
                     THEN "22~t22~t~t" 
                     ELSE "23~t23~t~t") + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
            ASSIGN A = "4" + cTab + 
                   "Type: " + ENTRY(INTEGER(AGENCY.AgencyType) + 1, "Physical,Virtual") +
                   cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
            ASSIGN A = "4" + cTab + 
                   "Status: " + ENTRY(INTEGER(AGENCY.AgencyStatus) + 1,"Active,Stopped") + 
                   cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
            ASSIGN A = "4" + cTab + 
                   "Access: " + ENTRY(INTEGER(AGENCY.AgencyAccess) + 1, "LAN,RTS,Own Database") +
                   cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
            ASSIGN A = "4" + cTab + 
                   "Workstations..." +
                   cTab + "14~t14~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
              FOR EACH STATIONS WHERE STATIONS.AgencyNo = AGENCY.AgencyNo NO-LOCK
                    BY STATIONS.Stno:
                  ASSIGN A = "5" + cTab + 
                         "Station: " + STATIONS.Stno + 
                           (IF STATIONS.CashStation
                               THEN (" - [X] CASH: " + STATIONS.CashName)
                               ELSE "") +
                           (IF STATIONS.Stopped THEN " (STOPPED)" ELSE "") +
                         cTab + "27~t27~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
                  IF STATIONS.CashStation THEN DO:
                     ASSIGN A = "6" + cTab + 
                                "Accepts Cash? " + STRING(STATIONS.AcceptCash,"Yes/No") +
                                cTab + "13~t13~t~t" + "|||".
                     chCtrlFrame:TreeView4GL:addnodes( A ).
                     ASSIGN A = "6" + cTab + 
                                "Pays in Cash? " + STRING(STATIONS.PayCash,"Yes/No") +
                                cTab + "13~t13~t~t" + "|||".
                     chCtrlFrame:TreeView4GL:addnodes( A ).
                     IF STATIONS.AcceptCash OR
                        STATIONS.PayCash THEN DO:
                        ASSIGN A = "6" + cTab + 
                                   "Cash G/Ledger: " + STRING(STATIONS.CashGL_No,"99.999.CY.9") +
                                   cTab + "13~t13~t~t" + "|||".
                        chCtrlFrame:TreeView4GL:addnodes( A ).
                     END.
                     ASSIGN A = "6" + cTab + 
                                "Issues Checks? " + STRING(STATIONS.CheckPayment,"Yes/No") +
                                cTab + "13~t13~t~t" + "|||".
                     chCtrlFrame:TreeView4GL:addnodes( A ).
                     IF STATIONS.CheckPayment THEN DO:
                        ASSIGN A = "6" + cTab + 
                                   "Checks G/Ledger: " + STRING(STATIONS.ChecksGL_No,"99.999.CY.9") +
                                   cTab + "13~t13~t~t" + "|||".
                        chCtrlFrame:TreeView4GL:addnodes( A ).
                     END.
                     ASSIGN A = "6" + cTab + 
                                "Settles in Current A/c? " + STRING(STATIONS.AccountSettle,"Yes/No") +
                                cTab + "13~t13~t~t" + "|||".
                     chCtrlFrame:TreeView4GL:addnodes( A ).
                     ASSIGN LI_Work = NUM-ENTRIES(STATIONS.CashCurList)
                            LC_Work = (IF STATIONS.CashCurList = "*" THEN "All" ELSE "None").
                     IF LI_Work > 1 THEN DO:
                        ASSIGN A = "6" + cTab + 
                               "Currencies: " + 
                               cTab + "2~t2~t~t" + "|||".
                        chCtrlFrame:TreeView4GL:addnodes( A ).
                        DO kk = 1 TO LI_Work:
                           cEntry = ENTRY(kk,STATIONS.CashCurList).
                           FIND CURRENCY WHERE CURRENCY.Cur_Code = cEntry NO-LOCK NO-ERROR.
                           IF NOT AVAILABLE CURRENCY THEN NEXT.
                           ASSIGN A = "7" + cTab + 
                                  CURRENCY.Cur_Desc + " (" + cEntry + ")" +
                                  cTab + "13~t13~t~t" + "|||".
                           chCtrlFrame:TreeView4GL:addnodes( A ).
                        END.
                     END.
                     ELSE DO:
                        ASSIGN A = "6" + cTab + 
                               "Currencies: " + LC_Work +
                               cTab + "13~t13~t~t" + "|||".
                        chCtrlFrame:TreeView4GL:addnodes( A ).
                     END.

                     ASSIGN LI_Work = NUM-ENTRIES(STATIONS.CashUsers)
                            LC_Work = (IF STATIONS.CashUsers= "*" THEN "All" ELSE "None").
                     IF LI_Work > 1 THEN DO:
                        ASSIGN A = "6" + cTab + 
                               "Cashiers: " + 
                               cTab + "2~t2~t~t" + "|||".
                        chCtrlFrame:TreeView4GL:addnodes( A ).
                        DO kk = 1 TO LI_Work:
                           cEntry = ENTRY(kk,STATIONS.CashUsers).
                           FIND USERS WHERE USERS.User_ID = cEntry NO-LOCK NO-ERROR.
                           IF NOT AVAILABLE USERS THEN NEXT.
                           ASSIGN A = "7" + cTab + 
                                  USERS.User_Name + " (" + cEntry + ")" +
                                  cTab + "6~t6~t~t" + "|||".
                           chCtrlFrame:TreeView4GL:addnodes( A ).
                        END.
                     END.
                     ELSE DO:
                        ASSIGN A = "6" + cTab + 
                               "Cashiers: " + LC_Work +
                               cTab + "13~t13~t~t" + "|||".
                        chCtrlFrame:TreeView4GL:addnodes( A ).
                     END.
                  END.
              END.
            ASSIGN A = "4" + cTab + 
                   "Manages... " + 
                   cTab + "14~t14~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).

            IF AGENCY.ProductsList = "" THEN DO:
               ASSIGN A = "5" + cTab + 
                      "No Insurance Products" +
                      cTab + "13~t13~t~t" + "|||".
               chCtrlFrame:TreeView4GL:addnodes( A ).
            END.
            ELSE DO:
               IF AGENCY.ProductsList = "*" THEN DO:
                  ASSIGN A = "5" + cTab + 
                         "All Insurance Products" +
                         cTab + "13~t13~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
               END.
               ELSE DO:
                  ASSIGN A = "5" + cTab + 
                         "Insurance Products..." +
                         cTab + "0~t1~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
                  LI_Work = NUM-ENTRIES(AGENCY.ProductsList).
                  DO kk = 1 TO LI_Work:
                     cEntry = ENTRY(kk, AGENCY.ProductsList).
                     FIND PRODUCT WHERE PRODUCT.Product = cEntry NO-LOCK NO-ERROR.
                     IF AVAILABLE PRODUCT THEN DO:
                        ASSIGN A = "6" + cTab + 
                               PRODUCT.Prod_Desc + " (" + cEntry + ")" +
                               cTab + "13~t13~t~t" + "|||".
                        chCtrlFrame:TreeView4GL:addnodes( A ).
                     END.
                  END.
               END.
            END.
            IF AGENCY.ClaimsList = "" THEN DO:
               ASSIGN A = "5" + cTab + 
                      "No Claims" +
                      cTab + "13~t13~t~t" + "|||".
               chCtrlFrame:TreeView4GL:addnodes( A ).
            END.
            ELSE DO:
               IF AGENCY.ClaimsList = "*" THEN DO:
                  ASSIGN A = "5" + cTab + 
                         "Claims of All Insurance Products" +
                         cTab + "13~t13~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
               END.
               ELSE DO:
                  ASSIGN A = "5" + cTab + 
                         "Claims of Following Insurance Products..." +
                         cTab + "0~t1~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
                  LI_Work = NUM-ENTRIES(AGENCY.ClaimsList ).
                  DO kk = 1 TO LI_Work:
                     cEntry = ENTRY(kk, AGENCY.ClaimsList ).
                     FIND PRODUCT WHERE PRODUCT.Product = cEntry NO-LOCK NO-ERROR.
                     IF AVAILABLE PRODUCT THEN DO:
                        ASSIGN A = "6" + cTab + 
                               PRODUCT.Prod_Desc + " (" + cEntry + ")" +
                               cTab + "13~t13~t~t" + "|||".
                        chCtrlFrame:TreeView4GL:addnodes( A ).
                     END.
                  END.
               END.
            END.
      END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetAgents MAIN-FRAME 
PROCEDURE SetAgents :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR CWork AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   RUN SetLoading("Agents/Brokers").
   FOR EACH AGENTS NO-LOCK,
       EACH PERSONS WHERE PERSONS.PIN = AGENTS.PIN NO-LOCK
       BREAK BY AGENTS.Agt_Type:
       IF FIRST-OF(AGENTS.Agt_Type) THEN DO:
          FIND CODES WHERE CODES.Tbl_Name = "Agent Type"
                       AND CODES.Code = AGENTS.Agt_Type NO-LOCK NO-ERROR.
          cWork = (IF AVAILABLE CODES
                      THEN (CODES.Eng_Full + " (" + CODES.Code + ")")
                      ELSE ("*** Agent Type Not Found *** (" + AGENTS.Agt_Type + ")")).
          A = "6" + cTab + cWork + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
       END.
       cWork = {incl\FullName.i}.
       A = "7" + cTab + cWork + " (" + TRIM(STRING(AGENTS.PIN)) + ")" + cTab + "24~t24~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetBranches MAIN-FRAME 
PROCEDURE SetBranches :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN SetLoading ("Branches").
   FOR EACH BRANCH NO-LOCK,
       EACH PRODUCT OF BRANCH NO-LOCK
       BREAK BY BRANCH.Br_Code
             BY PRODUCT.Product:
       IF FIRST-OF(BRANCH.Br_Code) THEN DO:
          ASSIGN A = "2" + cTab + 
                 BRANCH.Eng_Desc + " (" + BRANCH.Br_Code + ")" +
                 cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          FIND JOURNAL WHERE JOURNAL.Sub_Journal = BRANCH.Sub_Journal NO-LOCK NO-ERROR.
          LC_Work = (IF AVAILABLE JOURNAL 
                        THEN JOURNAL.Descr
                        ELSE "*** Not Found! ***").
          ASSIGN A = "3" + cTab + 
                 "Subscription Journal: " + LC_Work + " (" + BRANCH.Sub_Journal + ")" +
                 cTab + "13~t13~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          ASSIGN A = "3" + cTab + 
                 "Insurance Products..."  +
                 cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).

       END.
       ASSIGN A = "4" + cTab + 
              PRODUCT.Prod_Desc + " (" + PRODUCT.Product + ")" +
              cTab + "0~t0~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetCCardSP MAIN-FRAME 
PROCEDURE SetCCardSP :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cWork AS CHAR NO-UNDO.
DEF VAR kk AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   
/*
   RUN SetLoading ("C/Card Service Providers").
   FOR EACH CCARDSP NO-LOCK,
       EACH PERSONS WHERE PERSONS.PIN = CCARDSP.PIN NO-LOCK:
       cWork = {incl\FullName.i}.
       A = "5" + cTab + CCARDSP.CC_ID + " - " + CCARDSP.CC_NAME + cTab + "24~t24~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "6" + cTab + "Full Name: " + cWork + " (" + TRIM(STRING(CCARDSP.PIN)) + ")" + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "6" + cTab + "Status? " + STRING(CCARDSP.CC_Status,"Stopped/Active") + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "6" + cTab + "Card Format: " + CCARDSP.CC_Format + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).

         FIND CURRENCY WHERE CURRENCY.Cur_Code = CCARDSP.Cur_Code NO-LOCK NO-ERROR.
         IF AVAILABLE CURRENCY THEN DO:
            A = "6" + cTab + "Main Currency: " + CURRENCY.Cur_Desc + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
         END.
         A = "6" + cTab + "Company Card? " + STRING(CCARDSP.SNACard,"Yes/No") + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "6" + cTab + "Generated Card No? " + STRING(CCARDSP.GnrCardNo,"Yes/No") + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "6" + cTab + "Needs Bank A/c Details? " + STRING(CCARDSP.BankAccDet,"Yes/No") + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "6" + cTab + "Multi Currency? " + STRING(CCARDSP.MultiCY,"Yes/No") + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
            IF CCARDSP.Cur_List <> "" THEN DO:
               IF CCARDSP.Cur_List = "*" THEN DO:
                  A = "6" + cTab + "Accepts All Currencies" + cTab + "13~t13~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
               END.
               ELSE DO:
                  A = "6" + cTab + "Acceptable Currencies... " + cTab + "2~t2~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
                  DO kk = 1 TO NUM-ENTRIES(CCARDSP.Cur_List):
                     FIND CURRENCY WHERE CURRENCY.Cur_Code = ENTRY(kk,CCARDSP.Cur_List) NO-LOCK NO-ERROR.
                     cWork = (IF AVAILABLE CURRENCY THEN CURRENCY.Cur_Desc ELSE "*** C/Y !Found ***").
                     A = "7" + cTab + cWork + cTab + "13~t13~t~t" + "|||".
                     chCtrlFrame:TreeView4GL:addnodes( A ).
                  END.
               END.
            END.
         A = "6" + cTab + "Generated Transactions by Lot? " + STRING(CCARDSP.TransByLot,"Yes/No") + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "6" + cTab + "Collection Fee/Transaction: " + 
             (IF CCARDSP.CC_Rate = 0 
                 THEN "None"
                 ELSE (TRIM(STRING(CCARDSP.CC_Rate,">>>,>>9.99<")) + " /" + TRIM(STRING(CCARDSP.CC_Per)))) +
             cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         IF CCARDSP.CC_Minimum > 0 THEN DO:
            FIND CURRENCY WHERE CURRENCY.Cur_Code = CCARDSP.MinCurCode NO-LOCK NO-ERROR.
            cWork = (IF AVAILABLE CURRENCY THEN CURRENCY.Cur_Short ELSE "C/Y !Found").
            A = "6" + cTab + "With a Minimum Fee of: " + TRIM(STRING(CCARDSP.CC_Minimum,">>>,>>>,>>9.99<")) + 
                " " + cWork + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
         END.
 
   END.
   */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetChartOfAccounts MAIN-FRAME 
PROCEDURE SetChartOfAccounts :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iNo AS INT NO-UNDO.
DEF VAR iPrv AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   RUN SetLoading("Chart of Accounts Structure").
   iNo = 4.
   FOR EACH CHART NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.Cur_Code = CHART.Cur_Code NO-LOCK:
       IF CHART.GL_Level = 0 THEN NEXT.
       IF iPrv <> CHART.GL_Level THEN DO:
          IF CHART.GL_Level + 3 > iNo THEN 
             iNo = iNo + 1.
          ELSE
             iNo = MINIMUM(CHART.GL_Level + 3,8).
       END.
       iPrv = CHART.GL_Level.
       A = TRIM(STRING(iNo,">>9")) + cTab + 
           STRING(CHART.GL_No,"99.999.99.9") + " - " + CHART.GL_Desc + 
           (IF CURRENCY.Cur_Code = "01"
               THEN ""
               ELSE (" (" + CURRENCY.Cur_Short + ")")) + cTab +
           (IF CHART.GL_3rdParty
               THEN "6~t6~t~t"
               ELSE (IF CHART.GL_Detail
                        THEN "13~t13~t~t"
                        ELSE "2~t2~t~t")) + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetClOfBus MAIN-FRAME 
PROCEDURE SetClOfBus :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cWork AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   RUN SetLoading ("Classes of Business").
   FOR EACH CLOFBUS NO-LOCK:
       ASSIGN A = "2" + cTab + 
              CLOFBUS.Class_Desc + " (" + CLOFBUS.Class_Code + ")" +
              cTab + "2~t2~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
         CASE CLOFBUS.Class_Type:
              WHEN ""  THEN cWork = "Standard".
              WHEN "L" THEN cWork = "Life".
              WHEN "A" THEN cWork = "Accident".
              WHEN "H" THEN cWork = "Health".
         END CASE.
         ASSIGN A = "3" + cTab + "Type: " + cWork + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         IF CLOFBUS.Class_Type = "" THEN DO:
            ASSIGN A = "3" + cTab + "Control Earthquake? " + STRING(CLOFBUS.EQRisks,"Yes/No") + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
         END.
         ASSIGN A = "3" + cTab + 
                "Risk Categories..."  +
                cTab + "0~t1~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         
         FOR EACH COBRISK WHERE COBRISK.Class_Code = CLOFBUS.Class_Code NO-LOCK:
             ASSIGN A = "4" + cTab + 
                    COBRISK.Risk_Name + " (" + STRING(COBRISK.Risk_No, "9999") + ")" +
                    cTab + "32~t32~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
         END.
         
         ASSIGN A = "3" + cTab + 
                "Reinsurance Paths..."  + 
                   (IF NOT LL_AllStrategies
                       THEN "  (Only Current Path is Shown)"
                       ELSE "") +
                cTab + "0~t1~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         LI_Work = 0.
         FOR EACH RIPATH WHERE RIPATH.Class_Code = CLOFBUS.Class_Code NO-LOCK:
             IF RIPATH.ActivePath THEN DO:
                LI_Work = LI_Work + 1.
                IF NOT LL_AllStrategies AND
                   LI_Work = 2 THEN LEAVE.
             END.
             ASSIGN A = "4" + cTab + 
                    RIPATH.Class_Code + "-" + STRING(RIPATH.Path_Seq, "999") + " - " + RIPATH.RIPathName +
                        "  (U/Year: " + STRING(RIPATH.Und_Year,"9999") + ")" +
                    cTab + "0~t1~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
                ASSIGN A = "5" + cTab + 
                       "Type: " + ENTRY(INTEGER(RIPATH.PathType),"Standalone,Header,Child") +
                          (IF RIPATH.PathType = "3"
                              THEN " of: " + RIPATH.LinkClass + "-" + STRING(RIPATH.LinkSeq,"999")
                              ELSE " Path") +
                       cTab + "13~t13~t~t" + "|||".
                chCtrlFrame:TreeView4GL:addnodes( A ).
                ASSIGN A = "5" + cTab + 
                       "Active? " + STRING(RIPATH.ActivePath,"Yes/No") +
                       cTab + "13~t13~t~t" + "|||".
                chCtrlFrame:TreeView4GL:addnodes( A ).
                ASSIGN A = "5" + cTab + 
                       "Effective Date: " + STRING(RIPATH.Path_Date,"99/99/9999") +
                       cTab + "13~t13~t~t" + "|||".
                chCtrlFrame:TreeView4GL:addnodes( A ).
                ASSIGN A = "5" + cTab + 
                       "Underwriting Based? " + STRING(RIPATH.UY_Based,"Yes/No") +
                       cTab + "13~t13~t~t" + "|||".
                chCtrlFrame:TreeView4GL:addnodes( A ).
                ASSIGN A = "5" + cTab + 
                       "Quota-Share? " + STRING(RIPATH.Quota_Share,"Yes/No") +
                       cTab + "13~t13~t~t" + "|||".
                chCtrlFrame:TreeView4GL:addnodes( A ).
         END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetComponents MAIN-FRAME 
PROCEDURE SetComponents :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER cType AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN SetLoading ("Components Type: " + cType + " of: " + PRODUCT.Product).
   FOR EACH PRODSPCL WHERE PRODSPCL.Product = PRODUCT.Product 
                       AND PRODSPCL.RecType = cType NO-LOCK,
       EACH GENCOND WHERE GENCOND.RecType = cType
                      AND GENCOND.GCondRef = PRODSPCL.GCondRef NO-LOCK:
                       
       A = TRIM(STRING(iNode + 3)) + cTab +
           PRODSPCL.GCondRef + " - " + GENCOND.EngName + cTab +
           "24~t24~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
       IF PRODSPCL.IncludeRef = "2" THEN DO:
          A = TRIM(STRING(iNode + 4)) + cTab +
              "Included When Any of the Followings is Covered..." + cTab +
              "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          LI_Work = NUM-ENTRIES(PRODSPCL.CoversList).
          IF LI_Work > 0 THEN DO:
             DO i = 1 TO LI_Work:
                cEntry = ENTRY(i, PRODSPCL.CoversList).
                FIND COVERAGE WHERE COVERAGE.Cover = cEntry NO-LOCK NO-ERROR.
                IF AVAILABLE COVERAGE THEN DO:
                   A = TRIM(STRING(iNode + 5)) + cTab +
                       COVERAGE.Eng_Desc + " (" + cEntry + ")" + cTab +
                       "13~t13~t~t" + "|||".
                   chCtrlFrame:TreeView4GL:addnodes( A ).
                END.
             END.
          END.
       END.
       ELSE DO:
          A = TRIM(STRING(iNode + 4)) + cTab +
              "Included " + 
              ENTRY(INTEGER(PRODSPCL.IncludeRef) + 1,"Manually,Always,Cover Based") + cTab +
              "13~t13~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetComponentsDetails MAIN-FRAME 
PROCEDURE SetComponentsDetails :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR nCovers AS INT NO-UNDO.
DEF VAR kk AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   A = TRIM(STRING(iNode + 1)) + cTab +
       "Components..." + cTab +
       "0~t1~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 2)) + cTab +
            "General Conditions..." + cTab +
            "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   RUN SetGenConditions.
   
   /* Special Conditions */
      LL_Work = CAN-FIND(FIRST PRODSPCL WHERE PRODSPCL.Product = PRODUCT.Product
                                          AND PRODSPCL.RecType = "1" NO-LOCK).
      A = TRIM(STRING(iNode + 2)) + cTab +
          "Special Conditions" + (IF LL_Work THEN "..." ELSE ": None") + cTab +
          "2~t2~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      IF LL_Work THEN
         RUN SetComponents ("1").

   /* Special Clauses */
      LL_Work = CAN-FIND(FIRST PRODSPCL WHERE PRODSPCL.Product = PRODUCT.Product
                                          AND PRODSPCL.RecType = "2" NO-LOCK).
      A = TRIM(STRING(iNode + 2)) + cTab +
          "Special Clauses" + (IF LL_Work THEN "..." ELSE ": None") + cTab +
          "2~t2~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      IF LL_Work THEN
         RUN SetComponents ("2").

   /* Exclusions */
      LL_Work = CAN-FIND(FIRST PRODSPCL WHERE PRODSPCL.Product = PRODUCT.Product
                                          AND PRODSPCL.RecType = "3" NO-LOCK).
      A = TRIM(STRING(iNode + 2)) + cTab +
          "Exclusions" + (IF LL_Work THEN "..." ELSE ": None") + cTab +
           "2~t2~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      IF LL_Work THEN
         RUN SetComponents ("3").

   /* Claim Requirements */
      LL_Work = CAN-FIND(FIRST PRODCLMRQ WHERE PRODCLMRQ.Product = PRODUCT.Product NO-LOCK).
      A = TRIM(STRING(iNode + 2)) + cTab +
          "Claim Requirements" + (IF LL_Work THEN "..." ELSE ": None") + cTab +
          "2~t2~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      IF LL_Work THEN DO:
         FOR EACH PRODCLMRQ WHERE PRODCLMRQ.Product = PRODUCT.Product NO-LOCK,
             EACH CODES WHERE CODES.Tbl_Name = "_CLAIM-REQ"
                          AND CODES.Code = PRODCLMRQ.ClmReqCode NO-LOCK:
             A = TRIM(STRING(iNode + 3)) + cTab +
                 CODES.Eng_Full + " (" + PRODCLMRQ.ClmReqCode + ")" + cTab +
                 "24~t24~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
                A = TRIM(STRING(iNode + 4)) + cTab +
                    "Mandatory: " + STRING(PRODCLMRQ.IsMandatory, "Yes/No") + cTab +
                    "17~t17~t~t" + "|||".
                chCtrlFrame:TreeView4GL:addnodes( A ).
                A = TRIM(STRING(iNode + 4)) + cTab +
                    "Claim Limit: " + (IF PRODCLMRQ.ClaimLimit = 0
                                          THEN "Any Limit"
                                          ELSE TRIM(STRING(PRODCLMRQ.ClaimLimit, ">>>,>>>,>>>,>>9")) + " " + cCurDesc) + cTab +
                    "17~t17~t~t" + "|||".
                chCtrlFrame:TreeView4GL:addnodes( A ).

                IF PRODCLMRQ.IncludeRef = "2" THEN DO:
                   A = TRIM(STRING(iNode + 4)) + cTab +
                       "Required on Any Claim of the Followings..." + cTab +
                       "2~t2~t~t" + "|||".
                   chCtrlFrame:TreeView4GL:addnodes( A ).
                   nCovers = NUM-ENTRIES(PRODCLMRQ.CoversList).
                   IF nCovers > 0 THEN DO:
                      DO kk = 1 TO LI_Work:
                         cEntry = ENTRY(kk, PRODCLMRQ.CoversList).
                         FIND COVERAGE WHERE COVERAGE.Cover = cEntry NO-LOCK NO-ERROR.
                         IF AVAILABLE COVERAGE THEN DO:
                            A = TRIM(STRING(iNode + 5)) + cTab +
                                COVERAGE.Eng_Desc + " (" + cEntry + ")" + cTab +
                                "17~t17~t~t" + "|||".
                            chCtrlFrame:TreeView4GL:addnodes( A ).
                         END.
                      END.
                   END.
                END.
                ELSE DO:
                   A = TRIM(STRING(iNode + 4)) + cTab +
                       "Included " + 
                       ENTRY(INTEGER(PRODCLMRQ.IncludeRef) + 1,"Manually,Always,Cover Based") + cTab +
                       "17~t17~t~t" + "|||".
                   chCtrlFrame:TreeView4GL:addnodes( A ).
                END.
         END.
      END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetComPyramid MAIN-FRAME 
PROCEDURE SetComPyramid :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR kk AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN SetLoading ("Commissions Pyramid").
   FOR EACH PYRAMID NO-LOCK:
       A = "2" + cTab + PYRAMID.Pyr_Name + " (" + PYRAMID.Pyr_ID + ")" + cTab + "2~t2~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "3" + cTab + "Effective: " + STRING(PYRAMID.Effective,"99/99/9999") + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "3" + cTab + "Sales Force Commissions..." + cTab + "2~t2~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         DO kk = 1 TO 4:
            A = "4" + cTab + STRING(PYRAMID.Override_Pct[kk],">>9.99 %") +
                "    " + ENTRY(kk,"Unit Head,Consultant,Salesman,Trainee") +
                (IF PYRAMID.Previous_Pct[kk] = 0 OR
                    PYRAMID.Previous_Pct[kk] = PYRAMID.Override_Pct[kk]
                    THEN ""
                    ELSE "   (Previously: " + STRING(PYRAMID.Previous_Pct[kk],">>9.99 %") + ")") +
                cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
         END.
         A = "3" + cTab + "Non Sales Force Commissions..." + cTab + "2~t2~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         FOR EACH PYRCATEG WHERE PYRCATEG.Pyr_ID = PYRAMID.Pyr_ID NO-LOCK,
             EACH CODES WHERE CODES.Tbl_Name = "Agent Type"
                          AND CODES.Code = PYRCATEG.Agt_Type NO-LOCK:
             A = "4" + cTab + CODES.Eng_Full + " (" + PYRCATEG.Agt_Type + ")    " + 
                  STRING(PYRCATEG.Com_Pct,">>9.99 %") + cTab + "13~t13~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
         END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetControlAccounts MAIN-FRAME 
PROCEDURE SetControlAccounts :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cWork AS CHAR NO-UNDO.
DEF VAR cDesc AS CHAR NO-UNDO.
DEF VAR iWork AS INT NO-UNDO.
DEF VAR cType AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   RUN SetLoading("Control Accounts").
   FOR EACH TABLES WHERE TABLES.Tbl_Name BEGINS "_GL" NO-LOCK:
       IF NOT CAN-FIND(FIRST CODES WHERE CODES.Tbl_Name = TABLES.Tbl_Name NO-LOCK) 
          THEN NEXT.
       A = "4" + cTab + TABLES.Tbl_Desc + cTab + "2~t2~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
       FOR EACH CODES WHERE CODES.Tbl_Name = TABLES.Tbl_Name NO-LOCK:
           A = "5" + cTab + CODES.Eng_Full + cTab + "2~t2~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           CASE CODES.Repl_With:
                WHEN "CY"  THEN cType = "By Foreign Currency".
                WHEN "LC"  THEN cType = "In Local Currency".
                WHEN "PRD" THEN cType = "By Branch in Local Currency".
           END CASE.
           IF CODES.Frn_Short = "TPA" THEN DO:
              A = "6" + cTab + "With Third-Party Accounts" + cTab + "13~t13~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
           END.
           IF CODES.Repl_With <> "PRD" THEN DO:
              FIND FIRST CHART WHERE CHART.GL_No BEGINS CODES.Eng_Short NO-LOCK NO-ERROR.
              cWork = (IF NOT AVAILABLE CHART 
                          THEN (STRING(CODES.Eng_Short,"99.999.99.9") + " - *** Not Found in Chart ***")
                          ELSE (STRING(CHART.GL_No,"99.999.99.9") + " - " + CHART.GL_Desc)).
              A = "6" + cTab + cWork + cTab + "13~t13~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
              A = "6" + cTab + cType + cTab + "13~t13~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
           END.
           ELSE DO:
              A = "6" + cTab + cType + cTab + "13~t13~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
              A = "6" + cTab + "G/Ledger Accounts by Branch..." + cTab + "2~t2~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
              FOR EACH BRANCH NO-LOCK:
                  iWork = LOOKUP(BRANCH.Br_Code, CODES.Frn_Full).
                  IF iWork > 0 THEN DO:
                     cWork = ENTRY(iWork + 1, CODES.Frn_Full).
                     FIND FIRST CHART WHERE CHART.GL_No BEGINS cWork NO-LOCK NO-ERROR.
                     cDesc = (IF NOT AVAILABLE CHART
                                 THEN (STRING(cWork,"99.999") + ".00.x - *** Not Found in Chart ***")
                                 ELSE (STRING(CHART.GL_No,"99.999.99.9") + " - " + CHART.GL_Desc)).                                 
                     A = "7" + cTab + cDesc + " (" + BRANCH.Eng_Desc + ")" + cTab + "13~t13~t~t" + "|||".
                     chCtrlFrame:TreeView4GL:addnodes( A ).
                  END.
              END.
           END.
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetDocReq MAIN-FRAME 
PROCEDURE SetDocReq :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cWork AS CHAR NO-UNDO.
DEF VAR cCode AS CHAR NO-UNDO.
DEF VAR cDesc AS CHAR NO-UNDO.
DEF VAR lAge AS LOG NO-UNDO.
DEF VAR kk AS INT NO-UNDO.
DEF VAR ii AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN SetLoading ("Underwriting Requirements").
   A = "2" + cTab + "Underwriting Requirements Codes..." + cTab + "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   FOR EACH UWREQ NO-LOCK:
       CASE UWREQ.Req_Type:
            WHEN "MQ" THEN cWork = " (Medical Questionnaire)".
            WHEN "MX" THEN cWork = " (Medical Exam)".
            WHEN "FS" THEN cWork = " (Financial Statement)".
            WHEN "VR" THEN cWork = " (Visit Report)".
            WHEN "SR" THEN cWork = " (Survey Report)".
       END.
       A = "3" + cTab + UWREQ.UR_Code + " - " + UWREQ.UR_Desc + cWork + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
   A = "2" + cTab + "Underwriting Grills..." + cTab + "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   FOR EACH CODES WHERE CODES.Tbl_Name = "_UWREQ-GRILLS" NO-LOCK:
       A = "3" + cTab + CODES.Eng_Full + cTab + "2~t2~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
       ASSIGN lAge = no 
              cWork = CODES.Frn_Full.
       IF ENTRY(1,cWork) < "99" THEN DO:
          ASSIGN lAge = yes
                 cDesc = REPLACE(cWork, ",99", "")
                 cDesc = REPLACE(cDesc, ",", " - ").
          A = "4" + cTab + "By Age Brackets: " + cDesc + cTab + "13~t13~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
       END.
         A = "4" + cTab + "Grill Details..." + "" + cTab + "2~t2~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
       FOR EACH UWRGRILL WHERE UWRGRILL.UW_Grill = CODES.Code NO-LOCK:
           IF NOT lAge THEN DO:
              cDesc = TRIM(STRING(UWRGRILL.UW_ReqList[1], "X X X X X X X X X X X X X")).
              A = "5" + cTab + "Sum at Risk <= " + TRIM(STRING(UWRGRILL.UW_SI,">>>,>>>,>>>,>>9")) + " USD" + 
                  "   (" + cDesc + ")" + cTab + "2~t2~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
              DO ii = 1 TO LENGTH(TRIM(UWRGRILL.UW_ReqList[1])):
                 cCode = SUBSTR(UWRGRILL.UW_ReqList[1],ii,1).
                 FIND UWREQ WHERE UWREQ.UR_Code = cCode NO-LOCK NO-ERROR.
                 cDesc = cCode + " - " + (IF AVAILABLE UWREQ THEN UWREQ.UR_Desc ELSE "*** Not Found ***").
                 A = "6" + cTab + cDesc + cTab + "17~t17~t~t" + "|||".
                 chCtrlFrame:TreeView4GL:addnodes( A ).
              END.
           END.
           ELSE DO:
              A = "5" + cTab + "Sum at Risk <= " + TRIM(STRING(UWRGRILL.UW_SI,">>>,>>>,>>>,>>9")) + " USD" + 
                  " Requirements are Age Based as:" + cTab + "2~t2~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
              DO kk = 1 TO 7:
                 IF INTEGER(ENTRY(kk,cWork)) = 0 THEN LEAVE.
                 cDesc = TRIM(STRING(UWRGRILL.UW_ReqList[kk], "X X X X X X X X X X X X X")).
                 A = "6" + cTab + "Age <= " + ENTRY(kk,cWork) + "   (" + cDesc + ")" + cTab + "2~t2~t~t" + "|||".
                 chCtrlFrame:TreeView4GL:addnodes( A ).
                 DO ii = 1 TO LENGTH(TRIM(UWRGRILL.UW_ReqList[kk])):
                    cCode = SUBSTR(UWRGRILL.UW_ReqList[kk],ii,1).
                    FIND UWREQ WHERE UWREQ.UR_Code = cCode NO-LOCK NO-ERROR.
                    cDesc = cCode + " - " + (IF AVAILABLE UWREQ THEN UWREQ.UR_Desc ELSE "*** Not Found ***").
                    A = "7" + cTab + cDesc + cTab + "17~t17~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                 END.
                 IF INTEGER(ENTRY(kk,cWork)) = 99 THEN LEAVE.
              END.
           END.
       END.
   END.

   A = "2" + cTab + "Claim Requirements Codes..." + cTab + "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   FOR EACH CODES WHERE CODE.Tbl_Name = "_CLAIM-REQ" NO-LOCK:
       A = "3" + cTab + CODES.Eng_Full + " (" + CODES.Code + ")"  + cTab + "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetEntities MAIN-FRAME 
PROCEDURE SetEntities :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR kk AS INT NO-UNDO.
DEF VAR ii AS INT NO-UNDO.
DEF VAR cWork AS CHAR NO-UNDO.
DEF VAR dLimit AS DEC NO-UNDO.
DEF VAR cSingle AS CHAR NO-UNDO.
DEF VAR cJoint AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   A = "2" + cTab + "Person..." + cTab + "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
    A = "3" + cTab + "Physical..." + cTab + "6~t6~t~t" + "|||".
    chCtrlFrame:TreeView4GL:addnodes( A ).
        A = "4" + cTab + "Male" + cTab + "4~t4~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = "4" + cTab + "Female" + cTab + "9~t9~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = "4" + cTab + "is Assigned a Profession..." + cTab + "13~t13~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        IF LL_EntitiesDetails THEN DO:
           RUN SetProfessions.
        END.
    A = "3" + cTab + "Moral..." + cTab + "24~t24~t~t" + "|||".
    chCtrlFrame:TreeView4GL:addnodes( A ).
        A = "4" + cTab + "Insurance Companies" + cTab + "29~t29~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        IF LL_EntitiesDetails THEN DO:
           RUN SetInsuranceCies.
        END.
        A = "4" + cTab + "Banks...     (***) = Have Accounts" + cTab + "29~t29~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        IF LL_EntitiesDetails THEN DO:
           FOR EACH BANKS NO-LOCK,
               EACH PERSONS OF BANKS NO-LOCK:
               LL_Work = CAN-FIND (FIRST BANKCLR WHERE BANKCLR.BankNo = BANKS.BankNo NO-LOCK).
               A = "5" + cTab + PERSONS.FirstName + " (" + TRIM(STRING(BANKS.BankNo,">>>>>>>9")) + ")" + 
                   (IF LL_Work THEN "    (***)" ELSE "") +
                   cTab + "29~t29~t~t" + "|||".
               chCtrlFrame:TreeView4GL:addnodes( A ).
               IF CAN-FIND (FIRST BANKAC WHERE BANKAC.PIN = BANKS.PIN NO-LOCK) THEN DO:
                  A = "6" + cTab + "Accounts..." + cTab + "2~t2~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
                  FOR EACH BANKAC WHERE BANKAC.PIN = BANKS.PIN NO-LOCK,
                      EACH ACCOUNTS WHERE ACCOUNTS.PIN = BANKAC.PIN 
                                      AND ACCOUNTS.PIN_Seq = BANKAC.PIN_Seq NO-LOCK,
                      EACH CURRENCY WHERE CURRENCY.Cur_Code = ACCOUNTS.Cur_Code NO-LOCK:
                      A = "7" + cTab + "A/c: " + STRING(ACCOUNTS.PIN_Seq,"99") + " - " +
                          ACCOUNTS.Acc_Name + cTab + "2~t2~t~t" + "|||".
                      chCtrlFrame:TreeView4GL:addnodes( A ).
                         A = "8" + cTab + "Currency: " + CURRENCY.Cur_Desc + cTab + "13~t13~t~t" + "|||".
                         chCtrlFrame:TreeView4GL:addnodes( A ).
                         A = "8" + cTab + "Check Source: " + 
                             (IF BANKAC.CheckSource = BANKAC.PIN_Seq
                                 THEN "Self"
                                 ELSE STRING(BANKAC.CheckSource,"99")) + 
                             cTab + "13~t13~t~t" + "|||".
                         chCtrlFrame:TreeView4GL:addnodes( A ).
                         A = "8" + cTab + "Bank A/c no: " + BANKAC.BankAccNo + cTab + "13~t13~t~t" + "|||".
                         chCtrlFrame:TreeView4GL:addnodes( A ).
                         FIND B-BANKAC WHERE B-BANKAC.PIN = BANKAC.PIN
                                         AND B-BANKAC.PIN_Seq = BANKAC.CheckSource NO-LOCK NO-ERROR.
                         IF AVAILABLE B-BANKAC THEN DO:
                            A = "8" + cTab + "Checkbook: " + ENTRY(INTEGER(B-BANKAC.CheckBooks) + 1, "N/A,Manual,Pre-Numbered,System Generated") +
                                cTab + "13~t13~t~t" + "|||".
                            chCtrlFrame:TreeView4GL:addnodes( A ).
                            IF BANKAC.PIN_Seq <> BANKAC.CheckSource THEN DO:
                               A = "8" + cTab + "Bank A/c no: " + B-BANKAC.BankAccNo + cTab + "13~t13~t~t" + "|||".
                               chCtrlFrame:TreeView4GL:addnodes( A ).
                            END.
                            IF B-BANKAC.Signataire <> "" THEN DO:
                               A = "8" + cTab + "Signataire..." + cTab + "2~t2~t~t" + "|||".
                               chCtrlFrame:TreeView4GL:addnodes( A ).
                               LI_Work = NUM-ENTRIES(B-BANKAC.Signataire,"\").
                               DO kk = 1 TO LI_Work:
                                  ASSIGN cWork   = ENTRY(kk,B-BANKAC.Signataire,"\")
                                         dLimit  = DECIMAL(ENTRY(1,cWork,":"))
                                         cSingle = ENTRY(2,cWork,":")
                                         cJoint  = ENTRY(3,cWork,":").
                                  A = "9" + cTab + "Up to: " + 
                                      TRIM(STRING(dLimit,">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short + cTab + "2~t2~t~t" + "|||".
                                  chCtrlFrame:TreeView4GL:addnodes( A ).
                                  A = "10" + cTab + "Single Signature by: " +
                                      (IF cSingle <> "" 
                                          THEN REPLACE(cSingle,",", " OR ") 
                                          ELSE "None") + cTab + "13~t13~t~t" + "|||".
                                  chCtrlFrame:TreeView4GL:addnodes( A ).
                                  A = "10" + cTab + "Any 2 Joint Signatures by: " +
                                      (IF cJoint <> "" 
                                          THEN REPLACE(cJoint,",", " , ") 
                                          ELSE "None") + cTab + "13~t13~t~t" + "|||".
                                  chCtrlFrame:TreeView4GL:addnodes( A ).
                               END.
                            END.
                            ELSE DO:
                               A = "8" + cTab + "Signataire: Not Yet Defined" + cTab + "17~t17~t~t" + "|||".
                               chCtrlFrame:TreeView4GL:addnodes( A ).
                            END.
                         END.
                  END.
               END.
               /* IF CAN-FIND (FIRST BANKCLR WHERE BANKCLR.BankNo = BANKS.BankNo NO-LOCK) THEN DO: */
                  A = "6" + cTab + "Branches..." + cTab + "2~t2~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
                  FOR EACH BANKBR WHERE BANKBR.BankNo = BANKS.BankNo NO-LOCK:
                      A = "7" + cTab + BANKBR.BranchName + " (" + STRING(BANKBR.BranchNo,"999") + ")" + 
                          (IF BANKBR.CBClearing > 0
                              THEN (" CBC# " + STRING(BANKBR.CBClearing,"999"))
                              ELSE "") + 
                          cTab + "13~t13~t~t" + "|||".
                      chCtrlFrame:TreeView4GL:addnodes( A ).
                      IF BANKBR.ContactName <> "" THEN DO:
                         A = "8" + cTab + "Contact: " + BANKBR.ContactName + cTab + "13~t13~t~t" + "|||".
                         chCtrlFrame:TreeView4GL:addnodes( A ).
                      END.
                  END.
                  IF CAN-FIND(FIRST BANKCLR WHERE BANKCLR.BankNo = BANKS.BankNo NO-LOCK) THEN DO:
                     A = "6" + cTab + "Used for Clearing of Checks ..." + cTab + "2~t2~t~t" + "|||".
                     chCtrlFrame:TreeView4GL:addnodes( A ).
                     FOR EACH BANKCLR WHERE BANKCLR.BankNo = BANKS.BankNo NO-LOCK,
                         EACH CURRENCY WHERE CURRENCY.Cur_Code = BANKCLR.Cur_Code NO-LOCK:
                         A = "7" + cTab + "C/Y: " + CURRENCY.Cur_Desc + cTab + "13~t13~t~t" + "|||".
                         chCtrlFrame:TreeView4GL:addnodes( A ).
                     END.
                  END.
               /* END. */
           END.
        END.        
        A = "4" + cTab + "Credit Card Service Provider..." + cTab + "29~t29~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        IF LL_EntitiesDetails THEN DO:
           RUN SetCCardSP.
        END.

        A = "4" + cTab + "Hospitals..." + cTab + "29~t29~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        IF LL_EntitiesDetails THEN DO:
           FOR EACH HOSPITAL NO-LOCK,
               EACH PERSONS OF HOSPITAL NO-LOCK:
               A = "5" + cTab + PERSONS.FirstName + " (" + TRIM(STRING(HOSPITAL.PIN,">>>>>>>9")) + ")" + cTab + "13~t13~t~t" + "|||".
               chCtrlFrame:TreeView4GL:addnodes( A ).
                 IF HOSPITAL.Mgt_Contact <> "" THEN DO:
                    A = "6" + cTab + "Management Contract: " + HOSPITAL.Mgt_Contact + cTab + "13~t13~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                 END.
                 IF HOSPITAL.Adm_Contact <> "" THEN DO:
                    A = "6" + cTab + "Administration Contract: " + HOSPITAL.Adm_Contact + cTab + "13~t13~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                 END.
                 IF HOSPITAL.Fin_Contact <> "" THEN DO:
                    A = "6" + cTab + "Financial Contract: " + HOSPITAL.Fin_Contact + cTab + "13~t13~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                 END.
                 IF HOSPITAL.Med_Contact <> "" THEN DO:
                    A = "6" + cTab + "Medical Contract: " + HOSPITAL.Med_Contact + cTab + "13~t13~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                 END.
                 IF HOSPITAL.DOCTORPIN > 0 THEN DO:
                    RUN lib\GetPName.p (HOSPITAL.DOCTORPIN, no, OUTPUT LC_Work).
                    A = "6" + cTab + "Controlling Physician: " + LC_Work + " (" + TRIM(STRING(HOSPITAL.DOCTORPIN)) + ")" + cTab + "13~t13~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                 END.
                 IF HOSPITAL.MedComCheck THEN DO:
                    IF HOSPITAL.MedComPIN > 0 THEN
                       RUN lib\GetPName.p (HOSPITAL.MedComPIN, no, OUTPUT LC_Work).
                    ELSE 
                       LC_Work = "PIN Not Defined!".
                    A = "6" + cTab + "Settle Doctors Fees to Medical Committee: " + LC_Work + " (" + TRIM(STRING(HOSPITAL.MedComPIN)) + ")" + cTab + "13~t13~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                 END.
                 ELSE DO:
                    A = "6" + cTab + "Settle Doctors Fees to Hospital" + cTab + "13~t13~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                 END.
               FOR EACH HOSPCONT WHERE HOSPCONT.PIN = HOSPITAL.PIN NO-LOCK:
                   A = "6" + cTab + "Latest Contract: " + STRING(HOSPCONT.Effective_Date,"99/99/9999") + ")" + cTab + "13~t13~t~t" + "|||".
                   chCtrlFrame:TreeView4GL:addnodes( A ).
                   LEAVE. 
               END.
           END.
        END.
        
        A = "4" + cTab + "Holdings..." + cTab + "29~t29~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = "4" + cTab + "Other Companies..." + cTab + "29~t29~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = "4" + cTab + "Joint Entities..." + cTab + "29~t29~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = "4" + cTab + "is Assigned an Activity..." + cTab + "13~t13~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        IF LL_EntitiesDetails THEN DO:
           RUN SetActivities.
        END.

    A = "3" + cTab + "Can be..." + cTab + "2~t2~t~t" + "|||".
    chCtrlFrame:TreeView4GL:addnodes( A ).

        A = "4" + cTab + "- Policy Holder" + cTab + "24~t24~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = "4" + cTab + "- Insured" + cTab + "24~t24~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = "4" + cTab + "- Prospect" + cTab + "24~t24~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = "4" + cTab + "- Agents/Brokers..." + cTab + "2~t2~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "5" + cTab + "Can be one of..." + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          IF LL_EntitiesDetails THEN DO:
             RUN SetAgents.
          END.
          A = "5" + cTab + "Operates in a Region..." + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          FOR EACH CODES WHERE CODES.Tbl_Name = "Agent Area" NO-LOCK:
              A = "6" + cTab + CODES.Eng_Full + " (" + CODES.Code + ")" + cTab + "13~t13~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).          
          END.

        A = "4" + cTab + "- Collector" + cTab + "2~t2~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        IF LL_EntitiesDetails THEN DO:
           FOR EACH COLLECTOR NO-LOCK:
               RUN lib\GetPName.p (COLLECTOR.PIN, no, OUTPUT LC_Work).
               LC_Work = LC_Work + " (" + COLLECTOR.Col_Code + " - PIN: " +
                         TRIM(STRING(COLLECTOR.PIN)) + ") " +
                         (IF COLLECTOR.Col_Status THEN " (Stopped)" ELSE "") +
                         (IF COLLECTOR.Protected THEN " (PROTECTED)" ELSE "").
               A = "5" + cTab + LC_Work + cTab + "13~t13~t~t" + "|||".
               chCtrlFrame:TreeView4GL:addnodes( A ).               
           END.
        END.
        A = "4" + cTab + "- Experts..." + cTab + "2~t2~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        IF LL_EntitiesDetails THEN DO:
           RUN SetExperts.
        END.
          
        A = "4" + cTab + "- Current Account Holder" + cTab + "24~t24~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = "4" + cTab + "- Payer" + cTab + "24~t24~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = "4" + cTab + "- Supplier/Service Provider" + cTab + "24~t24~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = "4" + cTab + "- Government Entity" + cTab + "24~t24~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = "4" + cTab + "- Beneficiary" + cTab + "24~t24~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).

    A = "3" + cTab + "Can have..." + cTab + "2~t2~t~t" + "|||".
    chCtrlFrame:TreeView4GL:addnodes( A ).

        A = "4" + cTab + "Unlimited Nbr of Policies..." + cTab + "24~t24~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        RUN SetPolicyStructure.

        A = "4" + cTab + "Up to 99 Different Virtual Account" + cTab + "24~t24~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "5" + cTab + "Each per Currency Detailing Payable and Receivales such as..." + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
            A = "6" + cTab + "Premium Down Payments" + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
            A = "6" + cTab + "Due Issued Premiums" + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
            A = "6" + cTab + "Refunded Premiums" + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
            A = "6" + cTab + "Claim Settlements" + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
            A = "6" + cTab + "Claim Fees" + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
            A = "6" + cTab + "Claim Recoveries" + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
            A = "6" + cTab + "Withdrawals" + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
            A = "6" + cTab + "Loan Payments" + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
            A = "6" + cTab + "Miscellaneous Receivables" + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
            A = "6" + cTab + "Miscellaneous Payables" + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).

        A = "4" + cTab + "Up to 99 Different Current Account" + cTab + "24~t24~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "5" + cTab + "Each A/c Linked to a G/Ledger A/c..." + cTab + "13~t13~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "5" + cTab + "and is Managed in one Currency..." + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          IF LL_EntitiesDetails THEN DO:
             FOR EACH CURRENCY NO-LOCK:
                 A = "6" + cTab + CURRENCY.Cur_Desc + " (" + CURRENCY.Cur_Code + 
                     ") " + CURRENCY.Cur_Short + cTab + "13~t13~t~t" + "|||".
                 chCtrlFrame:TreeView4GL:addnodes( A ).
             END.
          END.
        A = "4" + cTab + "Up to 99 Different Addresses" + cTab + "24~t24~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "5" + cTab + "Each Address is Assigned a Geographical Location..." + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          IF LL_EntitiesDetails THEN DO:
             RUN SetLocations.
          END.

    A = "3" + cTab + "May be Blacklisted for Several Reasons..." + cTab + "2~t2~t~t" + "|||".
    chCtrlFrame:TreeView4GL:addnodes( A ).
      A = "4" + cTab + "Morality Reasons" + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      A = "4" + cTab + "Financial Reasons" + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      A = "4" + cTab + "Health Reasons" + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      A = "4" + cTab + "Disability Reasons" + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      A = "4" + cTab + "Other Uder-Defined Reasons" + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).

   A = "2" + cTab + "Chart of Accounts..." + cTab + "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
     A = "3" + cTab + "Chart Structure..." + cTab + "2~t2~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).
     IF LL_EntitiesDetails THEN DO:
        RUN SetChartOfAccounts.
     END.
     A = "3" + cTab + "Control Accounts..." + cTab + "2~t2~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).
     IF LL_EntitiesDetails THEN DO:
        RUN SetControlAccounts.
     END.
   A = "2" + cTab + "Accounting Documents..." + cTab + "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
     IF LL_EntitiesDetails THEN DO:
        RUN SetGLDocSource.
     END.
   
   A = "2" + cTab + "Invoices..." + cTab + "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   IF LL_EntitiesDetails THEN DO:
      RUN SetInvoices.
   END.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetExperts MAIN-FRAME 
PROCEDURE SetExperts :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cWork AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN SetLoading ("Experts").
   FOR EACH EXPERT NO-LOCK,
       EACH PERSONS WHERE PERSONS.PIN = EXPERT.PIN NO-LOCK,
       EACH BRANCH WHERE BRANCH.Br_Code = EXPERT.Br_Code NO-LOCK
       BREAK BY EXPERT.Br_Code:
       IF FIRST-OF(EXPERT.Br_Code) THEN DO:
          A = "5" + cTab + "For: " + BRANCH.Eng_Desc + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
       END.
       cWork = {incl\FullName.i}.
       A = "6" + cTab + cWork + " (" + TRIM(STRING(EXPERT.PIN)) + ")" + cTab + "24~t24~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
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
DEF VAR iStrNbr AS INT NO-UNDO.
DEF VAR ii AS INT NO-UNDO.
DEF VAR kk AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN SetStructure.
   IF NOT LL_Products THEN RETURN "".
   FOR EACH PRODUCT NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.Cur_Code = PRODUCT.Cur_Code NO-LOCK
       BREAK BY PRODUCT.Category
             BY PRODUCT.Prod_Desc:
       IF FIRST-OF(PRODUCT.Category) THEN DO:
          iNode = 1.
          CASE PRODUCT.Category:
               WHEN "L" THEN LC_Work = "Life Products".
               WHEN "N" THEN LC_Work = "Non-Life Products".
               WHEN "H" THEN LC_Work = "Health Products".
               WHEN "M" THEN LC_Work = "Marine Products".
          END CASE.
          A = TRIM(STRING(iNode + 1)) + cTab +
              LC_Work + cTab +
              "2~t2~t~t" + 
              "PRODUCT|" + PRODUCT.Prod_Scod + "|" +
              PRODUCT.Category + "|" + PRODUCT.TemplateCode. 
          chCtrlFrame:TreeView4GL:addnodes( A ).
       END.
       ASSIGN cCurDesc = CURRENCY.Cur_Short
              iNode = 2.
       A = TRIM(STRING(iNode + 1)) + cTab +
           PRODUCT.Prod_Desc + " (" + PRODUCT.Product + ")" + cTab +
           "0~t1~t~t" + 
           "PRODUCT|" + PRODUCT.Prod_Scod + "|" +
           PRODUCT.Category + "|" + PRODUCT.TemplateCode. 
       chCtrlFrame:TreeView4GL:addnodes( A ).
       iNode = 3.
       LL_Smart = (PRODUCT.TemplateCode <> "") OR
                 (CAN-FIND (FIRST PRODSMA WHERE PRODSMA.Product = PRODUCT.Product NO-LOCK)).
       A = TRIM(STRING(iNode + 1)) + cTab +
           "Details..." + cTab +
           "2~t2~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
       RUN SetProductDetails.
       
       /* PRODSTR */
       A = TRIM(STRING(iNode + 1)) + cTab +
           "Issuing Strategies..." + cTab +
           "0~t1~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
       ASSIGN iNode = 3 
              iStrNbr = 0.
       FOR EACH PRODSTR WHERE PRODSTR.Product = PRODUCT.Product NO-LOCK:
           ASSIGN iStrNbr = iStrNbr + 1.
           IF NOT LL_AllStrategies AND
              iStrNbr > 1 THEN LEAVE.
           A = TRIM(STRING(iNode + 2)) + cTab +
               (IF LL_AllStrategies THEN "" ELSE "Most Recent Strategy ") + "No: " +
                  TRIM(STRING(PRODSTR.Str_No,">>>>>9999")) + " (Effective: " + 
                    STRING(PRODSTR.Str_Date, "99/99/9999") + ")" + cTab +
               "0~t1~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           RUN SetStrategyDetails.
           A = TRIM(STRING(iNode + 3)) + cTab +
               "Covers..." + cTab +
               "19~t20~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           RUN SetLoading ("Product Template of: " + PRODUCT.Product).
           FOR EACH PRODTMPL WHERE PRODTMPL.Product = PRODUCT.Product
                               AND PRODTMPL.Str_No = PRODSTR.Str_No NO-LOCK,
               EACH COVERAGE WHERE COVERAGE.Cover = PRODTMPL.Cover NO-LOCK
                 BY PRODTMPL.Order:
               IF NOT PRODTMPL.SI_Related THEN DO:
                  A = TRIM(STRING(iNode + 4)) + cTab +
                      COVERAGE.Eng_Desc + " (" + PRODTMPL.Cover + ")" + cTab +
                      "5~t5~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
               END.
               ELSE DO:
                  A = TRIM(STRING(iNode + 4)) + cTab +
                      COVERAGE.Eng_Desc + " (" + PRODTMPL.Cover + ") Only if ..." + cTab +
                      "5~t5~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
                  LI_Work = NUM-ENTRIES(PRODTMPL.SI_List).
                  DO kk = 1 TO LI_Work:
                     cEntry = ENTRY(kk, PRODTMPL.SI_List).
                     FIND B-COVERAGE WHERE B-COVERAGE.Cover = cEntry NO-LOCK NO-ERROR.
                     IF AVAILABLE B-COVERAGE THEN DO:
                        A = TRIM(STRING(iNode + 5)) + cTab +
                            B-COVERAGE.Eng_Desc + " (" + cEntry + ") Exists" + cTab +
                            "16~t16~t~t" + "|||".
                        chCtrlFrame:TreeView4GL:addnodes( A ).
                     END.
                  END.
               END.
           END.
           IF LL_Smart THEN DO:
              IF (PRODUCT.TemplateCode <> "") THEN DO:
                 A = TRIM(STRING(iNode + 3)) + cTab +
                     "SMART Parameters..." + cTab +
                     "28~t28~t~t" + "|||".
                 chCtrlFrame:TreeView4GL:addnodes( A ).
                 ASSIGN PC_ProdKey = "_$" + PRODUCT.TemplateCode
                        LC_StrKey = "_(" + PC_ProdKey + ")" + PRODUCT.Product + 
                               /* (IF PRODUCT.FleetPolicy
                                   THEN ("-" + TRIM(STRING(PRODSTR.Str_No))) 
                                   ELSE "") + */
                               "-" + STRING(PRODSTR.Str_No,"9999").
                 RUN SetLoading ("SMART Parameters of: " + PRODUCT.Product + "-" + STRING(PRODSTR.Str_No,"9999")).
                 RUN SetSmartTemplate.
              END.
              ELSE DO:
                 A = TRIM(STRING(iNode + 3)) + cTab +
                     "SMART Product Structure..." + cTab +
                     "28~t28~t~t" + "|||".
                 chCtrlFrame:TreeView4GL:addnodes( A ).
                 RUN SetLoading ("SMART Product Structure of: " + PRODUCT.Product + "-" + STRING(PRODSTR.Str_No,"9999")).
                 RUN SetProductFields (iNode + 3).
              END.
           END.
       END.
       A = TRIM(STRING(iNode + 1)) + cTab +
           "Reinsurance Paths..." + cTab +
           "0~t1~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
       FOR EACH PRODRI WHERE PRODRI.Product = PRODUCT.Product NO-LOCK,
           EACH CLOFBUS WHERE CLOFBUS.Class_Code = PRODRI.Class_Code NO-LOCK:
           A = TRIM(STRING(iNode + 2)) + cTab +
               CLOFBUS.Class_Desc + " (" + PRODRI.Class_Code + ")" + cTab +
               "0~t1~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           A = TRIM(STRING(iNode + 3)) + cTab +
               "Details..." + cTab +
               "2~t2~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           A = TRIM(STRING(iNode + 4)) + cTab +
               "- First U/W Limit: " + TRIM(STRING(PRODRI.MinSIAmt,">>>,>>>,>>>,>>9")) + " " + cCurDesc + cTab +
               "17~t17~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           A = TRIM(STRING(iNode + 4)) + cTab +
               "- Second U/W Limit: " + TRIM(STRING(PRODRI.MaxSIAmt,">>>,>>>,>>>,>>9")) + " " + cCurDesc + cTab +
               "17~t17~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           A = TRIM(STRING(iNode + 4)) + cTab +
               "- Treaty Shield Limit: " + TRIM(STRING(PRODRI.TTYShieldLimit,">>>,>>>,>>>,>>9")) + " " + cCurDesc + cTab +
               "17~t17~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           LC_Work = (IF PRODRI.UWGrill = "" THEN "None" ELSE PRODRI.UWGrill).
           A = TRIM(STRING(iNode + 4)) + cTab +
               "- Underwriting Grill Used: " + LC_Work + cTab +
               "17~t17~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           IF PRODRI.RiskList = "*" THEN DO:
              A = TRIM(STRING(iNode + 4)) + cTab +
                  "- All Risks: Yes" + cTab +
                  "17~t17~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
           END.
           ELSE DO:
              A = TRIM(STRING(iNode + 4)) + cTab +
                  "- Acceptable Risks... " + cTab +
                  "19~t20~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
              LI_Work = INDEX("*", PRODRI.RiskList).
              LI_Work = NUM-ENTRIES(PRODRI.RiskList).
              IF LI_Work > 0 THEN DO:
                 DO ii = 1 TO LI_Work:
                    cEntry = ENTRY(ii,PRODRI.RiskList).
                    FIND COBRISK WHERE COBRISK.Class_Code = PRODRI.Class_Code
                                   AND COBRISK.Risk_No = INTEGER(cEntry) NO-LOCK NO-ERROR.
                    LC_Work = (IF NOT AVAILABLE COBRISK THEN " *** Not Found! ***" ELSE COBRISK.Risk_Name).
                    A = TRIM(STRING(iNode + 5)) + cTab +
                        "Risk: " + cEntry + " - " + LC_Work + cTab +
                        "32~t32~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                 END.
              END.
              ELSE DO:
                 A = TRIM(STRING(iNode + 5)) + cTab +
                     "Not Defined." + cTab +
                     "17~t17~t~t" + "|||".
                 chCtrlFrame:TreeView4GL:addnodes( A ).
              END.
           END.
           A = TRIM(STRING(iNode + 3)) + cTab +
               "R/I Premiums and Sum at Risks ... " + cTab +
               "0~t1~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).

           FOR EACH PRODTMPL WHERE PRODTMPL.Product = PRODUCT.Product
                               AND PRODTMPL.Str_No = PRODSTR.Str_No
                               AND PRODTMPL.Class_Code = PRODRI.Class_Code NO-LOCK,
               EACH COVERAGE WHERE COVERAGE.Cover = PRODTMPL.Cover NO-LOCK
                 BY PRODTMPL.Class_code
                 BY PRODTMPL.Order:
               A = TRIM(STRING(iNode + 4)) + cTab +
                   COVERAGE.Eng_Desc + " (" + PRODTMPL.Cover + ")" + 
                     (IF PRODTMPL.SAR_Formula = "0" THEN " + SAR" ELSE "") + cTab +
                   "5~t5~t~t" + "|||".
               chCtrlFrame:TreeView4GL:addnodes( A ).
           END.
       END.

       RUN SetComponentsDetails.
       RUN SetUnderwriters.
       RUN SetProtoTypes. 
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetGenConditions MAIN-FRAME 
PROCEDURE SetGenConditions :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH PRODCOND WHERE PRODCOND.Product = PRODUCT.Product NO-LOCK:
       A = TRIM(STRING(iNode + 3)) + cTab +
           "Ref: " + PRODCOND.GCondRef + 
              " (Effective: " + STRING(PRODCOND.EffectDate,"99/99/9999") + ")" +
           cTab +
           "24~t24~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetGLDocSource MAIN-FRAME 
PROCEDURE SetGLDocSource :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH GLDOCSRC NO-LOCK:
       A = "3" + cTab + GLDOCSRC.Eng_Name + " (" + GLDOCSRC.Doc_Source + ")" + cTab + "2~t2~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "4" + cTab + "Automatic Posting? " + STRING(GLDOCSRC.Auto_Post,"Yes/No")+ cTab + "17~t17~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "4" + cTab + "Protected? " + STRING(GLDOCSRC.Protected,"Yes/No")+ cTab + "17~t17~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "4" + cTab + "Duplicatable? " + STRING(GLDOCSRC.Duplicate,"Yes/No")+ cTab + "17~t17~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "4" + cTab + "Reversable? " + STRING(GLDOCSRC.Reversable,"Yes/No")+ cTab + "17~t17~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "4" + cTab + "Can Change C/Y Rates? " + STRING(GLDOCSRC.Change_Rates,"Yes/No")+ cTab + "17~t17~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetInsuranceCies MAIN-FRAME 
PROCEDURE SetInsuranceCies :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN SetLoading("Insurance Companies").
   FOR EACH INSURCO NO-LOCK,
       EACH PERSONS WHERE PERSONS.PIN = INSURCO.PIN NO-LOCK:
       A = "5" + cTab + PERSONS.FirstName + " (" + TRIM(STRING(PERSONS.PIN)) + ")" +
            cTab + "24~t24~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
        A = "6" + cTab + "- Accept Business? " + STRING(INSURCO.Accept,"Yes/No") + 
             cTab + "13~t13~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        LL_Work = CAN-FIND(FIRST FACULT WHERE FACULT.PIN = INSURCO.PIN NO-LOCK).
        A = "6" + cTab + "- Cede Facultative Business? " + STRING(INSURCO.Cede,"Yes/No") + 
             (IF LL_Work OR NOT INSURCO.Cede 
                 THEN "" 
                 ELSE " (w/o any Defined Strategy)") + 
             cTab + "13~t13~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).

        IF LL_Work THEN DO:
           A = "7" + cTab + "Defined Facultative Strategies..." +
                cTab + "2~t2~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           FOR EACH FACULT WHERE FACULT.PIN = INSURCO.PIN NO-LOCK,
               EACH CLOFBUS WHERE CLOFBUS.Class_Code = FACULT.Class_Code NO-LOCK:
               A = "8" + cTab + CLOFBUS.Class_Desc + 
                    cTab + "2~t2~t~t" + "|||".
               chCtrlFrame:TreeView4GL:addnodes( A ).
                  A = "9" + cTab + "- Maximum Cession as % of Sum at Risk: " + 
                      (IF FACULT.Max_Cession = 0
                          THEN "Not Applicable"
                          ELSE TRIM(STRING(FACULT.Max_Cession,">>9 %"))) + cTab + "13~t13~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
                  A = "9" + cTab + "- Maximum Cession Sum at Risk: " + 
                      (IF FACULT.Max_SAR = 0
                          THEN "Not Applicable"
                          ELSE TRIM(STRING(FACULT.Max_SAR,">>>,>>>,>>>,>>9")) + " USD") + cTab + "13~t13~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
                  A = "9" + cTab + "- Minimum Premium Cession: " + 
                      (IF FACULT.Min_Premium = 0
                          THEN "Not Applicable"
                          ELSE TRIM(STRING(FACULT.Min_Premium,">>>,>>>,>>>,>>9")) + " USD") + cTab + "13~t13~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
                  A = "9" + cTab + "- Default Cession Commission Rate: " + 
                      (IF FACULT.ComRate = 0
                          THEN "None Defined"
                          ELSE TRIM(STRING(FACULT.ComRate,">>9.99< %"))) + cTab + "13~t13~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
           END.
        END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetInsuranceCovers MAIN-FRAME 
PROCEDURE SetInsuranceCovers :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN SetLoading("Insurance Covers").
   FOR EACH COVERAGE NO-LOCK
       BREAK BY COVERAGE.Ins_Type:
       IF FIRST-OF(COVERAGE.Ins_Type) THEN DO:
          ASSIGN A = "2" + cTab + 
                 ENTRY(INTEGER(COVERAGE.Ins_Type), "Personal...,Property...,Liability...") +
                 cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
       END.
       ASSIGN A = "3" + cTab + 
              COVERAGE.Eng_Desc + " (" + COVERAGE.Cover + ") Used in ..." +
              cTab + "5~t5~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
       FOR EACH PRODTMPL WHERE PRODTMPL.Cover = COVERAGE.Cover NO-LOCK,
           EACH PRODUCT  WHERE PRODUCT.Product = PRODTMPL.Product
                           AND PRODUCT.Prod_Str = PRODTMPL.Str_No NO-LOCK:
           ASSIGN A = "4" + cTab + 
                  PRODUCT.Prod_Desc + " (" + PRODUCT.Product + ")" +
                  cTab + "0~t0~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetInvoices MAIN-FRAME 
PROCEDURE SetInvoices :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cWork AS CHAR NO-UNDO.
DEF VAR cDesc AS CHAR NO-UNDO.
DEF VAR iWork AS INT NO-UNDO.
DEF VAR cType AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   RUN SetLoading("Invoices").
   A = "3" + cTab + "Insurance Business Invoices..." + cTab + "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).

   FOR EACH CODES WHERE CODES.Tbl_Name = "_UNPAID-REFER-CODE" NO-LOCK:
       A = "4" + cTab + CODES.Eng_Full + " (" + CODES.Code + ")" + cTab + "2~t2~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
         IF CODES.Eng_Short <> "" THEN DO:
            A = "5" + cTab + "Table: " + CODES.Eng_Short + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
         END.
         CASE CODES.Frn_Short:
              WHEN "A" THEN cWork = "Current Account".
              WHEN "P" THEN cWork = "Premium Related".
              WHEN "S" THEN cWork = "Subscription".
              WHEN "C" THEN cWork = "Commission".
              WHEN "M" THEN cWork = "Miscellaneous".
              WHEN ""  THEN cWork = "Undefined".
         END CASE.
         A = "5" + cTab + "Source: " + cWork + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         IF CODES.Arb_Full <> "" THEN DO:
            A = "5" + cTab + "View Using: " + CODES.Arb_Full + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
         END.
         IF NUM-ENTRIES(CODES.Frn_Full,"|") = 2 THEN DO:
            cWork = "_GL-" + ENTRY(1,CODES.Frn_Full,"|").
            FIND B-CODES WHERE B-CODES.Tbl_Name = cWork
                           AND B-CODES.Code = ENTRY(2,CODES.Frn_Full,"|") NO-LOCK NO-ERROR.
            IF NOT AVAILABLE B-CODES THEN DO:
               cDesc = "(" + REPLACE(CODES.Frn_Full,"|",",") + ") *** Invalid Control A/c ***".
               A = "5" + cTab + "Control A/c: " + cDesc + cTab + "13~t13~t~t" + "|||".
               chCtrlFrame:TreeView4GL:addnodes( A ).
            END.
            ELSE DO:
               cDesc = "(" + REPLACE(CODES.Frn_Full,"|",",") + ") " + B-CODES.Eng_Full.
               A = "5" + cTab + "Control A/c: " + cDesc + cTab + "2~t2~t~t" + "|||".
               chCtrlFrame:TreeView4GL:addnodes( A ).
               /* ------------------ */
                CASE B-CODES.Repl_With:
                     WHEN "CY"  THEN cType = "By Foreign Currency".
                     WHEN "LC"  THEN cType = "In Local Currency".
                     WHEN "PRD" THEN cType = "By Branch in Local Currency".
                END CASE.
                IF B-CODES.Frn_Short = "TPA" THEN DO:
                   A = "6" + cTab + "With Third-Party Accounts" + cTab + "13~t13~t~t" + "|||".
                   chCtrlFrame:TreeView4GL:addnodes( A ).
                END.
                IF B-CODES.Repl_With <> "PRD" THEN DO:
                   FIND FIRST CHART WHERE CHART.GL_No BEGINS B-CODES.Eng_Short NO-LOCK NO-ERROR.
                   cWork = (IF NOT AVAILABLE CHART 
                               THEN (STRING(B-CODES.Eng_Short,"99.999.99.9") + " - *** Not Found in Chart ***")
                               ELSE (STRING(CHART.GL_No,"99.999.99.9") + " - " + CHART.GL_Desc)).
                   A = "6" + cTab + cWork + cTab + "13~t13~t~t" + "|||".
                   chCtrlFrame:TreeView4GL:addnodes( A ).
                   A = "6" + cTab + cType + cTab + "13~t13~t~t" + "|||".
                   chCtrlFrame:TreeView4GL:addnodes( A ).
                END.
                ELSE DO:
                   A = "6" + cTab + cType + cTab + "13~t13~t~t" + "|||".
                   chCtrlFrame:TreeView4GL:addnodes( A ).
                   A = "6" + cTab + "G/Ledger Accounts by Branch..." + cTab + "2~t2~t~t" + "|||".
                   chCtrlFrame:TreeView4GL:addnodes( A ).
                   FOR EACH BRANCH NO-LOCK:
                       iWork = LOOKUP(BRANCH.Br_Code, B-CODES.Frn_Full).
                       IF iWork > 0 THEN DO:
                          cWork = ENTRY(iWork + 1, B-CODES.Frn_Full).
                          FIND FIRST CHART WHERE CHART.GL_No BEGINS cWork NO-LOCK NO-ERROR.
                          cDesc = (IF NOT AVAILABLE CHART
                                      THEN (STRING(cWork,"99.999") + ".00.x - *** Not Found in Chart ***")
                                      ELSE (STRING(CHART.GL_No,"99.999.99.9") + " - " + CHART.GL_Desc)).                                 
                          A = "7" + cTab + cDesc + " (" + BRANCH.Eng_Desc + ")" + cTab + "13~t13~t~t" + "|||".
                          chCtrlFrame:TreeView4GL:addnodes( A ).
                       END.
                   END.
                END.
               /* ------------------ */
            END.
         END.
         
   END.
   A = "3" + cTab + "Other Receivable Invoices..." + cTab + "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   RUN SetInvRefer ("R").

   A = "3" + cTab + "Payable Invoices..." + cTab + "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   RUN SetInvRefer ("P").
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetInvRefer MAIN-FRAME 
PROCEDURE SetInvRefer :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER cInvType AS CHAR NO-UNDO.
DEF VAR cWork AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH CODES WHERE CODES.Tbl_Name = "_INV-REFER-" + cInvType NO-LOCK:
       A = "4" + cTab + CODES.Eng_Full + " (" + CODES.Code + ")" + cTab + "2~t2~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "5" + cTab + "Fixed G/Ledger? " + STRING((CODES.Repl_With = "yes"),"Yes/No") + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         IF CODES.Eng_Short <> "" THEN DO:
            RUN lib\GetChart.p (CODES.Eng_Short, no, OUTPUT cWork).
            A = "5" + cTab + "Default G/Ledger: " + STRING(CODES.Eng_Short,"99.999.99.9") + " - " +
                cWork + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
         END.
         IF CODES.Frn_Short <> "" THEN DO:
            FIND FIRST CHART WHERE CHART.GL_No BEGINS CODES.Frn_Short NO-LOCK NO-ERROR.
            cWork = (IF AVAILABLE CHART THEN CHART.GL_Desc ELSE "").
            A = "5" + cTab + "G/Ledger Must Begin with: " + CODES.Frn_Short + " - " +
                cWork + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
         END.
         /* Complete the Missing Attributes: Advance G/L etc... */
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetJournals MAIN-FRAME 
PROCEDURE SetJournals :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN SetLoading("Subscription Journals").
   FOR EACH JOURNAL NO-LOCK,
       EACH BRANCH OF JOURNAL NO-LOCK,
       EACH PRODUCT OF BRANCH NO-LOCK
       BREAK BY JOURNAL.Sub_Journal
             BY BRANCH.Br_Code
             BY PRODUCT.Product:
       IF FIRST-OF(JOURNAL.Sub_Journal) THEN DO:
          ASSIGN A = "2" + cTab + 
                 JOURNAL.Descr + " (" + JOURNAL.Sub_Journal + ")" +
                 cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
       END.
       IF FIRST-OF(BRANCH.Br_Code) THEN DO:
          ASSIGN A = "3" + cTab + 
                 "Branch: " + BRANCH.Eng_Desc + " (" + BRANCH.Br_Code + ")" +
                 cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
       END.
       ASSIGN A = "4" + cTab + 
              PRODUCT.Prod_Desc + " (" + PRODUCT.Product + ")" +
              cTab + "0~t0~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetLicense MAIN-FRAME 
PROCEDURE SetLicense :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND FIRST SYSENV NO-LOCK NO-ERROR.
   ASSIGN A = "2" + cTab + 
              "Licensed to: " + SYSENV.Co_Name +
              cTab + "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   ASSIGN A = "2" + cTab + 
              "License no: " + STRING(SYSENV.Liscence_No,"XXXX-XXXX-XXXX-XXXX-XXXX-XXXX") +
              cTab + "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   ASSIGN A = "2" + cTab + 
              "Company PIN: " + TRIM(STRING(SYSENV.Co_PIN)) +
              cTab + "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   
   ASSIGN A = "2" + cTab + 
              "Short Name: " + SYSENV.Co_Short +
              cTab + "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   
   ASSIGN A = "2" + cTab + 
              "Application Language: " + ENTRY(INTEGER(SYSENV.App_language) + 1, "English,French,Arabic") +
              cTab + "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   FIND CURRENCY WHERE CURRENCY.Cur_Code = SYSENV.Base_Cur NO-LOCK NO-ERROR.
   ASSIGN A = "2" + cTab + 
              "Base Currency: " + SYSENV.Base_Cur + " - " + CURRENCY.Cur_Desc +
              cTab + "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   FIND CURRENCY WHERE CURRENCY.Cur_Code = SYSENV.Budget_Cur NO-LOCK NO-ERROR.
   ASSIGN A = "2" + cTab + 
              "Budget Currency: " + SYSENV.Budget_Cur + " - " + CURRENCY.Cur_Desc +
              cTab + "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   FIND CURRENCY WHERE CURRENCY.Cur_Code = SYSENV.USD_Cur NO-LOCK NO-ERROR.
   ASSIGN A = "2" + cTab + 
              "US Dollar Code: " + SYSENV.USD_Cur + " - " + CURRENCY.Cur_Desc +
              cTab + "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   ASSIGN A = "2" + cTab + 
              "Current Fiscal Year: " + STRING(SYSENV.Fiscal_Year,"9999") +
              cTab + "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetLoading MAIN-FRAME 
PROCEDURE SetLoading :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER cMsg AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   cMessage = "Loading " + cMsg + " ...".
   DISPLAY cMessage.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetLocalLocations MAIN-FRAME 
PROCEDURE SetLocalLocations :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iNo AS INT NO-UNDO.
DEF VAR iPrv AS INT NO-UNDO.
DEF VAR iLen AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   iNo = 6.
   FOR EACH LOCATION WHERE LOCATION.Loc_Code >= "1" NO-LOCK:
       iLen = LENGTH(TRIM(LOCATION.Loc_Code)).
       IF iPrv <> iLen THEN DO:
          IF iLen + 6 > iNo THEN 
             iNo = iNo + 1.
          ELSE
             iNo = MINIMUM(iLen + 6,9).
       END.
       iPrv = iLen.
       A = TRIM(STRING(iNo,">>>9")) + cTab + LOCATION.Latin_Name + " (" + LOCATION.Loc_Code + ")" + cTab + 
           (IF iLen < 6 
               THEN "2~t2~t~t"
               ELSE "17~t17~t~t") + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   END.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetLocations MAIN-FRAME 
PROCEDURE SetLocations :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN SetLoading ("Locations").
   A = "6" + cTab + "Local Geographical Map..." + cTab + "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   RUN SetLocalLocations.

   A = "6" + cTab + "World Geographical Map..." + cTab + "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   RUN SetWorldLocations.
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetModules MAIN-FRAME 
PROCEDURE SetModules :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR kk AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   RUN SetLoading("System Processes").
   ASSIGN A = "2" + cTab + 
              "System Processes..."  +
              cTab + "29~t29~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
      FOR EACH MODULES WHERE MODULES.Module_Status = 2 NO-LOCK
          BREAK BY MODULES.SysModule:
          IF FIRST-OF(MODULES.SysModule) THEN DO:
             ASSIGN LI_Work = INTEGER(SUBSTR(MODULES.SysModule,1,1)) + 1
                    LC_Work = STRING(LI_Work,"9") + "- " +
                              ENTRY(LI_Work,"General,Security Administration,Central File Management,General Accounting,Insurance Business Setup,Insurance Business Processes").
             ASSIGN A = "3" + cTab + 
                        LC_Work + 
                        cTab + "30~t30~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
          END.
          ASSIGN A = "4" + cTab + 
                     MODULES.Module_Desc + 
                      (IF GL_Develop
                          THEN (" (" + MODULES.Module + ")")
                          ELSE "") +
                     cTab + "24~t24~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          ASSIGN A = "5" + cTab + 
                     "Tasks..." +
                     cTab + "0~t1~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          FOR EACH ACCESS WHERE ACCESS.Module = MODULES.Module 
                            AND ACCESS.HideSecurity = FALSE NO-LOCK:
              ASSIGN A = "6" + cTab + 
                         ACCESS.Button_Desc +
                         cTab + "7~t7~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
              IF ACCESS.Units = "" THEN DO:
                 ASSIGN A = "7" + cTab + 
                            "Nobody" +
                            cTab + "8~t8~t~t" + "|||".
                 chCtrlFrame:TreeView4GL:addnodes( A ).
              END.  
              ELSE DO:
                 IF ACCESS.Units <> "*" THEN DO:
                    ASSIGN LI_Work = NUM-ENTRIES(ACCESS.Units)
                           LL_Work = (LOOKUP("*",ACCESS.Units) > 0)
                           LC_Work = (IF LL_Work 
                                         THEN "All Units Except..."
                                         ELSE "by Units...").
                    ASSIGN A = "7" + cTab + 
                               LC_Work + 
                               cTab + "8~t8~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                    DO kk = 1 TO LI_Work:
                       cEntry = ENTRY(kk, ACCESS.Units).
                       IF cEntry = "*" THEN NEXT.
                       IF SUBSTR(cEntry,1,1) = "!" THEN
                          cEntry = SUBSTR(cEntry,2).
                       FIND UNITS WHERE UNITS.Unit_ID = cEntry NO-LOCK NO-ERROR.
                       IF AVAILABLE UNITS THEN DO:
                          ASSIGN A = "8" + cTab + 
                                     UNITS.Unit_Name + " (" + cEntry + ")" + 
                                     cTab + "13~t13~t~t" + "|||".
                          chCtrlFrame:TreeView4GL:addnodes( A ).
                       END.
                    END.
                 END.
              END.

              IF ACCESS.Users = "" THEN DO:
                 ASSIGN A = "7" + cTab + 
                            "by Nobody" +
                            cTab + "8~t8~t~t" + "|||".
                 chCtrlFrame:TreeView4GL:addnodes( A ).
              END.  
              ELSE DO:
                 IF ACCESS.Users <> "*" THEN DO:
                    ASSIGN LI_Work = NUM-ENTRIES(ACCESS.Users)
                           LL_Work = (LOOKUP("*",ACCESS.Users) > 0) 
                           LC_Work = (IF LL_Work 
                                         THEN "All Users Except..."
                                         ELSE "by Users...").
                    ASSIGN A = "7" + cTab + 
                               LC_Work + 
                               cTab + "8~t8~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                    DO kk = 1 TO LI_Work:
                       cEntry = ENTRY(kk, ACCESS.Users).
                       IF cEntry = "*" THEN NEXT.
                       IF SUBSTR(cEntry,1,1) = "!" THEN
                          cEntry = SUBSTR(cEntry,2).
                       FIND USERS WHERE USERS.User_ID = cEntry NO-LOCK NO-ERROR.
                       IF AVAILABLE USERS THEN DO:
                          ASSIGN A = "8" + cTab + 
                                     USERS.User_Name + " (" + cEntry + ")" + 
                                     cTab + "6~t6~t~t" + "|||".
                          chCtrlFrame:TreeView4GL:addnodes( A ).
                       END.
                    END.
                 END.
              END.

          END.
      END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetParameters MAIN-FRAME 
PROCEDURE SetParameters :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN A = "2" + cTab + "Operational Parameters" + cTab + "18~t~t~t" + "|Hdr||"
          iNode = 2
          LL_InstallParam = no.
   chCtrlFrame:TreeView4GL:addnodes( A ).
   FOR EACH CODES WHERE CODES.Tbl_Name = "_SYSTEM.INI"
                    AND (CODES.Code_Status = TRUE OR GL_Develop) NO-LOCK
         BY CODES.Repl_With:
       IF CODES.Code BEGINS "_---" THEN DO:
          ASSIGN A = "2" + cTab + "Installation Parameters" + cTab + "18~t~t~t" + "|Hdr||"
                 iNode = 2.
          chCtrlFrame:TreeView4GL:addnodes( A ).
          LL_InstallParam = yes.
          NEXT.
       END.
       IF CODES.Eng_Short = "Hdr" THEN DO:
          ASSIGN A = "3" + cTab + ENTRY(1, CODES.Eng_Full,"=") + cTab + "2~t2~t~t" + CODES.Code + "|Hdr||"
                 iNode = 3.
          chCtrlFrame:TreeView4GL:addnodes( A ).
          NEXT.
       END.

       RUN SetParamSimpleNode.
       chCtrlFrame:TreeView4GL:addnodes( A ).
       IF CODES.Eng_Short = "CyT" THEN DO:
          ASSIGN LC_Work = ENTRY(2,CODES.Eng_Full,"=")
                 cCodes  = ENTRY(1,LC_Work,"|")
                 cValues = ENTRY(2,LC_Work,"|")
                 LI_Work = NUM-ENTRIES(cCodes)
                 cFormat = CODES.Arb_Short.
          DO j = 1 TO LI_Work:
             cEntry = ENTRY(j,cCodes).
             RUN SetParamTableNode.
             chCtrlFrame:TreeView4GL:addnodes( A ).
          END.
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetParamSimpleNode MAIN-FRAME 
PROCEDURE SetParamSimpleNode :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cVal AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF CODES.Arb_Short = "" OR
      CODES.Eng_Short = "Dat" THEN DO:
      cVal = ENTRY(2,CODES.Eng_Full,"=").
   END.
   ELSE DO:
       IF CODES.Eng_Short = "Int" OR
          CODES.Eng_Short = "Dec" THEN DO:
          cVal = TRIM(STRING(DECIMAL(ENTRY(2,CODES.Eng_Full,"=")),CODES.Arb_Short)).
       END.
       ELSE DO:
          cVal = TRIM(STRING(ENTRY(2,CODES.Eng_Full,"="),CODES.Arb_Short)).
       END.
   END.
   A = TRIM(STRING(iNode + 1)) + cTab +
       ENTRY(1,CODES.Eng_Full,"=") + " = " +
       (IF CODES.Eng_Short = "CyT" 
           THEN "[ ... ]" 
           ELSE cVal) + cTab +
       (IF CODES.Eng_Short = "CyT" 
           THEN "2~t2~t~t" 
           ELSE (IF LL_InstallParam
                    THEN "17~t17~t~t"
                    ELSE "13~t13~t~t")) + "|||".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetParamTableNode MAIN-FRAME 
PROCEDURE SetParamTableNode :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cDesc AS CHAR NO-UNDO.
DEF VAR cVal AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   FIND CURRENCY WHERE CURRENCY.Cur_Code = cEntry NO-LOCK NO-ERROR.
   ASSIGN cDesc = (IF NOT AVAILABLE CURRENCY
                      THEN ("C/Y: " + cEntry + " Not Found!")
                      ELSE (cEntry + " - " + CURRENCY.Cur_Desc + " (" + CURRENCY.Cur_Short + ")"))
          cVal  = (IF cFormat  = ""
                      THEN TRIM(STRING(DECIMAL(ENTRY(j,cValues))))
                      ELSE TRIM(STRING(DECIMAL(ENTRY(j,cValues)),cFormat)))
          A = TRIM(STRING(iNode + 2)) + cTab + 
              cDesc + " = " + cVal + cTab +
              (IF LL_InstallParam 
                  THEN "17~t17~t~t"
                  ELSE "13~t13~t~t") + "|||".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetPolicyStructure MAIN-FRAME 
PROCEDURE SetPolicyStructure :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   A = "5" + cTab + "An Insurance Policy Can be..." + cTab + "24~t24~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
     A = "6" + cTab + "An Individual Policy..." + cTab + "24~t24~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).
       A = "7" + cTab + "Can be..." + cTab + "24~t24~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "8" + cTab + "A Standalone Policy" + cTab + "24~t24~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "8" + cTab + "A Certificate of an Open-Cover Policy" + cTab + "24~t24~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "8" + cTab + "A Member of a Fleet Policy" + cTab + "24~t24~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "8" + cTab + "A Member of a Package Policy is..." + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
            A = "9" + cTab + "Either the Main Policy in the Package" + cTab + "0~t1~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
            A = "9" + cTab + "Or an Attached Policy to the Package" + cTab + "0~t1~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).

     A = "6" + cTab + "A Group Policy..." + cTab + "24~t24~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).
       A = "7" + cTab + "Belongs to a Group Scheme" + cTab + "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
       A = "7" + cTab + "Generates One or More Policies..." + cTab + "2~t2~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "8" + cTab + "Each Covering One Major Benefit..." + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
             A = "9" + cTab + "With Several Covers/Major Benefit..." + cTab + "2~t2~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
       A = "7" + cTab + "Defines Several Insurance Categories..." + cTab + "2~t2~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "8" + cTab + "Each Category Defines Insurance Covers Limits and Premiums" + cTab + "0~t1~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
       A = "7" + cTab + "Seggregates Members by Sub-Groups" + cTab + "2~t2~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "8" + cTab + "Each Sub-Group can have a Different Account No" + cTab + "0~t1~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
       A = "7" + cTab + "Have Members..." + cTab + "2~t2~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "8" + cTab + "Each Identified by a Certificate (or Card) no" + cTab + "13~t13~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "8" + cTab + "Each Linked to an Insurance Category" + cTab + "13~t13~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "8" + cTab + "Each Linked to a Sub-Group" + cTab + "13~t13~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "8" + cTab + "Each may have Special Limits and Substandards" + cTab + "13~t13~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "8" + cTab + "Each may Have Exclusions" + cTab + "13~t13~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "8" + cTab + "Each may have Several Dependants for Health Covers..." + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
            A = "9" + cTab + "Each Dependant may Have Exclusions" + cTab + "2~t2~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).

     A = "6" + cTab + "A Fleet Policy..." + cTab + "24~t24~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).
       A = "7" + cTab + "Follows Separate Issuing and Underwriting Strategies" + cTab + "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
       A = "7" + cTab + "Have a Data Entry Strategy Describing Inheritance" + cTab + "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
       A = "7" + cTab + "Links Several Individual Policies" + cTab + "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).

   A = "5" + cTab + "An Insurance Policy does have..." + cTab + "24~t24~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
     A = "6" + cTab + "10,000 Different Images (99 per Renewal Period and is Renewable 99 times)" + cTab + "24~t24~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).
     A = "7" + cTab + "Each Policy Image..." + cTab + "2~t2~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).
        A = "8" + cTab + "Points to One General Conditions Version" + cTab + "17~t17~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = "8" + cTab + "Describes its Particular Conditions Defining..." + cTab + "2~t2~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
           A = "9" + cTab + "The Period of Cover" + cTab + "13~t13~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           A = "9" + cTab + "Risks that are Covered" + cTab + "13~t13~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           A = "9" + cTab + "The Source of the Business and Acquisition Costs" + cTab + "13~t13~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           A = "9" + cTab + "A Possible SMART (Subject Matter Assured and Risks Table) Object" + cTab + "13~t13~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           A = "9" + cTab + "The Frequency, Mode of Payment and Discounts" + cTab + "13~t13~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           A = "9" + cTab + "Attached Documents..." + cTab + "2~t2~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
             A = "10" + cTab + "Special Conditions (Standard &/or User-Defined)" + cTab + "13~t13~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
             A = "10" + cTab + "Special Clauses (Standard &/or User-Defined)" + cTab + "13~t13~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
             A = "10" + cTab + "Exclusions (Standard &/or User-Defined)" + cTab + "13~t13~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
             A = "10" + cTab + "Beneficiaries (when Applicable)" + cTab + "13~t13~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
             A = "10" + cTab + "Amendment Notes" + cTab + "13~t13~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
             A = "10" + cTab + "Required Underwriting Documents" + cTab + "13~t13~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
             A = "10" + cTab + "Underwriting Notes" + cTab + "13~t13~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
             A = "10" + cTab + "Payment Notes" + cTab + "13~t13~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
             A = "10" + cTab + "Renewal Reminders" + cTab + "13~t13~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).

        A = "8" + cTab + "Generates..." + cTab + "2~t2~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
           A = "9" + cTab + "One or More Reinsurance Treaty Cessions" + cTab + "13~t13~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           A = "9" + cTab + "Facultative Cessions (when Applicable)" + cTab + "13~t13~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           A = "9" + cTab + "A Subscription Record" + cTab + "13~t13~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           A = "9" + cTab + "An Outstanding Premium Record" + cTab + "13~t13~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
           A = "9" + cTab + "Accounting Transactions" + cTab + "13~t13~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).

        A = "8" + cTab + "Could be Linked to One or More Claim..." + cTab + "2~t2~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
           A = "9" + cTab + "Each Claim Describes the..." + cTab + "2~t2~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
              A = "10" + cTab + "Incurred Event" + cTab + "13~t13~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
              A = "10" + cTab + "A Possible Link to a Catastrophy Event" + cTab + "13~t13~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
              A = "10" + cTab + "Required and Received Documents" + cTab + "13~t13~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
              A = "10" + cTab + "Claimed Amounts by Cover" + cTab + "13~t13~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
              A = "10" + cTab + "Reminder Notes for Follow-Up Management" + cTab + "13~t13~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
              A = "10" + cTab + "All Claim Amounts are maintained in..." + cTab + "2~t2~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
                A = "11" + cTab + "Policy Original Currency" + cTab + "13~t13~t~t" + "|||".
                chCtrlFrame:TreeView4GL:addnodes( A ).
                A = "11" + cTab + "Local Base Currency" + cTab + "13~t13~t~t" + "|||".
                chCtrlFrame:TreeView4GL:addnodes( A ).
                A = "11" + cTab + "System Budget Currency" + cTab + "13~t13~t~t" + "|||".
                chCtrlFrame:TreeView4GL:addnodes( A ).
              A = "10" + cTab + "Chronoligical Claim Transactions such as..." + cTab + "2~t2~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
                A = "11" + cTab + "Claim Evaluations" + cTab + "2~t2~t~t" + "|||".
                chCtrlFrame:TreeView4GL:addnodes( A ).
                    A = "12" + cTab + "Which may Generate..." + cTab + "2~t2~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                      A = "13" + cTab + "Treaty Cash Loss Transactions (when Applicable)" + cTab + "13~t13~t~t" + "|||".
                      chCtrlFrame:TreeView4GL:addnodes( A ).
                      A = "13" + cTab + "Loss Advices (when Applicable) for..." + cTab + "2~t2~t~t" + "|||".
                      chCtrlFrame:TreeView4GL:addnodes( A ).
                        A = "14" + cTab + "Treaties" + cTab + "13~t13~t~t" + "|||".
                        chCtrlFrame:TreeView4GL:addnodes( A ).
                        A = "14" + cTab + "Facultative Risk Carriers" + cTab + "13~t13~t~t" + "|||".
                        chCtrlFrame:TreeView4GL:addnodes( A ).
                        A = "14" + cTab + "Working Excess of Loss Treaties" + cTab + "13~t13~t~t" + "|||".
                        chCtrlFrame:TreeView4GL:addnodes( A ).
                        A = "14" + cTab + "Catastrophy Excess of Loss Treaties" + cTab + "13~t13~t~t" + "|||".
                        chCtrlFrame:TreeView4GL:addnodes( A ).
                A = "11" + cTab + "Operational Claim Transactions..." + cTab + "2~t2~t~t" + "|||".
                chCtrlFrame:TreeView4GL:addnodes( A ).
                  A = "12" + cTab + "Which are..." + cTab + "2~t2~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
                    A = "13" + cTab + "Claim Settlements" + cTab + "13~t13~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                    A = "13" + cTab + "Claim Fees Settlements (Expert/Surveyor and Legal)" + cTab + "13~t13~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                    A = "13" + cTab + "Claim Recoveries" + cTab + "13~t13~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                  A = "12" + cTab + "Will Generate..." + cTab + "2~t2~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
                    A = "13" + cTab + "Payable/Receivable Transactions" + cTab + "13~t13~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                    A = "13" + cTab + "Treaty Reinsurance Cessions" + cTab + "13~t13~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                    A = "13" + cTab + "Facultative Cessions (when Applicable)" + cTab + "13~t13~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProductDetails MAIN-FRAME 
PROCEDURE SetProductDetails :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iWork AS INT NO-UNDO.
DEF VAR iDays AS INT NO-UNDO.
DEF VAR ii AS INT NO-UNDO.
DEF VAR cFormat AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF PRODUCT.TestProduct THEN DO:
      A = TRIM(STRING(iNode + 2)) + cTab +
               "Product Still in Test Mode" + cTab +
               "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
   A = TRIM(STRING(iNode + 2)) + cTab +
            "Smart Product? " + STRING(LL_Smart,"Yes/No") + cTab +
            "13~t13~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   IF LL_Smart AND
      (PRODUCT.TemplateCode <> "") THEN DO:
      A = TRIM(STRING(iNode + 2)) + cTab +
          "Smart Template = " + PRODUCT.TemplateCode + cTab +
          "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Current Strategy# " + STRING(PRODUCT.Prod_Str,"9999") + cTab +
       "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   /* Status */
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Status: " + (IF PRODUCT.Prod_Scod = "X"
                        THEN "External"
                        ELSE (IF PRODUCT.Prod_Scod = "N"
                                 THEN "Normal"
                                 ELSE "Stopped")) + cTab +
       "13~t13~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).

   A = TRIM(STRING(iNode + 2)) + cTab +
       "Underwriting Currency: " + CURRENCY.Cur_Desc + " (" + PRODUCT.Cur_Code + ")" + cTab +
       "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).

   RUN lib\GetBrnch.p(PRODUCT.Br_Code, no, OUTPUT LC_Work).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Insurance Branch: " + LC_Work + " (" + PRODUCT.Br_Code + ")" + cTab +
       "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).

   RUN lib\GetADest.p(PRODUCT.Acc_Dest, no, OUTPUT LC_Work).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Accounting Destination: " + LC_Work + " (" + PRODUCT.Acc_Dest + ")" + cTab +
       "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).

   RUN lib\GetUnit.p(PRODUCT.Issue_Unit, no, OUTPUT LC_Work).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Issuing Unit: " + LC_Work + " (" + PRODUCT.Issue_Unit + ")" + cTab +
       "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).

   RUN lib\GetUnit.p(PRODUCT.Claim_Unit, no, OUTPUT LC_Work).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Claim Management Unit: " + LC_Work + " (" + PRODUCT.Claim_Unit + ")" + cTab +
       "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   
   RUN lib\GetPolGn.p(PRODUCT.PolGenerator, no, OUTPUT LC_Work).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Numbers Generator: " + LC_Work + " (" + PRODUCT.PolGenerator + ")" + cTab +
       "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).

   A = TRIM(STRING(iNode + 2)) + cTab +
       "Long Term Policy? " + STRING(PRODUCT.Long_Term, "Yes/No") + cTab +
       "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Open Cover? " + STRING(PRODUCT.Open_Cover, "Yes/No") + cTab +
       "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Whole Period? " + STRING(PRODUCT.WholePeriod, "Yes/No") + cTab +
       "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Multiple Risks? " + STRING(PRODUCT.Mutliple_Risks, "Yes/No") + cTab +
       "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Group Policy? " + STRING(PRODUCT.Group_Pol, "Yes/No") + cTab +
       "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Fleet Policy? " + STRING(PRODUCT.FleetPolicy, "Yes/No") + cTab +
       "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Package Product? " + STRING(PRODUCT.Package, "Yes/No") + cTab +
       "13~t13~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).

   IF PRODUCT.Ins_Person THEN DO:
      A = TRIM(STRING(iNode + 2)) + cTab +
          "Personal Insurance? Yes" + cTab +
          "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
        A = TRIM(STRING(iNode + 3)) + cTab +
            "Medical Data Required? " + STRING(PRODUCT.Medical_Data,"Yes/No") + cTab +
            "13~t13~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = TRIM(STRING(iNode + 3)) + cTab +
            "Compute Age on: " + 
               ENTRY(INTEGER(PRODUCT.AgeMode) + 1, "Nearest,Previous,Next") + " Birthday" + cTab +
            "13~t13~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = TRIM(STRING(iNode + 3)) + cTab +
            " - Minimum Entry Age: " + TRIM(STRING(PRODUCT.MinEntryAge, ">>9")) + cTab +
            "13~t13~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = TRIM(STRING(iNode + 3)) + cTab +
            " - Maximum Entry Age: " + TRIM(STRING(PRODUCT.MaxEntryAge, ">>9")) + cTab +
            "13~t13~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = TRIM(STRING(iNode + 3)) + cTab +
            " - Maximum Cover Age: " + TRIM(STRING(PRODUCT.MaxCoverAge, ">>9")) + cTab +
            "13~t13~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
   ELSE DO:
      A = TRIM(STRING(iNode + 2)) + cTab +
          "Personal Insurance? No" + cTab +
          "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
   FIND CODES WHERE CODES.Tbl_Name = "_SHORT-PERIODS"
                AND CODES.Code     = PRODUCT.Product NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      A = TRIM(STRING(iNode + 2)) + cTab +
          "Short Period Rule: None" + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
   ELSE DO:
      A = TRIM(STRING(iNode + 2)) + cTab +
          "Short Period Rule Expressed in: " + (IF LL_ShortPerDays THEN "#Days" ELSE "% of Net Premium") +
          cTab + "2~t2~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      cFormat = (IF LL_ShortPerDays THEN ">>9 days" ELSE ">>9 %").
        A = TRIM(STRING(iNode + 3)) + cTab +
            "For Issuing..." + cTab + "2~t2~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
          LI_Work = NUM-ENTRIES(CODES.Eng_Full).
          DO ii = 1 TO LI_Work:
             ASSIGN iDays = ii * 30
                    iWork = INTEGER(ENTRY(ii,CODES.Eng_Full)).
             A = TRIM(STRING(iNode + 4)) + cTab +
                 "Period <= " + STRING(iDays,">>9 days") + ": Apply " + STRING(iWork,cFormat) + cTab + "13~t13~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
          END.
        A = TRIM(STRING(iNode + 3)) + cTab +
            "For Cancelling..." + cTab + "2~t2~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
          LI_Work = NUM-ENTRIES(CODES.Frn_Full).
          DO ii = 1 TO LI_Work:
             ASSIGN iDays = ii * 30
                    iWork = INTEGER(ENTRY(ii,CODES.Frn_Full)).
             A = TRIM(STRING(iNode + 4)) + cTab +
                 "Period <= " + STRING(iDays,">>9 days") + ": Apply " + STRING(iWork,cFormat) + cTab + "13~t13~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
          END.

   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProductFields MAIN-FRAME 
PROCEDURE SetProductFields :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iLevel AS INT NO-UNDO.
DEF VAR nCovers AS INT NO-UNDO.
DEF VAR jj AS INT NO-UNDO.
DEF VAR A AS CHAR NO-UNDO.
DEF VAR B AS CHAR NO-UNDO.
DEF VAR C AS CHAR NO-UNDO.
DEF VAR iCurrentLevel AS INT NO-UNDO.
DEF VAR iUseLevel AS INT NO-UNDO.
DEF VAR iPrvLevel AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN iCurrentLevel = iLevel
          iPrvLevel = 0.
   FOR EACH PRODSMA  WHERE PRODSMA.Product = PRODUCT.Product
                       AND PRODSMA.Str_No = PRODSTR.Str_No NO-LOCK,
       EACH SMAFIELD WHERE SMAFIELD.FieldID = PRODSMA.FieldID NO-LOCK
       BY PRODSMA.FieldOrder:
       RUN SetLoading ("... Field: " + SMAFIELD.FieldID + " # " + TRIM(STRING(PRODSMA.FieldOrder))).
       iUseLevel = PRODSMA.FieldLevel.
       IF PRODSMA.FieldLevel > (iPrvLevel + 1) THEN
          ASSIGN iUseLevel = iPrvLevel + 1
                 iPrvLevel = iUseLevel.
       ELSE
          ASSIGN iPrvLevel = iUseLevel.
       iCurrentLevel = iLevel + iUseLevel + 1.
       B = TRIM(STRING(iCurrentLevel)) + cTab +
           SMAFIELD.EngLabel + cTab +
           (IF SMAFIELD.FieldType = "H"
               THEN "24~t24~t~t"
               ELSE "13~t13~t~t") + "|||".
       chCtrlFrame:TreeView4GL:addnodes( B ).
       
       IF PRODSMA.CoversList <> "" AND
          PRODSMA.CoversList <> ? THEN DO:
          nCovers = NUM-ENTRIES(PRODSMA.CoversList).
          IF nCovers > 0 THEN DO:
             B = TRIM(STRING(iCurrentLevel + 1)) + cTab +
                 "Covers..." + cTab +
                 "19~t20~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( B ).
             DO jj = 1 TO nCovers:
                FIND COVERAGE WHERE COVERAGE.Cover = ENTRY(jj,PRODSMA.CoversList) NO-LOCK NO-ERROR.
                IF AVAILABLE COVERAGE THEN DO:
                   C = TRIM(STRING(iCurrentLevel + 2)) + cTab +
                       COVERAGE.Eng_Desc + " (" + COVERAGE.Cover + ")" + cTab +
                       "5~t5~t~t" + "|||".
                   chCtrlFrame:TreeView4GL:addnodes( C ).
                END.
             END.
          END.
       END.

    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProfessions MAIN-FRAME 
PROCEDURE SetProfessions :
/*------------------------------------------------------------------------------
  Purpose:
------------------------------------------------------------------------------*/
DEF VAR iNo AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   RUN SetLoading("Professions").
   iNo = 5.
   FOR EACH PROFESSION NO-LOCK:
       IF iNo = 6 AND
          PROFESSION.ProfCateg THEN 
          iNo = 5.
       A = STRING(iNo,"9") + cTab + PROFESSION.Prof_Desc + " (" + TRIM(STRING(PROFESSION.Prof_Code)) + 
           (IF PROFESSION.ProfCateg THEN " - Category)" ELSE ")") +
            cTab + (IF iNo = 5 
                       THEN "2~t2~t~t" 
                       ELSE "13~t13~t~t") + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
       IF PROFESSION.ProfCateg THEN
          iNo = 6.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProtoTypes MAIN-FRAME 
PROCEDURE SetProtoTypes :
/*------------------------------------------------------------------------------
  Purpose:
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF CAN-FIND (FIRST CODES WHERE CODES.Tbl_Name = "_PROTOTYPES"
                              AND CODES.Code BEGINS PRODUCT.Product NO-LOCK) THEN DO:
      A = TRIM(STRING(iNode + 1)) + cTab +
          "Prototypes" + cTab +
          "0~t1~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      FOR EACH CODES WHERE CODES.Tbl_Name = "_PROTOTYPES"
                       AND CODES.Code BEGINS PRODUCT.Product NO-LOCK:
          A = TRIM(STRING(iNode + 2)) + cTab +
              CODES.Eng_Full + cTab +
              "24~t24~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
      END.
   END.
   ELSE DO:
      A = TRIM(STRING(iNode + 1)) + cTab +
          "Prototypes: None" + cTab +
          "0~t1~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetQxTables MAIN-FRAME 
PROCEDURE SetQxTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cWork AS CHAR NO-UNDO.
DEF VAR cCode AS CHAR NO-UNDO.
DEF VAR cDesc AS CHAR NO-UNDO.
DEF VAR lAge AS LOG NO-UNDO.
DEF VAR kk AS INT NO-UNDO.
DEF VAR ii AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN SetLoading ("Age Related Tables").
   A = "2" + cTab + "Age Related Tables..." + cTab + "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   FOR EACH QXTABLE NO-LOCK,
       EACH CODES WHERE CODES.Tbl_Name = "_QX-TABLES"
                    AND CODES.Code = QXTABLE.QXCode NO-LOCK
       BREAK BY QXTABLE.QXCode:
       IF FIRST-OF(QXTABLE.QXCode) THEN DO:
          A = "3" + cTab + CODES.Eng_Full + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
       END.
       A = "4" + cTab + QXTABLE.QXTblDesc + " (" +  QXTABLE.QXTable + ")" + cTab + "2~t2~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "5" + cTab + "Type: " + ENTRY(INTEGER(QXTABLE.QxType),"Yearly Rates,Level Term") + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "5" + cTab + "Minimum Age: " + TRIM(STRING(QXTABLE.QXMinAge,">>9")) + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "5" + cTab + "Maximum Age: " + TRIM(STRING(QXTABLE.QXPeriod,">>9")) + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "5" + cTab + "Gender: " + ENTRY(INTEGER(QXTABLE.QxGender),"Same for Both,Separate Rates") + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         IF QXTABLE.QxGender = "1" THEN DO:
            A = "5" + cTab + "Compute Female Rate by..." + cTab + "2~t2~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
                A = "6" + cTab + "Deviating Female Age by: " + TRIM(STRING(QXTABLE.QXFemaleAge,"->>9")) + " year(s)" + cTab + "13~t13~t~t" + "|||".
                chCtrlFrame:TreeView4GL:addnodes( A ).
                A = "6" + cTab + "Adjusting Rate by: " + TRIM(STRING(QXTABLE.QXFemaleLoading,"->>>,>>9.999<<")) + cTab + "13~t13~t~t" + "|||".
                chCtrlFrame:TreeView4GL:addnodes( A ).
         END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetRIPaths MAIN-FRAME 
PROCEDURE SetRIPaths :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR dPct AS DEC NO-UNDO.
DEF VAR dWork AS DEC NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH RIPATH NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.Cur_Code = RIPATH.Path_Cur NO-LOCK,
       EACH CLOFBUS OF RIPATH NO-LOCK
       BREAK BY RIPATH.Class_Code:
       IF FIRST-OF(RIPATH.Class_Code) THEN DO:
          RUN SetLoading("Reinsurance Paths of: " + CLOFBUS.Class_Desc).
          ASSIGN A = "2" + cTab + 
                 "Class: " + CLOFBUS.Class_Desc + " (" + CLOFBUS.Class_Code + ")" + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          nPaths = 0.
       END.
       nPaths = nPaths + 1.
       IF NOT LL_AllRIPaths AND
          nPaths > 1 THEN NEXT.
       A = "3" + cTab + RIPATH.Class_Code + "-" + STRING(RIPATH.Path_Seq, "999") + " - " + RIPATH.RIPathName +
           " (U/Year: " + STRING(RIPATH.Und_Year,"9999") + ")" + cTab + "0~t1~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "4" + cTab + "Details..." + cTab + "2~t2~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "5" + cTab + "Type: " + ENTRY(INTEGER(RIPATH.PathType),"Standalone,Header,Child") +
             (IF RIPATH.PathType = "3"
                 THEN " of: " + RIPATH.LinkClass + "-" + STRING(RIPATH.LinkSeq,"999")
                 ELSE " Path") +
             cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "5" + cTab + "Status? " + ENTRY(INTEGER(RIPATH.Path_Status) + 1,"Pending,Revised,Tentative,Locked,Controlled,Old Path,,,Closed") +
             cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "5" + cTab + "Active? " + STRING(RIPATH.ActivePath,"Yes/No") + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "5" + cTab + "Effective Date: " + STRING(RIPATH.Path_Date,"99/99/9999") + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "5" + cTab + "Underwriting Based? " + STRING(RIPATH.UY_Based,"Yes/No") + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "5" + cTab + "Allow Maximum Probable Loss Based Cessions? " + STRING(RIPATH.Use_MPL,"Yes/No") + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         A = "5" + cTab + "Cessions Premium: " + 
             (IF RIPATH.PremiumMode = "" THEN "Same as Issued" ELSE "Computed") + 
             cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         IF CAN-FIND(FIRST QXTABLE WHERE QXTABLE.QXTable = "_" + RIPATH.Class_Code + STRING(RIPATH.Path_Seq,"999") NO-LOCK) THEN DO:
            A = "5" + cTab + "Q(x) Tables..." + cTab + "2~t2~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
            FOR EACH QXTABLE WHERE QXTABLE.QXTable = "_" + RIPATH.Class_Code + STRING(RIPATH.Path_Seq,"999") NO-LOCK,
                EACH CODES WHERE CODES.Tbl_Name = QXTABLE.QXCode NO-LOCK:
                A = "6" + cTab + CODES.Eng_Full + ": " + QXTABLE.QXTblDesc + " (" +
                     "_" + RIPATH.Class_Code + STRING(RIPATH.Path_Seq,"999") + ")" +
                    cTab + "13~t13~t~t" + "|||".
                chCtrlFrame:TreeView4GL:addnodes( A ).
            END.
         END.
         IF CLOFBUS.EQRisks THEN DO:
            A = "5" + cTab + "Earthquake Control Level: " + ENTRY(INTEGER(RIPATH.EQLevel) + 1,"Country Wide,Mouhafazat,Caza,Region")  + 
                cTab + "2~t2~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
            IF CAN-FIND(FIRST RIEQLIM WHERE RIEQLIM.Class_Code = RIPATH.Class_Code
                                        AND RIEQLIM.Path_Seq = RIPATH.Path_Seq NO-LOCK) THEN DO:
               FIND FIRST EQXPOSUR WHERE EQXPOSUR.Class_Code = RIPATH.Class_Code
                                     AND EQXPOSUR.Path_Seq = RIPATH.Path_Seq NO-LOCK NO-ERROR.
               IF AVAILABLE EQXPOSUR THEN DO:
                  A = "6" + cTab + "Last time Controlled on: " + STRING(EQXPOSUR.RunDate,"99/99/9999") + cTab + "13~t13~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
               END.
               A = "6" + cTab + "Earthquake Limits in " + CURRENCY.Cur_Short + "..." + cTab + "2~t2~t~t" + "|||".
               chCtrlFrame:TreeView4GL:addnodes( A ).
               FOR EACH RIEQLIM WHERE RIEQLIM.Class_Code = RIPATH.Class_Code
                                  AND RIEQLIM.Path_Seq = RIPATH.Path_Seq NO-LOCK,
                   EACH LOCATION WHERE LOCATION.Loc_Code = RIEQLIM.Loc_Code NO-LOCK:
                   FIND EQXPOSUR WHERE EQXPOSUR.Class_Code = RIPATH.Class_Code
                                   AND EQXPOSUR.Path_Seq = RIPATH.Path_Seq
                                   AND EQXPOSUR.Loc_Code = RIEQLIM.Loc_Code NO-LOCK NO-ERROR.
                   A = "7" + cTab + RIEQLIM.Loc_Code + " - " + LOCATION.Latin_Name + ": " +
                       (IF RIEQLIM.EQLimit > 0 
                           THEN (TRIM(STRING(RIEQLIM.EQLimit,">>>,>>>,>>>,>>9")) + 
                                 " (Shield: " + TRIM(STRING(RIEQLIM.ShieldPct,">>9 %")) + ")")
                           ELSE "No Limit") + cTab +
                       (IF AVAILABLE EQXPOSUR THEN "2~t2~t~t" ELSE "13~t13~t~t") + "|||".
                   chCtrlFrame:TreeView4GL:addnodes( A ).
                   IF AVAILABLE EQXPOSUR AND
                      EQXPOSUR.NbrRisks > 0 THEN DO:
                      ASSIGN dPct = ROUND(EQXPOSUR.WrittenSoFar * 100 / RIEQLIM.EQLimit, 2)
                             dWork = MAXIMUM(0, RIEQLIM.EQLimit - EQXPOSUR.WrittenSoFar).
                      A = "8" + cTab + "Written So Far: " + TRIM(STRING(EQXPOSUR.NbrRisks,">>>,>>>,>>9")) + " Risks for: " +
                                       TRIM(STRING(EQXPOSUR.WrittenSoFar,">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short +
                                       " (" + TRIM(STRING(dPct,">>>,>>9.99%")) + " of Limit)" +
                          cTab + "2~t2~t~t" + "|||".
                      chCtrlFrame:TreeView4GL:addnodes( A ).
                         dPct = ROUND(EQXPOSUR.TreatyShare * 100 / EQXPOSUR.WrittenSoFar, 2).
                         A = "9" + cTab + "R/I Path Share: " + TRIM(STRING(EQXPOSUR.TTYNbrRisks,">>>,>>>,>>9")) + " Risks for: " +
                                          TRIM(STRING(EQXPOSUR.TreatyShare,">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short + 
                                          " (" + TRIM(STRING(dPct,">>>,>>9.99%")) + " of Total Written)" +
                             cTab + "13~t13~t~t" + "|||".
                         chCtrlFrame:TreeView4GL:addnodes( A ).
                         dPct = ROUND(EQXPOSUR.FacShare * 100 / EQXPOSUR.WrittenSoFar, 2).
                         A = "9" + cTab + "Facultative: " + TRIM(STRING(EQXPOSUR.FacNbrRisks,">>>,>>>,>>9")) + " Risks for: " +
                                          TRIM(STRING(EQXPOSUR.FacShare,">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short +
                                          " (" + TRIM(STRING(dPct,">>>,>>9.99%")) + " of Total Written)" + 
                             cTab + "13~t13~t~t" + "|||".
                         chCtrlFrame:TreeView4GL:addnodes( A ).
                      dPct = ROUND(dWork * 100 / RIEQLIM.EQLimit, 2).
                      A = "8" + cTab + "Remaining: " + 
                          (IF dWork = 0 
                              THEN "No More"
                              ELSE (TRIM(STRING(dWork,">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short + " (" + TRIM(STRING(dPct,">>9.99%")) + " of Limit)")) +
                          cTab + "13~t13~t~t" + "|||".
                      chCtrlFrame:TreeView4GL:addnodes( A ).
                   END.  
               END.
            END.
            ELSE DO:
               A = "6" + cTab + "Earthquake Limits: Not Defined" + ENTRY(INTEGER(RIPATH.EQLevel) + 1,"Country Wide,Mouhafazat,Caza,Region")  + 
                   cTab + "13~t13~t~t" + "|||".
               chCtrlFrame:TreeView4GL:addnodes( A ).
            END.
         END.
       
       IF NOT RIPATH.Quota_Share THEN DO:
          A = "4" + cTab + "Proportional Treaties: None " + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          A = "4" + cTab + "For Accepted Business Use: " + TRIM(STRING(RIPATH.QS_AccBus,">>9.99 %")) +
              "of Our Retention Limits: " + cTab + "13~t13~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
       END.
       ELSE DO:
          ASSIGN A = "4" + cTab + "Proportional Treaties... " + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
            ASSIGN A = "5" + cTab + "Quota-Share? " + STRING(RIPATH.Quota_Share,"Yes/No") + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
            A = "5" + cTab + "For Accepted Business Use " + TRIM(STRING(RIPATH.QS_AccBus,">>9.99 %")) +
                " of Quota-Share Limits" + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
            IF RIPATH.Surplus[1] + RIPATH.Surplus[2] + RIPATH.Surplus[3] = 0 THEN DO:
               ASSIGN A = "5" + cTab + "Surplus: None" + cTab + "2~t2~t~t" + "|||".
               chCtrlFrame:TreeView4GL:addnodes( A ).
            END.
            ELSE DO:
               ASSIGN A = "5" + cTab + "Surplus..." + cTab + "2~t2~t~t" + "|||".
               chCtrlFrame:TreeView4GL:addnodes( A ).
            END.
            DO kk = 1 TO 3:
               IF RIPATH.Surplus[kk] > 0 THEN DO:
                  ASSIGN A = "6" + cTab + ENTRY(kk,"1st,2nd,3rd") + " Surplus: " + TRIM(STRING(RIPATH.Surplus[kk],">>>,>>9")) + " Lines" + cTab + "13~t13~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
               END.
            END.
            IF NOT (RIPATH.Facob_Mode[1] OR RIPATH.Facob_Mode[2] OR RIPATH.Facob_Mode[3]) THEN DO:
               A = "5" + cTab + "FACOB: None" + cTab + "2~t2~t~t" + "|||".
               chCtrlFrame:TreeView4GL:addnodes( A ).
            END.
            ELSE DO:
               A = "5" + cTab + "FACOB..." + cTab + "2~t2~t~t" + "|||".
               chCtrlFrame:TreeView4GL:addnodes( A ).
            END.
            DO kk = 1 TO 3:
               IF RIPATH.Facob_Mode[kk] THEN DO:
                  ASSIGN A = "6" + cTab + "FACOB " + ENTRY(kk,"1st,2nd,3rd") + " Layer: " +
                             (IF RIPATH.FacOB_Lines[kk] > 0 
                                 THEN (TRIM(STRING(RIPATH.Facob_Lines[kk],">>>,>>9")) + " Lines")
                                 ELSE "Limit /Risk Category") + ", on Cession: " + 
                             ENTRY(INTEGER(RIPATH.Facob_Type[kk]),"Get OK,Inform,Proceed") +
                             cTab + "13~t13~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
               END.
            END.
            IF RIPATH.CashLoss = ? OR
               RIPATH.CashLoss = 0 THEN 
               LC_Work = "None".
            ELSE 
               LC_Work = TRIM(STRING(RIPATH.CashLoss,">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short.
            A = "5" + cTab + "Cash Loss: " + LC_Work + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
            IF RIPATH.Loss_Advice = ? OR
               RIPATH.Loss_Advice = 0 THEN
               LC_Work = "None".
            ELSE
               LC_Work = TRIM(STRING(RIPATH.Loss_Advice,">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short.
            A = "5" + cTab + "Loss Advice: " + LC_Work + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
       END.   
       RUN SetRIPaths2.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetRIPaths2 MAIN-FRAME 
PROCEDURE SetRIPaths2 :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
       IF RIPATH.CXoLPriority + RIPATH.WXoLPriority + RIPATH.SLMinLR = 0 THEN DO:
          A = "4" + cTab + "Non-Proportional Treaties: None" + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
       END.
       ELSE DO:
          ASSIGN A = "4" + cTab + "Non-Proportional Treaties..." + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).

          dPrvLimit = RIPATH.WXoLPriority.
          IF RIPATH.WXoLimit[1] + RIPATH.WXoLimit[2] + RIPATH.WXoLimit[3] > 0 THEN DO:
             A = "5" + cTab + "Working Excess of Loss..."  + cTab + "2~t2~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
             DO kk = 1 TO 3:
                IF RIPATH.WXoLimit[kk] > 0 THEN DO:
                   A = "6" + cTab + ENTRY(kk,"1st,2nd,3rd") + 
                       " Layer Liability: " + TRIM(STRING(RIPATH.WXoLimit[kk],">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short +
                       " in Excess of: " + TRIM(STRING(dPrvLimit,">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short + cTab + "13~t13~t~t" + "|||".
                   chCtrlFrame:TreeView4GL:addnodes( A ).
                   dPrvLimit = dPrvLimit + RIPATH.WXoLimit[kk].
                END.
             END.
          END.
          dPrvLimit = RIPATH.CXoLPriority.
          IF RIPATH.CXoLimit[1] + RIPATH.CXoLimit[2] + RIPATH.CXoLimit[3] > 0 THEN DO:
             A = "5" + cTab + "Catastrophy Excess of Loss..." + cTab + "2~t2~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
             DO kk = 1 TO 3:
                IF RIPATH.CXoLimit[kk] > 0 THEN DO:
                   A = "6" + cTab + ENTRY(kk,"1st,2nd,3rd") + 
                       " Layer Liability: " + TRIM(STRING(RIPATH.CXoLimit[kk],">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short +
                       " in Excess of: " + TRIM(STRING(dPrvLimit,">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short + cTab + "13~t13~t~t" + "|||".
                   chCtrlFrame:TreeView4GL:addnodes( A ).
                   dPrvLimit = dPrvLimit + RIPATH.CXoLimit[kk].
                END.
             END.
          END.
          dPrvLimit = RIPATH.SLMinLR.
          IF RIPATH.SLMaxLR[1] + RIPATH.SLMaxLR[2] + RIPATH.SLMaxLR[3] > 0 THEN DO:
             A = "5" + cTab + "Stop Loss..." + cTab + "2~t2~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
             DO kk = 1 TO 3:
                IF RIPATH.SLMaxLR[kk] > 0 THEN DO:
                   A = "6" + cTab + ENTRY(kk,"1st,2nd,3rd") +
                       " Layer Loss Ratio: " + TRIM(STRING(RIPATH.SLMaxLR[kk],">>>,>>9 %")) +
                       " in Excess of: " + TRIM(STRING(dPrvLimit,">>>,>>9 %")) + cTab + "13~t13~t~t" + "|||".
                   chCtrlFrame:TreeView4GL:addnodes( A ).
                   dPrvLimit = dPrvLimit + RIPATH.SLMaxLR[kk].
                END.
             END.
          END.
       END.
          
       A = "4" + cTab + "Treaty Risk Categories..."  + cTab + "2~t2~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
          FOR EACH RIPTHRSK WHERE RIPTHRSK.Class_Code = RIPATH.Class_Code
                              AND RIPTHRSK.Path_Seq = RIPATH.Path_Seq NO-LOCK:
              A = "5" + cTab + RIPTHRSK.Descr + " (" + RIPTHRSK.Risk_ID + ")" + cTab + "32~t32~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
              A = "6" + cTab + "Limits..." + cTab + "2~t2~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
                 A = "7" + cTab + 
                     (IF RIPATH.Quota_Share
                         THEN "Quota-Share Limit: " 
                         ELSE "Own Retention Limit: ") + 
                     TRIM(STRING(RIPTHRSK.QS_Limit,">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short + cTab + "13~t13~t~t" + "|||".
                 chCtrlFrame:TreeView4GL:addnodes( A ).
                 IF RIPATH.Quota_Share THEN DO:
                    A = "7" + cTab + "Minimum Quota-Share Cession: " + 
                        (IF RIPTHRSK.QS_Min = 0 
                            THEN "None"
                            ELSE TRIM(STRING(RIPTHRSK.QS_Min,">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short) + cTab + "13~t13~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                    A = "7" + cTab + "Quota-Share Fill Percentage: " +
                        (IF RIPTHRSK.QSFillPct = 0 
                            THEN "Not Applicable"
                            ELSE TRIM(STRING(RIPTHRSK.QSFillPct,">>9.99 %"))) + cTab + "13~t13~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                    A = "7" + cTab + "Quota-Share Cession Corridor: " +
                        (IF RIPTHRSK.Corridor = 0 
                            THEN "None"                                  
                            ELSE TRIM(STRING(RIPTHRSK.Corridor,">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short) + cTab + "13~t13~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                 END.
                 dPrvLimit = RIPTHRSK.QS_Limit.
                 DO kk = 1 TO 6:
                    IF RIPTHRSK.Limit[kk] = 0 AND
                       NOT RIPTHRSK.Excluded[kk] THEN NEXT.
                    ASSIGN dPrvLimit = dPrvLimit + RIPTHRSK.Limit[kk]
                           LC_Work = ENTRY(kk,"Surplus 1,Surplus 2,Surplus 3,FACOB 1,FACOB 2,FACOB 3") + " Limit: " +
                                     (IF RIPTHRSK.Excluded[kk]
                                         THEN "Excluded"
                                         ELSE TRIM(STRING(RIPTHRSK.Limit[kk],">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short).
                    A = "7" + cTab + LC_Work + cTab + "13~t13~t~t" + "|||".
                    chCtrlFrame:TreeView4GL:addnodes( A ).
                 END.
                 A = "7" + cTab + "Total Capacity: " + 
                     TRIM(STRING(dPrvLimit,">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short +
                     cTab + "17~t17~t~t" + "|||".
                 chCtrlFrame:TreeView4GL:addnodes( A ).

              A = "6" + cTab + "Risks Mapping..." + cTab + "2~t2~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
              FOR EACH RICOBRSK WHERE RICOBRSK.Class_Code = RIPATH.Class_Code
                                  AND RICOBRSK.Path_Seq = RIPATH.Path_Seq
                                  AND RICOBRSK.Risk_ID = RIPTHRSK.Risk_ID NO-LOCK,
                  EACH COBRISK WHERE COBRISK.Class_Code = RIPATH.Class_Code
                                 AND COBRISK.Risk_No = RICOBRSK.Risk_No NO-LOCK:
                  A = "7" + cTab + COBRISK.Risk_Name + " (" + STRING(RICOBRSK.Risk_No,"9999") + ")" + cTab + "13~t13~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
              END.
          END.

          ASSIGN A = "4" + cTab + "Treaties..." + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          FOR EACH T-TMP:
              DELETE T-TMP.
          END.
          FOR EACH TREATY WHERE TREATY.Class_Code = RIPATH.Class_Code
                            AND TREATY.Path_Seq = RIPATH.Path_Seq NO-LOCK
              BREAK BY TREATY.Type:
              IF FIRST-OF (TREATY.Type) THEN DO:
                 CASE TREATY.Type:
                      WHEN "QS" THEN LC_Work = "1- Quota-Share".
                      WHEN "OR" THEN LC_Work = "1- Own Retention".
                      WHEN "S1" THEN LC_Work = "2- Surplus 1".
                      WHEN "S2" THEN LC_Work = "2- Surplus 2".
                      WHEN "S3" THEN LC_Work = "2- Surplus 3".
                      WHEN "F1" THEN LC_Work = "3- FACOB 1".
                      WHEN "F2" THEN LC_Work = "3- FACOB 2".
                      WHEN "F3" THEN LC_Work = "3- FACOB 3".
                      WHEN "W1" THEN LC_Work = "4- Working Excess of Loss Layer 1".
                      WHEN "W2" THEN LC_Work = "4- Working Excess of Loss Layer 2".
                      WHEN "W3" THEN LC_Work = "4- Working Excess of Loss Layer 3".
                      WHEN "C1" THEN LC_Work = "5- Catastrophy Excess of Loss Layer 1".
                      WHEN "C2" THEN LC_Work = "5- Catastrophy Excess of Loss Layer 2".
                      WHEN "C3" THEN LC_Work = "5- Catastrophy Excess of Loss Layer 3".
                      WHEN "L1" THEN LC_Work = "6- Stop Loss Layer 1".
                      WHEN "L2" THEN LC_Work = "6- Stop Loss Layer 2".
                      WHEN "L3" THEN LC_Work = "6- Stop Loss Layer 3".
                 END CASE.
                 CREATE T-TMP.
                 ASSIGN T-TMP.Work = LC_Work
                        T-TMP.Code = TREATY.Type.
              END.
          END.
          FOR EACH T-TMP NO-LOCK:
              A = "5" + cTab + SUBSTR(T-TMP.Work,3) + cTab + "24~t24~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
              IF RIPATH.Nbr_Acc > 1 THEN DO:
                 A = "6" + cTab + "Accounts..." + cTab + "2~t2~t~t" + "|||".
                 chCtrlFrame:TreeView4GL:addnodes( A ).
              END.
              FOR EACH TREATY WHERE TREATY.Class_Code = RIPATH.Class_Code
                                AND TREATY.Path_Seq = RIPATH.Path_Seq 
                                AND TREATY.Type = T-TMP.Code NO-LOCK
                  BREAK BY TREATY.Acc_Seq:
                  IF FIRST-OF(TREATY.Acc_Seq) THEN DO:
                     A = (IF RIPATH.Nbr_Acc = 1 THEN "6" ELSE "7") + cTab + 
                         "Account no: " + STRING(TREATY.Acc_Seq,"9") +
                         " - Reference: " + TREATY.Reference + cTab + "0~t1~t~t" + "|||".
                     chCtrlFrame:TreeView4GL:addnodes( A ).
                  END.
                  /* Treaty Account Details */
                  RUN SetTTYAccount.
              END.

              A = "6" + cTab + "Securities..." + cTab + "2~t2~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
              FOR EACH TTYSECUR WHERE TTYSECUR.Class_Code = RIPATH.Class_Code
                                  AND TTYSECUR.Path_Seq = RIPATH.Path_Seq
                                  AND TTYSECUR.Type = T-TMP.Code NO-LOCK,
                  EACH PERSONS WHERE PERSONS.PIN = TTYSECUR.PIN NO-LOCK
                    BY TTYSECUR.Sec_Share DESCENDING:
                  A = "7" + cTab + TRIM(STRING(TTYSECUR.Sec_Share,">>9.99 %")) +
                      " - " + PERSONS.FirstName + " (Ref: " + TTYSECUR.Sec_Refer + ")" + cTab + "13~t13~t~t" + "|||".
                  chCtrlFrame:TreeView4GL:addnodes( A ).
              END.
          END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetSecurity MAIN-FRAME 
PROCEDURE SetSecurity :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN SetAgencies.
   RUN SetUnits.
   RUN SetUsers.
   RUN SetModules.
   /*
   RUN SetClaimGrill.
   RUN HospManagers.
   */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetSmartTemplate MAIN-FRAME 
PROCEDURE SetSmartTemplate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_LIST AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH C-CODES WHERE C-CODES.Tbl_Name = PC_ProdKey
                      AND C-CODES.Code_Status NO-LOCK
         BY C-CODES.Frn_Short:
       CASE C-CODES.Repl_With:
            WHEN "Loading"    THEN ASSIGN LC_Format = "->>9.99 %".
            WHEN "Rate %"     THEN ASSIGN LC_Format = ">>9.99 %".
            WHEN "Rate/mil"   THEN ASSIGN LC_Format = ">>9.999/mil".
            WHEN "Premium"    THEN ASSIGN LC_Format = ">>>,>>9".
            WHEN "Amount/Nbr" THEN ASSIGN LC_Format = ">>>,>>>,>>9".
            OTHERWISE              ASSIGN LC_Format = C-CODES.Eng_Short.
       END CASE.
       A = TRIM(STRING(iNode + 4)) + cTab +
           C-CODES.Eng_Full + cTab +
           "24~t24~t~t" + 
           C-CODES.Repl_With + "|" + SUBSTR(C-CODES.Code,1,3) + "|" +
           LC_Format + "|". 
       chCtrlFrame:TreeView4GL:addnodes( A ).
       LC_Section = SUBSTR(C-CODES.Code,1,3).
       FOR EACH B-CODES WHERE B-CODES.Tbl_Name = PC_ProdKey
                          AND B-CODES.Code BEGINS LC_Section
                          AND B-CODES.Code_Status = no NO-LOCK:

           FIND B-MVISTR WHERE B-MVISTR.Tbl_Name = LC_StrKey 
                           AND B-MVISTR.Code     = LC_Section NO-LOCK NO-ERROR.
           IF AVAILABLE B-MVISTR THEN DO:
              ASSIGN LC_List = B-MVISTR.Eng_Full.
           END.
           ELSE DO:
              NEXT.
           END.

           A = TRIM(STRING(iNode + 5)) + cTab +
               B-CODES.Eng_Full + " = " + 
               (TRIM((IF B-CODES.Repl_With = "" 
                         THEN (STRING(DECIMAL(ENTRY(LOOKUP ("\" + SUBSTR(B-CODES.Code,5,5),LC_List) + 1, LC_List)), LC_Format)) 
                         ELSE IF B-CODES.Repl_With = "D" 
                              THEN (STRING(DECIMAL(ENTRY(LOOKUP ("\" + SUBSTR(B-CODES.Code,5,5),LC_List) + 1, LC_List)), B-CODES.Eng_Short)) 
                              ELSE (ENTRY(LOOKUP ("\" + SUBSTR(B-CODES.Code,5,5),LC_List) + 1, LC_List))))) + cTab +
               "13~t13~t~t" + 
               C-CODES.Repl_With + "|" + SUBSTR(C-CODES.Code,1,3) + "|" +
               LC_Format + "|" NO-ERROR.
           IF NOT ERROR-STATUS:ERROR THEN
              chCtrlFrame:TreeView4GL:addnodes( A ).
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetStrategyDetails MAIN-FRAME 
PROCEDURE SetStrategyDetails :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   A = TRIM(STRING(iNode + 3)) + cTab +
       "Details..." + cTab +
       "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   
   A = TRIM(STRING(iNode + 4)) + cTab +
       "Charges: " + TRIM(STRING(PRODSTR.Charges_Pct,">>>9.99 %")) + cTab +
       "13~t13~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 4)) + cTab +
       "New Business Policy Cost: " + TRIM(STRING(PRODSTR.LC_Cost_NB,">>>,>>>,>>9.99<")) + " in Local Currency" + cTab +
       "13~t13~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).   
   A = TRIM(STRING(iNode + 4)) + cTab +
       "Amendment Policy Cost: " + TRIM(STRING(PRODSTR.LC_Cost_End,">>>,>>>,>>9.99<")) + " in Local Currency" + cTab +
       "13~t13~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 4)) + cTab +
       "Discount Allowed: " + STRING(PRODSTR.Allow_Discount,"Yes/No") + cTab +
       "13~t13~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 4)) + cTab +
       "Payable Commissions..." + cTab +
       "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
        A = TRIM(STRING(iNode + 5)) + cTab +
            "First Year: " + TRIM(STRING(PRODSTR.Com1_Rate,">>,>>9.99 %")) + cTab +
            "13~t13~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        IF PRODSTR.Com2_Rate > 0 THEN DO:
           A = TRIM(STRING(iNode + 5)) + cTab +
               "Then: " + TRIM(STRING(PRODSTR.Com2_Rate,">>,>>9.99 %")) + 
                       " For: " + TRIM(STRING(PRODSTR.Com2_Period,">9 Years")) + cTab +
               "13~t13~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
        END.
        IF PRODSTR.Com3_Rate > 0 THEN DO:
           A = TRIM(STRING(iNode + 5)) + cTab +
               "Then: " + TRIM(STRING(PRODSTR.Com3_Rate,">>,>>9.99 %")) + 
                       " For: " + TRIM(STRING(PRODSTR.Com3_Period,">9 Years")) + cTab +
               "13~t13~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
        END.
        A = TRIM(STRING(iNode + 5)) + cTab +
            "Overriding Pyramid: " + PRODSTR.Pyr_ID + " (" +
               TRIM(STRING(PRODSTR.Ovrd_Mode,"Applicable/Not Applicable")) +
               (IF PRODSTR.Ovrd_Mode 
                   THEN (IF PRODSTR.Ovrd_Period = 0 
                            THEN " Always)"
                            ELSE (" Over: " + TRIM(STRING(PRODSTR.Ovrd_Period)) + " Year(s) )"))
                   ELSE "") + cTab +
            "13~t13~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).

   A = TRIM(STRING(iNode + 4)) + cTab +
       "Acceptable Frequencies: " + PRODSTR.Frq_List + cTab +
       "13~t13~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   RUN lib\GetFull.p("FRQCHG", STRING(PRODSTR.Frq_Strategy, "999"),
                      GC_Language, no, OUTPUT LC_Work).
   A = TRIM(STRING(iNode + 4)) + cTab +
       "Frequency Loading: " + LC_Work + cTab +
       "13~t13~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).

   RUN lib\GetTaxRl.p ("S", PRODSTR.Stamp_RegNo, no, OUTPUT LC_Work).
   A = TRIM(STRING(iNode + 4)) + cTab +
       "Proportional Stamps: " + LC_Work + cTab +
       "13~t13~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   
   RUN lib\GetTaxRl.p ("T", PRODSTR.Tax_RegNo, no, OUTPUT LC_Work).
   A = TRIM(STRING(iNode + 4)) + cTab +
       "Taxes: " + LC_Work + cTab +
       "13~t13~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   
   A = TRIM(STRING(iNode + 4)) + cTab +
       "Minimum Premium: " + 
         (IF PRODSTR.MinPremium = 0 
             THEN "Not Applicable"
             ELSE (TRIM(STRING(PRODSTR.MinPremium,">>>,>>>,>>>,>>9")) + " " + cCurDesc)) + cTab +
       "13~t13~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetStructure MAIN-FRAME 
PROCEDURE SetStructure :
/*------------------------------------------------------------------------------
  Purpose:
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   chCtrlFrame:TreeView4GL:TreeRefresh = false.
   chCtrlFrame:TreeView4GL:Clear().
   ASSIGN A = "0" + cTab + "Insurance Management System" +  
              "                    " +
              cCopyright + cTab + "27~t27~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).

     ASSIGN A = "1" + cTab + "License" + cTab + "25~t25~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).
     IF LL_License THEN RUN SetLicense.

     ASSIGN A = "1" + cTab + "System Parameters" + cTab + "25~t25~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).
     IF LL_SysParam THEN RUN SetParameters.
    
     ASSIGN A = "1" + cTab + "System Security" + cTab + "25~t25~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).
     IF LL_Security THEN RUN SetSecurity.
     
     ASSIGN A = "1" + cTab + "System Entities" + cTab + "25~t25~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).
     IF LL_Entities THEN RUN SetEntities.

     ASSIGN A = "1" + cTab + "System Codes" + cTab + "25~t25~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).
     IF LL_SystemTables THEN RUN SetSystemCodes.

     ASSIGN A = "1" + cTab + "Insurance Branches" + cTab + "25~t25~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).
     IF LL_Branches THEN RUN SetBranches.
     
     ASSIGN A = "1" + cTab + "Subscription Journals" + cTab + "25~t25~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).
     IF LL_Journals THEN RUN SetJournals.
     
     ASSIGN A = "1" + cTab + "Accounting Destinations" + cTab + "25~t25~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).
     IF LL_AccDest THEN RUN SetAccDest.
     
     ASSIGN A = "1" + cTab + "Insurance Covers" + cTab + "25~t25~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).
     IF LL_Covers THEN RUN SetInsuranceCovers.
     
     ASSIGN A = "1" + cTab + "Classes of Business" + cTab + "25~t25~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).     
     IF LL_Classes THEN RUN SetClOfBus.

     ASSIGN A = "1" + cTab + "Commissions Pyramid" + cTab + "25~t25~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).     
     IF LL_Pyramid THEN RUN SetComPyramid.
     
     ASSIGN A = "1" + cTab + "Documents Requirements" + cTab + "25~t25~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).     
     IF LL_UWReq THEN RUN SetDocReq.

     ASSIGN A = "1" + cTab + "Age Related Tables" + cTab + "25~t25~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).     
     IF LL_AgeRates THEN RUN SetQxTables.
     
     ASSIGN A = "1" + cTab + "Reinsurance Paths" + cTab + "25~t25~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ).
     IF LL_RIPaths THEN RUN SetRIPaths.
     
     ASSIGN A = "1" + cTab + "Insurance Products" + cTab + "25~t25~t~t" + "|||".
     chCtrlFrame:TreeView4GL:addnodes( A ). /* #7 */

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetSystemCodes MAIN-FRAME 
PROCEDURE SetSystemCodes :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR nNbr AS INT NO-UNDO.
DEF VAR ii AS INT NO-UNDO.
DEF VAR cWork AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN SetLoading("System Codes").
   A = "2" + cTab + "System Codification..." + cTab + "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   FOR EACH TABLES WHERE TABLES.Tbl_Name < "_" NO-LOCK:
       A = "3" + cTab + TABLES.Tbl_Desc +
           (IF TABLES.Modifiable THEN "" ELSE " (NOT Modifiable)") + cTab +
           (IF LL_TablesDetails
               THEN "2~t2~t~t"
               ELSE (IF TABLES.Modifiable
                        THEN "13~t13~t~t" 
                        ELSE "17~t17~t~t")) + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
       nNbr = 0.
       IF LL_TablesDetails THEN DO:
          FOR EACH CODES WHERE CODES.Tbl_Name = TABLES.Tbl_Name NO-LOCK:
              IF nNbr = 9 THEN DO:
                 ASSIGN A = "4" + cTab + 
                            "more exist..." + 
                            cTab + "17~t17~t~t" + "|||".
                 chCtrlFrame:TreeView4GL:addnodes( A ).
                 LEAVE.
              END.
              ASSIGN A = "4" + cTab + 
                         CODES.Eng_Full + " (" + CODES.Code + ")" +
                         cTab + 
                         (IF TABLES.Modifiable
                             THEN "13~t13~t~t" 
                             ELSE "17~t17~t~t") + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
              nNbr = nNbr + 1.
          END.
       END.
   END.
   A = "2" + cTab + "Other System Tables..." + cTab + "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   LI_Work = NUM-ENTRIES(cSystemTables).
   DO ii = 1 TO LI_Work:
       FIND TABLES WHERE TABLES.Tbl_Name = ENTRY(ii,cSystemTables) NO-LOCK NO-ERROR.
       LC_Work = (IF AVAILABLE TABLES THEN TABLES.Tbl_Desc ELSE ("Table: " + ENTRY(ii,cSystemTables) + "!Found")).
       A = "3" + cTab + LC_Work + cTab + "2~t2~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
       IF LL_TablesDetails THEN DO:
          FOR EACH CODES WHERE CODES.Tbl_Name = TABLES.Tbl_Name NO-LOCK:
              A = "4" + cTab + CODES.Eng_Full + " (" + CODES.Code + ")" + cTab + "17~t17~t~t" + "|||".
              chCtrlFrame:TreeView4GL:addnodes( A ).
          END.
       END.
   END.

   IF GL_Develop THEN DO:
      A = "2" + cTab + "Deployment System Tables..." + cTab + "2~t2~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      LI_Work = NUM-ENTRIES(cHiddenTables).
      DO ii = 1 TO LI_Work:
          FIND TABLES WHERE TABLES.Tbl_Name = ENTRY(ii,cHiddenTables) NO-LOCK NO-ERROR.
          LC_Work = (IF AVAILABLE TABLES THEN TABLES.Tbl_Desc ELSE ("Table: " + ENTRY(ii,cHiddenTables) + "!Found")).
          A = "3" + cTab + LC_Work + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          IF LL_TablesDetails THEN DO:
             FOR EACH CODES WHERE CODES.Tbl_Name = TABLES.Tbl_Name NO-LOCK:
                 A = "4" + cTab + CODES.Eng_Full + " (" + CODES.Code + ")" + cTab + "17~t17~t~t" + "|||".
                 chCtrlFrame:TreeView4GL:addnodes( A ).
             END.
          END.
      END.
   END.

   A = "2" + cTab + "System RunTime Messages..." + cTab + "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   FOR EACH RUNTIME NO-LOCK
       BREAK BY SUBSTR(RUNTIME.Msg_Code,1,2):
       IF FIRST-OF(SUBSTR(RUNTIME.Msg_Code,1,2)) THEN DO:
          A = "3" + cTab + SUBSTR(RUNTIME.Msg_Code,1,2) + "..." + cTab + "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
       END.
       ASSIGN cWork = REPLACE(RUNTIME.Eng_Msg, chr(13), " ")
              cWork = REPLACE(cWork, chr(10), " ").
       IF LENGTH(TRIM(cWork)) > 60 THEN 
          cWork = SUBSTR(cWork,1,60) + "...".
       A = "4" + cTab + RUNTIME.Msg_Code + " - " + cWork + cTab + "17~t17~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTables MAIN-FRAME 
PROCEDURE SetTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN lib\SysParam.p ("_SYSTEM.INI", "_SHORT-PERIOD-DAYS", OUTPUT LC_Work).
   IF RETURN-VALUE <> "" THEN 
      LL_ShortPerDays = yes.
   ELSE 
      LL_ShortPerDays = (LC_Work = "yes").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTTYAccount MAIN-FRAME 
PROCEDURE SetTTYAccount :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cNode AS CHAR NO-UNDO.
DEF VAR ii AS INT NO-UNDO.
DEF VAR cWork AS CHAR NO-UNDO.
DEF VAR cLR AS CHAR NO-UNDO.
DEF VAR cPC AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   cNode = (IF RIPATH.Nbr_Acc = 1 THEN "7" ELSE "8").
   IF SUBSTR(T-TMP.Work,1,1) < "4" THEN DO:
      A = cNode + cTab + "Commission: " + TRIM(STRING(TREATY.ComRate,">>9.99 %")) + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      A = cNode + cTab + "Brokerage: " + TRIM(STRING(TREATY.Brokerage,">>9.99 %")) + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      A = cNode + cTab + "Interest: " + TRIM(STRING(TREATY.IntRate,">>9.99 %")) + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      A = cNode + cTab + "Overriding: " + TRIM(STRING(TREATY.Overriding,">>9.99 %")) + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      A = cNode + cTab + "Management Expenses: " + TRIM(STRING(TREATY.Mgt_Exp,">>9.99 %")) + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      IF TREATY.PCAdjustment THEN DO:
         A = cNode + cTab + "Profit Commission: Scale Based" + 
                            (IF TREATY.PCScale = "" 
                                THEN " (Undefined)"
                                ELSE "...") + cTab + "2~t2~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
         LI_Work = NUM-ENTRIES(TREATY.PCScale,"|").
         DO ii = 1 TO LI_Work:
            ASSIGN cWork = ENTRY(ii,TREATY.PCScale,"|")
                   cLR = "For Loss Ratio < " + TRIM(STRING(DECIMAL(ENTRY(1,cWork)),">>>,>>9.99%"))
                   cPC = ", Apply: " + TRIM(STRING(DECIMAL(ENTRY(2,cWork)),">>>,>>9.99%"))
                   A = TRIM(STRING(INTEGER(cNode) + 1,">>9")) + cTab + cLR + cPC + cTab + "13~t13~t~t" + "|||".
            chCtrlFrame:TreeView4GL:addnodes( A ).
         END.
      END.
      ELSE DO:
         A = cNode + cTab + "Profit Commission: " + TRIM(STRING(TREATY.Profit_Com,">>9.99 %")) + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
      END.
      A = cNode + cTab + "Release Frequency: " + 
          ENTRY(INTEGER(TREATY.ReleaseFrq) + 1,"Undefined,Yearly,Half-yearly,Quarterly,Monthly") + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      A = cNode + cTab + "Premium Reserves: " + TRIM(STRING(TREATY.PremReserves,">>9.99 %")) + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      A = cNode + cTab + "Loss Reserves: " + TRIM(STRING(TREATY.LossReserves,">>9.99 %")) + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      A = cNode + cTab + "Loss Carried Forward: " +
          (IF TREATY.LCF_Yrs = 0 
              THEN "None"
              ELSE TRIM(STRING(TREATY.LCF_Yrs,">>9")) + " Years") + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
   ELSE DO:
      A = cNode + cTab + "Minimum Premium Deposit: " + TRIM(STRING(TREATY.XoLMDP,">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      IF TREATY.PrmPerIns > 0 THEN DO:
         A = cNode + cTab + "Premium /Insured: " + TRIM(STRING(TREATY.PrmPerIns,">>>,>>>,>>9.99<")) + " " + CURRENCY.Cur_Short + cTab + "13~t13~t~t" + "|||".
         chCtrlFrame:TreeView4GL:addnodes( A ).
      END.
      A = cNode + cTab + "#Free Reinstatements: " + TRIM(STRING(TREATY.NFreeReinst,">>>,>>9")) + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      A = cNode + cTab + "#Reinstatements /MDP: " + TRIM(STRING(TREATY.NReinstMDP,">>>,>>9")) + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      A = cNode + cTab + "Minimum Pct: " + TRIM(STRING(TREATY.XoLMinPct,">>9.99 %")) + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      A = cNode + cTab + "Maximum Pct: " + TRIM(STRING(TREATY.XoLMaxPct,">>9.99 %")) + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
      A = cNode + cTab + "Loading Factor: " + TRIM(STRING(TREATY.XoLoading,">>>,>>9.99<<")) + cTab + "13~t13~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetUnderwriters MAIN-FRAME 
PROCEDURE SetUnderwriters :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   A = TRIM(STRING(iNode + 1)) + cTab +
       "Underwriters..." + cTab +
       "0~t1~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   RUN SetUWList ("1st").
   RUN SetUWList ("2nd").
   RUN SetUWList ("3rd").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetUnits MAIN-FRAME 
PROCEDURE SetUnits :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR kk AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   RUN SetLoading("Units").
   ASSIGN A = "2" + cTab + 
              "Units/Departments..."  +
              cTab + "29~t29~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
      kk = 2.
      FOR EACH UNITS NO-LOCK,
          EACH B-UNITS WHERE B-UNITS.Unit_ID = UNITS.Unit_Parent NO-LOCK
          BREAK BY UNITS.Unit_Parent 
                BY UNITS.Unit_ID: 
          IF FIRST-OF(UNITS.Unit_Parent) THEN DO:
             ASSIGN  kk = kk + 1
                     A = TRIM(STRING(kk)) + cTab + 
                     B-UNITS.Unit_Name + " (" + UNITS.Unit_Parent + ")" +
                     cTab + "0~t1~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
             NEXT.
          END.
          ASSIGN A = TRIM(STRING(kk + 1)) + cTab + 
                     UNITS.Unit_Name + " (" + UNITS.Unit_ID + ")" +
                     cTab + 
                     (IF UNITS.Unit_Type
                         THEN "8~t8~t~t" 
                         ELSE "0~t1~t~t") + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          IF UNITS.Unit_Type THEN DO:
             FOR EACH USERS WHERE USERS.Unit_ID = UNITS.Unit_ID NO-LOCK
                   BY USERS.User_ID:
                 ASSIGN A = TRIM(STRING(kk + 2)) + cTab + 
                            USERS.User_Name + " (" + USERS.User_ID + ")" +
                            cTab + "6~t6~t~t" + "|||".
                 chCtrlFrame:TreeView4GL:addnodes( A ).
             END.
          END.
      END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetUsers MAIN-FRAME 
PROCEDURE SetUsers :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR kk AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   RUN SetLoading("Users").
   ASSIGN A = "2" + cTab + 
          "System Users..."  +
          cTab + "29~t29~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
      FOR EACH USERS NO-LOCK:
          ASSIGN A = "3" + cTab + 
                     USERS.User_Name + " (" + USERS.User_ID + ")" +
                      (IF USERS.Level = 0 
                          THEN " (ACCESS DENIED)"
                          ELSE "") +
                     cTab + "6~t6~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
      END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetUWList MAIN-FRAME 
PROCEDURE SetUWList :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER cRank AS CHAR NO-UNDO.

DEF VAR cList AS CHAR NO-UNDO.
DEF VAR nbr AS INT NO-UNDO.
DEF VAR k AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FIND ACCESS WHERE ACCESS.Module = "UWREQ-" + cRank + "-GROUP"
                 AND ACCESS.Button = PRODUCT.Product NO-LOCK NO-ERROR.
   IF NOT AVAILABLE ACCESS THEN DO:
       A = TRIM(STRING(iNode + 2)) + cTab +
           cRank + " Underwriters: None" + cTab +
           "0~t1~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
   ELSE DO:
       cList = (IF ACCESS.Users = "" 
                   THEN "None"
                   ELSE (IF ACCESS.Users = "*" 
                            THEN "Everybody"
                            ELSE "")).
       IF cList <> "" THEN DO:
          A = TRIM(STRING(iNode + 2)) + cTab +
              cRank + " Underwriters: " + cList + cTab +
              "0~t1~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
       END.
       ELSE DO:
          A = TRIM(STRING(iNode + 2)) + cTab +
              cRank + " Underwriters..." + cTab +
              "2~t2~t~t" + "|||".
          chCtrlFrame:TreeView4GL:addnodes( A ).
          nbr = NUM-ENTRIES(ACCESS.Users).
          DO k = 1 TO nbr:
             cEntry = ENTRY(k,ACCESS.Users).
             FIND USERS WHERE USERS.User_Id = cEntry NO-LOCK NO-ERROR.
             cList = (IF AVAILABLE USERS 
                         THEN (USERS.User_Name + " (" + cEntry + ")")
                         ELSE (cEntry + "*** Not Found in Users! ***")).
             A = TRIM(STRING(iNode + 3)) + cTab +
                 "- " + cList + cTab +
                 "6~t6~t~t" + "|||".
             chCtrlFrame:TreeView4GL:addnodes( A ).
          END.
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetWorldLocations MAIN-FRAME 
PROCEDURE SetWorldLocations :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH LOCATION WHERE LOCATION.Loc_Code BEGINS "0000" NO-LOCK:
       A = "7" + cTab + LOCATION.Latin_Name + " (" + LOCATION.Loc_Code + ")" +
           cTab + "2~t2~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
       FOR EACH B-LOCATION WHERE B-LOCATION.Loc_Code BEGINS SUBSTR(LOCATION.Loc_Code,4) NO-LOCK:
           A = "8" + cTab + B-LOCATION.Latin_Name + " (" + B-LOCATION.Loc_Code + ")" +
               cTab + "17~t17~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Validate MAIN-FRAME 
PROCEDURE Validate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN {&LIST-2}.
   IF LL_Products AND
      LL_RIPaths AND
      (LL_EntitiesDetails OR
       LL_TablesDetails) THEN DO:
      MESSAGE "System Entities OR Codes Details Along with" SKIP
              "Loading Reinsurance Paths along with" SKIP
              "Insurance Products is not Allowed since" SKIP
              "it requires a lot of resources." SKIP(1)
              "Please Load either one of these Views." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ViewParents MAIN-FRAME 
PROCEDURE ViewParents :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cString AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   cString = "".
   DO i = 1 TO 20:
      IF cParents[i] <> "" THEN
         cString = cString + chr(10) + STRING(i) + " - " + cParents[i].
   END.
   MESSAGE "Top Level:" cTopLevel SKIP(1)
           cString.
   cString = "".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


