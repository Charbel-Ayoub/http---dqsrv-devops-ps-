&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE SHARED TEMP-TABLE T-SUBFYL NO-UNDO LIKE SUBFYL.
DEFINE SHARED TEMP-TABLE T-ULPTRANS NO-UNDO LIKE ULPTRANS.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
  The Name of the .w must be the same  saved on the TABTREE table
         File: Period.w
  Description: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
DEFINE INPUT PARAMETER hParent   AS HANDLE.
DEFINE INPUT PARAMETER P_ACTION  AS CHAR NO-UNDO.

/* Local Variable Definitions ---                                       */
&SCOPED-DEFINE MODULE           TEMPLATE    /* Change to desired module name*/
&SCOPED-DEFINE MAIN-TABLE       POLCOM      /* Change to desired main table */
/*&SCOPED-DEFINE MANDATORY-LIST */
/*&SCOPED-DEFINE RETURN-LIST    */
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE B-CANCEL         YES
&SCOPED-DEFINE MAX-CHAR-SIZE    240
&SCOPED-DEFINE MAX-NBR-LINES    4
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

{incl\TM-InitX.i}
{incl\GetProg.i}            /* Forward Declaration */
{incl\DQ-LOOKUP.i}

/* PARAMETERS DEFINITIONS:                                                */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN

&ELSE
    {incl\UIBisRUN.i}
&ENDIF

DEF SHARED VAR LL_RECMODIFIED   AS LOG          NO-UNDO.
DEF SHARED VAR Lc_FleetMain     AS CHAR         NO-UNDO. 
DEF SHARED VAR Li_FleetStrNo    AS INT          NO-UNDO.
DEF VAR LH_LASTENTRY            AS HANDLE       NO-UNDO.
DEF VAR LC_acc                  AS CHAR         NO-UNDO.
DEF VAR LC_type                 AS CHAR         NO-UNDO.
DEF VAR LD_SOP                  AS DEC          NO-UNDO.
DEF VAR LD_CashValue            AS DEC          NO-UNDO.
DEF VAR LC_ACCK                 AS CHAR INIT "" NO-UNDO.
DEF VAR LI_TrnRef               AS INT          NO-UNDO.
DEF VAR LD_AVAILABLE            AS DEC          NO-UNDO.
DEF VAR LL_ModAmt               AS LOG  INIT NO NO-UNDO.
DEF VAR LL_3UWMember            AS LOG          NO-UNDO.
DEF VAR LD_Date                 AS DATE         NO-UNDO.
DEF VAR LC_FromFund             AS CHAR         NO-UNDO.

/*DEF VAR LD_TransferUnits        AS DEC          NO-UNDO.*/

/* TEMP-TABLES---                                                          */
{INSUR\PROD\ALP\kyn-smaalp.i}
{insur\prod\alp\TRANSACTIONS\alptrn.i "new"} /*T-ORDTRN*/
{insur\prod\alp\TRANSACTIONS\ulptrans.i}     /*TT-ULPTRANS*/
{INSUR\PROD\ALPSTR.I "SHARED"}
{INSUR\FUNDS\PLACEORDER.i "NEW"} /*PLACEORDER*/

DEFINE NEW SHARED TEMP-TABLE T-ORDPLACE NO-UNDO LIKE ORDPLACE.
DEF        SHARED TEMP-TABLE T-POLCOM   NO-UNDO LIKE POLCOM.

DEFINE TEMP-TABLE T-FUNDUNITS NO-UNDO
    FIELD FundCode          AS CHAR
    FIELD FundType          AS CHAR
    FIELD Fund_Status       AS CHAR
    FIELD InitUnits         AS DEC
    FIELD InitAMT           AS DEC    
    FIELD Percentage        AS DEC.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-FUNDUNITS T-ULPTRANS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-FUNDUNITS.FundCode T-FUNDUNITS.InitUnits T-FUNDUNITS.Percentage /*ENABLE T-FUNDUNITS.Percentage*/   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW   
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-FUNDUNITS WHERE T-FUNDUNITS.FundCode <> CB_FromFund                            AND T-FUNDUNITS.Fund_Status <> "S"
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME}     FOR EACH T-FUNDUNITS WHERE T-FUNDUNITS.FundCode <> CB_FromFund                            AND T-FUNDUNITS.Fund_Status <> "S".
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-FUNDUNITS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-FUNDUNITS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define FIELDS-IN-QUERY-MAIN-FRAME T-ULPTRANS.TRN_VDate 
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}
&Scoped-define QUERY-STRING-MAIN-FRAME FOR EACH T-ULPTRANS SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH T-ULPTRANS SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME T-ULPTRANS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME T-ULPTRANS


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS CB_FromFund LD_Transfer MAIN-BRW F_SHARE ~
RS-Type RECT-151 RECT-158 RECT-159 
&Scoped-Define DISPLAYED-FIELDS T-ULPTRANS.TRN_VDate 
&Scoped-define DISPLAYED-TABLES T-ULPTRANS
&Scoped-define FIRST-DISPLAYED-TABLE T-ULPTRANS
&Scoped-Define DISPLAYED-OBJECTS CB_FromFund LD_Unit LD_Transfer F_SHARE ~
ld_totvalue ld_totvalue-2 LD_TransferUnits RS-Type 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE VARIABLE CB_FromFund AS CHARACTER FORMAT "X(256)":U 
     LABEL "Switch From" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 17.4 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE F_SHARE AS DECIMAL FORMAT ">>9.99":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 12.6 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE ld_totvalue AS DECIMAL FORMAT "->>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Cash Value" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ld_totvalue-2 AS DECIMAL FORMAT "->>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Total State of Portfolio" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Transfer AS DECIMAL FORMAT ">>9.99%":U INITIAL 0 
     LABEL "Units" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_TransferUnits AS DECIMAL FORMAT ">>>,>>>,>>9.99<<<":U INITIAL 0 
     LABEL "" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Unit AS DECIMAL FORMAT ">>>,>>>,>>9.99<<<":U INITIAL 0 
     LABEL "Available Units" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 DROP-TARGET NO-UNDO.

DEFINE VARIABLE RS-Type AS CHARACTER INITIAL "P" 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Premium", "P",
"Booster", "B"
     SIZE 34 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-151
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.6 BY 2.24.

DEFINE RECTANGLE RECT-158
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 77.8 BY 10.52.

DEFINE RECTANGLE RECT-159
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 47.2 BY 10.52.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-FUNDUNITS SCROLLING.

DEFINE QUERY MAIN-FRAME FOR 
      T-ULPTRANS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _FREEFORM
  QUERY MAIN-BRW DISPLAY
      T-FUNDUNITS.FundCode      FORMAT "X(10)"              WIDTH 11 LABEL "Funds"
      T-FUNDUNITS.InitUnits     FORMAT "->>>>>>>>9.9<<<<<":U WIDTH 16 LABEL "Value/Units"             
      T-FUNDUNITS.Percentage    FORMAT ">>9.99":U           WIDTH 7  LABEL "Share"      

      /*ENABLE T-FUNDUNITS.Percentage*/
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 41.6 BY 5.29
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     CB_FromFund AT ROW 4.19 COL 16.8 COLON-ALIGNED HELP
          "Investment Profiles"
     T-ULPTRANS.TRN_VDate AT ROW 2.86 COL 16.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17 BY 1.1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     LD_Unit AT ROW 4.19 COL 56 COLON-ALIGNED
     LD_Transfer AT ROW 5.43 COL 16.8 COLON-ALIGNED
     MAIN-BRW AT ROW 6.86 COL 18.8
     F_SHARE AT ROW 7.48 COL 62 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     ld_totvalue AT ROW 6.19 COL 108 COLON-ALIGNED
     ld_totvalue-2 AT ROW 4.29 COL 108 COLON-ALIGNED
     LD_TransferUnits AT ROW 5.43 COL 36.2 COLON-ALIGNED
     RS-Type AT ROW 2.86 COL 38.6 NO-LABEL
     RECT-151 AT ROW 6.81 COL 61.4
     RECT-158 AT ROW 2.14 COL 2.8
     RECT-159 AT ROW 2.14 COL 81.6
     "Share %" VIEW-AS TEXT
          SIZE 11.6 BY .67 AT ROW 6.62 COL 64.6
          FGCOLOR 4 FONT 6
     "Switch To:" VIEW-AS TEXT
          SIZE 12 BY .67 AT ROW 6.76 COL 6.2
     "Transaction Information" VIEW-AS TEXT
          SIZE 23.6 BY .67 AT ROW 1.81 COL 5.4
          FGCOLOR 12 FONT 4
     "Account Information" VIEW-AS TEXT
          SIZE 19.8 BY .67 AT ROW 1.81 COL 84.2
          FGCOLOR 12 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1.2 ROW 9.95
         SIZE 128.2 BY 11.81
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Temp-Tables and Buffers:
      TABLE: T-SUBFYL T "SHARED" NO-UNDO ims SUBFYL
      TABLE: T-ULPTRANS T "SHARED" NO-UNDO ims ULPTRANS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* SUPPRESS Window definition (used by the UIB) 
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Switching Funds"
         COLUMN             = -4.8
         ROW                = 8.1
         HEIGHT             = 21.1
         WIDTH              = 129
         MAX-HEIGHT         = 35.67
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 35.67
         VIRTUAL-WIDTH      = 204.8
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
/* BROWSE-TAB MAIN-BRW LD_Transfer MAIN-FRAME */
/* SETTINGS FOR FILL-IN ld_totvalue IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ld_totvalue-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_TransferUnits IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Unit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN T-ULPTRANS.TRN_VDate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
    FOR EACH T-FUNDUNITS WHERE T-FUNDUNITS.FundCode <> CB_FromFund
                           AND T-FUNDUNITS.Fund_Status <> "S".
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _TblList          = "Temp-Tables.T-ULPTRANS"
     _Query            is OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON END-ERROR OF MAIN-WIN /* Switching Funds */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON U1 OF MAIN-WIN /* Switching Funds */
DO:
 RUN SAVE_trans.
 IF RETURN-VALUE <> "" THEN MESSAGE "Error in Saving Process!".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Switching Funds */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  
  RUN CloseWindow IN hParent.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_FromFund
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_FromFund MAIN-WIN
ON VALUE-CHANGED OF CB_FromFund IN FRAME MAIN-FRAME /* Switch From */
DO:               
    ASSIGN CB_FromFund.
    {incl\GETCOMBO.I LC_FromFund CB_FromFund}.
    RUN Clear_Perc.
    ASSIGN F_SHARE = 0
           F_SHARE:SCREEN-VALUE = "0".

    OPEN QUERY MAIN-BRW
        FOR EACH T-FUNDUNITS WHERE T-FUNDUNITS.FundCode <> CB_FromFund
                               AND T-FUNDUNITS.Fund_Status <> "S".

    ASSIGN LD_Unit = 0.
    FIND T-FUNDUNITS WHERE T-FUNDUNITS.FundCode = CB_FromFund NO-LOCK NO-ERROR.
    IF AVAIL T-FUNDUNITS THEN DO:
        ASSIGN LD_Unit                       = IF T-FUNDUNITS.Fundtype <> "1" THEN MAXIMUM(T-FUNDUNITS.InitUnits,0)  ELSE MAXIMUM(T-FUNDUNITS.InitAMT,0) 
               LD_Unit:SCREEN-VALUE          = STRING(LD_Unit,">>>,>>>,>>9.9<<<<<") /*STRING(LD_Unit,">,>>>,>>9.999") */          
               ld_unit:LABEL                 = IF T-FUNDUNITS.Fundtype <> "1" THEN "Available Units" ELSE "Available Amount"
               LD_Transfer:LABEL             = IF T-FUNDUNITS.Fundtype <> "1" THEN "Units" ELSE "Amount"
               LD_Transfer:SCREEN-VALUE      = "0"
               LD_Transfer                   = 0
               LD_TransferUnits:SCREEN-VALUE = "0"
               LD_TransferUnits.
    END.
    ELSE DO:
        RETURN "ERROR".
    END.        
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_SHARE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_SHARE MAIN-WIN
ON LEAVE OF F_SHARE IN FRAME MAIN-FRAME
DO:
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN 
    ASSIGN LL_RECMODIFIED = TRUE
           {&SELF-NAME}.

    IF F_Share > 100 THEN DO:
        MESSAGE "Invalid share.".
        RETURN NO-APPLY.
    END.

    IF AVAIL T-FUNDUNITS THEN 
        ASSIGN T-FUNDUNITS.Percentage = f_share.
    
    MAIN-BRW:REFRESH().
    APPLY "ENTRY" TO MAIN-BRW.                  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_SHARE MAIN-WIN
ON RETURN OF F_SHARE IN FRAME MAIN-FRAME
DO:
    APPLY "LEAVE" TO SELF.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Transfer
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Transfer MAIN-WIN
ON LEAVE OF LD_Transfer IN FRAME MAIN-FRAME /* Units */
DO:
    ASSIGN {&SELF-NAME}
           LD_TransferUnits = (LD_Unit * {&SELF-NAME}) / 100.
    IF LD_Transfer <> 0 AND LD_Unit = 0 THEN DO:
        MESSAGE "No Available Units.".
        RETURN NO-APPLY.
    END.
    ELSE IF LD_Transfer > 100 THEN DO:
        MESSAGE "Units can not be greater than 100%".
        RETURN NO-APPLY.
    END.

    DISPLAY LD_TransferUnits WITH FRAME MAIN-FRAME.
    MAIN-BRW:REFRESH().
    APPLY "ENTRY" TO MAIN-BRW.                  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
    ASSIGN F_SHARE = (IF AVAILABLE T-FUNDUNITS THEN T-FUNDUNITS.Percentage ELSE 0).
    DISPLAY F_SHARE WITH FRAME MAIN-FRAME.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RS-Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RS-Type MAIN-WIN
ON VALUE-CHANGED OF RS-Type IN FRAME MAIN-FRAME
DO:
    ASSIGN {&SELF-NAME}.
    RUN Fill_Funds.
    APPLY "VALUE-CHANGED" TO CB_FromFund.    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ULPTRANS.TRN_VDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ULPTRANS.TRN_VDate MAIN-WIN
ON LEAVE OF T-ULPTRANS.TRN_VDate IN FRAME MAIN-FRAME /* Value Date */
DO:
    /*
    ASSIGN {&SELF-NAME}.
    RUN SET_Sop.
    IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.        

    RUN Fill_Funds.        
    IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.

    ASSIGN F_SHARE = 0
           F_SHARE:SCREEN-VALUE = "0".

    APPLY "VALUE-CHANGED" TO CB_FromFund.    
    */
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

ON 'U1':U ANYWHERE DO:
     RUN SAVE_trans.            
     IF RETURN-VALUE <> "" THEN 
        MESSAGE "Error in Saving Process!".
END.

/* ON ENTRY ANYWHERE DO:                                                         */
/*     /*** IN CASE THERE IS ANY ENTRY TO A FILED U HAVE TO ASSIGN THIS VARIABLE */
/*         IN THE ENTRY OF THE FIELD ***/                                        */
/*    LH_LASTENTRY = SELF.                                                       */
/* END.                                                                          */
   
/**** to apply leave on the radio buttons, combo boxes, check boxes*******
      if desired u add in definition section &SCOPED-DEFINE RETURN-LIST 
      with the desired fields ******
***/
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
   IF RETURN-VALUE <> "" THEN do:
      APPLY "CLOSE" TO  THIS-PROCEDURE.
      RETURN "error".
   END.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Cancel-Order MAIN-WIN 
PROCEDURE Cancel-Order :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER  LL_PLACE      AS LOG  NO-UNDO.

DEF BUFFER B-ORDHDR FOR ORDHDR.
DEF BUFFER B-ORDDET FOR ORDDET.

DEF VAR LC_ACCKEY       AS CHAR NO-UNDO.
DEF VAR LI_I            AS INT  NO-UNDO.

ASSIGN LL_PLACE   = YES
       LC_ACCKEY  = T-POLCOM.PRODUCT + "/" + STRING(T-POLCOM.POLICY_NO) + "/".
        
CANCL-ORDER:
DO TRANSACTION 
   ON ERROR  UNDO CANCL-ORDER, RETURN "ERROR"
   ON ENDKEY UNDO CANCL-ORDER, RETURN "ERROR"
   ON STOP   UNDO CANCL-ORDER, RETURN "ERROR"
   ON QUIT   UNDO CANCL-ORDER, RETURN "ERROR":

   FOR EACH ORDHDR WHERE ORDHDR.PIN = T-POLCOM.PIN
                     AND ORDHDR.ACC_KEY BEGINS LC_ACCKEY
                     AND ORDHDR.ORDHDR_Status = "W" NO-LOCK:         

         ASSIGN LL_PLACE = YES.
         IF ORDHDR.Trns_Type = "8" THEN DO:
             ASSIGN LL_PLACE = NO.
             FIND FIRST B-ORDDET WHERE B-ORDDET.Fiscal_Year = ORDHDR.Fiscal_Year
                                   AND B-ORDDET.Station_No  = ORDHDR.Station_No
                                   AND B-ORDDET.Order_No    = ORDHDR.Order_No
                                   AND B-ORDDET.ORDDET_Status = "P" NO-LOCK NO-ERROR.
             IF AVAIL B-ORDDET THEN DO:
                MESSAGE "There is at least one Processed Order! Cannot Cancel Previous Switching Orders!"
                    VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             
             LL_Work = NO.
             LC_WORK = "This Switching Operation Will Cancel The Previous Switching Orders".
             MESSAGE LC_WORK VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO TITLE "Please Confirm..."
                     UPDATE LL_Work.
             IF NOT LL_Work THEN RETURN "ERROR".
            
            FIND B-ORDHDR WHERE RECID(B-ORDHDR) = RECID(ORDHDR) EXCLUSIVE NO-WAIT NO-ERROR.
            IF NOT AVAILABLE B-ORDHDR THEN DO:
                IF LOCKED B-ORDHDR THEN UNDO CANCL-ORDER,RETURN "Order is Locked".
                UNDO CANCL-ORDER,RETURN "Order not Found".
            END.
            FOR EACH B-ORDDET WHERE B-ORDDET.Fiscal_Year = ORDHDR.Fiscal_Year
                                AND B-ORDDET.Station_No  = ORDHDR.Station_No
                                AND B-ORDDET.Order_No    = ORDHDR.Order_No
                            NO-LOCK,
                EACH FUNDS WHERE FUNDS.FUNDCODE = B-ORDDET.FUNDCODE
                             AND FUNDS.FundType  <> "3"
                            NO-LOCK:
                FIND ORDDET WHERE RECID(ORDDET) = RECID(B-ORDDET) EXCLUSIVE NO-WAIT NO-ERROR.
                IF NOT AVAILABLE ORDDET THEN DO:
                    IF LOCKED ORDDET THEN UNDO CANCL-ORDER,RETURN "Order Detail is Locked".
                    UNDO CANCL-ORDER,RETURN "Order Detail not Found".
                END.
                IF ORDDET.ORDORG_UNIT <> 0 THEN DO:
                   RUN INSUR\FUNDS\SETFUNDHOLD.P ("R",ORDHDR.PIN,ORDHDR.Acc_Key,ORDDET.FUNDCODE,ORDDET.ORG_CurCode,
                                                  TODAY,ORDDET.ORDORG_UNIT).
                   IF RETURN-VALUE <> "" THEN UNDO CANCL-ORDER,RETURN "Could not Release Hold".
                END.
                ASSIGN ORDDET.ORDDET_Status = "C"
                       ORDDET.ORDDET_SDate  = TODAY.
            END.
            ASSIGN B-ORDHDR.ORDHDR_Status = "C"
                   B-ORDHDR.ORDHDR_SDATE  = TODAY.

            ASSIGN LL_PLACE = YES. 
        END. 
    END. 
END. 

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Clear_Perc MAIN-WIN 
PROCEDURE Clear_Perc :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LD_SUM AS DEC  NO-UNDO.

DO WITH  FRAME MAIN-FRAME:
    FOR EACH T-FUNDUNITS NO-LOCK:
        ASSIGN T-FUNDUNITS.Percentage = 0.
    END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CLOSE_PROG MAIN-WIN 
PROCEDURE CLOSE_PROG :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

IF P_ACTION = "VIEW" THEN RETURN "".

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
  DISPLAY CB_FromFund LD_Unit LD_Transfer F_SHARE ld_totvalue ld_totvalue-2 
          LD_TransferUnits RS-Type 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-ULPTRANS THEN 
    DISPLAY T-ULPTRANS.TRN_VDate 
      WITH FRAME MAIN-FRAME.
  ENABLE CB_FromFund LD_Transfer MAIN-BRW F_SHARE RS-Type RECT-151 RECT-158 
         RECT-159 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_Funds MAIN-WIN 
PROCEDURE Fill_Funds :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_I            AS INT  NO-UNDO.
DEF VAR LC_FundCodes    AS CHAR NO-UNDO.
DEF VAR LC_AccKey       AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:

    FOR EACH T-FUNDUNITS:
        DELETE T-FUNDUNITS.
    END.

    FOR EACH PRODFUND WHERE PRODFUND.Product         = Lc_FleetMain
                        AND PRODFUND.Str_No          = Li_FleetStrNo 
                        /*AND PRODFUND.ProdFund_Status <> "S"*/ NO-LOCK,  /*Stoped at 08/05/06 to take into consideration stoped funds which has units*/
        EACH FUNDS WHERE FUNDS.FundCode      = PRODFUND.FundCode 
                     AND FUNDS.Cur_Code      = T-POLCOM.CUR_CODE
                     AND FUNDS.FundType      <> "3" 
                     AND FUNDS.LoanAccount   = NO NO-LOCK:       
        
        ASSIGN LC_FundCodes     = LC_FundCodes  + "," + FUNDS.FundCode.      

         CREATE T-FUNDUNITS.                                     
         ASSIGN T-FUNDUNITS.FundCode    = FUNDS.FundCode
                T-FUNDUNITS.Fundtype    = FUNDS.fundtype
                T-FUNDUNITS.Fund_Status = PRODFUND.ProdFund_Status.  
    END.

    ASSIGN LC_FundCodes             =  SUBSTR(LC_FundCodes,2)
           CB_FromFund:PRIVATE-DATA = LC_FundCodes + "|" + LC_FundCodes.

    {INCL\INICOMBO.I CB_FromFund}.  
    {INCL\SETCOMBO.I ENTRY(2,LC_FundCodes) CB_FromFund}.
    ASSIGN CB_FromFund:SCREEN-VALUE = CB_FromFund.

    /*Stopped by rima concerning fund 005*/
   /* DO LI_I = 1 TO NUM-ENTRIES(LC_FundCodesTo):
             CREATE T-FUNDUNITS.
             ASSIGN T-FUNDUNITS.FundCode = ENTRY(LI_I,LC_FundCodesTo)
                    T-FUNDUNITS.Fundtype = ENTRY(LI_I,LC_FundType).                
    END.*/

    IF RS-Type = "P" THEN DO:
        ASSIGN LC_AccKey = T-POLCOM.Product + "/" + STRING(T-POLCOM.Policy_No) + "/" + "PRM".
    END.
    ELSE DO:
        ASSIGN LC_AccKey = T-POLCOM.Product + "/" + STRING(T-POLCOM.Policy_No) + "/" + "BST".
    END.

    DO LI_I = 1 TO NUM-ENTRIES(LC_FundCodes):
        FOR EACH FUNDBAL WHERE FUNDBAL.Fiscal_Year = STRING(YEAR(TODAY))
                           AND FUNDBAL.PIN         = T-POLCOM.PIN
                           AND FUNDBAL.ACC_KEY     = LC_AccKey 
                           AND FUNDBAL.FUNDCODE    = ENTRY(LI_I,LC_FundCodes) NO-LOCK,
            EACH T-FUNDUNITS WHERE T-FUNDUNITS.FundCode = FUNDBAL.FundCode:
            ASSIGN T-FUNDUNITS.InitUnits = FUNDBAL.FD_PurUnit[14] - FUNDBAL.FD_SalUnit[14] - FUNDBAL.FD_HoldUnit[14].
                   /*T-FUNDUNITS.InitAMT   = FUNDBAL.FD_PurValue[14]  - FUNDBAL.FD_SalValue[14] .*/
        END.
    END.
   /*rima to get the amount today of general funds and not the the mant from the beginning*/
    FOR EACH T-FUNDUNITS WHERE T-FUNDUNITS.Fundtype = "1" :
        FOR EACH t-ordtrn WHERE T-ORDTRN.FundCode = T-FUNDUNITS.FundCode
                            AND T-ORDTRN.ACC_KEY  = LC_AccKey NO-LOCK:
            T-FUNDUNITS.InitAMT  = T-FUNDUNITS.InitAMT  + T-ORDTRN.OrdTrn_Amtoday. 
        END.
    END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_TrnOrder MAIN-WIN 
PROCEDURE Fill_TrnOrder :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LD_Units        AS DEC  NO-UNDO.
DEF VAR LC_FundLst      AS CHAR NO-UNDO.
DEF VAR LC_LIBELLE      AS CHAR NO-UNDO.
DEF VAR LC_PRDSTR       AS CHAR NO-UNDO.
DEF VAR LC_FLT_SEQ      AS INT  NO-UNDO.
DEF VAR LC_ACCKEYTYP    AS CHAR NO-UNDO.
DEF VAR LC_ACCKEY       AS CHAR NO-UNDO.
DEF VAR LD_OpDate       AS DATE NO-UNDO.
DEF VAR LC_HDRLIST      AS CHAR NO-UNDO.


FIND CURRENT ULPTRANS NO-WAIT NO-ERROR.
IF NOT AVAILABLE ULPTRANS THEN UNDO, RETURN "ERROR".

FOR EACH TT-ULPTRANS:
    DELETE TT-ULPTRANS.
END.

ASSIGN LI_TrnRef = ULPTRANS.Trn_refer       
       LD_Units  = 0 
       LC_ACCK   = "".

FIND FIRST T-ORDTRN WHERE T-ORDTRN.FundCode = CB_FromFund NO-LOCK NO-ERROR.
IF AVAIL T-ORDTRN THEN DO:              
    RUN lib\gettrnskey.P(T-ORDTRN.Acc_Key,OUTPUT LC_ACCK).
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE "Invalid Transaction Key".
       RETURN "ERROR".
    END.
END.
ELSE DO:
    MESSAGE "Invalid Transaction Key".
    RETURN "ERROR".
END.

FOR EACH T-FUNDUNITS WHERE T-FUNDUNITS.FundCode  <> CB_FromFund 
                       AND T-FUNDUNITS.Percentage > 0:
    ASSIGN LC_FundLst = LC_FundLst + "," + T-FUNDUNITS.FundCode + "=" + STRING(T-FUNDUNITS.Percentage).
END.

ASSIGN LC_FundLst = SUBSTR(LC_FundLst,2). 

CREATE TT-ULPTRANS.
ASSIGN TT-ULPTRANS.Trn_Type        = "8"  /*SWITCHING*/
       TT-ULPTRANS.Trn_Fiscal      = GC_Fiscal 
       TT-ULPTRANS.Trn_refer       = LI_TrnRef
       TT-ULPTRANS.Cur_Code        = T-POLCOM.Cur_Code       
       TT-ULPTRANS.PIN             = T-POLCOM.PIN                   
       TT-ULPTRANS.Policy_No       = T-POLCOM.Policy_No        
       TT-ULPTRANS.Pol_SerNo       = T-POLCOM.Pol_SerNo         
       TT-ULPTRANS.Product         = T-POLCOM.Product              
       TT-ULPTRANS.TRN_VDate       = T-ULPTRANS.TRN_VDate /*???*/
       TT-ULPTRANS.User_No         = GI_UserNo
       TT-ULPTRANS.Trn_date        = TODAY                         
       TT-ULPTRANS.TRN_Time        = STRING(TIME,"HH:MM:SS")        
       TT-ULPTRANS.AgencyNo        = INT(GC_AGENCY)                  
       TT-ULPTRANS.Trn_Amount      = LD_TransferUnits
       TT-ULPTRANS.Trn_Fees        = 0
       TT-ULPTRANS.Trn_cost        = 0                                 
       TT-ULPTRANS.Trn_status      = "W" /* SET TO "P" WHEN DONE*/     
       TT-ULPTRANS.Acc_Type        = LC_ACCK
       TT-ULPTRANS.CC_Seq          = 0
       TT-ULPTRANS.Surr_out_Acc    = "" /*FUNDS.FundType*/
       TT-ULPTRANS.Fixed_Stamps    = 0
       TT-ULPTRANS.Trn_HDR         = ""
       TT-ULPTRANS.Trn_SHDR        = "0" /*"3" changed by Reina */ /**/
       TT-ULPTRANS.ReferCode       = ULPTRANS.ReferCode
       TT-ULPTRANS.SerialNo        = ULPTRANS.SerialNo       
       TT-ULPTRANS.Fund_Out        = CB_FromFund + "=" + STRING(LD_TransferUnits)
       TT-ULPTRANS.Fund_In         = LC_FundLst
       TT-ULPTRANS.Trn_RecTyp      = "1".       
ASSIGN LI_TrnRef                   = LI_TrnRef + 1.
                      
RETURN "".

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
 DEF VAR PL_CanPlace        AS LOG  NO-UNDO.
 DEF VAR li_entries         AS INT  NO-UNDO.

 DO WITH FRAME MAIN-FRAME:    
      FIND FIRST T-ULPTRANS SHARE-LOCK NO-WAIT NO-ERROR.
      FIND FIRST T-POLCOM   SHARE-LOCK NO-WAIT NO-ERROR.
      FIND FIRST T-SMAALP   SHARE-LOCK NO-WAIT NO-ERROR.
                      
      /* CHECK IF POLICY IS INFORCED******************************************************************************/
      IF T-POLCOM.Status_Code <> "I" THEN DO: 
          MESSAGE "Cannot apply Switching on this Policy!" SKIP 
                  "The policy must be In Force." VIEW-AS ALERT-BOX information BUTTONS OK.          
          RETURN "Error".  
      END.
      /***********************************************************************************************************/

      /* CHECK IF UNIT-LINKED*************************************************************************************/
      RUN INSUR\PROD\ALPGETSTR.P (T-POLCOM.PRODUCT,T-POLCOM.STR_NO,"UnitLnkPlan",T-POLCOM.CUR_CODE,OUTPUT LC_Work).
      IF RETURN-VALUE <> "" THEN ASSIGN LC_Work = "NO".
      IF TRIM(LC_Work) <> "YES" THEN DO:
          MESSAGE "Product must be Unit Linked.".
          RETURN "ERROR".
      END.
      /***********************************************************************************************************/
      FIND SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SYSENV THEN RETURN "NO-SYSENV".
              
      FIND FIRST CYRATES WHERE CYRATES.Cur_Code    = T-POLCOM.Cur_Code
                           AND CYRATES.Cur_Month   = MONTH(TODAY) 
                           AND CYRATES.Fiscal_Year = STRING(YEAR(TODAY),"9999") 
                       NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CYRATES THEN RETURN "NO-CYRATES".
      FIND CURRENCY WHERE CURRENCY.Cur_Code = T-POLCOM.Cur_Code NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CURRENCY THEN RETURN "Currency Record Not Found".
      
      ASSIGN LC_Acc                 = TRIM(T-POLCOM.Product) + "/" + STRING(T-POLCOM.Policy_No) + "/" 
             LC_Type                = "0"
             T-ULPTRANS.Trn_VDate   = TODAY. 
      
      /*
      ASSIGN LL_ModAmt = NO.
      RUN lib\CanDoIt.p  ("UWREQ-3RD-GROUP", T-POLCOM.Product, OUTPUT LL_3UWMember).
      IF RETURN-VALUE <> "" THEN ASSIGN LL_3UWMember = NO.
      IF LL_3UWMember THEN DO:
         RUN lib\CanDoIt.p ("kyn-Trn", "Surrender-Amount", OUTPUT LL_ModAmt).
         IF RETURN-VALUE <> "" THEN ASSIGN LL_ModAmt = NO.
      END.
      */
       
      /* FILL FUNDS ************************************************************/            
      FIND FIRST T-STRALP NO-LOCK NO-ERROR.
           
      RUN SET_Sop.
      IF RETURN-VALUE <> "" THEN RETURN "ERROR".
    
      RUN Fill_Funds.        
      IF RETURN-VALUE <> "" THEN RETURN "ERROR".
      /*************************************************************************/
      /*
      RUN Cancel-Order(OUTPUT PL_CanPlace).
      IF RETURN-VALUE <> "" THEN DO:
          RETURN RETURN-VALUE.
      END.

      IF NOT PL_CanPlace THEN DO:
           MESSAGE "Cannot continue with Switching!".        
           RETURN "ERROR".  
      END.
      ELSE DO:*/
           FIND POLSPCL WHERE POLSPCL.Pol_SerNo = T-POLCOM.POL_SERNO 
                          AND POLSPCL.RecType = "6"
                          AND POLSPCL.RecNo = 1
                          AND POLSPCL.UserDefined = NO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
           IF NOT AVAILABLE POLSPCL THEN DO:
                IF LOCKED POLSPCL THEN DO:
                    MESSAGE "Someone is locking the logging of this policy!" SKIP "Please try again later!".
                    RETURN "error".
                END.
                ELSE RETURN "".
           END.
           ASSIGN li_entries = NUM-ENTRIES(polspcl.details,chr(10)).
                  
           IF INDEX(ENTRY(li_entries,details,chr(10)),"switching") > 0 AND 
              INDEX(ENTRY(li_entries,details,chr(10)),"CANCELED")  = 0
               THEN ASSIGN ENTRY(li_entries,details,chr(10)) = " ** CANCELED ** " + ENTRY(li_entries,details,chr(10)) + " ** CANCELED ** ".

/*      END.*/
      
END.          

RETURN "".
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
DO WITH FRAME MAIN-FRAME:    
    APPLY "VALUE-CHANGED" TO CB_FromFund.    
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Save_Trans MAIN-WIN 
PROCEDURE Save_Trans :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_LtrRef           AS CHAR             NO-UNDO.
DEF VAR LC_LtrTyp           AS CHAR             NO-UNDO.
DEF VAR PI_REFNO            AS INT              NO-UNDO.
DEF VAR LC_REFERENCE        AS CHAR             NO-UNDO.
DEF VAR LI_I                AS INT              NO-UNDO.
/*DEF VAR PL_CANPLACE         AS LOG              NO-UNDO.*/
DEF VAR LC_FundLists        AS CHAR             NO-UNDO.
DEF VAR LC_PctLists         AS CHAR             NO-UNDO.
DEF VAR LC_LIBELLE          AS CHAR             NO-UNDO.
DEF VAR LC_DELEM            AS CHAR INIT "=|"   NO-UNDO.
DEF VAR LC_AccKeyType       AS CHAR             NO-UNDO.
DEF VAR LC_detailTo         AS CHAR             NO-UNDO.
DEF VAR LC_detail           AS CHAR             NO-UNDO.

/**********************************************************************/
RUN Validate_SWT.
IF RETURN-VALUE <> "" THEN 
    RETURN "". /*RETURN-VALUE.*/

IF LD_TransferUnits > LD_Unit THEN DO:
    MESSAGE "Transfer Units can not be greater than Available Units.".        
    RETURN "ERROR".
END.
/**********************************************************************/

FILL_Trans:
DO TRANSACTION
   ON ERROR  UNDO FILL_Trans,  RETURN "ERROR"
   ON ENDKEY UNDO FILL_Trans,  RETURN "ERROR"
   ON STOP   UNDO FILL_Trans,  RETURN "ERROR"
   ON QUIT   UNDO FILL_Trans,  RETURN "ERROR":
             
    ASSIGN T-ULPTRANS.Surr_Out_Acc = DQ-SETENTRY("SOP",T-ULPTRANS.Surr_Out_Acc,STRING(ABS(T-ULPTRANS.Trn_Amount)),LC_DELEM)   
           T-ULPTRANS.Trn_Amount   = 0
           T-ULPTRANS.Trn_FEES     = 0
           T-ULPTRANS.Trn_Refer    = NEXT-VALUE(TrnSeq).
    
    FOR EACH T-ULPTRANS:
        CREATE ULPTRANS.
        BUFFER-COPY T-ULPTRANS TO ULPTRANS.        
    END.
    FIND FIRST T-ULPTRANS NO-WAIT NO-ERROR.
    
    FOR EACH T-FUNDUNITS WHERE T-FUNDUNITS.FundCode  <> CB_FromFund 
                           AND T-FUNDUNITS.Percentage > 0 NO-LOCK:
        ASSIGN LC_FundLists = LC_FundLists + "|" + T-FUNDUNITS.FundCode
               LC_PctLists  = LC_PctLists  + "|" + STRING(T-FUNDUNITS.Percentage)
               LC_detailTO  = (IF LC_detailTO <> "" THEN LC_detailTo + " & " + T-FUNDUNITS.FundCode + " = " + STRING(T-FUNDUNITS.Percentage) + "%"
                                                    ELSE T-FUNDUNITS.FundCode + " = " + STRING(T-FUNDUNITS.Percentage) + "%").
    END.

    ASSIGN LC_FundLists = SUBSTR(LC_FundLists,2)
           LC_PctLists  = SUBSTR(LC_PctLists, 2).

    /*
    RUN Cancel-Order(OUTPUT PL_CANPLACE).
    IF RETURN-VALUE <> "" THEN DO:
        UNDO FILL_Trans, RETURN RETURN-VALUE.
    END.        
    */

    /*IF PL_CANPLACE THEN DO:*/
        FIND CODES WHERE CODES.TBL_NAME = "_TRANS-CODE"
                     AND CODES.CODE     = T-ULPTRANS.Trn_Type NO-LOCK NO-ERROR.
        IF AVAILABLE CODES THEN ASSIGN LC_LIBELLE = CODES.Eng_Full.
        ELSE ASSIGN LC_LIBELLE = "".

        RUN FILL_TrnOrder. 
        IF RETURN-VALUE <> "" THEN DO:
            MESSAGE "Could not Create ULPTRANS !". 
            UNDO FILL_TRANS,RETURN "ERROR".
        END.

        ASSIGN LC_AccKeyType = (IF RS-Type = "P" THEN "PRM" ELSE "BST").
        FIND POLCOM WHERE POLCOM.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK NO-ERROR.
        RUN INSUR\FUNDS\FUND_SWI.P(BUFFER POLCOM,LC_FundLists, LC_PctLists,
                                   CB_FromFund,LD_TransferUnits,LC_Libelle,LC_AccKeyType).
        IF RETURN-VALUE <> "" THEN UNDO FILL_TRANS,RETURN "ERROR".         
    /*END.
    ELSE DO:
        MESSAGE "Cannot continue with Switching!".        
        RETURN "ERROR".
    END. */

    FOR EACH TT-ULPTRANS:
        DELETE TT-ULPTRANS.
    END.

    FIND CURRENT ULPTRANS NO-LOCK NO-ERROR.
    IF AVAILABLE ULPTRANS THEN DO:
        CREATE TT-ULPTRANS.
        BUFFER-COPY ULPTRANS TO TT-ULPTRANS.
    END.

    /*DO LI_I = 1 TO NUM-ENTRIES(ULPTRANS.TRN_HDR,""):
        IF SUBSTR(ENTRY(LI_I,ULPTRANS.TRN_HDR,""),1,6) = "#O" + TRIM(GC_FISCAL) 
            THEN ASSIGN LC_REFERENCE = ENTRY(2,ENTRY(LI_I,ULPTRANS.TRN_HDR,""),"O").
    END.

    /*In Order to Create Ordplace Table*/
    RUN insur\funds\CREATE_ordplace.p(LC_REFERENCE,OUTPUT PI_REFNO).
    IF RETURN-VALUE <> "" THEN DO:
       IF gl_develop THEN MESSAGE "Could Not Create OrderPLace Record".
       UNDO FILL_TRANS, RETURN "ERROR".
    END. */

    ASSIGN LC_LtrRef = ""
           LC_LtrTyp = "".  /*SWITCHING CODE*/ 

    IF LC_LtrTyp <> "" THEN DO:
        RUN insur\prod\alp\transactions\gen_trs_ltr.p(LC_LtrTyp,OUTPUT LC_LtrRef).
        IF RETURN-VALUE <> "" THEN UNDO FILL_TRANS, RETURN RETURN-VALUE.
    END.
    
    IF GL_DEVELOP THEN DO:
        MESSAGE "ROLL-BACK OPTION" SKIP(1)
                "Commit Transaction?" SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Roll-Back Option..."
        UPDATE LL_WORK.
        IF NOT LL_Work THEN DO:
            UNDO FILL_Trans, RETURN "ERROR".
        END.
    END.      
END.
ASSIGN LC_detail = (IF RS-Type = "p" THEN "Premium " ELSE "Booster ") + "Switching on " + STRING(TODAY,"99/99/9999") + " @ " + STRING(TIME,"HH:MM:SS") +
                   " User: " + TRIM(STRING(GI_UserNo)) + "-" + GC_UserID + ": " +
                   " From: " + CB_FromFund + " = " + STRING(LD_Transfer,">>9") + "%" + " Into " + LC_detailTo.
RUN VALUE(GetProgram("UTIL\PolicyLog.p", GL_Develop)) (POLCOM.POL_SERNO,LC_detail).
IF RETURN-VALUE <> "" THEN DO:
    MESSAGE "Error in Swiching Logging!" 
        VIEW-AS ALERT-BOX ERROR.
END.

IF LC_LtrRef <> "" THEN DO:
    RUN Insur\LETTERS\OneLtr.p(LC_LtrRef).
END.

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Set_SOP MAIN-WIN 
PROCEDURE Set_SOP :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:    
    RUN VALUE(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (T-POLCOM.POL_SERNO,LC_ACC, LC_type, T-ULPTRANS.Trn_VDate , OUTPUT LD_SOP, OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
    IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.  
    ASSIGN LD_TotValue-2                = LD_SOP
           LD_TotValue-2:SCREEN-VALUE   = STRING(LD_SOP)
           LD_TotValue                  = LD_CASHVALUE
           LD_TotValue:SCREEN-VALUE     = STRING(LD_CASHVALUE).

           
    ASSIGN T-ULPTRANS.TRN_Type     = "8"             
           T-ULPTRANS.FIXED_STAMPS = 0 
           T-ULPTRANS.TRN_Amount   = 0 /*LD_CASHVALUE*/   /*????*/
           T-ULPTRANS.TRN_FEES     = 0    
           T-ULPTRANS.TRN_HDR      = ""
           T-ULPTRANS.TRN_SHDR     = "0". /*"3". changed by Reina*/ /* Transaction Header Type */           
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Validate_SWT MAIN-WIN 
PROCEDURE Validate_SWT :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LD_SUM          AS DEC NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    IF LD_Transfer = 0 THEN DO:
        MESSAGE "Switching Percentage must be greater 0.".
        RETURN "ERROR".
    END.
    FOR EACH T-FUNDUNITS NO-LOCK:
        ASSIGN LD_SUM = LD_SUM + T-FUNDUNITS.Percentage.
    END.
    IF LD_Sum <> 100 THEN DO:
        MESSAGE "Total Funds Percentage Must Be Equal To 100%.".
        RETURN "ERROR".
    END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

