&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-CODES FOR CODES.
DEFINE BUFFER B-COVERAGE FOR COVERAGE.
DEFINE BUFFER C-CODES FOR CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: 
  Description: 
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}

/* Local Variable Definitions ---                                       */

DEF VAR hSelected AS INT NO-UNDO.
DEF VAR hNode AS INT NO-UNDO.
DEF VAR hNodeNo AS INT NO-UNDO.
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

DEF VAR PC_ProdKey AS CHAR NO-UNDO.
DEF VAR LC_Format AS CHAR NO-UNDO.
DEF VAR LC_Section AS CHAR NO-UNDO.
DEF VAR LC_StrKey  AS CHAR NO-UNDO.
DEF VAR cCategory AS CHAR INIT "M" NO-UNDO.
DEF VAR cCurDesc AS CHAR NO-UNDO.

DEF BUFFER B-MVISTR FOR CODES LABEL "Product Strategy".

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Bn_Close CB_Category cProduct ~
LL_AllStrategies 
&Scoped-Define DISPLAYED-OBJECTS CB_Category cProduct LL_AllStrategies ~
cMessage cCopyright 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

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

DEFINE BUTTON Bn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE CB_Category AS CHARACTER FORMAT "X(256)":U INITIAL "Marine" 
     LABEL "Category" 
     VIEW-AS COMBO-BOX INNER-LINES 4
     LIST-ITEMS "Life","Health","Non-Life","Marine" 
     SIZE 19.2 BY 1.05
     BGCOLOR 14 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE cCopyright AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 44 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE cMessage AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 71.2 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE cProduct AS CHARACTER FORMAT "XXX":U 
     LABEL "Product" 
     VIEW-AS FILL-IN 
     SIZE 8.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-91
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 122.2 BY 1.62.

DEFINE VARIABLE LL_AllStrategies AS LOGICAL INITIAL no 
     LABEL "Show All Strategies" 
     VIEW-AS TOGGLE-BOX
     SIZE 22.4 BY .62
     FGCOLOR 1  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Bn_Print AT ROW 1.43 COL 111.4
     Bn_Close AT ROW 1.43 COL 117.6
     CB_Category AT ROW 1.57 COL 10 COLON-ALIGNED
     cProduct AT ROW 1.57 COL 62 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LL_AllStrategies AT ROW 1.71 COL 75
     cMessage AT ROW 23.38 COL 2 NO-LABEL
     cCopyright AT ROW 23.38 COL 78.2 COLON-ALIGNED NO-LABEL
     RECT-91 AT ROW 1.24 COL 2
     SPACE(1.19) SKIP(21.32)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Insurance DNA Structure".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-CODES B "?" ? ims CODES
      TABLE: B-COVERAGE B "?" ? ims COVERAGE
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
/* SETTINGS FOR RECTANGLE RECT-91 IN FRAME MAIN-FRAME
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
       ROW          = 3.1
       COLUMN       = 2
       HEIGHT       = 20.1
       WIDTH        = 122.2
       HIDDEN       = no
       SENSITIVE    = yes.
      CtrlFrame:NAME = "CtrlFrame":U .
/* CtrlFrame OCXINFO:CREATE-CONTROL from: {6C00BE45-F188-11D2-8CE6-00A0D21A0A6B} type: TreeView4GL */
      CtrlFrame:MOVE-AFTER(LL_AllStrategies:HANDLE IN FRAME MAIN-FRAME).

&ENDIF

&ANALYZE-RESUME /* End of _CREATE-DYNAMIC */


/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Insurance DNA Structure */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Insurance DNA Structure */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Category
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Category MAIN-FRAME
ON VALUE-CHANGED OF CB_Category IN FRAME MAIN-FRAME /* Category */
DO:
   ASSIGN CB_Category.
   ASSIGN LC_Work = SUBSTR(CB_Category,1,1).
   IF LC_Work <> cCategory THEN DO:
      ASSIGN cCategory = LC_Work
             cProduct = ""
             cProduct:LABEL = "Product"
             cProduct:SCREEN-VALUE = "".
      chCtrlFrame:TreeView4GL:Clear().
      RUN SetFrame.
      chCtrlFrame:TreeView4GL:GoToNode( 0 ).
      LC_Work = chCtrlFrame:TreeView4GL:GetSelectedNode().
      hNode = INTEGER(ENTRY(2,LC_Work,chr(1))).
      chCtrlFrame:TreeView4GL:Expanded(hNode) = True.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cProduct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cProduct MAIN-FRAME
ON LEAVE OF cProduct IN FRAME MAIN-FRAME /* Product */
DO:
   IF cProduct:SCREEN-VALUE <> cProduct THEN DO:
      ASSIGN cProduct.
      IF cProduct = "" THEN DO:
         ASSIGN cCategory = ""
                cProduct:LABEL = "Product".
         APPLY "VALUE-CHANGED" TO CB_Category.
         RETURN.
      END.
      cProduct:SCREEN-VALUE = CAPS(cProduct).
      FIND PRODUCT WHERE PRODUCT.Product = cProduct NO-LoCK NO-ERROR.
      IF AVAILABLE PRODUCT THEN DO:
         ASSIGN cCategory = PRODUCT.Category
                cProduct:LABEL = "Product".
         CASE cCategory:
              WHEN "L" THEN CB_Category = "Life".
              WHEN "N" THEN CB_Category = "Non-Life".
              WHEN "H" THEN CB_Category = "Health".
              WHEN "M" THEN CB_Category = "Marine".
         END CASE.
      END.
      ELSE DO:
         cProduct:LABEL = "Products Starting with".
      END.
      DISPLAY CB_Category WITH FRAME MAIN-FRAME.
      chCtrlFrame:TreeView4GL:Clear().
      RUN SetFrame.
      chCtrlFrame:TreeView4GL:GoToNode( 0 ).
      LC_Work = chCtrlFrame:TreeView4GL:GetSelectedNode().
      hNode = INTEGER(ENTRY(2,LC_Work,chr(1))).
      chCtrlFrame:TreeView4GL:Expanded(hNode) = True.
   END.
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
          hNode = INTEGER(ENTRY(2,p-NodeInfo,chr(1))).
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


&Scoped-define SELF-NAME LL_AllStrategies
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AllStrategies MAIN-FRAME
ON VALUE-CHANGED OF LL_AllStrategies IN FRAME MAIN-FRAME /* Show All Strategies */
DO:
   ASSIGN LL_AllStrategies.
   chCtrlFrame:TreeView4GL:Clear().
   RUN SetFrame.
   chCtrlFrame:TreeView4GL:GoToNode( 0 ).
   LC_Work = chCtrlFrame:TreeView4GL:GetSelectedNode().
   hNode = INTEGER(ENTRY(2,LC_Work,chr(1))).
   chCtrlFrame:TreeView4GL:Expanded(hNode) = True.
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
   cCopyright = chr(169) + " 1998, Data Quest sal. All Rights Reserved.".
   RUN enable_UI.
   RUN SetFrame.
   chCtrlFrame:TreeView4GL:GoToNode( 0 ).
   LC_Work = chCtrlFrame:TreeView4GL:GetSelectedNode().
   hNode = INTEGER(ENTRY(2,LC_Work,chr(1))).
   chCtrlFrame:TreeView4GL:Expanded(hNode) = True.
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

OCXFile = SEARCH( "DNAStructure.wrx":U ).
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
ELSE MESSAGE "DNAStructure.wrx":U SKIP(1)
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
  DISPLAY CB_Category cProduct LL_AllStrategies cMessage cCopyright 
      WITH FRAME MAIN-FRAME.
  ENABLE Bn_Close CB_Category cProduct LL_AllStrategies 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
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
   FOR EACH PRODSPCL WHERE PRODSPCL.Product = PRODUCT.Product 
                       AND PRODSPCL.RecType = cType NO-LOCK,
       EACH GENCOND WHERE GENCOND.RecType = cType
                      AND GENCOND.GCondRef = PRODSPCL.GCondRef NO-LOCK:
                       
       A = TRIM(STRING(iNode + 3)) + cTab +
           PRODSPCL.GCondRef + " - " + GENCOND.EngName + cTab +
           "17~t17~t~t" + "|||".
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
                       "17~t17~t~t" + "|||".
                   chCtrlFrame:TreeView4GL:addnodes( A ).
                END.
             END.
          END.
       END.
       ELSE DO:
          A = TRIM(STRING(iNode + 4)) + cTab +
              "Included " + 
              ENTRY(INTEGER(PRODSPCL.IncludeRef) + 1,"Manually,Always,Cover Based") + cTab +
              "17~t17~t~t" + "|||".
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iStrNbr AS INT NO-UNDO.
DEF VAR ii AS INT NO-UNDO.
DEF VAR kk AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   chCtrlFrame:TreeView4GL:TreeRefresh = false.
   ASSIGN A = "0" + cTab + "Insurance Products" + cTab + "18~t~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   FOR EACH PRODUCT WHERE PRODUCT.Category = cCategory
                      AND PRODUCT.Product BEGINS cProduct
                       NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.Cur_Code = PRODUCT.Cur_Code NO-LOCK
         BY PRODUCT.Product:
       ASSIGN cCurDesc = CURRENCY.Cur_Short
              iNode = 0.
       A = TRIM(STRING(iNode + 1)) + cTab +
           PRODUCT.Prod_Desc + " (" + PRODUCT.Product + ")" + cTab +
           "0~t1~t~t" + 
           "PRODUCT|" + PRODUCT.Prod_Scod + "|" +
           PRODUCT.Category + "|" + PRODUCT.TemplateCode. 
       chCtrlFrame:TreeView4GL:addnodes( A ).
       iNode = 1.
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
       ASSIGN iNode = 1 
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
           RUN SetLoading ("Loading Product Template of: " + PRODUCT.Product).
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
                 RUN SetLoading ("Loading SMART Parameters of: " + PRODUCT.Product + "-" + STRING(PRODSTR.Str_No,"9999")).
                 RUN SetSmartTemplate.
              END.
              ELSE DO:
                 A = TRIM(STRING(iNode + 3)) + cTab +
                     "SMART Product Structure..." + cTab +
                     "28~t28~t~t" + "|||".
                 chCtrlFrame:TreeView4GL:addnodes( A ).
                 RUN SetLoading ("Loading SMART Product Structure of: " + PRODUCT.Product + "-" + STRING(PRODSTR.Str_No,"9999")).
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
       
   END.
   
   chCtrlFrame:TreeView4GL:TreeRefresh = true.
   cMessage:VISIBLE = no.
   APPLY "ENTRY" TO CtrlFrame.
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
           "17~t17~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProductDetails MAIN-FRAME 
PROCEDURE SetProductDetails :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF PRODUCT.TestProduct THEN DO:
      A = TRIM(STRING(iNode + 2)) + cTab +
               "Product Still in Test Mode" + cTab +
               "17~t17~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
   A = TRIM(STRING(iNode + 2)) + cTab +
            "Smart Product? " + STRING(LL_Smart,"Yes/No") + cTab +
            "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   IF LL_Smart AND
      (PRODUCT.TemplateCode <> "") THEN DO:
      A = TRIM(STRING(iNode + 2)) + cTab +
          "Smart Template = " + PRODUCT.TemplateCode + cTab +
          "17~t17~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Current Strategy# " + STRING(PRODUCT.Prod_Str,"9999") + cTab +
       "17~t17~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   /* Status */
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Status: " + (IF PRODUCT.Prod_Scod = "X"
                        THEN "External"
                        ELSE (IF PRODUCT.Prod_Scod = "N"
                                 THEN "Normal"
                                 ELSE "Stopped")) + cTab +
       "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).

   A = TRIM(STRING(iNode + 2)) + cTab +
       "Underwriting Currency: " + CURRENCY.Cur_Desc + " (" + PRODUCT.Cur_Code + ")" + cTab +
       "17~t17~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).

   RUN lib\GetBrnch.p(PRODUCT.Br_Code, no, OUTPUT LC_Work).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Insurance Branch: " + LC_Work + " (" + PRODUCT.Br_Code + ")" + cTab +
       "17~t17~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).

   RUN lib\GetADest.p(PRODUCT.Acc_Dest, no, OUTPUT LC_Work).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Accounting Destination: " + LC_Work + " (" + PRODUCT.Acc_Dest + ")" + cTab +
       "17~t17~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).

   RUN lib\GetUnit.p(PRODUCT.Issue_Unit, no, OUTPUT LC_Work).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Issuing Unit: " + LC_Work + " (" + PRODUCT.Issue_Unit + ")" + cTab +
       "17~t17~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).

   RUN lib\GetUnit.p(PRODUCT.Claim_Unit, no, OUTPUT LC_Work).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Claim Management Unit: " + LC_Work + " (" + PRODUCT.Claim_Unit + ")" + cTab +
       "17~t17~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   
   RUN lib\GetPolGn.p(PRODUCT.PolGenerator, no, OUTPUT LC_Work).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Numbers Generator: " + LC_Work + " (" + PRODUCT.PolGenerator + ")" + cTab +
       "17~t17~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).

   A = TRIM(STRING(iNode + 2)) + cTab +
       "Long Term Policy? " + STRING(PRODUCT.Long_Term, "Yes/No") + cTab +
       "17~t17~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Open Cover? " + STRING(PRODUCT.Open_Cover, "Yes/No") + cTab +
       "17~t17~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Whole Period? " + STRING(PRODUCT.WholePeriod, "Yes/No") + cTab +
       "17~t17~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Multiple Risks? " + STRING(PRODUCT.Mutliple_Risks, "Yes/No") + cTab +
       "17~t17~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Group Policy? " + STRING(PRODUCT.Group_Pol, "Yes/No") + cTab +
       "17~t17~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Fleet Policy? " + STRING(PRODUCT.FleetPolicy, "Yes/No") + cTab +
       "17~t17~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 2)) + cTab +
       "Package Product? " + STRING(PRODUCT.Package, "Yes/No") + cTab +
       "17~t17~t~t" + "|||".
       chCtrlFrame:TreeView4GL:addnodes( A ).

   IF PRODUCT.Ins_Person THEN DO:
      A = TRIM(STRING(iNode + 2)) + cTab +
          "Personal Insurance? Yes" + cTab +
          "17~t17~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
        A = TRIM(STRING(iNode + 3)) + cTab +
            "Medical Data Required? " + STRING(PRODUCT.Medical_Data,"Yes/No") + cTab +
            "17~t17~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = TRIM(STRING(iNode + 3)) + cTab +
            "Compute Age on: " + 
               ENTRY(INTEGER(PRODUCT.AgeMode) + 1, "Nearest,Previous,Next") + " Birthday" + cTab +
            "17~t17~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = TRIM(STRING(iNode + 3)) + cTab +
            " - Minimum Entry Age:" + TRIM(STRING(PRODUCT.MinEntryAge, ">>9")) + cTab +
            "17~t17~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = TRIM(STRING(iNode + 3)) + cTab +
            " - Maximum Entry Age:" + TRIM(STRING(PRODUCT.MaxEntryAge, ">>9")) + cTab +
            "17~t17~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        A = TRIM(STRING(iNode + 3)) + cTab +
            " - Maximum Cover Age:" + TRIM(STRING(PRODUCT.MaxCoverAge, ">>9")) + cTab +
            "17~t17~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
   END.
   ELSE DO:
      A = TRIM(STRING(iNode + 2)) + cTab +
          "Personal Insurance? No" + cTab +
          "17~t17~t~t" + "|||".
      chCtrlFrame:TreeView4GL:addnodes( A ).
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
       "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 4)) + cTab +
       "New Business Policy Cost: " + TRIM(STRING(PRODSTR.LC_Cost_NB,">>>,>>>,>>9.99<")) + " in Local Currency" + cTab +
       "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).   
   A = TRIM(STRING(iNode + 4)) + cTab +
       "Amendment Policy Cost: " + TRIM(STRING(PRODSTR.LC_Cost_End,">>>,>>>,>>9.99<")) + " in Local Currency" + cTab +
       "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 4)) + cTab +
       "Discount Allowed: " + STRING(PRODSTR.Allow_Discount,"Yes/No") + cTab +
       "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   A = TRIM(STRING(iNode + 4)) + cTab +
       "Payable Commissions..." + cTab +
       "2~t2~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
        A = TRIM(STRING(iNode + 5)) + cTab +
            "First Year: " + TRIM(STRING(PRODSTR.Com1_Rate,">>,>>9.99 %")) + cTab +
            "17~t17~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).
        IF PRODSTR.Com2_Rate > 0 THEN DO:
           A = TRIM(STRING(iNode + 5)) + cTab +
               "Then: " + TRIM(STRING(PRODSTR.Com2_Rate,">>,>>9.99 %")) + 
                       " For: " + TRIM(STRING(PRODSTR.Com2_Period,">9 Years")) + cTab +
               "17~t17~t~t" + "|||".
           chCtrlFrame:TreeView4GL:addnodes( A ).
        END.
        IF PRODSTR.Com3_Rate > 0 THEN DO:
           A = TRIM(STRING(iNode + 5)) + cTab +
               "Then: " + TRIM(STRING(PRODSTR.Com3_Rate,">>,>>9.99 %")) + 
                       " For: " + TRIM(STRING(PRODSTR.Com3_Period,">9 Years")) + cTab +
               "17~t17~t~t" + "|||".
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
            "17~t17~t~t" + "|||".
        chCtrlFrame:TreeView4GL:addnodes( A ).

   A = TRIM(STRING(iNode + 4)) + cTab +
       "Acceptable Frequencies: " + PRODSTR.Frq_List + cTab +
       "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   RUN lib\GetFull.p("FRQCHG", STRING(PRODSTR.Frq_Strategy, "999"),
                      GC_Language, no, OUTPUT LC_Work).
   A = TRIM(STRING(iNode + 4)) + cTab +
       "Frequency Loading: " + LC_Work + cTab +
       "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).

   RUN lib\GetTaxRl.p ("S", PRODSTR.Stamp_RegNo, no, OUTPUT LC_Work).
   A = TRIM(STRING(iNode + 4)) + cTab +
       "Proportional Stamps: " + LC_Work + cTab +
       "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   
   RUN lib\GetTaxRl.p ("T", PRODSTR.Tax_RegNo, no, OUTPUT LC_Work).
   A = TRIM(STRING(iNode + 4)) + cTab +
       "Taxes: " + LC_Work + cTab +
       "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   
   A = TRIM(STRING(iNode + 4)) + cTab +
       "Minimum Premium: " + 
         (IF PRODSTR.MinPremium = 0 
             THEN "Not Applicable"
             ELSE (TRIM(STRING(PRODSTR.MinPremium,">>>,>>>,>>>,>>9")) + " " + cCurDesc)) + cTab +
       "17~t17~t~t" + "|||".
   chCtrlFrame:TreeView4GL:addnodes( A ).
   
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


