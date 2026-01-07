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
&SCOPED-DEFINE RETURN-LIST      T-POLCOM.Pay_Frq, tg-bst_VAR, T-SMAALP.Retir_opt, RS-2FRQ
&SCOPED-DEFINE CAPS-LIST        
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE B-CANCEL         yes
&SCOPED-DEFINE MAX-CHAR-SIZE    240
&SCOPED-DEFINE MAX-NBR-LINES    4
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

{incl\TM-InitX.i}
{incl\GetProg.i}            /* Forward Declaration */
{incl\dq-lookup.i}
{insur\prod\alp\KYNCVRS.I}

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

DEF VAR LC_GrpProd  AS CHAR     NO-UNDO.
DEF VAR LI_GrpPol   AS INT      NO-UNDO.
DEF VAR LL_Bond     AS LOG      NO-UNDO.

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
&Scoped-define FIELDS-IN-QUERY-MAIN-FRAME T-POLCOM.Pay_Frq T-POLCOM.Net_Frq ~
T-POLCOM.Anl_Premium T-SMAALP.VarRate T-SMAALP.GrpProduct ~
T-SMAALP.GrpPolicy T-SMAALP.Bst_amt T-SMAALP.Bst_Startyr ~
T-SMAALP.Bst_Eachyr T-SMAALP.Bst_nbr T-SMAALP.Retir_opt ~
T-SMAALP.Annuity_year 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-FRAME T-POLCOM.Pay_Frq ~
T-POLCOM.Net_Frq T-SMAALP.VarRate T-SMAALP.GrpProduct T-SMAALP.GrpPolicy ~
T-SMAALP.Bst_amt T-SMAALP.Bst_Startyr T-SMAALP.Bst_Eachyr T-SMAALP.Bst_nbr ~
T-SMAALP.Retir_opt T-SMAALP.Annuity_year 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-FRAME T-POLCOM T-SMAALP
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-FRAME T-POLCOM
&Scoped-define SECOND-ENABLED-TABLE-IN-QUERY-MAIN-FRAME T-SMAALP
&Scoped-define QUERY-STRING-MAIN-FRAME FOR EACH T-POLCOM SHARE-LOCK, ~
      EACH T-SMAALP WHERE T-SMAALP.Pol_SerNo = T-POLCOM.Pol_SerNo SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH T-POLCOM SHARE-LOCK, ~
      EACH T-SMAALP WHERE T-SMAALP.Pol_SerNo = T-POLCOM.Pol_SerNo SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME T-POLCOM T-SMAALP
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME T-POLCOM
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-FRAME T-SMAALP


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS T-POLCOM.Pay_Frq T-POLCOM.Net_Frq ~
T-SMAALP.VarRate T-SMAALP.GrpProduct T-SMAALP.GrpPolicy T-SMAALP.Bst_amt ~
T-SMAALP.Bst_Startyr T-SMAALP.Bst_Eachyr T-SMAALP.Bst_nbr ~
T-SMAALP.Retir_opt T-SMAALP.Annuity_year 
&Scoped-define ENABLED-TABLES T-POLCOM T-SMAALP
&Scoped-define FIRST-ENABLED-TABLE T-POLCOM
&Scoped-define SECOND-ENABLED-TABLE T-SMAALP
&Scoped-Define ENABLED-OBJECTS TG-Bond tg-bst_VAR RS-2FRQ RECT-151 RECT-81 ~
RECT-83 
&Scoped-Define DISPLAYED-FIELDS T-POLCOM.Pay_Frq T-POLCOM.Net_Frq ~
T-POLCOM.Anl_Premium T-SMAALP.VarRate T-SMAALP.GrpProduct ~
T-SMAALP.GrpPolicy T-SMAALP.Bst_amt T-SMAALP.Bst_Startyr ~
T-SMAALP.Bst_Eachyr T-SMAALP.Bst_nbr T-SMAALP.Retir_opt ~
T-SMAALP.Annuity_year 
&Scoped-define DISPLAYED-TABLES T-POLCOM T-SMAALP
&Scoped-define FIRST-DISPLAYED-TABLE T-POLCOM
&Scoped-define SECOND-DISPLAYED-TABLE T-SMAALP
&Scoped-Define DISPLAYED-OBJECTS TG-Bond tg-bst_VAR RS-2FRQ LC_CurDesc ~
LC_CurDesc-2 LC_safirname 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_CurDesc LC_CurDesc-2 LC_safirname 
&Scoped-define List-2 T-POLCOM.Pay_Frq T-POLCOM.Net_Frq ~
T-POLCOM.Anl_Premium T-SMAALP.VarRate T-SMAALP.Bst_amt tg-bst_VAR ~
T-SMAALP.Bst_Startyr T-SMAALP.Bst_Eachyr T-SMAALP.Bst_nbr RS-2FRQ ~
T-SMAALP.Retir_opt 
&Scoped-define List-3 tg-bst_VAR T-SMAALP.Bst_Startyr T-SMAALP.Bst_Eachyr ~
T-SMAALP.Bst_nbr RS-2FRQ 
&Scoped-define List-4 T-POLCOM.Pay_Frq T-SMAALP.VarRate T-SMAALP.Bst_amt ~
tg-bst_VAR T-SMAALP.Retir_opt 
&Scoped-define List-6 T-POLCOM.Pay_Frq T-POLCOM.Net_Frq T-SMAALP.VarRate ~
T-SMAALP.Bst_amt tg-bst_VAR T-SMAALP.Bst_Startyr T-SMAALP.Bst_Eachyr ~
T-SMAALP.Bst_nbr RS-2FRQ T-SMAALP.Retir_opt T-SMAALP.Annuity_year 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Edit1 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "&Edit":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Edit".

DEFINE BUTTON Bn_Save1 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "&Save":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Save"
     FONT 4.

DEFINE VARIABLE LC_CurDesc AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 8.2 BY .81 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_CurDesc-2 AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 8.2 BY .81 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_safirname AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 40.6 BY .81 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE RS-2FRQ AS CHARACTER INITIAL "Y" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Yearly", "Y",
"Same As Premium", "S"
     SIZE 24.6 BY 2.71
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-151
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 41.8 BY 5.05.

DEFINE RECTANGLE RECT-73
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 78 BY 5.05.

DEFINE RECTANGLE RECT-80
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 86 BY 5.33.

DEFINE RECTANGLE RECT-81
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33.8 BY 5.33.

DEFINE RECTANGLE RECT-83
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27 BY 3.38.

DEFINE VARIABLE TG-Bond AS LOGICAL INITIAL no 
     LABEL "Bond Issued?" 
     VIEW-AS TOGGLE-BOX
     SIZE 20 BY .81 NO-UNDO.

DEFINE VARIABLE tg-bst_VAR AS LOGICAL INITIAL no 
     LABEL "Variable" 
     VIEW-AS TOGGLE-BOX
     SIZE 12.6 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-FRAME FOR 
      T-POLCOM, 
      T-SMAALP SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     T-POLCOM.Pay_Frq AT ROW 1.91 COL 8.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Yearly", "Y":U,
"Half-yearly", "H":U,
"Quarterly", "Q":U,
"Monthly", "M":U,
"Single Premium", "S":U
          SIZE 18.8 BY 4.19
          FGCOLOR 1 FONT 4
     T-POLCOM.Net_Frq AT ROW 1.95 COL 50.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Premium Amount" FORMAT ">>>,>>>,>>>,>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 18.2 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-POLCOM.Anl_Premium AT ROW 3.52 COL 50.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Annual Premium" FORMAT ">>>,>>>,>>>,>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 18.2 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-SMAALP.VarRate AT ROW 5 COL 50.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Variation Rate" FORMAT ">9%"
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-SMAALP.GrpProduct AT ROW 2.05 COL 93.8 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 10 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-SMAALP.GrpPolicy AT ROW 3.24 COL 93.8 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 18 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     TG-Bond AT ROW 4.38 COL 95.8
     T-SMAALP.Bst_amt AT ROW 7.48 COL 19.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Amount" FORMAT ">>>,>>>,>>>,>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 19 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     tg-bst_VAR AT ROW 7.52 COL 74.2
     T-SMAALP.Bst_Startyr AT ROW 8.67 COL 29.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Starts At" FORMAT ">9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-SMAALP.Bst_Eachyr AT ROW 9.95 COL 29.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Each" FORMAT ">9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-SMAALP.Bst_nbr AT ROW 11.1 COL 29.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Number Of Boosters"
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     RS-2FRQ AT ROW 9.05 COL 63.6 NO-LABEL
     LC_CurDesc AT ROW 1.95 COL 70.8 COLON-ALIGNED NO-LABEL
     T-SMAALP.Retir_opt AT ROW 7.86 COL 93.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Lump Sum", "L":U,
"Annuity", "A":U,
"Whole Life", "H":U
          SIZE 15.2 BY 3.43
          FGCOLOR 1 FONT 4
     T-SMAALP.Annuity_year AT ROW 9 COL 115.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Year(s)" FORMAT ">>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     Bn_Save1 AT ROW 1.95 COL 119 HELP
          "Save"
     LC_CurDesc-2 AT ROW 7.52 COL 39.8 COLON-ALIGNED NO-LABEL
     Bn_Edit1 AT ROW 1.95 COL 119 HELP
          "Edit"
     LC_safirname AT ROW 5.29 COL 83 COLON-ALIGNED NO-LABEL
     RECT-73 AT ROW 1.52 COL 5.4
     RECT-80 AT ROW 7.05 COL 5.4
     RECT-151 AT ROW 1.52 COL 84.4
     RECT-81 AT ROW 7.05 COL 92
     RECT-83 AT ROW 8.71 COL 62
     " Additional Booster" VIEW-AS TEXT
          SIZE 21.6 BY .67 AT ROW 6.81 COL 6.8
          FGCOLOR 12 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1.14 ROW 10
         SIZE 128.2 BY 11.76
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     "Sales Man Policy Number" VIEW-AS TEXT
          SIZE 25.6 BY .67 AT ROW 1.19 COL 86.8
          FGCOLOR 12 FONT 4
     " Cash Value Payable" VIEW-AS TEXT
          SIZE 20 BY .67 AT ROW 6.76 COL 93.6
          FGCOLOR 12 FONT 4
     " Regular Premium" VIEW-AS TEXT
          SIZE 17.4 BY .67 AT ROW 1.19 COL 6.8
          FGCOLOR 12 FONT 4
     " Frequency" VIEW-AS TEXT
          SIZE 13.8 BY .67 AT ROW 8.38 COL 64.2
          FONT 6
     " Year(s)" VIEW-AS TEXT
          SIZE 9.4 BY .76 AT ROW 8.76 COL 41.8
     " Year(s)" VIEW-AS TEXT
          SIZE 9 BY .76 AT ROW 10.05 COL 41.8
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
         COLUMN             = 18.2
         ROW                = 9.48
         HEIGHT             = 20.76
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
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN T-SMAALP.Annuity_year IN FRAME MAIN-FRAME
   6 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR BUTTON Bn_Edit1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Edit1:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "0".

/* SETTINGS FOR BUTTON Bn_Save1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Save1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN T-SMAALP.Bst_amt IN FRAME MAIN-FRAME
   2 4 6 EXP-LABEL EXP-FORMAT                                           */
/* SETTINGS FOR FILL-IN T-SMAALP.Bst_Eachyr IN FRAME MAIN-FRAME
   2 3 6 EXP-LABEL EXP-FORMAT                                           */
/* SETTINGS FOR FILL-IN T-SMAALP.Bst_nbr IN FRAME MAIN-FRAME
   2 3 6 EXP-LABEL                                                      */
/* SETTINGS FOR FILL-IN T-SMAALP.Bst_Startyr IN FRAME MAIN-FRAME
   2 3 6 EXP-LABEL EXP-FORMAT                                           */
/* SETTINGS FOR FILL-IN LC_CurDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CurDesc-2 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_safirname IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN T-POLCOM.Net_Frq IN FRAME MAIN-FRAME
   2 6 EXP-LABEL EXP-FORMAT                                             */
/* SETTINGS FOR RADIO-SET T-POLCOM.Pay_Frq IN FRAME MAIN-FRAME
   2 4 6                                                                */
/* SETTINGS FOR RECTANGLE RECT-73 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-80 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET T-SMAALP.Retir_opt IN FRAME MAIN-FRAME
   2 4 6                                                                */
/* SETTINGS FOR RADIO-SET RS-2FRQ IN FRAME MAIN-FRAME
   2 3 6                                                                */
/* SETTINGS FOR TOGGLE-BOX tg-bst_VAR IN FRAME MAIN-FRAME
   2 3 4 6                                                              */
/* SETTINGS FOR FILL-IN T-SMAALP.VarRate IN FRAME MAIN-FRAME
   2 4 6 EXP-LABEL EXP-FORMAT                                           */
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


&Scoped-define SELF-NAME T-SMAALP.Annuity_year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMAALP.Annuity_year MAIN-WIN
ON LEAVE OF T-SMAALP.Annuity_year IN FRAME MAIN-FRAME /* Year(s) */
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


&Scoped-define SELF-NAME Bn_Edit1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Edit1 MAIN-WIN
ON CHOOSE OF Bn_Edit1 IN FRAME MAIN-FRAME /* Edit */
DO:
/*
ASSIGN Bn_Save1:VISIBLE              = TRUE
       Bn_Edit1:VISIBLE              = FALSE
       T-SMAALP.GrpProduct:SENSITIVE = TRUE       
       T-SMAALP.GrpPolicy:SENSITIVE  = TRUE
       TG-Bond:SENSITIVE             = TRUE.
*/       
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Save1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Save1 MAIN-WIN
ON CHOOSE OF Bn_Save1 IN FRAME MAIN-FRAME /* Save */
DO:
    /*
    ASSIGN Bn_Edit1:VISIBLE              = TRUE
           Bn_Save1:VISIBLE              = FALSE           
           T-SMAALP.GrpProduct:SENSITIVE = FALSE           
           T-SMAALP.GrpPolicy:SENSITIVE  = FALSE
           TG-Bond:SENSITIVE             = FALSE.
    
    RUN ValidateGrp.                                          
    IF RETURN-VALUE <> "" THEN DO:    
        ASSIGN T-SMAALP.GrpProduct:SCREEN-VALUE = LC_GrpProd          
               T-SMAALP.GrpProduct
               T-SMAALP.GrpPolicy:SCREEN-VALUE  = STRING(LI_GrpPol)   
               T-SMAALP.GrpPolicy
               TG-Bond:SCREEN-VALUE             = STRING(LL_Bond) 
               TG-Bond
               LC_SafirName:SCREEN-VALUE        = "".        
    END.
    ELSE DO:
        ASSIGN T-SMAALP.GrpProduct
               T-SMAALP.GrpPolicy.
        FIND SMAALP WHERE SMAALP.POL_SERNO = T-SMAALP.POL_SERNO EXCLUSIVE-LOCK NO-ERROR.
        IF AVAIL SMAALP THEN ASSIGN SMAALP.GrpProduct    = T-SMAALP.GrpProduct
                                    SMAALP.GrpPolicy     = T-SMAALP.GrpPolicy
                                    /*SMAALP.Sales_SerNo   = (IF TG-Bond THEN 3 ELSE 0)*/
                                    TG-Bond:SCREEN-VALUE = STRING((IF SMAALP.Sales_SerNo > 0 THEN YES ELSE NO))
                                    TG-Bond
                                    T-SMAALP.Sales_Serno = (IF TG-Bond THEN 3 ELSE 0)
                                    LC_GrpProd           = SMAALP.GrpProduct
                                    LI_GrpPol            = SMAALP.GrpPolicy
                                    LL_Bond              = TG-Bond. 
        ELSE DO :
            MESSAGE "SMAALP record is locked!" VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
        END.        
    END.
    
    RUN Get_Name.
    */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SMAALP.Bst_amt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMAALP.Bst_amt MAIN-WIN
ON LEAVE OF T-SMAALP.Bst_amt IN FRAME MAIN-FRAME /* Amount */
DO:
   ASSIGN LC_SELF = SELF:TABLE + "." + SELF:NAME.
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = 0 THEN DO:
       ASSIGN T-SMAALP.Bst_Eachyr  = 0
              T-SMAALP.Bst_nbr     = 0
              T-SMAALP.Bst_Startyr = 0
              T-SMAALP.Bst_var     = 0
              tg-bst_VAR           = NO.
       DISPLAY {&list-3} WITH FRAME main-frame.
       DISable {&list-3} WITH FRAME main-frame.
   END.
   ELSE DO:
      enable {&list-3} WITH FRAME main-frame.
      RUN INSUR\PROD\ALP\KYN-VAL.P(LC_SELF,OUTPUT PC_MSG).
      IF PC_MSG <> "" THEN DO:
          MESSAGE PC_MSG.
          RETURN NO-APPLY.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SMAALP.Bst_Eachyr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMAALP.Bst_Eachyr MAIN-WIN
ON LEAVE OF T-SMAALP.Bst_Eachyr IN FRAME MAIN-FRAME /* Each */
DO:
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SMAALP.Bst_nbr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMAALP.Bst_nbr MAIN-WIN
ON LEAVE OF T-SMAALP.Bst_nbr IN FRAME MAIN-FRAME /* Number Of Boosters */
DO:
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SMAALP.Bst_Startyr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMAALP.Bst_Startyr MAIN-WIN
ON LEAVE OF T-SMAALP.Bst_Startyr IN FRAME MAIN-FRAME /* Starts At */
DO:
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SMAALP.GrpPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMAALP.GrpPolicy MAIN-WIN
ON HELP OF T-SMAALP.GrpPolicy IN FRAME MAIN-FRAME /* Policy */
DO:
    /*DEF VAR LC_RETURN AS CHAR NO-UNDO.
    RUN HELP\SRCH_ALLPOL.W(FALSE, T-SMAALP.GrpProduct, INPUT-OUTPUT LC_RETURN).
                          MESSAGE LC_return.
    ASSIGN {&SELF-NAME}:SCREEN-VALUE = ENTRY(1,LC_RETURN)
           {&SELF-NAME}.  */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMAALP.GrpPolicy MAIN-WIN
ON LEAVE OF T-SMAALP.GrpPolicy IN FRAME MAIN-FRAME /* Policy */
DO:
    ASSIGN {&SELF-NAME}.
    
    RUN INSUR\PROD\ALP\KYN-VAL.P("T-SMAALP.GrpPolicy",OUTPUT PC_MSG).
    IF PC_MSG <> "" THEN DO:
       MESSAGE PC_MSG.
       RETURN "ERROR".
    END.
    
    RUN GET_Name.
    
    RETURN "".
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SMAALP.GrpProduct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMAALP.GrpProduct MAIN-WIN
ON LEAVE OF T-SMAALP.GrpProduct IN FRAME MAIN-FRAME /* Product */
DO:
    ASSIGN {&SELF-NAME}:SCREEN-VALUE = CAPS({&SELF-NAME}:SCREEN-VALUE)
           {&SELF-NAME}.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-POLCOM.Net_Frq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-POLCOM.Net_Frq MAIN-WIN
ON LEAVE OF T-POLCOM.Net_Frq IN FRAME MAIN-FRAME /* Premium Amount */
DO:
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}.
   RUN FRQ_VALUES.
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


&Scoped-define SELF-NAME T-SMAALP.Retir_opt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMAALP.Retir_opt MAIN-WIN
ON VALUE-CHANGED OF T-SMAALP.Retir_opt IN FRAME MAIN-FRAME
DO:
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}
          T-SMAALP.Retir_opt              = {&SELF-NAME}
          T-SMAALP.Annuity_year:VISIBLE   = ({&SELF-NAME} = "A")
          T-SMAALP.Annuity_year:SENSITIVE = ({&SELF-NAME} = "A").
   IF {&SELF-NAME} <> "A" then do:
      assign T-SMAALP.Annuity_year = 0.
   end.
   else DO:
       IF T-STRALP.MinAnnuityPrd = T-STRALP.MaxAnnuityPrd THEN
          assign T-SMAALP.Annuity_year:screen-value = string(T-STRALP.MinAnnuityPrd)
                 T-SMAALP.Annuity_year.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RS-2FRQ
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RS-2FRQ MAIN-WIN
ON VALUE-CHANGED OF RS-2FRQ IN FRAME MAIN-FRAME
DO:
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}
          T-SMAALP.Bst_frqYearly = ({&SELF-NAME} = "Y").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TG-Bond
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TG-Bond MAIN-WIN
ON VALUE-CHANGED OF TG-Bond IN FRAME MAIN-FRAME /* Bond Issued? */
DO:
    ASSIGN {&SELF-NAME}
           T-SMAALP.Sales_Serno = (IF TG-Bond THEN 3 ELSE 0).    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tg-bst_VAR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tg-bst_VAR MAIN-WIN
ON VALUE-CHANGED OF tg-bst_VAR IN FRAME MAIN-FRAME /* Variable */
DO:
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}.
    IF T-SMAALP.BST_AMT = 0 OR T-SMAALP.VARRATE = 0 THEN ASSIGN tg-bst_VAR:SCREEN-VALUE = STRING(NO)
                                                                tg-bst_VAR.
    ASSIGN T-SMAALP.Bst_var = (IF tg-bst_VAR THEN T-SMAALP.VARRATE ELSE 0).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SMAALP.VarRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMAALP.VarRate MAIN-WIN
ON LEAVE OF T-SMAALP.VarRate IN FRAME MAIN-FRAME /* Variation Rate */
DO:
   ASSIGN LC_SELF = SELF:TABLE + "." + SELF:NAME.
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}.
   RUN INSUR\PROD\ALP\KYN-VAL.P(LC_SELF,OUTPUT PC_MSG).
   IF PC_MSG <> "" THEN DO:
       MESSAGE PC_MSG.
       RETURN NO-APPLY.
   END.
   IF T-SMAALP.varrate = 0 THEN ASSIGN tg-bst_VAR:SCREEN-VALUE = STRING(NO)
                                       tg-bst_VAR.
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
DEFINE VAR LI_ORG_CVRA_AMT AS DEC NO-UNDO.
DEFINE VAR LI_ORG_PRM AS DEC NO-UNDO.
IF P_ACTION = "VIEW" THEN RETURN "".

ASSIGN T-SMAALP.Bst_frqYearly = (RS-2FRQ = "Y")
       T-SMAALP.Bst_var       = (IF tg-bst_VAR THEN T-SMAALP.VARRATE ELSE 0)
       T-SMAALP.Income        = 0
       T-SMAALP.PrmPct        = 0
       T-SMAALP.ANN_CUMUL = 0
       T-SMAALP.SAR_Type      = "M". /* THIS MEANS THE SUM AT RISK IS THE CAPITAL - SOP */
IF T-SMAALP.Bst_Amt > 0 AND T-SMAALP.BSTFND = "" THEN
   ASSIGN T-SMAALP.BSTFND = T-SMAALP.PRMFND.
IF T-SMAALP.Bst_Amt = 0 THEN ASSIGN T-SMAALP.BSTFND = "".
/*IF t-smaalp.cvra_amt = 0 THEN t-smaalp.cvra_amt = t-polcom.anl_premium.*/
IF NOT t-smaalp.plamd  THEN ASSIGN t-smaalp.cvra_amt = t-polcom.anl_premium.
ELSE DO:
    ASSIGN LI_ORG_CVRA_AMT  = DEC(DQ-LOOKUP("ORG_CVRA_AMT", T-SMAALP.AMND_DATA, "0", "=|"))
           LI_ORG_PRM       = DEC(DQ-LOOKUP("ORG_PRM", T-SMAALP.AMND_DATA, "0", "=|"))
           t-smaalp.cvra_amt = LI_ORG_CVRA_AMT - LI_ORG_PRM + t-polcom.anl_premium.
END.
ASSIGN T-SMAALP.CVRA_VAR = T-SMAALP.VARRATE.
/*SH*/
ASSIGN T-SMAALP.CVRA_PCT = 0 
       T-SMAALP.CVRB_PCT = 0 
       T-SMAALP.CVRC_PCT = 0.
/*SH*/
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
  DISPLAY TG-Bond tg-bst_VAR RS-2FRQ LC_CurDesc LC_CurDesc-2 LC_safirname 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-POLCOM THEN 
    DISPLAY T-POLCOM.Pay_Frq T-POLCOM.Net_Frq T-POLCOM.Anl_Premium 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-SMAALP THEN 
    DISPLAY T-SMAALP.VarRate T-SMAALP.GrpProduct T-SMAALP.GrpPolicy 
          T-SMAALP.Bst_amt T-SMAALP.Bst_Startyr T-SMAALP.Bst_Eachyr 
          T-SMAALP.Bst_nbr T-SMAALP.Retir_opt T-SMAALP.Annuity_year 
      WITH FRAME MAIN-FRAME.
  ENABLE T-POLCOM.Pay_Frq T-POLCOM.Net_Frq T-SMAALP.VarRate T-SMAALP.GrpProduct 
         T-SMAALP.GrpPolicy TG-Bond T-SMAALP.Bst_amt tg-bst_VAR 
         T-SMAALP.Bst_Startyr T-SMAALP.Bst_Eachyr T-SMAALP.Bst_nbr RS-2FRQ 
         T-SMAALP.Retir_opt T-SMAALP.Annuity_year RECT-151 RECT-81 RECT-83 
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
   DEF VAR li AS INT NO-UNDO.

   ASSIGN li = MAX(INDEX("YH Q       M",T-POLCOM.Pay_Frq),1)
          T-POLCOM.Anl_Premium  = ROUND(T-POLCOM.Net_Frq * LI,0).
   
   DISPLAY T-POLCOM.Net_Frq T-POLCOM.Anl_Premium WITH FRAME MAIN-FRAME.
   RUN INSUR\PROD\ALP\KYN-VAL.P("T-POLCOM.ANL_PREMIUM",OUTPUT PC_MSG).
   IF PC_MSG <> "" THEN DO:
      MESSAGE PC_MSG.
      RETURN "ERROR".
   END.
   RUN INSUR\PROD\ALP\KYN-VAL.P("T-POLCOM.Net_Frq",OUTPUT PC_MSG).
   IF PC_MSG <> "" THEN DO:
      MESSAGE PC_MSG.
      RETURN "ERROR".
   END.
   RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Get_Name MAIN-WIN 
PROCEDURE Get_Name :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    DEF BUFFER B-POLCOM FOR POLCOM.
    FIND B-POLCOM WHERE B-POLCOM.Rec_Type  = "1" 
                    AND B-POLCOM.Product   = T-SMAALP.GrpProduct
                    AND B-POLCOM.Policy_No = T-SMAALP.GrpPolicy NO-LOCK NO-ERROR.
    IF AVAIL B-POLCOM THEN DO:
        FIND PERSONS WHERE PERSONS.PIN = B-POLCOM.PIN NO-LOCK NO-ERROR.
        IF AVAIL PERSONS THEN DO:
            LC_safirname:SCREEN-VALUE = {INCL\FULLNAME.I}.
        END.
        ELSE DO:
            LC_safirname:SCREEN-VALUE = "".
        END.
    END.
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
DEF VAR Li          AS INT      NO-UNDO.

FIND FIRST T-POLCOM SHARE-LOCK NO-WAIT NO-ERROR.
FIND FIRST T-SMAALP SHARE-LOCK NO-WAIT NO-ERROR.
FIND FIRST T-STRALP NO-LOCK NO-ERROR.

DO WITH FRAME MAIN-FRAME:
    ASSIGN tg-bst_VAR  = (T-SMAALP.BST_AMT > 0 AND T-SMAALP.VARRATE > 0 AND T-SMAALP.Bst_var > 0)
           RS-2FRQ     = (IF T-SMAALP.Bst_frqYearly THEN "Y" ELSE "S").
          /* LL_work     = T-POLCOM.Pay_Frq:DISABLE("Single Premium").*/
    ASSIGN li = MAX(INDEX("YH Q       M",T-POLCOM.Pay_Frq),1)
           T-POLCOM.Anl_Premium  = ROUND(T-POLCOM.Net_Frq * LI,0).
    RUN InitializeFrq.
    RUN lib\GetCYDes.p (T-POLCOM.Cur_Code, no, OUTPUT LC_Work).
    ASSIGN li_dec       = INT(ENTRY(3,LC_Work))
           LC_CurDesc   = ENTRY(2,LC_Work)
           LC_CurDesc-2 = LC_CurDesc
           LC_GrpProd   = T-SMAALP.GrpProduct
           LI_GrpPol    = T-SMAALP.GrpPolicy
           LL_Bond      = (IF T-SMAALP.Sales_SerNo > 0 THEN YES ELSE NO).           

    FIND SMAALP WHERE SMAALP.POL_SERNO = T-SMAALP.POL_SERNO NO-LOCK NO-ERROR.
    IF AVAIL SMAALP THEN DO:
        ASSIGN LC_GrpProd   = SMAALP.GrpProduct
               LI_GrpPol    = SMAALP.GrpPolicy
               LL_Bond      = (IF SMAALP.Sales_SerNo > 0 THEN YES ELSE NO).
               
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
DEF VAR LL_WORK     AS LOG      NO-UNDO.

DO WITH FRAME MAIN-FRAME:
     IF AVAILABLE T-STRALP THEN DO:
        IF NOT T-STRALP.CmpAnnuityWholeLife THEN ASSIGN LL_WORK = T-SMAALP.Retir_opt:DISABLE("Whole Life").
                                            ELSE ASSIGN LL_WORK = T-SMAALP.Retir_opt:ENABLE("Whole Life").
        IF NOT T-STRALP.CmpAnnuityGuarYear  THEN ASSIGN LL_WORK = T-SMAALP.Retir_opt:DISABLE("Annuity").
                                            ELSE ASSIGN LL_WORK = T-SMAALP.Retir_opt:ENABLE("Annuity").
    END.
    /*ASSIGN tg-bst_VAR:SENSITIVE = (T-SMAALP.PrmPct <> 0).*/
    APPLY "VALUE-CHANGED" TO T-SMAALP.Retir_opt.
    /*IF T-SMAALP.Income = 0 THEN DO:
        DISABLE ALL WITH FRAME MAIN-FRAME.
        ASSIGN T-SMAALP.Income:SENSITIVE = TRUE
               T-SMAALP.PrmPct:SENSITIVE = YES.
    END.*/
    IF T-SMAALP.Bst_amt = 0 THEN DO:
        DISABLE {&list-3} WITH FRAME MAIN-FRAME.
    END.

    RUN GET_Name.
    IF P_ACTION = "VIEW" THEN DISABLE ALL WITH FRAME MAIN-FRAME.                               

    IF T-SMAALP.Sales_Serno > 0 THEN DO:
        ASSIGN TG-Bond:SCREEN-VALUE = "YES"
               TG-BOND.
    END.
    ELSE DO:
        ASSIGN TG-Bond:SCREEN-VALUE = "NO"
               TG-BOND.
    END.                              
    /*
    IF T-POLCOM.Rec_Type = "1" AND INDEX("IA",T-POLCOM.Status_Code) > 0
       THEN ASSIGN Bn_Edit1:SENSITIVE = TRUE
                   Bn_Save1:SENSITIVE = TRUE.                   
       ELSE ASSIGN Bn_Edit1:SENSITIVE = FALSE
                   Bn_Save1:SENSITIVE = FALSE.
    */
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateGrp MAIN-WIN 
PROCEDURE ValidateGrp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
                         
    IF TRIM(T-SMAALP.GrpProduct) = "" AND T-SMAALP.GrpPolicy = 0 THEN DO:
        ASSIGN LC_SafirName:SCREEN-VALUE = "".
        RETURN "".
    END.
    FIND PRODUCT WHERE PRODUCT.Product = T-SMAALP.GrpProduct NO-LOCK NO-ERROR.
    IF AVAILABLE PRODUCT THEN DO:
        DEF BUFFER B-POLCOM FOR POLCOM.
        
        FIND B-POLCOM WHERE B-POLCOM.Rec_Type  = "1"
                        AND B-POLCOM.Product   = T-SMAALP.GrpProduct
                        AND B-POLCOM.Policy_No = T-SMAALP.GrpPolicy NO-LOCK NO-ERROR.
        IF AVAILABLE B-POLCOM THEN DO:
            IF B-POLCOM.STATUS_CODE = "I" THEN DO:
                RUN INSUR\PROD\ALPGETSTR.P (B-POLCOM.PRODUCT,B-POLCOM.STR_NO,"PrefixCode",B-POLCOM.CUR_CODE,OUTPUT LC_Work).        
                IF TRIM(LC_Work) <> {&SAFIR_PLAN} THEN DO:                    
                    MESSAGE "Product must be SAFIR PLAN.".
                    RETURN "ERROR".
                END.
            END.
            ELSE DO:                
                MESSAGE "Policy should be Inforce".
                RETURN "ERROR".
            END.
        END.
        ELSE DO:                
            MESSAGE "Invalid Policy No.".
            RETURN "ERROR".
        END.
    END.
    ELSE DO:            
        MESSAGE "Invalid Product Name.".
        RETURN "ERROR".
    END.        
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

