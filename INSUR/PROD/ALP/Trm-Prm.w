&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE SHARED TEMP-TABLE T-POLCOM NO-UNDO LIKE POLCOM.
DEFINE SHARED TEMP-TABLE T-SMAALP NO-UNDO LIKE SMAALP
       FIELD MAX_CHILD     AS INT
       FIELD CVR_DTHPTD    AS CHAR
       FIELD CVR_DTHACC    AS LOG
       FIELD CVR_PTDACC    AS CHAR
       FIELD CVR_DTHWAR    AS LOG
       FIELD CVR_PTDWAR    AS CHAR
       FIELD CVR_ACC_RATE  AS DEC
       FIELD CVR_WAR_RATE  AS DEC
       FIELD Fleet_Main    AS CHAR
       FIELD Fleet_Strno   AS INT.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
  The Name of the .w must be the same  saved on the TABTREE table
         File: KYN-PRM.w
  Description: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
DEFINE INPUT PARAMETER hParent AS HANDLE.
DEFINE INPUT PARAMETER p_action AS CHAR.

/* Local Variable Definitions ---                                       */
&SCOPED-DEFINE MODULE           SMAALP    /* Change to desired module name*/
&SCOPED-DEFINE MAIN-TABLE       T-SMAALP      /* Change to desired main table */
/* &SCOPED-DEFINE MANDATORY-LIST */
&SCOPED-DEFINE RETURN-LIST      T-POLCOM.Pay_Frq
&SCOPED-DEFINE CAPS-LIST        
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE B-CANCEL         yes
&SCOPED-DEFINE MAX-CHAR-SIZE    240
&SCOPED-DEFINE MAX-NBR-LINES    4
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

{incl\TM-InitX.i}
{incl\GetProg.i}            /* Forward Declaration */

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN

&ELSE
    {incl\UIBisRUN.i}
&ENDIF
{INSUR\PROD\ALPSTR.I "SHARED"}
DEF SHARED VAR LL_RECMODIFIED AS LOG    NO-UNDO.
DEF SHARED VAR Lc_FleetMain     AS CHAR   NO-UNDO.
DEF SHARED VAR Li_FleetStrNo    AS INT    NO-UNDO.

DEF VAR LH_LASTENTRY    AS HANDLE   NO-UNDO.
DEF VAR iNbrPayments    AS INT      NO-UNDO.
DEF VAR dMinPremium     AS DEC      NO-UNDO.
DEF VAR dMaxPremium     AS DEC      NO-UNDO.
DEF VAR li_dec          AS INT      NO-UNDO.

/***** variables for the validation****/
DEF VAR LC_SELF     AS CHAR     NO-UNDO.
DEF VAR PC_MSG      AS CHAR     NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-POLCOM

/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define FIELDS-IN-QUERY-MAIN-FRAME T-POLCOM.Anl_Premium ~
T-POLCOM.Pay_Frq T-POLCOM.Net_Frq 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-FRAME T-POLCOM.Anl_Premium ~
T-POLCOM.Pay_Frq 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-FRAME T-POLCOM
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-FRAME T-POLCOM
&Scoped-define QUERY-STRING-MAIN-FRAME FOR EACH T-POLCOM SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH T-POLCOM SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME T-POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME T-POLCOM


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS T-POLCOM.Anl_Premium T-POLCOM.Pay_Frq 
&Scoped-define ENABLED-TABLES T-POLCOM
&Scoped-define FIRST-ENABLED-TABLE T-POLCOM
&Scoped-Define DISPLAYED-FIELDS T-POLCOM.Anl_Premium T-POLCOM.Pay_Frq ~
T-POLCOM.Net_Frq 
&Scoped-define DISPLAYED-TABLES T-POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE T-POLCOM
&Scoped-Define DISPLAYED-OBJECTS LC_CurDesc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_CurDesc 
&Scoped-define List-2 T-POLCOM.Anl_Premium T-POLCOM.Pay_Frq ~
T-POLCOM.Net_Frq 
&Scoped-define List-4 T-POLCOM.Anl_Premium T-POLCOM.Pay_Frq 
&Scoped-define List-6 T-POLCOM.Anl_Premium T-POLCOM.Pay_Frq ~
T-POLCOM.Net_Frq 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE VARIABLE LC_CurDesc AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 8.2 BY 1 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-73
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 122 BY 6.24.

DEFINE RECTANGLE RECT-82
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 42.8 BY 5.05.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-FRAME FOR 
      T-POLCOM SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     T-POLCOM.Anl_Premium AT ROW 3.33 COL 30.8 COLON-ALIGNED
          LABEL "Annual Premium" FORMAT ">>>,>>>,>>>,>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 18.2 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-POLCOM.Pay_Frq AT ROW 3.19 COL 73.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Yearly", "Y":U,
"Half-yearly", "H":U,
"Quarterly", "Q":U,
"Monthly", "M":U,
"Single Premium", "S":U
          SIZE 18.8 BY 4.19
          FGCOLOR 1 FONT 4
     T-POLCOM.Net_Frq AT ROW 4.38 COL 93 COLON-ALIGNED NO-LABEL AUTO-RETURN  FORMAT ">>>,>>>,>>>,>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 18.2 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LC_CurDesc AT ROW 3.33 COL 50.6 COLON-ALIGNED NO-LABEL
     RECT-73 AT ROW 2 COL 5.4
     RECT-82 AT ROW 2.76 COL 71
     " Frequency" VIEW-AS TEXT
          SIZE 11.6 BY .67 AT ROW 2.43 COL 74.4
          FGCOLOR 12 FONT 4
     " Regular Premium" VIEW-AS TEXT
          SIZE 17.4 BY .67 AT ROW 1.67 COL 6.8
          FGCOLOR 12 FONT 4
     "Premium" VIEW-AS TEXT
          SIZE 10.8 BY .67 AT ROW 3.62 COL 94.6
          FONT 6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1.14 ROW 10
         SIZE 128.2 BY 11.76
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Temp-Tables and Buffers:
      TABLE: T-POLCOM T "SHARED" NO-UNDO ims POLCOM
      TABLE: T-SMAALP T "SHARED" NO-UNDO ims SMAALP
      ADDITIONAL-FIELDS:
          FIELD MAX_CHILD     AS INT
          FIELD CVR_DTHPTD    AS CHAR
          FIELD CVR_DTHACC    AS LOG
          FIELD CVR_PTDACC    AS CHAR
          FIELD CVR_DTHWAR    AS LOG
          FIELD CVR_PTDWAR    AS CHAR
          FIELD CVR_ACC_RATE  AS DEC
          FIELD CVR_WAR_RATE  AS DEC
          FIELD Fleet_Main    AS CHAR
          FIELD Fleet_Strno   AS INT
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* SUPPRESS Window definition (used by the UIB) 
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Premium Informations"
         COLUMN             = 84.4
         ROW                = 8.29
         HEIGHT             = 20.81
         WIDTH              = 128.6
         MAX-HEIGHT         = 27.67
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 27.67
         VIRTUAL-WIDTH      = 160
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         FONT               = 0
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
                                                                        */
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME
ASSIGN MAIN-WIN = CURRENT-WINDOW.




/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
   Custom                                                               */
/* SETTINGS FOR FILL-IN T-POLCOM.Anl_Premium IN FRAME MAIN-FRAME
   2 4 6 EXP-LABEL EXP-FORMAT                                           */
/* SETTINGS FOR FILL-IN LC_CurDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN T-POLCOM.Net_Frq IN FRAME MAIN-FRAME
   NO-ENABLE 2 6 EXP-LABEL EXP-FORMAT                                   */
/* SETTINGS FOR RADIO-SET T-POLCOM.Pay_Frq IN FRAME MAIN-FRAME
   2 4 6                                                                */
/* SETTINGS FOR RECTANGLE RECT-73 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-82 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _TblList          = "Temp-Tables.T-POLCOM"
     _Query            is OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON END-ERROR OF MAIN-WIN /* Premium Informations */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Premium Informations */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  
  RUN CloseWindow IN hParent.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-POLCOM.Anl_Premium
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-POLCOM.Anl_Premium MAIN-WIN
ON LEAVE OF T-POLCOM.Anl_Premium IN FRAME MAIN-FRAME /* Annual Premium */
DO:
  ASSIGN LC_SELF = SELF:TABLE + "." + SELF:NAME.
  IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
  ASSIGN {&SELF-NAME}.
  RUN INSUR\PROD\ALP\KYN-VAL.P(LC_SELF,OUTPUT PC_MSG).
  IF PC_MSG <> "" THEN DO:
      MESSAGE PC_MSG.
      RETURN NO-APPLY.
  END.
/*   IF {&SELF-NAME} = 0 THEN DO:           */
/*       MESSAGE "Premium Cannot Be Zero".  */
/*       RETURN NO-APPLY.                   */
/*   END.                                   */
  ASSIGN T-SMAALP.Income = {&SELF-NAME} * 10
         T-SMAALP.PrmPct = 10.
  RUN Frq_values.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-POLCOM.Net_Frq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-POLCOM.Net_Frq MAIN-WIN
ON LEAVE OF T-POLCOM.Net_Frq IN FRAME MAIN-FRAME /* Net_Frq */
DO:
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-POLCOM.Pay_Frq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-POLCOM.Pay_Frq MAIN-WIN
ON VALUE-CHANGED OF T-POLCOM.Pay_Frq IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_SELF = SELF:TABLE + "." + SELF:NAME.
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&self-name}.
   RUN Frq_values.
/*   RUN INSUR\PROD\ALP\KYN-VAL.P(LC_SELF,OUTPUT PC_MSG).
   IF PC_MSG <> "" THEN DO:
       MESSAGE PC_MSG.
       RETURN NO-APPLY.
   END.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE DO:
    IF P_ACTION <> "VIEW" THEN DO:
       LH_LASTENTRY = FOCUS:HANDLE.
       IF VALID-HANDLE(LH_LASTENTRY) AND LH_LASTENTRY:TYPE <> "FRAME" THEN DO:
          APPLY "LEAVE" TO LH_LASTENTRY.
       END.
    END.
    RUN CLOSE_PROG.
    RUN disable_UI.
END.
/*
ON ENTRY ANYWHERE DO:
   LH_LASTENTRY = SELF.
END.
*/
/**** to apply leave on the radio buttons, combo boxes, check boxes**********/
&IF DEFINED(RETURN-LIST) > 0 &THEN
ON RETURN OF {&RETURN-LIST} DO:
   Assign {&SELF}.
   APPLY "TAB" TO SELF.
END.
&ENDIF

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   
   RUN InitializeVariables.
   RUN enable_UI.
   RUN InitializeWindow.
   IF NOT THIS-PROCEDURE:PERSISTENT THEN WAIT-FOR CLOSE OF THIS-PROCEDURE.
   ELSE DO: 
         APPLY "ENTRY" TO FRAME MAIN-FRAME.
         RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CLOSE_PROG MAIN-WIN 
PROCEDURE CLOSE_PROG :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
IF P_ACTION = "VIEW" THEN RETURN "".
ASSIGN T-SMAALP.SAR_Type      = "M". /* THIS MEANS THE SUM AT RISK IS THE CAPITAL - SOP */
IF T-SMAALP.Bst_Amt > 0 AND T-SMAALP.BSTFND = "" THEN
   ASSIGN T-SMAALP.BSTFND = T-SMAALP.PRMFND.
IF T-SMAALP.Bst_Amt = 0 THEN ASSIGN T-SMAALP.BSTFND = "".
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
  /* Hide all frames. */
  HIDE FRAME MAIN-FRAME.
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

  {&OPEN-QUERY-MAIN-FRAME}
  GET FIRST MAIN-FRAME.
  DISPLAY LC_CurDesc 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-POLCOM THEN 
    DISPLAY T-POLCOM.Anl_Premium T-POLCOM.Pay_Frq T-POLCOM.Net_Frq 
      WITH FRAME MAIN-FRAME.
  ENABLE T-POLCOM.Anl_Premium T-POLCOM.Pay_Frq 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Frq_values MAIN-WIN 
PROCEDURE Frq_values :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
   /*ASSIGN T-POLCOM.Anl_Premium  = ROUND((T-SMAALP.Income * T-SMAALP.PrmPct) / 100,0).*/
   
   RUN INSUR\PROD\ALP\Get_frqprm.P(BUFFER t-stralp,T-POLCOM.Anl_Premium,T-POLCOM.Pay_Frq,
                                   "POL_SERNO=" + STRING(T-POLCOM.POL_SERNO) + "|",
                                   OUTPUT T-POLCOM.Net_Frq).
  
   DISPLAY T-POLCOM.Net_Frq T-POLCOM.Anl_Premium WITH FRAME MAIN-FRAME.
   /*
   RUN INSUR\PROD\ALP\KYN-VAL.P("T-POLCOM.ANL_PREMIUM",OUTPUT PC_MSG).
   IF PC_MSG <> "" THEN DO:
      MESSAGE PC_MSG.
      RETURN "ERROR".
   END.
   */
   RUN INSUR\PROD\ALP\KYN-VAL.P("T-POLCOM.Net_Frq",OUTPUT PC_MSG).
   IF PC_MSG <> "" THEN DO:
      MESSAGE PC_MSG.
      RETURN "ERROR".
   END.
   RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeFrq MAIN-WIN 
PROCEDURE InitializeFrq :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR LL_Yearly          AS LOG       NO-UNDO.
DEF VAR LL_HalfYearly      AS LOG       NO-UNDO.
DEF VAR LL_Quarterly       AS LOG       NO-UNDO.
DEF VAR LL_Monthly         AS LOG       NO-UNDO.
DEF VAR LL_SinglePremium   AS LOG       NO-UNDO.
DEF VAR LL_WORK            AS LOG       NO-UNDO.

DEF BUFFER B-PRODSTR   FOR PRODSTR.
FIND B-PRODSTR WHERE B-PRODSTR.Product = T-POLCOM.Product
                 AND B-PRODSTR.Str_No  = T-POLCOM.Str_No NO-LOCK NO-ERROR.
IF NOT AVAILABLE B-PRODSTR THEN RETURN "ERROR".
 Assign LL_Yearly        = (INDEX(B-PRODSTR.Frq_List, "Y") > 0)
        LL_HalfYearly    = (INDEX(B-PRODSTR.Frq_List, "H") > 0)
        LL_Quarterly     = (INDEX(B-PRODSTR.Frq_List, "Q") > 0)
        LL_Monthly       = (INDEX(B-PRODSTR.Frq_List, "M") > 0)
        LL_SinglePremium = (INDEX(B-PRODSTR.Frq_List, "S") > 0).

DO WITH FRAME MAIN-FRAME:
    IF NOT LL_SinglePremium THEN LL_work = T-POLCOM.Pay_Frq:DISABLE("Single Premium").
    IF NOT LL_MONTHLY       THEN LL_work = T-POLCOM.Pay_Frq:DISABLE("Monthly").
    IF NOT LL_Quarterly     THEN LL_work = T-POLCOM.Pay_Frq:DISABLE("Quarterly").
    IF NOT LL_HalfYearly    THEN LL_work = T-POLCOM.Pay_Frq:DISABLE("Half-yearly").
    IF NOT LL_Yearly        THEN LL_work = T-POLCOM.Pay_Frq:DISABLE("Yearly").
    IF NOT LL_SinglePremium AND NOT LL_MONTHLY AND NOT LL_Quarterly AND NOT LL_HalfYearly 
        THEN LL_work = T-POLCOM.Pay_Frq:ENABLE("Yearly").
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeVariables MAIN-WIN 
PROCEDURE InitializeVariables :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LL_WORK     AS LOG      NO-UNDO.

FIND FIRST T-POLCOM SHARE-LOCK NO-WAIT NO-ERROR.
FIND FIRST T-SMAALP SHARE-LOCK NO-WAIT NO-ERROR.
FIND FIRST T-STRALP NO-LOCK NO-ERROR.

DO WITH FRAME MAIN-FRAME:
/*     ASSIGN LL_work     = T-POLCOM.Pay_Frq:DISABLE("Single Premium"). */
    RUN InitializeFrq.
    RUN lib\GetCYDes.p (T-POLCOM.Cur_Code, no, OUTPUT LC_Work).
    ASSIGN li_dec      = INT(ENTRY(3,LC_Work))
           LC_CurDesc  = ENTRY(2,LC_Work).
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeWindow MAIN-WIN 
PROCEDURE InitializeWindow :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LL_WORK     AS LOG      NO-UNDO.

DO WITH FRAME MAIN-FRAME:
/*      IF AVAILABLE T-STRALP THEN DO:                                                                         */
/*         IF NOT T-STRALP.CmpAnnuityWholeLife THEN ASSIGN LL_WORK = T-SMAALP.Retir_opt:DISABLE("Whole Life"). */
/*                                             ELSE ASSIGN LL_WORK = T-SMAALP.Retir_opt:ENABLE("Whole Life").  */
/*         IF NOT T-STRALP.CmpAnnuityGuarYear  THEN ASSIGN LL_WORK = T-SMAALP.Retir_opt:DISABLE("Annuity").    */
/*                                             ELSE ASSIGN LL_WORK = T-SMAALP.Retir_opt:ENABLE("Annuity").     */
/*     END.                                                                                                    */
/*     IF T-SMAALP.Income = 0 THEN DO:             */
/*         DISABLE ALL WITH FRAME MAIN-FRAME.      */
/*         ASSIGN T-SMAALP.Income:SENSITIVE = TRUE */
/*                T-SMAALP.PrmPct:SENSITIVE = YES. */
/*     END.                                        */
    IF P_ACTION = "VIEW" THEN DISABLE ALL WITH FRAME MAIN-FRAME.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

