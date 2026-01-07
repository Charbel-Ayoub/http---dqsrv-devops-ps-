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
DEF VAR LC_nonpay       AS CHAR     NO-UNDO.
DEF VAR LC_SARtype      AS CHAR     NO-UNDO.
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
&Scoped-define FIELDS-IN-QUERY-MAIN-FRAME T-SMAALP.Income T-SMAALP.PrmPct ~
T-POLCOM.Net_Frq T-SMAALP.VarRate T-POLCOM.Pay_Frq T-SMAALP.Bst_amt ~
T-SMAALP.Bst_Startyr T-SMAALP.Bst_Eachyr T-SMAALP.Bst_nbr ~
T-SMAALP.Retir_opt T-SMAALP.Annuity_year T-POLCOM.Anl_Premium 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-FRAME T-SMAALP.Income ~
T-SMAALP.PrmPct T-SMAALP.VarRate T-POLCOM.Pay_Frq T-SMAALP.Bst_amt ~
T-SMAALP.Bst_Startyr T-SMAALP.Bst_Eachyr T-SMAALP.Bst_nbr ~
T-SMAALP.Retir_opt T-SMAALP.Annuity_year 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-FRAME T-SMAALP T-POLCOM
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-FRAME T-SMAALP
&Scoped-define SECOND-ENABLED-TABLE-IN-QUERY-MAIN-FRAME T-POLCOM
&Scoped-define QUERY-STRING-MAIN-FRAME FOR EACH T-POLCOM SHARE-LOCK, ~
      EACH T-SMAALP WHERE T-SMAALP.Pol_SerNo = T-POLCOM.Pol_SerNo SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH T-POLCOM SHARE-LOCK, ~
      EACH T-SMAALP WHERE T-SMAALP.Pol_SerNo = T-POLCOM.Pol_SerNo SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME T-POLCOM T-SMAALP
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME T-POLCOM
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-FRAME T-SMAALP


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS T-SMAALP.Income T-SMAALP.PrmPct ~
T-SMAALP.VarRate T-POLCOM.Pay_Frq T-SMAALP.Bst_amt T-SMAALP.Bst_Startyr ~
T-SMAALP.Bst_Eachyr T-SMAALP.Bst_nbr T-SMAALP.Retir_opt ~
T-SMAALP.Annuity_year 
&Scoped-define ENABLED-TABLES T-SMAALP T-POLCOM
&Scoped-define FIRST-ENABLED-TABLE T-SMAALP
&Scoped-define SECOND-ENABLED-TABLE T-POLCOM
&Scoped-Define ENABLED-OBJECTS tg-bst_VAR RS-2FRQ CB_non CB_SAR RECT-81 ~
RECT-83 RECT-84 RECT-85 
&Scoped-Define DISPLAYED-FIELDS T-SMAALP.Income T-SMAALP.PrmPct ~
T-POLCOM.Net_Frq T-SMAALP.VarRate T-POLCOM.Pay_Frq T-SMAALP.Bst_amt ~
T-SMAALP.Bst_Startyr T-SMAALP.Bst_Eachyr T-SMAALP.Bst_nbr ~
T-SMAALP.Retir_opt T-SMAALP.Annuity_year T-POLCOM.Anl_Premium 
&Scoped-define DISPLAYED-TABLES T-SMAALP T-POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE T-SMAALP
&Scoped-define SECOND-DISPLAYED-TABLE T-POLCOM
&Scoped-Define DISPLAYED-OBJECTS tg-bst_VAR RS-2FRQ LC_CurDesc LC_CurDesc-2 ~
CB_non LC_NONDES CB_SAR LC_SARDES 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_CurDesc LC_CurDesc-2 LC_NONDES LC_SARDES 
&Scoped-define List-2 T-SMAALP.Income T-SMAALP.PrmPct T-POLCOM.Net_Frq ~
T-SMAALP.VarRate T-POLCOM.Pay_Frq T-SMAALP.Bst_amt tg-bst_VAR ~
T-SMAALP.Bst_Startyr T-SMAALP.Bst_Eachyr T-SMAALP.Bst_nbr RS-2FRQ ~
T-SMAALP.Retir_opt T-POLCOM.Anl_Premium 
&Scoped-define List-3 tg-bst_VAR T-SMAALP.Bst_Startyr T-SMAALP.Bst_Eachyr ~
T-SMAALP.Bst_nbr RS-2FRQ 
&Scoped-define List-4 T-SMAALP.VarRate T-POLCOM.Pay_Frq T-SMAALP.Bst_amt ~
tg-bst_VAR T-SMAALP.Retir_opt 
&Scoped-define List-6 T-SMAALP.Income T-SMAALP.PrmPct T-POLCOM.Net_Frq ~
T-SMAALP.VarRate T-POLCOM.Pay_Frq T-SMAALP.Bst_amt tg-bst_VAR ~
T-SMAALP.Bst_Startyr T-SMAALP.Bst_Eachyr T-SMAALP.Bst_nbr RS-2FRQ ~
T-SMAALP.Retir_opt T-SMAALP.Annuity_year 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE VARIABLE CB_non AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Not Applicable" 
     DROP-DOWN-LIST
     SIZE 42 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE CB_SAR AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Not Applicable" 
     DROP-DOWN-LIST
     SIZE 42 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurDesc AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 8.2 BY .81 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_CurDesc-2 AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 8.2 BY .81 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_NONDES AS CHARACTER FORMAT " X(256)":U INITIAL "Non Payment Option" 
      VIEW-AS TEXT 
     SIZE 21.4 BY .62 TOOLTIP "Policy Currency"
     FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_SARDES AS CHARACTER FORMAT " X(256)":U INITIAL "Sum at Risk Option" 
      VIEW-AS TEXT 
     SIZE 21.4 BY .57 TOOLTIP "sar"
     FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE RS-2FRQ AS CHARACTER INITIAL "Y" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Yearly", "Y",
"Same As Premium", "S"
     SIZE 24.6 BY 2.71
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-73
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 75.6 BY 4.62.

DEFINE RECTANGLE RECT-80
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 75.6 BY 6.67.

DEFINE RECTANGLE RECT-81
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 45.2 BY 2.91.

DEFINE RECTANGLE RECT-82
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 45.2 BY 4.57.

DEFINE RECTANGLE RECT-83
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 27 BY 3.38.

DEFINE RECTANGLE RECT-84
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 45.4 BY 1.71.

DEFINE RECTANGLE RECT-85
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 45.4 BY 1.57.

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
     T-SMAALP.Income AT ROW 1.95 COL 19.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Income" FORMAT ">>>,>>>,>>>,>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 19 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-SMAALP.PrmPct AT ROW 3.19 COL 26.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Premium %" FORMAT ">9.99%"
          VIEW-AS FILL-IN NATIVE 
          SIZE 12.4 BY 1
          BGCOLOR 15 FGCOLOR 1 
     T-POLCOM.Net_Frq AT ROW 3 COL 104.4 COLON-ALIGNED NO-LABEL AUTO-RETURN  FORMAT ">>>,>>>,>>>,>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 18.2 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-SMAALP.VarRate AT ROW 4.52 COL 26.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Variation Rate" FORMAT ">9%"
          VIEW-AS FILL-IN NATIVE 
          SIZE 12 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-POLCOM.Pay_Frq AT ROW 1.62 COL 85.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Yearly", "Y":U,
"Half-yearly", "H":U,
"Quarterly", "Q":U,
"Monthly", "M":U,
"Single Premium", "S":U
          SIZE 18.8 BY 4.05
          FGCOLOR 1 FONT 4
     T-SMAALP.Bst_amt AT ROW 7.05 COL 19.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Amount" FORMAT ">>>,>>>,>>>,>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 19 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     tg-bst_VAR AT ROW 7.1 COL 63.8
     T-SMAALP.Bst_Startyr AT ROW 8.33 COL 29.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Starts At" FORMAT ">9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-SMAALP.Bst_Eachyr AT ROW 9.62 COL 29.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Each" FORMAT ">9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-SMAALP.Bst_nbr AT ROW 10.86 COL 29.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Number Of Boosters"
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     RS-2FRQ AT ROW 8.71 COL 53.2 NO-LABEL
     T-SMAALP.Retir_opt AT ROW 6.33 COL 85.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Lump Sum", "L":U,
"Annuity", "A":U,
"Whole Life", "H":U
          SIZE 15.2 BY 2.48
          FGCOLOR 1 FONT 4
     T-SMAALP.Annuity_year AT ROW 7.05 COL 106.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Year(s)" FORMAT ">>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LC_CurDesc AT ROW 2.05 COL 39.8 COLON-ALIGNED NO-LABEL
     T-POLCOM.Anl_Premium AT ROW 3.14 COL 59.2 COLON-ALIGNED AUTO-RETURN 
          LABEL "Annual Premium" FORMAT ">>>,>>>,>>>,>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 18.2 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LC_CurDesc-2 AT ROW 7.1 COL 39.8 COLON-ALIGNED NO-LABEL
     CB_non AT ROW 11.38 COL 83.4 COLON-ALIGNED NO-LABEL
     LC_NONDES AT ROW 10.71 COL 82.8 COLON-ALIGNED NO-LABEL
     CB_SAR AT ROW 9.52 COL 83.2 COLON-ALIGNED NO-LABEL
     LC_SARDES AT ROW 8.91 COL 82.8 COLON-ALIGNED NO-LABEL
     " Frequency" VIEW-AS TEXT
          SIZE 11.6 BY .67 AT ROW 1 COL 85.8
          FGCOLOR 12 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1.14 ROW 10
         SIZE 128.2 BY 11.76
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     " Additional Booster" VIEW-AS TEXT
          SIZE 19.6 BY .67 AT ROW 5.86 COL 6.8
          FGCOLOR 12 FONT 4
     " Cash Value Payable" VIEW-AS TEXT
          SIZE 20 BY .67 AT ROW 5.76 COL 84.8
          FGCOLOR 12 FONT 4
     " Regular Premium" VIEW-AS TEXT
          SIZE 17.4 BY .67 AT ROW 1 COL 6.8
          FGCOLOR 12 FONT 4
     " Frequency" VIEW-AS TEXT
          SIZE 13.8 BY .67 AT ROW 8.05 COL 53.8
          FONT 6
     " Year(s)" VIEW-AS TEXT
          SIZE 9.4 BY .76 AT ROW 8.43 COL 41.8
     " Year(s)" VIEW-AS TEXT
          SIZE 9 BY .76 AT ROW 9.71 COL 41.8
     "Premium" VIEW-AS TEXT
          SIZE 10.8 BY .67 AT ROW 2.24 COL 106
          FONT 6
     RECT-73 AT ROW 1.19 COL 5.4
     RECT-80 AT ROW 6 COL 5.4
     RECT-82 AT ROW 1.19 COL 83
     RECT-81 AT ROW 6 COL 83
     RECT-83 AT ROW 8.38 COL 51.6
     RECT-84 AT ROW 10.95 COL 83
     RECT-85 AT ROW 9.14 COL 83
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
         COLUMN             = 25.6
         ROW                = 10.38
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
/* SETTINGS FOR FILL-IN T-SMAALP.Bst_amt IN FRAME MAIN-FRAME
   2 4 6 EXP-LABEL EXP-FORMAT                                           */
/* SETTINGS FOR FILL-IN T-SMAALP.Bst_Eachyr IN FRAME MAIN-FRAME
   2 3 6 EXP-LABEL EXP-FORMAT                                           */
/* SETTINGS FOR FILL-IN T-SMAALP.Bst_nbr IN FRAME MAIN-FRAME
   2 3 6 EXP-LABEL                                                      */
/* SETTINGS FOR FILL-IN T-SMAALP.Bst_Startyr IN FRAME MAIN-FRAME
   2 3 6 EXP-LABEL EXP-FORMAT                                           */
/* SETTINGS FOR FILL-IN T-SMAALP.Income IN FRAME MAIN-FRAME
   2 6 EXP-LABEL EXP-FORMAT                                             */
/* SETTINGS FOR FILL-IN LC_CurDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CurDesc-2 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_NONDES IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_SARDES IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN T-POLCOM.Net_Frq IN FRAME MAIN-FRAME
   NO-ENABLE 2 6 EXP-LABEL EXP-FORMAT                                   */
/* SETTINGS FOR RADIO-SET T-POLCOM.Pay_Frq IN FRAME MAIN-FRAME
   2 4 6                                                                */
/* SETTINGS FOR FILL-IN T-SMAALP.PrmPct IN FRAME MAIN-FRAME
   2 6 EXP-LABEL EXP-FORMAT                                             */
/* SETTINGS FOR RECTANGLE RECT-73 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-80 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-82 IN FRAME MAIN-FRAME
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
       /*{&List-3}:SENSITIVE = NO.*/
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


&Scoped-define SELF-NAME CB_non
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_non MAIN-WIN
ON VALUE-CHANGED OF CB_non IN FRAME MAIN-FRAME
DO:
  IF {&SELF-NAME} <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
  ASSIGN {&self-name}.
  {incl\GETCOMBO.I LC_nonpay CB_non}.
  IF LC_nonpay = "" THEN ASSIGN T-SMAALP.Ret_reason = "".
  ELSE DO:
     IF INDEX(T-SMAALP.Ret_reason,"Non-Payment") > 0 THEN
          ASSIGN T-SMAALP.Ret_reason = DQ-SETENTRY("Non-Payment",T-SMAALP.Ret_reason,LC_nonpay,"=|").
     ELSE ASSIGN T-SMAALP.Ret_reason = T-SMAALP.Ret_reason + "|Non-Payment=" + LC_nonpay + "|".
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_SAR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_SAR MAIN-WIN
ON VALUE-CHANGED OF CB_SAR IN FRAME MAIN-FRAME
DO:
  IF {&SELF-NAME} <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
  ASSIGN {&self-name}.
  {incl\GETCOMBO.I LC_SARTYPE CB_SAR}.
  ASSIGN T-SMAALP.SAR_TYPE = (IF LC_SARTYPE = ? OR LC_SARTYPE = "" THEN "M" ELSE LC_SARTYPE).                                                                              
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SMAALP.Income
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMAALP.Income MAIN-WIN
ON LEAVE OF T-SMAALP.Income IN FRAME MAIN-FRAME /* Income */
DO:
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}.
   /*
   IF T-SMAALP.Income = 0 THEN DO:
       MESSAGE "Invalid Income Amount".
       RETURN NO-APPLY.
   END.
   */
   ENABLE {&LIST-4} WITH FRAME MAIN-FRAME.
   /*S G.Farah */ 
   IF T-STRALP.MinVarRate = 0 AND T-STRALP.MaxVarRate = 0 THEN ASSIGN T-smaalp.VarRate:SENSITIVE = NO
                                                                       tg-bst_VAR:SCREEN-VALUE = STRING(NO)
                                                                       tg-bst_VAR.
   IF T-STRALP.MinBooster = 0 AND T-STRALP.MaxBooster = 0 THEN DISABLE {&list-3} T-SMAALP.Bst_amt WITH FRAME MAIN-FRAME.
   /*E G.farah */
    
   RUN NONPAY-VIS.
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


&Scoped-define SELF-NAME T-SMAALP.PrmPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMAALP.PrmPct MAIN-WIN
ON LEAVE OF T-SMAALP.PrmPct IN FRAME MAIN-FRAME /* Premium % */
DO:
   ASSIGN LC_SELF = SELF:TABLE + "." + SELF:NAME.
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}.
   RUN INSUR\PROD\ALP\KYN-VAL.P(LC_SELF,OUTPUT PC_MSG).
   IF PC_MSG <> "" THEN DO:
      MESSAGE PC_MSG.
      RETURN NO-APPLY.
   END.
   RUN Frq_values.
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
ASSIGN T-SMAALP.Bst_frqYearly = (RS-2FRQ = "Y")
       T-SMAALP.Bst_var       = (IF tg-bst_VAR THEN T-SMAALP.VARRATE ELSE 0).
      /* T-SMAALP.SAR_Type      = "M".*/ /* THIS MEANS THE SUM AT RISK IS THE CAPITAL - SOP */
       T-SMAALP.SAR_TYPE      = (IF LC_SARTYPE = ? OR LC_SARTYPE = "" THEN "M" ELSE LC_SARTYPE).
IF T-SMAALP.Bst_Amt > 0 AND T-SMAALP.BSTFND = "" THEN
   ASSIGN T-SMAALP.BSTFND = T-SMAALP.PRMFND.
IF T-SMAALP.Bst_Amt = 0 THEN ASSIGN T-SMAALP.BSTFND = "".
APPLY "VALUE-CHANGED" TO CB_non IN FRAME MAIN-FRAME.
APPLY "VALUE-CHANGED" TO CB_SAR IN FRAME MAIN-FRAME.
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
  DISPLAY tg-bst_VAR RS-2FRQ LC_CurDesc LC_CurDesc-2 CB_non LC_NONDES CB_SAR 
          LC_SARDES 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-POLCOM THEN 
    DISPLAY T-POLCOM.Net_Frq T-POLCOM.Pay_Frq T-POLCOM.Anl_Premium 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-SMAALP THEN 
    DISPLAY T-SMAALP.Income T-SMAALP.PrmPct T-SMAALP.VarRate T-SMAALP.Bst_amt 
          T-SMAALP.Bst_Startyr T-SMAALP.Bst_Eachyr T-SMAALP.Bst_nbr 
          T-SMAALP.Retir_opt T-SMAALP.Annuity_year 
      WITH FRAME MAIN-FRAME.
  ENABLE T-SMAALP.Income T-SMAALP.PrmPct T-SMAALP.VarRate T-POLCOM.Pay_Frq 
         T-SMAALP.Bst_amt tg-bst_VAR T-SMAALP.Bst_Startyr T-SMAALP.Bst_Eachyr 
         T-SMAALP.Bst_nbr RS-2FRQ T-SMAALP.Retir_opt T-SMAALP.Annuity_year 
         CB_non CB_SAR RECT-81 RECT-83 RECT-84 RECT-85 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill-Nonpay MAIN-WIN 
PROCEDURE Fill-Nonpay :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    DEF VAR LC_DESC     AS CHAR     NO-UNDO.
    DEF VAR LC_CODE     AS CHAR     NO-UNDO.
    DEF VAR LI_I        AS INT      NO-UNDO.
    DEF VAR LC_FOUND    AS CHAR     NO-UNDO.

    ASSIGN LC_DESC  = "Automatic Premium Loan(full cover),Extended Death Term Cover,Pure Extented Investment"
           LC_code  = "A,B,C".
   ASSIGN LC_NONPAY = dq-lookup("Non-Payment",T-SMAALP.Ret_reason,"","=|").
   IF LC_nonpay = "" THEN ASSIGN LC_nonpay = ENTRY(1,LC_CODE).

   /*ELSE DO:
      DO LI_I = 1 TO NUM-ENTRIES(LC_DESC):
         ASSIGN LC_FOUND = ENTRY(LI_I, LC_DESC).
         IF LC_FOUND = LC_NONPAY THEN DO:
              ASSIGN LC_NONPAY = ENTRY(LI_I, LC_code).
              LEAVE.
         END.
      END.
   END.*/
   ASSIGN CB_NON:PRIVATE-DATA = LC_DESC + "|" + LC_CODE.
          {INCL\INICOMBO.I CB_NON}.
          {INCL\SETCOMBO.I LC_NONPAY CB_NON}.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill-SARtype MAIN-WIN 
PROCEDURE Fill-SARtype :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    DEF VAR LC_DESC     AS CHAR     NO-UNDO.
    DEF VAR LC_CODE     AS CHAR     NO-UNDO.
    DEF VAR LI_I        AS INT      NO-UNDO.
    DEF VAR LC_FOUND    AS CHAR     NO-UNDO.

    ASSIGN LC_DESC  = "Max. of Cash Value and Sum Insured,Sum of Cash Value and Sum Insured"
           LC_code  = "M,S".
   ASSIGN LC_SarType = (IF T-SMAALP.SAR_TYPE = "" THEN "M" ELSE T-SMAALP.SAR_TYPE).
   ASSIGN CB_SAR:PRIVATE-DATA = LC_DESC + "|" + LC_CODE.
          {INCL\INICOMBO.I CB_SAR}.
          {INCL\SETCOMBO.I LC_SARTYPE CB_SAR}.
END.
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
   ASSIGN T-POLCOM.Anl_Premium  = ROUND(((T-SMAALP.Income * T-SMAALP.PrmPct) / 100) + 0.40,0).
   RUN INSUR\PROD\ALP\Get_frqprm.P(BUFFER t-stralp,T-POLCOM.Anl_Premium,T-POLCOM.Pay_Frq,
                                   "POL_SERNO=" + STRING(T-POLCOM.POL_SERNO) + "|",
                                   OUTPUT T-POLCOM.Net_Frq).
  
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
    ASSIGN tg-bst_VAR  = (T-SMAALP.BST_AMT > 0 AND T-SMAALP.VARRATE > 0 AND T-SMAALP.Bst_var > 0)
           RS-2FRQ     = (IF T-SMAALP.Bst_frqYearly THEN "Y" ELSE "S").
          /* LL_work     = T-POLCOM.Pay_Frq:DISABLE("Single Premium").*/
    RUN InitializeFrq.
    IF t-stralp.DeducOption = "A" THEN RUN Fill-Nonpay.
    IF T-stralp.SumAtRiskFormula = "A" THEN RUN Fill-SARtype.
    RUN lib\GetCYDes.p (T-POLCOM.Cur_Code, no, OUTPUT LC_Work).
    ASSIGN li_dec      = INT(ENTRY(3,LC_Work))
           LC_CurDesc  = ENTRY(2,LC_Work)
           LC_CurDesc-2 = LC_CurDesc.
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
        IF t-stralp.DeducOption = "A" THEN ASSIGN CB_NON:VISIBLE    = YES
                                                  CB_non:SENSITIVE  = YES
                                                  LC_NONDES:VISIBLE = YES
                                                  RECT-84:VISIBLE   = YES.
                                      ELSE ASSIGN CB_NON:VISIBLE    = NO
                                                  CB_non:SENSITIVE  = NO
                                                  LC_NONDES:VISIBLE = NO
                                                  RECT-84:VISIBLE   = NO.   
        IF t-stralp.SumAtRiskFormula = "A" THEN ASSIGN CB_SAR:VISIBLE    = YES
                                                       CB_SAR:SENSITIVE  = YES
                                                       LC_SARDES:VISIBLE = YES
                                                       RECT-85:VISIBLE   = YES.
                                           ELSE ASSIGN CB_SAR:VISIBLE    = NO
                                                       CB_SAR:SENSITIVE  = NO
                                                       LC_SARDES:VISIBLE = NO
                                                       RECT-85:VISIBLE   = NO.    
            
    END.
    ASSIGN tg-bst_VAR:SENSITIVE = (T-SMAALP.PrmPct <> 0).
    APPLY "VALUE-CHANGED" TO T-SMAALP.Retir_opt.
    IF T-SMAALP.Income = 0 THEN DO:
        DISABLE ALL WITH FRAME MAIN-FRAME.
        ASSIGN T-SMAALP.Income:SENSITIVE = TRUE
               T-SMAALP.PrmPct:SENSITIVE = YES.
    END.
    /*S G.Farah */
    IF T-SMAALP.Bst_amt    = 0 THEN DISABLE {&list-3} WITH FRAME MAIN-FRAME.
    IF T-STRALP.MinBooster = 0 AND T-STRALP.MaxBooster = 0 THEN DISABLE {&list-3} T-SMAALP.Bst_amt WITH FRAME MAIN-FRAME.
    ELSE ENABLE T-SMAALP.Bst_amt.
    IF T-STRALP.MinVarRate = 0 AND T-STRALP.MaxVarRate = 0 THEN ASSIGN T-smaalp.VarRate:SENSITIVE = NO
                                                                       tg-bst_VAR:SCREEN-VALUE = STRING(NO)
                                                                       tg-bst_VAR.
    ELSE ASSIGN T-smaalp.VarRate:SENSITIVE = YES.
    /*E G.Farah */
    
    IF P_ACTION = "VIEW" THEN DISABLE ALL WITH FRAME MAIN-FRAME.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE NONPAY-VIS MAIN-WIN 
PROCEDURE NONPAY-VIS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
IF AVAILABLE t-stralp THEN DO:
 IF t-stralp.DeducOption = "A" THEN ASSIGN CB_non:SENSITIVE  = YES.
                               ELSE ASSIGN CB_non:SENSITIVE  = NO. 

 IF t-stralp.SumAtRiskFormula = "A" THEN ASSIGN CB_SAR:SENSITIVE  = YES.
                                    ELSE ASSIGN CB_SAR:SENSITIVE  = NO. 
END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

