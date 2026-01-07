&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
{incl\sysvar.i}

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE REP_NAME     "FleetBord"
&SCOPED-DEFINE REP_DESC     "Motor Fleet Bord."
&SCOPED-DEFINE REP_TABLE    SMAMVI
&SCOPED-DEFINE REP_SCOPE    T           /* T=Table R=Record */
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   132
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE HEADER_SIZE  12
&SCOPED-DEFINE PATH_NAME    "reports\"
&SCOPED-DEFINE PROG_NAME    "R-FleetBord.p"
&SCOPED-DEFINE REP_TEMP     "FleetBord.XLS"
&SCOPED-DEFINE REP_LIB      "reports\Reports.prl"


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

DEF INPUT PARAMETER P_PolSerno LIKE POLCOM.Pol_Serno.

DEF VAR LI_POLSERNO         AS INT          NO-UNDO.
DEF VAR LI_NBR              AS INT          NO-UNDO.
DEF VAR LC_FileName         AS CHAR         NO-UNDO.

DEF VAR lc_string           AS CHAR         NO-UNDO.
DEF VAR li_index            AS INT          NO-UNDO.
DEF VAR LL_FLAG             AS LOG          NO-UNDO     INIT FALSE.
DEF VAR LL_SKIP             AS LOG          NO-UNDO.
DEF VAR LD_DTE              AS DATE         NO-UNDO.
    
DEF VAR LC_RepLib           AS CHAR         NO-UNDO.
DEF VAR LC_RepName          AS CHAR         NO-UNDO.
DEF VAR LC_Filter           AS CHAR         NO-UNDO     FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType       AS CHAR         NO-UNDO.
DEF VAR LC_Title            AS CHAR         NO-UNDO.
DEF VAR LC_OtherParameters  AS CHAR         NO-UNDO.
DEF VAR LC_TYPE             AS CHAR         NO-UNDO.
DEF VAR LI_Copies           AS INT          NO-UNDO.
DEF VAR LD_Exp              AS DATE         NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS btn_print ld_date1 ld_date2 Btn_Cancel ~
RECT-1 
&Scoped-Define DISPLAYED-OBJECTS ld_date1 ld_date2 LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 14.6 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON btn_print 
     LABEL "&Print" 
     SIZE 14.4 BY 1.14.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT " X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
      VIEW-AS TEXT 
     SIZE 63 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ld_date1 AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE ld_date2 AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 64.2 BY 2.71.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     btn_print AT ROW 1.57 COL 68.8
     ld_date1 AT ROW 1.76 COL 11.4 COLON-ALIGNED
     ld_date2 AT ROW 1.76 COL 40 COLON-ALIGNED
     Btn_Cancel AT ROW 2.95 COL 68.6
     LC_Status AT ROW 3.38 COL 3 NO-LABEL
     RECT-1 AT ROW 1.48 COL 2.4
     SPACE(17.59) SKIP(0.18)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Motor Fleet Bordereau"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Motor Fleet Bordereau */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME btn_print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL btn_print Main-Dlg
ON CHOOSE OF btn_print IN FRAME Main-Dlg /* Print */
DO:

ASSIGN LD_DATE1 LD_DATE2.
DEF BUFFER B-POLCOM FOR POLCOM.

  /*FleetBordH*/
ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "FleetBordH.TXT".
OUTPUT STREAM DataStream TO VALUE(LC_FileName).
EXPORT STREAM DataStream DELIMITER ","
       GC_CoName
       GC_UserID
       "D" + STRING(TODAY,"99/99/9999")
       "T" + STRING(Time, "HH:MM").
ASSIGN cSheetsList = LC_FileName
       cDestSheetCol = ""
       cXLSNRec      = "1".
FOR EACH DOCDET WHERE DOCDET.DOCTYPE = GC_STATION + "|FB|":
    DELETE DOCDET.
END.

OUTPUT STREAM DataStream CLOSE.

/*FleetBord*/
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "FleetBord.TXT"
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".
OUTPUT STREAM DataStream TO VALUE(LC_FileName).
ASSIGN 
    /*LI_POLSERNO = 179746*/
    LI_Nbr      = 0.

    FIND POLCOM WHERE POLCOM.POL_SERNO = P_POLSERNO NO-LOCK NO-ERROR.    
    IF AVAILABLE POLCOM THEN DO:
        FOR EACH FLEETDET WHERE FLEETDET.Pol_SerNo = POLCOM.POL_SERNO 
                            AND FLEETDET.Rec_Type  = "1" NO-LOCK,
            EACH B-POLCOM WHERE B-POLCOM.Rec_Type  = FLEETDET.Rec_Type 
                            AND B-POLCOM.Product   = FLEETDET.Product 
                            AND B-POLCOM.Policy_No = FLEETDET.Policy_No NO-LOCK,
            EACH SUBFYL   WHERE SUBFYL.Product     = B-POLCOM.PRODUCT
                            AND SUBFYL.Policy_No   = B-POLCOM.Policy_No 
                            AND (SUBFYL.Issued     >= LD_DATE1 AND SUBFYL.Issued <= LD_DATE2) NO-LOCK,                         
            EACH SMAMVI   WHERE SMAMVI.Pol_SerNo   = B-POLCOM.POL_SERNO NO-LOCK,
            EACH PERSONS  WHERE PERSONS.PIN        = SMAMVI.PIN no-lock:
            FIND CODES    WHERE CODES.TBL_NAME     = "_$AMI"
                            AND CODES.CODE         = "VUS-" + STRING(SMAMVI.VEHUSAGE) no-lock no-error.
            IF NOT AVAILABLE CODES THEN NEXT.
            
            IF SUBFYL.SUB_TYPE  = "7" AND POLCOM.Status_Code = "C" THEN ASSIGN LC_TYPE = "Cancel.".
            ELSE IF SUBFYL.SUB_TYPE = "0" 
                OR (SUBFYL.SUB_TYPE = "1" AND POLCOM.POLICY_SEQ MODULO 100 = 0) 
                OR  SUBFYL.SUB_TYPE = "3" THEN ASSIGN LC_Type = "New".
            ELSE IF SUBFYL.FC_NET <= 0   
                AND POLCOM.STATUS_CODE   = "C" 
                AND B-POLCOM.Status_Code = "C" 
                AND POLCOM.POL_SERNO     = B-POLCOM.POL_SERNO THEN ASSIGN LC_TYPE = "Cancel.".
            ELSE IF SUBFYL.SUB_TYPE = "6" THEN ASSIGN LC_TYPE = "Cancel.".                                                                  
            ELSE ASSIGN LC_TYPE = "Endor.".

                                CREATE DOCDET.
                                ASSIGN DOCDET.Det_Fld1    = LC_TYPE 
                                       DOCDET.Det_Fld2    = B-POLCOM.Product + "/" + trim(string(B-POLCOM.Policy_No,">>>>>>>>9")) + "-" + SMAMVI.BrandName + "-" + string(SMAMVI.YearMade) + "-" + string(SMAMVI.MarketValue) 
                                       DOCDET.Det_Fld3    = string(SMAMVI.PlateNo) + "-" + "[" + string(SMAMVI.ChassisNo) + "]" + "-" + "[" + string(SMAMVI.MotorNo) + "]" + "-" + string(SMAMVI.HorsePower)
                                       DOCDET.Det_Fld4    = CODES.Eng_Full                 
                                       DOCDET.Det_Fld5    = (IF SMAMVI.SOSCover = yes then "YES" else "NO")                                        
                                       DOCDET.Det_Fld6    = STRING(DAY(SUBFYL.Inception),"99")  + "/"   +
                                                            STRING(MONTH(SUBFYL.Inception),"99")    + "/"   +
                                                            STRING(YEAR(SUBFYL.Inception),"9999") + "-" + 
                                                            STRING(DAY(SUBFYL.Expiry),"99")  + "/"   +
                                                            STRING(MONTH(SUBFYL.Expiry),"99")    + "/"   +
                                                            STRING(YEAR(SUBFYL.Expiry),"9999") 
                                       DOCDET.Det_Section = PERSONS.FirstName + " " + PERSONS.Family
                                       DOCDET.DocType     = GC_STATION + "|FB|" 
                                       DOCDET.Det_Seq     = SUBFYL.FC_Total  
                                       DOCDET.Pol_SerNo   = POLCOM.POL_SERNO
                                       DOCDET.Sub_SerNo   = SMAMVI.PIN.   
                                      
           END.
     END. /* if available POLCOM */


    FOR EACH DOCDET WHERE DOCDET.DocType = GC_STATION + "|FB|" NO-LOCK:
        EXPORT STREAM DataStream DELIMITER ","            
                            DOCDET.DET_Fld1                            
                            ENTRY(1,DOCDET.DET_Fld2,"-")
                            ENTRY(2,DOCDET.DET_Fld2,"-")
                            ENTRY(3,DOCDET.DET_Fld2,"-")
                            ENTRY(4,DOCDET.DET_Fld2,"-")
                            ENTRY(1,DOCDET.DET_Fld3,"-")
                            ENTRY(2,DOCDET.DET_Fld3,"-")   
                            ENTRY(3,DOCDET.DET_Fld3,"-")
                            ENTRY(4,DOCDET.DET_Fld3,"-")
                            DOCDET.DET_Fld4   
                            DOCDET.DET_Fld5
                            ENTRY(1,DOCDET.DET_Fld6,"-")
                            ENTRY(2,DOCDET.DET_Fld6,"-")
                            DOCDET.Det_Seq                            
                            DOCDET.Det_Section.
     ASSIGN LI_Nbr = LI_NBR + 1.                         
    END. 

OUTPUT STREAM DataStream CLOSE.

IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = {&path_name} + "FleetBord.xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "FleetBord.xls"
       cXLSCaption = "IMS.2 Motor Fleet Bord."
       iXLSSetupSheet = 3
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:handle
       LC_Status:SCREEN-VALUE = "Waiting for Excel, Please be Patient...".
RUN CreateExcel.

/*RUN SETPROGRESSBAR(0).*/

/*
 ASSIGN
 LC_RepLib = {&REP_LIB}
 LC_RepName = {&REP_NAME}
 LC_Title = {&Rep_Desc}
 LC_OtherParameters = ""
 LI_Copies = 0 /* Set to 0 to enable the user to choose */
 LC_FilterType = "O" /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
 LC_Filter = 'DOCDET.DOCTYPE = ' + '"' + GC_STATION + "|FB|" + '"'.
   IF GL_DEVELOP THEN MESSAGE LC_RepLib 
                              LC_RepName skip
                              lc_filter .
   /* Call the report engine routine: */
   run UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies).
*/    

FOR EACH DOCDET WHERE DOCDET.DOCTYPE = GC_STATION + "|FB|":
    DELETE DOCDET.
END.
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ld_date1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ld_date1 Main-Dlg
ON LEAVE OF ld_date1 IN FRAME Main-Dlg /* From */
DO:
  ASSIGN {&SELF-NAME}.

  IF TRIM(ld_date1:SCREEN-VALUE) = "/  /"  OR ld_date1 > TODAY OR ld_date1 < TODAY - 3600 THEN DO:
     MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ld_date1 Main-Dlg
ON RETURN OF ld_date1 IN FRAME Main-Dlg /* From */
DO:
  ASSIGN {&SELF-NAME}.

  IF TRIM(ld_date1:SCREEN-VALUE) = "/  /"  OR ld_date1 > TODAY OR ld_date1 < TODAY - 3600 THEN DO:
     MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ld_date2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ld_date2 Main-Dlg
ON LEAVE OF ld_date2 IN FRAME Main-Dlg /* To */
DO:
   ASSIGN {&SELF-NAME}.
   
  IF TRIM(ld_date2:SCREEN-VALUE) = "/  /" OR ld_date2 > TODAY OR ld_date2 < ld_date1 THEN DO:
     MESSAGE "Please enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ld_date2 Main-Dlg
ON RETURN OF ld_date2 IN FRAME Main-Dlg /* To */
DO:
   ASSIGN {&SELF-NAME}.
   
  IF TRIM(ld_date2:SCREEN-VALUE) = "/  /" OR ld_date2 > TODAY OR ld_date2 < ld_date1 THEN DO:
     MESSAGE "Please enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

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
  RUN enable_UI.
  WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg  _DEFAULT-ENABLE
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
  DISPLAY ld_date1 ld_date2 LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE btn_print ld_date1 ld_date2 Btn_Cancel RECT-1 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

