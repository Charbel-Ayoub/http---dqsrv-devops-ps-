&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE SHARED TEMP-TABLE T-ClmDetails NO-UNDO LIKE ClmDetails
       FIELD T-STATUS AS CHAR
       FIELD T-Save   AS LOG.
DEFINE SHARED TEMP-TABLE T-QUOTATION NO-UNDO LIKE QUOTATION
       FIELD T-Seq AS INT
       FIELD T-Desc AS CHAR.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Frame 
/*------------------------------------------------------------------------
 File       : TotalLoss.w
 Description:                                                           */

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\GetProg.i}
{thecompanyname.i}
{insur\Claims\MotorClaims\MotorClm-Var.i NEW}  



/* PARAMETERS DEFINITIONS:   */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAM PC_Action       AS CHAR NO-UNDO. 
    DEF INPUT PARAM PI_ClmSerNo     AS INT  NO-UNDO.
    DEF INPUT PARAM PI_VehNo        AS INT  NO-UNDO.
    DEF INPUT PARAM PC_RealAction   AS CHAR  NO-UNDO.
&ELSE
    DEF VAR PC_Action    AS CHAR NO-UNDO.
    DEF VAR PI_ClmSerNo  AS INT  NO-UNDO.
    DEF VAR PI_VehNo     AS INT  NO-UNDO.
    DEF VAR PC_RealAction  AS CHAR  NO-UNDO.
    ASSIGN PC_Action   = "Edit"
           PI_ClmSerNo = 323858 
           PI_VehNo    = 1. 

&ENDIF

/* VARIABLES DEFINITIONS    */
/*
&SCOPED-DEFINE Item-Ded          "Ded"
&SCOPED-DEFINE Item-SpDed        "SpDed"
  i added the include */
DEF VAR LC_DocType     AS CHAR NO-UNDO.
DEF VAR LC_Program     AS CHAR NO-UNDO.
DEF VAR LC_Deduct      AS CHAR NO-UNDO.
DEF VAR LD_Deductible  AS DEC  NO-UNDO.
DEF VAR LD_DepMth      AS DEC  NO-UNDO. 
DEF VAR LD_MinDepGrp   AS DEC  NO-UNDO. 
DEF VAR LD_DepComp     AS DEC  NO-UNDO.
DEF VAR LC_Fees        AS CHAR NO-UNDO.
DEF VAR LD_Fees        AS DEC  NO-UNDO.
DEF VAR LD_MinDep      AS DEC  NO-UNDO.
DEF VAR LL_Work        AS LOG  NO-UNDO.

/*marie */
DEF VAR LC_VehCvr      AS CHAR  NO-UNDO.
DEF VAR LC_Work        AS CHAR  NO-UNDO.
DEF VAR LD_ToLCRate    AS DEC   NO-UNDO.
DEF VAR LD_ToCCRate    AS DEC   NO-UNDO.
DEF VAR LD_CCRate      AS DEC   NO-UNDO.
DEF VAR LD_CYRate      AS DEC   NO-UNDO.
DEF VAR LI_CCDec       AS INT   NO-UNDO.
DEF VAR LI_LCDec       AS INT   NO-UNDO.
DEF VAR LD_OSClaim     AS DEC   NO-UNDO.
DEF VAR LD_PaidFees    AS DEC   NO-UNDO.
DEF VAR LD_OSFees      AS DEC   NO-UNDO.
DEF VAR LD_OSRecovery  AS DEC   NO-UNDO.
DEF VAR LD_AuthCheck   AS DEC   NO-UNDO.
DEF VAR LL_Settled     AS LOG   NO-UNDO.
DEF VAR LC_Words       AS CHAR  NO-UNDO.
DEF VAR LC_Labor       AS CHAR NO-UNDO.
DEF VAR LL_NoRI        AS LOG   NO-UNDO. /*False*/
DEF VAR ll_CanConfirm  AS LOG   NO-UNDO.
DEF VAR LL_Enable      AS LOG   NO-UNDO. 

DEF TEMP-TABLE T-Cover 
    FIELD Cover AS CHAR .

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LD_Salvage LD_SalvagePct iPIN Btn_OK ~
Btn-Print Btn_Cancel RS-Recom Bn-Salvage RECT-177 RECT-178 
&Scoped-Define DISPLAYED-OBJECTS Li_SI LD_LDeduct LD_Salvage LD_SalvagePct ~
LD_DeprPct LD_Deprec LD_LFees LD_LaborCost LD_LaborNet LD_PartsCost ~
LD_PartsNet LD_RDeduct LD_RFees LC_Loc iPIN LD_TotalLoss LD_TotalRepair ~
LC_LocDesc cName RS-Recom LC_Cur 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LD_Salvage LD_SalvagePct RS-Recom 
&Scoped-define List-2 Li_SI LD_LDeduct LD_DeprPct LD_Deprec LD_LFees ~
LD_LaborCost LD_LaborNet LD_PartsCost LD_PartsNet LD_RDeduct LD_RFees ~
LC_Loc LD_TotalLoss LD_TotalRepair LC_LocDesc 
&Scoped-define List-3 Li_SI LD_DeprPct LD_LaborCost LD_LaborNet ~
LD_PartsCost LD_PartsNet 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn-Confirm AUTO-END-KEY 
     LABEL "Confirm TL" 
     SIZE 15 BY 1.14 TOOLTIP "Confirm Total Loss"
     FONT 4.

DEFINE BUTTON Bn-Salvage 
     LABEL "Salvage" 
     SIZE 15 BY 1.14 TOOLTIP "Salvage"
     FONT 4.

DEFINE BUTTON Btn-Print 
     IMAGE-UP FILE "icons/print_u.bmp":U
     IMAGE-DOWN FILE "icons/print_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/print_h.bmp":U
     LABEL "Print" 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON Btn-Save 
     LABEL "Save" 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     IMAGE-UP FILE "icons/close_u.bmp":U
     IMAGE-DOWN FILE "icons/close_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/close_h.bmp":U
     LABEL "Cancel" 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_OK 
     LABEL "Compute" 
     SIZE 15 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE cName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 60.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE iPIN AS INTEGER FORMAT ">>>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_Cur AS CHARACTER FORMAT "X(256)":U INITIAL "All Amounts are in" 
      VIEW-AS TEXT 
     SIZE 29.8 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Loc AS CHARACTER FORMAT "X(5)":U 
     LABEL "Location" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_LocDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 60.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Deprec AS DECIMAL FORMAT ">>>,>>9.99":U INITIAL 0 
     LABEL "Depr. Amt" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_DeprPct AS DECIMAL FORMAT ">>9.99%":U INITIAL 0 
     LABEL "Depr. Pct" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_LaborCost AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Labor Cost" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_LaborNet AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Labor Net" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_LDeduct AS DECIMAL FORMAT ">>>,>>9.99":U INITIAL 0 
     LABEL "Deductible" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_LFees AS DECIMAL FORMAT ">>>,>>9.99":U INITIAL 0 
     LABEL "Fees" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_PartsCost AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Parts Cost" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_PartsNet AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Parts Net" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_RDeduct AS DECIMAL FORMAT ">>>,>>9.99":U INITIAL 0 
     LABEL "Deductible" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_RFees AS DECIMAL FORMAT ">>>,>>9.99":U INITIAL 0 
     LABEL "Fees" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_Salvage AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Salvage" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_SalvagePct AS DECIMAL FORMAT ">>9.99%":U INITIAL 0 
     LABEL "Salvage Pct" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_TotalLoss AS DECIMAL FORMAT "->>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Total" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_TotalRepair AS DECIMAL FORMAT "->>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Total" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE Li_SI AS INTEGER FORMAT ">>>,>>>,>>9":U INITIAL 0 
     LABEL "Sum Insured" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE RS-Recom AS INTEGER 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Total Loss", 1,
"Repair", 2
     SIZE 32 BY .91 TOOLTIP "Recommendation" NO-UNDO.

DEFINE RECTANGLE RECT-166
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 118.6 BY 1.71.

DEFINE RECTANGLE RECT-173
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 118.6 BY 2.81.

DEFINE RECTANGLE RECT-174
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 118.6 BY 3.1.

DEFINE RECTANGLE RECT-175
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 118.6 BY 1.48.

DEFINE RECTANGLE RECT-177
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 118.6 BY 1.91.

DEFINE RECTANGLE RECT-178
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 118.6 BY 2.1.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Frame
     Li_SI AT ROW 3 COL 15.8 COLON-ALIGNED
     LD_LDeduct AT ROW 4.05 COL 15.8 COLON-ALIGNED
     LD_Salvage AT ROW 3 COL 45.6 COLON-ALIGNED
     LD_SalvagePct AT ROW 4.05 COL 34
     LD_DeprPct AT ROW 3 COL 76.8 COLON-ALIGNED
     LD_Deprec AT ROW 4.05 COL 66.6
     LD_LFees AT ROW 3 COL 102 COLON-ALIGNED
     LD_LaborCost AT ROW 5.76 COL 15.8 COLON-ALIGNED
     LD_LaborNet AT ROW 6.81 COL 15.8 COLON-ALIGNED
     LD_PartsCost AT ROW 5.76 COL 45.6 COLON-ALIGNED
     LD_PartsNet AT ROW 6.81 COL 45.6 COLON-ALIGNED
     LD_RDeduct AT ROW 5.76 COL 76.8 COLON-ALIGNED
     LD_RFees AT ROW 6.81 COL 76.8 COLON-ALIGNED
     LC_Loc AT ROW 8.71 COL 15.8 COLON-ALIGNED
     iPIN AT ROW 10.48 COL 15.8 COLON-ALIGNED
     Btn_OK AT ROW 12.48 COL 51.6
     Btn-Save AT ROW 12.48 COL 68.2
     Bn-Confirm AT ROW 12.48 COL 84.8
     Btn-Print AT ROW 1.38 COL 107.4
     Btn_Cancel AT ROW 1.38 COL 113.4
     LD_TotalLoss AT ROW 4.05 COL 102 COLON-ALIGNED
     LD_TotalRepair AT ROW 5.76 COL 102 COLON-ALIGNED
     LC_LocDesc AT ROW 8.71 COL 31.2 COLON-ALIGNED NO-LABEL
     cName AT ROW 10.48 COL 31.2 COLON-ALIGNED NO-LABEL
     RS-Recom AT ROW 12.52 COL 4.6 NO-LABEL
     LC_Cur AT ROW 13.81 COL 1.8 NO-LABEL
     Bn-Salvage AT ROW 12.48 COL 101.4
     RECT-166 AT ROW 1.14 COL 1.6
     RECT-173 AT ROW 2.76 COL 1.6
     RECT-174 AT ROW 5.48 COL 1.6
     RECT-175 AT ROW 12.29 COL 1.6
     RECT-177 AT ROW 8.48 COL 1.6
     RECT-178 AT ROW 10.29 COL 1.6
     "TOTAL LOSS" VIEW-AS TEXT
          SIZE 19.6 BY 1 AT ROW 1.52 COL 52.4
          FGCOLOR 1 FONT 23
     " TotalLoss" VIEW-AS TEXT
          SIZE 11.6 BY .67 AT ROW 2.1 COL 2
          BGCOLOR 0 FGCOLOR 15 FONT 4
     " Repair" VIEW-AS TEXT
          SIZE 8.6 BY .67 AT ROW 4.91 COL 2
          BGCOLOR 0 FGCOLOR 15 FONT 4
     " Recommendation" VIEW-AS TEXT
          SIZE 18 BY .67 AT ROW 11.57 COL 1.8
          BGCOLOR 0 FGCOLOR 15 FONT 4
     " Location" VIEW-AS TEXT
          SIZE 10.4 BY .67 AT ROW 7.81 COL 2
          BGCOLOR 0 FGCOLOR 15 FONT 4
     " Person" VIEW-AS TEXT
          SIZE 8.4 BY .67 AT ROW 9.62 COL 2
          BGCOLOR 0 FGCOLOR 15 FONT 4
     SPACE(109.80) SKIP(4.22)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Total Loss"
         DEFAULT-BUTTON Btn_OK CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-ClmDetails T "SHARED" NO-UNDO ims ClmDetails
      ADDITIONAL-FIELDS:
          FIELD T-STATUS AS CHAR
          FIELD T-Save   AS LOG
      END-FIELDS.
      TABLE: T-QUOTATION T "SHARED" NO-UNDO ims QUOTATION
      ADDITIONAL-FIELDS:
          FIELD T-Seq AS INT
          FIELD T-Desc AS CHAR
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Frame
   Custom                                                               */
ASSIGN 
       FRAME Main-Frame:SCROLLABLE       = FALSE
       FRAME Main-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn-Confirm IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn-Save IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cName IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Cur IN FRAME Main-Frame
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Loc IN FRAME Main-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LC_LocDesc IN FRAME Main-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LD_Deprec IN FRAME Main-Frame
   NO-ENABLE ALIGN-L 2                                                  */
/* SETTINGS FOR FILL-IN LD_DeprPct IN FRAME Main-Frame
   NO-ENABLE 2 3                                                        */
/* SETTINGS FOR FILL-IN LD_LaborCost IN FRAME Main-Frame
   NO-ENABLE 2 3                                                        */
/* SETTINGS FOR FILL-IN LD_LaborNet IN FRAME Main-Frame
   NO-ENABLE 2 3                                                        */
/* SETTINGS FOR FILL-IN LD_LDeduct IN FRAME Main-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LD_LFees IN FRAME Main-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LD_PartsCost IN FRAME Main-Frame
   NO-ENABLE 2 3                                                        */
/* SETTINGS FOR FILL-IN LD_PartsNet IN FRAME Main-Frame
   NO-ENABLE 2 3                                                        */
/* SETTINGS FOR FILL-IN LD_RDeduct IN FRAME Main-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LD_RFees IN FRAME Main-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LD_Salvage IN FRAME Main-Frame
   1                                                                    */
/* SETTINGS FOR FILL-IN LD_SalvagePct IN FRAME Main-Frame
   ALIGN-L 1                                                            */
/* SETTINGS FOR FILL-IN LD_TotalLoss IN FRAME Main-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LD_TotalRepair IN FRAME Main-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN Li_SI IN FRAME Main-Frame
   NO-ENABLE 2 3                                                        */
/* SETTINGS FOR RECTANGLE RECT-166 IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-173 IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-174 IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-175 IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET RS-Recom IN FRAME Main-Frame
   1                                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame Main-Frame
ON END-ERROR OF FRAME Main-Frame /* Total Loss */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame Main-Frame
ON GO OF FRAME Main-Frame /* Total Loss */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame Main-Frame
ON WINDOW-CLOSE OF FRAME Main-Frame /* Total Loss */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn-Confirm
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn-Confirm Main-Frame
ON CHOOSE OF Bn-Confirm IN FRAME Main-Frame /* Confirm TL */
DO:
    ASSIGN Bn-Confirm:SENSITIVE = FALSE .

    IF INDEX(ClmDetails.WordIdx,"TL#") > 0 THEN DO:
        MESSAGE "The Total Loss is already confirmed for this Vehicle!" SKIP
                "You cannot confirm it twice."
            VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY .
    END.
    IF NOT LL_CanConfirm AND NOT Gl_Develop THEN DO:
        MESSAGE "Sorry, but you're not Authorized to run this Process." SKIP(1)
           VIEW-AS ALERT-BOX INFORMATION.
        RETURN "ERROR".
    END.

    MESSAGE "Are you sure you want to confirm Total Loss ? " 
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm Action" 
        UPDATE LL_WORK.
    IF NOT LL_WORK THEN RETURN NO-APPLY.
    RUN ConfirmTotalLoss.
    IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
    MESSAGE "A New Evaluation has been Created !" 
        VIEW-AS ALERT-BOX INFORMATION.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn-Salvage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn-Salvage Main-Frame
ON CHOOSE OF Bn-Salvage IN FRAME Main-Frame /* Salvage */
DO:
   DEF VAR LC_Action AS CHAR NO-UNDO.
   IF ClmDetails.STATUS_Code  = "" THEN RETURN "".

   ASSIGN Bn-Salvage:SENSITIVE = FALSE
          Lc_Action = (IF ClmDetails.STATUS_Code = "O" THEN "Edit" ELSE "View").
   IF Pc_Realaction = "view" THEN ASSIGN LC_action = "view".
   RUN Insur\Claims\MotorClaims\Salvage.w(Pi_ClmSerno,Pi_Vehno,LC_Action).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn-Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn-Print Main-Frame
ON CHOOSE OF Btn-Print IN FRAME Main-Frame /* Print */
DO:
  RUN ChoosePrinting.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn-Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn-Save Main-Frame
ON CHOOSE OF Btn-Save IN FRAME Main-Frame /* Save */
DO:
  RUN SaveRecord.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  ASSIGN Btn-Print:SENSITIVE  = TRUE
         Btn-Save:SENSITIVE   = FALSE 
         Bn-Confirm:SENSITIVE = TRUE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Frame
ON CHOOSE OF Btn_OK IN FRAME Main-Frame /* Compute */
DO:
  RUN ValidateData.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  RUN ComputeTotals.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  ASSIGN Btn-Save:SENSITIVE   = TRUE
         Bn-Confirm:SENSITIVE = FALSE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iPIN Main-Frame
ON HELP OF iPIN IN FRAME Main-Frame /* PIN */
DO:
  DEF VAR LC_RETURN AS CHAR NO-UNDO.
  RUN help\Persons.w(TRUE, "", INPUT-OUTPUT LC_RETURN).

  IF LC_RETURN <> "" THEN DO:
     IF NUM-ENTRIES(LC_RETURN) > 1 THEN
         ASSIGN SELF:SCREEN-VALUE  = ENTRY(1,LC_RETURN)
                cName:SCREEN-VALUE = ENTRY(2,LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.    
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iPIN Main-Frame
ON LEAVE OF iPIN IN FRAME Main-Frame /* PIN */
DO:
  ASSIGN {&Self-Name}.
  IF iPIN = 0 THEN RETURN "".
  FIND Persons WHERE Persons.Pin = iPin NO-LOCK NO-ERROR.
  IF AVAIL Persons THEN DO:
      ASSIGN cName:SCREEN-VALUE = {Incl\FullName.i}.
  END.
  ELSE DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iPIN Main-Frame
ON RETURN OF iPIN IN FRAME Main-Frame /* PIN */
DO:
  RETURN NO-APPLY .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_DeprPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_DeprPct Main-Frame
ON LEAVE OF LD_DeprPct IN FRAME Main-Frame /* Depr. Pct */
DO:
  IF LOOKUP(GC_Codir,"MDGSA,MDGBH,SNA") > 0 THEN DO:
      ASSIGN {&Self-Name}.
      ASSIGN lD_deprec = (Li_Si  * Ld_DeprPct) / 100
             Ld_Deprec:SCREEN-VALUE = STRING(Ld_Deprec).

      IF LD_DeprPct < LD_MinDep THEN DO:
          MESSAGE "Depreciation Pct you selected is lower than the minimum depreciation required!" SKIP
                  "It will be corrected automatically."
              VIEW-AS ALERT-BOX INFORMATION.
          ASSIGN LD_DeprPct = LD_MinDep
                  Ld_DeprPct:SCREEN-VALUE = STRING(Ld_DeprPCt)
                  Ld_Deprec = (Li_SI * Ld_DeprPct ) / 100
                  Ld_Deprec:SCREEN-VALUE = STRING(Ld_Deprec) .
      END.
      ASSIGN LD_Deprec  = (LI_SI * LD_DeprPct) / 100 .
      DISP LD_Deprec  LD_DeprPct WITH FRAME Main-Frame.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_DeprPct Main-Frame
ON RETURN OF LD_DeprPct IN FRAME Main-Frame /* Depr. Pct */
DO:
  RETURN NO-APPLY .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_LaborCost
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_LaborCost Main-Frame
ON LEAVE OF LD_LaborCost IN FRAME Main-Frame /* Labor Cost */
DO:
  IF ld_LaborCost = 0  THEN DO:
      ASSIGN {&self-name}
             Ld_LaborNet = Ld_LaborCost
             Ld_LaborNet:SCREEN-VALUE  = STRING(Ld_LAborNet).
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_LaborCost Main-Frame
ON RETURN OF LD_LaborCost IN FRAME Main-Frame /* Labor Cost */
DO:
  RETURN NO-APPLY .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_PartsCost
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_PartsCost Main-Frame
ON LEAVE OF LD_PartsCost IN FRAME Main-Frame /* Parts Cost */
DO:
  IF ld_PartsCost = 0 THEN DO:
      ASSIGN {&self-name}
             Ld_PartsNet = Ld_PartsCost
             Ld_PartsNet:SCREEN-VALUE = STRING(Ld_PArtsNet).
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_PartsCost Main-Frame
ON RETURN OF LD_PartsCost IN FRAME Main-Frame /* Parts Cost */
DO:
  RETURN NO-APPLY .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Salvage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Salvage Main-Frame
ON LEAVE OF LD_Salvage IN FRAME Main-Frame /* Salvage */
DO:
  ASSIGN {&Self-Name}.
  IF LD_Salvage = 0 OR LI_Si = 0 THEN RETURN "".

  IF LD_Salvage > Li_SI THEN DO:
      MESSAGE "Error in Salvage value!"  SKIP
              "It cannot be greater than the Sum Insured"
          VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
  END.
      ASSIGN LD_SalvagePct = ROUND (((LD_Salvage * 100) / LI_SI),2)
             LD_SalvagePct:SCREEN-VALUE = STRING(LD_SalvagePct).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Salvage Main-Frame
ON RETURN OF LD_Salvage IN FRAME Main-Frame /* Salvage */
DO:
  RETURN NO-APPLY .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_SalvagePct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_SalvagePct Main-Frame
ON LEAVE OF LD_SalvagePct IN FRAME Main-Frame /* Salvage Pct */
DO:
  ASSIGN {&Self-Name}.
  IF LI_SI = 0 OR LD_SalvagePct = 0 THEN RETURN "".
  IF LD_SalvagePct > 100 THEN DO:
      MESSAGE "Error in Salvage Percentage!" SKIP
              "It cannot be greater than 100%"
          VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
  END.
  IF LOOKUP(gc_codir,"sna") > 0 THEN RETURN "".
      ASSIGN LD_Salvage = ROUND(((LI_SI * LD_SalvagePct) / 100),0)
             LD_Salvage:SCREEN-VALUE = STRING(LD_Salvage).
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_SalvagePct Main-Frame
ON RETURN OF LD_SalvagePct IN FRAME Main-Frame /* Salvage Pct */
DO:
  RETURN NO-APPLY .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_TotalRepair
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_TotalRepair Main-Frame
ON LEAVE OF LD_TotalRepair IN FRAME Main-Frame /* Total */
DO:
    ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_SI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_SI Main-Frame
ON LEAVE OF Li_SI IN FRAME Main-Frame /* Sum Insured */
DO:
  ASSIGN {&Self-Name}.
  IF LD_DeprPCt <> 0 THEN DO:
      ASSIGN LD_Deprec  = (LI_SI * LD_DeprPct) / 100 
             LD_Deprec:SCREEN-VALUE = STRING(LD_Deprec).
  END.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_SI Main-Frame
ON RETURN OF Li_SI IN FRAME Main-Frame /* Sum Insured */
DO:
  RETURN NO-APPLY .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RS-Recom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RS-Recom Main-Frame
ON VALUE-CHANGED OF RS-Recom IN FRAME Main-Frame
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Frame 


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
  RUN SetFrame.
  IF RETURN-VALUE <> "" THEN RETURN "Error".
  WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ChoosePrinting Main-Frame 
PROCEDURE ChoosePrinting :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR PC_Label  AS CHAR NO-UNDO.
DEF VAR PC_Title  AS CHAR NO-UNDO.
DEF VAR PC_Format AS CHAR NO-UNDO.
DEF VAR PC_Assist AS CHAR NO-UNDO.
DEF VAR PC_Value  AS CHAR NO-UNDO.
DEF VAR PL_Cancel AS LOG  NO-UNDO.

DO WITH FRAME Main-Frame:
    ASSIGN PC_Label  = "23" /*font*/
           PC_Title  = "Printing..."
           PC_Format = "Report1,Report2|A,B"
           PC_Assist = "Select Printing Mode..."
           PC_Value  = "A".
    
    RUN util\Inpradio.w (PC_Label,PC_Title,PC_Format,PC_Assist,INPUT-OUTPUT PC_Value,INPUT-OUTPUT PL_Cancel).
    IF PL_CANCEL THEN RETURN "ERROR".
    
    CASE PC_Value:
        WHEN "A" THEN DO:
            RUN PrintTotalLoss.
            IF RETURN-VALUE <> "" THEN RETURN "Error".
        END.
        WHEN "B" THEN DO:
            RUN Print_Loss.
            IF RETURN-VALUE <> "" THEN RETURN "Error".
        END.
    END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeDepr Main-Frame 
PROCEDURE ComputeDepr :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR Li_Month AS INT NO-UNDO.
DEF VAR ld_inception AS DATE NO-UNDO.
DO WITH FRAME Main-Frame :
    IF Claims.DateOccured <> ? AND Polcom.Inception <> ? THEN DO:
       IF product.templatecode = "MFP" THEN DO:
          ld_inception = SMAMVI.Inception.
       END.
       ELSE DO:
           ld_inception = POLCOM.Inception.
       END.
       ASSIGN Li_Month   = ROUND((Claims.DateOccured - ld_inception) / 30 ,0)
              LD_DepComp = LD_DepMth * Li_Month.
    END.
               
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeOSAmt Main-Frame 
PROCEDURE ComputeOSAmt :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
ASSIGN LD_OSClaim    = CLAIMS.ClaimEval[1]    - CLAIMS.ClaimPaid[1]
       LD_PaidFees   = CLAIMS.XFeesPaid[1]    + CLAIMS.LFeesPaid[1]
       LD_OSFees     = CLAIMS.FeesEval[1]     - LD_PaidFees
       LD_OSRecovery = CLAIMS.RecoveryEval[1] - CLAIMS.RecoveryAmt[1]
       
       LL_Settled    = no.
IF LD_OSClaim    = 0 AND
   LD_OSFees     = 0 AND
   LD_OSRecovery = 0 THEN
   LL_Settled = yes.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeTotals Main-Frame 
PROCEDURE ComputeTotals :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LD_LTotal AS DEC NO-UNDO.
DEF VAR LD_RTotal AS DEC NO-UNDO.

DO WITH FRAME Main-Frame:
    IF LD_Salvage <> 0 AND LD_SalvagePct = 0 THEN /*In case SI is not set first*/
        ASSIGN LD_SalvagePct = ROUND (((LD_Salvage * 100) / LI_SI),2)
               LD_SalvagePct:SCREEN-VALUE = STRING(LD_SalvagePct).

    IF LD_SalvagePct <> 0 AND LD_Salvage = 0 THEN
        ASSIGN LD_Salvage = ROUND(((LI_SI * LD_SalvagePct) / 100),0)
               LD_Salvage:SCREEN-VALUE = STRING(LD_Salvage).
          
    ASSIGN LD_LTotal = LI_SI - LD_LDeduct - LD_Deprec /*Amt*/ - LD_Salvage + LD_LFees
           LD_RTotal = LD_PartsNet + LD_LaborNet + LD_RFees - LD_RDeduct.
     
   /* IF LD_LTotal <= 0 OR LD_RTotal <= 0 THEN DO:
        MESSAGE "Totals are Negative!" SKIP
                "You cannot compute Totals"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.   */

    ASSIGN LD_TotalLoss   = LD_LTotal
           LD_TotalRepair = LD_RTotal
           LD_TotalLoss:SCREEN-VALUE    = STRING(LD_TotalLoss) 
           LD_TotalRepair:SCREEN-VALUE  = STRING(LD_TotalRepair) .

    IF LD_TotalLoss < LD_TotalRepair THEN DO:
        MESSAGE "You are recommended to choose Total Loss"
            VIEW-AS ALERT-BOX INFORMATION.
        ASSIGN RS-Recom = 1
               RS-Recom:SCREEN-VALUE = "1" .
    END.

    IF LD_TotalLoss > LD_TotalRepair THEN DO:
        MESSAGE "You are recommended to choose Repair"
            VIEW-AS ALERT-BOX INFORMATION.
        ASSIGN RS-Recom = 2
               RS-Recom:SCREEN-VALUE = "2". 
    END.

    IF LD_TotalLoss = LD_TotalRepair THEN DO:
        MESSAGE "You can choose Total Loss or Repair"
            VIEW-AS ALERT-BOX INFORMATION.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ConfirmTotalLoss Main-Frame 
PROCEDURE ConfirmTotalLoss :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER BT-Quotation FOR  T-Quotation.

Confirm-Trans:
DO TRANSACTION
   ON ERROR  UNDO Confirm-Trans, RETURN "ERROR"
   ON ENDKEY UNDO Confirm-Trans, RETURN "ERROR"
   ON QUIT   UNDO Confirm-Trans, RETURN "ERROR"
   ON STOP   UNDO Confirm-Trans, RETURN "ERROR"
    WITH FRAME Main-Frame :

    RUN SaveRecord .
    IF RETURN-VALUE <> "" THEN UNDO Confirm-Trans,RETURN "Error".

    FIND ClmDetails WHERE ClmDetails.ClaimSerNo   = PI_ClmSerNo
                      AND ClmDetails.ClaimantType = "V"
                      AND ClmDetails.ClaimantNo   = PI_VehNo EXCLUSIVE-LOCK NO-ERROR. 
    IF NOT AVAIL ClmDetails THEN DO:
        MESSAGE "Claimant Details is locked by another user!" SKIP
                "Please try sometime later"
            VIEW-AS ALERT-BOX ERROR .
        UNDO Confirm-Trans, RETURN "Error".
    END.
    FIND T-ClmDetails WHERE T-ClmDetails.ClaimSerNo   = ClmDetails.ClaimSerNo
                        AND T-ClmDetails.ClaimantType = ClmDetails.ClaimantType
                        AND T-ClmDetails.ClaimantNo   = ClmDetails.ClaimantNo NO-ERROR.
    IF NOT AVAIL T-ClmDetails THEN RETURN "Error".
    ASSIGN T-ClmDetails.STATUS_Code   = "O"
           T-ClmDetails.User_No       = GI_UserNo
           T-ClmDetails.Last_Modified = TODAY
           T-ClmDetails.Last_Time     = TIME 
           ClmDetails.STATUS_Code     = "O" /*Owned by company*/
           ClmDetails.User_No         = GI_UserNo
           ClmDetails.Last_Modified   = TODAY
           ClmDetails.Last_Time       = TIME .
    
    FIND ClmDetails WHERE ClmDetails.ClaimSerno   = PI_ClmSerNo                
                      AND ClmDetails.ClaimantType = "V"                        
                      AND ClmDetails.ClaimantNo   = PI_VehNo NO-LOCK NO-ERROR. 

    FIND T-ClmDetails WHERE T-ClmDetails.ClaimSerno   = PI_ClmSerNo                
                        AND T-ClmDetails.ClaimantType = "V"                        
                        AND T-ClmDetails.ClaimantNo   = PI_VehNo NO-LOCK NO-ERROR. 
   
    FOR EACH BT-Quotation  WHERE BT-Quotation.ClaimSerNo = PI_ClmSerNo 
                             AND BT-Quotation.VehNo      = PI_VehNo:
        FIND Quotation     WHERE Quotation.ClaimSerNo    = BT-Quotation.ClaimSerNo
                             AND Quotation.Pin           = BT-Quotation.Pin
                             AND Quotation.VehNo         = BT-Quotation.VehNo EXCLUSIVE-LOCK NO-ERROR.
        IF NOT AVAIL Quotation THEN DO:
            MESSAGE "Quotation Record is locked by another user !" SKIP(1)
                     "Please try sometime later ."
                VIEW-AS ALERT-BOX ERROR.
            UNDO Confirm-Trans, RETURN "ERROR".
        END.
        CASE BT-Quotation.STATUS_Code:
        WHEN "A" OR WHEN "L" THEN DO:
            ASSIGN BT-Quotation.QStatus = "L"
                   Quotation.QStatus    = "L". 
        END.
        OTHERWISE DO:
            ASSIGN BT-Quotation.Status_Code = "R"
                   Quotation.Status_Code    = "R" .
        END.
        END CASE.
        FIND Quotation WHERE Quotation.ClaimSerNo = BT-Quotation.ClaimSerNo
                         AND Quotation.Pin        = BT-Quotation.Pin
                         AND Quotation.VehNo      = BT-Quotation.VehNo NO-LOCK NO-ERROR. /*For No-lock*/
    END.
                 
    RUN CreateEvaluation. /*Marie*/
    IF RETURN-VALUE <> "" THEN UNDO Confirm-Trans, RETURN "ERROR".

    RUN UpdateClaims. /*Medindex*/
    IF RETURN-VALUE <> "" THEN UNDO Confirm-Trans, RETURN "ERROR".
END.
ASSIGN Bn-Confirm:SENSITIVE = FALSE
       Bn-Salvage:SENSITIVE = TRUE .
  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocDet Main-Frame 
PROCEDURE CreateDocDet :
DEF VAR LD_LaborDis AS DEC NO-UNDO.
DEF VAR LD_PartsDis AS DEC NO-UNDO.

ASSIGN LD_LaborDis = ClmDetails.LaborCost - ClmDetails.LaborDiscount
       LD_PartsDis = ClmDetails.PartsCost - ClmDetails.PartsDiscount.

CREATE DOCDET.
ASSIGN DOCDET.DocType     = LC_DocType  
       DOCDET.Pol_SerNo   = PI_ClmSerNo 
       DOCDET.Sub_SerNo   = PI_VehNo    
       DOCDET.Det_Section = "A000"
       DOCDET.Det_Seq     = 1
       DOCDET.Det_Type    = ""
       DOCDET.Det_Fld1    = ClmDetails.Brand + "|" + ClmDetails.PlateNo + "|" + STRING(Claims.DateOccured,"99/99/9999") + "|" + STRING(ClmDetails.TotalLoss)
       DOCDET.Det_Fld2    = STRING(ClmDetails.MarketValue) + "|" + STRING(ClmDetails.DeprAmt)  + "|" + STRING(ClmDetails.Deductible) + "|" + STRING(ClmDetails.Fees)
       DOCDET.Det_Fld3    = STRING(ClmDetails.PartsCost) + "|" + STRING(LD_PartsDis) + "|" + STRING(ClmDetails.LaborCost) + "|" +  STRING(LD_LaborDis)
       DOCDET.Det_Fld4    = STRING(ClmDetails.SalvageValue) + "|" + STRING(ClmDetails.SalvagePct)
       DOCDET.Det_Fld5    = STRING(ClmDetails.TotalLossValue) + "|" + STRING(ClmDetails.TotalRepairValue)
       DOCDET.Det_Fld6    = Claims.Sub_Journal + "/" + STRING(Claims.ClaimYear,"9999") + "/" + STRING(ClaimNo)  
       DOCDET.Det_Fld7    = Polcom.Product + "/" + STRING(Polcom.Policy_No) .   

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateEvaluation Main-Frame 
PROCEDURE CreateEvaluation :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
    
    DEF VAR Lc_TotalLossCvr   AS CHAR NO-UNDO.
    DEF VAR LC_ItemList       AS CHAR NO-UNDO.
    DEF VAR Ld_Evaluation     AS DEC  NO-UNDO.
    DEF VAR Li_ClaimSeq       AS INT  NO-UNDO.
    DEF VAR lc_XFees           AS CHAR NO-UNDO.
    DEF VAR LD_RecoveryEval   AS DEC  NO-UNDO.
    DEF VAR ld_recoveryPaid   AS DEC  NO-UNDO.
    DEF VAR li_LastEval       AS INT  NO-UNDO.
    DEF VAR ld_Deductible     AS DEC  NO-UNDO.
    DEF VAR LC_Deductible     AS CHAR NO-UNDO.
    DEF VAR li_RecovByPin     AS DEC  NO-UNDO.
    DEF VAR ld_TlEval         AS DEC  NO-UNDO.                          
    DEF VAR LD_TlRecov        AS DEC  NO-UNDO.
    DEF VAR Ld_ODeduct        AS DEC  NO-UNDO.
    DEF BUFFER B-ClaimItem    FOR ClaimItem.
    DEF BUFFER B-ClaimDet     FOR ClaimDet .
    DEF BUFFER B-RecoveryDet  FOR RecoveryDet.
    DEF BUFFER B-ClaimItemTrn FOR ClaimItemTrn. 

    RUN InitialVariables.
    IF RETURN-VALUE <> "" THEN RETURN "Error".
    RUN GetTotalLossCvr .
    IF RETURN-VALUE <> "" THEN RETURN "Error" .
    ASSIGN Lc_TotalLossCvr = LC_VehCvr.
    FIND Claims WHERE Claims.ClaimSerno = Pi_ClmSerno SHARE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAIL Claims THEN RETURN "Error".
    FIND MotorClaim WHERE MotorClaim.ClaimSerno = Pi_ClmSerno  NO-LOCK NO-ERROR.
    IF NOT AVAIL MotorClaim THEN RETURN "Error".
    FIND FIRST B-CLAIMDET WHERE B-CLAIMDET.ClaimSerNo = PI_ClmSerNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE B-CLAIMDET THEN
      RETURN "Error" . /*Case not possible because an evaluation should exist on the vehicule in order to access the total loss form */
    ELSE 
       ASSIGN LI_ClaimSeq = B-CLAIMDET.ClaimSeq + 1.

    FIND FIRST B-CLAIMDET WHERE B-CLAIMDET.ClaimSerNo = PI_ClmSerNo 
                            AND B-Claimdet.RecType    = "1" NO-LOCK NO-ERROR. /*Last eval*/
    IF NOT AVAIL B-Claimdet  THEN RETURN "error".
    ASSIGN LI_LastEval = B-Claimdet.ClaimSeq.
                            
    IF Pi_VehNo = 1 THEN DO:
        FOR EACH RecoveryDet WHERE RecoveryDet.ClaimSerno = Pi_ClmSerno 
                               AND RecoveryDet.CoverClass = LC_TotalLossCvr
                               AND RecoveryDet.Pin        = Polcom.Pin NO-LOCK :
            ASSIGN ld_recoveryPaid = ld_recoveryPaid + RecoveryDet.RecovPaid.
        END.
    END. /*new code*/
    IF CAN-FIND (RecoveryDet WHERE RecoveryDet.ClaimSerno = Pi_ClmSerno 
                               AND RecoveryDet.CoverClass = LC_TotalLossCvr
                               AND RecoveryDet.Pin        = Polcom.Pin 
                               AND RecoveryDet.ClaimSeq   = Li_LastEval NO-LOCK ) THEN DO :
        MESSAGE "Attention ! Recovery  from Policy Holder will be Set to " Ld_RecoveryPaid  SKIP(1)
                "Are you sure you want to proceed?"
        VIEW-AS ALERT-BOX BUTTONS YES-NO TITLE "Please Confirm"
        UPDATE ll_work.
        IF NOT ll_Work THEN RETURN "Error".
    END. /*new code*/
    LC_Work       = (IF Ld_RecoveryPaid <> 0 THEN "Recovery Paid = " + TRIM(STRING(Ld_RecoveryPaid,"->>>,>>>,>>9.99")) + CHR(13)  ELSE "" )+
                    (IF Ld_Salvage <> 0 THEN "Salvage Eval = " + TRIM(STRING(Ld_Salvage,"->>>,>>>,>>9.99")) + CHR(13) ELSE "") +
                    (IF Ld_LDeduct <> 0 THEN "Deductible = " + TRIM(STRING(Ld_LDeduct,"->>>,>>>,>>9.99")) ELSE "") + CHR(13) +  CHR(13) +
                     "Total Recovery Eval. = " + trim(STRING((Ld_RecoveryPaid + Ld_Salvage  + Ld_LDeduct), ">>>,>>>,>>>,>>9.99")).
    IF (Ld_RecoveryPaid + Ld_Salvage  + Ld_LDeduct) <> 0 THEN
        MESSAGE LC_Work
            VIEW-AS ALERT-BOX 
            TITLE "Attention : " + GC_Userid.
    ASSIGN Ld_RecoveryPaid = 0 
           LC_ItemList   = {&Item-Lab} + "," + {&Item-SP}  + "," + {&Item-LABSP}  + "," + {&Item-Eval} + "," + {&Item-Ded} + "," + {&Item-SpDed} 
           Lc_XFees       = {&Item-Leg} + "," + {&Item-XP}
           LC_Deductible = {&Item-Ded} + "," + {&Item-SpDed}.
    /* List of Items that should be removed from evaluation in case of total loss*/
    New-Eval:
    DO TRANSACTION
       ON ERROR  UNDO New-Eval, RETURN "ERROR"
       ON ENDKEY UNDO New-Eval, RETURN "ERROR"
       ON QUIT   UNDO New-Eval, RETURN "ERROR"
       ON STOP   UNDO New-Eval, RETURN "ERROR" :
        FOR EACH B-ClaimItem WHERE B-ClaimItem.ClaimSerno   = Pi_ClmSerno 
                               AND B-ClaimItem.ClaimantType = "V"
                               AND B-ClaimItem.ClaimantNo   = Pi_Vehno 
                               AND B-ClaimItem.CoverClass   = Lc_TotalLossCvr  NO-LOCK : 
            FIND ClaimItem WHERE RECID(ClaimItem) = RECID(B-ClaimItem) EXCLUSIVE-LOCK NO-ERROR.
            IF NOT AVAIL ClaimItem THEN DO :
                MESSAGE "ClaimItem Record is Locked by Another User !" SKIP(1)
                        "PLease try sometime later ."
                    VIEW-AS ALERT-BOX ERROR TITLE "Operation aborted!".
                UNDO New-Eval,RETURN "Error".
            END.  
            /*i will copy the fees as they are , so the fees on claimdet wont be changed */
            IF LOOKUP(ClaimItem.ITEM,LC_Deductible) > 0  THEN DO:
                ASSIGN Ld_Deductible = Ld_Deductible  + ClaimItem.ClaimEval. 
                
            END.
            IF  LOOKUP(ClaimItem.ITEM,LC_XFees + "," + LC_Fees) > 0 THEN DO :
                FIND ClaimItemTrn WHERE ClaimItemTrn.ClaimSerno    = ClaimItem.ClaimSerno 
                                    AND claimItemTrn.CoverClass    = ClaimItem.CoverClass
                                    AND ClaimItemTrn.ITEM          = ClaimItem.ITEM
                                    AND ClaimItemTrn.ClaimantType  = ClaimItem.ClaimantType
                                    AND ClaimItemTrn.ClaimantNo    = ClaimItem.ClaimantNo 
                                    AND ClaimItemTrn.Pin           = ClaimItem.Pin 
                                    AND ClaimItemTrn.ClaimSeq      = Li_LastEval NO-LOCK NO-ERROR.
                IF NOT AVAIL ClaimItemTrn THEN RETURN "Error".
                CREATE B-ClaimItemTrn.
                BUFFER-COPY ClaimItemTrn TO B-ClaimItemTrn
                     ASSIGN B-ClaimItemTrn.ClaimSeq = Li_ClaimSeq
                            B-ClaimItemTrn.ClaimPaid = ClaimItem.ClaimPaid.
                IF lookup(ClaimItem.Item,Lc_Fees) > 0 THEN do:
                    ASSIGN Ld_Evaluation  =  Ld_Evaluation +  ClaimItem.ClaimEval. /*do not change the fees evaluation */
                END.
                NEXT .
            END.
            IF ClaimItem.ClaimPaid <> 0  THEN DO:
                ASSIGN ClaimItem.ClaimEval = ClaimItem.ClaimPaid
                       ClaimItem.STATUS_Code = 1  /*all paid*/.

                CREATE ClaimItemTrn.
                ASSIGN ClaimItemTrn.ClaimSerno    = ClaimItem.ClaimSerno 
                       ClaimItemTrn.CoverClass    = ClaimItem.CoverClass
                       ClaimItemTrn.ITEM          = ClaimItem.ITEM
                       ClaimItemTrn.ClaimantType  = ClaimItem.ClaimantType
                       ClaimItemTrn.ClaimantNo    = ClaimItem.ClaimantNo
                       ClaimItemTrn.ClaimEval     = ClaimItem.ClaimEval 
                       ClaimItemTrn.ClaimPaid     = ClaimItem.ClaimPaid
                       ClaimItemTrn.ClaimSeq      = Li_ClaimSeq
                       ClaimItemTrn.Pin           = ClaimItem.Pin
                       ClaimItemTrn.ClaimSeq      = LI_ClaimSeq 
                       ClaimItemTrn.Status_Code   = 1  /* dont know */
                       ClaimItemTrn.QPin          = ClaimItem.Qpin
                       Ld_Evaluation              =  Ld_Evaluation +  ClaimItem.ClaimPaid.
            END.
            ELSE DO :
                DELETE ClaimItem.    
            END.
        END.
        ASSIGN Ld_TlEval  =   Ld_Evaluation . /*for one cover - total loss cover */
        /*IF MotorClaim.DedRecovery <> "" THEN ASSIGN Ld_Evaluation = Ld_Evaluation - Ld_Deductible .
        ELSE DO:
            MESSAGE "Error in Deductible Amounts ".
            UNDO NEW-Eval, RETURN "Error".
        END.*/
        FOR EACH RecoveryDet WHERE RecoveryDet.ClaimSerno     = PI_ClmSerNo
                               AND RecoveryDet.CoverClass     = Lc_TotalLossCvr NO-LOCK  BREAK BY RecoveryDet.Pin  :
            FIND B-RecoveryDet WHERE B-RecoveryDet.ClaimSerno = RecoveryDet.ClaimSerno 
                                 AND B-RecoveryDet.CoverClass = RecoveryDet.CoverClass
                                 AND B-RecoveryDet.Pin        = RecoveryDet.Pin 
                                 AND B-RecoveryDet.ClaimSeq   = Li_ClaimSeq NO-ERROR.
            IF NOT AVAIL B-RecoveryDet AND FIRST-OF(RecoveryDet.Pin) THEN DO:
                CREATE B-RecoveryDet.
                BUFFER-COPY RecoveryDet TO B-RecoveryDet ASSIGN B-RecoveryDet.ClaimSeq = Li_ClaimSeq
                                                                B-RecoveryDet.RecovAmt = 0  
                                                                B-RecoveryDet.STATUS_code = "P" .
            END.
            ASSIGN B-RecoveryDet.RecovAmt = B-RecoveryDet.RecovAmt + RecoveryDet.RecovPaid. 
            
            ASSIGN ld_recoveryPaid = Ld_RecoveryPaid + RecoveryDet.RecovPaid.
            IF RecoveryDet.ClaimSeq = Li_LastEval  THEN
                ASSIGN Ld_RecoveryEval = Ld_RecoveryEval + RecoveryDet.RecovAmt.
        END.
/*        ASSIGN Ld_RecoveryEval = Ld_RecoveryEval - Ld_RecoveryPaid.*/
        ASSIGN Ld_RecoveryEval = Ld_RecoveryPaid
               Ld_TlRecov      = Ld_RecoveryEval .

        FOR EACH RecoveryDet WHERE RecoveryDet.ClaimSerno = Pi_ClmSerno 
                               AND RecoveryDet.CoverClass <> LC_TotalLossCvr  
                               AND RecoveryDet.ClaimSeq   = Li_LastEval NO-LOCK :
            CREATE B-RecoveryDet.
            BUFFER-COPY RecoveryDet TO B-recoveryDet ASSIGN B-RecoveryDet.ClaimSeq = Li_ClaimSeq.
            ASSIGN Ld_RecoveryEval = Ld_RecoveryEval  + RecoveryDet.RecovAmt.
            

        END.
                                                 

        FOR EACH ClaimItemTrn WHERE ClaimItemTrn.ClaimSerno   = Pi_ClmSerno 
                                AND ClaimItemTrn.CoverClass   <> Lc_TotalLossCvr
                                AND ClaimItemTrn.ClaimSeq     = Li_LastEval   NO-LOCK : 
            IF LOOKUP(ClaimItemTrn.ITEM,LC_Deductible) > 0  THEN DO :
                ASSIGN Ld_ODeduct = Ld_ODeduct + ClaimItemTrn.ClaimEval.
                FIND ClaimItem WHERE ClaimItem.ClaimSerno   = Pi_clmSerno 
                                 AND ClaimItem.CoverClass   = ClaimItemTrn.CoverClass
                                 AND ClaimItem.ITEM         = ClaimItemTrn.ITEM
                                 AND ClaimItem.ClaimantType = ClaimItemTrn.ClaimantType
                                 AND ClaimItem.ClaimantNo   = ClaimItemTrn.ClaimantNo
                                 AND ClaimItem.Pin          = ClaimItemTrn.Pin EXCLUSIVE-LOCK  NO-ERROR.
                IF NOT AVAIL ClaimItem  THEN DO:
                    MESSAGE "An Error has occured !"
                        VIEW-AS ALERT-BOX ERROR.
                    undo,RETURN  "error".
                END.
                DELETE ClaimItem.
                NEXT.
            END.
            CREATE B-ClaimItemTrn. 
            BUFFER-COPY ClaimItemTrn TO B-ClaimItemTrn ASSIGN B-ClaimItemTrn.ClaimSeq = Li_ClaimSeq.
            IF lookup(ClaimItemtrn.Item,Lc_XFees) = 0 THEN ASSIGN Ld_Evaluation =  Ld_Evaluation + ClaimItemTrn.ClaimEval.
        END.                           
        FIND ClaimItem WHERE ClaimItem.ClaimSerno    = Pi_ClmSerno
                         AND ClaimItem.CoverClass    = ClaimItem.CoverClass
                         AND ClaimItem.ITEM          = "TL" /*Total Loss*/
                         AND ClaimItem.ClaimantType  = "V"
                         AND ClaimItem.ClaimantNo    = Pi_Vehno 
                         AND ClaimItem.Pin           = iPin NO-LOCK NO-ERROR.
        IF AVAIL ClaimItem  THEN DO :
            MESSAGE "An Error has occured while creating the Evaluation" SKIP(1)
                    "Operation will be aborted!"
                VIEW-AS ALERT-BOX INFO BUTTONS OK.
            UNDO New-Eval, RETURN "Error".
        END.
        CREATE ClaimItem.
        ASSIGN ClaimItem.ClaimSerno    = Pi_ClmSerno                 
               ClaimItem.CoverClass    = LC_TotalLossCvr
               ClaimItem.ITEM          = "TL" /*Total Loss*/         
               ClaimItem.ClaimantType  = "V"                         
               ClaimItem.ClaimantNo    = Pi_Vehno                    
               ClaimItem.Pin           = iPin 
               ClaimItem.ClaimEval     = Li_SI - LD_Deprec
               ClaimItem.ClaimPaid     = 0 
               ClaimItem.STATUS_Code   = 0.
        CREATE ClaimItemTrn.
        ASSIGN ClaimItemTrn.ClaimSerno   = Pi_ClmSerno 
               ClaimItemTrn.CoverClass   = LC_TotalLossCvr
               ClaimItemTrn.ITEM         = "TL"
               ClaimItemTrn.ClaimantType = "V"
               ClaimItemTrn.ClaimantNo   = Pi_VehNo
               ClaimItemTrn.Pin          = iPin 
               ClaimItemTrn.ClaimSeq     = Li_ClaimSeq 
               ClaimItemTrn.ClaimEval    = Li_SI - LD_Deprec
               Ld_TlEval                 = Ld_TlEval + ClaimItemTrn.ClaimEval.
        

        ASSIGN Ld_Evaluation = Ld_Evaluation + ClaimItemTrn.ClaimEval. /*
        FIND FIRST RecoveryDet WHERE RecoveryDet.ClaimSerno = Pi_clmSerno 
                                 AND RecoveryDet.CoverClass = LC_TotalLossCvr 
                                 AND RecoveryDet.Pin        = Gi_CoPin 
                                 AND INDEX(RecoveryDet.ITEM,string(Pi_VehNo) + "|") > 0   NO-LOCK NO-ERROR.
        IF AVAIL RecoveryDet THEN DO:
            MESSAGE "Recovery Error !"
                VIEW-AS ALERT-BOX INFO BUTTONS OK.
            UNDO New-Eval, RETURN "Error".
        END.
        */
        FIND RecoveryDet WHERE RecoveryDet.ClaimSerno = Pi_clmSerno 
                           AND RecoveryDet.CoverClass = LC_TotalLossCvr 
                           AND RecoveryDet.Pin        = Gi_CoPin 
                           AND RecoveryDet.ClaimSeq   = Li_LastEval NO-ERROR.
        IF NOT AVAIL RecoveryDet  THEN DO:
            CREATE RecoveryDet.
            ASSIGN RecoveryDet.ClaimSerno    = Pi_ClmSerno 
                   RecoveryDet.CoverClass    = LC_TotalLossCvr
                   RecoveryDet.Pin           = Gi_CoPin 
                   RecoveryDet.ClaimSeq      = Li_ClaimSeq.
            
        END.
        ASSIGN RecoveryDet.RecovAmt      = RecoveryDet.RecovAmt + Ld_Salvage
               RecoveryDet.RecoveryNotes = "Total Loss"
               RecoveryDet.RecovPaid     = 0 
               RecoveryDet.Status_Code   = "U"
               RecoveryDet.ITEM          = RecoveryDet.ITEM  + "," + STRING(Pi_VehNo)+ "|" + STRING(Ld_Salvage)  . /*used for Vehicule no */
        CREATE ClaimDet.
        BUFFER-COPY B-ClaimDet TO Claimdet ASSIGN ClaimDet.ClaimSeq = Li_ClaimSeq .

        ASSIGN CLAIMDET.RecDate      = TODAY
               CLAIMDET.FC_Amount    = Ld_Evaluation /*+ Ld_ODeduct*/
               CLAIMDET.LC_Amount    = ROUND(CLAIMDET.FC_Amount * LD_ToLCRate, LI_LCDec)
               CLAIMDET.CC_Amount    = ROUND(CLAIMDET.FC_Amount * LD_ToCCRate, LI_CCDec)
               /*CLAIMDET.FeesEval     = Claimdet.FeesEval - ld_Fees*/
               CLAIMDET.RecoveryEval = LD_RecoveryEval + Ld_Salvage /*+ abs(Ld_Deductible) /*ADJ BY ELIE 01102005*/*/
               CLAIMDET.DetailDesc   = (IF LD_SALVAGE <> 0 THEN "Salvage = " + STRING(Ld_Salvage) + CHR(13) ELSE "") +
                                       (IF Ld_Deductible <> 0 THEN "Deductible = " + STRING(abs(Ld_Deductible)) + CHR(13) ELSE "") 
               CLAIMDET.User_No      = GI_UserNo
               Ld_TlRecov            = Ld_TlRecov + Ld_Salvage.     

        FIND ClaimRi WHERE ClaimRi.ClaimSerno = Pi_ClmSerno 
                       AND ClaimRi.RecType    = "1"  
                       AND ClaimRi.CoverClass = LC_TotalLossCvr EXCLUSIVE-LOCK NO-ERROR.
        IF NOT AVAIL ClaimRi THEN DO:
            MESSAGE "ClaimRi Record is Locked by Another User!" SKIP(1)
                    "Please Try Sometime Later"
                VIEW-AS ALERT-BOX ERROR.
            UNDO New-Eval,RETURN "Error".
        END.
        ASSIGN CLAIMRI.ClaimEval    = Ld_TlEval
               ClaimRi.RecovEval    = Ld_TlRecov.

        FIND CURRENT ClaimRi NO-LOCK NO-ERROR.
        ASSIGN Claimdet.CoverList    = ""
               Claimdet.CoverRecEval = ""
               Claimdet.CoverAmt     = "".

        FOR EACH CLAIMRI WHERE CLAIMRI.CLAIMSERNO = Pi_CLMSERNO 
                           AND CLAIMRI.RECTYPE    = "1" NO-LOCK :
            
            ASSIGN Claimdet.CoverList    = Claimdet.CoverList    + "," + ClaimRi.CoverClass
                   Claimdet.CoverAmt     = Claimdet.CoverAmt     + "," + trim(STRING(ClaimRi.ClaimEval,">>>>>>>>9.99"))
                   Claimdet.CoverRecEval = Claimdet.CoverRecEval + "," + trim(STRING(ClaimRi.RecovEval,">>>>>>>>9.99")) .
        END.
        ASSIGN Claimdet.CoverList    = SUBSTR(Claimdet.CoverList,2)   
               Claimdet.CoverRecEval = SUBSTR(Claimdet.CoverRecEval,2)
               Claimdet.CoverAmt     = SUBSTR(Claimdet.CoverAmt,2) .    

        RUN LockClaimRecord.
        IF RETURN-VALUE <> "" THEN UNDO New-Eval,RETURN "Error".
        ASSIGN CLAIMS.ClaimEval[1]    = CLAIMDET.FC_Amount
               CLAIMS.ClaimEval[2]    = CLAIMDET.LC_Amount
               CLAIMS.ClaimEval[3]    = CLAIMDET.CC_Amount
               CLAIMS.RecoveryEval[1] = CLAIMDET.RecoveryEval
               CLAIMS.RecoveryEval[2] = ROUND(CLAIMDET.RecoveryEval * LD_ToLCRate,LI_LCDec)
               CLAIMS.RecoveryEval[3] = ROUND(CLAIMDET.RecoveryEval * LD_ToCCRate,LI_CCDec).

        RUN ComputeOSAmt.
        ASSIGN CLAIMS.ClaimStatus = (IF LL_Settled THEN "2" ELSE "1"). 
        RUN insur\claims\UClmWord.p (BUFFER CLAIMS, OUTPUT LC_Words).
        ASSIGN CLAIMS.WordIdx = LC_Words.
        FIND Prodtmpl WHERE Prodtmpl.Product = Polcom.Product 
                       AND Prodtmpl.Str_No  = Polcom.Str_no 
                       AND Prodtmpl.Cover   = LC_TotalLossCvr NO-LOCK NO-ERROR.
        IF NOT AVAIL Prodtmpl  THEN UNDO New-Eval,RETURN "Error".
        FIND CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClmSerNo
                       AND CLAIMRI.RecType    = "2"
                       AND ClaimRi.CoverClass = Prodtmpl.Class_Code EXCLUSIVE-LOCK NO-ERROR.
        IF NOT AVAIL ClaimRi  THEN DO :
            MESSAGE "ClaimRi Record is Locked by Another User!" SKIP(1)
                   "Please Try Sometime Later"
               VIEW-AS ALERT-BOX ERROR.
           UNDO New-Eval,RETURN "Error".
        END.
        ASSIGN CLAIMRI.ClaimEval = CLAIMRI.ClaimEval - Ld_Evaluation.
        RUN UpdateRIData.
        RUN UnLockClaimRecord.
        FOR EACH RecoveryDet WHERE RecoveryDet.ClaimSerno = Pi_ClmSerno 
                               AND RecoveryDet.ClaimSEq   = Li_claimSeq :
            IF RecoveryDet.RecovAmt = 0 THEN DELETE RecoveryDet.
        END.

        /*UNDO New-Eval,RETURN "Error".*/
    END. /*trams*/

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Frame  _DEFAULT-DISABLE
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
  HIDE FRAME Main-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Frame  _DEFAULT-ENABLE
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
  DISPLAY Li_SI LD_LDeduct LD_Salvage LD_SalvagePct LD_DeprPct LD_Deprec 
          LD_LFees LD_LaborCost LD_LaborNet LD_PartsCost LD_PartsNet LD_RDeduct 
          LD_RFees LC_Loc iPIN LD_TotalLoss LD_TotalRepair LC_LocDesc cName 
          RS-Recom LC_Cur 
      WITH FRAME Main-Frame.
  ENABLE LD_Salvage LD_SalvagePct iPIN Btn_OK Btn-Print Btn_Cancel RS-Recom 
         Bn-Salvage RECT-177 RECT-178 
      WITH FRAME Main-Frame.
  VIEW FRAME Main-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Main-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetTotalLossCvr Main-Frame 
PROCEDURE GetTotalLossCvr :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :

    DEF VAR LC_TLSec   AS CHAR  NO-UNDO.
    DEF VAR LC_CvrList AS CHAR  NO-UNDO.
    DEF VAR Li_count   AS INT   NO-UNDO.
    
    ASSIGN LC_TlSec  = {&Sec-OD} + "," + {&Sec-Fir} + "," + {&Sec-HLD} + "," + {&Sec-TFT} + "," +  {&Sec-MVH} + "," + {&Sec-TPL}
           LC_VehCvr = ""  . 

    FOR EACH Codes WHERE Codes.Tbl_Name = "_MotorClaims" NO-LOCK :
        IF LOOKUP(Codes.CODE,LC_TlSec) = 0  THEN NEXT.
        ASSIGN  LC_CvrList = LC_CvrList + "," + Codes.Repl_With.
    END.
    IF LC_CvrList <> "" THEN LC_CvrList = SUBSTR(LC_CvrList,2).

    FOR EACH ClaimItem WHERE ClaimItem.ClaimSerno   = Pi_ClmSerno 
                         AND ClaimItem.ClaimantType = "V"
                         AND ClaimItem.ClaimantNo   = Pi_Vehno  NO-LOCK :
        FIND T-Cover WHERE T-Cover.Cover = ClaimItem.Cover NO-LOCK NO-ERROR.
        IF NOT AVAIL T-Cover  THEN DO:
            CREATE T-Cover.
            ASSIGN T-Cover.Cover = ClaimItem.Cover.
        END.
    END.
    FOR EACH T-Cover NO-LOCK :
        IF LOOKUP(T-Cover.Cover,LC_CvrList) = 0  THEN NEXT.
        ASSIGN LC_VehCvr = LC_VehCvr + "," + T-Cover.Cover.
    END.
    IF LC_VehCvr <> "" THEN LC_VehCvr = SUBSTR(LC_VehCvr,2).
    IF LC_VehCvr = "" THEN DO:
        MESSAGE "Total Loss cannot be executed !"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    IF NUM-ENTRIES(LC_VehCvr) <> 1 THEN DO:
        MESSAGE "Error in Previous evaluation !"
             VIEW-AS ALERT-BOX ERROR.
        RETURN "error".
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitialVariables Main-Frame 
PROCEDURE InitialVariables :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
/*
    RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
    ASSIGN LC_PolCur             = ENTRY(1, LC_Work)
           LC_PolCy              = ENTRY(2, LC_Work)
           LI_CurDec             = INTEGER(ENTRY(3, LC_Work))
           LL_DirectBus          = (POLCOM.Src_of_Bus = "0")
           LC_CYList             = LC_PolCur.
           */

    RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
    ASSIGN /*LC_CYList = LC_CYList + "," + ENTRY(1,LC_Work) */
           LI_LCDec  = INTEGER(ENTRY(3, LC_Work)). 
    RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
    ASSIGN /*LC_CCur   = SYSENV.Budget_Cur              .       */
           LI_CCDec  = INTEGER(ENTRY(3, LC_Work)). /*
           LC_CYList = LC_CYList + "," + ENTRY(1,LC_Work). */

    RUN lib\GetCYRat.p (TODAY, SYSENV.Budget_Cur, OUTPUT LD_CCRate).
    RUN lib\GetCYRat.p (TODAY, CLAIMS.Cur_Code,   OUTPUT LD_CYRate).

    ASSIGN LD_ToLCRate = (IF POLCOM.Cur_Code = "01"    THEN 1 ELSE LD_CYRate)
           LD_ToCCRate = (IF POLCOM.Cur_Code = SYSENV.Budget_Cur THEN 1 ELSE (LD_CYRate / LD_CCRate)).
                      /*
    ASSIGN LL_ChkClmOS = yes. /* Default = Check w/ O/S */
    IF CAN-FIND(CODES WHERE CODES.Tbl_Name = "_SYSTEM.INI" 
                        AND CODES.Code     = "_CLMAUTH-W/OS" NO-LOCK) THEN DO:
       RUN lib\GetParam.p ("_SYSTEM.INI", "_CLMAUTH-W/OS",   OUTPUT LC_Work).
       IF RETURN-VALUE = "" THEN LL_ChkClmOS = (LC_Work = "yes").
    END.
    LL_ClaimReq = CAN-FIND(FIRST CODES WHERE CODES.Tbl_Name = "_CLAIM-REQ" NO-LOCK).
    /**/
    IF PC_Action <> "View" THEN DO:
       RUN lib\CanDoIt.p  ("AdvMotorClm", "RUN", OUTPUT LL_CanRun).
       IF NOT ll_CanRun AND NOT Gl_Develop THEN DO:
            MESSAGE "Sorry, but you're not Authorized to run this Process." SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
            RETURN "ERROR".
       END. 
    eND.


*/
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LockClaimRecord Main-Frame 
PROCEDURE LockClaimRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
  FIND CURRENT CLAIMS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
  IF NOT AVAILABLE CLAIMS THEN DO:
     MESSAGE "Claim Record Locked by Another User" SKIP
             "      Please try sometimes later."
        VIEW-AS ALERT-BOX INFORMATION.
     RETURN "ERROR".
  END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintTotalLoss Main-Frame 
PROCEDURE PrintTotalLoss :
DEF VAR LC_Report    AS CHAR NO-UNDO.
DEF VAR LC_Filter    AS CHAR NO-UNDO.
DEF VAR LC_WordHdr   AS CHAR NO-UNDO.
DEF VAR LC_WordDoc   AS CHAR NO-UNDO.
DEF VAR LC_Lang      AS CHAR NO-UNDO.

ASSIGN LC_DocType = "TLO".

FOR EACH DocDet WHERE DocDet.DocType = LC_DocType :
    DELETE DocDet.
END.

FIND DOCPRINT WHERE DOCPRINT.DocType   = LC_DocType
                AND DOCPRINT.Pol_SerNo = PI_ClmSerNo
                AND DOCPRINT.Sub_SerNo = PI_VehNo NO-ERROR.

IF NOT AVAILABLE DOCPRINT THEN DO:
    CREATE DOCPRINT.
    ASSIGN DOCPRINT.DocType   = LC_DocType
           DOCPRINT.Pol_SerNo = PI_ClmSerNo
           DOCPRINT.Sub_SerNo = PI_VehNo
           DOCPRINT.Product   = POLCOM.Product
           DOCPRINT.CreatedOn = TODAY
           DOCPRINT.DocLang   = POLCOM.Lang
           DOCPRINT.IsPrinted = NO
           DOCPRINT.PrintedBy = GI_UserNo
           DOCPRINT.PrintedOn = TODAY
           DOCPRINT.ReprintBy = 0
           DOCPRINT.ReprintOn = ?
           DOCPRINT.Reprints  = 0
           DOCPRINT.WordDoc   = LC_WordDoc
           DOCPRINT.WordHdr   = LC_WordHdr.
END.

RUN CreateDocDet.

ASSIGN LC_Program = GetProgram("insur\reports\MotorClaims.prl", GL_Develop)
       LC_Report  = "TotalLoss"
       LC_Filter  = "DOCPRINT.DocType = " + '"' + LC_DocType + '"' +
                       " AND DOCPRINT.Pol_SerNo = " + TRIM(STRING(PI_ClmSerNo,">>>>>>>9")) +
                       " AND DOCPRINT.Sub_SerNo = " + TRIM(STRING(PI_VehNo,">>>>>>>9")).

IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
    MESSAGE "Library:" LC_Program SKIP
            "Report:"  LC_Report  SKIP
            "Filter:"  LC_Filter. 
END.
   
/* Call Report Engine Here */
IF GL_NetWork THEN DO: 
    RUN util\R-Print.w (LC_Program,    /* Library Name */
                        LC_Report,     /* Report Name */
                        "Total Loss Printing...",
                        "O",           /* Override Filter */
                        LC_Filter,     /* Filter */
                          "",            /* Parameters */
                          0).            /* #Copies */
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Print_Loss Main-Frame 
PROCEDURE Print_Loss :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_FilterType           AS CHAR NO-UNDO.
DEF VAR LC_Filter               AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters      AS CHAR NO-UNDO.
DEF VAR LC_RepLib               AS CHAR NO-UNDO.
DEF VAR LC_RepName              AS CHAR NO-UNDO.
DEF VAR LC_Title                AS CHAR NO-UNDO.
DEF VAR Li_Copies               AS INT  NO-UNDO.

DEF BUFFER B-DOCDET FOR DOCDET.

FOR EACH Docdet WHERE DOCDET.DocType = "LO-" + GC_Station NO-LOCK:
    FIND B-DOCDET WHERE RECID(B-DOCDET) = RECID(DOCDET) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF AVAIL B-DOCDET THEN DELETE B-Docdet.
END.

RUN Prt_TotLoss.

ASSIGN LC_FilterType      = "O"     /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
       LC_RepLib          = "INSUR\Reports\" + "{&thecompanyname}" + "\MotorClaims.prl"
       LC_RepName         = "Loss_report" 
       LC_Title           = "Print Actual/Constructive Total Loss"
       LI_Copies          = 0       /* Set to 0 to enable the user to choose */
       LC_OtherParameters = ""
       LC_FILTER          = 'DOCDET.DocType = "LO-' + GC_STATION + '"'.

RUN UTIL\R-Print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies).

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Prt_TotLoss Main-Frame 
PROCEDURE Prt_TotLoss :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LDT_Today       AS DATE       NO-UNDO.
DEF VAR LI_SumIns       AS INT        NO-UNDO.
DEF VAR LD_Depreciation AS DEC        NO-UNDO.
DEF VAR LD_Salv         AS DEC        NO-UNDO.
DEF VAR LD_ClaimAmount  AS DEC        NO-UNDO.
DEF VAR LD_CostRep      AS DEC        NO-UNDO.
DEF VAR LD_CostParts    AS DEC        NO-UNDO.
DEF VAR LD_OtherExp     AS DEC        NO-UNDO.
DEF VAR LD_Total        AS DEC        NO-UNDO.
DEF VAR LC_DrName       AS CHAR       NO-UNDO.
DEF VAR LC_Brd          AS CHAR       NO-UNDO.
DEF VAR LI_Year         AS INT        NO-UNDO.
DEF VAR LC_PlateNum     AS CHAR       NO-UNDO.
DEF VAR LC_PolNum       AS CHAR       NO-UNDO.
DEF VAR LC_ClmOffNum    AS CHAR       NO-UNDO.
DEF VAR LDT_Inception   AS DATE       NO-UNDO.
DEF VAR LDT_Expiry      AS DATE       NO-UNDO.
DEF VAR LI_ClaimNb      AS INT        NO-UNDO.
DEF VAR LC_CurShortloss AS CHAR       NO-UNDO.

DO TRANSACTION
    ON ERROR  UNDO, RETURN "ERROR"
    ON ENDKEY UNDO, RETURN "ERROR"
    ON STOP   UNDO, RETURN "ERROR"
    ON QUIT   UNDO, RETURN "ERROR"
    WITH FRAME Main-Frame:

    ASSIGN LI_SumIns       = Li_SI
           LD_Depreciation = LD_Deprec 
           LD_Salv         = LD_Salvage
           LD_ClaimAmount  = DEC(LI_SumIns) - LD_Depreciation - LD_Salv
           LD_CostRep      = LD_LaborNet
           LD_CostParts    = LD_PartsNet
           LD_OtherExp     = LD_RFees
           LD_Total        = LD_CostRep + LD_CostParts + LD_OtherExp
           LC_CurShortloss = Currency.Cur_Short
           LI_ClaimNb      = ClmDetails.ClaimSerNo
           LDT_Today       = TODAY
           LC_DrName       = ClmDetails.DriverName
           LC_Brd          = ClmDetails.Brand
           LI_Year         = ClmDetails.YEAR
           LC_PlateNum     = ClmDetails.PlateNo
           LC_PolNum       = Polcom.Product + "/" + STRING(Polcom.Policy_No)
           LC_ClmOffNum    = Claims.Sub_Journal + "/" + STRING(Claims.ClaimYear, "9999") + "/" + TRIM(STRING(Claims.ClaimNo, ">>>>>>>>9")) 
           LDT_Inception   = Polcom.Inception
           LDT_Expiry      = Polcom.Expiry.

    CREATE DOCDET.
    ASSIGN DOCDET.Det_Section = "LO-" + GC_Station
           DOCDET.DocType     = "LO-" + GC_Station
           DOCDET.Pol_SerNo   = PI_ClmSerNo
           DOCDET.Sub_SerNo   = PI_VehNo
           DOCDET.Det_Fld1    = STRING(LI_ClaimNb)
           DOCDET.Det_Fld2    = STRING(LDT_Today, "99/99/9999")
           DOCDET.Det_Fld3    = LC_DrName + "|" + LC_Brd + "|" + STRING(LI_Year) + "|" + LC_PlateNum 
           DOCDET.Det_Fld4    = LC_PolNum + "|" + LC_ClmOffNum + "|" + STRING(LDT_Inception, "99/99/9999") + "|" + STRING(LDT_Expiry, "99/99/9999")
           DOCDET.Det_Fld5    = STRING(LI_SumIns) + "|" + STRING(LD_Depreciation) + "|" + STRING(LD_Salv) + "|" + STRING(LD_ClaimAmount)
           DOCDET.Det_Fld6    = STRING(LD_CostRep) + "|" + STRING(LD_CostParts) + "|" + STRING(LD_OtherExp) + "|" + STRING(LD_Total) + "|" + LC_CurShortloss .
    RELEASE DOCDET. 
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveRecord Main-Frame 
PROCEDURE SaveRecord :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :

    FIND ClmDetails WHERE ClmDetails.ClaimSerNo   = PI_ClmSerNo
                      AND ClmDetails.ClaimantType = "V"
                      AND ClmDetails.ClaimantNo   = PI_VehNo EXCLUSIVE-LOCK NO-ERROR. 
    IF NOT AVAIL ClmDetails THEN DO:
        MESSAGE "Claimant Details is locked by another user!" SKIP
                "Please try sometime later"
            VIEW-AS ALERT-BOX ERROR .
        RETURN "Error".
    END.
    FIND T-ClmDetails WHERE T-ClmDetails.ClaimSerNo   = ClmDetails.ClaimSerNo
                        AND T-ClmDetails.ClaimantType = ClmDetails.ClaimantType
                        AND T-ClmDetails.ClaimantNo   = ClmDetails.ClaimantNo NO-ERROR.
    IF NOT AVAIL T-ClmDetails THEN RETURN "Error".

    ASSIGN T-ClmDetails.User_No            = GI_UserNo
             ClmDetails.User_No            = GI_UserNo
           T-ClmDetails.Last_Modified      = TODAY
             ClmDetails.Last_Modified      = TODAY 
           T-ClmDetails.Last_Time          = TIME 
             ClmDetails.Last_Time          = TIME 
           T-ClmDetails.PIN                = iPIN
             ClmDetails.PIN                = iPIN 
           T-ClmDetails.TotalLoss          = (IF Rs-Recom = 1 THEN TRUE ELSE FALSE)
             ClmDetails.TotalLoss          = (IF Rs-Recom = 1 THEN TRUE ELSE FALSE)
           T-ClmDetails.TotalLossValue     = LD_TotalLoss 
             ClmDetails.TotalLossValue     = LD_TotalLoss 
           T-ClmDetails.TotalRepairValue   = LD_TotalRepair 
             ClmDetails.TotalRepairValue   = LD_TotalRepair  
           T-ClmDetails.SalvageValue       = LD_Salvage
             ClmDetails.SalvageValue       = LD_Salvage
           T-ClmDetails.SalvagePct         = LD_SalvagePct 
             ClmDetails.SalvagePct         = LD_SalvagePct
           T-ClmDetails.MarketValue        = LI_SI  
             ClmDetails.MarketValue        = LI_SI
           T-ClmDetails.Deductible         = LD_LDeduct
             ClmDetails.Deductible         = LD_LDeduct
           T-ClmDetails.Depreciation       = LD_DeprPct
             ClmDetails.Depreciation       = LD_DeprPct
           T-ClmDetails.DeprAmt            = LD_Deprec    
             ClmDetails.DeprAmt            = LD_Deprec 
           T-ClmDetails.Fees               = LD_LFees
             ClmDetails.Fees               = LD_LFees  
           T-ClmDetails.LaborCost          = LD_LaborCost
             ClmDetails.LaborCost          = LD_LaborCost
           T-ClmDetails.LaborDiscount      = LD_LaborCost - LD_LaborNet    
             ClmDetails.LaborDiscount      = LD_LaborCost - LD_LaborNet    
           T-ClmDetails.PartsCost          = LD_PartsCost
             ClmDetails.PartsCost          = LD_PartsCost
           T-ClmDetails.PartsDiscount      = LD_PartsCost - LD_PartsNet    
             ClmDetails.PartsDiscount      = LD_PartsCost - LD_PartsNet  
           T-ClmDetails.TLLocation         = LC_Loc   
             ClmDetails.TLLocation         = LC_Loc
           T-ClmDetails.PIN                = iPIN
             ClmDetails.PIN                = iPIN  .

    FIND ClmDetails WHERE ClmDetails.ClaimSerNo   = PI_ClmSerNo
                      AND ClmDetails.ClaimantType = "V"
                      AND ClmDetails.ClaimantNo   = PI_VehNo NO-LOCK NO-ERROR. 
    
    FIND T-ClmDetails WHERE T-ClmDetails.ClaimSerNo    = ClmDetails.ClaimSerNo
                         AND T-ClmDetails.ClaimantType = ClmDetails.ClaimantType
                         AND T-ClmDetails.ClaimantNo   = ClmDetails.ClaimantNo NO-LOCK NO-ERROR.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Main-Frame 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
    ASSIGN LC_Deduct     = ""
           LD_Deductible = 0
           LD_DepMth     = 0
           LD_DepComp    = 0
           LC_Fees       = ""
           LD_Fees       = 0  
           LC_Labor      = {&Item-Lab} + "," + {&Item-LabSP}
           LL_Enable     = TRUE. /*Every company adds to List-3 the fields that she wants to enable*/

    FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
    IF PC_Action = "View" THEN DO:
        DISABLE {&List-1}.
        ASSIGN Btn_Ok:SENSITIVE     = FALSE
               Btn-Save:SENSITIVE   = FALSE 
               Bn-Confirm:SENSITIVE = FALSE
               Btn-Print:SENSITIVE  = FALSE 
               iPIN:SENSITIVE       = FALSE. 
    END.
    ELSE DO:
        ENABLE {&List-1}.
        ASSIGN Btn_OK:SENSITIVE = TRUE . 
        IF LOOKUP(GC_Codir,"MDGSA,MDGBH") > 0 THEN
            ASSIGN LD_DeprPct:SENSITIVE = TRUE.
        IF LL_Enable THEN
            ENABLE {&List-3}.
        ELSE DISABLE {&List-3}.
        IF LD_TotalLoss = 0 OR LD_TotalRepair = 0 THEN
            ASSIGN Btn-Print:SENSITIVE = FALSE .
        ELSE
            ASSIGN Btn-Print:SENSITIVE = TRUE .
            RUN lib\CanDoIt.p  ("AdvMtrClm", "ConfirmTl", OUTPUT LL_CanConfirm).
    END.

    FIND Claims WHERE Claims.ClaimSerNo = PI_ClmSerNo NO-LOCK NO-ERROR.
    IF NOT AVAIL Claims THEN RETURN "Error".
    FIND LAST Smamvi WHERE Smamvi.Pol_SerNo  = Claims.Pol_SerNo
                  AND Smamvi.Sma_No     = CLAIMS.Sma_No NO-LOCK NO-ERROR. 
    IF NOT AVAIL Smamvi THEN RETURN "Error".

    FIND Polcom WHERE Polcom.Pol_SerNo = Claims.Pol_SerNo NO-LOCK NO-ERROR.
    IF NOT AVAIL Polcom THEN RETURN "Error".

    FIND Currency WHERE Currency.Cur_Code = Polcom.Cur_Code NO-LOCK NO-ERROR.
    IF NOT AVAIL Currency THEN RETURN "Error".

    FIND Product WHERE Product.Product = Polcom.Product NO-LOCK NO-ERROR.
    IF NOT AVAIL Product THEN RETURN "Error".

    ASSIGN LC_Cur:SCREEN-VALUE = LC_Cur + " " + Currency.Cur_Short.
    
    FIND ClmDetails WHERE ClmDetails.ClaimSerNo   = PI_ClmSerNo
                      AND ClmDetails.ClaimantType = "V"
                      AND ClmDetails.ClaimantNo   = PI_VehNo NO-LOCK NO-ERROR. /*No no-lock coz save*/
    IF NOT AVAIL ClmDetails THEN RETURN "Error".

    IF INDEX(ClmDetails.WordIdx, "TL#O") > 0 OR INDEX(ClmDetails.WordIdx, "TL#S") > 0 THEN /*cel*/
        ASSIGN Bn-Salvage:SENSITIVE  = TRUE.
    ELSE ASSIGN Bn-Salvage:SENSITIVE = FALSE .
    IF PI_VehNo = 1 THEN DO:
        ASSIGN iPIN  = Polcom.PIN
               cName = Polcom.PolicyName 
               iPIN:SENSITIVE = FALSE . 
        DISP iPIN cName .
    END.

    ASSIGN LI_SI          = ClmDetails.MarketValue         
           LD_Salvage     = ClmDetails.SalvageValue
           LD_SalvagePct  = ClmDetails.SalvagePct 
           Rs-Recom       = (IF ClmDetails.TotalLoss  THEN 1 ELSE 2) 
           LD_TotalLoss   = ClmDetails.TotalLossValue
           LD_TotalRepair = ClmDetails.TotalRepairValue 
           LC_Loc         = ClmDetails.TLLocation   .
    
    FIND Codes WHERE Codes.Tbl_Name = "TLLocation"
                 AND Codes.CODE     = LC_Loc NO-LOCK NO-ERROR.
    IF NOT AVAIL Codes THEN
        ASSIGN LC_LocDesc = "".
    ELSE 
        ASSIGN LC_LocDesc = Codes.Eng_Full.

    IF ClmDetails.PIN <> 0 THEN DO:
        ASSIGN LD_LDeduct   = ClmDetails.Deductible
               LD_RDeduct   = ClmDetails.Deductible
               LD_DeprPct   = ClmDetails.Depreciation
               LD_Deprec    = ClmDetails.DeprAmt
               LD_LFees     = ClmDetails.Fees
               LD_RFees     = ClmDetails.Fees
               LD_LaborCost = ClmDetails.LaborCost 
               LD_LaborNet  = ClmDetails.LaborCost - ClmDetails.LaborDiscount  
               LD_PartsCost = ClmDetails.PartsCost
               LD_PartsNet  = ClmDetails.PartsCost - ClmDetails.PartsDiscount
               iPIN         = ClmDetails.PIN .
        FIND Persons WHERE Persons.PIN = ClmDetails.PIN NO-LOCK NO-ERROR.
        IF NOT AVAIL Persons THEN RETURN "Error".
        ASSIGN cName = {Incl\FullName.i}.
    END.
    ELSE DO:
        IF ClmDetails.ClaimantNo <> 1 THEN
            ASSIGN LD_LDeduct   = 0
                   LD_RDeduct   = 0
                   LD_DeprPct   = 0 /*Pct*/
                   LD_Deprec    = 0 /*Amt*/  .
        ELSE DO:
            /*Deductible*/
            ASSIGN LC_Deduct = {&Item-Ded} + "," + {&Item-SpDed}.
            FOR EACH ClaimItem WHERE ClaimItem.ClaimSerNo   = ClmDetails.ClaimSerNo
                                 AND ClaimItem.ClaimantType = "V"
                                 AND ClaimItem.ClaimantNo   = ClmDetails.ClaimantNo
                                 AND LOOKUP(ClaimItem.ITEM,LC_Deduct) > 0 NO-LOCK:
                ASSIGN LD_Deductible = LD_Deductible + ClaimItem.ClaimEval.
            END.
            IF LD_Deductible > 0 THEN DO:
                FIND MotorClaim WHERE MotorClaim.ClaimSerNo = ClmDetails.ClaimSerNo EXCLUSIVE-LOCK NO-ERROR.
                IF NOT AVAIL MotorClaim THEN RETURN "Error".
                ASSIGN MotorClaim.MotorErrors = MotorClaim.MotorErrors + " Error in Deductible ".
                FIND MotorClaim WHERE MotorClaim.ClaimSerNo = ClmDetails.ClaimSerNo NO-LOCK NO-ERROR.
            END.
            ELSE DO:
                ASSIGN LD_LDeduct = ABS(LD_Deductible)
                       LD_RDeduct = LD_LDeduct .
            END.
            /*Depreciation*/
            IF LOOKUP(Product.TemplateCode,"MFP") > 0 AND LOOKUP(GC_Codir,"MDGSA,MDGBH") > 0 THEN DO:
                RUN TemplateValue(Product.Product, "A01", "C02", OUTPUT LD_MinDepGrp). /*Minimum Depreciation per group*/ 
                RUN TemplateValue(Product.Product, "A01", "C03", OUTPUT LD_DepMth).    /*Depreciation per month per group*/
            END.
            ELSE DO:
                RUN Lib\Sysparam.p("_SYSTEM.INI", "DEPMTH" , OUTPUT LD_DepMth ).
            END.
            RUN Lib\Sysparam.p("_SYSTEM.INI", "MINDEP", OUTPUT LD_MinDep). /*Minimum Depreciation per system*/
            IF  LD_MinDepGrp > 0 THEN LD_MinDep = LD_MinDepGrp. /*IF Min.Depreciation per group defined, neglect system Min. Depreciation*/ 
            RUN ComputeDepr.
            ASSIGN LD_DeprPct = MAX(LD_MinDep,LD_DepComp)
                   LD_Deprec  = (LI_SI * LD_DeprPct) / 100 .
        END.

        /*Fees*/
        RUN Lib\Sysparam.p("_SYSTEM.INI", "TLFEES" , OUTPUT LC_Fees ).
        FOR EACH ClaimItem WHERE ClaimItem.ClaimSerNo   = ClmDetails.ClaimSerNo
                             AND ClaimItem.ClaimantType = "V"
                             AND ClaimItem.ClaimantNo   = ClmDetails.ClaimantNo
                             AND LOOKUP(ClaimItem.ITEM,LC_Fees) > 0  NO-LOCK:
            ASSIGN LD_Fees = LD_Fees + ClaimItem.ClaimEval.
        END.
        ASSIGN LD_LFees = LD_Fees
               LD_RFees = LD_Fees. 

        IF LOOKUP(GC_Codir,"NGI,SNA") > 0 THEN DO : /*CELINE 06-04-06*/
            FIND FIRST T-Quotation WHERE T-Quotation.ClaimSerNo  = PI_ClmSerNo
                                     AND T-Quotation.VehNo       = PI_VehNo
                                     AND T-Quotation.STATUS_Code = "A" NO-LOCK NO-ERROR.
            IF NOT AVAIL T-Quotation THEN DO:
                FOR EACH ClaimItem WHERE ClaimItem.ClaimSerNo   = ClmDetails.ClaimSerNo
                                     AND ClaimItem.ClaimantType = "V"
                                     AND ClaimItem.ClaimantNo   = ClmDetails.ClaimantNo NO-LOCK :
                    IF  LOOKUP(ClaimItem.ITEM,LC_Labor) > 0 THEN DO:
                        ASSIGN LD_LaborCost = LD_LaborCost + ClaimItem.ClaimEval
                               LD_LaborNet  = LD_LaborNet  + ClaimItem.ClaimEval.
                    END.
                    IF ClaimItem.ITEM = {&Item-SP} THEN DO:
                        ASSIGN LD_PartsCost = LD_PartsCost + ClaimItem.ClaimEval
                               LD_PartsNet  = LD_PartsNet  + ClaimItem.ClaimEval.
                    END.
                END.
            END.
        END.

        FOR EACH T-Quotation WHERE T-Quotation.ClaimSerNo  = PI_ClmSerNo
                               AND T-Quotation.VehNo       = PI_VehNo    
                               AND T-Quotation.STATUS_Code = "A"
                               /*AND T-Quotation.QStatus     = "L"*/ NO-LOCK:
            CASE T-Quotation.QType :
                WHEN "1" THEN DO:
                    ASSIGN LD_PartsCost = T-Quotation.PartsCost
                           LD_PartsNet  = T-Quotation.PartsCost - T-Quotation.PartsDiscount. 
                END.
                WHEN "2" THEN DO:
                    ASSIGN LD_LaborCost = T-Quotation.LaborCost
                           LD_LaborNet  = T-Quotation.LaborCost - T-Quotation.LaborDiscount .
                END.
                WHEN "3"THEN DO:
                    ASSIGN LD_PartsCost = T-Quotation.PartsCost
                           LD_PartsNet  = T-Quotation.PartsCost - T-Quotation.PartsDiscount
                           LD_LaborCost = T-Quotation.LaborCost
                           LD_LaborNet  = T-Quotation.LaborCost - T-Quotation.LaborDiscount .
                END.
                WHEN "4" THEN DO:
                    ASSIGN Ld_LaborCost = T-Quotation.LaborAndParts
                           Ld_LaborNet  = T-Quotation.LaborAndParts - T-Quotation.LaborPartsDiscount.
                END.
            END CASE.
        END.
    END.

    DISP {&List-1} {&List-2} iPIN cName LC_Loc LC_LocDesc.
    IF PI_VehNo > 1 THEN DISABLE ld_DeprPct. 
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE TemplateValue Main-Frame 
PROCEDURE TemplateValue :
DEF INPUT  PARAMETER PC_Prod  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Sec   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Val   AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER Pc_param AS CHAR NO-UNDO.

DEF VAR LC_Work    AS CHAR NO-UNDO.
DEF VAR LC_Key     AS CHAR NO-UNDO.
DEF VAR j          AS INT  NO-UNDO.
DEF VAR LC_ProdKey AS CHAR NO-UNDO.
DEF VAR LC_ProdStr AS CHAR NO-UNDO.

ASSIGN LC_ProdKey = "_$" + PRODUCT.TemplateCode
       LC_ProdStr = "_(" + LC_ProdKey + ")" + PRODUCT.PRODUCT + "-" + TRIM(STRING(Polcom.Pol_SerNo))
                    + "-" + STRING(PRODUCT.Prod_Str,"9999")  .

IF PC_SEC = "" OR PC_SEC = ? THEN ASSIGN PC_SEC = "A01".

FIND CODES WHERE CODES.Tbl_Name = LC_ProdStr 
             AND CODES.Code     = PC_Sec
             AND CODES.Code_Status NO-LOCK NO-ERROR.

IF NOT AVAILABLE CODES THEN RETURN "ERROR".

ASSIGN LC_Key = "\" + Pc_Val
            j = LOOKUP(LC_Key, CODES.Eng_Full)
     PC_Param = (IF j = 0 THEN "" ELSE ENTRY(j + 1, CODES.Eng_Full)).

RETURN PC_Param.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UnlockClaimRecord Main-Frame 
PROCEDURE UnlockClaimRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
  FIND CURRENT CLAIMS NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CLAIMS THEN DO:
     MESSAGE "Could Not FInd Claim Record!" SKIP
        VIEW-AS ALERT-BOX INFORMATION.
     RETURN "ERROR".
  END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateClaims Main-Frame 
PROCEDURE UpdateClaims :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR i         AS INT  NO-UNDO.
DEF VAR LC_Entry  AS CHAR NO-UNDO.
DEF VAR LC_Search AS CHAR NO-UNDO.

DEF BUFFER BClmDetails FOR ClmDetails .
    

DO WITH FRAME Main-Frame:
    IF NOT AVAIL ClmDetails THEN RETURN "Error".

    FIND BClmDetails WHERE BClmDetails.ClaimSerNo   = ClmDetails.ClaimSerNo
                       AND BClmDetails.ClaimantType = ClmDetails.ClaimantType
                       AND BClmDetails.ClaimantNo   = ClmDetails.ClaimantNo EXCLUSIVE-LOCK NO-ERROR .
    IF NOT AVAIL BClmDetails THEN DO:
        MESSAGE "Claim Details Record is locked by another user!" SKIP
                "Please wait and try sometime later . "
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    FIND T-ClmDetails WHERE T-ClmDetails.ClaimSerNo   = ClmDetails.ClaimSerNo
                        AND T-ClmDetails.ClaimantType = ClmDetails.ClaimantType 
                        AND T-ClmDetails.ClaimantNo   = ClmDetails.ClaimantNo NO-ERROR.
    IF NOT AVAIL T-ClmDetails THEN RETURN "Error".
    ASSIGN BClmDetails.WordIdx  = BClmDetails.WordIdx  + " TL#O" 
           T-ClmDetails.WordIdx = T-ClmDetails.WordIdx + " TL#O" .

    FIND BClmDetails WHERE BClmDetails.ClaimSerNo   = ClmDetails.ClaimSerNo
                       AND BClmDetails.ClaimantType = ClmDetails.ClaimantType
                       AND BClmDetails.ClaimantNo   = ClmDetails.ClaimantNo NO-LOCK NO-ERROR .

    FIND T-ClmDetails WHERE T-ClmDetails.ClaimSerNo   = ClmDetails.ClaimSerNo
                        AND T-ClmDetails.ClaimantType = ClmDetails.ClaimantType 
                        AND T-ClmDetails.ClaimantNo   = ClmDetails.ClaimantNo NO-LOCK NO-ERROR.
    
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateRIData Main-Frame 
PROCEDURE UpdateRIData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_LossAdvice      AS DEC   NO-UNDO.
DEF VAR LD_CashLoss        AS DEC   NO-UNDO.
DEF VAR LD_WxoLimit        AS DEC   NO-UNDO.
DEF VAR LD_PathCurRate     AS DEC   NO-UNDO.
DEF VAR LD_RIToPolRate     AS DEC   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClmSerNo
                      AND CLAIMRI.RecType    = "2",
       EACH RIPATH WHERE RIPATH.Class_Code   = CLAIMRI.CoverClass 
                     AND RIPATH.Path_Seq     = CLAIMRI.Path_Seq NO-LOCK:
       IF CLAIMS.Cur_Code = RIPATH.Path_Cur THEN DO:
          LD_RIToPolRate = 1.
       END.
       ELSE DO:
          RUN lib\GetCYRat.p (TODAY, RIPATH.Path_Cur,   OUTPUT LD_PathCurRate).
          LD_RIToPolRate = LD_PathCurRate / LD_CYRate.
       END. 
       ASSIGN LD_LossAdvice = ROUND(RIPATH.Loss_Advice  * LD_RIToPolRate, 0)
              LD_CashLoss   = ROUND(RIPATH.CashLoss     * LD_RIToPolRate, 0)
              LD_WxoLimit   = ROUND(RIPATH.WXoLPriority * LD_RIToPolRate, 0).

       /* LOSS ADVICE */
       IF CLAIMRI.LossAdvDate = ? THEN DO:
          IF (NOT LL_NoRI) AND
             CLAIMRI.ClaimEval >= LD_LossAdvice AND 
             LD_LossAdvice > 0 THEN DO:
             ASSIGN CLAIMRI.LossAdvice = yes.
          END.
          ELSE DO:
             ASSIGN CLAIMRI.LossAdvice = no.
          END.
       END.

       /* CASH LOSS */
       IF CLAIMRI.CashLossDate = ? THEN DO:
          IF (NOT LL_NoRI) AND
             CLAIMRI.ClaimEval >= LD_CashLoss AND
             LD_CashLoss > 0 THEN DO:
             ASSIGN CLAIMRI.CashLoss = "2"      /* Pending */
                    CLAIMRI.CashLossAmt = LD_CashLoss.
          END.
          ELSE DO:
             ASSIGN CLAIMRI.CashLoss = "1"      /* N/A */
                    CLAIMRI.CashLossAmt = 0.
          END.
       END.

       /* WORKING EXCESS OF LOSS */
       IF ((NOT LL_NoRI) AND 
           CLAIMRI.WxoLossDate = ?) OR
          (((CLAIMRI.ClaimEval - CLAIMRI.WxoLRecovery) > LD_WxoLimit) AND
           LD_WxoLimit > 0) THEN DO:
          IF (CLAIMRI.ClaimEval - CLAIMRI.WxoLRecovery) > LD_WxoLimit AND
             LD_WxoLimit > 0 THEN DO:
             ASSIGN CLAIMRI.WxoLoss = "2"      /* Pending */
                    CLAIMRI.WxoLossDate = ?
                    CLAIMRI.WxoLossAmt = (CLAIMRI.ClaimEval - CLAIMRI.WxoLRecovery) - LD_WxoLimit.
          END.
          ELSE DO:
             ASSIGN CLAIMRI.WxoLoss = "1"      /* N/A */
                    CLAIMRI.WxoLossAmt = 0.
          END.
       END.

       /* Update Action Status */
       IF (NOT LL_NoRI) AND
          (CLAIMRI.LossAdvice AND
           CLAIMRI.LossAdvDate = ?)  OR
          (CLAIMRI.CashLoss = "2" AND
           CLAIMRI.CashLossDate = ?) OR
          (CLAIMRI.WxoLoss = "2" AND
           CLAIMRI.WxoLossDate = ?) OR
          (POLCOM.Fac_Share > 0 AND 
           CLAIMRI.FacStatus = "1" AND
           CLAIMRI.FacStatusDate = ?) THEN DO:
          ASSIGN CLAIMRI.RIAction = "2".               /* Action Required */
       END.
       ELSE DO:
          IF CLAIMRI.RIAction = "2"       /* Action was Required */
             THEN ASSIGN CLAIMRI.RIAction = "3".       /* Action Done */
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData Main-Frame 
PROCEDURE ValidateData :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:

    ASSIGN {&List-1} {&List-2} iPIN cName.

    IF LI_SI = 0 THEN DO:
        MESSAGE "Sum Insured is nil!"   SKIP
                "Total Loss Value cannot be computed"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.

    IF LD_Salvage = 0 THEN DO:
        MESSAGE "Salvage Value is nil!" SKIP
                "Total Loss Value cannot be computed"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
/*
    IF LD_PartsNet = 0 AND LD_LaborNet = 0 THEN DO:
        MESSAGE "Parts and Labor Net are nil!" SKIP
                "Repair Value cannot be computed"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.*/

    IF LD_Salvage > Li_SI THEN DO:
        MESSAGE "Error in Salvage value!"  SKIP
                "Total Loss Value cannot be computed"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.

    IF LD_SalvagePct > 100 THEN DO:
        MESSAGE "Error in Salvage Percentage!" SKIP
                "Total Loss Value cannot be computed"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.

    IF LD_LaborNet > LD_LaborCost THEN DO:
        MESSAGE "Labor Net cannot be greater than Labor Cost" SKIP
                "Totals cannot be computed "
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.

    IF LD_PartsNet > LD_PartsCost THEN DO:
        MESSAGE "Parts Net cannot be greater than Parts Cost" SKIP
                "Totals cannot be computed "
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.

    IF iPIN = 0 THEN DO:
        MESSAGE "PIN is Nil!" SKIP
                "Totals cannot be computed "
            VIEW-AS ALERT-BOX ERROR .
        RETURN "Error".
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

