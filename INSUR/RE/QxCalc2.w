&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME COMPUTE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS COMPUTE-FRAME 
/*------------------------------------------------------------------------
         File: insur\re\QxCalc.w
  Description: Compute Yearly QX Rates
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
DEF INPUT PARAMETER PC_QxCode  AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PC_QxTable AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PI_MinAge  AS INT   NO-UNDO.

/* Local Variable Definitions ---                                       */

DEF VAR LC_QxList  AS CHAR NO-UNDO.
DEF VAR LC_QxCodes AS CHAR NO-UNDO.
DEF VAR LC_QxCode  AS CHAR NO-UNDO.
DEF VAR LC_QxTable AS CHAR NO-UNDO.
DEF VAR LI_Si                 AS INT    NO-UNDO.
DEF VAR LD_SRate              AS DEC    NO-UNDO.
DEF VAR LD_DRate              AS DEC    NO-UNDO.
DEF VAR i                     AS INT    NO-UNDO.
DEF VAR LI_Work               AS INT    NO-UNDO.
DEF VAR LI_MaxAge             AS INT    NO-UNDO.

DEF SHARED TEMP-TABLE   QXTEMP  NO-UNDO 
    FIELD QxAge AS INT LABEL "Age" FORMAT ">>9"
    FIELD R     AS DEC LABEL "yr"  FORMAT ">>>>>9.999" EXTENT 80
    INDEX QXTEMP IS UNIQUE PRIMARY QxAge.

DEF BUFFER     B-QXRATES          FOR QXRATES.

ASSIGN LC_QXList = ""
       LC_QXCodes = "".
FOR EACH CODES WHERE CODES.Tbl_Name  = "_QX-TABLES" NO-LOCK:
    ASSIGN LC_QxCodes = LC_QxCodes + "," + CODES.Code
           LC_QxList  = LC_QxList  + "," + REPLACE(CODES.Eng_Full,","," ").
END.

ASSIGN LC_QxCodes  = SUBSTR(LC_QxCodes,2)
       LC_QxList   = SUBSTR(LC_QxList,2)
       LC_QxTable  = ENTRY(1, LC_QxCodes).

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME COMPUTE-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LI_DFromAge LI_DToAge LI_DTerm CB-QxTables ~
QX-Table LI_SFromAge LI_STerm MULT-FILL ADD-FILL LD_MinRate Btn_OK ~
Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LI_DFromAge LI_DToAge LI_DTerm CB-QxTables ~
QX-Table TABLE-FILL LI_SFromAge LI_SToAge LI_STerm MULT-FILL ADD-FILL ~
LD_MinRate 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-5 LI_DFromAge LI_DToAge LI_DTerm CB-QxTables QX-Table ~
LI_SFromAge LI_STerm MULT-FILL ADD-FILL LD_MinRate 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Close" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK 
     LABEL "Compute" 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE CB-QxTables AS CHARACTER FORMAT "X(40)":U 
     LABEL "Base Table" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "","" 
     SIZE 51.2 BY 1 TOOLTIP "Select Table from Rates are retreived"
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE ADD-FILL AS DECIMAL FORMAT "->>9.999":U INITIAL 0 
     LABEL "+ the Value" 
     VIEW-AS FILL-IN 
     SIZE 10 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_MinRate AS DECIMAL FORMAT ">>9.999":U INITIAL 0 
     LABEL "Minimum Rate/mil" 
     VIEW-AS FILL-IN 
     SIZE 10 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_DFromAge AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "Compute Rates for Age Bracket - From" 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_DTerm AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "of Term Age" 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_DToAge AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_SFromAge AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "Using Ages Starting From" 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_STerm AS INTEGER FORMAT ">>9":U INITIAL 1 
     LABEL "of Term Age" 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_SToAge AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "To" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE MULT-FILL AS DECIMAL FORMAT "9.999":U INITIAL 1 
     LABEL "New Rate = Source Rate x By" 
     VIEW-AS FILL-IN 
     SIZE 10 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE QX-Table AS CHARACTER FORMAT "X(8)" 
     LABEL "Source Table" 
     VIEW-AS FILL-IN 
     SIZE 18.8 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE TABLE-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 55.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE MAIN-RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 93.8 BY 5.38.

DEFINE RECTANGLE RECT-24
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.4 BY 1.48.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME COMPUTE-FRAME
     LI_DFromAge AT ROW 1.48 COL 47 COLON-ALIGNED HELP
          "Enter Starting Age" DEBLANK  AUTO-RETURN 
     LI_DToAge AT ROW 1.48 COL 60.4 COLON-ALIGNED HELP
          "Enter Ending Age" DEBLANK  AUTO-RETURN 
     LI_DTerm AT ROW 1.48 COL 84.8 COLON-ALIGNED HELP
          "Enter Ending Age" DEBLANK  AUTO-RETURN 
     CB-QxTables AT ROW 2.71 COL 17.2 COLON-ALIGNED HELP
          "Select Age Related Table Type"
     QX-Table AT ROW 3.95 COL 17.2 COLON-ALIGNED HELP
          "Rates Table Identification Code" DEBLANK  AUTO-RETURN 
     TABLE-FILL AT ROW 3.95 COL 37 COLON-ALIGNED NO-LABEL
     LI_SFromAge AT ROW 5.24 COL 47 COLON-ALIGNED HELP
          "Enter Starting Age" DEBLANK  AUTO-RETURN 
     LI_SToAge AT ROW 5.24 COL 60.4 COLON-ALIGNED HELP
          "Enter Ending Age" DEBLANK  AUTO-RETURN 
     LI_STerm AT ROW 5.24 COL 84.8 COLON-ALIGNED HELP
          "Enter Ending Age" DEBLANK  AUTO-RETURN 
     MULT-FILL AT ROW 7.14 COL 33.6 COLON-ALIGNED HELP
          "Enter Multiplier Ratio"
     ADD-FILL AT ROW 7.14 COL 58.2 COLON-ALIGNED HELP
          "Enter Constant to Add or Subtract" DEBLANK  AUTO-RETURN 
     LD_MinRate AT ROW 8.43 COL 33.6 COLON-ALIGNED HELP
          "Enter Multiplier Ratio"
     Btn_OK AT ROW 8.57 COL 61.4
     Btn_Cancel AT ROW 8.57 COL 79.6
     MAIN-RECT-2 AT ROW 1.19 COL 2
     RECT-24 AT ROW 8.43 COL 60.4
     SPACE(0.59) SKIP(0.03)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Computing Rates"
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
/* SETTINGS FOR DIALOG-BOX COMPUTE-FRAME
                                                                        */
ASSIGN 
       FRAME COMPUTE-FRAME:SCROLLABLE       = FALSE
       FRAME COMPUTE-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN ADD-FILL IN FRAME COMPUTE-FRAME
   5                                                                    */
/* SETTINGS FOR COMBO-BOX CB-QxTables IN FRAME COMPUTE-FRAME
   5                                                                    */
/* SETTINGS FOR FILL-IN LD_MinRate IN FRAME COMPUTE-FRAME
   5                                                                    */
/* SETTINGS FOR FILL-IN LI_DFromAge IN FRAME COMPUTE-FRAME
   5                                                                    */
/* SETTINGS FOR FILL-IN LI_DTerm IN FRAME COMPUTE-FRAME
   5                                                                    */
/* SETTINGS FOR FILL-IN LI_DToAge IN FRAME COMPUTE-FRAME
   5                                                                    */
/* SETTINGS FOR FILL-IN LI_SFromAge IN FRAME COMPUTE-FRAME
   5                                                                    */
/* SETTINGS FOR FILL-IN LI_STerm IN FRAME COMPUTE-FRAME
   5                                                                    */
/* SETTINGS FOR FILL-IN LI_SToAge IN FRAME COMPUTE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE MAIN-RECT-2 IN FRAME COMPUTE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN MULT-FILL IN FRAME COMPUTE-FRAME
   5                                                                    */
/* SETTINGS FOR FILL-IN QX-Table IN FRAME COMPUTE-FRAME
   5                                                                    */
/* SETTINGS FOR RECTANGLE RECT-24 IN FRAME COMPUTE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TABLE-FILL IN FRAME COMPUTE-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX COMPUTE-FRAME
/* Query rebuild information for DIALOG-BOX COMPUTE-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX COMPUTE-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME COMPUTE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COMPUTE-FRAME COMPUTE-FRAME
ON WINDOW-CLOSE OF FRAME COMPUTE-FRAME /* Computing Rates */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ADD-FILL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ADD-FILL COMPUTE-FRAME
ON LEAVE OF ADD-FILL IN FRAME COMPUTE-FRAME /* + the Value */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK COMPUTE-FRAME
ON CHOOSE OF Btn_OK IN FRAME COMPUTE-FRAME /* Compute */
DO:
  DEF VAR LC_Saved   AS CHAR    NO-UNDO.
  ASSIGN LI_DFromAge
         LI_DToAge
         LI_DTerm
         LI_SFromAge
         LI_STerm
         QX-Table
         MULT-FILL
         ADD-FILL
         LD_MinRate.
  RUN ValidateForm.
  IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  RUN ComputeNow (LC_QxCode, QX-Table, "M").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB-QxTables
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB-QxTables COMPUTE-FRAME
ON RETURN OF CB-QxTables IN FRAME COMPUTE-FRAME /* Base Table */
DO:
  APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB-QxTables COMPUTE-FRAME
ON VALUE-CHANGED OF CB-QxTables IN FRAME COMPUTE-FRAME /* Base Table */
DO:
   ASSIGN {&SELF-NAME}
          LI_WORK   = LOOKUP(CB-QxTAbles:SCREEN-VALUE, LC_QxList)
          LC_QxCode = ENTRY(LI_WORK, LC_QxCodes)
          QX-Table:SCREEN-VALUE = ""
          QX-Table = ""
          TABLE-FILL:SCREEN-VALUE = "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_MinRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_MinRate COMPUTE-FRAME
ON LEAVE OF LD_MinRate IN FRAME COMPUTE-FRAME /* Minimum Rate/mil */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_DFromAge
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_DFromAge COMPUTE-FRAME
ON LEAVE OF LI_DFromAge IN FRAME COMPUTE-FRAME /* Compute Rates for Age Bracket - From */
DO:
  ASSIGN {&SELF-NAME}.
  IF {&SELF-NAME} < PI_MinAge OR 
     {&SELF-NAME} > LI_MaxAge THEN DO:
     MESSAGE "Invalid Age!" SKIP(1)
             "Min.Age:" PI_MinAge SKIP
             "Max.Age:" LI_MaxAge
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  IF LI_SFromAge > 0 THEN DO:
     ASSIGN LI_SToAge = LI_SFromAge + (LI_DToAge - LI_DFromAge).
     DISPLAY LI_SToAge
        WITH FRAME COMPUTE-FRAME.
  END.
  Btn_OK:LABEL = "Compute".
  ENABLE Btn_OK WITH FRAME COMPUTE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_DTerm
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_DTerm COMPUTE-FRAME
ON LEAVE OF LI_DTerm IN FRAME COMPUTE-FRAME /* of Term Age */
DO:
  ASSIGN {&SELF-NAME}.
  IF {&SELF-NAME} < 1 OR {&SELF-NAME} > LI_MaxAge THEN DO:
     MESSAGE "Invalid Term Age!"
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_DToAge
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_DToAge COMPUTE-FRAME
ON LEAVE OF LI_DToAge IN FRAME COMPUTE-FRAME /* To */
DO:
  ASSIGN {&SELF-NAME}.
  IF {&SELF-NAME} < 1 OR {&SELF-NAME} > LI_MaxAge THEN DO:
     MESSAGE "Invalid Age!"
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  IF LI_DFromAge > LI_DToAge THEN DO:
     MESSAGE "From Age is > than To Age!"
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  IF LI_SFromAge > 0 THEN DO:
     ASSIGN LI_SToAge = LI_SFromAge + (LI_DToAge - LI_DFromAge).
     DISPLAY LI_SToAge
        WITH FRAME COMPUTE-FRAME.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_SFromAge
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_SFromAge COMPUTE-FRAME
ON LEAVE OF LI_SFromAge IN FRAME COMPUTE-FRAME /* Using Ages Starting From */
DO:
  ASSIGN {&SELF-NAME}.
  IF {&SELF-NAME} < PI_MinAge OR 
     {&SELF-NAME} > LI_MaxAge THEN DO:
     MESSAGE "Invalid Age!" SKIP(1)
             "Min.Age:" PI_MinAge SKIP
             "Max.Age:" LI_MaxAge
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  ASSIGN LI_SToAge = LI_SFromAge + (LI_DToAge - LI_DFromAge).
  DISPLAY LI_SToAge
     WITH FRAME COMPUTE-FRAME.
  IF LI_SToAge > LI_MaxAge THEN DO:
     MESSAGE "Invalid Age!"
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_STerm
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_STerm COMPUTE-FRAME
ON LEAVE OF LI_STerm IN FRAME COMPUTE-FRAME /* of Term Age */
DO:
  ASSIGN {&SELF-NAME}.
  IF {&SELF-NAME} < 1 OR {&SELF-NAME} > LI_MaxAge THEN DO:
     MESSAGE "Invalid Term Age!"
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MULT-FILL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MULT-FILL COMPUTE-FRAME
ON LEAVE OF MULT-FILL IN FRAME COMPUTE-FRAME /* New Rate = Source Rate x By */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QX-Table
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QX-Table COMPUTE-FRAME
ON HELP OF QX-Table IN FRAME COMPUTE-FRAME /* Source Table */
DO:
  &SCOPED-DEFINE DESC-FIELD    TABLE-FILL
  &SCOPED-DEFINE DISPLAY-MSG   no
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  ASSIGN LC_RETURN = SELF:SCREEN-VALUE.
  RUN help\QxRates2.W(LC_QxCode, True, OUTPUT LC_RETURN).
  IF LC_RETURN <> "" THEN DO:
     IF NUM-ENTRIES(LC_RETURN) > 1 THEN
        ASSIGN SELF:SCREEN-VALUE = ENTRY(1, LC_RETURN)
               {&DESC-FIELD}:SCREEN-VALUE = ENTRY(2, LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.
  END.
  ASSIGN {&SELF-NAME}.
  APPLY "ENTRY" TO SELF.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QX-Table COMPUTE-FRAME
ON LEAVE OF QX-Table IN FRAME COMPUTE-FRAME /* Source Table */
DO:
  &SCOPED-DEFINE DESC-FIELD    TABLE-FILL
  &SCOPED-DEFINE DISPLAY-MSG   YES
  IF LC_QxCode = "" THEN DO:
     MESSAGE "Undefined Base Table!"
        VIEW-AS ALERT-BOX ERROR.
     APPLY "ENTRY" TO CB-QxTables.
     RETURN NO-APPLY.
  END.
  ASSIGN {&SELF-NAME}.
  RUN lib\GETQXTBL.p (LC_QxCode, {&SELF-NAME},{&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
  {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
  IF RETURN-VALUE = "ERROR" THEN DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  FIND QXTABLE WHERE QXTABLE.QXCode  = LC_QxCode
                 AND QXTABLE.QXTable = QX-Table NO-LOCK NO-ERROR.
  IF QXTABLE.QXType <> "2" THEN DO:
     MESSAGE "Source Table must be a Term Assurance Table!"
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK COMPUTE-FRAME 


/* ***************************  Main Block  *************************** */
ASSIGN CB-QxTables:LIST-ITEMS IN FRAME COMPUTE-FRAME = LC_QxList
       LC_QxTable = ENTRY(1, LC_QxCodes)
       LC_QxCode  = "".
FIND LAST QXTEMP NO-LOCK NO-ERROR.
ASSIGN LI_MaxAge = QXTEMP.QxAge.

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   ASSIGN LC_QxCode   = PC_QxCode
          LI_Work     = LOOKUP(LC_QxCode, LC_QxCodes)
          CB-QxTables = ENTRY(LI_Work, LC_QxList)
          QX-Table    = PC_QxTable
          LC_QxTable  = ENTRY(1, LC_QxCodes).
   DISPLAY CB-QxTables
           QX-Table
      WITH FRAME COMPUTE-FRAME.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeNow COMPUTE-FRAME 
PROCEDURE ComputeNow :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF INPUT PARAMETER PC_CODE   AS CHAR   NO-UNDO.
DEF INPUT PARAMETER PC_TABLE  AS CHAR   NO-UNDO.
DEF INPUT PARAMETER PC_Gender AS CHAR   NO-UNDO.

DO WITH FRAME COMPUTE-FRAME:
   ASSIGN LI_Work = LI_SFromAge - 1.
   DISABLE Btn_OK WITH FRAME COMPUTE-FRAME.
   FOR EACH QXTEMP WHERE QXTEMP.QxAge >= LI_DFromAge
                     AND QXTEMP.QxAge <= LI_DToAge:
       ASSIGN LI_Work = LI_Work + 1.
       FIND B-QXRATES WHERE B-QXRATES.QX_Code   = PC_CODE
                        AND B-QXRATES.QX_Table  = PC_TABLE 
                        AND B-QXRATES.QX_Gender = PC_Gender
                        AND B-QXRATES.QX_Age    = LI_Work NO-LOCK NO-ERROR.
       IF AVAILABLE B-QXRATES THEN
          ASSIGN LD_SRate = DECIMAL(ENTRY(LI_STerm, B-QXRATES.QX_Rates))
                 LD_DRate = MAX(LD_MinRate,(LD_SRate * MULT-FILL) + ADD-FILL)
                 QXTEMP.R[LI_DTerm] = LD_DRate.
   END.
   Btn_OK:LABEL = "Done".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI COMPUTE-FRAME _DEFAULT-DISABLE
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
  HIDE FRAME COMPUTE-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI COMPUTE-FRAME _DEFAULT-ENABLE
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
  DISPLAY LI_DFromAge LI_DToAge LI_DTerm CB-QxTables QX-Table TABLE-FILL 
          LI_SFromAge LI_SToAge LI_STerm MULT-FILL ADD-FILL LD_MinRate 
      WITH FRAME COMPUTE-FRAME.
  ENABLE LI_DFromAge LI_DToAge LI_DTerm CB-QxTables QX-Table LI_SFromAge 
         LI_STerm MULT-FILL ADD-FILL LD_MinRate Btn_OK Btn_Cancel 
      WITH FRAME COMPUTE-FRAME.
  VIEW FRAME COMPUTE-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-COMPUTE-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm COMPUTE-FRAME 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME COMPUTE-FRAME:
   IF LI_DFromAge = 0  OR
      LI_DToAge   = 0  OR
      LI_SFromAge = 0  OR
      LC_QxCode   = "" OR
      QX-Table    = "" THEN DO:
      MESSAGE "Please Complete Form and Retry!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF LI_DTerm > LI_MaxAge THEN DO:
     MESSAGE "Invalid Destination Term Age!" SKIP(1)
             "Max.Age:" LI_MaxAge
        VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF LI_DFromAge > LI_DToAge THEN DO:
      MESSAGE "From Age is > than To Age!"
         VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
   END.
   ASSIGN LI_SToAge = LI_SFromAge + (LI_DToAge - LI_DFromAge).
   DISPLAY LI_SToAge.
   IF LI_SToAge > LI_MaxAge THEN DO:
      MESSAGE "Invalid Age!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF LI_STerm > LI_MaxAge THEN DO:
     MESSAGE "Invalid Source Term Age!" SKIP(1)
             "Max.Age:" LI_MaxAge
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


