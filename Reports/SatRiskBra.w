&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: dev\Wassim\BraTot.w
         
  Description: Claims paid amounts before and after deductible. 
               
       Author: Wassim EL-DEEK
 
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE REP_NAME     "SatTot.txt"
&SCOPED-DEFINE REP_DESC     "Totals Subfyl By Branch"
&SCOPED-DEFINE REP_TABLE    SUBFYL
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "Reports\"
&SCOPED-DEFINE PROG_NAME    "SatTot"
&SCOPED-DEFINE REP_TEMP     "SatTot.XLS"

DEF VAR LC_Work             AS CHAR         NO-UNDO.

{incl\ExcelDef.i}
{INCL\MAKEREP.I}

/* Local Variable Definitions ---          */

DEF VAR FromMon               AS INT  NO-UNDO.
DEF VAR FromDAY               AS INT  NO-UNDO.
DEF VAR FromYEAR              AS INT  NO-UNDO.
DEF VAR LC_FileName           AS CHAR NO-UNDO.  
DEF VAR FstYear               AS INT  NO-UNDO.  
DEF VAR SecYear               AS INT  NO-UNDO.
DEF VAR TrdYear               AS INT  NO-UNDO.
DEF VAR TheLim                AS INT  NO-UNDO.

DEF TEMP-TABLE SUBTOT
    FIELD BRANCH    AS  CHAR
    FIELD BRDESC    AS  CHAR
    FIELD CURR      AS  CHAR
    FIELD CURRDESC  AS  CHAR
    FIELD AMNT      AS  DEC
   INDEX SUBIND IS UNIQUE PRIMARY 
        BRDESC ASCENDING
        BRANCH ASCENDING
        CURR   ASCENDING.


DEF STREAM R-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Print-2 cmb-Year LC-DESC Btn_Print ~
Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS cmb-Year LC-DESC 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 19 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     LABEL "Print Sum At Risk" 
     SIZE 19 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print-2 
     LABEL "Print Sum Ins." 
     SIZE 19.2 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE cmb-Year AS INTEGER FORMAT ">>>9":U INITIAL 2000 
     LABEL "Year" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "1999" 
     SIZE 24 BY 1 NO-UNDO.

DEFINE VARIABLE LC-DESC AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 51.4 BY 1.1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 74.4 BY 4.91.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Btn_Print-2 AT ROW 1.81 COL 56.2 HELP
          "Generate Report"
     cmb-Year AT ROW 1.86 COL 8 COLON-ALIGNED
     LC-DESC AT ROW 4.62 COL 1.4 COLON-ALIGNED NO-LABEL
     Btn_Print AT ROW 3.14 COL 56.4 HELP
          "Generate Report"
     Btn_Cancel AT ROW 4.57 COL 56.4
     RECT-3 AT ROW 1.19 COL 2.4
     SPACE(0.79) SKIP(0.18)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Production By Line"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
   Custom                                                               */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Production By Line */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Production By Line */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Production By Line */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Print Sum At Risk */
DO:
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   
   FOR EACH SUBTOT:
        DELETE SUBTOT.
   END. 
 
   RUN Generate("Rsk").
   ASSIGN LC_Work = "Generated Report : " + {&Rep_Name}
          Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint Sum at Risk".
   APPLY "ENTRY" TO BTN_CANCEL.
   RUN SysLog IN DQ-LIB1 (LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print-2 Main-Dlg
ON CHOOSE OF Btn_Print-2 IN FRAME Main-Dlg /* Print Sum Ins. */
DO:
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   
   FOR EACH SUBTOT:
        DELETE SUBTOT.
   END. 
 
   RUN Generate("Sum").
   ASSIGN LC_Work = "Generated Report : " + {&Rep_Name}
          Btn_Cancel:LABEL = "Close"
          Btn_Print-2:LABEL  = "Reprint Sum Ins.".
   APPLY "ENTRY" TO BTN_CANCEL.
   RUN SysLog IN DQ-LIB1 (LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   
   ASSIGN TheLim = 40
          FromDAY = DAY(TODAY)
          FromMon = MONTH(TODAY)
          FromYEAR = YEAR(TODAY)
          FstYear = YEAR(TODAY)
          SecYear = FstYear - 1
          TrdYear = FstYear - 2
          cmb-Year:LIST-ITEMS = STRING(FstYear) + "," + STRING(SecYear) + "," + STRING(TrdYear).
   
   
   
   
   {incl\ExclProc.i}
   
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg _DEFAULT-DISABLE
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
  HIDE FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg _DEFAULT-ENABLE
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
  DISPLAY cmb-Year LC-DESC 
      WITH FRAME Main-Dlg.
  ENABLE Btn_Print-2 cmb-Year LC-DESC Btn_Print Btn_Cancel 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate Main-Dlg 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER SumOrRsk    AS  CHAR    NO-UNDO.

DEF VAR LI_NBR          AS INT  NO-UNDO.
DEF VAR VTITLE          AS CHAR NO-UNDO.
DEF VAR vHeader         AS CHAR NO-UNDO.
DEF VAR dFrom           AS DATE NO-UNDO.
DEF VAR dTo             AS DATE NO-UNDO.

DO WITH FRAME MAIN-DLG:
    
   ASSIGN LC_FileName = GC_Dir + "BrsTot.TXT"
          vHeader = IF SumOrRsk = "Rsk" THEN "Sum At Risk By Line "
                    ELSE "Production By Line".
       
 
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
   
    EXPORT STREAM DataStream DELIMITER ","
           GC_CoName
           GC_UserID
           "D" + STRING(TODAY,"99/99/9999")
           "T" + STRING(Time, "HH:MM").
    ASSIGN cSheetsList = LC_FileName
           cDestSheetCol = ""
           cXLSNRec      = "1".

    OUTPUT STREAM DataStream CLOSE.

    ASSIGN LC_FileName   = GC_Dir + {&REP_NAME}
           LI_Nbr = 0
           cSheetsList   = cSheetsList + "," + LC_FileName
           cDestSheetCol = cDestSheetCol + ",".
    
   
   ASSIGN DFROM = DATE(1,1,cmb-Year)
          dto   = DATE(12,31,cmb-Year).

   IF SumOrRsk = "Rsk" THEN DO:
        ASSIGN vTitle = "Total Sum at Risk".
        FOR EACH JOURNAL NO-LOCK,
            EACH SUBFYL WHERE SUBFYL.Sub_Journal = JOURNAL.SUB_JOURNAL 
                          AND SUBFYL.Issued >= dFrom  
                          AND SUBFYL.Issued <= dTo NO-LOCK,
            EACH POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK,
            EACH CESSION WHERE /*CESSION.CSerNo = POLCOM.Policy_Seq * 100 AND CESSION.Rec_Sign = "0"
                               AND*/ CESSION.PRODUCT = POLCOM.PRODUCT AND CESSION.POLICY_NO = POLCOM.POLICY_NO
                               AND CESSION.POL_SERNO = POLCOM.POL_SERNO NO-LOCK:
            
            FIND FIRST SUBTOT WHERE SUBTOT.BRANCH = JOURNAL.Sub_Journal
                                AND SUBTOT.CURR   = SUBFYL.Cur_Code NO-LOCK NO-ERROR.
            IF NOT AVAILABLE SUBTOT THEN DO:
                 CREATE SUBTOT.
                 ASSIGN SUBTOT.BRANCH = JOURNAL.Sub_Journal
                        SUBTOT.BRDESC = JOURNAL.Descr 
                        SUBTOT.CURR = SUBFYL.Cur_Code
                        SUBTOT.AMNT = CESSION.Sum_at_Risk.
            END.
            ELSE DO:
                 ASSIGN SUBTOT.AMNT = SUBTOT.AMNT + CESSION.Sum_at_Risk.
            END.
            RUN Set_ProgressBar.
        END.
   END.
   ELSE DO:
        ASSIGN vTitle = "Total".
        FOR EACH JOURNAL NO-LOCK,
            EACH SUBFYL WHERE SUBFYL.Sub_Journal = JOURNAL.SUB_JOURNAL 
                          AND SUBFYL.Issued >= dFrom  
                          AND SUBFYL.Issued <= dTo NO-LOCK:
            
            FIND FIRST SUBTOT WHERE SUBTOT.BRANCH = JOURNAL.Sub_Journal 
                                AND SUBTOT.CURR   = SUBFYL.Cur_Code NO-LOCK NO-ERROR.
            IF NOT AVAILABLE SUBTOT THEN DO:
                 CREATE SUBTOT.
                 ASSIGN SUBTOT.BRANCH = JOURNAL.Sub_Journal
                        SUBTOT.BRDESC = JOURNAL.Descr 
                        SUBTOT.CURR = SUBFYL.Cur_Code
                        SUBTOT.AMNT = SUBFYL.FC_Total.
            END.
            ELSE DO:
                 ASSIGN SUBTOT.AMNT = SUBTOT.AMNT + SUBFYL.FC_Total.
            END.
            RUN Set_ProgressBar.
        END.
   END.
  
   OUTPUT TO VALUE (GC_Dir + {&REP_NAME}).
  
   EXPORT DELIMITER "," " " vHeader + STRING(cmb-Year).
                                                               
   EXPORT DELIMITER "," " ". 
   EXPORT DELIMITER "," "Br. CODE" "BRANCH" "CURRENCY" vTitle.
   FOR EACH SUBTOT:
        ASSIGN Li_Nbr = Li_Nbr + 1.
          
        FIND FIRST CURRENCY WHERE CURRENCY.Cur_Code = SUBTOT.CURR NO-LOCK NO-ERROR.
        IF AVAILABLE CURRENCY THEN
            ASSIGN SUBTOT.CURRDESC = CURRENCY.Cur_Short.

        EXPORT DELIMITER "," SUBTOT.BRANCH
                             SUBTOT.BRDESC   
                             SUBTOT.CURRDESC
                             SUBTOT.AMNT.
 
   END.
   OUTPUT CLOSE.

   ASSIGN  li_Nbr = (IF LI_Nbr = 0 then 1 else LI_Nbr)
           cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR + 3,">>>>>>>>9")) 
           cOrgXLS  = {&PATH_NAME} + {&REP_TEMP}
           cXLSFile = GC_Dir + {&REP_TEMP}
           cXLSCaption = "IMS.2 Report Generation"
           iXLSSetupSheet = 3
           iHideSheetsFrom = 2
           lXLSDelFiles = no
           hXLSParentHndl = FRAME Main-Dlg:handle.

    RUN CreateExcel.
    ASSIGN LC-DESC = "Report Generation Sucessfull.".
    DISPLAY LC-DESC.

   RETURN "". 
   
      
  APPLY "CHOOSE" TO Btn_Cancel.
   
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Set_ProgressBar Main-Dlg 
PROCEDURE Set_ProgressBar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
   IF LENGTH(LC-DESC) >= TheLim THEN DO:
        ASSIGN LC-DESC = "".
               DISPLAY LC-DESC WITH FRAME MAIN-DLG. 
   END.
   ELSE DO:
        ASSIGN LC-DESC = LC-DESC + ">".
               DISPLAY LC-DESC WITH FRAME MAIN-DLG.
   END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Main-Dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:

    ASSIGN cmb-Year.                          
                      
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


