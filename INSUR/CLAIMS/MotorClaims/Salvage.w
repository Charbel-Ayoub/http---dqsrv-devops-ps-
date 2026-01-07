&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Frame 
/*------------------------------------------------------------------------
 File       : TotalLoss.w
 Description:                                                           */

/* ***************************  Definitions  ************************** */

/* PARAMETERS DEFINITIONS:   */

{insur\Claims\MotorClaims\MotorClm-Var.i NEW}  
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAM PI_ClmSerNo     AS INT  NO-UNDO.
    DEF INPUT PARAM PI_VehNo        AS INT  NO-UNDO.
    DEF INPUT PARAM Pc_Action       AS CHAR NO-UNDO.
&ELSE
    DEF VAR PI_ClmSerNo  AS INT  NO-UNDO.
    DEF VAR PI_VehNo     AS INT  NO-UNDO.
    ASSIGN PI_ClmSerNo = 41465 
           PI_VehNo    = 2. 

&ENDIF


/* VARIABLES DEFINITIONS    */
DEF VAR ll_DiffSalvage    AS LOG  NO-UNDO.
DEF VAR LI_ClaimSeq       AS INT  NO-UNDO.
DEF VAR Li_LastEval       AS INT  NO-UNDO.
DEF VAR Lc_TotalLossCvr   AS CHAR NO-UNDO.
DEF VAR LC_Words          AS CHAR NO-UNDO.
DEF VAR LC_Work           AS CHAR NO-UNDO.
DEF VAR li_lcDec          AS INT  NO-UNDO.
DEF VAR LI_CCDec          AS INT  NO-UNDO.
DEF VAR LD_CCRate         AS DEC  NO-UNDO.
DEF VAR LD_CYRate         AS DEC  NO-UNDO.
DEF VAR LD_ToLCRate       AS DEC  NO-UNDO.
DEF VAR ld_ToCCRate       AS DEC  NO-UNDO.
DEF VAR ld_DiffValue      AS DEC  NO-UNDO.
DEF VAR LL_NoRI           AS LOG  NO-UNDO. /*False*/
DEF VAR LL_WORK           AS LOG  NO-UNDO.
{incl\sysvar.i}
{incl\GetProg.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LD_NewSalvage Li_Pin Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LD_NewSalvage LD_NewTotalLoss Li_Pin ~
LD_Salvage Li_SI LD_DeprPct LD_Fees LD_Deduct LD_SalvagePct LD_Deprec ~
LD_TotalLoss LD_NewSalvagePct LC_Name 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LD_Salvage Li_SI LD_DeprPct LD_Fees LD_Deduct ~
LD_SalvagePct LD_Deprec LD_TotalLoss 
&Scoped-define List-2 LD_NewSalvage LD_NewTotalLoss Li_Pin LD_NewSalvagePct 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     IMAGE-UP FILE "icons/close_u.bmp":U
     IMAGE-DOWN FILE "icons/close_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/close_h.bmp":U
     LABEL "Cancel" 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_OK AUTO-END-KEY 
     LABEL "Execute" 
     SIZE 15 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_Name AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 57.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Deduct AS DECIMAL FORMAT ">>>,>>9.99":U INITIAL 0 
     LABEL "Deductible" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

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

DEFINE VARIABLE LD_Fees AS DECIMAL FORMAT ">>>,>>9.99":U INITIAL 0 
     LABEL "Fees" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_NewSalvage AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Salvage" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_NewSalvagePct AS DECIMAL FORMAT ">>9.99%":U INITIAL 0 
     LABEL "Salvage Pct" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_NewTotalLoss AS DECIMAL FORMAT "->>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Total" 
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

DEFINE VARIABLE LD_TotalLoss AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Total" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE Li_Pin AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "PIN" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE Li_SI AS INTEGER FORMAT ">>>,>>>,>>9":U INITIAL 0 
     LABEL "Sum Insured" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-178
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 114.6 BY 1.67.

DEFINE RECTANGLE RECT-179
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 114.6 BY 3.

DEFINE RECTANGLE RECT-180
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 114.6 BY 1.86.

DEFINE RECTANGLE RECT-181
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 114.6 BY 1.62.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Frame
     LD_NewSalvage AT ROW 5.86 COL 9
     LD_NewTotalLoss AT ROW 5.86 COL 74.8 COLON-ALIGNED
     Li_Pin AT ROW 7.71 COL 16.6 COLON-ALIGNED
     Btn_OK AT ROW 7.62 COL 99.8
     Btn_Cancel AT ROW 1.29 COL 109.2
     LD_Salvage AT ROW 2.95 COL 38.8
     Li_SI AT ROW 2.95 COL 16.6 COLON-ALIGNED
     LD_DeprPct AT ROW 2.95 COL 74.8 COLON-ALIGNED
     LD_Fees AT ROW 2.95 COL 97.8 COLON-ALIGNED
     LD_Deduct AT ROW 4.05 COL 16.6 COLON-ALIGNED
     LD_SalvagePct AT ROW 4.05 COL 34.8
     LD_Deprec AT ROW 4.05 COL 64.6
     LD_TotalLoss AT ROW 4.05 COL 97.8 COLON-ALIGNED
     LD_NewSalvagePct AT ROW 5.86 COL 34.8
     LC_Name AT ROW 7.71 COL 32 COLON-ALIGNED NO-LABEL
     RECT-178 AT ROW 1.14 COL 2
     RECT-179 AT ROW 2.71 COL 2
     RECT-180 AT ROW 5.62 COL 2
     RECT-181 AT ROW 7.38 COL 2
     "EXECUTE SALVAGE" VIEW-AS TEXT
          SIZE 30 BY 1 AT ROW 1.48 COL 44.2
          FGCOLOR 1 FONT 23
     " Total Loss Values" VIEW-AS TEXT
          SIZE 18 BY .67 AT ROW 2.05 COL 2
          BGCOLOR 0 FGCOLOR 15 FONT 4
     " New Values" VIEW-AS TEXT
          SIZE 12.8 BY .67 AT ROW 4.95 COL 2
          BGCOLOR 0 FGCOLOR 15 FONT 4
     " Sold To" VIEW-AS TEXT
          SIZE 9.4 BY .67 AT ROW 6.71 COL 2
          BGCOLOR 0 FGCOLOR 15 FONT 4
     SPACE(105.79) SKIP(1.90)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Execute Salvage"
         DEFAULT-BUTTON Btn_OK.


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
   Custom                                                               */
ASSIGN 
       FRAME Main-Frame:SCROLLABLE       = FALSE
       FRAME Main-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN LC_Name IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Deduct IN FRAME Main-Frame
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_Deprec IN FRAME Main-Frame
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LD_DeprPct IN FRAME Main-Frame
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_Fees IN FRAME Main-Frame
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_NewSalvage IN FRAME Main-Frame
   ALIGN-L 2                                                            */
/* SETTINGS FOR FILL-IN LD_NewSalvagePct IN FRAME Main-Frame
   NO-ENABLE ALIGN-L 2                                                  */
/* SETTINGS FOR FILL-IN LD_NewTotalLoss IN FRAME Main-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LD_Salvage IN FRAME Main-Frame
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LD_SalvagePct IN FRAME Main-Frame
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LD_TotalLoss IN FRAME Main-Frame
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN Li_Pin IN FRAME Main-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN Li_SI IN FRAME Main-Frame
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-178 IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-179 IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-180 IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-181 IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame Main-Frame
ON END-ERROR OF FRAME Main-Frame /* Execute Salvage */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame Main-Frame
ON GO OF FRAME Main-Frame /* Execute Salvage */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame Main-Frame
ON WINDOW-CLOSE OF FRAME Main-Frame /* Execute Salvage */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Frame
ON CHOOSE OF Btn_OK IN FRAME Main-Frame /* Execute */
DO: 
    APPLY "Leave" TO Li_Pin.
    APPLY "Leave" TO LD_NewSalvage.
    MESSAGE "Are you sure you want to execute the Salvage?"
        VIEW-AS ALERT-BOX QUESTION BUTTON YES-NO 
        UPDATE LL_WORK.
    IF NOT LL_Work THEN RETURN NO-APPLY.
    ASSIGN bTN_oK:SENSITIVE = NO. 
    RUN ExecuteSalvage.
    
    IF RETURN-VALUE <> "" THEN
        MESSAGE "An Error Occured while proceeding !"
            VIEW-AS ALERT-BOX INFORMATION.
    ELSE DO:
        ASSIGN LD_NewSalvage:SENSITIVE = FALSE 
               Li_PIN:SENSITIVE        = FALSE . 
        MESSAGE "A new Evaluation has been created !"
            VIEW-AS ALERT-BOX INFORMATION.
    END.
    IF ClmDetails.STATUS_Code <> "S" THEN DO:
       ENABLE btn_ok WITH FRAME main-frame.
    END.
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_NewSalvage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_NewSalvage Main-Frame
ON LEAVE OF LD_NewSalvage IN FRAME Main-Frame /* Salvage */
DO:
  ASSIGN {&Self-Name}.
  IF LD_NewSalvage > Li_SI THEN DO:
      MESSAGE "Error in Salvage value!"  SKIP
              "It cannot be greater than the Sum Insured"
          VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
  END.
  ASSIGN LD_NewSalvagePct = ROUND (((LD_NewSalvage * 100) / LI_SI),2)
         LD_NewSalvagePct:SCREEN-VALUE = STRING(LD_NewSalvagePct).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_NewSalvage Main-Frame
ON RETURN OF LD_NewSalvage IN FRAME Main-Frame /* Salvage */
DO:
  RETURN NO-APPLY.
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
                LC_Name:SCREEN-VALUE = ENTRY(2,LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.    
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_Pin Main-Frame
ON LEAVE OF Li_Pin IN FRAME Main-Frame /* PIN */
DO:
  ASSIGN {&Self-Name}.
  IF Li_Pin = 0 THEN RETURN "".
  FIND Persons WHERE Persons.Pin = Li_Pin NO-LOCK NO-ERROR.
  IF AVAIL Persons THEN DO:
      ASSIGN LC_Name:SCREEN-VALUE = Persons.FirstName + " " + Persons.Father + " " + Persons.Family.
  END.
  ELSE DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_Pin Main-Frame
ON RETURN OF Li_Pin IN FRAME Main-Frame /* PIN */
DO:
  RETURN NO-APPLY .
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateEval Main-Frame 
PROCEDURE CreateEval :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
    
    DEF VAR Ld_Evaluation     AS DEC  NO-UNDO.
    DEF VAR Li_ClaimSeq       AS INT  NO-UNDO.
    
    
    DEF VAR LD_RecoveryEval   AS DEC  NO-UNDO.
    DEF VAR ld_recoveryPaid   AS DEC  NO-UNDO.
    DEF VAR li_LastEval       AS INT  NO-UNDO.
    DEF VAR ld_Deductible     AS DEC  NO-UNDO.
    DEF VAR LC_Deductible     AS CHAR NO-UNDO.
    DEF VAR li_RecovByPin     AS DEC  NO-UNDO.
    DEF VAR ld_TlEval         AS DEC  NO-UNDO.                          
    DEF VAR LD_TlRecov        AS DEC  NO-UNDO.


    DEF BUFFER B-ClaimItem    FOR ClaimItem.
    DEF BUFFER B-ClaimDet     FOR ClaimDet .
    DEF BUFFER B-RecoveryDet  FOR RecoveryDet.
    DEF BUFFER B-ClaimItemTrn FOR ClaimItemTrn. 

    RUN UpdateWdIdx. /*celine */
    IF RETURN-VALUE <> "" THEN RETURN "Error". 

    FIND Claims WHERE Claims.ClaimSerno = Pi_ClmSerno SHARE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAIL Claims THEN RETURN "Error".
    FIND Polcom WHERE Polcom.Pol_Serno = Claims.Pol_Serno NO-LOCK NO-ERROR.
    IF NOT AVAIL Polcom  THEN RETURN "Error".
    RUN InitialVariables.
    IF RETURN-VALUE <> "" THEN RETURN "Error".
    RUN GetTotalLossCvr .
    IF RETURN-VALUE <> "" THEN RETURN "Error" .
    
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
    ASSIGN LI_LastEval   = B-Claimdet.ClaimSeq.
           LC_Deductible = {&Item-Ded} + "," + {&Item-SpDed}.

    New-Eval:
    DO TRANSACTION
       ON ERROR  UNDO New-Eval, RETURN "ERROR"
       ON ENDKEY UNDO New-Eval, RETURN "ERROR"
       ON QUIT   UNDO New-Eval, RETURN "ERROR"
       ON STOP   UNDO New-Eval, RETURN "ERROR" :
        FOR EACH B-ClaimItem WHERE B-ClaimItem.ClaimSerno   = Pi_ClmSerno NO-LOCK : 
            FIND ClaimItem WHERE RECID(ClaimItem) = RECID(B-ClaimItem) EXCLUSIVE-LOCK NO-ERROR.
            IF NOT AVAIL ClaimItem THEN DO :
                MESSAGE "ClaimItem Record is Locked by Another User !" SKIP(1)
                        "PLease try sometime later ."
                    VIEW-AS ALERT-BOX ERROR TITLE "Operation aborted!".
                UNDO New-Eval,RETURN "Error".
            END.  
            /*i will copy the fees as they are , so the fees on claimdet wont be changed */
            /*IF LOOKUP(ClaimItem.ITEM,LC_Deductible) > 0  THEN DO:
                MESSAGE "Error in Total Loss Evaluation (Deductible)".
                UNDO New-Eval,RETURN "error".
            END.  */
            FIND ClaimItemTrn WHERE ClaimItemTrn.ClaimSerno    = ClaimItem.ClaimSerno 
                                AND claimItemTrn.CoverClass    = ClaimItem.CoverClass
                                AND ClaimItemTrn.ITEM          = ClaimItem.ITEM
                                AND ClaimItemTrn.ClaimantType  = ClaimItem.ClaimantType
                                AND ClaimItemTrn.ClaimantNo    = ClaimItem.ClaimantNo 
                                AND ClaimItemTrn.Pin           = ClaimItem.Pin 
                                AND ClaimItemTrn.ClaimSeq      = Li_LastEval NO-LOCK NO-ERROR.
            IF NOT AVAIL ClaimItemTrn THEN do: 
                MESSAGE "Error in Last Evaluation ,Cannot Proceed!"
                    VIEW-AS ALERT-BOX ERROR.
                UNDO New-Eval,RETURN "Error".
            END.
            CREATE B-ClaimItemTrn.
            BUFFER-COPY ClaimItemTrn TO B-ClaimItemTrn ASSIGN B-ClaimItemTrn.ClaimSeq = Li_ClaimSeq.
        END.

        FOR EACH RecoveryDet WHERE RecoveryDet.ClaimSerno     = PI_ClmSerNo 
                               AND RecoveryDet.ClaimSeq       = Li_LastEval NO-LOCK :
            FIND B-RecoveryDet WHERE B-RecoveryDet.ClaimSerno = RecoveryDet.ClaimSerno 
                                 AND B-RecoveryDet.CoverClass = RecoveryDet.CoverClass
                                 AND B-RecoveryDet.Pin        = RecoveryDet.Pin 
                                 AND B-RecoveryDet.ClaimSeq   = Li_ClaimSeq NO-ERROR.
            IF NOT AVAIL B-RecoveryDet THEN DO:
                CREATE B-RecoveryDet.
                BUFFER-COPY RecoveryDet TO B-RecoveryDet ASSIGN B-RecoveryDet.ClaimSeq = Li_ClaimSeq.
            END.
        END.

        FIND RecoveryDet WHERE RecoveryDet.ClaimSerno = Pi_ClmSerno 
                           AND RecoveryDet.CoverClass = LC_TotalLossCvr
                           AND RecoveryDet.ClaimSeq   = Li_ClaimSeq 
                           AND RecoveryDet.Pin        = Gi_Copin EXCLUSIVE-LOCK  NO-ERROR.
        IF NOT AVAIL RecoveryDet THEN DO:
            MESSAGE "Recovery Record Was Not Found!".
            UNDO New-Eval , RETURN "Error".
        END.
        IF NUM-ENTRIES(RecoveryDet.ITEM) > 1  THEN DO:
           FIND B-RecoveryDet WHERE B-RecoveryDet.ClaimSerno = Pi_ClmSerno      
                                AND B-RecoveryDet.CoverClass = LC_TotalLossCvr  
                                AND B-RecoveryDet.ClaimSeq   = Li_ClaimSeq      
                                AND B-RecoveryDet.Pin        = Li_Pin  NO-ERROR.
           IF AVAIL B-RecoveryDet THEN DO:
               ASSIGN B-RecoveryDet.RecovAmt =  B-RecoveryDet.RecovAmt + Ld_NewSalvage.
           END.
           ELSE DO :
               CREATE B-RecoveryDet.
               ASSIGN B-RecoveryDet.ClaimSerno    = Pi_ClmSerno      
                      B-RecoveryDet.CoverClass    = LC_TotalLossCvr  
                      B-RecoveryDet.ClaimSeq      = Li_ClaimSeq      
                      B-RecoveryDet.Pin           = Li_Pin  
                      B-RecoveryDet.RecovAmt      = Ld_NewSalvage
                      B-Recoverydet.RecoveryNotes = "Salvage".

           END.
           ASSIGN RecoveryDet.RecovAmt = RecoveryDet.RecovAmt - Ld_Salvage.
        END.
        ELSE DO :
            ASSIGN RecoveryDet.Pin       = Li_Pin
                   RecoveryDet.RecovAmt  = Ld_NewSalvage.
        END.
        
        
                                                 

        CREATE ClaimDet.
        BUFFER-COPY B-ClaimDet TO Claimdet ASSIGN ClaimDet.ClaimSeq = Li_ClaimSeq 
                                                  CLAIMDET.RecDate      = TODAY
                                                  CLAIMDET.User_No      = GI_UserNo .
        FOR EACH RecoveryDet WHERE RecoveryDet.ClaimSerno = Pi_ClmSerno 
                               AND RecoveryDet.ClaimSEq   = Li_claimSeq :
            IF RecoveryDet.RecovAmt = 0 THEN DELETE RecoveryDet.
        END.

        IF NOT ll_DiffSalvage THEN RETURN "". /*nothng should be updated */

        ASSIGN CLAIMDET.RecoveryEval = CLAIMDET.RecoveryEval - ld_DiffValue .
               
        FIND ClaimRi WHERE ClaimRi.ClaimSerno = Pi_ClmSerno 
                       AND ClaimRi.RecType    = "1"  
                       AND ClaimRi.CoverClass = LC_TotalLossCvr EXCLUSIVE-LOCK NO-ERROR.
        IF NOT AVAIL ClaimRi THEN DO:
            MESSAGE "ClaimRi Record is Locked by Another User!" SKIP(1)
                    "Please Try Sometime Later"
                VIEW-AS ALERT-BOX ERROR.
            UNDO New-Eval,RETURN "Error".
        END.
        ASSIGN ClaimRi.RecovEval    = ClaimRi.RecovEval - Ld_DiffValue.
        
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
            .
      /*  RUN ComputeOSAmt.
        ASSIGN CLAIMS.ClaimStatus = (IF LL_Settled THEN "2" ELSE "1").  not needed claimwill be pending*/
        ASSIGN Claims.ClaimStatus = "1".
        RUN insur\claims\UClmWord.p (BUFFER CLAIMS, OUTPUT LC_Words).
        ASSIGN CLAIMS.WordIdx = LC_Words.
        /* UPDATE R/I CLAIMRI RECORDS */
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
        RUN UpdateRIData.
        RUN UnLockClaimRecord.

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
  DISPLAY LD_NewSalvage LD_NewTotalLoss Li_Pin LD_Salvage Li_SI LD_DeprPct 
          LD_Fees LD_Deduct LD_SalvagePct LD_Deprec LD_TotalLoss 
          LD_NewSalvagePct LC_Name 
      WITH FRAME Main-Frame.
  ENABLE LD_NewSalvage Li_Pin Btn_OK Btn_Cancel 
      WITH FRAME Main-Frame.
  VIEW FRAME Main-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Main-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExecuteSalvage Main-Frame 
PROCEDURE ExecuteSalvage :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

Exec-Salvage:
DO TRANSACTION
   ON ERROR  UNDO Exec-Salvage, RETURN "ERROR"
   ON ENDKEY UNDO Exec-Salvage, RETURN "ERROR"
   ON QUIT   UNDO Exec-Salvage, RETURN "ERROR"
   ON STOP   UNDO Exec-Salvage, RETURN "ERROR" WITH FRAME Main-Frame  :

   IF NOT AVAIL ClmDetails THEN RETURN "Error".

   IF INDEX(ClmDetails.WordIdx,"TL#S") > 0 THEN DO: /*cel*/
       MESSAGE "Salvage has already been executed !"
            VIEW-AS ALERT-BOX ERROR.
        UNDO Exec-Salvage, RETURN "Error" .
   END.
  RUN VALIDATE.
  IF RETURN-VALUE <> "" THEN UNDO Exec-Salvage ,RETURN "Error". /*celine */
  RUN UpdateTable.
  IF RETURN-VALUE <> "" THEN UNDO Exec-Salvage ,RETURN "Error".
  RUN CreateEval. /*MArie*/
  IF RETURN-VALUE <> "" THEN UNDO Exec-Salvage, RETURN "Error".

END.
RETURN "".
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
FIND FIRST ClaimItem WHERE ClaimItem.ClaimSerno   = Pi_ClmSerno 
                       AND ClaimItem.ClaimantType = "V"
                       AND ClaimItem.ClaimantNo   = Pi_VehNo 
                       AND ClaimItem.ITEM         = "TL" NO-LOCK NO-ERROR.
IF NOT AVAIL ClaimItem  THEN RETURN "error".
ASSIGN LC_TotalLossCvr = ClaimItem.CoverClass.

     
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
    FIND sysenv WHERE sysenv.Co_no = Gc_CoNo NO-LOCK NO-ERROR.
    IF NOT AVAIL sysenv THEN RETURN "Error".
    RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
    ASSIGN LI_LCDec  = INTEGER(ENTRY(3, LC_Work)). 
    RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
    ASSIGN LI_CCDec  = INTEGER(ENTRY(3, LC_Work)). 
           

    RUN lib\GetCYRat.p (TODAY, SYSENV.Budget_Cur, OUTPUT LD_CCRate).
    RUN lib\GetCYRat.p (TODAY, CLAIMS.Cur_Code,   OUTPUT LD_CYRate).

    ASSIGN LD_ToLCRate = (IF POLCOM.Cur_Code = "01"    THEN 1 ELSE LD_CYRate)
           LD_ToCCRate = (IF POLCOM.Cur_Code = SYSENV.Budget_Cur THEN 1 ELSE (LD_CYRate / LD_CCRate)).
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Main-Frame 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:

    FIND ClmDetails WHERE ClmDetails.ClaimSerNo   = PI_ClmSerNo
                      AND ClmDetails.ClaimantType = "V"
                      AND ClmDetails.ClaimantNo   = PI_VehNo NO-LOCK NO-ERROR.
    IF NOT AVAIL ClmDetails THEN RETURN "Error".

    ASSIGN Li_SI         = ClmDetails.MarketValue
           LD_Deduct     = ClmDetails.Deductible
           LD_Deprec     = ClmDetails.DeprAmt 
           LD_DeprPct    = ClmDetails.Depreciation
           LD_Fees       = ClmDetails.Fees
           
           LD_Salvage    = ClmDetails.SalvageValue
           LD_TotalLoss  = ClmDetails.TotalLossValue.
    DISP {&List-1}.
    IF Pc_Action = "View" THEN DO:
        DISABLE {&List-1} {&List-2}.
        ASSIGN li_pin:SCREEN-VALUE = string(clmdetails.soldto).
        FIND Persons WHERE Persons.Pin = clmdetails.soldto NO-LOCK NO-ERROR.
        IF AVAIL Persons THEN
            ASSIGN LC_Name:SCREEN-VALUE = {incl\fullname.i}.
    END.
    DEF VAR i AS INT NO-UNDO.
    FOR EACH RecoveryDet WHERE RecoveryDet.ClaimSerno = Pi_clmSerno 
                           AND RecoveryDet.Pin        = Gi_Copin BY recoverydet.claimseq :
        IF INDEX(recoverydet.ITEM ,string(Pi_Vehno) + "|") = 0 THEN NEXT.
        DO i = 1  TO NUM-ENTRIES(RecoveryDet.ITEM) :
            IF INDEX(ENTRY(i,RecoveryDet.ITEM),string(Pi_Vehno) + "|") =  0 THEN NEXT.
            ASSIGN Ld_Salvage:SCREEN-VALUE     =  entry(2,ENTRY(i,RecoveryDet.ITEM),"|")
                   LD_SalvagePct:SCREEN-VALUE  = STRING(round(DEC(Ld_Salvage:SCREEN-VALUE) / Li_Si * 100 ,0)).
        END.
        LEAVE.
    END.
    ASSIGN Ld_NewSalvage:SCREEN-VALUE = string(ClmDetails.SalvageValue)
           LD_NewSalvagePct:SCREEN-VALUE = string(ClmDetails.SalvagePct).
           Btn_OK:SENSITIVE = (ClmDetails.STATUS_Code <> "S") AND (pc_action  <> "view").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UnLockClaimRecord Main-Frame 
PROCEDURE UnLockClaimRecord :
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateTable Main-Frame 
PROCEDURE UpdateTable :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
Update-Trans:
DO TRANSACTION
   ON ERROR  UNDO Update-Trans, RETURN "ERROR"
   ON ENDKEY UNDO Update-Trans, RETURN "ERROR"
   ON QUIT   UNDO Update-Trans, RETURN "ERROR"
   ON STOP   UNDO Update-Trans, RETURN "ERROR"
    WITH FRAME Main-Frame :
    
    FIND ClmDetails WHERE ClmDetails.ClaimSerNo   = PI_ClmSerNo
                      AND ClmDetails.ClaimantType = "V"
                      AND ClmDetails.ClaimantNo   = PI_VehNo EXCLUSIVE-LOCK NO-ERROR.
    IF NOT AVAIL ClmDetails THEN DO:
        MESSAGE "Claim Details Record is locked by another user !" SKIP(1)
                "Please try sometime later ."
            VIEW-AS ALERT-BOX ERROR.
        UNDO Update-Trans, RETURN "ERROR".
    END.
    IF ClmDetails.SalvageValue       <> LD_NewSalvage THEN DO:
        ASSIGN ll_DiffSalvage = TRUE
               Ld_diffValue   = ClmDetails.SalvageValue - Ld_NewSalvage.
    END.
    ASSIGN LD_NewTotalLoss              = LD_TotalLoss + LD_Salvage - LD_NewSalvage
           LD_NewTotalLoss:SCREEN-VALUE = STRING(LD_NewTotalLoss) 
           ClmDetails.SalvageValue      = LD_NewSalvage
           ClmDetails.SalvagePct        = LD_NewSalvagePct
           ClmDetails.TotalLossValue    = LD_NewTotalLoss
           ClmDetails.SoldTo            = Li_Pin .

    FIND ClmDetails WHERE ClmDetails.ClaimSerNo   = PI_ClmSerNo
                      AND ClmDetails.ClaimantType = "V"
                      AND ClmDetails.ClaimantNo   = PI_VehNo NO-LOCK NO-ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateWdIdx Main-Frame 
PROCEDURE UpdateWdIdx :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FIND ClmDetails WHERE ClmDetails.ClaimSerNo   = PI_ClmSerNo
                  AND ClmDetails.ClaimantType = "V"
                  AND ClmDetails.ClaimantNo   = PI_VehNo EXCLUSIVE-LOCK NO-ERROR.
IF NOT AVAIL ClmDetails THEN DO:
    MESSAGE "Claimant Details is locked by another user!" SKIP
            "Please try sometime later. "
        VIEW-AS ALERT-BOX ERROR .
    RETURN "Error".
END.
IF INDEX(WordIdx,"TL#") = 0 THEN RETURN "Error". /*Not confirmed total loss*/

ASSIGN SUBSTR(ClmDetails.WordIdx,INDEX(ClmDetails.WordIdx,"TL#"),4) = "TL#S"
         ClmDetails.STATUS_Code = "S".

FIND ClmDetails WHERE ClmDetails.ClaimSerNo   = PI_ClmSerNo
                  AND ClmDetails.ClaimantType = "V"
                  AND ClmDetails.ClaimantNo   = PI_VehNo NO-LOCK NO-ERROR.


RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Validate Main-Frame 
PROCEDURE Validate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :

    IF LD_NewSalvage = 0 THEN DO:
        MESSAGE "New Salvage Value is nil!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    IF Li_Pin = 0 THEN DO:
        MESSAGE "PIN is nil!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

