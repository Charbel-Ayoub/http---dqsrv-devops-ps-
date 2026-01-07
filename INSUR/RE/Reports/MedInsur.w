&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: Dev\Cosette\MedInsur.w
  Description: Medical Insured Number 
       Author: Cosette A.
 XLS Password: SysAdmin
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\GetProg.i}

&SCOPED-DEFINE MENU_RUN     yes

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ELSE
&IF "{&MENU_RUN}" = "yes" &THEN
{incl\process.i}
&ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE REP_NAME     "Medical Insured Number"
&SCOPED-DEFINE REP_DESC     "Medical Insured Number"
&SCOPED-DEFINE REP_TABLE    POLCOM
&SCOPED-DEFINE REP_SCOPE    T           /* T=Table R=Record */
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   132
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE HEADER_SIZE  12
&SCOPED-DEFINE PATH_NAME    "Insur\Re\Reports\"
&SCOPED-DEFINE PROG_NAME    "MedInsur.w"
&SCOPED-DEFINE REP_TEMP     "MedInsur.XLS"

DEF VAR LL_Halted           AS LOG          NO-UNDO.
DEF VAR PB_NRecords         AS INT          NO-UNDO.
DEF VAR PB_Total            AS INT          NO-UNDO.
DEF VAR LC_Work             AS CHAR         NO-UNDO.
DEF VAR LI_Work             AS INT          NO-UNDO.
DEF VAR LL_Work             AS LOG          NO-UNDO.
DEF VAR i                   AS INT          NO-UNDO.
{incl\ExcelDef.i}
{incl\MakeRep.i}

/* Parameters Definitions ---                                           */
&IF "{&REP_SCOPE}" = "R" &THEN          /* IF Printing 1 Record Only */
&IF DEFINED(UIB_is_Running) NE 0 &THEN
DEF VAR LR_RECID AS RECID NO-UNDO.
FIND FIRST USERS NO-LOCK.
ASSIGN LR_RECID = RECID(USERS).
&ELSE
DEF INPUT PARAMETER LR_RECID AS RECID NO-UNDO.
&ENDIF
&ENDIF

/* Local Variable Definitions ---    */

DEF VAR LC_Program          AS CHAR         NO-UNDO.
DEF VAR LC_FLAG             AS  LOG         NO-UNDO.
Def var D1                  as  Date        NO-UNDO.
Def var D2                  as  Date        NO-UNDO.
Def var nm                  as  integer initial 0   NO-UNDO.
Def var nb                  as  integer initial 0   NO-UNDO.
DEF VAR VFILENAME           AS  CHAR        NO-UNDO.
DEF VAR VTITLE              AS  CHAR        NO-UNDO.
DEF VAR LL_Stopped          AS  LOG         NO-UNDO.
DEF VAR LL_FLAG             AS  LOG INITIAL FALSE NO-UNDO.
DEF VAR LI_NBMois           AS  INT         NO-UNDO.
DEF VAR F                   AS  INT         NO-UNDO.

/**** Logic Variables ******/
DEF BUFFER B-DATE       FOR PRDREP.
DEF BUFFER B-PRODUCT    FOR PRDREP.

/**** Logic Variables ******/

DEF NEW SHARED TEMP-TABLE JOIN-TEMP NO-UNDO LIKE PRDREP.
DEF NEW SHARED TEMP-TABLE EXCL-TEMP NO-UNDO LIKE PRDREP.

Define NEW SHARED TEMP-TABLE T-EXPORT NO-UNDO
FIELD T-Date        as  CHAR
FIELD T-Period      as  CHAR
FIELD T-Product     as  CHAR
FIELD T-ProductDesc as  CHAR
FIELD T-Status      as  CHAR
FIELD T-Number      as  DECIMAL
FIELD T-CanNbr      as  DECIMAL
INDEX I-INDEX       IS  UNIQUE PRIMARY
      T-Date        ASCENDING
      T-Product     ASCENDING
      T-Status      ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-5 CmbYear1 CmbMonth1 Btn_Print CmbYear2 ~
CmbMonth2 Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS CmbYear1 CmbMonth1 CmbYear2 CmbMonth2 ~
LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-6 CmbYear1 CmbMonth1 Btn_Print CmbYear2 CmbMonth2 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD DTOS Main-Dlg 
FUNCTION DTOS RETURNS CHARACTER
  ( /* parameter-definitions */
    input dDate as date)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD SubMonth Main-Dlg 
FUNCTION SubMonth RETURNS DATE
  ( INPUT In_Date   AS DATE, INPUT nMonth AS INTEGER, INPUT lLast AS LOGICAL  /* parameter-definitions */ )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     LABEL "Print" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE CmbMonth1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS " "
     SIZE 21 BY 1 NO-UNDO.

DEFINE VARIABLE CmbMonth2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS " "
     SIZE 21 BY 1 NO-UNDO.

DEFINE VARIABLE CmbYear1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "From Year" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS " "
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE CmbYear2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "To Year" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS " "
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 82 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 64.6 BY 3.05.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     CmbYear1 AT ROW 1.95 COL 14 COLON-ALIGNED
     CmbMonth1 AT ROW 1.95 COL 40 COLON-ALIGNED
     Btn_Print AT ROW 1.95 COL 69.4 HELP
          "Generate Report"
     CmbYear2 AT ROW 3.14 COL 14 COLON-ALIGNED
     CmbMonth2 AT ROW 3.14 COL 40 COLON-ALIGNED
     Btn_Cancel AT ROW 3.33 COL 69.4
     LC_Status AT ROW 4.76 COL 2.8 NO-LABEL
     " Print Period" VIEW-AS TEXT
          SIZE 13 BY .62 AT ROW 1.24 COL 4
     RECT-5 AT ROW 1.48 COL 3
     SPACE(18.19) SKIP(1.51)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Medical Insured Number"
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
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Print IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR COMBO-BOX CmbMonth1 IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR COMBO-BOX CmbMonth2 IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR COMBO-BOX CmbYear1 IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR COMBO-BOX CmbYear2 IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Medical Insured Number */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Medical Insured Number */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Medical Insured Number */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
  def var ll_work as log no-undo.
  
   IF SELF:LABEL = "Stop" THEN DO:
    /*    ASSIGN LL_Work = no.
        MESSAGE "Report is being Generated" SKIP(1)
                "You wish to Stop Printing?" SKIP(1)
           VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          UPDATE LL_Work.
        IF NOT LL_WORK THEN RETURN NO-APPLY.
        ASSIGN LL_Stopped = yes.
        RETURN NO-APPLY.*/
      LL_Halted = yes.      
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Print */
DO:
/*   RUN ValidateForm.   */
   IF RETURN-VALUE <> ""  THEN RETURN NO-APPLY.
   
   /* Count Records */
      
   ASSIGN Btn_Cancel:LABEL = "Stop"
          LC_Status:SCREEN-VALUE = "Generating Report..."
          LL_Halted = no.
   RUN SetProgressBar (0).         /* Reset Progress Bar */   
   disable {&list-6} with frame main-Dlg.
   RUN Generate.
   RUN SETALLCLEAR.
   enable {&list-6} with frame main-Dlg.
   run periodcalculate.
   Run Initialisation.
   
   IF LL_Halted THEN
      ASSIGN LC_Status:SCREEN-VALUE = "Report was Cancelled on your Request!"
             LC_Work = "** Started and Cancelled Report: " + {&REP_DESC} + " **".
   ELSE
      ASSIGN LC_Status:SCREEN-VALUE = "Report was Successfully Generated."
             LC_Work = "Generated Report: " + {&REP_DESC}.
   ASSIGN Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint".
   RUN SysLog IN DQ-LIB1 (LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbMonth1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbMonth1 Main-Dlg
ON ENTRY OF CmbMonth1 IN FRAME Main-Dlg /* Month */
DO:
   Def var li_mois as integer NO-UNDO.
   Def var Lc_mois as char    NO-UNDO INIT "".

   if integer(CmbYear1:screen-value) = year(today) AND month(today) > 1 then do:

      do li_mois = 1 to month(today) - 1:
         lc_mois = lc_mois + "," + entry(li_mois, 
                   "January,February,March,April,May,June,July,August,September,October,November,December",
                   ",").
      end.
   end.   
   else   
      lc_mois = "January,February,March,April,May,June,July,August,September,October,November,December".
    
    Assign   CmbMonth1:list-items   = SUBSTR(Lc_Mois,2)
             CmbMonth1:screen-value = CmbMonth1:Entry (1).
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbMonth1 Main-Dlg
ON VALUE-CHANGED OF CmbMonth1 IN FRAME Main-Dlg /* Month */
DO:
    assign {&self-name}.
    run PeriodCalculate.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbMonth2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbMonth2 Main-Dlg
ON ENTRY OF CmbMonth2 IN FRAME Main-Dlg /* Month */
DO:
   Def var li_mois as integer NO-UNDO.
   Def var Lc_mois as char    NO-UNDO INIT "".

   if integer(CmbYear2:screen-value) = year(today) AND month(today) > 1 then do:

      do li_mois = 1 to month(today) - 1:
         lc_mois = lc_mois + "," + entry(li_mois, 
                   "January,February,March,April,May,June,July,August,September,October,November,December",
                   ",").
      end.
   end.   
   else   
      lc_mois = "January,February,March,April,May,June,July,August,September,October,November,December".
    
    Assign   CmbMonth2:list-items   = SUBSTR(Lc_Mois,2)
             CmbMonth2:screen-value = CmbMonth2:Entry (1).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbMonth2 Main-Dlg
ON VALUE-CHANGED OF CmbMonth2 IN FRAME Main-Dlg /* Month */
DO:
    assign {&self-name}.        
    run PeriodCalculate.
      
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbYear1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbYear1 Main-Dlg
ON VALUE-CHANGED OF CmbYear1 IN FRAME Main-Dlg /* From Year */
DO:    
    assign {&self-name}.        
    run PeriodCalculate.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbYear2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbYear2 Main-Dlg
ON VALUE-CHANGED OF CmbYear2 IN FRAME Main-Dlg /* To Year */
DO:
    assign {&self-name}.        
    run PeriodCalculate.  
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */
/* Define Variables */

DEF VAR li_mois AS INTEGER NO-UNDO.
DEF VAR lc_mois AS CHAR    NO-UNDO.

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */


MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
      
   DELETE FROM PRDREP where PRDREP.Station_No = integer(GC_Station).
   
   FOR EACH JOIN-TEMP WHERE JOIN-TEMP.Station_No = integer(GC_Station) :
     DELETE join-temp .
   END.  

   FOR EACH EXCL-TEMP WHERE EXCL-TEMP.Station_No = integer(GC_Station) :
     DELETE EXCL-temp.
   END. 
         
   Run initialisation.

/**********/
   lc_mois = "".
   do li_mois = 1 to month(today) :
      lc_mois = lc_mois + "," + entry(li_mois, 
                "January,February,March,April,May,June,July,August,September,October,November,December",
                ",").
   end.
   lc_mois = (if month(today) = 1 then "January,February,March,April,May,June,July,August,September,October,November,December"
                                  else substring(lc_mois,2)).
    
   Assign CmbMonth1:list-items = LC_Mois
          CmbMonth2:list-items = LC_Mois.
   IF month(today) = 1 then 
      ASSIGN CmbYear1:list-items = string(year(today) - 1) + "," + string(year(today) - 2) + "," + string(year(today) - 3)
             CmbYear2:list-items = string(year(today) - 1) + "," + string(year(today) - 2) + "," + string(year(today) - 3).
   ELSE             
      ASSIGN CmbYear1:list-items = string(year(today)) + "," + string(year(today) - 1) + "," + string(year(today) - 2)
             CmbYear2:list-items = string(year(today)) + "," + string(year(today) - 1) + "," + string(year(today) - 2).
          
   Assign Cmbmonth1:screen-value = Cmbmonth1:entry (1)
          Cmbyear1:screen-value  = Cmbyear1:entry (1)          
          Cmbmonth2:screen-value = (IF Month(today) = 1 THEN Cmbmonth1:entry (12) ELSE Cmbmonth1:entry (MONTH(today) ))
          Cmbyear2:screen-value  = Cmbyear1:entry (1).
   
    RUN PeriodCalculate.
       
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

{incl\ExclProc.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&IF "{&MENU_RUN}" = "yes" &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ConfirmStop Main-Dlg 
PROCEDURE ConfirmStop :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   ASSIGN LL_Halted = no.
   MESSAGE "Would you like to Stop Generating Report:" SKIP(1)
           {&REP_DESC}
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Halted.
   IF LL_Halted THEN DO:
      RUN SETPROGRESSBAR(0). 
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateProdRep Main-Dlg 
PROCEDURE CreateProdRep :
/*------------------------------------------------------------------------------
  Purpose: Create ProdRep
  Parameters:  <none>
  Notes: Input parameters Type, Code1, Code2, Description                           
------------------------------------------------------------------------------*/


DEF INPUT Parameter IType           as      char NO-UNDO.
DEF INPUT Parameter ICode1          as      char NO-UNDO.
DEF INPUT Parameter ICode2          as      char NO-UNDO.
DEF INPUT Parameter IDescription    as      char NO-UNDO.

Create PRDREP.
Assign PRDREP.Station_No    = integer(Gc_Station)
       PRDREP.Type          = IType
       PRDREP.Code1         = ICode1
       PRDREP.Code2         = ICode2
       PRDREP.Description   = IDescription.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
  DISPLAY CmbYear1 CmbMonth1 CmbYear2 CmbMonth2 LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE RECT-5 CmbYear1 CmbMonth1 Btn_Print CmbYear2 CmbMonth2 Btn_Cancel 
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
DEF VAR LI_NBR        AS  INT  NO-UNDO.
DEF VAR LC_FileName   AS  CHAR NO-UNDO.

/*Run ValidateType.*/
IF RETURN-VALUE <> ""  THEN RETURN NO-APPLY.
Run UpdateDate.

Run UpdateProduct.

/***** to Create the Agents in PRDREP if they are not created */

RUN LOOP.

/* --- START */

ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "MedInsurH.TXT".

DO WITH FRAME Main-Dlg:       
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    EXPORT STREAM DataStream DELIMITER ","
           GC_CoName
           VTITLE
           GC_UserID
           "D" + STRING(TODAY,"99/99/9999")
           "T" + STRING(Time, "HH:MM") 
           "E".
    
    ASSIGN cSheetsList = LC_FileName
           cDestSheetCol = ""
           cXLSNRec      = "1".
    
    /* Close Stream */
    OUTPUT STREAM DataStream CLOSE.
    ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "MedInsur.TXT"
           LI_Nbr = 0
           cSheetsList   = cSheetsList + "," + LC_FileName + "," + SESSION:TEMP-DIRECTORY + VFILENAME
           cDestSheetCol = cDestSheetCol + "," + ",".
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    
    ASSIGN LI_Nbr   = 0.

    EXPORT STREAM DataStream DELIMITER ","
         "Period"
         "Product"
         "Number"
         "Cancelled Nbr".
    
    LI_NBR = LI_NBR + 1.
    
    MAIN-LOOP:                          /* Don't Change */
    
        FOR EACH T-EXPORT NO-LOCK:
            EXPORT STREAM DataStream DELIMITER ","
                T-PERIOD
                T-PRODUCT + "-" + T-PRODUCTDESC
                T-Number
                T-CanNbr.
            LI_NBR = LI_NBR + 1.
        END. /*for each t-export */
    
    OUTPUT STREAM DataStream CLOSE.
    IF LL_Halted THEN RETURN "".
    ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
           cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9")) + "," + TRIM(STRING(10,">>>>>>>>9"))
           cOrgXLS  = GetProgram({&PATH_NAME} + {&REP_TEMP}, GL_Develop)
           cXLSFile = SESSION:TEMP-DIRECTORY + {&REP_TEMP}
           cXLSCaption = "IMS.2 Report Production List" 
           iXLSSetupSheet = 3
           iHideSheetsFrom = 2
           lXLSDelFiles = no
           hXLSParentHndl = FRAME Main-Dlg:handle
           LC_Status:SCREEN-VALUE = "Waiting for Excel, Please be Patient...".
    RUN CreateExcel.
    RUN SETPROGRESSBAR(0).
    RETURN "".
END.    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetDescription Main-Dlg 
PROCEDURE GetDescription :
/*------------------------------------------------------------------------------
  Purpose:Get the description of the Period
  Parameters:  <none>
  Notes: INPUT P_Period as Integer, Output P_Desc
------------------------------------------------------------------------------*/
Define INPUT  PARAMETER P_Period    as  INTEGER.
Define INPUT  PARAMETER P_Date      as  DATE.
Define OUTPUT PARAMETER P_Desc      as  CHAR.

Define Var VEntiere     as      Integer.

CASE P_Period:
    WHEN -12 THEN
        ASSIGN P_DESC = "Year " + STRING(YEAR(P_Date),"9999").
    WHEN -6 THEN    
        ASSIGN P_DESC = STRING(YEAR(P_Date),"9999") + ", " + 
                        (IF MONTH(P_DATE) > 7 THEN "2nd" ELSE "1st") + " Half Year".
    WHEN -3 THEN    
        IF MONTH(P_DATE) > 7 THEN 
           ASSIGN P_DESC = STRING(YEAR(P_Date),"9999") + ", " + 
                           (IF MONTH(P_DATE) > 9 THEN "4th" ELSE "3rd") + " Quarter".
         ELSE
           ASSIGN P_DESC = STRING(YEAR(P_Date),"9999") + ", " + 
                           (IF MONTH(P_DATE) > 3 THEN "2nd" ELSE "1st") + " Quarter".
    WHEN -1 THEN 
        ASSIGN P_DESC = STRING(YEAR(P_Date),"9999") + "/" + STRING(MONTH(P_Date),"99")
                        + ", " + ENTRY(MONTH(P_DATE), 
                        "January,February,March,April,May,June,July,August,September,October,November,December",
                        ",").
END CASE.
   
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Initialisation Main-Dlg 
PROCEDURE Initialisation :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
   FOR EACH PRODUCT no-lock:
        CREATE PRDREP .
        Assign PRDREP.Station_No    = integer(GC_Station)
               PRDREP.Type          = "PR"
               PRDREP.Code1         = PRODUCT.Product
               PRDREP.Code2         = PRODUCT.Product
               PRDREP.Description   = PRODUCT.Prod_Desc.
   END. 
   release prdrep.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Logic Main-Dlg 
PROCEDURE Logic :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE PARAMETER BUFFER B-POLCOM  FOR POLCOM.
DEFINE PARAMETER BUFFER B-PRODUCT FOR PRDREP.
DEFINE BUFFER           B-POLCOM2 FOR POLCOM.

DEF VAR LI_LOOP         AS  INT  NO-UNDO.
DEF VAR LI_STATION      AS  INT  NO-UNDO.
DEF VAR D_EXPIRY        AS  DATE NO-UNDO.
DEF VAR D_INCEPTION     AS  DATE NO-UNDO.
DEF VAR D_DATE          AS  DATE NO-UNDO.
DEF VAR cEXPIRY         AS  CHAR NO-UNDO.
DEF VAR cFIRSTINCEPTION AS  CHAR NO-UNDO.

DO WITH FRAME Main-Dlg:

   ASSIGN LI_STATION = INTEGER(GC_STATION).

        IF ((B-POLCOM.FirstInception >= D1 AND B-POLCOM.FirstInception <= D2) OR
               (B-POLCOM.Expiry >= D1 AND B-POLCOM.FirstInception <= D1) ) THEN DO:
        
            ASSIGN  D_EXPIRY = B-POLCOM.Expiry.
            IF B-POLCOM.Status_Code = "C" THEN DO:
               ASSIGN  D_EXPIRY = DATE(MONTH(B-POLCOM.Status_Date),1,YEAR(B-POLCOM.Status_Date)) - 1.
            END.
            ASSIGN D_INCEPTION = IF B-POLCOM.EndInception = ? THEN B-POLCOM.Inception 
                                                              ELSE B-POLCOM.EndInception
                   cFIRSTINCEPTION = DTOS(B-POLCOM.FIRSTINCEPTION)
                   cEXPIRY         = DTOS(D_EXPIRY) .

            FOR EACH B-DATE WHERE B-DATE.STATION_NO = LI_STATION 
                              AND B-DATE.TYPE = "DT" 
                              AND (cEXPIRY > B-DATE.CODE1
                              AND cFIRSTINCEPTION <= B-DATE.CODE2)
            NO-LOCK:

               IF DTOS(D_INCEPTION) <= B-DATE.CODE2 THEN DO:
                    FIND B-POLCOM2 WHERE RECID(B-POLCOM2) = RECID(B-POLCOM) NO-LOCK NO-ERROR.
               END.
               ELSE DO:
                    D_DATE = DATE(INTEGER(SUBSTRING(B-DATE.CODE2,5,2)),INTEGER(SUBSTRING(B-DATE.CODE2,7,2)),INTEGER(SUBSTRING(B-DATE.CODE2,1,4))).
                    
                    FIND LAST B-POLCOM2 WHERE B-POLCOM2.Rec_Type  = "2" AND 
                                              B-POLCOM2.Product   = B-POLCOM.Product AND
                                              B-POLCOM2.Policy_No = B-POLCOM.Policy_No AND
                                             ((B-POLCOM2.ENDINCEPTION <> ? AND B-POLCOM2.EndInception <= D_DATE) 
                                             OR (B-POLCOM2.ENDINCEPTION = ? AND B-POLCOM2.Inception <= D_DATE))
                    USE-INDEX POLCOM NO-LOCK NO-ERROR.

                       IF NOT AVAILABLE B-POLCOM2 THEN
                       MESSAGE B-POLCOM.Policy_No B-DATE.CODE2.
               
               
               END.
                    IF AVAILABLE B-POLCOM2 THEN DO:
 
                        FOR EACH MSMADEP WHERE MSMADEP.Product   = B-POLCOM2.Product   AND
                                               MSMADEP.Policy_No = B-POLCOM2.Pol_SerNo NO-LOCK:
            
                                       FIND FIRST T-EXPORT WHERE
                                                           T-EXPORT.T-DATE    = B-DATE.CODE1    AND
                                                           T-EXPORT.T-PRODUCT = B-PRODUCT.CODE2 AND
                                                           T-EXPORT.T-STATUS  = "STATUS" NO-ERROR.  
                                        f = f + 1.
          
                                       IF NOT AVAILABLE T-EXPORT THEN DO:
                                               CREATE T-EXPORT.
                                               ASSIGN T-EXPORT.T-DATE          = B-DATE.CODE1
                                                      T-EXPORT.T-PERIOD        = B-DATE.DESCRIPTION
                                                      T-EXPORT.T-PRODUCT       = B-PRODUCT.CODE2
                                                      T-EXPORT.T-PRODUCTDESC   = B-PRODUCT.DESCRIPTION
                                                      T-EXPORT.T-STATUS        = "STATUS" 
                                                      T-EXPORT.T-NUMBER        = 1.
                                       END. /*end if not available t-export */
                                       ELSE DO:
                                        ASSIGN T-EXPORT.T-NUMBER  = T-EXPORT.T-NUMBER + 1.
                                       END. /*else if not available */
                                       /* TEMPLATE CODE ***********************/
                                       PROCESS EVENTS.
                                       IF LL_Stopped THEN LEAVE.
                                 /* END OF TEMPLATE CODE ****************/
                        END. /*FOR EACH MSMADEP*/
                    END. /*IF AVAILABLE B-POLCOM2*/
            END. /* IF AVAILABLE B-DATE*/
        END . /* IF TEST DATE */

END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LOGIC2 Main-Dlg 
PROCEDURE LOGIC2 :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE PARAMETER BUFFER B-PRODUCT FOR PRDREP.
DEFINE PARAMETER BUFFER B-SUBFYL  FOR SUBFYL.
DEFINE PARAMETER BUFFER B-POLCOM3 FOR POLCOM.

DEF VAR LI_STATION AS INT NO-UNDO.

DO WITH FRAME Main-Dlg:

ASSIGN LI_STATION = INTEGER(GC_STATION).
    
    FIND B-DATE WHERE B-DATE.STATION_NO = LI_STATION 
                  AND B-DATE.TYPE = "DT" 
                  AND INTEGER(SUBSTRING(B-DATE.CODE2,5,2)) = MONTH(B-SUBFYL.Issued)
                  AND INTEGER(SUBSTRING(B-DATE.CODE2,1,4)) = YEAR(B-SUBFYL.Issued) NO-LOCK NO-ERROR.
    IF AVAILABLE B-DATE THEN DO:

        FOR EACH MSMADEP WHERE MSMADEP.Product   = B-POLCOM3.Product   AND
                               MSMADEP.Policy_No = B-POLCOM3.Pol_SerNo NO-LOCK:
        
            FIND FIRST T-EXPORT WHERE
                                T-EXPORT.T-DATE    = B-DATE.CODE1    AND
                                T-EXPORT.T-PRODUCT = B-PRODUCT.CODE2 AND
                                T-EXPORT.T-STATUS  = "STATUS" NO-ERROR.  
           
            IF NOT AVAILABLE T-EXPORT THEN DO:
                    CREATE T-EXPORT.
                    ASSIGN T-EXPORT.T-DATE          = B-DATE.CODE1
                           T-EXPORT.T-PERIOD        = B-DATE.DESCRIPTION
                           T-EXPORT.T-PRODUCT       = B-PRODUCT.CODE2
                           T-EXPORT.T-PRODUCTDESC   = B-PRODUCT.DESCRIPTION
                           T-EXPORT.T-STATUS        = "STATUS" 
                           T-EXPORT.T-NUMBER        = 0
                           T-EXPORT.T-CanNbr        = INTEGER(INTEGER(D1 - B-SUBFYL.Inception) / 30).
            END. /*end if not available t-export */
            ELSE DO:
             ASSIGN T-EXPORT.T-CanNbr  = T-EXPORT.T-CanNbr + INTEGER(INTEGER(D1 - B-SUBFYL.Inception) / 30).
            END. /*else if not available */
            /* TEMPLATE CODE ***********************/
            PROCESS EVENTS.
            IF LL_Stopped THEN LEAVE.
          /* END OF TEMPLATE CODE ****************/
        END. /*FOR EACH MSMADEP*/
    END. /*FIND B-DATE*/
    
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Loop Main-Dlg 
PROCEDURE Loop :
/*------------------------------------------------------------------------------
  Purpose: this Procedure prepare the Temporary File to be Exported in Excel    
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_STATION      AS  INT  NO-UNDO.

DO WITH FRAME Main-Dlg:
    ASSIGN LI_STATION = INTEGER(GC_STATION).

            FOR EACH B-PRODUCT WHERE B-PRODUCT.STATION_NO  = LI_STATION 
                                 AND B-PRODUCT.TYPE        =  "PR"
                                 AND TRIM(B-PRODUCT.CODE2) <> ""  ,
                EACH POLCOM    WHERE POLCOM.REC_TYPE = "1" AND POLCOM.PRODUCT = B-PRODUCT.CODE1 NO-LOCK:

                RUN LOGIC (BUFFER POLCOM , BUFFER B-PRODUCT).
                RUN SETPROGRESSBAR(1). 
            END. /* FOR EACH */
            
            FOR EACH B-PRODUCT WHERE B-PRODUCT.STATION_NO  = LI_STATION 
                                 AND B-PRODUCT.TYPE        =  "PR"
                                 AND TRIM(B-PRODUCT.CODE2) <> ""  ,
                EACH SUBFYL WHERE SUBFYL.Sub_Journal = "02" AND SUBFYL.Issued >= D1 AND SUBFYL.Issued <= D2 
                     AND SUBFYL.Product = B-PRODUCT.CODE2
                     AND LOOKUP(SUBFYL.Sub_Type,"1,6,7") > 0 AND SUBFYL.lc_net < 0 AND SUBFYL.Inception <= D1 NO-LOCK,
                EACH POLCOM OF SUBFYL WHERE POLCOM.Status_Code = "C" AND POLCOM.Status_Date = SUBFYL.Inception NO-LOCK:
    
                RUN LOGIC2 (BUFFER B-PRODUCT , BUFFER SUBFYL , BUFFER POLCOM).
                RUN SETPROGRESSBAR(1). 
            END.
            
END. /* DO WITH */
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PeriodCalculate Main-Dlg 
PROCEDURE PeriodCalculate :
/*------------------------------------------------------------------------------
  Purpose:  To Calcul the period    
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR LD_DATE1    as  DATE.
DEF VAR LD_DATE2    as  DATE.

    DO WITH FRAME Main-Dlg:

        ASSIGN cmbyear1 cmbyear2 cmbmonth1 cmbmonth2.    

        if INTEGER(cmbyear1 ) > integer (cmbyear2) then 
            Assign Cmbyear2:screen-value = cmbyear1:screen-value
                   Cmbyear2.
        if integer(cmbyear1) = integer(cmbyear2) then do:
            if cmbmonth1:Lookup(cmbmonth1) > cmbmonth2:Lookup(cmbmonth2) then 
                  Assign cmbmonth2:screen-value = cmbmonth1:screen-value
                         CmbMonth2.
        end .

        LD_DATE1 = date(cmbmonth1:lookup(cmbmonth1),1,integer(cmbyear1)).
        D1 = Ld_Date1.
        Run lib\lastdate.p (cmbmonth2:lookup(cmbmonth2),input integer(cmbyear2), output ld_date2).
        D2 = ld_Date2.
        Assign LI_NBMOIS = (integer(cmbyear2) - integer(cmbyear1)) * 12 +
                           cmbmonth2:lookup(cmbmonth2) - cmbmonth1:lookup(cmbmonth1) + 1.
    END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetAllClear Main-Dlg 
PROCEDURE SetAllClear :
/*------------------------------------------------------------------------------
  Purpose: To clear the prdrep,                             
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "DT".
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "PR".

    FOR EACH T-EXPORT:
        DELETE T-EXPORT.
    END.    
    RUN PeriodCalculate.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Main-Dlg 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Note: IF iIncrementValue = 0 Then Reser P-Bar to 0.
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.
DO WITH FRAME Main-Dlg:
   IF iIncrementValue = 0 THEN
      ASSIGN /*chCtrlFrame:CONTROLS:ITEM(1):Value = 0*/
             /*lc_status:screen-value = trim(lc_status:screen-value)*/
             LC_STATUS   = "Wait..."
             pb_nrecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue.
      
   IF PB_NRecords MODULO 5 = 0 THEN DO:
      LC_STATUS = LC_STATUS + ">".
      DISPLAY LC_STATUS.
      IF LENGTH(LC_STATUS) > 65 THEN 
         LC_STATUS = "".
   END.
      
/*             chCtrlFrame:CONTROLS:ITEM(1):Value = (PB_NRecords * 100) / PB_Total */ 
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTitle Main-Dlg 
PROCEDURE SetTitle :
/*------------------------------------------------------------------------------
  Purpose: sets the Title of the Xls file           
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
    ASSIGN VTITLE = "".
        ASSIGN VTITLE = "From " + string(d1,"99/99/9999") + " To " + string(d2,"99/99/9999"). 
END. 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateDate Main-Dlg 
PROCEDURE UpdateDate :
/*------------------------------------------------------------------------------
  Purpose: Adds in the PRODREP file the DATE Records,decrybing all periods
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME Main-Dlg:
    Define VAR VD2      as  DATE    NO-UNDO.
    Define VAR VD22     as  DATE    NO-UNDO.
    Define VAR VNB      as  INTEGER NO-UNDO.
    Define VAR VI       as  INTEGER NO-UNDO.
    Define VAR VMOIS    as  INTEGER NO-UNDO.
    Define VAR VDESC    as  CHAR    NO-UNDO.
    
    Assign cmbyear1 cmbmonth1 cmbyear2 cmbmonth2.
    
Update-Date:

    DO:
        Assign  VNB     = LI_NBMOIS
                VD2     = D2
                VD22    = D2
                VMois   = -1. 
    
        DO VI = 1 to VNB:
                                  
               Run GetDescription(INPUT VMois, INPUT VD22, OUTPUT VDESC).
               VD2 = SubMonth(VD22, VMois, true). 
               Run CreateProdRep(input "DT", input DTOS(VD2), input DTOS(VD22),input VDesc).
               VD22 = VD2. 
       END.
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateProduct Main-Dlg 
PROCEDURE UpdateProduct :
/*------------------------------------------------------------------------------
  Purpose: Update PRDREP File for Type "PR"
  Parameters:  <none>
  Notes: 
------------------------------------------------------------------------------*/
DEF BUFFER B-PRDREP FOR PRDREP.
DEF VAR PROD AS CHAR NO-UNDO.

DO WITH FRAME Main-Dlg:
    FIND CODES WHERE CODES.Tbl_Name = "_SNA-DEFAULT" AND CODES.Code = "RI-LIVES" NO-LOCK NO-ERROR.
    IF AVAILABLE CODES THEN
        ASSIGN  PROD = CODES.Eng_Short.
    ELSE DO:
        MESSAGE "MISSING 'RI-LIVES' IN TABLE '_SNA-DEFAULT'".
        PROD = "MDI".
    END.
        
    FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK :
        IF LOOKUP(PRDREP.CODE1, PROD, ",") = 0 THEN ASSIGN PRDREP.CODE2 = "".
        ELSE ASSIGN PRDREP.CODE2 = PRDREP.CODE1.
    END.
            
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION DTOS Main-Dlg 
FUNCTION DTOS RETURNS CHARACTER
  ( /* parameter-definitions */
    input dDate as date) :
  
/*------------------------------------------------------------------------------
  Purpose: Date to string
    Notes:  
------------------------------------------------------------------------------*/
  
  DEF VAR cString AS CHAR NO-UNDO.
  
  /*ASSIGN cString = STRING(YEAR(dDate) ,"9999") + 
                   STRING(MONTH(dDate),"99")  +
                   STRING(DAY(dDate)  ,"99"). */
                   
  ASSIGN cString = STRING(dDate ,"99/99/9999")
         cString = SUBSTRING(cString,7,4) + SUBSTRING(cString,4,2) + SUBSTRING(cString,1,2). 
                     
  RETURN cString.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION SubMonth Main-Dlg 
FUNCTION SubMonth RETURNS DATE
  ( INPUT In_Date   AS DATE, INPUT nMonth AS INTEGER, INPUT lLast AS LOGICAL  /* parameter-definitions */ ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/

DEF VAR  In_Day      AS INTEGER NO-UNDO.
DEF VAR  In_Month    AS INTEGER NO-UNDO.
DEF VAR  In_Year     AS INTEGER NO-UNDO.
DEF VAR  New_Month   AS INTEGER NO-UNDO.
DEF VAR  Last_Day    AS INTEGER NO-UNDO.

   ASSIGN In_Day    = DAY(in_date)
          In_Month  = MONTH(in_date)
          In_Year   = YEAR(in_date)
          New_Month = In_Month + nMonth
          In_Year = In_Year - TRUNCATE(ABSOLUTE(New_Month) / 12, 0).
   
   IF New_Month <= 0 THEN  
      ASSIGN In_Year    = In_Year - 1   
             New_Month  = 12 - (ABSOLUTE(New_Month) MODULO 12).
             
   In_Date    = DATE(New_Month, 1, In_Year).
   
   RUN lib\LastDay.p (In_Date, OUTPUT Last_Day).
   IF lLast THEN 
      IN_Date = DATE(New_Month, Last_Day, In_Year).
   ELSE DO:
      IF Last_Day < In_Day 
         THEN   In_Day = Last_Day.
      IN_Date = DATE(New_Month, In_Day, In_Year).
   END.   

  RETURN IN_DATE.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


