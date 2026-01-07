&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
      File: insur\reports\D-DocPrn.w
   Purpose: Interface to Process DOCPRINT
     Notes: Called only from PrintDoc.w

------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\GetProg.i}

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
DEF OUTPUT PARAMETER LC_UnitsCodes   AS CHAR    NO-UNDO.
DEF OUTPUT PARAMETER LC_UnitsList    AS CHAR    NO-UNDO.
DEF OUTPUT PARAMETER LI_Users        AS INT     NO-UNDO.
DEF OUTPUT PARAMETER Lc_Date         AS CHAR     NO-UNDO.
DEF OUTPUT PARAMETER lCancelPressed  AS LOG     NO-UNDO.

/* Local Variable Definitions ---                                       */
DEF VAR LC_Program    AS CHAR    NO-UNDO.
DEF VAR LI_NbrDoc     AS INT     NO-UNDO.
DEF VAR nDocs         AS INT     NO-UNDO.
DEF VAR iDoc          AS INT     NO-UNDO.
DEF VAR iType         AS INT     NO-UNDO.
DEF VAR cDocType      AS CHAR    NO-UNDO.
DEF VAR cWordDoc      AS CHAR    NO-UNDO.
DEF VAR cProduct      AS CHAR    NO-UNDO.
DEF VAR cLang         AS CHAR    NO-UNDO.
DEF VAR LC_WrkList    AS CHAR    NO-UNDO.
DEF VAR LC_LangList   AS CHAR    NO-UNDO.
DEF VAR LL_HasDoc     AS LOG     NO-UNDO.
DEF VAR LC_Pending    AS CHAR    NO-UNDO.
DEF VAR LC_DocList    AS CHAR    NO-UNDO.
DEF VAR LC_DocTypes   AS CHAR    NO-UNDO.
DEF VAR LC_ReportName AS CHAR    NO-UNDO.
DEF VAR LC_Work       AS CHAR    NO-UNDO.
DEF VAR LI_Work       AS INT     NO-UNDO.
DEF VAR LL_Work       AS LOG     NO-UNDO.
DEF VAR LL_Started    AS LOG     NO-UNDO.
DEF VAR LL_Stopped    AS LOG     NO-UNDO.
DEF VAR LC_Months     AS CHAR    NO-UNDO.
DEF VAR LC_Users      AS CHAR    NO-UNDO.
DEF VAR LI_Month      AS INT     NO-UNDO.
DEF VAR LC_year       AS CHAR    NO-UNDO.
DEF VAR LI_year       AS INT     NO-UNDO.
DEF SHARED TEMP-TABLE T-WORDDOC  NO-UNDO
    FIELD DocType       LIKE DOCPRINT.DocType
    FIELD WordDoc       LIKE DOCPRINT.WordDoc
    FIELD Product       LIKE PRODUCT.Product
    FIELD Str_No        AS CHAR 
    FIELD DocLang       LIKE DOCPRINT.DocLang
    FIELD TemplateCode  LIKE PRODUCT.TemplateCode
    FIELD HasDoc        AS LOG
    INDEX T-WORDDOC DocType WordDoc
    INDEX T-PRODDOC Product DocType.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_Help cProd Btn_OK CB_Users CB_Months ~
CB_Year Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LC_Help cProd cProdDesc CB_Users CB_Months ~
CB_Year LC_Message 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK 
     LABEL "Start" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE CB_Months AS CHARACTER FORMAT "X(25)":U 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 19.6 BY 1 NO-UNDO.

DEFINE VARIABLE CB_Users AS CHARACTER FORMAT "X(256)":U 
     LABEL "User" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE CB_Year AS CHARACTER FORMAT "X(256)":U 
     LABEL "Year" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE LC_Help AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 97 BY 2.81
     BGCOLOR 8 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE cProd AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cProdDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 51 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Message AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
     VIEW-AS FILL-IN 
     SIZE 66.6 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LC_Help AT ROW 1.24 COL 2 NO-LABEL
     cProd AT ROW 4.24 COL 11.4 COLON-ALIGNED
     cProdDesc AT ROW 4.24 COL 27 COLON-ALIGNED NO-LABEL
     Btn_OK AT ROW 4.24 COL 83.8
     CB_Users AT ROW 5.48 COL 11.4 COLON-ALIGNED
     CB_Months AT ROW 5.48 COL 35.4 COLON-ALIGNED
     CB_Year AT ROW 5.48 COL 62.2 COLON-ALIGNED
     Btn_Cancel AT ROW 5.71 COL 83.8
     LC_Message AT ROW 6.71 COL 11.4 COLON-ALIGNED
     SPACE(20.19) SKIP(0.38)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Processing Insurance Documents Print Queue...".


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

/* SETTINGS FOR FILL-IN cProdDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Help:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Message IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Processing Insurance Documents Print Queue... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   IF NOT LL_Started THEN RETURN.
   ASSIGN LL_Work = no.
   MESSAGE "Documents are being read" SKIP(1)
           "You wish to Stop this Process?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
     UPDATE LL_Work.
   IF NOT LL_WORK THEN RETURN NO-APPLY.
   ASSIGN LL_Stopped = yes.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK MAIN-FRAME
ON CHOOSE OF Btn_OK IN FRAME MAIN-FRAME /* Start */
DO:
   RUN ProcessDocPrint.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Months
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Months MAIN-FRAME
ON VALUE-CHANGED OF CB_Months IN FRAME MAIN-FRAME /* Month */
DO:
    ASSIGN CB_Months
           LI_Month = CB_Months:LOOKUP(CB_Months).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Users
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Users MAIN-FRAME
ON VALUE-CHANGED OF CB_Users IN FRAME MAIN-FRAME /* User */
DO:
   ASSIGN CB_users.
   IF CB_users = "All" THEN ASSIGN LI_Users = 0.
   ELSE DO:
       FIND USERS WHERE USERS.USER_ID = CB_users NO-LOCK NO-ERROR.
       IF AVAILABLE USERS THEN DO :
           ASSIGN LI_Users = USERS.USER_NO.
       END.
   END.
   
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Year MAIN-FRAME
ON VALUE-CHANGED OF CB_Year IN FRAME MAIN-FRAME /* Year */
DO:
  ASSIGN {&SELF-NAME}
      LI_year = INT(CB_year).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cProd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cProd MAIN-FRAME
ON HELP OF cProd IN FRAME MAIN-FRAME /* Product */
DO:
  DEF VAR LC_RETURN AS CHAR NO-UNDO.
  RUN help\Product.w(TRUE, INPUT-OUTPUT LC_RETURN).

  IF LC_RETURN <> "" THEN DO:
     IF NUM-ENTRIES(LC_RETURN) > 1 THEN
         ASSIGN SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN)
                cProdDesc:SCREEN-VALUE = ENTRY(2,LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.    
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cProd MAIN-FRAME
ON LEAVE OF cProd IN FRAME MAIN-FRAME /* Product */
DO:
  ASSIGN {&Self-Name}.
  IF cProd = "All" THEN DO:
      ASSIGN cProdDesc:SCREEN-VALUE = "All Products"
             cProdDesc.
      RETURN "".
  END.

  FIND Product WHERE Product.Product = cProd NO-LOCK NO-ERROR.
  IF NOT AVAIL Product THEN DO:
      APPLY "Help" TO SELF.
      RETURN NO-APPLY.
  END.
  ELSE DO:
      ASSIGN cProdDesc:SCREEN-VALUE = Product.Prod_Desc
             cProdDesc.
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
    RUN InitializeWindow.
    ASSIGN lCancelPressed = yes
          LL_Started     = no
          LL_Stopped     = no
          LC_Help = "This Process will go through ALL the Insurance Documents that are "  + 
                    "in the Print Queue. It might take up to several minutes, depending " +
                    "on how many documents are there. Press the Start Button to proceed," +
                    " press Cancel to Abort the Process.  Note that you may Interrupt this " +
                    "Process anytime by pressing the Cancel Button.".
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Cancel
         OR CHOOSE OF Btn_OK.
   IF LL_Stopped THEN
      lCancelPressed = yes.
END.
RUN disable_UI.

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
  DISPLAY LC_Help cProd cProdDesc CB_Users CB_Months CB_Year LC_Message 
      WITH FRAME MAIN-FRAME.
  ENABLE LC_Help cProd Btn_OK CB_Users CB_Months CB_Year Btn_Cancel 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetReportName MAIN-FRAME 
PROCEDURE GetReportName :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
{insur\reports\GRepName.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeWindow MAIN-FRAME 
PROCEDURE InitializeWindow :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
    ASSIGN LI_Month = MONTH(TODAY) 
               LI_Year  = YEAR(TODAY).
    ASSIGN LC_year = STRING (LI_YEAR + 1) + "," + STRING (LI_YEAR) + "," + STRING (LI_YEAR - 1) + "," + STRING (LI_YEAR - 2) + "," + STRING (LI_YEAR - 3) + "," + STRING (LI_YEAR - 4) + "," + STRING (LI_YEAR - 5).
    IF LI_Month > 12 THEN 
        ASSIGN LI_Year  = LI_Year  + 1
                LI_Month = LI_Month - 12.
    ASSIGN LC_Months            = {incl\Months.i}
                CB_Months:LIST-ITEMS = LC_Months
                CB_Months            = ENTRY(LI_Month, LC_Months)
                LC_Users             = "ALL"
                Cb_Year:LIST-ITEMS   = LC_Year
                Cb_Year              = ENTRY(2, LC_Year).
    FOR EACH USERS NO-LOCK:
        ASSIGN LC_Users = LC_Users + "," + USERS.User_Id.
                  ASSIGN  CB_USERS:LIST-ITEMS = LC_users
                          CB_USERS            = ENTRY (1,LC_users)
                          lI_USERS            = 0.
    END.


END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProcessDocPrint MAIN-FRAME 
PROCEDURE ProcessDocPrint :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR nDocsVG AS INT NO-UNDO.
DEF VAR nDocsFrom AS INT NO-UNDO.
DEF VAR IDocVG AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_NbrDoc      = 0
          LC_UnitsList   = "All"
          LC_UnitsCodes  = "XX"
          LC_DocList     = "ACCBUS,FACPLAC,PRMRCPT,POLCANCE,POLCANCF,POLCANCA,NTENDE,NTENDF,NTENDA,POLEND,VIGNETTEE,VIGNETTEF"
          LC_DocTypes    = "01,02,03,11,11,11,21,21,21,21,VG,VG"
          LC_LangList    = "0,0,0,0,1,2,0,1,2,0,0,1"
          LC_WrkList     = ""
          nDocs          = NUM-ENTRIES(LC_DocList) - 2
          nDocsFrom      = nDocs + 1
          nDocsVG        = nDocs + 2
          LL_Started     = YES 
          lCancelPressed = NO 
          LL_Stopped     = NO
          Lc_DATE        = STRING (Li_month) + "," + STRING (Li_year) .
   
   DISABLE Btn_OK WITH FRAME MAIN-FRAME.
   MAIN-LOOP:
   FOR EACH PRODUCT WHERE (cProd = "All" OR Product.Product = cProd) NO-LOCK:
       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE MAIN-LOOP.
       ASSIGN cProduct = PRODUCT.Product
              LC_Message = cProduct + " - " + PRODUCT.Prod_Desc + "...".
       DISPLAY LC_Message WITH FRAME MAIN-FRAME.
       DO iDoc = 1 TO nDocs:
          ASSIGN cDocType   = ENTRY(iDoc, LC_DocTypes)
                 cWordDoc   = ENTRY(iDoc, LC_DocList)
                 cLang      = ENTRY(iDoc, LC_LangList)
                 LC_Pending = "S" + GC_Station + cDocType
                 LL_HasDoc  = CAN-FIND(FIRST DOCPRINT WHERE DOCPRINT.DocType = cDocType
                                                        AND DOCPRINT.WordDoc = cWordDoc 
                                                        AND DOCPRINT.Product = cProduct NO-LOCK).
                              /* OR
                              CAN-FIND(FIRST DOCPRINT WHERE DOCPRINT.DocType BEGINS LC_Pending
                                                        AND DOCPRINT.WordDoc = cWordDoc 
                                                        AND DOCPRINT.Product = cProduct NO-LOCK). */
          RUN GetReportName (cDocType, cWordDoc, cProduct, cLang,
                             OUTPUT LC_ReportName).

          CREATE T-WORDDOC.
          ASSIGN T-WORDDOC.DocType = cDocType
                 T-WORDDOC.WordDoc = cWordDoc
                 T-WORDDOC.Product = cProduct
                 T-WORDDOC.Str_No  = LC_ReportName
                 T-WORDDOC.DocLang = cLang
                 T-WORDDOC.HasDoc  = LL_HasDoc.
       END.
       FIND CODES WHERE CODES.Tbl_Name = "_ID-CARDS"
                    AND CODES.Code     = PRODUCT.Product NO-LOCK NO-ERROR.
       IF AVAILABLE CODES THEN DO:
          IF CODES.Eng_Short <> "" THEN DO:
             ASSIGN LC_Work = ENTRY(1,CODES.Eng_Short)
                    LC_Pending = "S" + GC_Station + "ID"
                    LL_HasDoc  = CAN-FIND(FIRST DOCPRINT WHERE DOCPRINT.DocType = "ID"
                                                           AND DOCPRINT.WordDoc = LC_Work 
                                                           AND DOCPRINT.Product = cProduct NO-LOCK).
                                 /* OR
                                 CAN-FIND(FIRST DOCPRINT WHERE DOCPRINT.DocType BEGINS LC_Pending
                                                           AND DOCPRINT.WordDoc = LC_Work 
                                                           AND DOCPRINT.Product = cProduct NO-LOCK). */
             RUN GetReportName ("ID", LC_Work, cProduct, "0",
                                OUTPUT LC_ReportName).
             CREATE T-WORDDOC.
             ASSIGN T-WORDDOC.DocType = "ID"
                    T-WORDDOC.WordDoc = LC_Work
                    T-WORDDOC.Product = cProduct
                    T-WORDDOC.Str_No  = LC_ReportName
                    T-WORDDOC.DocLang = "0"
                    T-WORDDOC.HasDoc  = LL_HasDoc.
          END.
       END.
       IF LOOKUP(GC_CODIR,"NISR") =  0 THEN DO :
           FIND CODES WHERE CODES.Tbl_Name = "MBI_PRODUCT"
               AND CODES.Code     = PRODUCT.Product NO-LOCK NO-ERROR.
           IF AVAILABLE CODES THEN DO:
               DO iDocVG = nDocsFrom  TO nDocsVG:
                   ASSIGN cDocType   = ENTRY(iDocVG, LC_DocTypes)
                       cWordDoc   = ENTRY(iDocVG, LC_DocList)
                       cLang      = ENTRY(iDocVG, LC_LangList)
                       LC_Pending = "S" + GC_Station + cDocType
                       LL_HasDoc  = CAN-FIND(FIRST DOCPRINT WHERE DOCPRINT.DocType = cDocType
                                             AND DOCPRINT.WordDoc = cWordDoc 
                                             AND DOCPRINT.Product = cProduct NO-LOCK).
                   RUN GetReportName (cDocType, cWordDoc, cProduct, cLang,
                                      OUTPUT LC_ReportName).
                   CREATE T-WORDDOC.
                   ASSIGN T-WORDDOC.DocType = cDocType
                       T-WORDDOC.WordDoc = cWordDoc
                       T-WORDDOC.Product = cProduct
                       T-WORDDOC.Str_No  = LC_ReportName
                       T-WORDDOC.DocLang = cLang
                       T-WORDDOC.HasDoc  = LL_HasDoc.

               END.
           END.
       END.
       ASSIGN LC_Work = STRING(PRODUCT.Product,"XXX") + "-" 
           LC_WrkList = LC_WrkList   + "," + LC_Work + "E,"
                                           + LC_Work + "F,"
                                           + LC_Work + "A".
   END.
   ASSIGN LC_WrkList = SUBSTR(LC_WrkList,2)
          nDocs = NUM-ENTRIES(LC_WrkList)
          LC_Pending = "S" + GC_Station + "01".
   DO iDoc = 1 TO nDocs:
       ASSIGN cWordDoc  = ENTRY(iDoc, LC_WrkList)
           LI_Work   = LENGTH(TRIM(cWordDoc))
           cProduct  = SUBSTR(cWordDoc,1,3)
           cLang     = SUBSTR(cWordDoc,5,1)
           cLang     = STRING((INDEX("EFA",cLang) - 1),"9").
           LL_HasDoc = CAN-FIND(FIRST DOCPRINT WHERE DOCPRINT.DocType = "01"
                                                   AND DOCPRINT.WordDoc = cWordDoc NO-LOCK).
                         /* OR
                         CAN-FIND(FIRST DOCPRINT WHERE DOCPRINT.DocType BEGINS LC_Pending
                                                   AND DOCPRINT.WordDoc = cWordDoc NO-LOCK). */
             
       RUN GetReportName ("01", cWordDoc, cProduct, cLang,
                          OUTPUT LC_ReportName).
       CREATE T-WORDDOC.
       ASSIGN T-WORDDOC.DocType = "01"
           T-WORDDOC.WordDoc = cWordDoc
           T-WORDDOC.Product = cProduct
           T-WORDDOC.Str_No  = LC_ReportName
           T-WORDDOC.DocLang = cLang
           T-WORDDOC.HasDoc  = LL_HasDoc.

   END.
   IF GL_Develop THEN DO:
       OUTPUT TO VALUE(GC_Dir + "WORDDOC.D").
       FOR EACH T-WORDDOC NO-LOCK:
           EXPORT T-WORDDOC.
       END.
       OUTPUT CLOSE.
   END.

   FOR EACH PRODUCT /*WHERE PRODUCT.Group_Pol = no 
                       OR PRODUCT.Prod_Scod <> "X" */ NO-LOCK:
       IF GC_UserDept <> PRODUCT.Issue_Unit AND
          NOT CAN-DO(GC_UserUnits, PRODUCT.Issue_Unit) THEN NEXT.
       IF LOOKUP(PRODUCT.Issue_Unit, LC_UnitsCodes) = 0 THEN DO:
          FIND UNITS WHERE UNITS.Unit_ID = PRODUCT.Issue_Unit NO-LOCK NO-ERROR.
          IF NOT AVAILABLE UNITS THEN DO:
             MESSAGE "Unit ID:" PRODUCT.Issue_Unit "was Not Found!"
                VIEW-AS ALERT-BOX ERROR.
             RETURN "ERROR".
          END.
          ASSIGN LC_UnitsList  = LC_UnitsList  + "," + REPLACE(UNITS.Unit_Name, "," ,"")
                 LC_UnitsCodes = LC_UnitsCodes + "," + PRODUCT.Issue_Unit.
       END.
   END.
   
   /* IF LI_NbrDoc = 0 THEN DO:
      MESSAGE "There is Nothing to Print." SKIP(1)
              "Printed Documents were Deleted." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "QUIT".
   END.
   */
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

