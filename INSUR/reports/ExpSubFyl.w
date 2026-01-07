&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-AGENTS NO-UNDO LIKE ims.AGENTS.
DEFINE TEMP-TABLE T-PERSONS NO-UNDO LIKE ims.PERSONS.
DEFINE TEMP-TABLE T-PRODUCT NO-UNDO LIKE ims.PRODUCT
       FIELD Selected AS LOG FORMAT "yes/"
       INDEX SelProd Product Selected .


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: 
  Description: Dialog Box Template
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE-NAME      "POLANAL"

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&ELSE
{incl\UIBisRUN.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LL_Stopped  AS LOG  NO-UNDO.
DEF VAR LL_Running  AS LOG  NO-UNDO.

DEF VAR LC_LCDesc   AS CHAR NO-UNDO.
DEF VAR LC_LCShort  AS CHAR NO-UNDO.
DEF VAR LC_LCCur    AS CHAR NO-UNDO.
DEF VAR LI_LCDec    AS INT  NO-UNDO.
DEF VAR LC_CCDesc   AS CHAR NO-UNDO.
DEF VAR LC_CCShort  AS CHAR NO-UNDO.
DEF VAR LC_CCCur    AS CHAR NO-UNDO.
DEF VAR LI_CCDec    AS INT  NO-UNDO.
DEF VAR LD_CYRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CCRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CurRate  AS DEC DECIMALS 6 NO-UNDO.

DEF VAR iXLSNRec     AS INT  NO-UNDO.

{incl\ExcelDef.i}

DEF VAR LC_Files    AS CHAR NO-UNDO.
DEF VAR iXNRec      AS INT  NO-UNDO.

DEF STREAM R-STREAM.
DEF STREAM X-STREAM.


/* DEFINE TEMP-TABLES */

DEF TEMP-TABLE T-POLICIES NO-UNDO
    FIELD Pol_SerNo     LIKE POLCOM.Pol_SerNo
    FIELD CurDesc       LIKE CURRENCY.Cur_Short
    FIELD Net           LIKE SUBFYL.FC_Net  EXTENT 2
    FIELD Charges       LIKE SUBFYL.FC_Charges  EXTENT 2
    FIELD Cost          LIKE SUBFYL.FC_Cost  EXTENT 2
    FIELD Total         LIKE SUBFYL.FC_Total  EXTENT 2
    FIELD ComAmt        LIKE SUBFYL.FC_Total  EXTENT 2
    FIELD nClaims       AS INT FORMAT ">>>,>>9" EXTENT 2
    FIELD PaidClaims    LIKE SUBFYL.LC_Total EXTENT 2
    FIELD OSClaims      LIKE SUBFYL.LC_Total EXTENT 2
    FIELD Recovered     LIKE SUBFYL.LC_Total EXTENT 2
    FIELD LossRatio     AS DEC FORMAT ">>>>>9.99" EXTENT 2
    FIELD Reserves      LIKE SUBFYL.LC_Total
    FIELD Earned        LIKE SUBFYL.LC_Total
    FIELD OSPremiums    LIKE SUBFYL.LC_Total
    INDEX T-POLICIES Pol_SerNo.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME PROD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-PRODUCT

/* Definitions for BROWSE PROD-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-PROD-BRW T-PRODUCT.Product ~
T-PRODUCT.Prod_Desc T-PRODUCT.Br_Code T-PRODUCT.Category T-PRODUCT.Selected 
&Scoped-define ENABLED-FIELDS-IN-QUERY-PROD-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-PROD-BRW
&Scoped-define OPEN-QUERY-PROD-BRW OPEN QUERY PROD-BRW FOR EACH T-PRODUCT SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-PROD-BRW T-PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-PROD-BRW T-PRODUCT


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cReportHeader B_Help B_Done CB_Product ~
LL_SelectedOnly PROD-BRW RB_Currency Bn_Revert Bn_UnselectProducts 
&Scoped-Define DISPLAYED-OBJECTS cReportHeader CB_Product LL_SelectedOnly ~
RB_Currency 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-4 cMsg1 cMsg2 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Revert 
     LABEL "Revert Products Query" 
     SIZE 25.6 BY 1.14.

DEFINE BUTTON Bn_UnselectProducts 
     LABEL "Unselect Query" 
     SIZE 21 BY 1.14.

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

DEFINE VARIABLE CB_Product AS CHARACTER FORMAT "X(256)":U INITIAL "1- All Products" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "1- All Products","2- Life","3- Health","4- Non-Life","5- Marine" 
     SIZE 20.8 BY 1 TOOLTIP "Select Products"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cMsg1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
      VIEW-AS TEXT 
     SIZE 78.6 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cMsg2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
      VIEW-AS TEXT 
     SIZE 78.6 BY .62
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE cReportHeader AS CHARACTER FORMAT "X(50)":U INITIAL "List of Policies" 
     LABEL "Report Header" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 73.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE RB_Currency AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Policy Currency", 1,
"Local", 2,
"Control", 3
     SIZE 32 BY 3.38
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19.4 BY 1.43.

DEFINE RECTANGLE RECT-146
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 37 BY 4.14.

DEFINE VARIABLE LL_SelectedOnly AS LOGICAL INITIAL no 
     LABEL "Show Selected Only" 
     VIEW-AS TOGGLE-BOX
     SIZE 23.4 BY .81
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY PROD-BRW FOR 
      T-PRODUCT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PROD-BRW MAIN-FRAME _STRUCTURED
  QUERY PROD-BRW SHARE-LOCK NO-WAIT DISPLAY
      T-PRODUCT.Product
      T-PRODUCT.Prod_Desc COLUMN-LABEL "Product Name" FORMAT "X(25)"
      T-PRODUCT.Br_Code COLUMN-LABEL "Br"
      T-PRODUCT.Category COLUMN-LABEL "Ktg"
      T-PRODUCT.Selected COLUMN-LABEL "Sel?" FORMAT "yes/" COLUMN-FGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 48.2 BY 13.19
         BGCOLOR 15 FGCOLOR 1  TOOLTIP "Products Query".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     cReportHeader AT ROW 1.14 COL 15 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     B_Print AT ROW 1.24 COL 92
     B_Help AT ROW 1.24 COL 98
     B_Done AT ROW 1.24 COL 104
     CB_Product AT ROW 2.62 COL 2 NO-LABEL
     LL_SelectedOnly AT ROW 2.81 COL 26.8
     PROD-BRW AT ROW 3.76 COL 2
     RB_Currency AT ROW 14.67 COL 75.4 NO-LABEL
     Bn_Revert AT ROW 17.14 COL 2.2
     Bn_UnselectProducts AT ROW 17.14 COL 29.4
     cMsg1 AT ROW 18.48 COL 12.4 COLON-ALIGNED
     cMsg2 AT ROW 19.19 COL 12.4 COLON-ALIGNED
     RECT-145 AT ROW 1.14 COL 90.8
     " Currency" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 13.91 COL 74.6
     RECT-146 AT ROW 14.24 COL 73.2
     SPACE(0.19) SKIP(1.47)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "<insert dialog title>".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-AGENTS T "?" NO-UNDO ims AGENTS
      TABLE: T-PERSONS T "?" NO-UNDO ims PERSONS
      TABLE: T-PRODUCT T "?" NO-UNDO ims PRODUCT
      ADDITIONAL-FIELDS:
          FIELD Selected AS LOG FORMAT "yes/"
          INDEX SelProd Product Selected 
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB PROD-BRW LL_SelectedOnly MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR COMBO-BOX CB_Product IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN cMsg1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cMsg1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cMsg2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cMsg2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-146 IN FRAME MAIN-FRAME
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PROD-BRW
/* Query rebuild information for BROWSE PROD-BRW
     _TblList          = "Temp-Tables.T-PRODUCT"
     _Options          = "SHARE-LOCK"
     _FldNameList[1]   = Temp-Tables.T-PRODUCT.Product
     _FldNameList[2]   > Temp-Tables.T-PRODUCT.Prod_Desc
"Prod_Desc" "Product Name" "X(25)" "character" ? ? ? ? ? ? no ?
     _FldNameList[3]   > Temp-Tables.T-PRODUCT.Br_Code
"Br_Code" "Br" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[4]   > Temp-Tables.T-PRODUCT.Category
"Category" "Ktg" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[5]   > "_<CALC>"
"T-PRODUCT.Selected" "Sel?" "yes/" ? ? 12 ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE PROD-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* <insert dialog title> */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Revert
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Revert MAIN-FRAME
ON CHOOSE OF Bn_Revert IN FRAME MAIN-FRAME /* Revert Products Query */
DO:
   RUN RevertProducts.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_UnselectProducts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_UnselectProducts MAIN-FRAME
ON CHOOSE OF Bn_UnselectProducts IN FRAME MAIN-FRAME /* Unselect Query */
DO:
   RUN UnselectProducts.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF LL_Running THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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


&Scoped-define SELF-NAME CB_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Product MAIN-FRAME
ON VALUE-CHANGED OF CB_Product IN FRAME MAIN-FRAME /* Select */
DO:
   ASSIGN CB_Product.
   RUN OpenProdQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_SelectedOnly
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SelectedOnly MAIN-FRAME
ON VALUE-CHANGED OF LL_SelectedOnly IN FRAME MAIN-FRAME /* Show Selected Only */
DO:
   ASSIGN {&SELF-NAME}.
   RUN OpenProdQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PROD-BRW
&Scoped-define SELF-NAME PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF PROD-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN T-PRODUCT.Selected = NOT T-PRODUCT.Selected.
   PROD-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW MAIN-FRAME
ON RETURN OF PROD-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN T-PRODUCT.Selected = NOT T-PRODUCT.Selected.
   PROD-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Currency
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Currency MAIN-FRAME
ON VALUE-CHANGED OF RB_Currency IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_Currency.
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
   ASSIGN LL_Work = RB_Currency:REPLACE(LC_LCDesc,"", "Local")
          LL_Work = RB_Currency:REPLACE(LC_CCDesc, "", "Control").
   RUN SetTables.
   RUN OpenProdQuery.
   WAIT-FOR CHOOSE OF B_Done.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel MAIN-FRAME 
PROCEDURE CallExcel :
DO WITH FRAME MAIN-FRAME:
   ASSIGN cMsg1 = "Waiting for Excel, Please Wait...".
   DISPLAY cMsg1 WITH FRAME MAIN-FRAME.
   /* Right Before Calling CreateExcel */
   ASSIGN cOrgXLS     = GetProgram ("insur\reports\PoliciesList01.xls", GL_Develop)
          cXLSFile    = GC_Dir + "PoliciesList01.xls"
          cXLSCaption = "List of Policies as at: " + STRING(TODAY,"99/99/9999")
          iXLSSetupSheet  = 4
          iHideSheetsFrom = 3
          lXLSDelFiles    = no.
   RUN CreateExcel.
   ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = FRAME MAIN-FRAME:PARENT.
   HIDE cMsg1 IN FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
  DISPLAY cReportHeader CB_Product LL_SelectedOnly RB_Currency 
      WITH FRAME MAIN-FRAME.
  ENABLE cReportHeader B_Help B_Done CB_Product LL_SelectedOnly PROD-BRW 
         RB_Currency Bn_Revert Bn_UnselectProducts 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel MAIN-FRAME 
PROCEDURE ExportToExcel :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cFileName   AS CHAR NO-UNDO.
DEF VAR cPolSeq     AS CHAR NO-UNDO.
DEF VAR cPHolder    AS CHAR NO-UNDO.
DEF VAR cInsured    AS CHAR NO-UNDO.
DEF VAR cCategory   AS CHAR NO-UNDO.
DEF VAR cPolStatus  AS CHAR NO-UNDO.
DEF VAR cStatusDate AS CHAR NO-UNDO.
DEF VAR cReason     AS CHAR NO-UNDO.
DEF VAR i           AS INT  NO-UNDO.
DEF VAR cCurrency   AS CHAR NO-UNDO.
DEF VAR cReportScope AS CHAR NO-UNDO.
DEF VAR cReportNotes AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cFileName = GC_Dir + "PoliciesList01.txt"
          LC_Files = cFileName
          cSheetsList = cFileName
          iXNRec = 0.
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   SESSION:SET-WAIT-STATE ("GENERAL").
   FOR EACH T-POLICIES NO-LOCK,
       EACH POLCOM  WHERE POLCOM.Pol_SerNo = T-POLICIES.Pol_SerNo NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Product  = POLCOM.Product NO-LOCK:
       IF PRODUCT.Open_Cover THEN
          ASSIGN cPolSeq = "C#" + STRING(POLCOM.Policy_Seq,"9999").
       ELSE
          ASSIGN LC_Work = STRING(POLCOM.Policy_Seq,"9999")
                 cPolSeq = SUBSTR(LC_Work,1,2) + "-" + SUBSTR(LC_Work,3,2).
       ASSIGN i = INDEX("LNHM", PRODUCT.Category) + 1
              cCategory = ENTRY(i,"Unknown,Life,NonLife,Health,Marine")
              cReason   = "".
       RUN lib\GetPSName.p (POLCOM.PIN,    no, OUTPUT cPHolder).
       RUN lib\GetPSName.p (POLCOM.InsPIN, no, OUTPUT cInsured).
       RUN lib\GetFFull.p ("_POL-STATUS", POLCOM.Status_Code, "0", no, OUTPUT cPolStatus).
       IF INDEX("IX", POLCOM.Status_Code) > 0 THEN
          cStatusDate = "".
       ELSE
          cStatusDate = " " + STRING(POLCOM.Expiry,"99/99/9999").
       IF INDEX("C", POLCOM.Status_Code) > 0 THEN DO:
          RUN lib\GetFFull.p ("_CANCEL-REASON", POLCOM.CancelReason, "0", no, OUTPUT cReason).
       END.
       EXPORT STREAM X-STREAM DELIMITER ","
              POLCOM.Product
              POLCOM.Policy_No
              cPolSeq
              cPHolder
              cInsured
              (IF POLCOM.Src_of_Bus = "0" THEN "Dir" ELSE "Acc")
              POLCOM.Agt_Code
              POLCOM.IntrodAgt
              PRODUCT.Br_Code
              cCategory
              POLCOM.Pay_Frq
              POLCOM.Und_Yr
              " " + STRING(POLCOM.Inception,"99/99/9999")
              " " + STRING(POLCOM.Expiry,"99/99/9999")
              cPolStatus
              cStatusDate
              cReason
              T-POLICIES.CurDesc
              T-POLICIES.Net[1]
              (T-POLICIES.Charges[1] + T-POLICIES.Cost[1])
              T-POLICIES.Total[1]
              T-POLICIES.Earned
              T-POLICIES.Reserves
              T-POLICIES.ComAmt[1]
              T-POLICIES.OSPremiums
              T-POLICIES.nClaims[1]
              T-POLICIES.OSClaims[1]
              T-POLICIES.PaidClaims[1]
              T-POLICIES.Recovered[1]
              T-POLICIES.LossRatio[1]
              T-POLICIES.Net[2]
              (T-POLICIES.Charges[2] + T-POLICIES.Cost[2])
              T-POLICIES.Total[2]
              T-POLICIES.ComAmt[2]
              T-POLICIES.nClaims[2]
              T-POLICIES.OSClaims[2]
              T-POLICIES.PaidClaims[2]
              T-POLICIES.Recovered[2]
              T-POLICIES.LossRatio[2]
              .
       iXnRec = iXnRec + 1.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cFileName = GC_Dir + "PoliciesHdr01.txt".
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   EXPORT STREAM X-STREAM DELIMITER ","
          CAPS(GC_CoName)
          GC_UserID
          "d" + STRING(TODAY,"99/99/9999")
          "t" + STRING(TIME, "HH:MM").
   ASSIGN cCurrency = ENTRY(RB_Currency, "C/Y," + LC_LCShort + "," + LC_CCShort).
   EXPORT STREAM X-STREAM DELIMITER ","
          ""
          cCurrency
          cReportHeader.
   EXPORT STREAM X-STREAM DELIMITER ","
          cReportScope.
   EXPORT STREAM X-STREAM DELIMITER ","
          cReportNotes.
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cSheetsList    = GC_Dir + "PoliciesHdr01.txt" + "," + 
                           cSheetsList
          cDestSheetCol  = "W,AN" /* Destination Sheet Column */
          cXLSNRec       = "4," +
                           TRIM(String(iXnRec,">>>>>9")).
          hXLSParentHndl = FRAME MAIN-FRAME:Handle.   
   SESSION:SET-WAIT-STATE ("").
   RUN CallExcel.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenProdQuery MAIN-FRAME 
PROCEDURE OpenProdQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Work = INTEGER(SUBSTR(CB_Product,1,1))
          LC_Work = ENTRY(LI_Work,"A,L,H,N,M").
   IF LC_Work = "A" THEN DO:
      IF NOT LL_SelectedOnly THEN DO:
         OPEN QUERY PROD-BRW
                FOR EACH T-PRODUCT.
      END.
      ELSE DO:
         OPEN QUERY PROD-BRW
                FOR EACH T-PRODUCT WHERE T-PRODUCT.Selected = yes.
      END.
   END.
   ELSE DO:
      IF NOT LL_SelectedOnly THEN DO:
         OPEN QUERY PROD-BRW
                FOR EACH T-PRODUCT WHERE T-PRODUCT.Category = LC_Work.
      END.
      ELSE DO:
         OPEN QUERY PROD-BRW
                FOR EACH T-PRODUCT WHERE T-PRODUCT.Selected = yes
                                     AND T-PRODUCT.Category = LC_Work.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RevertProducts MAIN-FRAME 
PROCEDURE RevertProducts :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   GET FIRST PROD-BRW.
   DO WHILE AVAILABLE T-PRODUCT:
      T-PRODUCT.Selected = NOT T-PRODUCT.Selected.
      GET NEXT PROD-BRW.
   END.
   PROD-BRW:REFRESH().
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
   RUN lib\CanDoIt.p ({&MODULE-NAME}, "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   FIND FIRST SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN DO:
      MESSAGE "Could Not Find Company:" GC_CoNo "System Record!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   LC_LCCur = "01".
   FIND CURRENCY WHERE CURRENCY.Cur_Code = LC_LCCur NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN DO:
      MESSAGE "Could Not Find Control C/Y:" LC_LCCur SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LC_LCDesc  = CURRENCY.Cur_Desc
          LC_LCShort = CURRENCY.Cur_Short
          LI_LCDec   = CURRENCY.Nbr_Dec.
   LC_CCCur = SYSENV.Budget_Cur.
   FIND CURRENCY WHERE CURRENCY.Cur_Code = LC_CCCur NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN DO:
      MESSAGE "Could Not Find Control C/Y:" LC_CCCur SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LC_CCDesc  = CURRENCY.Cur_Desc
          LC_CCShort = CURRENCY.Cur_Short
          LI_CCDec   = CURRENCY.Nbr_Dec.

   /*** COMPANY SPECIFIC SETTINGS
   CASE GC_CoDir:
        WHEN "SNA"  THEN iCur = 3.
        WHEN "NISR" THEN iCur = 3.
               OTHERWISE iCur = 3.
   END CASE.
   ***/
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
   FOR EACH PRODUCT NO-LOCK:
       CREATE T-PRODUCT.
       BUFFER-COPY   PRODUCT
                TO T-PRODUCT
            ASSIGN T-PRODUCT.Selected = yes.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE StopeProcess MAIN-FRAME 
PROCEDURE StopeProcess :
DO WITH FRAME MAIN-FRAME:
   LL_Stopped = no.
   MESSAGE "ATTENTION" GC_UserID + "," SKIP(1)
           "This will STOP the Process and" SKIP
           "  Delete All Extracted Data." SKIP(1)
           "Sure you want to Stop this Process?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Stopped.
    IF LL_Stopped THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UnselectProducts MAIN-FRAME 
PROCEDURE UnselectProducts :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   GET FIRST PROD-BRW.
   DO WHILE AVAILABLE T-PRODUCT:
      T-PRODUCT.Selected = no.
      GET NEXT PROD-BRW.
   END.
   PROD-BRW:REFRESH().
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


