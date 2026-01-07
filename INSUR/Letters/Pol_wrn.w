&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\PolPaym.w
 Description: Payment Frequency and Mode of POLCOM
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           POLPAYM
&SCOPED-DEFINE MAIN-TABLE       POLCOM
/* &SCOPED-DEFINE CAPS-LIST        */
/* &SCOPED-DEFINE RETURN-LIST  */
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE DQNO-HELP        yes

{incl\TM-InitX.i}
{incl\dq-Lookup.i} 
/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 /*DEF PARAMETER BUFFER POLCOM  FOR POLCOM.*/
 DEF INPUT PARAMETER PI_POLSERNO AS INT NO-UNDO.
 DEF INPUT PARAMETER P_Action    AS CHAR NO-UNDO.
 DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
 DEF OUTPUT PARAMETER PL_CANCEL AS LOG           NO-UNDO.
&ELSE
 DEF VAR P_Action      AS CHAR  INIT "Edit" NO-UNDO.
 DEF VAR PI_POLSERNO   AS INT   NO-UNDO.
 DEF VAR PL_CANCEL     AS LOG   NO-UNDO.
 ASSIGN PC_POLSERNO = 293
 FIND POLCOM WHERE POLCOM.Pol_SerNo = 293 NO-ERROR.
 IF AVAILABLE POLCOM THEN ENTITY-RECID = RECID(POLCOM).
                     ELSE ENTITY-RECID = ?.
&ENDIF

DEF VAR LL_TPProd          AS LOG           NO-UNDO.
DEF VAR LC_prv_stat         AS CHAR          NO-UNDO.
DEF VAR ld_prv_sdate        AS DATE          NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Lc_prod LI_Pol Tg_skip B_DONE B_Cancel 
&Scoped-Define DISPLAYED-OBJECTS Lc_prod LC_Product LI_Pol LC_INSURED ~
LC_CurCode Rd_status Tg_APL Tg_skip F_SDate 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Product LC_CurCode 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38.

DEFINE BUTTON B_DONE AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE F_SDate AS DATE FORMAT "99/99/9999" 
     LABEL "Date" 
      VIEW-AS TEXT 
     SIZE 15.6 BY .81
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "C/Y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 47 BY 1 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_INSURED AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 65 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Lc_prod AS CHARACTER FORMAT "X(3)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13.2 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 65 BY 1 TOOLTIP "Insurance Product"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Pol AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Policy" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13.2 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE Rd_status AS CHARACTER INITIAL "I" 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "In Force", "I",
"Lapsed", "L"
     SIZE 34 BY 1.1 NO-UNDO.

DEFINE RECTANGLE RECT-162
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 40.2 BY 2.76.

DEFINE RECTANGLE RECT-163
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 90.6 BY 2.19.

DEFINE VARIABLE Tg_APL AS LOGICAL INITIAL no 
     LABEL "Automatic Premium Loan" 
     VIEW-AS TOGGLE-BOX
     SIZE 34 BY .81 NO-UNDO.

DEFINE VARIABLE Tg_skip AS LOGICAL INITIAL no 
     LABEL "Skip Warnings" 
     VIEW-AS TOGGLE-BOX
     SIZE 34 BY .81 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Lc_prod AT ROW 1.19 COL 14.8 COLON-ALIGNED AUTO-RETURN 
     LC_Product AT ROW 1.29 COL 31.2 NO-LABEL
     LI_Pol AT ROW 2.48 COL 14.8 COLON-ALIGNED AUTO-RETURN 
     LC_INSURED AT ROW 2.48 COL 29 COLON-ALIGNED NO-LABEL
     LC_CurCode AT ROW 3.71 COL 14.8 COLON-ALIGNED
     Rd_status AT ROW 5.62 COL 61.6 NO-LABEL
     Tg_APL AT ROW 6.29 COL 11.4
     Tg_skip AT ROW 7.24 COL 11.2
     B_DONE AT ROW 8.67 COL 24.4 HELP
          "Save Record & Exit"
     B_Cancel AT ROW 8.67 COL 56.6 HELP
          "Abort Update & Exit"
     F_SDate AT ROW 6.76 COL 67.8 COLON-ALIGNED HELP
          "Status Date"
     RECT-162 AT ROW 5.19 COL 56.6
     RECT-163 AT ROW 8.24 COL 6.2
     "Status" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 4.95 COL 58
          FGCOLOR 4 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 98.4 BY 9.62
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Update Policy"
         COLUMN             = 46.2
         ROW                = 12
         HEIGHT             = 9.71
         WIDTH              = 99
         MAX-HEIGHT         = 26.62
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.62
         VIRTUAL-WIDTH      = 160
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* SETTINGS FOR FILL-IN F_SDate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_INSURED IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR RADIO-SET Rd_status IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-162 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-163 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX Tg_APL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-WIN
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
  ASSIGN PL_CANCEL = TRUE.
  APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DONE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DONE MAIN-WIN
ON CHOOSE OF B_DONE IN FRAME MAIN-FRAME /* OK */
DO:
   IF P_ACTION <> "VIEW" THEN DO:
         ASSIGN PL_CANCEL = NO.
         LL_Work = NO.
         MESSAGE "Are You Sure You Want To Proceed With The Changes?" 
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            UPDATE LL_Work.
         IF NOT LL_Work THEN RETURN NO-APPLY.
         FIND CURRENT Polcom EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF NOT AVAILABLE polcom THEN DO:
             MESSAGE "Policy Record Not Available".
             RETURN NO-APPLY.
         END.
         ASSIGN POLCOM.Status_Code = Rd_Status
                POLCOM.Status_Date = TODAY.

         IF Product.ALProduct THEN DO:
             FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
             IF NOT AVAILABLE SMAALP THEN do:
                 MESSAGE "SMAALP Not Found".
                 RETURN NO-APPLY.
             END.
             ASSIGN SMAALP.PolApl = Tg_APL
                    ENTRY(1,SMAALP.Wrn_Detail,"|") = (IF Tg_skip THEN "Y" ELSE "").
         END.
         ELSE DO:
             ASSIGN Polcom.OtherData = DQ-SETENTRY("SkipWarning",Polcom.OtherData,STRING(Tg_Skip),"="). 
         END.
         FIND CURRENT Polcom NO-LOCK NO-ERROR.
   END.
   ELSE ASSIGN PL_CANCEL = TRUE.
   APPLY "CLOSE" TO THIS-PROCEDURE.


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Lc_prod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Lc_prod MAIN-WIN
ON HELP OF Lc_prod IN FRAME MAIN-FRAME /* Product */
DO:
  DEF VAR LC_RESULT AS CHAR          NO-UNDO.
  ASSIGN LC_RESULT = "".
  /*RUN help\alpprod.w (FALSE, INPUT-OUTPUT LC_RESULT). */
  RUN help\WrnProd.w (FALSE, INPUT-OUTPUT LC_RESULT).

  IF LC_RESULT <> "" THEN DO:
     Assign LC_PROD:SCREEN-VALUE = ENTRY(1,LC_RESULT).
     APPLY "LEAVE" TO LC_PROD.
  END.
 
 /*&SCOPED-DEFINE  DESC-FIELD    LC_PRODUCT
  &SCOPED-DEFINE  DISPLAY-MSG   YES
  {INCL\FldHelp.i "help\alpprod.w (false, INPUT-OUTPUT lc_return)"}
  &UNDEFINE  DESC-FIELD
  &UNDEFINE  DISPLAY-MSG*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Lc_prod MAIN-WIN
ON LEAVE OF Lc_prod IN FRAME MAIN-FRAME /* Product */
DO:
   ASSIGN LC_PROD.
   /*{INCL\IFHelpGo.i}*/
   IF LC_PROD <> "" THEN DO:
      FIND PRODUCT WHERE PRODUCT.PRODUCT = LC_PROD NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODUCT THEN DO:
         ASSIGN LC_PROD:SCREEN-VALUE = ""
                LC_PROD
                LC_Product:SCREEN-VALUE = "".
         APPLY "help" TO SELF.
         RETURN NO-APPLY.
      END.
      LC_Product:SCREEN-VALUE = PRODUCT.PROD_DESC + " (" + PRODUCT.PRODUCT + ")".
  END.
  ELSE DO:
       ASSIGN LC_Product:SCREEN-VALUE = "ALL"
              LI_POL:SCREEN-VALUE = "0"
              LI_POL
              .
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Pol
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Pol MAIN-WIN
ON HELP OF LI_Pol IN FRAME MAIN-FRAME /* Policy */
DO:
  DEF VAR lc_pol        AS CHAR     NO-UNDO.
  lc_pol = STRING(li_pol).
  RUN HELP\SRCH_allPOL.W("FALSE",LC_PROD,INPUT-OUTPUT Lc_POL).
  IF RETURN-VALUE <> "" OR NUM-ENTRIES(Lc_POL) = 1 THEN RETURN "ERROR".
  ASSIGN LC_PROD:SCREEN-VALUE = STRING(ENTRY(2,LC_POL))
         LC_PROD.
  APPLY "LEAVE" TO LC_PROD. 
  ASSIGN LI_POL:SCREEN-VALUE = STRING(ENTRY(1,LC_POL))
         LI_POL. 
  APPLY "LEAVE" TO LI_POL.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Pol MAIN-WIN
ON LEAVE OF LI_Pol IN FRAME MAIN-FRAME /* Policy */
DO:
    DEF VAR LL_HELP     AS LOG      NO-UNDO.

    ASSIGN LI_POL
           LL_HELP = NO.
    IF LI_POL <> 0 THEN DO:
       FIND POLCOM WHERE POLCOM.REC_TYPE = "1"
                     AND POLCOM.PRODUCT = LC_PROD
                     AND POLCOM.POLICY_NO = LI_POL NO-LOCK NO-ERROR.
       IF NOT AVAILABLE POLCOM THEN DO:
          MESSAGE "Invalid Policy Number".
          ASSIGN LL_HELP = YES.
       END.
       IF ll_help THEN DO:
           ASSIGN LI_POL:SCREEN-VALUE = "0"
                 LI_POL.
          APPLY "help" TO SELF.       
          RETURN NO-APPLY.
       END.
       IF INDEX("I,L",POLCOM.Status_Code) = 0 THEN DO:
           MESSAGE "Invalid Policy Status".
           ASSIGN LL_HELP = YES.
       END.
       FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PERSONS THEN DO:
          ASSIGN LC_INSURED:SCREEN-VALUE = "".
          RETURN NO-APPLY.
       END.
       ASSIGN LC_INSURED:SCREEN-VALUE = PERSONS.PER_TITLE + " " + {INCL\FULLNAME.I} + " (" + STRING(PERSONS.PIN) + ")".
       ASSIGN F_SDate             = POLCOM.Status_Date. 
       IF Product.AlProduct THEN   DO:
           FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
           IF NOT AVAILABLE SMAALP THEN do:
               MESSAGE "SMAALP Not Found".
               RETURN  NO-APPLY.
           END.
           ASSIGN Tg_skip             = (ENTRY(1,SMAALP.Wrn_Detail,"|") <> "")
                  Tg_APL              = SMAALP.PolApl
                  Rd_status           = POLCOM.Status_Code
                  Rd_Status:SENSITIVE = YES
                  Tg_APL:SENSITIVE    = YES.
       END.
       ELSE DO:
           ASSIGN Tg_Skip = (DQ-LOOKUP("SkipWarning",Polcom.OtherData,"","=") = "YES") 
                  Rd_Status:SENSITIVE = NO
                  Tg_APL:SENSITIVE    = NO.
       END.
       
       RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
       IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
       ASSIGN LC_CurCode  = ENTRY(1,LC_Work).
       DISPLAY LC_CurCode F_SDate  Rd_status Tg_skip  Tg_APL WITH FRAME MAIN-FRAME.
    END.
    ELSE RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Rd_status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Rd_status MAIN-WIN
ON VALUE-CHANGED OF Rd_status IN FRAME MAIN-FRAME
DO:
  ASSIGN {&SELF-NAME}.
  IF {&SELF-NAME} <> LC_prv_stat THEN ASSIGN F_SDATE = TODAY.
                                 ELSE ASSIGN F_SDATE = ld_prv_sdate.
  DISPLAY F_SDATE WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Tg_APL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Tg_APL MAIN-WIN
ON VALUE-CHANGED OF Tg_APL IN FRAME MAIN-FRAME /* Automatic Premium Loan */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Tg_skip
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Tg_skip MAIN-WIN
ON VALUE-CHANGED OF Tg_skip IN FRAME MAIN-FRAME /* Skip Warnings */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

{incl\TM-MainX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN  _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
  THEN DELETE WIDGET MAIN-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN  _DEFAULT-ENABLE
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
  DISPLAY Lc_prod LC_Product LI_Pol LC_INSURED LC_CurCode Rd_status Tg_APL 
          Tg_skip F_SDate 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE Lc_prod LI_Pol Tg_skip B_DONE B_Cancel 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/* -----------------------------------------------------------
     Purpose:     
-------------------------------------------------------------*/

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTables MAIN-WIN 
PROCEDURE SetTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF PI_POLSERNO <> 0 THEN DO:
        FIND POLCOM WHERE POLCOM.POL_SERNO = PI_POLSERNO NO-LOCK NO-ERROR.
        IF AVAILABLE polcom THEN DO:
            FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
            IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
            FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
            IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
            IF Product.ALProduct THEN DO:
                FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                IF NOT AVAILABLE SMAALP THEN DO:
                    MESSAGE "SMAALP Not Found".
                    RETURN  "ERROR".
                END.
                ASSIGN Rd_status:SENSITIVE = YES
                       Tg_APL:SENSITIVE    = YES
                       Tg_skip             = (ENTRY(1,SMAALP.Wrn_Detail,"|") <> "")
                       Tg_APL              = SMAALP.PolApl
                       Rd_status           = POLCOM.Status_Code.
            END.
            ELSE DO:
                ASSIGN Tg_Skip = (DQ-LOOKUP("SkipWarning",Polcom.OtherData,"","=") = "YES") .
            END.
                
            
            ASSIGN LI_Pol         = POLCOM.POLICY_NO
                   Lc_prod        = POLCOM.PRODUCT
                   LC_Product     = (PRODUCT.PROD_DESC + " (" + PRODUCT.PRODUCT + ")")
                   LC_INSURED     = (PERSONS.PER_TITLE + " " + {INCL\FULLNAME.I} + " (" + STRING(PERSONS.PIN) + ")")
                   /*  F_SDate        = POLCOM.Status_Date
                   Rd_status      = POLCOM.Status_Code  */
                   LC_prv_stat    = POLCOM.Status_Code
                   Ld_prv_sdate   = POLCOM.Status_Date
                   F_SDate        = POLCOM.Status_Date.

            RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
             IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
            ASSIGN LC_CurCode  = ENTRY(1,LC_Work).
        END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

