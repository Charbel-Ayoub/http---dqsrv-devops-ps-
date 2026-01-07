&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Frame 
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

{Incl\Sysvar.i}
{insur\Claims\MotorClaims\MotorClm-Var.i NEW}   
&SCOPED-DEFINE path_name    "Insur\Claims\MotorClaims\"

&SCOPED-DEFINE MENU_RUN     yes
&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

DEF STREAM DataStream.

/* Local Variable Definitions ---                                       */
                                       
DEF VAR LD_DClmEval  AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_DClmPaid  AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_DClmOS    AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_AClmEval  AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_AClmPaid  AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_AClmOS    AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_ClmOS     AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_ClmEval   AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_ClmPaid   AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_DFeeEval  AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_DFeePaid  AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_DFeeOS    AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_AFeeEval  AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_AFeePaid  AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_AFeeOS    AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_FeeOS     AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_FeeEval   AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_FeePaid   AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_DRcvEval  AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_DRcvPaid  AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_DRcvOS    AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_ARcvEval  AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_ARcvPaid  AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_ARcvOS    AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_RcvEval   AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_RcvPaid   AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_RcvOS     AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_DOSAmount AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_AOSAmount AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_OSAmount  AS DEC  EXTENT 3  NO-UNDO.
DEF VAR LD_CYRate    AS DEC  EXTENT 99 NO-UNDO.
DEF VAR LC_CYCode    AS CHAR EXTENT 99 NO-UNDO.
DEF VAR LD_Work      AS DEC            NO-UNDO.
DEF VAR PB_NRecords  AS INT            NO-UNDO.                     
DEF VAR iLCRound     AS INT            NO-UNDO.
DEF VAR iCCRound     AS INT            NO-UNDO.
DEF VAR LI_InsPIN    AS INT            NO-UNDO.
DEF VAR iDirect      AS INT            NO-UNDO.
DEF VAR iAccepted    AS INT            NO-UNDO.
DEF VAR i            AS INT            NO-UNDO.
DEF VAR iCCur        AS INT            NO-UNDO.
DEF VAR LL_PrintAll  AS LOG            NO-UNDO.
DEF VAR LL_Work      AS LOG            NO-UNDO.
DEF VAR LC_ProdList  AS CHAR           NO-UNDO.
DEF VAR LC_Insured   AS CHAR           NO-UNDO.
DEF VAR LC_Ceding    AS CHAR           NO-UNDO.
DEF VAR cCCur        AS CHAR           NO-UNDO.
DEF VAR LC_Work      AS CHAR           NO-UNDO. 
DEF VAR LC_TrnList   AS CHAR           NO-UNDO.
DEF VAR LC_UnpStatus AS CHAR           NO-UNDO.
DEF VAR LL_UnpaidTrn AS LOG            NO-UNDO.
DEF VAR LC_Deductible AS CHAR          NO-UNDO.
DEF VAR LC_XPert      AS CHAR          NO-UNDO.

DEF TEMP-TABLE T-OSCLAIM NO-UNDO
    FIELD Acc_Dest     LIKE ACCDEST.Acc_Dest
    FIELD Product      LIKE PRODUCT.Product
    FIELD Src_of_Bus   LIKE POLCOM.Src_of_Bus
    FIELD NbrClaims    AS INT  FORMAT ">>>,>>>" LABEL "#Claims"
    FIELD ClmEval      AS DEC  FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "Claim Evaluation"
    FIELD FeeEval      AS DEC  FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "Fees Evaluation"
    FIELD RcvEval      AS DEC  FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "Recovery Evaluation"
    FIELD ClmPaid      AS DEC  FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "Claim Payments"
    FIELD FeePaid      AS DEC  FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "Fees Payments"
    FIELD RcvPaid      AS DEC  FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "Recovered Amounts"
    FIELD ClmOS        AS DEC  FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "O/S Claim Amount"
    FIELD FeeOS        AS DEC  FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "O/S Fees Amount"
    FIELD RcvOS        AS DEC  FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "O/S Recovery"
    FIELD TotalOS      AS DEC  FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "Total O/S Amount"
    INDEX T-OSCLAIM   Acc_Dest Product Src_of_Bus.

DEF TEMP-TABLE T-OSDetail
    FIELD T-ClmSerNo      AS INT
    FIELD T-Seq           AS INT
    FIELD T-ClaimNo       AS CHAR 
    FIELD T-Old           AS CHAR 
    FIELD T-PolicyNo      AS CHAR
    FIELD T-DateOccured   AS DATE     
    FIELD T-Cur_Short     AS CHAR 
    FIELD T-TotalClmAmt   AS DEC
    FIELD T-PaidAmt       AS DEC
    FIELD T-OSClmAmt      AS DEC        
    FIELD T-RecovAmt      AS DEC     
    FIELD T-OSRecov       AS DEC    
    FIELD T-Insured       AS CHAR
    FIELD T-Pin           AS INT 
    FIELD T-Name          AS CHAR 
    FIELD T-Occ           AS DATE
    FIELD T-OD            AS DEC 
    FIELD T-TP            AS DEC 
    FIELD T-Xs            AS DEC 
    FIELD NetOs           AS DEC 
    FIELD T-Status        AS CHAR 
    INDEX T-OSDet IS PRIMARY T-ClmSerNo T-Seq.

DEF TEMP-TABLE T-OSProdSummary  /*for selected product */
    FIELD Acc_Dest     LIKE ACCDEST.Acc_Dest
    FIELD Product      LIKE PRODUCT.Product
    FIELD Src_of_Bus   LIKE POLCOM.Src_of_Bus
    FIELD NbrClaims    AS INT  
    FIELD ClmEval      AS DEC   EXTENT 3 
    FIELD FeeEval      AS DEC   EXTENT 3 
    FIELD RcvEval      AS DEC   EXTENT 3 
    FIELD ClmPaid      AS DEC   EXTENT 3 
    FIELD FeePaid      AS DEC   EXTENT 3 
    FIELD RcvPaid      AS DEC   EXTENT 3 
    FIELD ClmOS        AS DEC   EXTENT 3 
    FIELD FeeOS        AS DEC   EXTENT 3 
    FIELD RcvOS        AS DEC   EXTENT 3 
    FIELD TotalOS      AS DEC   EXTENT 3 
    FIELD T-Work       AS CHAR 
    FIELD T-CCY        AS CHAR
    FIELD T-ClmFee     AS DEC EXTENT 3 
    INDEX T-OSSum Acc_Dest Product Src_of_Bus T-CCY.

DEF TEMP-TABLE T-Totals 
    FIELD T-LABEL AS CHAR
    FIELD Amt     AS DEC
    FIELD Seq     AS INT.

DEF TEMP-TABLE T-RO /*Repair Order*/
    FIELD Pin        AS INT 
    FIELD Workshop   AS CHAR 
    FIELD ClaimSerno AS INT 
    FIELD ClmType    AS CHAR
    FIELD ClmNo      AS INT
    FIELD Claimno    AS CHAR
    FIELD VehType    AS CHAR 
    FIELD Model      AS CHAR
    FIELD T-Type     AS CHAR 
    FIELD Cur        AS CHAR 
    FIELD ClaimTot   AS DEC 
    FIELD XsAmt      AS DEC
    FIELD TOTAL      AS DEC
    FIELD DateTrn    AS DATE 
    FIELD DateOcc    AS DATE
    INDEX T-IND ClaimSerNo PIN .
    

/*DEF TEMP-TABLE T-OSSummary LIKE T-OSProdSummary. /*for all products */*/

{incl\ExcelDef.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn-Print Btn_Cancel Cb-Product Li_Pin ~
LD_From Rs-Claim LD_To Btn-Generate Btn-RO 
&Scoped-Define DISPLAYED-OBJECTS Cb-Product Li_Pin cName LD_From Rs-Claim ~
LD_To LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn-Generate 
     LABEL "Generate" 
     SIZE 15 BY 1.14.

DEFINE BUTTON Btn-Print 
     IMAGE-UP FILE "icons/print_u.bmp":U
     IMAGE-DOWN FILE "icons/print_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/print_h.bmp":U
     LABEL "Print" 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON Btn-RO 
     LABEL "Repair Order" 
     SIZE 15 BY 1.14.

DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     IMAGE-UP FILE "icons/close_u.bmp":U
     IMAGE-DOWN FILE "icons/close_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/close_h.bmp":U
     LABEL "Cancel" 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE Cb-Product AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 16 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 41.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Desc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 41.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print button to generate report." 
     VIEW-AS FILL-IN 
     SIZE 68.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_From AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 16 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_To AS DATE FORMAT "99/99/9999":U 
     LABEL "As at" 
     VIEW-AS FILL-IN 
     SIZE 16 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE Li_Pin AS INTEGER FORMAT ">>>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
     VIEW-AS FILL-IN 
     SIZE 16 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE Rs-Claim AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "O/S Claims", 1,
"Paid Claims", 2
     SIZE 16 BY 2.05
     FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-158
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 68.8 BY 4.76.

DEFINE RECTANGLE RECT-160
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 68.8 BY 1.57.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Frame
     Btn-Print AT ROW 1.29 COL 58
     Btn_Cancel AT ROW 1.29 COL 63.8
     Cb-Product AT ROW 2.86 COL 9.8 COLON-ALIGNED
     LC_Desc AT ROW 2.86 COL 26.2 COLON-ALIGNED NO-LABEL
     Li_Pin AT ROW 3.91 COL 9.8 COLON-ALIGNED
     cName AT ROW 3.91 COL 26.2 COLON-ALIGNED NO-LABEL
     LD_From AT ROW 5 COL 26 COLON-ALIGNED
     Rs-Claim AT ROW 5.1 COL 4.6 NO-LABEL
     LD_To AT ROW 6.14 COL 26 COLON-ALIGNED
     LC_Status AT ROW 7.52 COL 1.6 NO-LABEL
     Btn-Generate AT ROW 8.67 COL 18
     Btn-RO AT ROW 8.67 COL 35
     RECT-158 AT ROW 2.67 COL 1.6
     RECT-160 AT ROW 1.19 COL 1.6
     "Motor Report" VIEW-AS TEXT
          SIZE 27.2 BY 1.1 AT ROW 1.38 COL 22.4
          FGCOLOR 1 FONT 23
     SPACE(21.39) SKIP(7.51)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 4
         TITLE "Motor Claims Report"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Frame
                                                                        */
ASSIGN 
       FRAME Main-Frame:SCROLLABLE       = FALSE
       FRAME Main-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN cName IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Desc IN FRAME Main-Frame
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Frame
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RECTANGLE RECT-158 IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-160 IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame Main-Frame
ON WINDOW-CLOSE OF FRAME Main-Frame /* Motor Claims Report */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn-Generate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn-Generate Main-Frame
ON CHOOSE OF Btn-Generate IN FRAME Main-Frame /* Generate */
DO:
    ASSIGN Rs-Claim LD_To LD_From.

    IF Rs-Claim = 1 THEN DO:
        IF LD_To = ? THEN DO:
            MESSAGE "The date is empty"
                VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
        END.
        RUN PrintOSClaims.
        IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
    END.
    ELSE DO:
        IF LD_To = ? OR LD_From = ? THEN DO:
            MESSAGE "The date is empty"
                VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
        END.
        RUN PrintPaidClaims.
        IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.

    END.

   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn-Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn-Print Main-Frame
ON CHOOSE OF Btn-Print IN FRAME Main-Frame /* Print */
DO:
    ASSIGN Rs-Claim LD_To LD_From.

    IF Rs-Claim = 1 THEN DO:
        RUN ExportToExcel.
        IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
    END.
    ELSE DO:
        RUN PrintPaidExcel.
        IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.

    END.

    ASSIGN LC_Status:SCREEN-VALUE = "".
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn-RO
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn-RO Main-Frame
ON CHOOSE OF Btn-RO IN FRAME Main-Frame /* Repair Order */
DO:
  RUN PrintRo.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  ASSIGN LC_Status:SCREEN-VALUE = "".
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Frame
ON CHOOSE OF Btn_Cancel IN FRAME Main-Frame /* Cancel */
DO:
  APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Cb-Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Cb-Product Main-Frame
ON VALUE-CHANGED OF Cb-Product IN FRAME Main-Frame /* Product */
DO:
  ASSIGN {&Self-Name}.
  IF Cb-Product <> "All" THEN DO:
      FIND Product WHERE Product.Product = Cb-Product NO-LOCK NO-ERROR.
      ASSIGN LC_Desc:SCREEN-VALUE  = Product.Prod_Desc
             LL_PrintAll           = FALSE.
  END.
  ELSE DO:
      ASSIGN LC_Desc:SCREEN-VALUE  = "All Motor Products"
             LL_PrintAll           = TRUE.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Status Main-Frame
ON LEAVE OF LC_Status IN FRAME Main-Frame
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_From
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_From Main-Frame
ON LEAVE OF LD_From IN FRAME Main-Frame /* From */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_To
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_To Main-Frame
ON LEAVE OF LD_To IN FRAME Main-Frame /* As at */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_Pin
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_Pin Main-Frame
ON HELP OF Li_Pin IN FRAME Main-Frame /* PIN */
DO:
  DEF VAR LC_RETURN AS CHAR NO-UNDO.
  RUN help\Persons.w(TRUE, "", INPUT-OUTPUT LC_RETURN).

  IF LC_RETURN <> "" THEN DO:
     IF NUM-ENTRIES(LC_RETURN) > 1 THEN
         ASSIGN SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN)
                cName:SCREEN-VALUE = ENTRY(2,LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.    
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_Pin Main-Frame
ON LEAVE OF Li_Pin IN FRAME Main-Frame /* PIN */
DO:
    ASSIGN {&SElf-Name}.
    FIND Persons WHERE Persons.Pin = Li_Pin NO-LOCK NO-ERROR.

    IF AVAIL Persons THEN DO:
        ASSIGN cName:SCREEN-VALUE = Persons.FirstName + " " + Persons.Father + " " + Persons.Family.
    END.
    ELSE DO:
       APPLY "HELP" TO SELF.
       RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Rs-Claim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Rs-Claim Main-Frame
ON VALUE-CHANGED OF Rs-Claim IN FRAME Main-Frame
DO:
  ASSIGN {&Self-Name}.
  IF Rs-Claim = 1 THEN
      ASSIGN LD_To:LABEL      = "As at"
             LD_From:HIDDEN   = TRUE
             Btn-RO:SENSITIVE = TRUE.
  ELSE
      ASSIGN LD_To:LABEL      = "To"
             LD_From:HIDDEN   = FALSE.
             /*Btn-RO:SENSITIVE = FALSE.*/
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
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
{incl\ExclProc.i}
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckPayment Main-Frame 
PROCEDURE CheckPayment :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_UnpaidKey    AS CHAR NO-UNDO.
DEF VAR LI_UnpaidSerial AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    RUN SetProgressBar(1).
    CASE CLAIMDET.RecType:
        WHEN "2" OR WHEN "3" THEN LC_UnpaidKey = "PCF#".
        WHEN "4" THEN LC_UnpaidKey = (IF POLCOM.Src_of_Bus = "0" THEN "CPD#" ELSE "CPA#").
    END CASE.

    IF CLAIMDET.CancelSerial = 0 THEN
        ASSIGN LI_UnpaidSerial = CLAIMDET.ClaimSerial.
    ELSE
        ASSIGN LI_UnpaidSerial = (IF CLAIMDET.Cancelled THEN CLAIMDET.ClaimSerial ELSE CLAIMDET.CancelSerial).
    
    FIND UNPAID WHERE UNPAID.ReferCode = LC_UnpaidKey
                  AND UNPAID.SerialNo  = LI_UnpaidSerial NO-LOCK NO-ERROR.
    IF NOT AVAIL UNPAID THEN DO:
        ASSIGN LC_UnpStatus = "*Err*"
               LL_UnpaidTrn = NO.
    END. 
    ELSE DO:
        RUN SetProgressBar(1).
        CASE UNPAID.Prm_Status: 
            WHEN "P" THEN ASSIGN LC_UnpStatus = "Paid"
                                 LL_UnpaidTrn = NO.
            WHEN "W" THEN ASSIGN LC_UnpStatus = "Waiting"
                                 LL_UnpaidTrn = NO.
            WHEN "C" THEN ASSIGN LC_UnpStatus = "Cancelled"
                                 LL_UnpaidTrn = NO.
            WHEN "U" THEN ASSIGN LC_UnpStatus = "*Unpaid"
                                 LL_UnpaidTrn = YES.
        END CASE.
    END.  
END. /*main frame */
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
  DISPLAY Cb-Product Li_Pin cName LD_From Rs-Claim LD_To LC_Status 
      WITH FRAME Main-Frame.
  ENABLE Btn-Print Btn_Cancel Cb-Product Li_Pin LD_From Rs-Claim LD_To 
         Btn-Generate Btn-RO 
      WITH FRAME Main-Frame.
  VIEW FRAME Main-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Main-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportROExcel Main-Frame 
PROCEDURE ExportROExcel :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_FileName     AS CHAR NO-UNDO.
DEF VAR LI_NBR          AS INT  NO-UNDO. /*Nbr records in details sheet*/
DEF VAR LI_NB           AS INT  NO-UNDO. /*Nbr records in summary sheet*/

DO WITH FRAME Main-Frame: 
    /*Header*/
    ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "OSClaimsHdr.TXT"
           cSheetsList   = LC_FileName
           cDestSheetCol = "E" 
           cXLSNRec      = "1".
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    EXPORT STREAM DataStream DELIMITER ","
           GC_CoName
           GC_UserID
           "D" + STRING(TODAY,"99/99/9999")
           "T" + STRING(Time, "HH:MM").
    OUTPUT STREAM DataStream CLOSE.

    /*Details sheet records*/
    ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "DetailsRec.TXT"
           cSheetsList   = cSheetsList + "," + LC_FileName
           cDestSheetCol = cDestSheetCol + ",N"    
           LI_Nbr        = 0.
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    FOR EACH T-RO NO-LOCK :
        EXPORT STREAM DataStream DELIMITER ","
            STRING(T-RO.ClaimSerNo) + "/" + STRING(T-RO.Pin) + "/" + T-RO.T-Type
            STRING(T-RO.Pin)
            T-RO.Workshop
            T-RO.ClaimNo
            T-RO.VehType
            T-RO.Model
            T-RO.Cur
            T-RO.ClaimTot
            T-RO.XSAmt
            T-RO.TOTAL
            T-RO.DateTrn
            T-RO.DateOcc.
        Li_Nbr = Li_Nbr + 1 .
    END.    
    
    OUTPUT STREAM DataStream CLOSE.

    ASSIGN Li_NBR   = (IF LI_NBR = 0 THEN 1 ELSE LI_NBR)
           cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9")) 
           cORgXLS  = {&path_name} + "RepairOrderReport.xls"
           cXLSFile = SESSION:TEMP-DIRECTORY + "RepairOrderReport.xls"
           cXLSCaption     = "Repair Order Report"
           iXLSSetupSheet  = 3 
           iHideSheetsFrom = 2
           lXLSDelFiles    = NO
           hXLSParentHndl  = FRAME Main-Frame:HANDLE .
    RUN CreateExcel.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel Main-Frame 
PROCEDURE ExportToExcel :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_FileName     AS CHAR NO-UNDO.
DEF VAR LI_NBR          AS INT  NO-UNDO. /*Nbr records in details sheet*/
DEF VAR LI_NB           AS INT  NO-UNDO. /*Nbr records in summary sheet*/

DO WITH FRAME Main-Frame: 
    /*Header*/
    ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "OSClaimsHdr.TXT"
           cSheetsList   = LC_FileName
           cDestSheetCol = "E" 
           cXLSNRec      = "1".
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    EXPORT STREAM DataStream DELIMITER ","
           GC_CoName
           GC_UserID
           "D" + STRING(TODAY,"99/99/9999")
           "T" + STRING(Time, "HH:MM").
    OUTPUT STREAM DataStream CLOSE.

    /*Details sheet records*/
    ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "DetailsRec.TXT"
           cSheetsList   = cSheetsList + "," + LC_FileName
           cDestSheetCol = cDestSheetCol + ",Q"    
           LI_Nbr        = 0.
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    FOR EACH T-OSDetail NO-LOCK :
        EXPORT STREAM DataStream DELIMITER ","
            T-OSDetail.T-ClaimNo
            T-OSDetail.T-PolicyNo
            STRING(T-OSDetail.T-DateOccured,"99/99/9999")
            T-OSDetail.T-Cur_Short
            T-OsDetail.T-OD
            T-OsDetail.T-TP
            T-OSDetail.T-TotalClmAmt  /* res */
            T-OSDetail.T-PaidAmt    
            T-OSDetail.T-OSClmAmt /*claimos*/
            T-OSDetail.T-RecovAmt /*recoveryamt*/
            T-OSDetail.T-OSRecov  /*recoveryos*/
            T-OsDetail.T-Xs       /*excess*/
            T-OSDetail.T-Insured 
            T-OsDetail.NetOs 
            T-OSDetail.T-Status.
        Li_Nbr = Li_Nbr + 1 .
    END.    
    FOR EACH T-Totals BY T-Totals.Seq :
        EXPORT STREAM DataStream DELIMITER ","
            T-Totals.T-LABEL
            T-Totals.Amt      .
        Li_Nbr = Li_Nbr + 1.
    END.
    OUTPUT STREAM DataStream CLOSE.

    /*Summary Sheet Records*/
    ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "SummaryRec.TXT"
           LI_NB = 0
           cSheetsList   = cSheetsList + "," + LC_FileName
           cDestSheetCol = cDestSheetCol + ",M".       
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    FOR EACH T-OSProdSummary NO-LOCK :
        FIND Currency WHERE Currency.Cur_Short = T-OSProdSummary.T-CCY NO-LOCK NO-ERROR.
        IF NOT AVAIL Currency THEN RETURN "Error".
        EXPORT STREAM DataStream DELIMITER ","
            T-OSProdSummary.T-Work
            T-OSProdSummary.NbrClaims
            T-OSProdSummary.T-CCY
            T-OSProdSummary.ClmEval[INT(Currency.Cur_Code)]
            T-OSProdSummary.ClmPaid[INT(Currency.Cur_Code)]
            T-OSProdSummary.ClmOS[INT(Currency.Cur_Code)]
            T-OSProdSummary.FeeEval[INT(Currency.Cur_Code)]
            T-OSProdSummary.FeePaid[INT(Currency.Cur_Code)]
            T-OSProdSummary.FeeOS[INT(Currency.Cur_Code)]
            T-OSProdSummary.RcvPaid[INT(Currency.Cur_Code)]
            T-OSProdSummary.RcvOs[INT(Currency.Cur_Code)].
            LI_Nb = LI_Nb + 1.
    END.
    OUTPUT STREAM DataStream CLOSE.

    ASSIGN Li_NBR   = (IF LI_NBR = 0 THEN 1 ELSE LI_NBR)
           LI_Nb    = (IF LI_Nb  = 0 THEN 1 ELSE LI_Nb)
           cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9")) + "," + TRIM(STRING(LI_Nb,">>>>>>>>9")) 
           cORgXLS  = {&path_name} + "OSClaimsStat.xls"
           cXLSFile = SESSION:TEMP-DIRECTORY + "OSClaimsStat.xls"
           cXLSCaption     = "List Of Outstanding Claims Report"
           iXLSSetupSheet  = 4 
           iHideSheetsFrom = 3
           lXLSDelFiles    = NO
           hXLSParentHndl  = FRAME Main-Frame:HANDLE .
    RUN CreateExcel.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GeneralTotals Main-Frame 
PROCEDURE GeneralTotals :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
/*DEF VAR iTDirect   AS INT  NO-UNDO.
DEF VAR iTAccepted AS INT  NO-UNDO.
DEF VAR LL_NewPage AS LOG  NO-UNDO.

   ASSIGN LD_DClmEval = 0  LD_DFeeEval = 0  LD_DRcvEval = 0
          LD_DClmPaid = 0  LD_DFeePaid = 0  LD_DRcvPaid = 0
          LD_DClmOS   = 0  LD_DFeeOS   = 0  LD_DRcvOS   = 0  LD_DOSAmount = 0
          LD_AClmEval = 0  LD_AFeeEval = 0  LD_ARcvEval = 0
          LD_AClmPaid = 0  LD_AFeePaid = 0  LD_ARcvPaid = 0
          LD_AClmOS   = 0  LD_AFeeOS   = 0  LD_ARcvOS   = 0  LD_AOSAmount = 0
          iDirect     = 0  iAccepted   = 0.
          
   FOR EACH T-OSCLAIM NO-LOCK,
       EACH Product WHERE Product.Product = T-OSCLAIM.Product NO-LOCK
       BREAK BY T-OSCLAIM.Acc_Dest:
             RUN SetProgressBar(1).
       IF FIRST-OF(T-OSCLAIM.Acc_Dest) THEN DO:
           ASSIGN LD_AClmEval = 0  LD_AFeeEval = 0  LD_ARcvEval = 0
                  LD_AClmPaid = 0  LD_AFeePaid = 0  LD_ARcvPaid = 0
                  LD_AClmOS   = 0  LD_AFeeOS   = 0  LD_ARcvOS   = 0  
                  LD_AOSAmount = 0 iDirect     = 0  iAccepted   = 0.
       END.

       IF T-OSCLAIM.Src_of_Bus = "1" THEN
           ASSIGN iDirect  = iDirect  + T-OSCLAIM.NbrClaims
                  iTDirect = iTDirect + T-OSCLAIM.NbrClaims.
       ELSE
           IF T-OSCLAIM.Src_of_Bus = "2" THEN
               ASSIGN iAccepted  = iAccepted  + T-OSCLAIM.NbrClaims
                      iTAccepted = iTAccepted + T-OSCLAIM.NbrClaims.

       DO i = 1 TO 2:
           ASSIGN LD_DClmEval[i] = LD_DClmEval[i] + T-OSCLAIM.ClmEval[i]
                  LD_DClmPaid[i] = LD_DClmPaid[i] + T-OSCLAIM.ClmPaid[i]
                  LD_DClmOS  [i] = LD_DClmOS  [i] + T-OSCLAIM.ClmOS  [i]
                  LD_DFeeEval[i] = LD_DFeeEval[i] + T-OSCLAIM.FeeEval[i]
                  LD_DFeePaid[i] = LD_DFeePaid[i] + T-OSCLAIM.FeePaid[i]
                  LD_DFeeOS  [i] = LD_DFeeOS  [i] + T-OSCLAIM.FeeOS  [i]
                  LD_DRcvEval[i] = LD_DRcvEval[i] + T-OSCLAIM.RcvEval[i]
                  LD_DRcvPaid[i] = LD_DRcvPaid[i] + T-OSCLAIM.RcvPaid[i]
                  LD_DRcvOS  [i] = LD_DRcvOS  [i] + T-OSCLAIM.RcvOS  [i]
                  LD_AClmEval[i] = LD_AClmEval[i] + T-OSCLAIM.ClmEval[i]
                  LD_AClmPaid[i] = LD_AClmPaid[i] + T-OSCLAIM.ClmPaid[i]
                  LD_AClmOS  [i] = LD_AClmOS  [i] + T-OSCLAIM.ClmOS  [i]
                  LD_AFeeEval[i] = LD_AFeeEval[i] + T-OSCLAIM.FeeEval[i]
                  LD_AFeePaid[i] = LD_AFeePaid[i] + T-OSCLAIM.FeePaid[i]
                  LD_AFeeOS  [i] = LD_AFeeOS  [i] + T-OSCLAIM.FeeOS  [i]
                  LD_ARcvEval[i] = LD_ARcvEval[i] + T-OSCLAIM.RcvEval[i]
                  LD_ARcvPaid[i] = LD_ARcvPaid[i] + T-OSCLAIM.RcvPaid[i]
                  LD_ARcvOS  [i] = LD_ARcvOS  [i] + T-OSCLAIM.RcvOS  [i].
       END.

       ASSIGN LC_Work = ENTRY(INTEGER(T-OSCLAIM.Src_of_Bus),"Direct,Accepted,Total").

       DO i = 1 TO 2:
           FIND T-OSSummary WHERE T-OSSummary.Acc_Dest   = T-OSClaim.Acc_Dest
                              AND T-OSSummary.Product    = T-OSClaim.Product
                              AND T-OSSummary.Src_of_Bus = T-OSClaim.Src_of_Bus 
                              AND T-OSSummary.T-CCY      = (IF i = 1 THEN LC_CYCode[1] ELSE LC_CYCode[INTEGER(cCCur)])  NO-LOCK NO-ERROR.
           IF NOT AVAIL T-OSSummary THEN DO:
               CREATE T-OSSummary.
               ASSIGN T-OSSummary.Acc_Dest   = T-OSClaim.Acc_Dest  
                      T-OSSummary.Product    = T-OSClaim.Product   
                      T-OSSummary.Src_of_Bus = T-OSClaim.Src_of_Bus
                      T-OSSummary.T-Work     = LC_Work
                      T-OSSummary.NbrClaims  = T-OSCLAIM.NbrClaims 
                      T-OSSummary.T-CCY      = (IF i = 1 THEN LC_CYCode[1] ELSE LC_CYCode[INTEGER(cCCur)]) 
                      T-OSSummary.ClmEval[i] = T-OSCLAIM.ClmEval[i]
                      T-OSSummary.ClmOS[i]   = T-OSCLAIM.ClmOS[i]
                      T-OSSummary.FeeEval[i] = T-OSCLAIM.FeeEval[i]
                      T-OSSummary.FeeOS[i]   = T-OSCLAIM.FeeOS  [i]
                      T-OSSummary.T-ClmFee[i] = (T-OSCLAIM.ClmOS[i] + T-OSCLAIM.FeeOS[i])
                      T-OSSummary.RcvEval[i]  = T-OSCLAIM.RcvEval[i]  
                      T-OSSummary.RcvOS[i]    = T-OSCLAIM.RcvOS[i] .
           END.
           ELSE DO:         /*to remove */
               OUTPUT TO c:\ims\checkerrors.txt APPEND.
               MESSAGE "T-OSSummary already exists" T-OSClaim.Acc_Dest T-OSClaim.Product T-OSClaim.Src_of_Bus T-OSSummary.T-CCY.
               OUTPUT CLOSE.                           
           END.                                     
       END.
   END.
RETURN "".        */
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetClaimAmounts Main-Frame 
PROCEDURE GetClaimAmounts :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAM PD_Date AS DATE  NO-UNDO.

DEF VAR LD_PolCYRate        AS DEC   NO-UNDO.
DEF VAR LD_CCCYRate         AS DEC   NO-UNDO.
DEF VAR LI_NbrSettl         AS INT   NO-UNDO.

DO WITH FRAME Main-Frame:
    RUN SetProgressBar(1).
    ASSIGN LD_ClmEval = 0  LD_FeeEval = 0  LD_RcvEval = 0
           LD_ClmPaid = 0  LD_FeePaid = 0  LD_RcvPaid = 0
           LD_ClmOS   = 0  LD_FeeOS   = 0  LD_RcvOS   = 0  LI_NbrSettl = 0.

    FIND FIRST CLAIMDET WHERE CLAIMDET.ClaimSerNo = CLAIMS.ClaimSerNo
                          AND CLAIMDET.RecType    = "1"
                          AND CLAIMDET.RecDate   <= PD_Date NO-LOCK NO-ERROR.
    IF NOT AVAIL CLAIMDET THEN RETURN "ERROR".
    
    ASSIGN LD_ClmEval  [1] = CLAIMDET.FC_Amount  
           LD_FeeEval  [1] = CLAIMDET.FeesEval 
           LD_RcvEval  [1] = CLAIMDET.RecoveryEval.

    IF CLAIMS.Cur_Code = "01" THEN DO:
        ASSIGN LD_ClmEval  [2] = LD_ClmEval  [1]
               LD_FeeEval  [2] = LD_FeeEval  [1]
               LD_RcvEval  [2] = LD_RcvEval  [1].
    END.
    ELSE DO:
        RUN lib\GetCYRat.p (PD_Date, CLAIMS.Cur_Code, OUTPUT LD_PolCYRate).
        ASSIGN LD_ClmEval  [2] = ROUND(LD_ClmEval  [1] * LD_PolCYRate, iLCRound)
               LD_FeeEval  [2] = ROUND(LD_FeeEval  [1] * LD_PolCYRate, iLCRound)
               LD_RcvEval  [2] = ROUND(LD_RcvEval  [1] * LD_PolCYRate, iLCRound).
    END.

    IF cCCur = CLAIMS.Cur_Code THEN DO:
        ASSIGN LD_ClmEval  [3] = LD_ClmEval  [1]
               LD_FeeEval  [3] = LD_FeeEval  [1]
               LD_RcvEval  [3] = LD_RcvEval  [1].
    END.
    ELSE DO:
        RUN lib\GetCYRat.p (PD_Date, cCCur, OUTPUT LD_CCCYRate).
        ASSIGN LD_ClmEval  [3] = ROUND(LD_ClmEval  [2] / LD_CCCYRate, iCCRound)
               LD_FeeEval  [3] = ROUND(LD_FeeEval  [2] / LD_CCCYRate, iCCRound)
               LD_RcvEval  [3] = ROUND(LD_RcvEval  [2] / LD_CCCYRate, iCCRound).
    END.

    FOR EACH CLAIMDET WHERE CLAIMDET.ClaimSerNo = CLAIMS.ClaimSerNo
                        AND CLAIMDET.RecDate   <= PD_Date 
                        AND CLAIMDET.RecType    > "1" NO-LOCK:
        RUN SetProgressBar(1).
        LI_NbrSettl = LI_NbrSettl + 1.
        CASE CLAIMDET.RecType:
            WHEN "2" THEN DO:           /* Expert Fees */
                ASSIGN LD_FeePaid[1] = LD_FeePaid[1] + CLAIMDET.FC_Amount
                       LD_FeePaid[2] = LD_FeePaid[2] + CLAIMDET.LC_Amount 
                       LD_FeePaid[3] = LD_FeePaid[3] + CLAIMDET.CC_Amount.
            END.
            WHEN "3" THEN DO:           /* Legal  Fees */
                ASSIGN LD_FeePaid[1] = LD_FeePaid[1] + CLAIMDET.FC_Amount
                       LD_FeePaid[2] = LD_FeePaid[2] + CLAIMDET.LC_Amount 
                       LD_FeePaid[3] = LD_FeePaid[3] + CLAIMDET.CC_Amount.
            END.
            WHEN "4" THEN DO:           /* Settlements */
                ASSIGN LD_ClmPaid[1] = LD_ClmPaid[1] + CLAIMDET.FC_Amount
                       LD_ClmPaid[2] = LD_ClmPaid[2] + CLAIMDET.LC_Amount 
                       LD_ClmPaid[3] = LD_ClmPaid[3] + CLAIMDET.CC_Amount.
            END.
            WHEN "5" THEN DO:           /* Recoveries  */
                ASSIGN LD_RcvPaid[1] = LD_RcvPaid[1] + CLAIMDET.FC_Amount
                       LD_RcvPaid[2] = LD_RcvPaid[2] + CLAIMDET.LC_Amount 
                       LD_RcvPaid[3] = LD_RcvPaid[3] + CLAIMDET.CC_Amount.
            END.
       END CASE.
    END.

    DO i = 1 TO 3:
        RUN SetProgressBar(1).
        ASSIGN LD_ClmOS [i] = LD_ClmEval [i] - LD_ClmPaid [i]
               LD_FeeOS [i] = LD_FeeEval [i] - LD_FeePaid [i]
               LD_RcvOS [i] = LD_RcvEval [i] - LD_RcvPaid [i].
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadCYRates Main-Frame 
PROCEDURE LoadCYRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
ASSIGN LD_CYRate = 0
       LC_CYCode = "".

FOR EACH CURRENCY NO-LOCK:
    ASSIGN i = INTEGER(CURRENCY.Cur_Code)
           LC_CYCode[i] = CURRENCY.Cur_Short.
    IF i > 1 THEN 
        RUN lib\GetCYRat.p (TODAY, CURRENCY.Cur_Code, OUTPUT LD_Work).
    ELSE
        ASSIGN iLCRound = CURRENCY.Nbr_Dec
               LD_Work  = 1.
    ASSIGN LD_CYRate[i] = LD_Work.
END.

FIND FIRST SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
IF NOT AVAIL SYSENV THEN RETURN "ERROR".

FIND CURRENCY WHERE CURRENCY.Cur_Code = SYSENV.Budget_Cur NO-LOCK NO-ERROR.
IF NOT AVAILABLE CURRENCY THEN RETURN "ERROR".

ASSIGN cCCur    = SYSENV.Budget_Cur
       iCCur    = INTEGER(SYSENV.Budget_Cur)
       iCCRound = CURRENCY.Nbr_Dec.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintOSClaims Main-Frame 
PROCEDURE PrintOSClaims :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR j              AS INT  NO-UNDO.
DEF VAR ld_Xs          AS DEC  NO-UNDO.
DEF VAR ld_Od          AS DEC  NO-UNDO.
DEF VAR Ld_Tp          AS DEC  NO-UNDO.
DEF VAR Ld_TotOD       AS DEC  NO-UNDO.
DEF VAR Ld_TotTp       AS DEC  NO-UNDO.
DEF VAR ld_TotRecov    AS DEC  NO-UNDO.
DEF VAR ld_Totxs       AS DEC  NO-UNDO.
DEF VAR Ld_TotPaid     AS DEC  NO-UNDO.
DEF VAR ld_TotRes1     AS DEC  NO-UNDO.
DEF VAR ld_TotRes2     AS DEC  NO-UNDO. /*Total Reserve*/
DEF VAR LC_Labels      AS CHAR NO-UNDO.
DEF VAR LC_Tot         AS CHAR NO-UNDO.   
DEF VAR LC_ClmStatus   AS CHAR NO-UNDO.
DEF VAR Ld_TotalClmAmt AS DEC  NO-UNDO.
DEF VAR Ld_PaidAmt     AS DEC  NO-UNDO.
DEF VAR Ld_RecovAmt    AS DEC  NO-UNDO.
DEF VAR ld_OsRecov     AS DEC  NO-UNDO.
DEF VAR Ld_OsClmAmt    AS DEC  NO-UNDO.
DEF VAR ld_PinAmt      AS DEC  NO-UNDO.
DEF VAR LC_Deductible  AS CHAR NO-UNDO.
DEF VAR LC_Expert      AS CHAR NO-UNDO.

ASSIGN LC_Deductible = {&Item-Ded} + "," + {&Item-SpDed} .
       LC_Expert     = {&Item-XP} + "," + {&Item-Leg}.

DO WITH FRAME MAIN-FRAME:
    IF LL_PrintAll THEN DO:
        ASSIGN LC_ProdList = SUBSTR(LC_ProdList,5). /*To remove first entry which is All*/
        MESSAGE "Print All Motor Products O/S Claims Bordereaux?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
            UPDATE LL_Work.
    END.
    ELSE DO:
        ASSIGN LC_ProdList = Cb-Product:SCREEN-VALUE.
        MESSAGE "Print " LC_ProdList " O/S Claims Bordereau?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
            UPDATE LL_Work.
    END.
    
    IF NOT LL_Work THEN RETURN "ERROR".
    RUN SetProgressBar(0).
    
    FOR EACH T-OSCLAIM:
        RUN SetProgressBar(1).
        DELETE T-OSCLAIM.
    END.                      
    
    FOR EACH T-OSDetail:  
        RUN SetProgressBar(1).
        DELETE T-OSDetail.
    END.                      
    
    FOR EACH T-OSProdSummary:
        RUN SetProgressBar(1).
        DELETE T-OSProdSummary.
    END.                      
              
    DO j = 1 TO NUM-ENTRIES(LC_ProdList):
        RUN SetProgressBar(1).
        FOR EACH Product  WHERE Product.Product   = ENTRY(j,LC_ProdList) NO-LOCK,
            EACH Claims   WHERE Claims.Product    = Product.Product NO-LOCK,
            EACH Polcom   WHERE Polcom.Pol_SerNo  = Claims.Pol_SerNo NO-LOCK,
            EACH Currency WHERE Currency.Cur_Code = Claims.Cur_Code NO-LOCK
            BREAK BY CLAIMS.Product
                  BY CLAIMS.ClaimYear 
                  BY CLAIMS.ClaimNo:
            RUN SetProgressBar(1).
            IF FIRST-OF(Claims.Product) THEN DO:
                ASSIGN LD_DClmEval = 0  LD_DFeeEval = 0  LD_DRcvEval = 0
                       LD_DClmPaid = 0  LD_DFeePaid = 0  LD_DRcvPaid = 0
                       LD_DClmOS   = 0  LD_DFeeOS   = 0  LD_DRcvOS   = 0  LD_DOSAmount = 0
                       LD_AClmEval = 0  LD_AFeeEval = 0  LD_ARcvEval = 0
                       LD_AClmPaid = 0  LD_AFeePaid = 0  LD_ARcvPaid = 0
                       LD_AClmOS   = 0  LD_AFeeOS   = 0  LD_ARcvOS   = 0  LD_AOSAmount = 0
                       iDirect     = 0  iAccepted   = 0.
                DO i = 1 TO 3:
                    RUN SetProgressBar(1).
                    CREATE T-OSCLAIM.
                    ASSIGN T-OSCLAIM.Acc_Dest   = CLAIMS.Product
                           T-OSCLAIM.Product    = CLAIMS.Product
                           T-OSCLAIM.Src_of_Bus = STRING(i, "9").
                END.
            END. /*first of*/

            RUN GetClaimAmounts (LD_To).   

            IF RETURN-VALUE = "" THEN DO:
                DO i = 1 TO 3:
                    ASSIGN LD_OSAmount[i] = LD_ClmOS[i] + LD_FeeOS[i]. 
                END.

                IF CLAIMS.Src_of_Bus = "0" THEN DO:
                    ASSIGN iDirect   = iDirect + 1
                           LC_Ceding = ""
                           LI_InsPIN = (IF CLAIMS.PIN > 0 THEN CLAIMS.PIN ELSE POLCOM.PIN).
                    FIND PERSONS WHERE PERSONS.PIN = LI_InsPIN NO-LOCK NO-ERROR.
                    IF NOT AVAIL PERSONS THEN LC_Insured = "** Error **".
                    ELSE DO:
                        IF PERSONS.Gender = "M" OR PERSONS.Gender = "F" THEN
                            LC_Insured = PERSONS.Family + "," + PERSONS.FirstName.
                        ELSE
                            LC_Insured = PERSONS.FirstName.
                    END.

                    DO i = 1 TO 3:
                        RUN SetProgressBar(1).
                        ASSIGN LD_DClmEval [i] = LD_DClmEval [i] + LD_ClmEval [i]
                               LD_DFeeEval [i] = LD_DFeeEval [i] + LD_FeeEval [i]
                               LD_DRcvEval [i] = LD_DRcvEval [i] + LD_RcvEval [i]
                               LD_DClmPaid [i] = LD_DClmPaid [i] + LD_ClmPaid [i]
                               LD_DFeePaid [i] = LD_DFeePaid [i] + LD_FeePaid [i]
                               LD_DRcvPaid [i] = LD_DRcvPaid [i] + LD_RcvPaid [i]
                               LD_DClmOS   [i] = LD_DClmOS   [i] + LD_ClmOS   [i]
                               LD_DFeeOS   [i] = LD_DFeeOS   [i] + LD_FeeOS   [i]
                               LD_DRcvOS   [i] = LD_DRcvOS   [i] + LD_RcvOS   [i].
                    END.
                END.
                ELSE DO:
                    FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
                    ASSIGN iAccepted = iAccepted + 1
                           LC_Ceding = (IF AVAIL PERSONS THEN PERSONS.Maiden ELSE "*Error*").
                    RUN lib\GetPName.p(POLCOM.InsPIN, NO, OUTPUT LC_Insured).

                    DO i = 1 TO 3:
                        RUN SetProgressBar(1).
                        ASSIGN LD_AClmEval [i] = LD_AClmEval [i] + LD_ClmEval [i]
                               LD_AFeeEval [i] = LD_AFeeEval [i] + LD_FeeEval [i]
                               LD_ARcvEval [i] = LD_ARcvEval [i] + LD_RcvEval [i]
                               LD_AClmPaid [i] = LD_AClmPaid [i] + LD_ClmPaid [i]
                               LD_AFeePaid [i] = LD_AFeePaid [i] + LD_FeePaid [i]
                               LD_ARcvPaid [i] = LD_ARcvPaid [i] + LD_RcvPaid [i]
                               LD_AClmOS   [i] = LD_AClmOS   [i] + LD_ClmOS   [i]
                               LD_AFeeOS   [i] = LD_AFeeOS   [i] + LD_FeeOS   [i]
                               LD_ARcvOS   [i] = LD_ARcvOS   [i] + LD_RcvOS   [i].
                    END.
                END.

                LC_Insured = (IF LC_Ceding <> "" THEN ("<" + LC_Ceding + ">") ELSE "") +  LC_Insured.
                CASE Claims.ClaimStatus:
                    WHEN "1" THEN ASSIGN LC_ClmStatus = "Pending".
                    WHEN "2" THEN ASSIGN LC_ClmStatus = "Settled".
                    WHEN "3" THEN ASSIGN LC_ClmStatus = "Closed".
                END CASE.
                /*new*/
                ASSIGN Ld_PinAmt      = 0 
                       Ld_TotalClmAmt = LD_ClmEval[1] + LD_FeeEval[1]
                       Ld_PaidAmt     = LD_ClmPaid[1] + LD_FeePaid[1] 
                       Ld_OsClmAmt    = LD_OSAmount[1]
                       Ld_RecovAmt    = LD_RcvPaid[1]             
                       Ld_OsRecov     = LD_RcvOS[1]               .
                    
                IF Li_Pin <> 0  THEN DO :
                    FIND FIRST Claimdet WHERE Claimdet.ClaimSerno = Claims.ClaimSerno 
                                          AND Claimdet.RecType    = "1"
                                          AND Claimdet.RecDate   <= Ld_To NO-LOCK NO-ERROR.
                    IF NOT AVAIL Claimdet  THEN RETURN "Error".
                    FOR EACH ClaimItemTrn WHERE ClaimItemTrn.ClaimSerno = Claims.ClaimSerno 
                                            AND ClaimItemTrn.ClaimSeq   = Claimdet.ClaimSeq 
                                            AND ClaimItemTrn.Pin        = Li_Pin NO-LOCK :
                        IF LOOKUP(ClaimItemTrn.ITEM,LC_Deductible + "," + LC_Expert ) > 0 THEN NEXT.
                        ASSIGN Ld_PinAmt = Ld_PinAmt + ClaimItemTrn.ClaimEval   .
                    END.
                    IF ld_pinAmt = 0  THEN NEXT.
                    ASSIGN Ld_TotalClmAmt = ld_pinAmt
                           Ld_PaidAmt     =   0 
                           Ld_OsClmAmt    =   0 
                           Ld_RecovAmt    =   0
                           Ld_OsRecov     =   0.
                    FOR EACH Claimdet WHERE ClaimDet.ClaimSerno = Claims.ClaimSerno 
                                        AND Claimdet.RecType    = "4"
                                        AND Claimdet.Pin        = Li_Pin 
                                        AND Claimdet.RecDate    <= Ld_To NO-LOCK :
                        Ld_PaidAmt =  Ld_PaidAmt  + Claimdet.Fc_Amount.
                    END.
                    ASSIGN Ld_OsClmAmt = Ld_TotalClmAmt - Ld_PaidAmt.
                    

                END.
                /*new*/
                IF (LD_OSAmount[1] <> 0 OR LD_RcvOS[1] <> 0) THEN DO:
                    FIND T-OSDetail WHERE T-OSDetail.T-ClmSerNo = Claims.ClaimSerNo NO-LOCK NO-ERROR.
                    IF NOT AVAIL T-OSDetail THEN DO:
                        RUN SetProgressBar(1).
                        CREATE T-OSDetail.
                        ASSIGN T-OSDetail.T-ClmSerNo     = Claims.ClaimSerNo
                               T-OSDetail.T-ClaimNo      = Claims.Sub_Journal + "/" + STRING(Claims.ClaimYear,"9999") + "/" + TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) 
                               T-OSDetail.T-Old          = STRING(POLCOM.OldSystem)
                               T-OSDetail.T-PolicyNo     = CLAIMS.Product + "/" + TRIM(STRING(CLAIMS.Policy_No,">>>>>>>9")) 
                               T-OSDetail.T-DateOccured  = CLAIMS.DateOccured  
                               T-OSDetail.T-Cur_Short    = CURRENCY.Cur_Short 
                               T-OSDetail.T-TotalClmAmt  = Ld_TotalClmAmt 
                               T-OSDetail.T-PaidAmt      = Ld_PaidAmt
                               T-OSDetail.T-OSClmAmt     = Ld_OSClmAmt
                               T-OSDetail.T-RecovAmt     = Ld_RecovAmt
                               T-OSDetail.T-OSRecov      = Ld_OsRecov 
                               T-OSDetail.T-Insured      = LC_Insured  
                               T-OSDetail.T-Status       = LC_ClmStatus  .
                    END. /*not avail T-OSDEtail*/
                    ELSE DO:
                        RUN SetProgressBar(1).
                        OUTPUT TO c:\ims\checkerrors.txt APPEND.
                        MESSAGE "T-OSDetail already exists" Claims.ClaimSerNo.
                        OUTPUT CLOSE.
                    END.
                END.
            END.

            IF LAST-OF(CLAIMS.Product) THEN DO:
                RUN SetProgressBar(1).
                RUN ProductTotals.
            END.
        END. /*for each */
    END. /*End Do*/

    ASSIGN LC_Deductible = {&Item-Ded} + "," + {&ITEM-SPDED} 
           LC_XPert      = {&Item-XP} + "," + {&Item-Leg} .
    
    FOR EACH T-OsDetail ,
        EACH Claims WHERE Claims.ClaimSerno = T-OSDetail.T-ClmSerNo  NO-LOCK  :
        ASSIGN Ld_Xs = 0 
               Ld_Od = 0 
               Ld_Tp = 0.
        FIND FIRST Claimdet WHERE Claimdet.ClaimSerno = Claims.ClaimSerno 
                              AND Claimdet.RecType    = "1"
                              AND Claimdet.RecDate   <= Ld_To NO-LOCK NO-ERROR.
        IF NOT AVAIL Claimdet  THEN RETURN "Error".
        FOR EACH ClaimItemTrn WHERE ClaimItemTrn.ClaimSerno = Claims.ClaimSerno 
                                AND ClaimItemTrn.ClaimSeq   = Claimdet.ClaimSeq NO-LOCK ,
            EACH ClmDetails WHERE ClmDetails.ClaimSerno     = Claims.ClaimSerno 
                              AND ClmDetails.ClaimantType   = ClaimItemTrn.ClaimantType 
                              AND ClmDetails.ClaimantNo     = ClaimItemTrn.ClaimantNo NO-LOCK :
            IF LOOKUP(ClaimItemTrn.ITEM,LC_Xpert)> 0 THEN NEXT.
            IF LOOKUP(ClaimItemTrn.ITEM,LC_Deductible) > 0  THEN DO:
               ASSIGN Ld_Xs = Ld_Xs + abs(ClaimItemTrn.ClaimEval).
            END.
            ELSE DO :
               IF (ClmDetails.ClaimantType = "V" AND ClmDetails.ClaimantNo = 1 )
                   OR( ClmDetails.ClaimantType = "T" AND ClmDetails.IsPassenger) THEN DO :
                   ASSIGN Ld_Od = Ld_OD + ClaimItemTrn.ClaimEval .
               END.
               ELSE 
                  ASSIGN Ld_Tp = Ld_Tp + ClaimItemTrn.ClaimEval .  
            END.

        END.
        ASSIGN T-OsDetail.T-Seq    = Claimdet.ClaimSeq
               T-OsDetail.T-OD     = Ld_OD
               T-OsDetail.T-Tp     = Ld_Tp 
               T-OsDetail.T-Xs     = Ld_Xs
               T-OsDetail.NetOs    = Ld_Od + Ld_Tp - Ld_Xs - T-OSDetail.T-RecovAmt
               Ld_TotOD            = Ld_TotOD     + T-OsDetail.T-OD   
               Ld_TotTp            = Ld_TotTp     + T-OsDetail.T-Tp   
               ld_TotRecov         = ld_TotRecov  + T-OSDetail.T-RecovAmt
               ld_Totxs            = ld_Totxs     + T-OsDetail.T-Xs   
               Ld_TotPaid          = Ld_TotPaid   + T-OSDetail.T-PaidAmt .
    END.
    ASSIGN Ld_TotRes1 = Ld_TotOd + Ld_TotTp
           Ld_TotRes2 = Ld_TotRes1 - Ld_TotRecov - Ld_TotXs - Ld_totPaid
           LC_Labels = ",O.D.Reserve,T.P.Reserve,Total Reserve,Less Excess,Less Recovery,Less Paid,Total Reserve " 
           LC_Tot   = "" + "," + STRING(Ld_TotOd) + "," + STRING(Ld_TotTp ) + "," +  STRING(Ld_Totres1) + "," + STRING(Ld_TotXs ) + "," + STRING(ld_TotRecov)
                    + "," + STRING(Ld_TotPaid) + "," + STRING(Ld_TotRes2) .
    DO J = 1 TO NUM-ENTRIES(LC_Labels):
        CREATE t-totals.
        ASSIGN T-Totals.T-LABEL = ENTRY(J,LC_Labels)
               T-Totals.Amt     = DEC(ENTRY(J,LC_Tot)) 
               T-Totals.SEq     = j .              
    END.
END. 
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintPaidClaims Main-Frame 
PROCEDURE PrintPaidClaims :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_JrnList    AS CHAR  NO-UNDO.
DEF VAR LC_TrnType    AS CHAR  NO-UNDO.
DEF VAR LC_Claimant   AS CHAR  NO-UNDO. 
DEF VAR LI_NbrPrinted AS INT   NO-UNDO.
DEF VAR LD_PolCYRate  AS DEC   NO-UNDO.
DEF VAR LD_CCCYRate   AS DEC   NO-UNDO.
DEF VAR LL_NewPage    AS LOG   NO-UNDO.
DEF VAR LC_InsClaim   AS CHAR  NO-UNDO.
DEF VAR LC_Holder     AS CHAR  NO-UNDO.
DEF VAR LC_HCPName    AS CHAR  NO-UNDO.
DEF VAR LI_HCPName    AS INT   NO-UNDO.

DO WITH FRAME Main-Frame:
    ASSIGN LL_Work    = NO
           LC_JrnList = ""
           LD_To LD_From.
    
    IF LL_PrintAll THEN DO:
        ASSIGN LC_ProdList = SUBSTR(LC_ProdList,5). 
        MESSAGE "Printing All Motor Products paid claims Bordereaux?" SKIP(1)
                "From:" STRING(LD_From,"99/99/9999") " to:" STRING(LD_To,"99/99/9999") SKIP(1)
                "         Would you like to Proceed?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
            UPDATE LL_Work.
    END.
    ELSE DO:
        ASSIGN LC_ProdList = Cb-Product:SCREEN-VALUE.
        MESSAGE "Print " LC_ProdList " paid Claims ?" SKIP(1)
                "From:" STRING(LD_From,"99/99/9999") " to:" STRING(LD_To,"99/99/9999") SKIP(1)
                "Would you like to Proceed?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
            UPDATE LL_Work.
    END.

    IF NOT LL_Work THEN RETURN "ERROR".
    RUN SetProgressBar(0).

    FOR EACH T-OSCLAIM:
        RUN SetProgressBar(1).
        DELETE T-OSCLAIM.
    END.

    FOR EACH T-OSProdSummary:
        RUN SetProgressBar(1).
        DELETE T-OSProdSummary.
    END.

    FOR EACH T-OSDetail:
        RUN SetProgressBar(1).
        DELETE T-OSDetail.
    END.
        
    FOR EACH CLAIMDET WHERE CLAIMDET.RecDate >= LD_From
                       AND  CLAIMDET.RecDate <= LD_To
                       AND  LOOKUP(CLAIMDET.RecType,LC_TrnList) > 0 NO-LOCK, /*rec type can be 2 or 3 or 4*/
        EACH CLAIMS   WHERE CLAIMS.ClaimSerNo = CLAIMDET.ClaimSerNo
                        AND LOOKUP(CLAIMS.Product, LC_ProdList) > 0 NO-LOCK,
        EACH POLCOM   WHERE POLCOM.Pol_SerNo  = CLAIMS.Pol_SerNo NO-LOCK,
        EACH Product  WHERE Product.Product   = Polcom.Product NO-LOCK,
        EACH CURRENCY WHERE CURRENCY.Cur_Code = CLAIMS.Cur_Code NO-LOCK
        BREAK BY CLAIMS.Product
              BY CLAIMDET.RecDate: 
        RUN SetProgressBar(1).
        
        IF li_Pin <> 0 AND Li_Pin <> Claimdet.Pin  THEN NEXT.
        
        IF FIRST-OF(CLAIMS.Product) THEN DO:
            ASSIGN LD_DClmEval = 0  LD_DFeeEval = 0  LD_DRcvEval = 0
                   LD_DClmPaid = 0  LD_DFeePaid = 0  LD_DRcvPaid = 0
                   LD_DClmOS   = 0  LD_DFeeOS   = 0  LD_DRcvOS   = 0  LD_DOSAmount = 0
                   LD_AClmEval = 0  LD_AFeeEval = 0  LD_ARcvEval = 0
                   LD_AClmPaid = 0  LD_AFeePaid = 0  LD_ARcvPaid = 0
                   LD_AClmOS   = 0  LD_AFeeOS   = 0  LD_ARcvOS   = 0  LD_AOSAmount = 0
                   iDirect     = 0  iAccepted   = 0  LI_NbrPrinted = 0.
            
            DO i = 1 TO 3:
                RUN SetProgressBar(1).
                CREATE T-OSCLAIM.
                ASSIGN T-OSCLAIM.Acc_Dest   = CLAIMS.Product
                       T-OSCLAIM.Product    = CLAIMS.Product
                       T-OSCLAIM.Src_of_Bus = STRING(i, "9").
           END.
        END.     /*first of */
        
        ASSIGN LC_TrnType = ENTRY(INTEGER(CLAIMDET.RecType), "E/,X/,L/,S/,R/") + /*to send to excel*/
                            TRIM(STRING(CLAIMDET.ClaimSerial,">>>>>>>>9")) + "-"
                            + "S" + TRIM(STRING(CLAIMDET.ClaimSeq, ">>>9")) +
                            (IF CLAIMDET.CANCELLED THEN ("/" + STRING(CLAIMDET.Cancelled,"K#") + TRIM(STRING(CLAIMDET.CancelSerial, ">>>>>>>>>"))) ELSE "").

        RUN CheckPayment.
        ASSIGN LC_Claimant = CLAIMDET.ClaimantName.

        CASE CLAIMDET.RecType:
            WHEN "2" OR WHEN "3" THEN DO:      /* "Expert Fees */    /* Legal Fees */
                ASSIGN LD_ClmEval = 0
                       LD_FeeEval = 0
                       LD_RcvEval = 0
                       LD_FeePaid  [1] = CLAIMDET.FC_Amount
                       LD_FeePaid  [2] = CLAIMDET.LC_Amount
                       LD_FeePaid  [3] = CLAIMDET.CC_Amount
                       LD_ClmPaid = 0
                       LD_RcvPaid = 0.
            END.
            WHEN "4" THEN DO:      /* Settlement */
                ASSIGN LD_ClmEval = 0
                       LD_FeeEval = 0
                       LD_RcvEval = 0
                       LD_FeePaid = 0
                       LD_ClmPaid  [1] = CLAIMDET.FC_Amount
                       LD_ClmPaid  [2] = CLAIMDET.LC_Amount
                       LD_ClmPaid  [3] = CLAIMDET.CC_Amount
                       LD_RcvPaid = 0.
            END.
        END CASE.
        
        DO i = 1 TO 3:
            RUN SetProgressBar(1).
            ASSIGN LD_OSAmount[i] = LD_ClmOS[i] + LD_FeeOS[i]. 
        END.

        IF CLAIMS.Src_of_Bus = "0" THEN DO:
            ASSIGN iDirect   = iDirect + 1
                   LC_Ceding = ""
                   LI_InsPIN = (IF CLAIMS.PIN > 0 THEN CLAIMS.PIN ELSE POLCOM.PIN).
            FIND PERSONS WHERE PERSONS.PIN = LI_InsPIN NO-LOCK NO-ERROR.
            IF NOT AVAILABLE PERSONS THEN
                LC_Insured = "** Error **".
            ELSE DO:
                IF PERSONS.Gender = "M" OR PERSONS.Gender = "F" THEN
                    LC_Insured = PERSONS.Family + "," + PERSONS.FirstName.
                ELSE
                    LC_Insured = PERSONS.FirstName.
            END.
            DO i = 1 TO 3:
                RUN SetProgressBar(1).
                ASSIGN LD_DClmEval [i] = LD_DClmEval [i] + LD_ClmEval [i]
                       LD_DFeeEval [i] = LD_DFeeEval [i] + LD_FeeEval [i]
                       LD_DRcvEval [i] = LD_DRcvEval [i] + LD_RcvEval [i]
                       LD_DClmPaid [i] = LD_DClmPaid [i] + LD_ClmPaid [i]
                       LD_DFeePaid [i] = LD_DFeePaid [i] + LD_FeePaid [i]
                       LD_DRcvPaid [i] = LD_DRcvPaid [i] + LD_RcvPaid [i]
                       LD_DClmOS   [i] = LD_DClmOS   [i] + LD_ClmOS   [i]
                       LD_DFeeOS   [i] = LD_DFeeOS   [i] + LD_FeeOS   [i]
                       LD_DRcvOS   [i] = LD_DRcvOS   [i] + LD_RcvOS   [i].
            END.
        END.   /*src of bus 0*/
        ELSE DO:
            FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
            ASSIGN iAccepted = iAccepted + 1
                   LC_Ceding = (IF AVAILABLE PERSONS THEN PERSONS.Maiden ELSE "*Error*").
            RUN lib\GetPName.p(POLCOM.InsPIN, no, OUTPUT LC_Insured).
            DO i = 1 TO 3:
                RUN SetProgressBar(1).
                ASSIGN LD_AClmEval [i] = LD_AClmEval [i] + LD_ClmEval [i]
                       LD_AFeeEval [i] = LD_AFeeEval [i] + LD_FeeEval [i]
                       LD_ARcvEval [i] = LD_ARcvEval [i] + LD_RcvEval [i]
                       LD_AClmPaid [i] = LD_AClmPaid [i] + LD_ClmPaid [i]
                       LD_AFeePaid [i] = LD_AFeePaid [i] + LD_FeePaid [i]
                       LD_ARcvPaid [i] = LD_ARcvPaid [i] + LD_RcvPaid [i]
                       LD_AClmOS   [i] = LD_AClmOS   [i] + LD_ClmOS   [i]
                       LD_AFeeOS   [i] = LD_AFeeOS   [i] + LD_FeeOS   [i]
                       LD_ARcvOS   [i] = LD_ARcvOS   [i] + LD_RcvOS   [i].
            END.
        END.

        ASSIGN LC_Insured  = (IF LC_Ceding <> "" THEN ("<" + LC_Ceding + ">") ELSE "") + LC_Insured
               LC_InsClaim = "I/" + LC_Insured + (IF LC_Claimant = "" THEN "" ELSE " C/" + LC_Claimant).

        FIND T-OSDetail WHERE T-OSDetail.T-ClmSerNo = Claims.ClaimSerNo
                          AND T-OSDetail.T-Seq      = ClaimDet.claimseq NO-LOCK NO-ERROR.
        IF NOT AVAIL T-OSDetail THEN DO: 
            RUN SetProgressBar(1).
            FIND Persons WHERE Persons.Pin = ClaimDet.Pin NO-LOCK NO-ERROR.
            IF NOT AVAIL Persons THEN RETURN "Error".
            CREATE T-OSDetail.
            ASSIGN T-OSDetail.T-ClmSerNo     = Claims.ClaimSerNo
                   T-OSDetail.T-Seq          = ClaimDet.ClaimSeq 
                   T-OSDetail.T-DateOccured  = ClaimDet.Recdate /*trans date*/
                   T-OSDetail.T-Old          = LC_TrnType /* transaction*/
                   T-OSDetail.T-ClaimNo      = Claims.Sub_Journal + "/" + STRING(Claims.ClaimYear,"9999") + "/" + TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) 
                   T-OSDetail.T-PolicyNo     = CLAIMS.Product + "/" + TRIM(STRING(CLAIMS.Policy_No,">>>>>>>9")) 
                   T-OSDetail.T-Status       = LC_UnpStatus
                   T-OSDetail.T-TotalClmAmt  = ClaimDet.FC_Amount /* Transaction AMount*/
                   T-OSDetail.T-Cur_Short    = CURRENCY.Cur_Short 
                   T-OSDetail.T-Insured      = LC_Insclaim
                   T-OSDetail.T-Pin          = ClaimDet.Pin
                   T-OSDetail.T-Name         = {Incl\FullName.i}
                   T-OSDetail.T-Occ          = Claims.DateOccured.
                
        END. /*not avail T-OSDEtail*/
        ELSE DO:
            RUN SetProgressBar(1).
            OUTPUT TO c:\ims\checkerrors.txt APPEND.
            MESSAGE "T-OSDetail already exists" Claims.ClaimSerNo.
            OUTPUT CLOSE.
        END.   
        
        IF LAST-OF(CLAIMS.Product) THEN DO:
            RUN SetProgressBar(1).
            RUN ProductTotals.
        END.                
    END. /*For each */ 

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintPaidExcel Main-Frame 
PROCEDURE PrintPaidExcel :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_FileName     AS CHAR NO-UNDO.
DEF VAR LI_NBR          AS INT  NO-UNDO. /*Nbr records in details sheet*/
DEF VAR LI_NB           AS INT  NO-UNDO. /*Nbr records in summary sheet*/

DO WITH FRAME Main-Frame: 

    /*Header*/
    ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "PaidClaimsHdr.TXT"
           cSheetsList   = LC_FileName
           cDestSheetCol = "E" 
           cXLSNRec      = "1".
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    EXPORT STREAM DataStream DELIMITER ","
        GC_CoName
        GC_UserID
        "D" + STRING(TODAY,"99/99/9999")
        "T" + STRING(Time, "HH:MM").
    OUTPUT STREAM DataStream CLOSE.

    /*Details sheet records*/
    ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "PDetailsRec.TXT"
           cSheetsList   = cSheetsList + "," + LC_FileName
           cDestSheetCol = cDestSheetCol + ",M"     
           LI_Nbr = 0.
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    FOR EACH T-OSDetail NO-LOCK :
        EXPORT STREAM DataStream DELIMITER ","
            STRING(T-OSDetail.T-DateOccured,"99/99/9999")
            T-OSDetail.T-Old
            T-OSDetail.T-ClaimNo
            T-OSDetail.T-PolicyNo
            T-OSDetail.T-Status
            T-OSDetail.T-TotalClmAmt
            T-OSDetail.T-Cur_Short
            T-OSDetail.T-Insured 
            T-OSDetail.T-Pin
            T-OSDetail.T-Name
            T-OSDetail.T-Occ.
    Li_Nbr = Li_Nbr + 1 .
    END.
    OUTPUT STREAM DataStream CLOSE.

    /*Summary Sheet Records*/
    ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "PSummaryRec.TXT"
           LI_NB = 0
           cSheetsList   = cSheetsList + "," + LC_FileName
           cDestSheetCol = cDestSheetCol + ",M".            
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    FOR EACH T-OSProdSummary NO-LOCK :
        FIND Currency WHERE Currency.Cur_Short = T-OSProdSummary.T-CCY NO-LOCK NO-ERROR.
        IF NOT AVAIL Currency THEN RETURN "Error".

        EXPORT STREAM DataStream DELIMITER ","
            T-OSProdSummary.T-Work
            T-OSProdSummary.NbrClaims
            T-OSProdSummary.T-CCY
            T-OSProdSummary.ClmEval[INT(Currency.Cur_Code)]
            T-OSProdSummary.ClmPaid[INT(Currency.Cur_Code)]
            T-OSProdSummary.FeeEval[INT(Currency.Cur_Code)]
            T-OSProdSummary.FeePaid[INT(Currency.Cur_Code)]
            T-OSProdSummary.RcvEval[INT(Currency.Cur_Code)]
            T-OSProdSummary.RcvPaid[INT(Currency.Cur_Code)].
        LI_Nb = LI_Nb + 1.
    END.
    OUTPUT STREAM DataStream CLOSE.

    ASSIGN Li_NBR = (IF LI_NBR = 0 THEN 1 ELSE LI_NBR)
           LI_Nb  = (IF LI_Nb  = 0 THEN 1 ELSE LI_Nb)
           cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9")) + "," + TRIM(STRING(LI_Nb,">>>>>>>>9")) 
           cORgXLS  = {&path_name} + "PaidClaims.xls"
           cXLSFile = SESSION:TEMP-DIRECTORY + "PaidClaims.xls"
           cXLSCaption = "List Of Paid Claims Report"
           iXLSSetupSheet = 4 
           iHideSheetsFrom = 3
           lXLSDelFiles = NO
           hXLSParentHndl = FRAME Main-frame:HANDLE .
    RUN CreateExcel.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintRO Main-Frame 
PROCEDURE PrintRO :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*Print Repair Order*/

DEF VAR Li_Pin     AS INT  NO-UNDO.
DEF VAR LC_VehType AS CHAR NO-UNDO.
DEF VAR Li_DedPin  AS INT  NO-UNDO.
DEF VAR LC_Model   AS CHAR NO-UNDO.
DEF VAR LC_Type    AS CHAR NO-UNDO.
DEF VAR i          AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    FOR EACH T-OsDetail ,
        EACH Claims   WHERE Claims.ClaimSerno   = T-OSDetail.T-ClmSerNo  NO-LOCK ,
        /*EACH Claimdet WHERE Claimdet.ClaimSerno = Claims.ClaimSerno 
                        AND Claimdet.ClaimSeq   = T-OsDetail.T-Seq NO-LOCK :*/
        EACH  Currency WHERE Currency.Cur_Code   = Claims.Cur_Code NO-LOCK :
        
        FIND FIRST Claimdet WHERE Claimdet.ClaimSerno = Claims.ClaimSerno 
                              AND Claimdet.RecType    = "1"
                              AND  Claimdet.RecDate   <= Ld_To NO-LOCK NO-ERROR.
        IF NOT AVAIL Claimdet  THEN NEXT.
        ASSIGN LC_VehType  = ""
               LC_Model    = ""
               Li_DedPin   = 0 
               i           = 0.
        
        RUN SetProgressBar(1).
        FOR EACH ClaimItemTrn WHERE ClaimItemTrn.ClaimSerno = Claims.ClaimSerno 
                                AND ClaimItemTrn.ClaimSeq   = Claimdet.ClaimSeq NO-LOCK ,
            EACH ClmDetails WHERE ClmDetails.ClaimSerno     = Claims.ClaimSerno 
                              AND ClmDetails.ClaimantType   = ClaimItemTrn.ClaimantType 
                              AND ClmDetails.ClaimantNo     = ClaimItemTrn.ClaimantNo NO-LOCK BREAK  BY ClaimItemTrn.ClaimSerno BY ClaimItemTrn.Pin  :
            RUN SetProgressBar(1).
            
            IF ClmDetails.ClaimantType <> "V"  OR LOOKUP(ClaimItemTrn.ITEM,LC_Xpert) > 0 THEN NEXT.
            
            IF ClmDetails.ClaimantType = "V" AND ClmDetails.ClaimantNo = 1 THEN DO:
                ASSIGN LC_VehType = ClmDetails.Brand
                       LC_Model   = STRING(ClmDetails.YEAR,"9999")
                       LC_Type    = "OD" .     
                IF LOOKUP(ClaimItemTrn.Item,LC_Deductible + "," + LC_Xpert ) = 0 AND Li_DedPin = 0 THEN Li_DedPin  = ClaimItemTrn.Pin .
                IF Li_DedPin = 111 THEN NEXT.
            END.
            ELSE ASSIGN i = i + 1
                        LC_Type = "TP" + STRING(i).
            
            IF (Li_Pin <> 0 AND Li_Pin <> ClaimItemTrn.Pin ) OR claimItemTrn.Pin = 111 THEN NEXT. /*Unknown Garage*/

            
            IF LOOKUP(ClaimItemTrn.ITEM,LC_Deductible) > 0  THEN DO:
                FIND T-RO WHERE T-Ro.ClaimSerno = Claims.ClaimSerno 
                            AND T-Ro.Pin        = Li_DedPin
                            AND T-Ro.ClmType    = ClaimItemtrn.ClaimantType
                            AND T-Ro.ClmNo      = ClaimItemTrn.ClaimantNo NO-ERROR.
                IF NOT AVAIL T-Ro AND Li_DedPin <> 0 THEN DO:
                    
                    FIND Persons WHERE Persons.PIN = Li_DedPin  NO-LOCK NO-ERROR.
                    IF NOT AVAIL Persons THEN RETURN "Error".
                    CREATE T-RO.
                    ASSIGN T-Ro.ClaimSerno = Claims.ClaimSerno 
                           T-Ro.Pin        = Li_DedPin
                           T-Ro.Workshop   = {Incl\FullName.i}
                           T-Ro.ClmType    = ClaimItemtrn.ClaimantType
                           T-Ro.ClmNo      = ClaimItemTrn.ClaimantNo 
                           T-RO.XsAmt      = T-OsDetail.T-Xs.
                END.
                ELSE IF AVAIL T-RO THEN  DO :
                    
                    ASSIGN  T-RO.XsAmt = T-RO.XsAmt + T-OsDetail.T-Xs.
                            T-RO.TOTAL = (IF T-RO.ClaimTot <> 0 THEN  T-RO.ClaimTot - T-Ro.XSAmt ELSE 0) . 
                END.
            END.
            ELSE DO :
                FIND T-RO WHERE T-Ro.ClaimSerno = Claims.ClaimSerno 
                            AND T-Ro.Pin        = ClaimItemTrn.Pin
                            AND T-Ro.ClmType    = ClaimItemtrn.ClaimantType 
                            AND T-Ro.ClmNo      = ClaimItemTrn.ClaimantNo NO-ERROR.
                IF NOT AVAIL T-Ro THEN DO:
                    
                    FIND Persons WHERE Persons.PIN = ClaimItemTrn.Pin NO-LOCK NO-ERROR.
                    IF NOT AVAIL Persons THEN RETURN "Error".
                    CREATE T-RO.
                    ASSIGN T-RO.ClaimSErno = Claims.ClaimSerno 
                           T-RO.Pin        = ClaimItemTrn.Pin 
                           T-Ro.Workshop   = {Incl\FullName.i}
                           T-Ro.ClmType    = ClaimItemtrn.ClaimantType
                           T-Ro.ClmNo      = ClaimItemTrn.ClaimantNo .
                 END.
                 
                 ASSIGN T-RO.ClaimTot   = T-Ro.ClaimTot + ClaimItemTrn.ClaimEval
                        T-RO.ClaimNo    = Claims.Sub_Journal + "/" + STRING(Claims.ClaimYear,"9999") +  "/" + TRIM(STRING(Claims.ClaimNo,">>>>>>>>9"))
                        T-Ro.VehType    = LC_VehType 
                        T-Ro.Model      = LC_Model
                        T-Ro.T-Type     = LC_Type
                        T-Ro.Cur        = Currency.Cur_Short
                        T-Ro.DateOcc    = Claims.DateOccured
                        T-Ro.DateTrn    = Claimdet.RecDate
                        T-RO.TOTAL      = T-RO.ClaimTot - T-Ro.XSAmt .
            END.
        END.
    END.
    RUN ExportROExcel.
    IF RETURN-VALUE <> "" THEN RETURN "Error".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProductTotals Main-Frame 
PROCEDURE ProductTotals :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
IF iDirect > 0 THEN DO:
    RUN SetProgressBar(1).
    FIND T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = CLAIMS.Product
                     AND T-OSCLAIM.Product    = CLAIMS.Product
                         AND T-OSCLAIM.Src_of_Bus = "1".
        DO i = 1 TO 2:
            RUN SetProgressBar(1).
            ASSIGN T-OSCLAIM.ClmEval[i] = LD_DClmEval[i + 1]
                   T-OSCLAIM.FeeEval[i] = LD_DFeeEval[i + 1]
                   T-OSCLAIM.RcvEval[i] = LD_DRcvEval[i + 1]
                   T-OSCLAIM.ClmPaid[i] = LD_DClmPaid[i + 1]
                   T-OSCLAIM.FeePaid[i] = LD_DFeePaid[i + 1]
                   T-OSCLAIM.RcvPaid[i] = LD_DRcvPaid[i + 1]
                   T-OSCLAIM.ClmOS  [i] = LD_DClmOS  [i + 1]
                   T-OSCLAIM.FeeOS  [i] = LD_DFeeOS  [i + 1]
                   T-OSCLAIM.RcvOS  [i] = LD_DRcvOS  [i + 1]
                   T-OSCLAIM.TotalOS[i] = LD_DClmOS[i + 1] + LD_DFeeOS[i + 1].
        END.
    ASSIGN T-OSCLAIM.NbrClaims = iDirect.
END.

IF iAccepted > 0 THEN DO:
    RUN SetProgressBar(1).
    FIND T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = CLAIMS.Product
                     AND T-OSCLAIM.Product    = CLAIMS.Product
                     AND T-OSCLAIM.Src_of_Bus = "2".
    DO i = 1 TO 2:
        RUN SetProgressBar(1).
        ASSIGN T-OSCLAIM.ClmEval[i] = LD_AClmEval[i + 1]
               T-OSCLAIM.FeeEval[i] = LD_AFeeEval[i + 1]
               T-OSCLAIM.RcvEval[i] = LD_ARcvEval[i + 1]
               T-OSCLAIM.ClmPaid[i] = LD_AClmPaid[i + 1]
               T-OSCLAIM.FeePaid[i] = LD_AFeePaid[i + 1]
               T-OSCLAIM.RcvPaid[i] = LD_ARcvPaid[i + 1]
               T-OSCLAIM.ClmOS  [i] = LD_AClmOS  [i + 1]
               T-OSCLAIM.FeeOS  [i] = LD_AFeeOS  [i + 1]
               T-OSCLAIM.RcvOS  [i] = LD_ARcvOS  [i + 1]
               T-OSCLAIM.TotalOS[i] = LD_AClmOS[i + 1] + LD_AFeeOS[i + 1]. /* - LD_ARcvOS[i + 1]. */
    END.
    ASSIGN T-OSCLAIM.NbrClaims = iAccepted.
END.

FIND T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = CLAIMS.Product
                 AND T-OSCLAIM.Product    = CLAIMS.Product
                 AND T-OSCLAIM.Src_of_Bus = "3".
DO i = 1 TO 2:
    RUN SetProgressBar(1).
    ASSIGN T-OSCLAIM.ClmEval[i] = LD_DClmEval[i + 1] + LD_AClmEval[i + 1]
           T-OSCLAIM.FeeEval[i] = LD_DFeeEval[i + 1] + LD_AFeeEval[i + 1]
           T-OSCLAIM.RcvEval[i] = LD_DRcvEval[i + 1] + LD_ARcvEval[i + 1]
           T-OSCLAIM.ClmPaid[i] = LD_DClmPaid[i + 1] + LD_AClmPaid[i + 1]
           T-OSCLAIM.FeePaid[i] = LD_DFeePaid[i + 1] + LD_AFeePaid[i + 1]
           T-OSCLAIM.RcvPaid[i] = LD_DRcvPaid[i + 1] + LD_ARcvPaid[i + 1]
           T-OSCLAIM.ClmOS  [i] = LD_DClmOS  [i + 1] + LD_AClmOS  [i + 1]
           T-OSCLAIM.FeeOS  [i] = LD_DFeeOS  [i + 1] + LD_AFeeOS  [i + 1]
           T-OSCLAIM.RcvOS  [i] = LD_DRcvOS  [i + 1] + LD_ARcvOS  [i + 1]
           T-OSCLAIM.TotalOS[i] = LD_DClmOS[i + 1] + LD_DFeeOS[i + 1] + 
                                  LD_AClmOS[i + 1] + LD_AFeeOS[i + 1].  
END.
ASSIGN T-OSCLAIM.NbrClaims = iDirect + iAccepted.

FOR EACH T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = CLAIMS.Product
                     AND T-OSCLAIM.Product    = CLAIMS.Product  NO-LOCK:
    RUN SetProgressBar(1).
    ASSIGN LC_Work = ENTRY(INTEGER(T-OSCLAIM.Src_of_Bus),"Direct,Accepted,Total").
            
    DO i = 1 TO 2:
        RUN SetProgressBar(1).
        FIND T-OSProdSummary WHERE T-OSProdSummary.Acc_Dest   = T-OSClaim.Acc_Dest
                               AND T-OSProdSummary.Product    = T-OSClaim.Product
                               AND T-OSProdSummary.Src_of_Bus = T-OSClaim.Src_of_Bus 
                               AND T-OSProdSummary.T-CCY      = (IF i = 1 THEN LC_CYCode[1] ELSE LC_CYCode[INTEGER(cCCur)])   NO-LOCK NO-ERROR. 
        IF NOT AVAIL T-OSProdSummary THEN DO:
            RUN SetProgressBar(1).
            CREATE T-OSProdSummary.
            ASSIGN T-OSProdSummary.Acc_Dest   = T-OSClaim.Acc_Dest  
                   T-OSProdSummary.Product    = T-OSClaim.Product   
                   T-OSProdSummary.Src_of_Bus = T-OSClaim.Src_of_Bus
                   T-OSProdSummary.T-Work      = LC_Work
                   T-OSProdSummary.NbrClaims   = T-OSCLAIM.NbrClaims 
                   T-OSProdSummary.T-CCY       = (IF i = 1 THEN LC_CYCode[1] ELSE LC_CYCode[INTEGER(cCCur)])
                   T-OSProdSummary.ClmEval[i]  = T-OSCLAIM.ClmEval[i] 
                   T-OSProdSummary.ClmPaid[i]  = T-OSCLAIM.ClmPaid[i] 
                   T-OSProdSummary.ClmOS  [i]  = T-OSCLAIM.ClmOS  [i] 
                   T-OSProdSummary.FeeEval[i]  = T-OSCLAIM.FeeEval[i] 
                   T-OSProdSummary.FeePaid[i]  = T-OSCLAIM.FeePaid[i] 
                   T-OSProdSummary.FeeOS  [i]  = T-OSCLAIM.FeeOS  [i] 
                   T-OSProdSummary.RcvPaid[i]  = T-OSCLAIM.RcvPaid[i] 
                   T-OSProdSummary.RcvOS  [i]  = T-OSCLAIM.RcvOS  [i]
                   T-OSProdSummary.RcvEval[i]  = T-OSClaim.RcvEval[i].
        END.
        ELSE DO:
            RUN SetProgressBar(1).
            OUTPUT TO c:\ims\checkerrors.txt APPEND.
            MESSAGE "T-OSProdSummary already exists"  T-OSClaim.Acc_Dest T-OSClaim.Product T-OSClaim.Src_of_Bus T-OSProdSummary.T-CCY.
            OUTPUT CLOSE.
        END.
    END.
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
    FOR EACH Product WHERE Product.TemplateCode = "AMI" NO-LOCK: /*???? No index*/
        LC_ProdList = LC_ProdList + "," + Product.Product .
    END.
    
    ASSIGN LC_ProdList             = SUBSTR(LC_ProdList,2)
           LC_ProdList             = "All," + LC_ProdList 
           Cb-Product:LIST-ITEMS   = LC_ProdList
           Cb-Product              = ENTRY(1,LC_ProdList)
           Cb-Product:SCREEN-VALUE = ENTRY(1,LC_ProdList)
           LC_Desc:SCREEN-VALUE    = "All Motor Products"
           Rs-Claim                = 1
           LD_To:LABEL             = "As at"
           LD_From:HIDDEN          = TRUE
           LL_PrintAll             = TRUE 
           LC_TrnList              = "2,3,4"  .
    RUN LoadCYRates.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Main-Frame 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.

DO WITH FRAME Main-frame:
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

