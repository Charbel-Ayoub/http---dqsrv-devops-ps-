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
/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 /*DEF PARAMETER BUFFER POLCOM  FOR POLCOM.*/
 DEF INPUT PARAMETER PI_POLSERNO AS INT NO-UNDO.
 DEF INPUT PARAMETER P_Action    AS CHAR NO-UNDO.
 DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
 DEF OUTPUT PARAMETER PL_CANCEL AS LOG  NO-UNDO.
&ELSE
 DEF VAR P_Action      AS CHAR  INIT "Edit" NO-UNDO.
 DEF VAR PI_POLSERNO   AS INT   NO-UNDO.
 DEF VAR PL_CANCEL  AS LOG  NO-UNDO.
 ASSIGN PC_POLSERNO = 293
 FIND POLCOM WHERE POLCOM.Pol_SerNo = 293 NO-ERROR.
 IF AVAILABLE POLCOM THEN ENTITY-RECID = RECID(POLCOM).
                     ELSE ENTITY-RECID = ?.
&ENDIF

&SCOPED-DEFINE LETTER-EQUAL-DLM     "="
&SCOPED-DEFINE LETTER-SEPAR-DLM     "|"

DEF VAR LC_Waction          AS CHAR          NO-UNDO.
DEF VAR LI_SERIAL           AS INT           NO-UNDO.
DEF VAR LC_TYPE             AS CHAR          NO-UNDO.
DEF VAR LC_lang             AS CHAR          NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Lc_prod LI_Pol LI_receipt cb_action LD_Date ~
B_DONE B_Cancel 
&Scoped-Define DISPLAYED-OBJECTS Lc_prod LC_Product LI_Pol LC_INSURED ~
LC_CurCode LI_receipt cb_action LD_Date 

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

DEFINE VARIABLE cb_action AS CHARACTER FORMAT "X(256)":U 
     LABEL "Warning Action" 
     VIEW-AS COMBO-BOX INNER-LINES 9
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 46 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "C/Y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 48.6 BY 1 TOOLTIP "Policy Currency"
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

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "Warning Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13.2 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Pol AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Policy" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13.2 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_receipt AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Receipt" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13.2 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-163
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 96.2 BY 2.19.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Lc_prod AT ROW 1.29 COL 17 COLON-ALIGNED AUTO-RETURN 
     LC_Product AT ROW 1.29 COL 32.4 NO-LABEL
     LI_Pol AT ROW 2.48 COL 17 COLON-ALIGNED AUTO-RETURN 
     LC_INSURED AT ROW 2.48 COL 30.4 COLON-ALIGNED NO-LABEL
     LC_CurCode AT ROW 3.62 COL 46.8 COLON-ALIGNED
     LI_receipt AT ROW 3.67 COL 17 COLON-ALIGNED AUTO-RETURN 
     cb_action AT ROW 4.95 COL 17.4 COLON-ALIGNED
     LD_Date AT ROW 4.95 COL 81.8 COLON-ALIGNED AUTO-RETURN 
     B_DONE AT ROW 7.24 COL 24.4 HELP
          "Save Record & Exit"
     B_Cancel AT ROW 7.24 COL 56.6 HELP
          "Abort Update & Exit"
     RECT-163 AT ROW 6.81 COL 2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 98.4 BY 8.43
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
         TITLE              = "Generate Manual Warning Letter"
         COLUMN             = 31.2
         ROW                = 6.62
         HEIGHT             = 8.43
         WIDTH              = 98.6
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
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_INSURED IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR RECTANGLE RECT-163 IN FRAME MAIN-FRAME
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
         RUN VALID_WRN.
         IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
         LL_Work = NO.
         MESSAGE "Sure You Want To Proceed?" 
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            UPDATE LL_Work.
         IF NOT LL_Work THEN RETURN NO-APPLY.
         RUN OLD_warnings.
         IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   END.
   ELSE ASSIGN PL_CANCEL = TRUE.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cb_action
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cb_action MAIN-WIN
ON VALUE-CHANGED OF cb_action IN FRAME MAIN-FRAME /* Warning Action */
DO:
   ASSIGN {&SELF-NAME}.
   {incl\GETCOMBO.I LC_Waction CB_action}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Lc_prod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Lc_prod MAIN-WIN
ON HELP OF Lc_prod IN FRAME MAIN-FRAME /* Product */
DO:
  DEF VAR LC_RESULT AS CHAR          NO-UNDO.
  ASSIGN LC_RESULT = "".
  RUN help\alpprod.w (false, INPUT-OUTPUT LC_RESULT).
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
  ELSE do:
       ASSIGN LC_Product:SCREEN-VALUE = "ALL"
              LI_POL:SCREEN-VALUE = "0"
              LI_POL
              .
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Date MAIN-WIN
ON LEAVE OF LD_Date IN FRAME MAIN-FRAME /* Warning Date */
DO:
  ASSIGN {&self-name}.
  IF LD_Date = ? OR LD_Date > TODAY THEN DO:
      MESSAGE "Invalid Warning Date!" VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Pol
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Pol MAIN-WIN
ON HELP OF LI_Pol IN FRAME MAIN-FRAME /* Policy */
DO:
  DEF VAR lc_pol        AS CHAR     NO-UNDO.
  lc_pol = string(li_pol).
  RUN HELP\SRCH_allPOL.W("FALSE",LC_PROD,INPUT-output Lc_POL).
  IF RETURN-VALUE <> "" OR num-entries(Lc_POL) = 1 THEN RETURN "ERROR".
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
       IF INDEX("I,L",POLCOM.Status_Code) = 0 THEN DO:
           MESSAGE "Invalid Policy Status".
           ASSIGN LL_HELP = YES.
       END.
       IF ll_help THEN DO:
           ASSIGN LI_POL:SCREEN-VALUE = "0"
                 LI_POL.
          APPLY "help" TO SELF.       
          RETURN NO-APPLY.
       END.
       FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PERSONS THEN DO:
          ASSIGN LC_INSURED:SCREEN-VALUE = "".
          RETURN NO-APPLY.
       END.
       ASSIGN LC_INSURED:SCREEN-VALUE = PERSONS.PER_TITLE + " " + {INCL\FULLNAME.I} + " (" + STRING(PERSONS.PIN) + ")".
       RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
       IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
       ASSIGN LC_CurCode:SCREEN-VALUE  = ENTRY(1,LC_Work)
              LC_CURCODE.
    END.
    ELSE RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_receipt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_receipt MAIN-WIN
ON LEAVE OF LI_receipt IN FRAME MAIN-FRAME /* Receipt */
DO:
    ASSIGN {&self-name}.
    RUN val_rcpt.
    IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE create_letter MAIN-WIN 
PROCEDURE create_letter :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF PARAM  BUFFER warnings FOR warnings.
DEF PARAM  BUFFER polcom   FOR polcom.
DEF OUTPUT PARAMETER     PC_LtrRef   AS CHAR     NO-UNDO.

/*LETTERS FOR 1 & 2 & 3 & 5 ARE DONE IN RB AND THEY ONLY NEED REFCODE & PC_SERNO AS DETAILS*/

/*IF LC_ULPDETAIL <> "" THEN ASSIGN LC_ULPDETAIL = SUBSTR(LC_ULPDETAIL,2).*/

ASSIGN LC_TYPE = WARNINGS.Ltr_Typ
       LC_WORK = ("PC_REFCODE"   + {&LETTER-EQUAL-DLM} + warnings.refercode         + {&LETTER-SEPAR-DLM} +
                  "PC_SERNO"     + {&LETTER-EQUAL-DLM} + STRING(warnings.serialno)) .
       LC_lang = "2".  /* POLCOM.Lang*/

/*IF LC_ULPDETAIL <> "" THEN 
    ASSIGN LC_WORK = LC_WORK  + {&LETTER-SEPAR-DLM} 
                   + "PC_ULPDETAIL" + {&LETTER-EQUAL-DLM} + LC_ULPDETAIL.*/

RUN INSUR\LETTERS\CREATELETTER.P(LC_TYPE + ","+ LC_Lang, BUFFER POLCOM, lc_work, YES, OUTPUT PC_LtrRef).
IF RETURN-VALUE <> "" THEN RETURN "ERROR-LETTER".
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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
  DISPLAY Lc_prod LC_Product LI_Pol LC_INSURED LC_CurCode LI_receipt cb_action 
          LD_Date 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE Lc_prod LI_Pol LI_receipt cb_action LD_Date B_DONE B_Cancel 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE fill_action MAIN-WIN 
PROCEDURE fill_action :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_WORK     AS CHAR     NO-UNDO.
DEF VAR LC_LIST     AS CHAR     NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_WORK = "1,2"
           LC_List = "First Reminder,Warning Letter".
    
    ASSIGN cb_action:PRIVATE-DATA = LC_LIST + "|" + LC_WORK
           LC_Waction = "1".
        
    ASSIGN {INCL\INICOMBO.I CB_Action}
           {INCL\SETCOMBO.I LC_Waction CB_Action}.
           CB_Action:SCREEN-VALUE = cb_action.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OLD_warnings MAIN-WIN 
PROCEDURE OLD_warnings :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_ACTION       AS INT      NO-UNDO.
DEF VAR li_i            AS INT      NO-UNDO.
DEF VAR LI_PRV          AS INT      NO-UNDO.
DEF VAR LC_LtrRef       AS CHAR     NO-UNDO.

DEF BUFFER B-WARNINGS  FOR WARNINGS.
DEF BUFFER BF-WARNINGS FOR WARNINGS.

    ASSIGN LI_ACTION = INT(LC_Waction)
           LI_PRV = LI_RECEIPT - 1.


    /***/
    IF LI_ACTION = 2 THEN DO:
        FIND FIRST BF-WARNINGS WHERE BF-warnings.refercode    = "POL#"   
                                 AND BF-warnings.serialno     = LI_serial
                                 AND BF-WARNINGS.Wrn_Status   = "D"
                                 AND BF-warnings.wrn_Action   = "1" NO-LOCK NO-ERROR.
        IF NOT AVAILABLE BF-WARNINGS THEN DO:
            MESSAGE "First Warning was Not Found! Please Create it Before Proceeding."
                VIEW-AS ALERT-BOX ERROR.
            RETURN "FIRST-WARNING-NOT-AVAIL".
        END.
    END.
    /****/
    
    FIND B-WARNINGS WHERE B-warnings.refercode    = "POL#"        
                      AND B-warnings.serialno     = LI_serial /*LI_RECEIPT */
                      AND B-warnings.extract_date = LD_Date
                      /*AND B-warnings.wrn_action   = LC_Waction*/ NO-LOCK NO-ERROR.
    IF NOT AVAIL B-WARNINGS THEN DO:
        CREATE B-WARNINGS.
        ASSIGN B-warnings.extract_date = LD_Date /*01/01/1900 + LI_I*/
               B-warnings.refercode    = "POL#"
               B-warnings.serialno     = LI_serial
               B-warnings.product      = POLCOM.PRODUCT
               B-warnings.policy_no    = POLCOM.policy_no
               B-warnings.wrn_action   = LC_Waction /*(IF LI_I = 1 THEN "1" ELSE "2")*/
               B-warnings.wrn_status   = "D"
               b-WARNINGS.Ltr_Typ      = (IF LC_Waction = "1" THEN "RM" ELSE "MD").
        RUN CREATE_letter(BUFFER B-WARNINGS,  BUFFER POLCOM, OUTPUT LC_LtrRef).
        ASSIGN b-WARNINGS.Ltr_Ref      = LC_LtrRef.
        RELEASE B-warnings.
    END.
    ELSE DO: 
        MESSAGE "Another Warning Already Exists on that Date!"
            VIEW-AS ALERT-BOX ERROR .
        RETURN "ERROR".
    END.
                
    FOR EACH WARNINGS WHERE WARNINGS.ReferCode    = "POL#"
                        AND WARNINGS.SerialNo     = LI_SERIAL
                        AND warnings.wrn_status   = "W"
                        AND INDEX("1,2",warnings.wrn_Action) > 0
                      NO-LOCK :
       FIND B-WARNINGS WHERE RECID(B-WARNINGS) = RECID(WARNINGS) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF AVAILABLE B-WARNINGS THEN ASSIGN B-WARNINGS.Wrn_Status = "C".
    END.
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
    RUN fill_action.
    IF PI_POLSERNO <> 0  THEN DO:
        FIND POLCOM WHERE POLCOM.POL_SERNO = PI_POLSERNO NO-LOCK NO-ERROR.
        IF AVAILABLE polcom THEN DO:
            FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
            IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
            FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
            IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
            FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAILABLE SMAALP THEN do:
                MESSAGE "SMAALP Not Found".
                RETURN  "ERROR".
            END.
            ASSIGN LI_Pol         = POLCOM.POLICY_NO
                   Lc_prod        = POLCOM.PRODUCT
                   LC_Product     = (PRODUCT.PROD_DESC + " (" + PRODUCT.PRODUCT + ")")
                   LC_INSURED     = (PERSONS.PER_TITLE + " " + {INCL\FULLNAME.I} + " (" + STRING(PERSONS.PIN) + ")").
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE VALID_WRN MAIN-WIN 
PROCEDURE VALID_WRN :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
FIND PRODUCT WHERE PRODUCT.PRODUCT = LC_PROD NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN DO:
    MESSAGE "Invalid Product".
    RETURN "error".
END.
FIND POLCOM WHERE POLCOM.REC_TYPE = "1"
                     AND POLCOM.PRODUCT = LC_PROD
                     AND POLCOM.POLICY_NO = LI_POL NO-LOCK NO-ERROR.
IF NOT AVAILABLE POLCOM THEN DO:
  MESSAGE "Invalid Policy Number".
  RETURN "error".
END.
RUN val_rcpt.
IF RETURN-VALUE <> "" THEN RETURN "error".

ASSIGN LD_Date.
IF LD_Date = ? OR LD_Date > TODAY THEN DO:
    MESSAGE "Invalid Warning Date!" VIEW-AS ALERT-BOX ERROR.
    RETURN "ERROR".
END.

IF LC_Waction = "1" THEN DO:
   FIND FIRST WARNINGS WHERE WARNINGS.ReferCode    = "POL#"
                         AND WARNINGS.SerialNo     = LI_SERIAL
                         AND warnings.wrn_status   = "D"
                         AND warnings.wrn_Action   = "2"
                       NO-LOCK NO-ERROR.
   IF AVAILABLE WARNINGS THEN DO:
       MESSAGE "Second Warning Record Already exists!".
       RETURN "error".
   END.
END.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE val_rcpt MAIN-WIN 
PROCEDURE val_rcpt :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME main-frame:
    DEF BUFFER B-UNPAID FOR UNPAID.
    ASSIGN li_serial = 0.
    FOR EACH SUBFYL WHERE SUBFYL.Product   = Lc_prod
                      AND SUBFYL.Policy_No = LI_Pol
                      AND SUBFYL.Endors_No = LI_receipt NO-LOCK,
        EACH UNPAID WHERE UNPAID.refercode  = "POL#"
                      AND UNPAID.serialno   = SUBFYL.SUB_SERNO 
                      AND UNPAID.Prm_Status = "U" NO-LOCK:

        FIND B-UNPAID WHERE B-UNPAID.serialno  = UNPAID.serialno 
                        AND B-UNPAID.refercode = "APS#" NO-LOCK NO-ERROR.
        IF AVAIL B-UNPAID THEN NEXT.

        ASSIGN LI_SERIAL = UNPAID.serialno.
        LEAVE.
    END.
    IF LI_SERIAL = 0 THEN DO:
       MESSAGE "Invalid Receipt Number".
       ASSIGN LI_receipt:SCREEN-VALUE = STRING(0)
              LI_receipt.
       RETURN "error".
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

