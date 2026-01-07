&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
{incl\sysvar.i}

&SCOPED-DEFINE MENU_RUN     YES

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ELSE
&IF "{&MENU_RUN}" = "yes" &THEN
{incl\process.i}
&ENDIF
&ENDIF


/* ************************ DEFINE REPORT HERE  *********************** */

/* EXCEL */
&SCOPED-DEFINE REP_NAME     "Statistics"
&SCOPED-DEFINE REP_DESC     "Payments Statistics"
&SCOPED-DEFINE REP_TABLE    UNPAID
&SCOPED-DEFINE REP_SCOPE    T           /* T=Table R=Record */
&SCOPED-DEFINE REP_TYPE     "2"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   132
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE HEADER_SIZE  12
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE PROG_NAME    "R-PayStats.w"
&SCOPED-DEFINE REP_TEMP     "Statistics.XLS"

/* REPORT BUILDER */
&SCOPED-DEFINE REP_NAME2    "Payments"
&SCOPED-DEFINE REP_LIB      "ACC\reports\ACCREP.prl"

DEF VAR LC_RepLib           AS CHAR         NO-UNDO.
DEF VAR LC_RepName          AS CHAR         NO-UNDO.
DEF VAR LC_Filter           AS CHAR         NO-UNDO     FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType       AS CHAR         NO-UNDO.
DEF VAR LC_Title            AS CHAR         NO-UNDO.
DEF VAR LC_OtherParameters  AS CHAR         NO-UNDO.
DEF VAR LI_Copies           AS INT          NO-UNDO.

{incl\ExcelDef.i}
{incl\MakeRep.i}

DEF VAR LL_Halted           AS LOG          NO-UNDO.
DEF VAR PB_NRecords         AS INT          NO-UNDO.
DEF VAR PB_Total            AS INT          NO-UNDO.
DEF VAR LC_Work             AS CHAR         NO-UNDO.
DEF VAR LI_Work             AS INT          NO-UNDO.
DEF VAR LL_Work             AS LOG          NO-UNDO.
DEF VAR i                   AS INT          NO-UNDO.
DEF VAR LC_FLAG             AS LOG          NO-UNDO.

{incl\ExclProc.i}

/* Local Variable Definitions ---                                       */

DEF VAR cItem               AS CHAR         NO-UNDO.
DEF VAR cReference          AS CHAR         NO-UNDO.
DEF VAR cList               AS CHAR         NO-UNDO.
DEF VAR LI_NBR              AS INT          NO-UNDO.
DEF VAR LC_FileName         AS CHAR         NO-UNDO.

DEF TEMP-TABLE T-Payment
  FIELD iPIN        as char /*LIKE PERSONS.PIN*/
  FIELD cRefCode    LIKE UNPAID.ReferCode
  FIELD cName       AS CHAR FORMAT "X(30)"
  FIELD dDueDate    AS DATE FORMAT "99/99/9999"
  FIELD dPaidDate   AS DATE FORMAT "99/99/9999"
  FIELD cCur        LIKE CURRENCY.Cur_Short
  FIELD nFCAmt      LIKE UNPAID.TotalFC 
  FIELD nFCPaid     LIKE UNPAID.PaidFC
  FIELD vRecID      AS RECID
  INDEX IndP iPIN cCur.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME Main-Brw

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-Payment

/* Definitions for BROWSE Main-Brw                                      */
&Scoped-define FIELDS-IN-QUERY-Main-Brw iPIN cName dDueDate dPaidDate cCur nFCAmt nFCPaid   
&Scoped-define ENABLED-FIELDS-IN-QUERY-Main-Brw   
&Scoped-define FIELD-PAIRS-IN-QUERY-Main-Brw
&Scoped-define SELF-NAME Main-Brw
&Scoped-define OPEN-QUERY-Main-Brw OPEN QUERY {&SELF-NAME} FOR EACH T-Payment MAX-ROWS 100.
&Scoped-define TABLES-IN-QUERY-Main-Brw T-Payment
&Scoped-define FIRST-TABLE-IN-QUERY-Main-Brw T-Payment


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-Main-Brw}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RSet_Status Btn_Print Btn_Close Btn_Excel ~
CBX_Ref Bn_Get dFromDate dToDate Main-Brw 
&Scoped-Define DISPLAYED-OBJECTS RSet_Status CBX_Ref dFromDate dToDate ~
iDone TDisplay 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-3 Btn_Excel 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Get 
     LABEL "&Get" 
     SIZE 9.6 BY 1.05.

DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_Excel 
     IMAGE-UP FILE "icons\xls":U
     IMAGE-INSENSITIVE FILE "icons\xlsi":U
     LABEL "Send to Excel" 
     SIZE 5.2 BY 1.14 TOOLTIP "Send to Excel".

DEFINE BUTTON Btn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE CBX_Ref AS CHARACTER FORMAT "X(256)":U 
     LABEL "Reference" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS " "
     SIZE 56.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE dFromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 13.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 13.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE iDone AS INTEGER FORMAT ">>>,>>>,>>9":U INITIAL 0 
     LABEL "Done" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE TDisplay AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 11.4 BY .62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE RSet_Status AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Paid", 1,
"Unpaid", 2
     SIZE 12.8 BY 2
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 108.6 BY 1.57.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 14.4 BY 2.29.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 125 BY 1.86.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Main-Brw FOR 
      T-Payment SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE Main-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Main-Brw Dialog-Frame _FREEFORM
  QUERY Main-Brw DISPLAY
      iPIN        LABEl " PIN "
    cName       LABEL " Name "  FORMAT "X(37)"
    dDueDate    LABEL "  Due Date  "
    dPaidDate   LABEL " Payment Date "
    cCur        LABEL " C/Y "
    nFCAmt      LABEL " Total Amount " 
    nFCPaid     LABEL " Paid Amount "
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 125 BY 11.52
         BGCOLOR 15 FGCOLOR 1 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     RSet_Status AT ROW 1.33 COL 4 NO-LABEL
     Btn_Print AT ROW 1.48 COL 109.6
     Btn_Close AT ROW 1.48 COL 120.8
     Btn_Excel AT ROW 1.52 COL 115.4
     CBX_Ref AT ROW 1.57 COL 31.4 COLON-ALIGNED
     Bn_Get AT ROW 1.57 COL 99.6
     dFromDate AT ROW 4.86 COL 9.2 COLON-ALIGNED
     dToDate AT ROW 4.86 COL 30.6 COLON-ALIGNED DEBLANK 
     iDone AT ROW 4.91 COL 110.6 COLON-ALIGNED
     Main-Brw AT ROW 7 COL 3.2
     TDisplay AT ROW 4.1 COL 5.2 COLON-ALIGNED NO-LABEL
     RECT-1 AT ROW 1.29 COL 19.6
     RECT-3 AT ROW 4.43 COL 3.2
     RECT-2 AT ROW 1.24 COL 3
     SPACE(112.99) SKIP(15.32)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Statistics".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
/* BROWSE-TAB Main-Brw iDone Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Excel IN FRAME Dialog-Frame
   3                                                                    */
/* SETTINGS FOR FILL-IN iDone IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TDisplay IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Main-Brw
/* Query rebuild information for BROWSE Main-Brw
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-Payment MAX-ROWS 100.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE Main-Brw */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Statistics */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Get
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Get Dialog-Frame
ON CHOOSE OF Bn_Get IN FRAME Dialog-Frame /* Get */
DO:
  IF CBX_REF = "" THEN do:
    MESSAGE "You have to choose the reference first!".
    RETURN NO-APPLY.
  END.
  ELSE
    RUN OPENQUERY.
    BTN_PRINT:SENSITIVE = TRUE.
    BTN_EXCEL:SENSITIVE = TRUE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Excel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Excel Dialog-Frame
ON CHOOSE OF Btn_Excel IN FRAME Dialog-Frame /* Send to Excel */
DO:
 IF CBX_REF = "" THEN do:
    MESSAGE "You have to choose the reference first!".
    RETURN NO-APPLY.
 END.
 ELSE
   RUN ExportToExcel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Dialog-Frame
ON CHOOSE OF Btn_Print IN FRAME Dialog-Frame /* Print */
DO:
 IF CBX_REF = "" THEN do:
    MESSAGE "You have to choose the reference first!".
    RETURN NO-APPLY.
 END.
 ELSE DO:
      DEF VAR vFilter AS CHAR NO-UNDO.
      DEF VAR vStatus AS CHAR NO-UNDO.
      
      IF RSet_Status:SCREEN-VALUE = "1" THEN DO:
        vStatus = "PAID".
      END.
      ELSE DO:
        vStatus = "UNPAID".
      END.
      
      FOR EACH T-PAYMENT NO-LOCK:
        
        CREATE DocDet.
        ASSIGN
          
          DOCDET.DocType        = "41"
          DOCDET.Pol_SerNo      = INT(GC_Station)
          DOCDET.Det_Section    = cCur
          DOCDET.Sub_SerNo      = integer(iPIN)
          DOCDET.Det_Fld1       = cName
          DOCDET.Det_Fld2       = STRING(dDueDate, "99/99/9999")
          DOCDET.Det_Fld3       = STRING(dPaidDate, "99/99/9999")
          DOCDET.Det_Fld4       = STRING(nFCAmt,">>>,>>>,>>9.99<")
          DOCDET.Det_Fld5       = STRING(nFCPaid,">>>,>>>,>>9.99<").
          DOCDET.Det_Fld6       = "STATISTICS FOR " + TRIM(vStatus) + " " + CAPS(CBX_REF:SCREEN-VALUE).
            
        T-Payment.vRecID = RecID(DocDet).
        RELEASE DOCDET. 
        
      END.
      
      vfilter = "DOCDET.pol_serno = " + GC_Station + 
                " AND DOCDET.DocType = '" + "41" + "'".
      
      ASSIGN
         LC_RepLib = {&REP_LIB}
         LC_RepName = {&REP_NAME2}
         LC_Title = {&Rep_Desc}
         LC_OtherParameters = ""
         LI_Copies = 0 /* Set to 0 to enable the user to choose */
         LC_FilterType = "O" /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
         LC_Filter = "DOCDET.pol_serno = " + GC_Station + 
                     " AND DOCDET.DocType = '" + "41" + "'".
       
       IF GL_DEVELOP THEN MESSAGE LC_RepLib skip
                                  LC_RepName skip
                                  lc_filter.
       
       /* Call the report engine routine: */
       IF CAN-FIND(FIRST T-PAYMENT) THEN DO:
         run UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies).
       END.
    
      FOR EACH T-Payment:
        FIND DOCDET WHERE RECID(DOCDET) = T-PAYMENT.vRecID No-ERROR.
        IF AVAILABLE DOCDET THEN DO:
          DELETE DOCDET.
        END.
      END.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CBX_Ref
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CBX_Ref Dialog-Frame
ON VALUE-CHANGED OF CBX_Ref IN FRAME Dialog-Frame /* Reference */
DO:
  BTN_PRINT:SENSITIVE = FALSE.
  BTN_EXCEL:SENSITIVE = FALSE.
  ASSIGN CBX_Ref.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dFromDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dFromDate Dialog-Frame
ON LEAVE OF dFromDate IN FRAME Dialog-Frame /* From */
DO:
  ASSIGN {&SELF-NAME}.

  IF TRIM(dFromDate:SCREEN-VALUE) = "/  /"  OR dFromDate > TODAY OR dFromDate < TODAY - 3600 THEN DO:
     MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dFromDate Dialog-Frame
ON RETURN OF dFromDate IN FRAME Dialog-Frame /* From */
DO:
  ASSIGN {&SELF-NAME}.

  IF TRIM(dFromDate:screen-value) = "/  /"  OR dFromDate > TODAY OR dFromDate < TODAY - 3600 THEN DO:
     MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dToDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dToDate Dialog-Frame
ON LEAVE OF dToDate IN FRAME Dialog-Frame /* To */
DO:
  ASSIGN {&SELF-NAME}.
   
  IF TRIM(dToDate:SCREEN-VALUE) = "/  /" OR dToDate > TODAY OR dToDate < dFromDate THEN DO:
     MESSAGE "Please enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dToDate Dialog-Frame
ON RETURN OF dToDate IN FRAME Dialog-Frame /* To */
DO:
  ASSIGN {&SELF-NAME}.
   
  IF TRIM(dToDate:SCREEN-VALUE) = "/  /" OR dToDate > TODAY OR dToDate < dFromDate THEN DO:
     MESSAGE "Please enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RSet_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RSet_Status Dialog-Frame
ON LEAVE OF RSet_Status IN FRAME Dialog-Frame
DO:
  ASSIGN
    RSet_Status.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RSet_Status Dialog-Frame
ON VALUE-CHANGED OF RSet_Status IN FRAME Dialog-Frame
DO:
  
  IF RSet_Status:SCREEN-VALUE = "1" THEN DO:
    ASSIGN
      TDisplay:SCREEN-VALUE = " Paid Date"
      TDisplay:FGCOLOR      = 1
      dToDate:HIDDEN        = FALSE
      dToDAte:SENSITIVE     = TRUE
      dFromDate:Label       = "From".
     
  END.
  ELSE DO:
    ASSIGN
      TDisplay:SCREEN-VALUE = " Unpaid"
      TDisplay:FGCOLOR      = 12
      dToDate:HIDDEN        = TRUE
      dFromDate:Label       = "As at".
  END.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Main-Brw
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  
  RUN enable_UI.
  ASSIGN
    TDisplay:SCREEN-VALUE = " Paid Date"
    TDisplay:FGCOLOR      = 1
    dFromDate             = date(month(today),1,year(today))
    dToDate               = today.
  
  DISPLAY dFromDate dToDate WITH FRAME Dialog-Frame.  
  FOR EACH CODES WHERE Tbl_Name = "_UnpaidReport" NO-LOCK:
    IF cItem <> "" THEN Do:
      ASSIGN
        cItem = cItem + "," + TRIM(CODES.Eng_Full)
        cList = cList + "," + TRIM(CODES.Frn_Full).
        CBX_Ref:LIST-ITEMS = cItem.
    END.
    ELSE DO:
      ASSIGN
        cItem = TRIM(CODES.Eng_Full)
        cList = TRIM(CODES.Frn_Full).
        CBX_Ref:ADD-LAST(cItem).
    END.
  END.
 
  WAIT-FOR CHOOSE OF Btn_Close.
END.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&IF "{&MENU_RUN}" = "yes" &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF
&ENDIF

RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame _DEFAULT-DISABLE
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
  HIDE FRAME Dialog-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame _DEFAULT-ENABLE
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
  DISPLAY RSet_Status CBX_Ref dFromDate dToDate iDone TDisplay 
      WITH FRAME Dialog-Frame.
  ENABLE RSet_Status Btn_Print Btn_Close Btn_Excel CBX_Ref Bn_Get dFromDate 
         dToDate Main-Brw 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel Dialog-Frame 
PROCEDURE ExportToExcel :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME Dialog-Frame:  

DEF VAR vStatus AS CHAR NO-UNDO.
  IF RSet_Status:SCREEN-VALUE = "1" THEN DO:
    vStatus = "PAID".
  END.
  ELSE DO:
    vStatus = "UNPAID".
  END.

/*R-PayStatsH*/
ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "R-PayStatsH.TXT".
OUTPUT STREAM DataStream TO VALUE(LC_FileName).
EXPORT STREAM DataStream DELIMITER ","
       GC_CoName
       GC_UserID
       "D" + STRING(TODAY,"99/99/9999")
       "T" + STRING(Time, "HH:MM").
ASSIGN cSheetsList = LC_FileName
       cDestSheetCol = ""
       cXLSNRec      = "1".
FOR EACH DOCDET WHERE DOCDET.DocType = "41" AND DOCDET.Pol_SerNo = INT(GC_Station):
    DELETE DOCDET.
END.

OUTPUT STREAM DataStream CLOSE.


/*R-PayStats*/
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "R-PayStats.TXT"
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".
OUTPUT STREAM DataStream TO VALUE(LC_FileName).
ASSIGN LI_Nbr        = 0.

FOR EACH T-PAYMENT NO-LOCK:
    CREATE DocDet.
    ASSIGN
      DOCDET.DocType        = "41"
      DOCDET.Pol_SerNo      = INT(GC_Station)
      DOCDET.Det_Section    = cCur
      DOCDET.Sub_SerNo      = integer(iPIN)
      DOCDET.Det_Fld1       = cName
      DOCDET.Det_Fld2       = string(dDueDate,"99/99/9999")
      DOCDET.Det_Fld3       = string(dPaidDate,"99/99/9999")
      DOCDET.Det_Fld4       = STRING(nFCAmt,">>>,>>>,>>9.99<")
      DOCDET.Det_Fld5       = STRING(nFCPaid,">>>,>>>,>>9.99<").
      DOCDET.Det_Fld6       = "STATISTICS FOR " + TRIM(vStatus) + " " + CAPS(CBX_REF:SCREEN-VALUE).
    T-Payment.vRecID = RecID(DocDet).
    RELEASE DOCDET. 
    
END.

FOR EACH DOCDET WHERE DOCDET.DocType = "41" AND DOCDET.Pol_SerNo = INT(GC_Station) NO-LOCK:
        EXPORT STREAM DataStream DELIMITER "," 
                            DOCDET.Sub_SerNo           
                            DOCDET.DET_Fld1
                            DOCDET.DET_Fld2
                            DOCDET.Det_Fld3
                            DOCDET.Det_Section    
                            DOCDET.DET_Fld4
                            DOCDET.DET_Fld5
                            DOCDET.DET_Fld6.
        ASSIGN LI_Nbr   = LI_NBR + 1.    
       /* message det_fld2 det_fld3.      */
END. 
OUTPUT STREAM DataStream CLOSE.

ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = {&path_name} + "Statistics.xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "Statistics.xls"
       cXLSCaption = "IMS.2 Statistics"
       iXLSSetupSheet = 3
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Dialog-Frame:handle.
RUN CreateExcel.

FOR EACH DOCDET WHERE DOCDET.DOCTYPE = "41" AND DOCDET.Pol_SerNo = INT(GC_Station):
    DELETE DOCDET.
END.
  
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery Dialog-Frame 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

  
  FOR EACH T-Payment:
      DELETE T-PAYMENT.
  END.    
  DO WITH FRAME Dialog-Frame:
     cReference = ENTRY(LOOKUP(CBX_Ref,CBX_Ref:LIST-ITEMS),cList,",").   
     iDone      = 0.
  END.
  
  DEF VAR i AS INT.
  DO i = 1 TO NUM-ENTRIES(cReference, ";"):
    IF RSet_Status:SCREEN-VALUE IN FRAME Dialog-Frame = "1" THEN DO:
      FOR EACH UNPAID WHERE UNPAID.PaidDate   >= dFromDate
                        AND UNPAID.PaidDate   <= dToDate
                        AND UNPAID.ReferCode   = ENTRY(i, cReference,";")
                        AND (UNPAID.Prm_Status = "P" OR UNPAID.Prm_Status = "W") No-LOCK:

        FIND PERSONS WHERE PERSONS.PIN = UNPAID.PIN NO-LOCK NO-ERROR.
        FIND CURRENCY WHERE CURRENCY.Cur_Code = UNPAID.Cur_Code No-LOCK NO-ERROR.
       
        FIND T-PAYMENT WHERE T-Payment.iPIN = string(string(UNPAID.PIN,">>>>>>>9"))
                         AND T-Payment.cCur = CURRENCY.Cur_Short NO-ERROR.
        DO WITH FRAME Dialog-Frame:
           iDone = iDone + 1.
           iDone:SCREEN-VALUE = STRING(iDone).
        END.        
        IF NOT AVAILABLE T-Payment THEN DO:
          CREATE T-Payment.
          ASSIGN
            T-Payment.iPIn      = trim(string(UNPAID.PIN,">>>>>>>9"))
            T-Payment.dPaidDate = UNPAID.PaidDate
            T-Payment.dDueDate  = UNPAID.DueDate
            T-Payment.cCur      = CURRENCY.Cur_Short
            T-Payment.nFCAmt    = ABS(UNPAID.TotalFC)
            T-Payment.nFCPaid   = ABS(UNPAID.PaidFC).
          IF AVAILABLE PERSONS THEN  
            T-Payment.cName     = FirstName + " " + Family.
          ELSE 
            T-Payment.cName     = "Not Found".
        END.
        ELSE DO:
          ASSIGN
            T-Payment.nFCAmt    = T-Payment.nFCAmt  + ABS(UNPAID.TotalFC)
            T-Payment.nFCPaid   = T-Payment.nFCPaid + ABS(UNPAID.PaidFC).
        
        END.

      END.
    END.
    ELSE DO:
    
      FOR EACH UNPAID WHERE UNPAID.DueDate    <= dFromDate
                        AND UNPAID.ReferCode   = ENTRY(i, cReference, ";")
                        AND UNPAID.Prm_Status = "U" No-LOCK:
  
        FIND PERSONS WHERE PERSONS.PIN = UNPAID.PIN NO-LOCK NO-ERROR.
        FIND CURRENCY WHERE CURRENCY.Cur_Code = UNPAID.Cur_Code No-LOCK NO-ERROR.

        FIND T-PAYMENT WHERE T-Payment.iPIN = trim(string(UNPAID.PIN ,">>>>>>>9"))
                         AND T-Payment.cCur = CURRENCY.Cur_Short NO-ERROR.
                         
        DO WITH FRAME Dialog-Frame:
           iDone = iDone + 1.
           iDone:SCREEN-VALUE = STRING(iDone).
        END.             
                            
        IF NOT AVAILABLE T-Payment THEN DO:
          CREATE T-Payment.
          ASSIGN
            T-Payment.iPIn      = trim(string(UNPAID.PIN,">>>>>>>9"))
            T-Payment.dPaidDate = UNPAID.PaidDate
            T-Payment.dDueDate  = UNPAID.DueDate
            T-Payment.cCur      = CURRENCY.Cur_Short
            T-Payment.nFCAmt    = ABS(UNPAID.TotalFC)
            T-Payment.nFCPaid   = ABS(UNPAID.PaidFC).
          IF AVAILABLE PERSONS THEN 
             T-Payment.cName    = FirstName + " " + Family.
        END.
        ELSE DO:
          ASSIGN
            T-Payment.nFCAmt    = T-Payment.nFCAmt  + ABS(UNPAID.TotalFC)
            T-Payment.nFCPaid   = T-Payment.nFCPaid + ABS(UNPAID.PaidFC).
        END.
      END.
    END.  
  END.
  {&OPEN-QUERY-MAIN-BRW}

BTN_PRINT:SENSITIVE = TRUE.
BTN_EXCEL:SENSITIVE = TRUE.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


