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
       FIELD Fleet_Strno   AS INT
       .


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
DEFINE INPUT PARAMETER hParent AS HANDLE.
DEFINE INPUT PARAMETER P_ACTION AS CHAR.
/* Local Variable Definitions ---                                       */
&SCOPED-DEFINE MODULE           COVERS     /* Change to desired module name*/
&SCOPED-DEFINE MAIN-TABLE       T-SMAALP   /* Change to desired main table */
/* &SCOPED-DEFINE MANDATORY-LIST */
&SCOPED-DEFINE RETURN-LIST      CB_ptd, CB_war, CB_acc, tg-DTHACC, tg-DTHwar
&SCOPED-DEFINE CAPS-LIST        
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE B-CANCEL         yes
&SCOPED-DEFINE MAX-CHAR-SIZE    240
&SCOPED-DEFINE MAX-NBR-LINES    4
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

{incl\TM-InitX.i}
{incl\GetProg.i}            /* Forward Declaration */
{INCL\DQ-LOOKUP.I}
/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN

&ELSE
    {incl\UIBisRUN.i}
&ENDIF

DEF SHARED VAR LL_RECMODIFIED AS LOG      NO-UNDO.
DEF VAR LH_LASTENTRY    AS HANDLE   NO-UNDO.

{INSUR\PROD\ALPSTR.I "SHARED"}
{INSUR\PROD\ALP\kyn-ALPINS1.i}
{INSUR\PROD\ALP\kyn-ALPINS2.i}
DEFINE SHARED TEMP-TABLE T-ALPDPND      NO-UNDO LIKE ALPDPND.
/* DEFINE SHARED TEMP-TABLE T-ALPINS1 NO-UNDO LIKE ALPINS. */
/* DEFINE SHARED TEMP-TABLE T-ALPINS2 NO-UNDO LIKE ALPINS. */

DEF VAR LC_PTDtype          AS CHAR     NO-UNDO.
DEF VAR LC_COVERSCODE       AS CHAR     NO-UNDO.
DEF VAR LC_ANYTYPE          AS CHAR     NO-UNDO.
DEF VAR LC_wartype          AS CHAR     NO-UNDO.
DEF VAR LC_ACCtype          AS CHAR     NO-UNDO.
DEF VAR LC_ACCDNTCODE       AS CHAR     NO-UNDO.
DEF VAR LC_ACCDES           AS CHAR     NO-UNDO.
DEF VAR LC_WARCODE          AS CHAR     NO-UNDO.
DEF VAR LC_WARDES           AS CHAR     NO-UNDO.
DEF VAR LC_ACCSEARCH        AS CHAR     NO-UNDO.
DEF VAR LC_WARSEARCH        AS CHAR     NO-UNDO.
DEF VAR LD_TUITIONS         AS DEC      NO-UNDO.
DEF VAR I                   AS INT      NO-UNDO.
DEF VAR LD_TempAccAmt       AS DEC      NO-UNDO.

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
&Scoped-define INTERNAL-TABLES T-POLCOM T-SMAALP

/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define FIELDS-IN-QUERY-MAIN-FRAME T-SMAALP.CntrPrd T-SMAALP.Acc_amt 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-FRAME T-SMAALP.CntrPrd 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-FRAME T-SMAALP
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-FRAME T-SMAALP
&Scoped-define QUERY-STRING-MAIN-FRAME FOR EACH T-POLCOM SHARE-LOCK, ~
      EACH T-SMAALP WHERE T-SMAALP.Pol_SerNo = T-POLCOM.Pol_SerNo SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH T-POLCOM SHARE-LOCK, ~
      EACH T-SMAALP WHERE T-SMAALP.Pol_SerNo = T-POLCOM.Pol_SerNo SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME T-POLCOM T-SMAALP
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME T-POLCOM
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-FRAME T-SMAALP


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS T-SMAALP.CntrPrd 
&Scoped-define ENABLED-TABLES T-SMAALP
&Scoped-define FIRST-ENABLED-TABLE T-SMAALP
&Scoped-Define ENABLED-OBJECTS CB_ptd tg-DTHACC CB_acc tg-DTHWAR CB_war ~
RECT-149 RECT-150 
&Scoped-Define DISPLAYED-FIELDS T-SMAALP.CntrPrd T-SMAALP.Acc_amt 
&Scoped-define DISPLAYED-TABLES T-SMAALP
&Scoped-define FIRST-DISPLAYED-TABLE T-SMAALP
&Scoped-Define DISPLAYED-OBJECTS CB_ptd tg-DTHACC CB_acc F_Acc_RATE ~
tg-DTHWAR CB_war F_War_RATE LC_CurDesc tg-DTHPTD 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-5 CB_ptd tg-DTHACC CB_acc tg-DTHWAR CB_war 
&Scoped-define List-6 T-SMAALP.CntrPrd CB_ptd tg-DTHACC CB_acc ~
T-SMAALP.Acc_amt F_Acc_RATE tg-DTHWAR CB_war F_War_RATE LC_CurDesc ~
tg-DTHPTD 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE VARIABLE CB_acc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "No PTD" 
     DROP-DOWN-LIST
     SIZE 59.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE CB_ptd AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Not Applicable" 
     DROP-DOWN-LIST
     SIZE 80.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE CB_war AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "No PTD" 
     DROP-DOWN-LIST
     SIZE 59.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE F_Acc_RATE AS DECIMAL FORMAT ">>9.99" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE F_War_RATE AS DECIMAL FORMAT ">>9.99" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE LC_CurDesc AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 8.2 BY .76 TOOLTIP "Policy Currency"
     FGCOLOR 0  NO-UNDO.

DEFINE RECTANGLE RECT-149
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 121.6 BY 7.62.

DEFINE RECTANGLE RECT-150
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16 BY 1.67.

DEFINE VARIABLE tg-DTHACC AS LOGICAL INITIAL no 
     LABEL "Accidental Death and" 
     VIEW-AS TOGGLE-BOX
     SIZE 29 BY .81
     FGCOLOR 1 FONT 6 NO-UNDO.

DEFINE VARIABLE tg-DTHPTD AS LOGICAL INITIAL yes 
     LABEL "Death Cover" 
     VIEW-AS TOGGLE-BOX
     SIZE 20 BY .81
     FGCOLOR 1 FONT 6 NO-UNDO.

DEFINE VARIABLE tg-DTHWAR AS LOGICAL INITIAL no 
     LABEL "War Risk   Death and" 
     VIEW-AS TOGGLE-BOX
     SIZE 28.8 BY .81
     FGCOLOR 1 FONT 6 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-FRAME FOR 
      T-POLCOM, 
      T-SMAALP SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     T-SMAALP.CntrPrd AT ROW 1.43 COL 31.2 COLON-ALIGNED DEBLANK 
          LABEL "Premium Payment Period" FORMAT ">9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 12 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     CB_ptd AT ROW 4.33 COL 38.8 COLON-ALIGNED NO-LABEL
     tg-DTHACC AT ROW 7.67 COL 5.4
     CB_acc AT ROW 7.62 COL 33.8 COLON-ALIGNED NO-LABEL
     T-SMAALP.Acc_amt AT ROW 7.62 COL 104.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 16.2 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     F_Acc_RATE AT ROW 7.62 COL 93.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     tg-DTHWAR AT ROW 9.14 COL 5.4
     CB_war AT ROW 9.05 COL 33.8 COLON-ALIGNED NO-LABEL
     T-SMAALP.War_amt AT ROW 9.05 COL 104 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 16.4 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     F_War_RATE AT ROW 9.05 COL 93.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LC_CurDesc AT ROW 6.76 COL 113.6 COLON-ALIGNED NO-LABEL
     tg-DTHPTD AT ROW 3.29 COL 22.6
     RECT-149 AT ROW 2.76 COL 3.6
     RECT-150 AT ROW 2.76 COL 3.6
     "Disability Cover:" VIEW-AS TEXT
          SIZE 18.8 BY .67 AT ROW 4.52 COL 21.8
          FGCOLOR 1 FONT 6
     "Amount" VIEW-AS TEXT
          SIZE 8.8 BY .86 AT ROW 6.67 COL 106.4
     "Rate%." VIEW-AS TEXT
          SIZE 7.6 BY .86 AT ROW 6.71 COL 96.6
     "Covers" VIEW-AS TEXT
          SIZE 14 BY 1 AT ROW 3.05 COL 4.6
          FGCOLOR 12 FONT 24
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1.2 ROW 10
         SIZE 127.4 BY 11.76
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
         TITLE              = "Covers Informations"
         COLUMN             = 54.8
         ROW                = 5.95
         HEIGHT             = 20.76
         WIDTH              = 128.2
         MAX-HEIGHT         = 36.86
         MAX-WIDTH          = 256
         VIRTUAL-HEIGHT     = 36.86
         VIRTUAL-WIDTH      = 256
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
/* SETTINGS FOR FILL-IN T-SMAALP.Acc_amt IN FRAME MAIN-FRAME
   NO-ENABLE 6 EXP-LABEL                                                */
/* SETTINGS FOR COMBO-BOX CB_acc IN FRAME MAIN-FRAME
   5 6                                                                  */
/* SETTINGS FOR COMBO-BOX CB_ptd IN FRAME MAIN-FRAME
   5 6                                                                  */
/* SETTINGS FOR COMBO-BOX CB_war IN FRAME MAIN-FRAME
   5 6                                                                  */
/* SETTINGS FOR FILL-IN T-SMAALP.CntrPrd IN FRAME MAIN-FRAME
   6 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN F_Acc_RATE IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN F_War_RATE IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LC_CurDesc IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR TOGGLE-BOX tg-DTHACC IN FRAME MAIN-FRAME
   5 6                                                                  */
/* SETTINGS FOR TOGGLE-BOX tg-DTHPTD IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR TOGGLE-BOX tg-DTHWAR IN FRAME MAIN-FRAME
   5 6                                                                  */
/* SETTINGS FOR FILL-IN T-SMAALP.War_amt IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _TblList          = "Temp-Tables.T-POLCOM,Temp-Tables.T-SMAALP WHERE Temp-Tables.T-POLCOM ..."
     _JoinCode[2]      = "Temp-Tables.T-SMAALP.Pol_SerNo = Temp-Tables.T-POLCOM.Pol_SerNo"
     _Query            is OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON END-ERROR OF MAIN-WIN /* Covers Informations */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Covers Informations */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  
  RUN CloseWindow IN hParent.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SMAALP.Acc_amt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMAALP.Acc_amt MAIN-WIN
ON LEAVE OF T-SMAALP.Acc_amt IN FRAME MAIN-FRAME /* Acc_amt */
DO: 
   ASSIGN LC_SELF = SELF:TABLE + "." + SELF:NAME.
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE. 
   ASSIGN {&SELF-NAME}.
   RUN INSUR\PROD\ALP\KYN-VAL.P(LC_SELF,OUTPUT PC_MSG).
   IF PC_MSG <> "" THEN DO:
       MESSAGE PC_MSG.
       RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_acc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_acc MAIN-WIN
ON VALUE-CHANGED OF CB_acc IN FRAME MAIN-FRAME
DO:
  IF {&SELF-NAME} <> {&SELF-NAME}:SCREEN-VALUE THEN  ASSIGN LL_RECMODIFIED = TRUE.
  ASSIGN {&self-name}.
  {incl\GETCOMBO.I LC_acctype CB_acc}.
  ASSIGN T-SMAALP.CVR_PTDACC = LC_acctype
         F_Acc_rate = (IF LC_acctype = "*" THEN (IF tg-dthacc THEN T-STRALP.AccdRateDth ELSE 0)
                                           ELSE T-STRALP.AccdRateDPTD)
         T-SMAALP.CVR_ACC_RATE = F_Acc_rate.
  DISPLAY F_Acc_rate WITH FRAME MAIN-FRAME.
                                  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_ptd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_ptd MAIN-WIN
ON VALUE-CHANGED OF CB_ptd IN FRAME MAIN-FRAME
DO:
  IF {&SELF-NAME} <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
  ASSIGN {&self-name}.
  {incl\GETCOMBO.I LC_PTDtype CB_PTD}.
  IF LC_PTDtype = "*" THEN ASSIGN T-SMAALP.PTD_pct_dth = 0.
                      ELSE ASSIGN T-SMAALP.PTD_pct_dth = 100.
  T-SMAALP.CVR_DTHPTD = LC_PTDtype.
  RUN Fill_accident.
  RUN fill_war.
  DISPLAY CB_ACC CB_WAR F_ACC_RATE F_WAR_RATE WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_war
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_war MAIN-WIN
ON VALUE-CHANGED OF CB_war IN FRAME MAIN-FRAME
DO:
  IF {&SELF-NAME} <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
  ASSIGN {&self-name}.
  {incl\GETCOMBO.I LC_wartype CB_war}.
  ASSIGN T-SMAALP.CVR_PTDWAR = LC_wartype
         F_WAR_rate = (IF LC_WARtype = "*" THEN (IF tg-dthwar THEN T-STRALP.WarRateDeath ELSE 0)
                                           ELSE T-STRALP.WarRateDPTD)
         T-SMAALP.CVR_WAR_RATE = F_WAR_rate.
  DISPLAY F_War_rate WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SMAALP.CntrPrd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMAALP.CntrPrd MAIN-WIN
ON LEAVE OF T-SMAALP.CntrPrd IN FRAME MAIN-FRAME /* Premium Payment Period */
DO:
   ASSIGN LC_SELF = SELF:TABLE + "." + SELF:NAME.
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}.
   RUN INSUR\PROD\ALP\KYN-VAL.P(LC_SELF,OUTPUT PC_MSG).
   IF PC_MSG <> "" THEN DO:
       MESSAGE PC_MSG.
       RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_Acc_RATE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_Acc_RATE MAIN-WIN
ON LEAVE OF F_Acc_RATE IN FRAME MAIN-FRAME
DO:
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE. 
   ASSIGN {&SELF-NAME}
          T-SMAALP.CVR_ACC_RATE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_War_RATE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_War_RATE MAIN-WIN
ON LEAVE OF F_War_RATE IN FRAME MAIN-FRAME
DO:
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE. 
   ASSIGN {&SELF-NAME}
          T-SMAALP.CVR_WAR_RATE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tg-DTHACC
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tg-DTHACC MAIN-WIN
ON VALUE-CHANGED OF tg-DTHACC IN FRAME MAIN-FRAME /* Accidental Death and */
DO:
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}
          T-SMAALP.CVR_DTHACC = {&SELF-NAME}
          F_Acc_rate          = (IF {&SELF-NAME} THEN T-STRALP.AccdRateDth ELSE 0)
          T-SMAALP.CVR_ACC_RATE = F_ACC_rate
          T-SMAALP.Acc_amt:SENSITIVE = tg-dthacc.
         /* T-SMAALP.acc_amt = (IF {&SELF-NAME} THEN MIN(LD_TUITIONS,T-STRALP.AccdMaxAmt)*/
   /* IF T-SMAALP.Acc_amt = 0 THEN DO:
      ASSIGN T-SMAALP.acc_amt = (IF {&SELF-NAME} THEN MIN(LD_TUITIONS,T-stralp.AccdMaxAmt) /*(IF T-SMAALP.acc_amt = 0 THEN LD_TUITIONS ELSE T-SMAALP.acc_amt)*/ 
                              ELSE 0).
   END.*/                                             .
      IF T-SMAALP.Acc_amt = 0 AND {&SELF-NAME} THEN DO:
            ASSIGN T-SMAALP.acc_amt = (IF LD_TempAccAmt <> 0 THEN LD_TempAccAmt ELSE MIN(LD_TUITIONS,T-stralp.AccdMaxAmt)).
      END.
      ELSE IF NOT {&SELF-NAME} THEN DO: 
                  ASSIGN LD_TempAccAmt    = T-SMAALP.acc_amt
                         T-SMAALP.acc_amt = 0.  
      END.

   ASSIGN cb_ACC:SENSITIVE    = {&SELF-NAME}
          LC_acctype          = (IF NOT {&SELF-NAME} THEN "*" ELSE LC_acctype).
   {INCL\SETCOMBO.I LC_ACCtype CB_ACC}.
    DISPLAY F_Acc_rate T-SMAALP.acc_amt cb_acc WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tg-DTHPTD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tg-DTHPTD MAIN-WIN
ON VALUE-CHANGED OF tg-DTHPTD IN FRAME MAIN-FRAME /* Death Cover */
DO:
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tg-DTHWAR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tg-DTHWAR MAIN-WIN
ON VALUE-CHANGED OF tg-DTHWAR IN FRAME MAIN-FRAME /* War Risk   Death and */
DO:
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}
          T-SMAALP.CVR_DTHWAR = {&SELF-NAME}
          F_war_rate          = (IF {&SELF-NAME} THEN T-STRALP.WarRateDeath ELSE 0)
          T-SMAALP.CVR_WAR_RATE = F_WAR_rate
          /*T-SMAALP.WAR_amt:SENSITIVE = tg-dthWAR
          T-SMAALP.war_amt = 0*/ 
          T-SMAALP.war_amt = (IF tg-dthWAR THEN 1 ELSE 0).

   ASSIGN cb_war:SENSITIVE    = {&SELF-NAME}
          LC_wartype          = (IF NOT {&SELF-NAME} THEN "*" ELSE LC_wartype).
   {INCL\SETCOMBO.I LC_wartype CB_war}.
   DISPLAY F_war_rate /*T-SMAALP.war_amt*/ cb_war WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SMAALP.War_amt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMAALP.War_amt MAIN-WIN
ON LEAVE OF T-SMAALP.War_amt IN FRAME MAIN-FRAME /* War_amt */
DO:
   ASSIGN LC_SELF = SELF:TABLE + "." + SELF:NAME.
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE. 
   ASSIGN {&SELF-NAME}.
   RUN INSUR\PROD\ALP\KYN-VAL.P(LC_SELF,OUTPUT PC_MSG).
   IF PC_MSG <> "" THEN DO:
       MESSAGE PC_MSG.
       RETURN NO-APPLY.
   END.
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
APPLY "VALUE-CHANGED" TO tg-DTHACC IN FRAME MAIN-FRAME. 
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
  DISPLAY CB_ptd tg-DTHACC CB_acc F_Acc_RATE tg-DTHWAR CB_war F_War_RATE 
          LC_CurDesc tg-DTHPTD 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-SMAALP THEN 
    DISPLAY T-SMAALP.CntrPrd T-SMAALP.Acc_amt 
      WITH FRAME MAIN-FRAME.
  ENABLE T-SMAALP.CntrPrd CB_ptd tg-DTHACC CB_acc tg-DTHWAR CB_war RECT-149 
         RECT-150 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_accident MAIN-WIN 
PROCEDURE Fill_accident :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_STRCVRCODE   AS CHAR              NO-UNDO.
DEF VAR LC_ACCDNTCODE   AS CHAR              NO-UNDO.
DEF VAR LC_ACCDES       AS CHAR              NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_STRCVRCODE = T-STRALP.ACCPTD /*(IF LC_PTDtype <> "*" THEN (T-STRALP.ACCPTD) ELSE "")*/
          LC_ACCDNTCODE = ""
          LC_ACCDES     = "".
   DO I = 1 TO NUM-ENTRIES(LC_STRCVRCODE):
       FIND COVERAGE WHERE  COVERAGE.Cover = ENTRY(I,LC_STRCVRCODE) NO-LOCK NO-ERROR.
       IF AVAILABLE COVERAGE THEN ASSIGN LC_ACCDES = LC_ACCDES + "," + COVERAGE.Eng_Desc
                                         LC_ACCDNTCODE = LC_ACCDNTCODE + "," + ENTRY(I,LC_STRCVRCODE).
   END.
  ASSIGN LC_ACCDES           = SUBSTR(LC_ACCDES,2)
         LC_ACCDES           = "No PTD" + (IF LC_ACCDES = "" THEN "" ELSE "," + LC_ACCDES)
         LC_ACCDNTCODE       = SUBSTR(LC_ACCDNTCODE,2)
         LC_ACCDNTCODE       = "*" + (IF LC_ACCDNTCODE = "" THEN "" ELSE "," + LC_ACCDNTCODE).

  ASSIGN LC_ACCtype = T-SMAALP.CVR_PTDACC.
  IF LOOKUP(T-SMAALP.CVR_PTDACC,LC_ACCDNTCODE) = 0 THEN DO:
     IF P_ACTION = "VIEW" THEN DO:
        ASSIGN LC_ACCDNTCODE   = LC_ACCDNTCODE + "," + T-SMAALP.CVR_PTDACC.
        FIND COVERAGE WHERE  COVERAGE.Cover = T-SMAALP.CVR_PTDACC NO-LOCK NO-ERROR.
        IF AVAILABLE COVERAGE THEN ASSIGN LC_ACCDES = LC_ACCDES + "," + COVERAGE.Eng_Desc.
                              ELSE ASSIGN LC_ACCDES = LC_ACCDES + "," + "<<< Cover no more available >>>".
     END.
     ELSE ASSIGN LC_ACCtype = "*"
                 T-SMAALP.CVR_PTDACC = "*".
  END.
  ASSIGN tg-DTHACC = T-SMAALP.CVR_DTHACC.
  IF T-STRALP.AccdRateDth = 0  AND P_ACTION <> "VIEW" THEN 
     ASSIGN tg-DTHACC = NO
            T-SMAALP.CVR_DTHACC = NO
            T-SMAALP.ACC_PCT = 0
            F_Acc_RATE   = 0
            T-SMAALP.CVR_ACC_RATE = 0.

  IF (NOT T-SMAALP.CVR_DTHACC OR T-STRALP.AccdRateDPTD = 0) AND P_ACTION <> "VIEW" THEN 
     ASSIGN LC_ACCtype = "*"
            T-SMAALP.CVR_PTDACC = "*".

  IF P_ACTION <> "VIEW" THEN DO:
       ASSIGN F_Acc_RATE   = (IF LC_acctype = "*" THEN (IF tg-dthacc THEN T-STRALP.AccdRateDth ELSE 0)
                                                  ELSE T-STRALP.AccdRateDPTD)
              T-SMAALP.CVR_ACC_RATE = F_Acc_RATE.
  END.
  ASSIGN CB_ACC:PRIVATE-DATA = (LC_ACCDES + "|" + LC_ACCDNTCODE).
         {INCL\INICOMBO.I CB_ACC}.
         {INCL\SETCOMBO.I LC_ACCtype CB_ACC}.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_Combos MAIN-WIN 
PROCEDURE Fill_Combos :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR I               AS INT               NO-UNDO.
DEF VAR LC_CODEDES      AS CHAR   INIT ""    NO-UNDO.
DEF VAR LC_COVERSCODE   AS CHAR   INIT ""    NO-UNDO.
DEF VAR LC_STRCVRCODE   AS CHAR              NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    /******** FOR PTD COVERS*******/
    ASSIGN LC_STRCVRCODE = T-STRALP.PTDCoverCode.
    DO I = 1 TO NUM-ENTRIES(LC_STRCVRCODE):
        FIND COVERAGE WHERE  COVERAGE.Cover = ENTRY(I,LC_STRCVRCODE) NO-LOCK NO-ERROR.
        IF AVAILABLE COVERAGE THEN ASSIGN LC_CODEDES = LC_CODEDES + "," + COVERAGE.Eng_Desc
                                          LC_COVERSCODE = LC_COVERSCODE + "," + ENTRY(I,LC_STRCVRCODE).
    END.
    ASSIGN LC_CODEDES          = SUBSTR(LC_CODEDES,2)
           LC_COVERSCODE       = SUBSTR(LC_COVERSCODE,2) 
           LC_codedes          = "Not Applicable" + (IF LC_CODEDES = "" THEN "" ELSE "," + LC_codEdes)
           LC_COVERSCODE       = "*" + (IF LC_COVERSCODE = "" THEN "" ELSE "," + LC_COVERSCODE).
    
    ASSIGN LC_PTDtype = T-SMAALP.CVR_DTHPTD.
    IF LOOKUP(T-SMAALP.CVR_DTHPTD,LC_COVERSCODE) = 0 THEN DO:
       IF P_ACTION = "VIEW" THEN DO:
          ASSIGN LC_COVERSCODE   = LC_COVERSCODE + "," + T-SMAALP.CVR_DTHPTD.
          FIND COVERAGE WHERE  COVERAGE.Cover = T-SMAALP.CVR_DTHPTD NO-LOCK NO-ERROR.
          IF AVAILABLE COVERAGE THEN ASSIGN LC_CODEDES = LC_CODEDES + "," + COVERAGE.Eng_Desc.
                                ELSE ASSIGN LC_CODEDES = LC_CODEDES + "," + "<<< Cover no more available >>>".
       END.
       ELSE ASSIGN LC_PTDtype = "*"
                   T-SMAALP.CVR_DTHPTD = "*".
    END.
    IF T-STRALP.ApplyDisabilityCover = "N" AND P_ACTION <> "VIEW" THEN 
       ASSIGN LC_PTDtype = "*"
              T-SMAALP.CVR_DTHPTD = "*".

   ASSIGN CB_ptd:PRIVATE-DATA = LC_CODEDES + "|" + LC_COVERSCODE.
          {INCL\INICOMBO.I CB_PTD}.
          {INCL\SETCOMBO.I LC_PTDtype CB_PTD}.
   /*********** FOR ACCIDENT and war **********************/
   RUN Fill_accident.
   RUN fill_war.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE fill_war MAIN-WIN 
PROCEDURE fill_war :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_STRCVRCODE   AS CHAR              NO-UNDO.
DEF VAR LC_WARDNTCODE   AS CHAR              NO-UNDO.
DEF VAR LC_WARDES       AS CHAR              NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_STRCVRCODE = (IF LC_PTDtype <> "*" THEN (T-STRALP.WARDPTD) ELSE "")
          LC_WARDNTCODE = ""
          LC_WARDES     = "".
   DO I = 1 TO NUM-ENTRIES(LC_STRCVRCODE):
       FIND COVERAGE WHERE  COVERAGE.Cover = ENTRY(I,LC_STRCVRCODE) NO-LOCK NO-ERROR.
       IF AVAILABLE COVERAGE THEN ASSIGN LC_WARDES = LC_WARDES + "," + COVERAGE.Eng_Desc
                                         LC_WARDNTCODE = LC_WARDNTCODE + "," + ENTRY(I,LC_STRCVRCODE).
   END.
  ASSIGN LC_WARDES           = SUBSTR(LC_WARDES,2)
         LC_WARDES           = "No PTD" + (IF LC_WARDES = "" THEN "" ELSE "," + LC_WARDES)
         LC_WARDNTCODE       = SUBSTR(LC_WARDNTCODE,2)
         LC_WARDNTCODE       = "*" + (IF LC_WARDNTCODE = "" THEN "" ELSE "," + LC_WARDNTCODE).

  ASSIGN LC_WARtype = T-SMAALP.CVR_PTDWAR.
  IF LOOKUP(T-SMAALP.CVR_PTDWAR,LC_WARDNTCODE) = 0 THEN DO:
     IF P_ACTION = "VIEW" THEN DO:
        ASSIGN LC_WARDNTCODE   = LC_WARDNTCODE + "," + T-SMAALP.CVR_PTDWAR.
        FIND COVERAGE WHERE  COVERAGE.Cover = T-SMAALP.CVR_PTDWAR NO-LOCK NO-ERROR.
        IF AVAILABLE COVERAGE THEN ASSIGN LC_WARDES = LC_WARDES + "," + COVERAGE.Eng_Desc.
                              ELSE ASSIGN LC_WARDES = LC_WARDES + "," + "<<< Cover no more available >>>".
     END.
     ELSE ASSIGN LC_WARtype = "*"
                 T-SMAALP.CVR_PTDWAR = "*".
  END.
  ASSIGN tg-DTHWAR = T-SMAALP.CVR_DTHWAR.
  IF T-STRALP.WARRateDeath = 0  AND P_ACTION <> "VIEW" THEN 
     ASSIGN tg-DTHWAR = NO
            T-SMAALP.CVR_DTHWAR = NO
            T-SMAALP.WAR_PCT = 0
            F_WAR_RATE   = 0
            T-SMAALP.CVR_WAR_RATE = 0.
  IF (NOT T-SMAALP.CVR_DTHWAR OR T-STRALP.WARRateDPTD = 0) AND P_ACTION <> "VIEW" THEN 
     ASSIGN LC_WARtype = "*"
            T-SMAALP.CVR_PTDWAR = "*".

   IF P_ACTION <> "VIEW" THEN DO:
       ASSIGN F_WAR_RATE = (IF LC_WARtype = "*" THEN (IF tg-dthwar THEN T-STRALP.WarRateDeath ELSE 0)
                                               ELSE T-STRALP.WarRateDPTD)
              T-SMAALP.CVR_WAR_RATE = F_WAR_RATE.
  END.
  ASSIGN CB_WAR:PRIVATE-DATA = (LC_WARDES + "|" + LC_WARDNTCODE).
         {INCL\INICOMBO.I CB_WAR}.
         {INCL\SETCOMBO.I LC_WARtype CB_WAR}.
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
DEF VAR LC_COVERSCODE       AS CHAR     NO-UNDO.
DEF VAR I                   AS INT      NO-UNDO.
DEF VAR LC_CODEDES          AS CHAR     NO-UNDO.
DEF VAR LI_ACC_AMT          AS DEC      NO-UNDO.
DEF VAR ld_amount           AS DEC      NO-UNDO.

FIND FIRST T-POLCOM SHARE-LOCK NO-WAIT NO-ERROR.
FIND FIRST T-SMAALP SHARE-LOCK NO-WAIT NO-ERROR.
FIND FIRST t-alpins1 SHARE-LOCK NO-WAIT NO-ERROR.
FIND FIRST T-STRALP NO-LOCK NO-ERROR.

DO WITH FRAME MAIN-FRAME:

    ASSIGN  F_Acc_RATE   = T-SMAALP.CVR_ACC_RATE
            F_WAR_RATE   = T-SMAALP.CVR_WAR_RATE.
    RUN lib\GetCYDes.p (T-POLCOM.Cur_Code, no, OUTPUT LC_Work).
    ASSIGN LC_CurDesc  = ENTRY(2,LC_Work).
    /****** FILL COMBOS ************/
    RUN Fill_Combos.
    /******************************/
    IF P_ACTION <> "VIEW" THEN DO:
        ASSIGN ld_amount = T-SMAALP.Acc_amt.
        ASSIGN LD_TUITIONS = 0.
        FOR EACH t-alpdpnd:
                ASSIGN LD_TUITIONS = LD_TUITIONS + T-ALPDPND.Dp_university.
        END.
        LI_ACC_AMT  = DEC(DQ-LOOKUP("ORG_ACC_AMT", T-SMAALP.AMND_DATA, STRING(T-STRALP.AccdMaxAmt), "=|")).
        T-STRALP.AccdMaxAmt = MAX(LI_ACC_AMT,T-STRALP.AccdMaxAmt).
        ASSIGN T-SMAALP.Acc_amt = (IF tg-DTHACC THEN min(LD_TUITIONS,T-STRALP.AccdMaxAmt) ELSE 0).
    END.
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

DO WITH FRAME MAIN-FRAME:
    IF  P_ACTION <> "VIEW" THEN DO:
/*         IF T-STRALP.ApplyCoverA = "N" THEN DO:               */
/*            DISABLE {&LIST-1} WITH FRAME MAIN-FRAME.          */
/*         END.                                                 */
/*         IF T-STRALP.ApplyCoverB = "N" THEN DO:               */
/*            DISABLE {&LIST-2} WITH FRAME MAIN-FRAME.          */
/*         END.                                                 */
/*         IF T-STRALP.ApplyCoverC = "N" THEN DO:               */
/*            DISABLE {&LIST-3} WITH FRAME MAIN-FRAME.          */
/*         END.                                                 */
/*         ASSIGN  tg-cvra:SENSITIVE = (T-SMAALP.VarRate <> 0)  */
/*                 tg-cvrb:SENSITIVE = (T-SMAALP.VarRate <> 0)  */
/*                 tg-cvrc:SENSITIVE = (T-SMAALP.VarRate <> 0). */
        IF T-STRALP.ApplyDisabilityCover = "N" THEN ASSIGN CB_PTD:SENSITIVE = NO.
        IF T-STRALP.AccdRateDth = 0  THEN ASSIGN tg-DTHACC:SENSITIVE = NO.
        IF T-STRALP.WARRateDeath = 0 THEN ASSIGN tg-DTHWAR:SENSITIVE = NO.
    END.
    
    ASSIGN CB_ACC:SENSITIVE           = tg-dthacc
           T-SMAALP.ACC_AMT:SENSITIVE = tg-dthacc
           CB_WAR:SENSITIVE           = tg-dthwar
           /*T-SMAALP.WAR_AMT:SENSITIVE = tg-dthwar*/
           T-SMAALP.WAR_AMT:VISIBLE = NO.

    IF P_ACTION = "VIEW" THEN DISABLE ALL WITH FRAME MAIN-FRAME.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

