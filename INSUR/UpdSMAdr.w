&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: Insur\InpSMAdr.w
Description: Input Subject Matter Assured Address
 Parameters: Input BUFFERS
             OUTPUT PL_Cancel
     Author: Nabil J. Salloum
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF PARAMETER    BUFFER PRODUCT  FOR PRODUCT.
DEF PARAMETER    BUFFER POLSMA   FOR POLSMA.
DEF PARAMETER    BUFFER POLCOM   FOR POLCOM.
DEF INPUT        PARAMETER PC_MainCoB AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_Action  AS CHAR NO-UNDO.
DEF OUTPUT       PARAMETER PL_Cancel  AS LOG  NO-UNDO.
&ELSE
DEF VAR PL_Cancel AS LOG   NO-UNDO.
DEF VAR PC_Action AS CHAR  NO-UNDO.
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR     NO-UNDO.
DEF VAR LI_Work     AS INT      NO-UNDO.
DEF VAR LL_Work     AS LOG      NO-UNDO.
DEF VAR POLSMA-REC  AS RECID    NO-UNDO.
DEF VAR cString     AS CHAR     NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LD_SumAtRisk LI_CoBRiskNo LC_RiskDesc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-5 LC_Building LC_StreetName LC_CityName LC_LocCode ~
LC_PlotNo 
&Scoped-define List-6 LI_ACardNo LC_Building LC_StreetName LC_CityName ~
LC_LocCode LC_Location LI_PlotZone LC_PlotNo 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 13 BY 1.14 TOOLTIP "Cancel Changes"
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "Save":L 
     SIZE 13 BY 1.14 TOOLTIP "Save and Exit"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Building AS CHARACTER FORMAT "X(60)" 
     LABEL "&Building" 
     VIEW-AS FILL-IN 
     SIZE 60 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CityName AS CHARACTER FORMAT "X(60)" 
     LABEL "&City" 
     VIEW-AS FILL-IN 
     SIZE 60 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Location AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 45.8 BY 1.05 TOOLTIP "Address Location"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_LocCode AS CHARACTER FORMAT "X(8)" 
     LABEL "&Location" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_PlotNo AS CHARACTER FORMAT "X(20)" 
     LABEL "&Plot No" 
     VIEW-AS FILL-IN 
     SIZE 36.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_RiskDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 65.6 BY 1.05 TOOLTIP "Risk Category"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_StreetName AS CHARACTER FORMAT "X(60)" 
     LABEL "&Street" 
     VIEW-AS FILL-IN 
     SIZE 60 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_SumAtRisk AS DECIMAL FORMAT ">>>,>>>,>>>,>>>":U INITIAL 0 
     LABEL "SAR" 
     VIEW-AS FILL-IN 
     SIZE 20.6 BY 1.05 TOOLTIP "Sum at Risk"
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LI_ACardNo AS INTEGER FORMAT ">>>,>>>,>>>" INITIAL 0 
     LABEL "&Accum.Card#" 
     VIEW-AS FILL-IN 
     SIZE 14.2 BY 1.05 TOOLTIP "Accumulation Card no."
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_CoBRiskNo AS INTEGER FORMAT ">>>9" INITIAL 0 
     LABEL "Risk Category" 
     VIEW-AS FILL-IN 
     SIZE 9 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_PlotZone AS INTEGER FORMAT "9999" INITIAL 0 
     LABEL "Plot zone" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-ADR
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 78.6 BY 7.33.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LD_SumAtRisk AT ROW 2.48 COL 56.4 COLON-ALIGNED
     LI_CoBRiskNo AT ROW 1.14 COL 17 COLON-ALIGNED HELP
          "Risk No. (as per Class of Business)" DEBLANK  AUTO-RETURN 
     LC_RiskDesc AT ROW 1.14 COL 28.6 NO-LABEL
     LI_ACardNo AT ROW 2.48 COL 17 COLON-ALIGNED HELP
          "Accumulation Card No" DEBLANK  AUTO-RETURN 
     LC_Building AT ROW 3.62 COL 17 COLON-ALIGNED HELP
          "Building / Owner Name" DEBLANK  AUTO-RETURN 
     LC_StreetName AT ROW 4.81 COL 17 COLON-ALIGNED HELP
          "Street / Place Name where Building is Located" DEBLANK  AUTO-RETURN 
     LC_CityName AT ROW 6 COL 17 COLON-ALIGNED HELP
          "City where Building is Located" DEBLANK  AUTO-RETURN 
     LC_LocCode AT ROW 7.14 COL 17 COLON-ALIGNED HELP
          "Location Code" DEBLANK  AUTO-RETURN 
     LC_Location AT ROW 7.14 COL 33.2 NO-LABEL
     LI_PlotZone AT ROW 8.29 COL 17 COLON-ALIGNED HELP
          "Plot Zone (Caza + Plot Area)" DEBLANK  AUTO-RETURN 
     LC_PlotNo AT ROW 8.29 COL 40.2 COLON-ALIGNED HELP
          "Building Plot No." DEBLANK  AUTO-RETURN 
     Btn_OK AT ROW 7.14 COL 81.4
     Btn_Cancel AT ROW 8.38 COL 81.4
     RECT-ADR AT ROW 2.29 COL 1.8
     SPACE(15.19) SKIP(0.13)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Update Insured's Site Address":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
   Custom                                                               */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN LC_Building IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 5 6                                             */
ASSIGN 
       LC_Building:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_CityName IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 5 6                                             */
ASSIGN 
       LC_CityName:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_Location IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE ALIGN-L 6                                       */
ASSIGN 
       LC_Location:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_LocCode IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 5 6                                             */
ASSIGN 
       LC_LocCode:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_PlotNo IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 5 6                                             */
ASSIGN 
       LC_PlotNo:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_RiskDesc IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_StreetName IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 5 6                                             */
ASSIGN 
       LC_StreetName:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_SumAtRisk IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_ACardNo IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 6                                               */
/* SETTINGS FOR FILL-IN LI_CoBRiskNo IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_PlotZone IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LI_PlotZone:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-ADR IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       RECT-ADR:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON ALT-ENTER OF FRAME Main-Dlg /* Update Insured's Site Address */
DO:
   APPLY "CHOOSE" TO Btn_OK.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Update Insured's Site Address */
DO:
  APPLY "CHOOSE" TO Btn_Cancel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Update Insured's Site Address */
DO:
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   ASSIGN PL_Cancel = no.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PL_Cancel.
  &ENDIF
   RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
  ASSIGN PL_Cancel = yes.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PL_Cancel.
  &ENDIF
   RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Dlg
ON CHOOSE OF Btn_OK IN FRAME Main-Dlg /* Save */
DO:
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   FIND POLSMA WHERE RECID(POLSMA) = POLSMA-REC 
               EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE POLSMA THEN DO:
      MESSAGE "Record Locked by another User" SKIP
              "Please try sometimes later"
         VIEW-AS ALERT-BOX INFORMATION.
      APPLY "CHOOSE" TO Btn_Cancel.
   END.
   ELSE DO:
      ASSIGN POLSMA.Building    = LC_Building
             POLSMA.CityName    = LC_CityName
             POLSMA.Loc_Code    = LC_LocCode
             POLSMA.PlotNo      = LC_PlotNo
             POLSMA.StreetName  = LC_StreetName
             POLSMA.ACardNo     = LI_ACardNo
             POLSMA.PlotZone    = LI_PlotZone
             POLSMA.Risk_No     = LI_CoBRiskNo.
      RUN insur\SMAWord.p (BUFFER POLSMA, BUFFER POLCOM, OUTPUT cString).
      ASSIGN POLSMA.WordIndex = cString.
      FIND POLSMA WHERE RECID(POLSMA) = POLSMA-REC NO-LOCK NO-ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_LocCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_LocCode Main-Dlg
ON HELP OF LC_LocCode IN FRAME Main-Dlg /* Location */
DO:
  DEF VAR LC_ADDRESS AS CHAR NO-UNDO.
  DEF VAR LC_RETURN  AS CHAR NO-UNDO.
  ASSIGN LC_Building
         LC_StreetName
         LC_CityName
         LC_Address = LC_Building + chr(13) + chr(10) +
                      LC_StreetName + chr(13) + chr(10) +
                      LC_CityName
         LC_RETURN = SELF:SCREEN-VALUE.
  RUN help\Location.w(False, LC_Address, INPUT-OUTPUT LC_RETURN).
  IF NUM-ENTRIES(LC_RETURN) = 2 THEN
     ASSIGN {&SELF-NAME}:SCREEN-VALUE = ENTRY(1, LC_RETURN)
            LC_Location:SCREEN-VALUE  = ENTRY(2, LC_RETURN).
  /* MESSAGE LC_Return. */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_LocCode Main-Dlg
ON LEAVE OF LC_LocCode IN FRAME Main-Dlg /* Location */
DO:
   ASSIGN {&SELF-NAME}.
   RUN lib\GetLoc.p ({&SELF-NAME}, yes, OUTPUT LC_WORK).
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO {&SELF-NAME}.
      RETURN NO-APPLY.
   END.
   FIND LOCATION WHERE LOCATION.Loc_Code = LC_LocCode NO-LOCK NO-ERROR.
   IF NOT AVAILABLE LOCATION THEN DO:
      APPLY "HELP" TO {&SELF-NAME}.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_Location = LC_WORK
          LI_PlotZone = LOCATION.PlotZone.
   DISPLAY LI_PlotZone LC_Location
      WITH FRAME Main-Dlg.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_CoBRiskNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_CoBRiskNo Main-Dlg
ON HELP OF LI_CoBRiskNo IN FRAME Main-Dlg /* Risk Category */
DO:
  DEF VAR LC_RETURN  AS CHAR NO-UNDO.
  ASSIGN LC_RETURN = SELF:SCREEN-VALUE.
  RUN help\CoBRisk.w(False, PC_MainCoB, POLCOM.Und_Yr, INPUT-OUTPUT LC_RETURN).
  IF NUM-ENTRIES(LC_RETURN) = 2 THEN
     ASSIGN {&SELF-NAME}:SCREEN-VALUE = ENTRY(1, LC_RETURN)
            LC_RiskDesc:SCREEN-VALUE  = ENTRY(2, LC_RETURN).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_CoBRiskNo Main-Dlg
ON LEAVE OF LI_CoBRiskNo IN FRAME Main-Dlg /* Risk Category */
DO:
   ASSIGN {&SELF-NAME}.
   FIND COBRISK WHERE COBRISK.Class_Code = PC_MainCoB
                  AND COBRISK.Risk_No    = LI_CoBRiskNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE COBRISK THEN DO:
      ASSIGN LC_RiskDesc = "*** Not Found ***"
             LC_RiskDesc:SCREEN-VALUE = LC_RiskDesc.
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_RiskDesc = COBRISK.Risk_Name
          LC_RiskDesc:SCREEN-VALUE = LC_RiskDesc.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN POLSMA-REC    = RECID(POLSMA)
          PL_Cancel     = no
          LC_Building   = POLSMA.Building
          LC_CityName   = POLSMA.CityName 
          LC_LocCode    = POLSMA.Loc_Code
          LC_PlotNo     = POLSMA.PlotNo
          LC_StreetName = POLSMA.StreetName
          LI_ACardNo    = POLSMA.ACardNo
          LI_PlotZone   = POLSMA.PlotZone
          LI_CoBRiskNo  = POLSMA.Risk_No
          LD_SumAtRisk  = POLSMA.SumAtRisk.
   FIND CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
   IF AVAILABLE CURRENCY THEN LD_SumAtRisk:LABEL = "SAR/" + CURRENCY.Cur_Short.
   IF LC_LocCode <> "" THEN
      RUN lib\GetLoc.p (LC_LocCode, no, OUTPUT LC_Location).
   IF LI_CoBRiskNo = 0 THEN
      ASSIGN LC_RiskDesc = "*** Undefined ***".
   ELSE DO:
      FIND COBRISK WHERE COBRISK.Class_Code = PC_MainCoB
                     AND COBRISK.Risk_No    = LI_CoBRiskNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE COBRISK THEN
         ASSIGN LC_RiskDesc = "*** Not Found ***".
      ELSE
         ASSIGN LC_RiskDesc = COBRISK.Risk_Name.
   END.
   IF PRODUCT.SMAAdr THEN
      FRAME Main-Dlg:TITLE = "Subject Matter Assured no. " + Trim(String(POLSMA.SMA_No, ">>>>>>9")) +
                             " - Address and Risk Category".
   ELSE
      FRAME Main-Dlg:TITLE = "Subject Matter Assured no. " + Trim(String(POLSMA.SMA_No, ">>>>>>9")) +
                             " - Risk Category".
   RUN enable_UI.
   IF PRODUCT.SMAAdr THEN
      DISPLAY {&LIST-5} LC_Location LI_PlotZone RECT-ADR
         WITH FRAME {&FRAME-NAME}.

   IF PC_Action = "VIEW" THEN DO:
      ASSIGN Btn_OK:SENSITIVE   = no
             Btn_Cancel:LABEL   = "Done"
             Btn_Cancel:TOOLTIP = "Done".
      DISABLE LI_CoBRiskNo WITH FRAME {&FRAME-NAME}.
   END.
   ELSE DO:
      IF PRODUCT.SMAAdr THEN
         ENABLE {&LIST-5} WITH FRAME {&FRAME-NAME}.
   END.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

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
  DISPLAY LD_SumAtRisk LI_CoBRiskNo LC_RiskDesc 
      WITH FRAME Main-Dlg.
  ENABLE Btn_OK Btn_Cancel 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Main-Dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   ASSIGN /* LI_CoBRiskNo */
          {&LIST-5}.
   /*
   IF LI_CoBRiskNo = 0 THEN DO:
      MESSAGE "Invalid Risk Category!"
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LI_CoBRiskNo.
      RETURN "ERROR".
   END.
   */
   IF PRODUCT.SMAAdr THEN DO:
      IF LC_LocCode = "" THEN DO:
         MESSAGE "Invalid Location Code!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO LC_LocCode.
         RETURN "ERROR".
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


