&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS C-Win 
/*------------------------------------------------------------------------

  File: DEV\COSETTE\R-FacClm.w

  Description: Monthly Facultative Claims Settlement

  Input Parameters:
      <none>

  Output Parameters:
      <none>

  Author: Cosette AR

  Created: 08/05/2001

------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* Create an unnamed pool to store all the widgets created 
     by this procedure. This is a good default which assures
     that this procedure's triggers and internal procedures 
     will execute in this procedure's storage, and that proper
     cleanup will occur on deletion of the procedure. */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\VoidWin.i}
{incl\GetProg.i}

/* Parameters Definitions ---                                           */
&SCOPED-DEFINE MENU_RUN     yes

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */

&SCOPED-DEFINE REP_NAME     "Facultative Claims"
&SCOPED-DEFINE REP_DESC     "Monthly Facultative D/R Notes"
&SCOPED-DEFINE REP_TABLE    CLAIMDET
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "INSUR\REPORTS\AROPE\"
&SCOPED-DEFINE PROG_NAME    "R-FacClm.w"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "insur\reports\arope\reports0.prl"

DEF VAR LC_Work             AS CHAR         NO-UNDO.
def var LC_Return           as Char         no-undo.
DEF VAR myTitle             as char         no-undo.
DEF VAR PB_NRecords         AS INT          NO-UNDO.

/* Local Variable Definitions ---                                       */
DEF VAR LC_Program      AS CHAR  NO-UNDO.
DEF VAR LC_Report       AS CHAR  NO-UNDO.
DEF VAR LC_Filter       AS CHAR  NO-UNDO.

DEF VAR Lc_Mois    AS CHAR NO-UNDO.
DEF VAR Li_Mois    AS INT  NO-UNDO.
DEF VAR m          AS INT  NO-UNDO.
DEF VAR Ld_Amt     AS DEC  NO-UNDO.
DEF VAR Ld_AmtPaid AS DEC  NO-UNDO.
DEF VAR Li_Nbr     AS INT  NO-UNDO.
DEF VAR Ld_OS      AS DEC  NO-UNDO.
DEF VAR Ld_Sum     AS DEC  NO-UNDO.

DEF NEW SHARED TEMP-TABLE T-FAC 
FIELD T-Pin      AS INT
FIELD T-Product  AS CHAR
FIELD T-PolicyNo AS INT
FIELD T-PolSerno AS INT
FIELD T-ClmSerno AS INT
FIELD T-ClmFile  AS CHAR
FIELD T-ClmSer   AS INT
FIELD T-ClmStat  AS CHAR
FIELD T-Date     AS DATE 
FIELD T-Pct      AS DEC
FIELD T-Amt      AS DEC
FIELD T-AmtPaid  AS DEC
FIELD T-SumIns   AS DEC
FIELD T-Out      AS DEC 
FIELD T-Cur      AS CHAR
INDEX I-INDEX    IS  UNIQUE PRIMARY
      T-Pin      ASCENDING
      T-ClmSerno ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-84 Btn_Print CmbMonth CmbYear ~
Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS CmbMonth CmbYear Lc_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR C-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 15 BY 1.14.

DEFINE BUTTON Btn_Print 
     LABEL "Print" 
     SIZE 15 BY 1.14.

DEFINE VARIABLE CmbMonth AS CHARACTER FORMAT "X(256)":U 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS " "
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE CmbYear AS CHARACTER FORMAT "X(256)":U 
     LABEL "Year" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS " "
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE Lc_Status AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 66.4 BY 1.24
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-84
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31.2 BY 3.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Frame
     Btn_Print AT ROW 1.62 COL 53.6
     CmbMonth AT ROW 1.76 COL 10.4 COLON-ALIGNED
     CmbYear AT ROW 3.05 COL 10.4 COLON-ALIGNED
     Btn_Cancel AT ROW 3.05 COL 53.6
     Lc_Status AT ROW 4.81 COL 2.4 NO-LABEL
     RECT-84 AT ROW 1.48 COL 2.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 69.8 BY 5.52.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW C-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "Reinsurers Receipts"
         COLUMN             = 32.2
         ROW                = 7.24
         HEIGHT             = 5.38
         WIDTH              = 69.6
         MAX-HEIGHT         = 26.33
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.33
         VIRTUAL-WIDTH      = 160
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME Main-Frame
                                                                        */
/* SETTINGS FOR FILL-IN Lc_Status IN FRAME Main-Frame
   NO-ENABLE ALIGN-L                                                    */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
THEN C-Win:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON END-ERROR OF C-Win /* Reinsurers Receipts */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON WINDOW-CLOSE OF C-Win /* Reinsurers Receipts */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel C-Win
ON CHOOSE OF Btn_Cancel IN FRAME Main-Frame /* Cancel */
DO:
  APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print C-Win
ON CHOOSE OF Btn_Print IN FRAME Main-Frame /* Print */
DO:
  RUN SetProgressBar(0).
  FOR EACH T-FAC:
    DELETE T-FAC.
  END.
  RUN PrintDoc.
  ASSIGN Lc_Status:SCREEN-VALUE = "".
  
   ASSIGN LC_Work = "Generated Report: " + {&REP_DESC}
          Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint...".
   RUN SysLog IN DQ-LIB1 (LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbYear C-Win
ON VALUE-CHANGED OF CmbYear IN FRAME Main-Frame /* Year */
DO:

  ASSIGN {&SELF-NAME}.

  IF INTEGER(CmbYear:SCREEN-VALUE) < YEAR(TODAY) THEN DO:
    ASSIGN CmbMonth:LIST-ITEMS = "January,February,March,April,May,June,July,August,September,October,November,December".
    Assign Cmbmonth:screen-value = Cmbmonth:entry (1).
  END.
  ELSE DO:
  ASSIGN Lc_Mois = "".
    do li_mois = 1 to month(today) - 1:
       lc_mois = lc_mois + "," + entry(li_mois,"January,February,March,April,May,June,July,August,September,October,November,December",",").
    end.
    lc_mois = (if month(today) = 1 then "January,February,March,April,May,June,July,August,September,October,November,December"
                                   else substring(lc_mois,2)).
    
    Assign CmbMonth:list-items = LC_Mois
           Cmbmonth:screen-value = Cmbmonth:entry (1).
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK C-Win 


/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN enable_UI.
  
   lc_mois = "".
   do li_mois = 1 to month(today) - 1:
      lc_mois = lc_mois + "," + entry(li_mois, 
                "January,February,March,April,May,June,July,August,September,October,November,December",
                ",").
   end.
   lc_mois = (if month(today) = 1 then "January,February,March,April,May,June,July,August,September,October,November,December"
                                  else substring(lc_mois,2)).
    
   Assign CmbMonth:list-items = LC_Mois.
   IF month(today) = 1 then do:
    assign CmbYear:list-items = string(year(today)).
        do m = 1 to 10:
            assign CmbYear:list-items = CmbYear:list-items + "," + string(year(today) - m).
        end.
   end.
   ELSE do:
    assign cmbyear:list-items = string(year(today)).
        do m = 1 to 10:
            assign CmbYear:list-items = CmbYear:list-items + "," + string(year(today) - m).
        end.
   end.

   Assign Cmbmonth:screen-value = Cmbmonth:entry (1)
          Cmbyear:screen-value  = Cmbyear:entry (1).
  
  IF NOT THIS-PROCEDURE:PERSISTENT THEN
    WAIT-FOR CLOSE OF THIS-PROCEDURE.

END.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&IF "{&MENU_RUN}" = "yes" &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanDocDet C-Win 
PROCEDURE CleanDocDet :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

FOR EACH DOCDET WHERE DOCDET.DOCTYPE = "CF":
    DELETE DOCDET.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI C-Win _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
  THEN DELETE WIDGET C-Win.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI C-Win _DEFAULT-ENABLE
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
  DISPLAY CmbMonth CmbYear Lc_Status 
      WITH FRAME Main-Frame IN WINDOW C-Win.
  ENABLE RECT-84 Btn_Print CmbMonth CmbYear Btn_Cancel 
      WITH FRAME Main-Frame IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-Main-Frame}
  VIEW C-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintDoc C-Win 
PROCEDURE PrintDoc :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
DEF VAR dBegin AS DATE NO-UNDO.
DEF VAR dEnd   AS DATE NO-UNDO.
    
    dBegin = DATE(LOOKUP(CmbMonth:SCREEN-VALUE,CmbMonth:LIST-ITEMS,","),1,INTEGER(CmbYear:SCREEN-VALUE)).
    RUN LIB\LASTDATE.P (MONTH(dBegin), YEAR(dBegin), OUTPUT dEnd).
    FOR EACH CLAIMDET WHERE CLAIMDET.RecDate >= dBegin 
                        AND CLAIMDET.RecDate <= dEnd
                        AND CLAIMDET.RecType > "1" NO-LOCK,
        EACH CLAIMS OF CLAIMDET NO-LOCK,
        EACH FACESS WHERE FACESS.Pol_Serno = CLAIMS.Pol_Serno AND 
                          FACESS.CSerno    = CLAIMDET.ClaimSerial NO-LOCK:

            FIND T-FAC WHERE T-FAC.T-PIN = FACESS.PIN AND T-FAC.T-ClmSerno = CLAIMDET.ClaimSerno NO-ERROR.
            IF NOT AVAILABLE T-FAC THEN DO:
               CREATE T-FAC.
               ASSIGN T-FAC.T-Pin      = FACESS.Pin
                      T-FAC.T-Product  = CLAIMS.Product
                      T-FAC.T-PolicyNo = CLAIMS.Policy_No
                      T-FAC.T-PolSerno = FACESS.Pol_Serno
                      T-FAC.T-ClmSerno = CLAIMDET.ClaimSerno
                      T-FAC.T-ClmFile  = CLAIMS.Sub_Journal + "/" + STRING(CLAIMS.ClaimYear) + "/" + STRING(CLAIMS.ClaimNo)
                      T-FAC.T-ClmStat  = CLAIMS.ClaimStatus
                      T-FAC.T-Date     = CLAIMS.DateOccured
                      T-FAC.T-Pct      = FACESS.CededPct
                      T-FAC.T-Cur      = CLAIMDET.Cur_Code
                      T-FAC.T-ClmSer   = FACESS.CSerno
                      T-FAC.T-Out      = (CLAIMS.ClaimEval[1] - CLAIMS.ClaimPaid[1]) 
                              + (CLAIMS.FeesEval[1] - (CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1])).
            END.
            ASSIGN    T-FAC.T-Amt      = T-FAC.T-Amt + FACESS.CededPrem 
                      T-FAC.T-AmtPaid  = T-FAC.T-AmtPaid + CLAIMDET.FC_Amount.
    RUN SetProgressBar(1).
    END.
    LD_SUM = 0.
    FOR EACH T-FAC, 
        EACH CESSION WHERE CESSION.Product   = T-FAC.T-Product AND
                           CESSION.Policy_No = T-FAC.T-PolicyNo AND
                           CESSION.Pol_Serno = T-FAC.T-PolSerno AND
                           CESSION.Cserno    = T-FAC.T-ClmSer NO-LOCK BREAK BY T-FAC.T-Pin BY T-FAC.T-ClmSerno:
        ASSIGN LD_SUM = LD_SUM + CESSION.Sum_Insured.                   
        IF LAST-OF(T-FAC.T-ClmSerno) THEN DO:
           ASSIGN T-FAC.T-SumIns   = LD_Sum.
           ASSIGN LD_SUM = 0.
        END.   
    END.
                           
RUN CleanDocDet.
FOR EACH DOCPRINT WHERE DOCPRINT.DOCTYPE = "CF":
    DELETE DOCPRINT.
END.

FOR EACH T-FAC NO-LOCK:

    FIND DOCPRINT WHERE DOCPRINT.DOCTYPE   = "CF" /***Claim Facultative***/
                    AND DOCPRINT.Pol_Serno = T-FAC.T-PolSerno 
                    AND DOCPRINT.Sub_Serno = T-FAC.T-pin NO-ERROR.
    IF NOT AVAILABLE DOCPRINT THEN DO:
       CREATE DOCPRINT.
       ASSIGN DOCPRINT.DocType     = "CF"
              DOCPRINT.Pol_SerNo   = T-FAC.T-PolSerNo
              DOCPRINT.Sub_SerNo   = T-FAC.T-Pin
              DOCPRINT.Product     = T-FAC.T-Product
              DOCPRINT.WordDoc     = "C-RCPT"
              DOCPRINT.WordHdr     = "C-RCPT"
              DOCPRINT.CreatedOn   = TODAY
              DOCPRINT.DocLang     = "0" 
              DOCPRINT.IsPrinted   = no
              DOCPRINT.PrintedBy   = 0
              DOCPRINT.PrintedOn   = ?
              DOCPRINT.ReprintBy   = 0
              DOCPRINT.ReprintOn   = ?
              DOCPRINT.Reprints    = 0.
    END.
    FIND DOCDET WHERE DOCDET.DOCTYPE   = "CF" /***Claim Facultative***/
                    AND DOCDET.Pol_Serno = T-FAC.T-PolSerno 
                    AND DOCDET.Sub_Serno = T-FAC.T-Pin NO-ERROR.
    IF NOT AVAILABLE DOCDET THEN DO: 
        Create Docdet.
        Assign Docdet.DocType      = "CF"
               Docdet.Pol_SerNo    = T-FAC.T-PolSerno
               Docdet.Sub_SerNo    = T-FAC.T-Pin
               Docdet.Det_Section  = T-FAC.T-Product
               Docdet.Det_Type     = IF SUBSTRING(TRIM(STRING(T-FAC.T-Amt,"->>,>>>,>>9.99")),1,1) = "-" THEN "P" ELSE "R"
               /*Docdet.Det_Seq      = */
               Docdet.DEt_Fld1     = STRING(T-FAC.T-DATE,"99/99/9999") + "|" + STRING(dEnd,"99/99/9999")
               Docdet.Det_fld2     = STRING(T-FAC.T-Pct)
               Docdet.Det_Fld3     = STRING(ABSOLUTE(T-FAC.T-Amt),"->>,>>>,>>9.99") + "|" + STRING(T-FAC.T-AmtPaid,">>,>>>,>>9.99")
               Docdet.Det_Fld4     = STRING(T-FAC.T-SumIns,">>,>>>,>>9") + "|" + STRING(T-FAC.T-Out,">>,>>>,>>9.99")
               Docdet.Det_Fld5     = T-FAC.T-Cur + "|" + T-FAC.T-ClmStat
               Docdet.DEt_Fld6     = T-FAC.T-ClmFile.
    END.
        
END.
        
        
        ASSIGN LC_Program = GetProgram("insur\reports\reports0.prl", GL_Develop)
               LC_Report  = "Fac_ReClaim"
               LC_Filter  = "DOCPRINT.DocType = " + '"CF"'.
    
        IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
           MESSAGE "Library:" LC_Program SKIP
                   "Report:"  LC_Report  SKIP
                   "Filter:"  LC_Filter  SKIP.
        END.
        /* Call Report Engine Here */
        IF GL_NetWork THEN DO: 
           RUN util\R-Print.w (LC_Program,    /* Library Name */
                               LC_Report,     /* Report Name */
                               "Statements Printing...",
                               "O",           /* Override Filter */
                               LC_Filter,     /* Filter */
                               "",            /* Parameters */
                               0).            /* #Copies */
       END.

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar C-Win 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Note: IF iIncrementValue = 0 Then Reser P-Bar to 0.
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.
DO WITH FRAME Main-Frame:
   IF iIncrementValue = 0 THEN
      ASSIGN LC_STATUS   = "Wait..."
             pb_nrecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue.
      
   IF PB_NRecords MODULO 5 = 0 THEN DO:
      LC_STATUS = LC_STATUS + ">".
      DISPLAY LC_STATUS.
      IF LENGTH(LC_STATUS) > 65 THEN 
         LC_STATUS = "".
   END.
      
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


