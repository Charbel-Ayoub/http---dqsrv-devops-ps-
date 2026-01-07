&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-RECOVERYDET NO-UNDO LIKE RECOVERYDET
       field Name as char
       field OsAmt as dec
       field TotAmt as dec
       field PaidAmt as dec
       field Cur as char
       field PolNo as char
       field Claimno as char
       field Deduct  as dec
       field LossDate as date
       field FPolNo  as char
       Index T-Ind ClaimSeq.
DEFINE TEMP-TABLE T-Summary NO-UNDO LIKE RECOVERYDET
       field Name as char
       field OsAmt as dec
       field TotAmt as dec
       field PaidAmt as dec
       field Cur as char
       field PolNo as char
       field Claimno as char
       field CrNTRef as char
       field Deduct  as dec
       field LossDate as date
       field FPolNo as char
       .


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------

  File: 

  Description: 

  Input Parameters:
      <none>

  Output Parameters:
      <none>

  Author: 

  Created: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress AppBuilder.       */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

{incl\Sysvar.i}
{incl\GetProg.i}
    {insur\Claims\MotorClaims\MotorClm-Var.i NEW}     
&SCOPED-DEFINE path_name "Insur\Claims\MotorClaims\"

DEF VAR LC_Pin      AS CHAR NO-UNDO.
DEF VAR PB_NRecords AS INT  NO-UNDO.
DEF VAR i           AS INT  NO-UNDO.
DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR ld_Ded           AS DEC  NO-UNDO.
DEF VAR LC_Deductible    AS CHAR NO-UNDO.
DEF VAR LC_FPolNo        AS CHAR NO-UNDO.
DEF STREAM DataStream.

{incl\ExcelDef.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME Recov-Brw

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-Summary

/* Definitions for BROWSE Recov-Brw                                     */
&Scoped-define FIELDS-IN-QUERY-Recov-Brw T-Summary.Pin T-Summary.Name ~
T-Summary.PolNo T-Summary.ClaimNo T-Summary.Cur T-Summary.TotAmt ~
T-Summary.PaidAmt T-Summary.OsAmt 
&Scoped-define ENABLED-FIELDS-IN-QUERY-Recov-Brw 
&Scoped-define QUERY-STRING-Recov-Brw FOR EACH T-Summary NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-Recov-Brw OPEN QUERY Recov-Brw FOR EACH T-Summary NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-Recov-Brw T-Summary
&Scoped-define FIRST-TABLE-IN-QUERY-Recov-Brw T-Summary


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-Recov-Brw}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Li_Pin LL_Insurance Rs-Choice LD_From LD_To ~
Recov-Brw Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS Li_Pin LC_Name LL_Insurance Rs-Choice ~
LD_From LD_To LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn-Excel 
     LABEL "Print" 
     SIZE 15 BY 1.14.

DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_OK 
     LABEL "Generate" 
     SIZE 15 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_Name AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 56.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Generate Button to display Info" 
     VIEW-AS FILL-IN 
     SIZE 107 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_From AS DATE FORMAT "99/99/9999":U 
     LABEL "As At" 
     VIEW-AS FILL-IN 
     SIZE 16 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_To AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 16 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE Li_Pin AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE Rs-Choice AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "O/S Recoveries", 1,
"Paid Recoveries", 2
     SIZE 20.2 BY 2.05 NO-UNDO.

DEFINE RECTANGLE RECT-178
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 105.6 BY 1.57.

DEFINE VARIABLE LL_Insurance AS LOGICAL INITIAL no 
     LABEL "Insurance Companies only" 
     VIEW-AS TOGGLE-BOX
     SIZE 29.2 BY .81 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Recov-Brw FOR 
      T-Summary SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE Recov-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Recov-Brw Dialog-Frame _STRUCTURED
  QUERY Recov-Brw NO-LOCK DISPLAY
      T-Summary.Pin COLUMN-LABEL "PIN" FORMAT ">>>>>>>9":U WIDTH 11
      T-Summary.Name COLUMN-LABEL "Name" FORMAT "X(30)":U
      T-Summary.PolNo COLUMN-LABEL "Policy No." FORMAT "X(12)":U
            WIDTH 10
      T-Summary.ClaimNo COLUMN-LABEL "ClaimNo" FORMAT "X(20)":U
            WIDTH 13.4
      T-Summary.Cur COLUMN-LABEL "C/Y" FORMAT "X(3)":U WIDTH 4.8
      T-Summary.TotAmt COLUMN-LABEL "Total Amt"
      T-Summary.PaidAmt COLUMN-LABEL "Paid Amt" WIDTH 9.6
      T-Summary.OsAmt COLUMN-LABEL "O/S Amt"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 107.2 BY 4.52
         FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     Li_Pin AT ROW 2.91 COL 5.6 COLON-ALIGNED
     LC_Name AT ROW 2.91 COL 19.8 COLON-ALIGNED NO-LABEL
     LL_Insurance AT ROW 2.91 COL 79.2
     Rs-Choice AT ROW 4.14 COL 7.2 NO-LABEL
     LD_From AT ROW 4.14 COL 34 COLON-ALIGNED
     LD_To AT ROW 5.29 COL 34 COLON-ALIGNED
     Recov-Brw AT ROW 6.62 COL 1.4
     LC_Status AT ROW 11.29 COL 1.4 NO-LABEL
     Btn_OK AT ROW 12.48 COL 32
     Bn-Excel AT ROW 12.48 COL 48.8
     Btn_Cancel AT ROW 12.48 COL 65.6
     RECT-178 AT ROW 1.14 COL 2.4
     "MOTOR RECOVERY FOLLOW UP" VIEW-AS TEXT
          SIZE 49.4 BY 1 AT ROW 1.43 COL 30.6
          FGCOLOR 1 FONT 23
     SPACE(28.60) SKIP(11.32)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 4
         TITLE "Motor Recovery Follow Up"
         DEFAULT-BUTTON Btn_OK CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-RECOVERYDET T "?" NO-UNDO ims RECOVERYDET
      ADDITIONAL-FIELDS:
          field Name as char
          field OsAmt as dec
          field TotAmt as dec
          field PaidAmt as dec
          field Cur as char
          field PolNo as char
          field Claimno as char
          field Deduct  as dec
          field LossDate as date
          field FPolNo  as char
          Index T-Ind ClaimSeq
      END-FIELDS.
      TABLE: T-Summary T "?" NO-UNDO ims RECOVERYDET
      ADDITIONAL-FIELDS:
          field Name as char
          field OsAmt as dec
          field TotAmt as dec
          field PaidAmt as dec
          field Cur as char
          field PolNo as char
          field Claimno as char
          field CrNTRef as char
          field Deduct  as dec
          field LossDate as date
          field FPolNo as char
          
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
/* BROWSE-TAB Recov-Brw LD_To Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn-Excel IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Name IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME Dialog-Frame
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RECTANGLE RECT-178 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Recov-Brw
/* Query rebuild information for BROWSE Recov-Brw
     _TblList          = "Temp-Tables.T-Summary"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _FldNameList[1]   > Temp-Tables.T-Summary.Pin
"T-Summary.Pin" "PIN" ? "integer" ? ? ? ? ? ? no ? no no "11" yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"T-Summary.Name" "Name" "X(30)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"T-Summary.PolNo" "Policy No." "X(12)" ? ? ? ? ? ? ? no ? no no "10" yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"T-Summary.ClaimNo" "ClaimNo" "X(20)" ? ? ? ? ? ? ? no ? no no "13.4" yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"T-Summary.Cur" "C/Y" "X(3)" ? ? ? ? ? ? ? no ? no no "4.8" yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"T-Summary.TotAmt" "Total Amt" ? ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"T-Summary.PaidAmt" "Paid Amt" ? ? ? ? ? ? ? ? no ? no no "9.6" yes no no "U" "" ""
     _FldNameList[8]   > "_<CALC>"
"T-Summary.OsAmt" "O/S Amt" ? ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE Recov-Brw */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Motor Recovery Follow Up */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn-Excel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn-Excel Dialog-Frame
ON CHOOSE OF Bn-Excel IN FRAME Dialog-Frame /* Print */
DO:
  RUN ExportToExcel.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Dialog-Frame
ON CHOOSE OF Btn_Cancel IN FRAME Dialog-Frame /* Cancel */
DO:
  APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* Generate */
DO:
  RUN ValidateData.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  
  FOR EACH T-RecoveryDet:
      DELETE T-RecoveryDet.
  END.

  FOR EACH T-Summary:
      DELETE T-Summary.
  END.

  RUN SetProgressBar(0).

  IF Rs-Choice = 1 THEN DO:
      RUN PrintOS.
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
      RUN GenerateSummary.
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  END.
  ELSE DO:
      RUN PrintPaid.
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  END.
  
  ASSIGN LC_Status:SCREEN-VALUE = "Information Displayed"
         LC_Status.
  RUN OpenQuery.
  ASSIGN Bn-Excel:SENSITIVE = TRUE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Status Dialog-Frame
ON LEAVE OF LC_Status IN FRAME Dialog-Frame
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_From
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_From Dialog-Frame
ON LEAVE OF LD_From IN FRAME Dialog-Frame /* As At */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_To
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_To Dialog-Frame
ON LEAVE OF LD_To IN FRAME Dialog-Frame /* To */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_Pin
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_Pin Dialog-Frame
ON HELP OF Li_Pin IN FRAME Dialog-Frame /* PIN */
DO:
  DEF VAR LC_RETURN AS CHAR NO-UNDO.
  RUN help\Persons.w(TRUE, "I", INPUT-OUTPUT LC_RETURN).

  IF LC_RETURN <> "" THEN DO:
     IF NUM-ENTRIES(LC_RETURN) > 1 THEN
         ASSIGN SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN)
                LC_Name:SCREEN-VALUE = ENTRY(2,LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.    
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_Pin Dialog-Frame
ON LEAVE OF Li_Pin IN FRAME Dialog-Frame /* PIN */
DO:
  ASSIGN {&Self-Name}.
  IF Li_Pin = 0 THEN DO:
      ASSIGN LC_Name:SCREEN-VALUE = "All Companies"
             LC_Name.
      RETURN "".
  END.
  FIND Persons WHERE Persons.Pin = Li_Pin NO-LOCK NO-ERROR.
  IF AVAIL Persons THEN DO:
      IF Persons.Gender <> "I" AND LL_Insurance THEN DO:
          MESSAGE "Attention! You didn't  select an Insurance Company!"
              VIEW-AS ALERT-BOX ERROR. 
          ASSIGN LC_Name = ""
                 LC_Name:SCREEN-VALUE = "". 
          RETURN NO-APPLY.
      END.
      ASSIGN LC_Name:SCREEN-VALUE = {Incl\FullName.i}.
  END.
  ELSE DO:
     APPLY "HELP" TO SELF.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Insurance
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Insurance Dialog-Frame
ON VALUE-CHANGED OF LL_Insurance IN FRAME Dialog-Frame /* Insurance Companies only */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Rs-Choice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Rs-Choice Dialog-Frame
ON VALUE-CHANGED OF Rs-Choice IN FRAME Dialog-Frame
DO:
  ASSIGN {&Self-Name}.
  IF Rs-Choice = 1 THEN
      ASSIGN LD_From:LABEL        = "As at"
             LD_To:HIDDEN         = TRUE
             LD_From:SCREEN-VALUE = STRING(TODAY)
             LD_From              = TODAY.
  ELSE
      ASSIGN LD_From:LABEL      = "From"
             LD_To:HIDDEN       = FALSE
             LD_To:SCREEN-VALUE = STRING(TODAY)
             LD_To              = TODAY
             LD_From:SCREEN-VALUE = "01" + STRING(MONTH(TODAY),"99") + STRING(YEAR(TODAY),"9999")
             LD_From .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Recov-Brw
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
  {incl\ExclProc.i}.
  RUN SetFrame.
  WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame  _DEFAULT-ENABLE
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
  DISPLAY Li_Pin LC_Name LL_Insurance Rs-Choice LD_From LD_To LC_Status 
      WITH FRAME Dialog-Frame.
  ENABLE Li_Pin LL_Insurance Rs-Choice LD_From LD_To Recov-Brw Btn_OK 
         Btn_Cancel 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel Dialog-Frame 
PROCEDURE ExportToExcel :
DEF VAR LI_NBR          AS INT  NO-UNDO.
DEF VAR LC_FileName     AS CHAR NO-UNDO.

/* HEADER */
ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "MotorFUpHdr.txt " .
OUTPUT STREAM DataStream TO VALUE(LC_FileName).
EXPORT STREAM DataStream DELIMITER ","
       GC_CoName
       GC_UserID
       "D" + STRING(TODAY,"99/99/9999")
       "T" + STRING(Time, "HH:MM").

ASSIGN cSheetsList = LC_FileName
       cDestSheetCol = "J" 
       cXLSNRec      = "1".

OUTPUT STREAM DataStream CLOSE.

/* RECORDS */
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "MotorFUpRec.txt " 
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",N".    
OUTPUT STREAM DataStream TO VALUE(LC_FileName).

/* MAIN LOOP */                       
FOR EACH T-Summary NO-LOCK :
    RUN SetProgressBar(1).
    EXPORT STREAM DataStream DELIMITER ","
        T-Summary.Pin
        T-Summary.NAME
        T-Summary.PolNo
        T-Summary.FPolNo
        T-Summary.ClaimNo
        T-Summary.LossDate
        T-Summary.Cur
        T-Summary.TotAmt
        T-Summary.PaidAmt
        T-Summary.OsAmt 
        T-Summary.Deduct 
        T-Summary.CrNTRef . 
        ASSIGN Li_Nbr = Li_Nbr + 1 .
END. /*for each */                  

OUTPUT STREAM DataStream CLOSE.

ASSIGN LI_NBR          = (IF LI_NBR = 0 THEN 1 ELSE LI_NBR)
       cXLSNRec        = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cORgXLS         = {&path_name} + "MotorFUp.xls" 
       cXLSFile        = SESSION:TEMP-DIRECTORY + "MotorFUp.xls" 
       cXLSCaption     = "Report for Motor Recoveries Follow/Up"
       iXLSSetupSheet  = 3
       iHideSheetsFrom = 2
       lXLSDelFiles    = NO
       hXLSParentHndl  = FRAME Dialog-Frame:HANDLE .
RUN CreateExcel.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenerateSummary Dialog-Frame 
PROCEDURE GenerateSummary :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH T-RecoveryDet NO-LOCK:
    FIND T-Summary WHERE T-Summary.ClaimSerNo  = T-RecoveryDet.ClaimSerNo
                     AND T-Summary.PIN         = T-RecoveryDet.PIN NO-ERROR.
    IF NOT AVAIL T-Summary THEN DO:
        CREATE T-Summary.
        ASSIGN T-Summary.ClaimSerNo  = T-RecoveryDet.ClaimSerNo
               T-Summary.PIN         = T-RecoveryDet.PIN 
               T-Summary.NAME        = T-RecoveryDet.NAME     
               T-Summary.Cur         = T-RecoveryDet.Cur      
               T-Summary.PolNo       = T-RecoveryDet.PolNo    
               T-Summary.ClaimNo     = T-RecoveryDet.ClaimNo  
               T-Summary.ClaimSeq    = T-RecoveryDet.ClaimSeq
               T-Summary.Deduct      = T-RecoveryDet.Deduct
               T-Summary.LossDate    = T-RecoveryDet.LossDate
               T-Summary.FPolNo      = T-RecoveryDet.FPolNo .
    END.
    ASSIGN T-Summary.OSAmt         = T-Summary.OSAmt   + T-RecoveryDet.OSAmt
           T-Summary.PaidAmt       = T-Summary.PaidAmt + T-RecoveryDet.PaidAmt
           T-Summary.TotAmt        = T-Summary.TotAmt  + T-RecoveryDet.TotAmt.
           
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery Dialog-Frame 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-FRAME:
    OPEN QUERY Recov-BRW
        FOR EACH T-Summary NO-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintOS Dialog-Frame 
PROCEDURE PrintOS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-Claimdet    FOR Claimdet.
DEF BUFFER B-RecoveryDet FOR RecoveryDet.
DEF BUFFER C-RecoveryDet FOR RecoveryDet.
DEF BUFFER C-ClaimDet    FOR ClaimDet.

DEF VAR ld_PaidRecov     AS DEC  NO-UNDO.
DEF VAR LL_CREATE        AS LOG  NO-UNDO.
DEF VAR ld_Paid          AS DEC  NO-UNDO.
DEF VAR Li_LastEvaluation AS INT NO-UNDO.

DO WITH FRAME Dialog-Frame:
    ASSIGN LL_Insurance.
    FOR EACH RecoveryDet WHERE RecoveryDet.STATUS_Code = "U"
                           AND (LC_Pin = "All" OR RecoveryDet.Pin = Li_Pin) NO-LOCK ,
        EACH Persons     WHERE Persons.Pin       = RecoveryDet.Pin NO-LOCK,
        EACH Claims      WHERE Claims.ClaimSerNo = RecoveryDet.ClaimSerNo NO-LOCK,
        EACH Currency    WHERE Currency.Cur_Code = Claims.Cur_Code NO-LOCK  BY RecoveryDet.ClaimSeq DESC:
        IF LL_Insurance AND Persons.Gender <> "I" THEN NEXT.
        RUN SetProgressBar(1).
        ASSIGN i         = i + 1
               LL_CREATE = TRUE.
        /* /*new 07/02/07*/ */
        FIND C-Claimdet WHERE C-Claimdet.ClaimSerno = RecoveryDet.ClaimSerno 
                          AND C-Claimdet.ClaimSeq   = RecoveryDet.ClaimSeq NO-LOCK NO-ERROR.
        IF NOT AVAIL C-Claimdet THEN RETURN "Error".
        IF C-Claimdet.RecDate > Ld_From  THEN NEXT.
        /**/
        FIND FIRST B-RecoveryDet WHERE B-RecoveryDet.ClaimSerno   = RecoveryDet.Claimserno 
                                   AND B-RecoveryDet.CoverClass   = RecoveryDet.CoverClass
                                   AND B-RecoveryDet.Pin          = RecoveryDet.Pin 
                                   AND B-RecoveryDet.Status_Code  =  "P" NO-LOCK NO-ERROR.
        IF AVAIL B-RecoveryDet THEN NEXT. /*will be handled in the "P" query */ 
        /* New 07/02/07 */
        FIND FIRST C-ClaimDet WHERE C-ClaimDet.ClaimSerNo = RecoveryDet.ClaimSerNo
                                AND C-ClaimDet.RecDate    <= Ld_From
                                AND C-ClaimDet.RecType    = "1" NO-LOCK NO-ERROR.
        IF NOT AVAIL C-ClaimDet THEN NEXT. /*no evaluation was created bedore this date */
        ASSIGN li_LastEvaluation = C-Claimdet.ClaimSeq .
        IF RecoveryDet.ClaimSeq <> li_LastEvaluation THEN DO:
            FIND C-Claimdet WHERE C-Claimdet.ClaimSerno = RecoveryDet.ClaimSerno 
                              AND C-Claimdet.ClaimSeq   = RecoveryDet.ClaimSeq NO-LOCK NO-ERROR.
            IF NOT AVAIL C-Claimdet THEN RETURN "Error".
            IF C-Claimdet.RecType = "1" THEN NEXT.

        END.
        /**/
        FIND T-RecoveryDet WHERE T-RecoveryDet.ClaimSerno = RecoveryDet.ClaimSerno 
                             AND T-RecoveryDet.Pin        = RecoveryDet.Pin
                             AND T-RecoveryDet.CoverClass = RecoveryDet.CoverClass NO-LOCK NO-ERROR.
        IF AVAIL T-RecoveryDet THEN NEXT .
        FIND C-RecoveryDet WHERE RECID(C-RecoveryDet) = RECID(RecoveryDet) NO-LOCK NO-ERROR.
        IF NOT AVAIL C-RecoveryDet  THEN RETURN "Error".
        IF ld_From < TODAY  THEN DO:
            LL_CREATE = FALSE.
            FOR EACH B-RecoveryDet WHERE B-RecoveryDet.ClaimSerno = RecoveryDet.ClaimSerno 
                                     AND B-RecoveryDet.CoverClass = RecoveryDet.CoverClass 
                                     AND B-RecoveryDet.Pin        = RecoveryDet.Pin
                                     AND B-RecoveryDet.STATUS_Code = "U"  NO-LOCK  ,
                EACH ClaimDet WHERE Claimdet.ClaimSerno = B-RecoveryDet.ClaimSerno 
                                AND Claimdet.ClaimSeq   = B-recoveryDet.ClaimSeq NO-LOCK BY B-RecoveryDet.ClaimSeq DESC :
                    IF Claimdet.RecDate <= Ld_From THEN DO:
                        FIND C-RecoveryDet WHERE RECID(C-RecoveryDet) = RECID(B-RECOVERYDET) NO-LOCK NO-ERROR.
                        IF NOT AVAIL C-RECOVERYDET  THEN RETURN "ERROR".
                        LL_CREATE = TRUE.
                        LEAVE.
                    END.
            END.
        END.
        IF NOT LL_CREATE  THEN NEXT.

        ASSIGN Ld_Paid = 0 .
        FOR EACH B-RecoveryDet WHERE B-RecoveryDet.ClaimSerno = C-RecoveryDet.ClaimSerno
                                 AND B-RecoveryDet.CoverClass = C-RecoveryDet.CoverClass 
                                 AND B-RecoveryDet.Pin        = C-RecoveryDet.Pin NO-LOCK ,
            EACH Claimdet WHERE Claimdet.ClaimSerno = B-RecoveryDet.ClaimSerno 
                            AND Claimdet.ClaimSeq   = B-recoveryDet.ClaimSeq 
                            AND Claimdet.RecDate <= Ld_To NO-LOCK :
            ASSIGN Ld_Paid = Ld_Paid + B-RecoveryDet.RecovPaid.
        END.
        ASSIGN ld_Ded  = 0 . 
        FIND FIRST ClaimDet WHERE claimdet.ClaimSerno = C-RecoveryDet.ClaimSerno  
                              AND Claimdet.RecType   = "1"
                              AND Claimdet.RecDate  <= Ld_From NO-LOCK NO-ERROR.
        IF AVAIL claimdet  THEN DO:
            FOR EACH ClaimItemTrn WHERE ClaimItemTrn.claimSerno   = C-RecoveryDet.ClaimSerno 
                                    AND ClaimItemTrn.ClaimantType = "V"
                                    AND ClaimItemTrn.ClaimantNo   = 1
                                    AND ClaimItemTrn.ClaimSeq     = ClaimDet.ClaimSeq 
                                    AND LOOKUP(ClaimItemTrn.ITEM,LC_Deductible) > 0 NO-LOCK :
                ASSIGN Ld_Ded = Ld_Ded + ClaimItemTrn.ClaimEval.
            END.
        END.
        LC_FPolNo = "".
        FOR EACH ClmDetails WHERE ClmDetails.ClaimSerno = C-RecoveryDet.ClaimSerno NO-LOCK :
            IF ClmDetails.WhereInsured = C-RecoveryDet.Pin  THEN
                 ASSIGN LC_FPolNo = LC_FPolNo + "," + ClmDetails.FPolicyNo.
        END.
        IF LC_FPolNo <> "" THEN LC_FPolno = SUBSTR(LC_FPolNo,2) .
        ASSIGN Ld_Ded = ABS(Ld_Ded) .
        CREATE T-RecoveryDet.
        ASSIGN T-RecoveryDet.ClaimSerno = C-RecoveryDet.ClaimSerno
               T-RecoveryDet.Pin        = C-RecoveryDet.Pin
               T-RecoveryDet.CoverClass = C-RecoveryDet.CoverClass 
               T-RecoveryDet.ClaimSeq   = i 
               T-RecoveryDet.NAME       = {Incl\FullName.i}
               T-RecoveryDet.Cur        = Currency.Cur_Short 
               T-RecoveryDet.TotAmt     = C-RecoveryDet.RecovAmt
               T-RecoveryDet.PaidAmt    = Ld_Paid
               T-RecoveryDet.OsAmt      = C-RecoveryDet.RecovAmt - Ld_Paid
               T-RecoveryDet.PolNo      = CLaims.Product + "/" + string(Claims.Policy_No)
               T-RecoveryDet.ClaimNo    = Claims.Sub_Journal + "/" + STRING(Claims.ClaimYear,"9999") + "/" + STRING(Claims.ClaimNo)
               T-RecoveryDet.Deduct     = Ld_Ded
               T-RecoveryDet.LossDate   = Claims.DateOccured
               T-RecoveryDet.FPolNo     = LC_FPolNo.

    END. 

    IF ld_From = TODAY  THEN RETURN "".

    FOR EACH RecoveryDet WHERE RecoveryDet.STATUS_Code = "P"
                           AND (LC_Pin = "All" OR RecoveryDet.Pin = Li_Pin) NO-LOCK,
        EACH ClaimDet    WHERE ClaimDet.ClaimSerNo     = RecoveryDet.ClaimSerNo
                           AND ClaimDet.ClaimSeq       = RecoveryDet.ClaimSeq NO-LOCK,
        EACH Persons     WHERE Persons.Pin             = RecoveryDet.Pin NO-LOCK,
        EACH Claims      WHERE Claims.ClaimSerNo       = RecoveryDet.ClaimSerNo NO-LOCK,
        EACH Currency    WHERE Currency.Cur_Code       = Claims.Cur_Code NO-LOCK  BY RecoveryDet.ClaimSeq:
        RUN SetProgressBar(1).
        ASSIGN i = i + 1 .
        IF ClaimDet.RecDate <= LD_From THEN NEXT.
        ASSIGN ll_Create = FALSE. /*was o/s*/
               Ld_Paid = 0 .
        FOR EACH B-RecoveryDet WHERE B-RecoveryDet.ClaimSerno = RecoveryDet.ClaimSerno 
                                 AND B-RecoveryDet.CoverClass = RecoveryDet.CoverClass 
                                 AND B-RecoveryDet.Pin        = RecoveryDet.Pin NO-LOCK  ,
            EACH B-claimDet WHERE B-Claimdet.ClaimSerno       = B-RecoveryDet.ClaimSerno
                              AND B-Claimdet.ClaimSeq         = B-RecoveryDet.ClaimSeq NO-LOCK BY B-RecoveryDet.ClaimSeq DESC:
            IF B-Claimdet.RecDate <= Ld_To THEN DO:
                ASSIGN Ld_Paid = Ld_Paid + B-RecoveryDet.RecovPaid.
                FIND C-RecoveryDet WHERE RECID(C-RecoveryDet) = RECID(B-RECOVERYDET) NO-LOCK NO-ERROR.
                IF NOT AVAIL C-RECOVERYDET  THEN RETURN "ERROR".
                LL_CREATE = TRUE.
                LEAVE.
            END.
        END.
        IF NOT ll_Create  THEN NEXT.
        FIND T-RecoveryDet WHERE T-RecoveryDet.ClaimSerno = RecoveryDet.ClaimSerno 
                             AND T-RecoveryDet.Pin        = RecoveryDet.Pin
                             AND T-RecoveryDet.CoverClass = RecoveryDet.CoverClass NO-LOCK NO-ERROR.
        IF AVAIL T-RecoveryDet THEN NEXT.
        
            CREATE T-RecoveryDet.
            ASSIGN T-RecoveryDet.ClaimSerno = C-RecoveryDet.ClaimSerno 
                   T-RecoveryDet.Pin        = C-RecoveryDet.Pin
                   T-RecoveryDet.CoverClass = C-RecoveryDet.CoverClass
                   T-RecoveryDet.ClaimSeq   = i
                   T-RecoveryDet.NAME       = {Incl\FullName.i}
                   T-RecoveryDet.Cur        = Currency.Cur_Short 
                   T-RecoveryDet.TotAmt     = C-RecoveryDet.RecovAmt
                   T-RecoveryDet.PaidAmt    = Ld_Paid
                   T-RecoveryDet.OsAmt      = C-RecoveryDet.RecovAmt - ld_Paid
                   T-RecoveryDet.PolNo      = CLaims.Product + "/" + string(Claims.Policy_No)
                   T-RecoveryDet.ClaimNo    = Claims.Sub_Journal + "/" + STRING(Claims.ClaimYear,"9999") + "/" + STRING(Claims.ClaimNo)
                   T-RecoveryDet.Deduct     = Ld_Ded
                   T-RecoveryDet.LossDate   = Claims.DateOccured
                   T-RecoveryDet.FPolNo     = LC_FPolNo.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintPaid Dialog-Frame 
PROCEDURE PrintPaid :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
    
DEF VAR Ld_RecovEval    AS DEC  NO-UNDO.
DEF VAR Ld_RecovPaid    AS DEC  NO-UNDO.
DEF BUFFER BClaimdet    FOR Claimdet.
DEF BUFFER BRecoveryDet FOR RecoveryDet.

FOR EACH RecoveryDet NO-LOCK ,
    EACH Claimdet WHERE Claimdet.ClaimSerno = RecoveryDet.ClaimSerno 
                    AND Claimdet.ClaimSeq   = RecoveryDet.ClaimSeq 
                    AND Claimdet.RecType    = "5" /*only recovery payments */ 
                    AND ClaimDet.RecDate    >= Ld_From
                    AND Claimdet.RecDate    <= Ld_To NO-LOCK,
    EACH  Claims WHERE Claims.ClaimSerno    = ClaimDet.ClaimSerno  NO-LOCK,
    EACH Persons WHERE Persons.Pin          = RecoveryDet.Pin NO-LOCK  BREAK BY RecoveryDet.ClaimSerno BY RecoveryDet.Pin :
    FIND Currency WHERE Currency.Cur_Code = Claims.Cur_Code NO-LOCK NO-ERROR.
    IF NOT AVAIL Currency THEN RETURN "Error".
    IF LL_Insurance AND Persons.Gender <> "I" THEN NEXT.
    IF li_Pin <> 0 AND Li_Pin <> Claimdet.Pin  THEN NEXT.
    IF FIRST-OF(RecoveryDet.Pin) THEN DO:
        ASSIGN Ld_RecovEval = 0
               Ld_RecovPaid = 0 .
        FIND FIRST BClaimdet WHERE BClaimdet.Claimserno = Claimdet.ClaimSerno 
                               AND BClaimdet.RecType    = "1" NO-LOCK NO-ERROR. /*Last eval*/
        IF NOT AVAIL BClaimdet  THEN DO :
            MESSAGE "Error " .
            RETURN "Error".
        END.
        FOR EACH BRecoveryDet WHERE BRecoveryDet.ClaimSerno = BClaimdet.ClaimSErno 
                                AND BRecoveryDet.ClaimSeq   = BClaimdet.ClaimSeq 
                                AND BRecoveryDet.Pin        = RecoveryDet.Pin NO-LOCK :
            ASSIGN Ld_RecovEval = Ld_RecovEval + BRecoveryDet.RecovAmt.
    
        END.
    END.
    ASSIGN Ld_RecovPaid = Ld_RecovPaid + RecoveryDet.RecovPaid.

    ASSIGN ld_Ded  = 0 . 
    FOR EACH ClaimItemTrn WHERE ClaimItemTrn.claimSerno   = RecoveryDet.ClaimSerno 
                            AND ClaimItemTrn.ClaimantType = "V"
                            AND ClaimItemTrn.ClaimantNo   = 1
                            AND ClaimItemTrn.ClaimSeq     = bClaimDet.ClaimSeq 
                            AND LOOKUP(ClaimItemTrn.ITEM,LC_Deductible) > 0 NO-LOCK :
        ASSIGN Ld_Ded = Ld_Ded + ClaimItemTrn.ClaimEval.
    END.
    
    LC_FPolNo = "".
    FOR EACH ClmDetails WHERE ClmDetails.ClaimSerno = RecoveryDet.ClaimSerno NO-LOCK :
        IF ClmDetails.WhereInsured = RecoveryDet.Pin  THEN
             ASSIGN LC_FPolNo = LC_FPolNo + "," + ClmDetails.FPolicyNo.
    END.
    IF LC_FPolNo <> "" THEN LC_FPolno = SUBSTR(LC_FPolNo,2) .
    ASSIGN Ld_Ded = ABS(Ld_Ded) .
    FIND T-Summary  WHERE T-Summary.ClaimSerno = RecoveryDet.ClaimSerno 
                       AND T-Summary.Pin   = RecoveryDet.Pin NO-ERROR.
    IF NOT AVAIL T-Summary THEN DO:
        CREATE T-Summary.
        ASSIGN T-Summary.ClaimSerno   = RecoveryDet.ClaimSerno
               T-Summary.Pin          = RecoveryDet.Pin 
               T-Summary.NAME         = {incl\FullName.i}
               T-Summary.Cur          = Currency.Cur_Short
               T-Summary.PolNo        = Claims.Product + "/" + TRIM(STRING(Claims.Policy_No,">>>>>>>>9"))
               T-Summary.ClaimNo      = Claims.Sub_Journal + "/" + STRING(Claims.ClaimYear,"9999") + "/" + TRIM(STRING(Claims.ClaimNo,">>>>>>>9"))
               T-Summary.ClaimSeq     = ClaimDet.ClaimSeq
               T-Summary.Deduct       = LD_Ded
               T-Summary.LossDate     = Claims.DateOccured
               T-Summary.FPolNo       = LC_FPolNo. 
    END.
    ASSIGN T-Summary.TotAmt    = Ld_RecovEval
           T-Summary.PaidAmt   =  Ld_Recovpaid
           T-Summary.OSAmt     = Ld_RecovEval - Ld_Recovpaid.
           T-Summary.CrNtRef   = T-Summary.CrNtRef + "," + RecoveryDet.RecoveryNotes.
    IF LAST-OF(RecoveryDet.Pin) THEN 
        ASSIGN   T-Summary.CrNtRef  = (IF T-Summary.CrNtRef <> "" THEN SUBSTR(T-Summary.CrNtRef,2) ELSE "").
END.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintPaidOrig Dialog-Frame 
PROCEDURE PrintPaidOrig :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame :
  /*  DEF VAR LC_Status AS CHAR NO-UNDO INIT "P,U".
    DEF VAR j AS INT NO-UNDO.
    DO j = 1 TO 2 :
        FOR EACH RecoveryDet WHERE RecoveryDet.STATUS_Code = ENTRY(j,LC_status)
                               AND (   LC_Pin              = "All" 
                                    OR RecoveryDet.Pin     = Li_Pin) 
                               AND RecoveryDet.RecovPaid   <> 0        NO-LOCK ,
            EACH ClaimDet    WHERE ClaimDet.ClaimSerNo     = RecoveryDet.ClaimSerNo
                               AND ClaimDet.ClaimSeq       = RecoveryDet.ClaimSeq NO-LOCK,
            EACH Persons     WHERE Persons.Pin             = RecoveryDet.Pin NO-LOCK,
            EACH Claims      WHERE Claims.ClaimSerNo       = RecoveryDet.ClaimSerNo NO-LOCK,
            EACH Currency    WHERE Currency.Cur_Code       = Claims.Cur_Code NO-LOCK BREAK BY RecoveryDet.Pin BY RecoveryDet.ClaimSeq  :

            ASSIGN i = i + 1.
            RUN SetProgressBar(1).
            IF ClaimDet.RecDate < LD_From OR ClaimDet.RecDate > LD_To THEN NEXT.
            FIND T-Recoverydet WHERE T-RecoveryDet.ClaimSerno = RecoveryDet.ClaimSerno 
                                 AND T-RecoveryDet.Pin        = Recoverydet.Pin 
                                 AND T-RecoveryDet.CoverClass = RecoveryDet.CoverClass NO-LOCK NO-ERROR.
            IF NOT AVAIL T-RecoveryDet  THEN DO:
                CREATE T-RecoveryDet.
                ASSIGN T-RecoveryDet.ClaimSerno = RecoveryDet.ClaimSerno
                       T-RecoveryDet.Pin        = RecoveryDet.Pin
                       T-RecoveryDet.CoverClass = RecoveryDet.CoverClass 
                       T-RecoveryDet.ClaimSeq   = i
                       T-RecoveryDet.NAME       = {Incl\FullName.i}
                       T-RecoveryDet.Cur        = Currency.Cur_Short 
                       T-RecoveryDet.PolNo      = Claims.Product + "/" + STRING(Claims.Policy_No) 
                       T-RecoveryDet.ClaimNo    = Claims.Sub_Journal + "/" + STRING(Claims.ClaimYear,"9999") + "/" + STRING(Claims.ClaimNo).
            END.
            ASSIGN T-RecoveryDet.PaidAmt        = T-RecoveryDet.PaidAmt  + RecoveryDet.RecovPaid  
                   T-RecoveryDet.TotAmt         = T-RecoveryDet.TotAmt   + RecoveryDet.RecovPaid
                   T-RecoveryDet.OsAmt          = 0 
                   T-RecoveryDet.CrNTRef        = T-RecoveryDet.CrNTRef + "," + RecoveryDet.RecoveryNotes.
            IF LAST-OF(RecoveryDet.Pin) THEN
                ASSIGN T-RecoveryDet.CrNTRef = (IF T-RecoveryDet.CrNTRef <> "" THEN SUBSTR(T-RecoveryDet.CrNTRef,2) ELSE "").
        END.
    END.     */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Dialog-Frame 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
    ASSIGN Rs-Choice               = 1
           LD_From:LABEL           = "As at"
           LD_To:HIDDEN            = TRUE
           LD_From                 = TODAY
           LD_From:SCREEN-VALUE    = STRING(TODAY)
           LC_Deductible           = {&item-Ded} + "," + {&Item-SpDed} .
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Dialog-Frame 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAM iIncrementValue AS INT NO-UNDO.

DO WITH FRAME Dialog-frame:
   IF iIncrementValue = 0 THEN
      ASSIGN LC_STATUS   = "Wait..."
             PB_NRecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue.
      
   IF PB_NRecords MODULO 5 = 0 THEN DO:
      LC_STATUS = LC_STATUS + ">".
      DISPLAY LC_STATUS.
      IF LENGTH(LC_STATUS) > 60 THEN 
         LC_STATUS = "".
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData Dialog-Frame 
PROCEDURE ValidateData :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
    ASSIGN Li_Pin LD_From LD_To Rs-Choice.

    IF Li_Pin = 0 THEN
        ASSIGN LC_Pin = "All".
    ELSE
        ASSIGN LC_Pin = STRING(Li_Pin).

    IF Rs-Choice = 1 THEN DO:
        IF LD_From = ? THEN DO:
            MESSAGE "Date is unknown!"
                VIEW-AS ALERT-BOX ERROR.
            RETURN "Error".
        END.
        IF LD_From > TODAY THEN DO:
            MESSAGE "Date cannot be greater than Today!"
                VIEW-AS ALERT-BOX ERROR.
            RETURN "Error".
        END.
    END.
    IF Rs-Choice = 2 THEN DO:
        IF LD_To = ? OR LD_From = ? THEN DO:
            MESSAGE "One Date at least is unknown!"
                VIEW-AS ALERT-BOX ERROR.
            RETURN "Error".
        END.
        IF LD_From > LD_To OR LD_To > TODAY THEN DO:
            MESSAGE "Error in Date!"
                VIEW-AS ALERT-BOX ERROR.
            RETURN "Error".
        END.
    END.
RETURN "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

