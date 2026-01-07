&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
      File: insur\reports\TechShet.w
   Purpose: Print Proposal/Policy Technical Sheet
  In-Param: PI_PolSerno
------------------------------------------------------------------------*/
/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\GetProg.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) NE 0 &THEN
DEF VAR PI_PolSerNo AS INT  NO-UNDO.
DEF VAR PC_FileName AS CHAR NO-UNDO.
FIND POLCOM WHERE POLCOM.Pol_SerNo =  /* 63823  63133 */ 64050 NO-LOCK.
ASSIGN PI_PolSerNo = POLCOM.Pol_SerNo
       PC_FileName = GC_Dir + "IMS\TchSheet.prn".
&ELSE
DEF INPUT PARAMETER PC_FileName AS CHAR NO-UNDO.
DEF INPUT PARAMETER PI_PolSerNo AS INT  NO-UNDO.
&ENDIF

&SCOPED-DEFINE PAGE_WIDTH   240
&SCOPED-DEFINE PAGE_LENGTH  65
&SCOPED-DEFINE HEADER_SIZE  12

/* Local Variable Definitions ---                                       */

DEF VAR LC_PrintOptions    AS CHAR  EXTENT 9 NO-UNDO
        INIT "Internal Filing,Facultative R/I Copy,User-Defined 1,UDF-2,UDF-3,UDF-4,UDF-5,UDF-6,UDF-7".
DEF VAR LC_PrintFlags      AS CHAR  EXTENT 9 NO-UNDO.

DEF VAR LC_Flags           AS CHAR  NO-UNDO
        INIT "1111123F,1001112F,1111111F,1111122F,1111133F,1000013F,1000013F,1000013F,1000013U".

DEF VAR LL_Cancel    AS LOG   NO-UNDO.
DEF VAR LC_Work      AS CHAR  NO-UNDO.
DEF VAR LL_Work      AS LOG   NO-UNDO.
DEF VAR LI_Work      AS INT   NO-UNDO.

DEF STREAM R-STREAM.

/* reports\TchSheet.i Variables */
DEF VAR PI_POLNO        AS INT  NO-UNDO.
DEF VAR LC_PRODCOD      AS CHAR NO-UNDO.
DEF VAR LC_RECTYPE      AS CHAR NO-UNDO.
DEF VAR LC_Fill         AS CHAR NO-UNDO.
DEF VAR LC_OptLabel     AS CHAR NO-UNDO.
DEF VAR LC_OptLine      AS CHAR NO-UNDO.
DEF VAR  A              AS INT  NO-UNDO.
DEF VAR  L              AS INT  NO-UNDO.
DEF VAR  M              AS INT  NO-UNDO.
DEF VAR  N              AS INT  NO-UNDO.
DEF VAR  P              AS INT  NO-UNDO.
DEF VAR  R              AS INT  NO-UNDO.
DEF VAR  Q              AS INT  NO-UNDO.
DEF VAR  Y              AS INT  NO-UNDO.
DEF VAR  X              AS INT  NO-UNDO.
DEF VAR  I              AS INT  NO-UNDO.
DEF VAR  LC_FRM         AS CHAR NO-UNDO.
DEF VAR  P_POSITION     AS INT  NO-UNDO.
DEF VAR  LC_PRMRATE     AS CHAR NO-UNDO.
DEF VAR  LC_PRMAMT      AS CHAR NO-UNDO.
DEF VAR  LC_DISCPER     AS CHAR NO-UNDO.
DEF VAR  LC_MINDISC     AS CHAR NO-UNDO.
DEF VAR  P_String       AS CHAR NO-UNDO.
DEF VAR  LC_STRCUT      AS CHAR NO-UNDO.
DEF VAR  LC_DISCTYP     AS CHAR NO-UNDO.
DEF VAR LI_PINHOLD      AS  INT     NO-UNDO.
DEF VAR LC_LABEL        AS  CHAR    NO-UNDO.
DEF VAR LC_CLASSCODE    AS  CHAR    NO-UNDO.
DEF VAR LC_PSCLCOD      AS  CHAR    NO-UNDO.
DEF VAR LC_GENDER       AS  CHAR    NO-UNDO.
DEF VAR LC_SIGNED       AS  CHAR    NO-UNDO.
DEF VAR LC_TITLE        AS  CHAR    NO-UNDO FORMAT "X(18)".
DEF VAR LC_L1           AS  CHAR    NO-UNDO FORMAT "X(18)".
DEF VAR LC_L2           AS  CHAR    NO-UNDO FORMAT "X(18)".
DEF VAR LC_MARITAL      AS  CHAR    NO-UNDO.
DEF VAR LC_REF          AS  CHAR    NO-UNDO.
DEF VAR LC_SHARE        AS  CHAR    NO-UNDO.
DEF VAR LC_REFLBL       AS  CHAR    NO-UNDO.
DEF VAR LC_ADRLBL       AS  CHAR    NO-UNDO.
DEF VAR LC_SHRLBL       AS  CHAR    NO-UNDO.
DEF VAR LC_HOLDDESC     AS  CHAR    NO-UNDO.
DEF VAR LC_STATUS       AS  CHAR    NO-UNDO.
DEF VAR LI_PININS       AS  INT     NO-UNDO.
DEF VAR LC_INSDESC      AS  CHAR    NO-UNDO.
DEF VAR LC_FOUND        AS  CHAR    NO-UNDO.
DEF VAR LC_PRODDESC     AS  CHAR    NO-UNDO.
DEF VAR LI_STR          AS  INT     NO-UNDO.
DEF VAR LD_INCDATE      AS  DATE    NO-UNDO.
DEF VAR LD_EXPDATE      AS  DATE    NO-UNDO.
DEF VAR LD_1STDATE      AS  DATE    NO-UNDO.
DEF VAR LD_NEXTR        AS  DATE    NO-UNDO.
DEF VAR LC_CUR          AS  CHAR    NO-UNDO.
DEF VAR LC_SOURCE       AS  CHAR    NO-UNDO.      
DEF VAR LC_AGTCODE      AS  CHAR    NO-UNDO.
DEF VAR LC_AGTDESC      AS  CHAR    NO-UNDO.
DEF VAR LC_AGTBRD       AS  CHAR    NO-UNDO.
DEF VAR LC_AGTTYPE      AS  CHAR    NO-UNDO.
DEF VAR LC_AGTREG       AS  CHAR    NO-UNDO.
DEF VAR LI_COM1         AS  INT     NO-UNDO.
DEF VAR LI_COM2         AS  INT     NO-UNDO.
DEF VAR LI_COM3         AS  INT     NO-UNDO.
DEF VAR LI_PERIOD2      AS  INT     NO-UNDO.
DEF VAR LI_PERIOD3      AS  INT     NO-UNDO.
DEF VAR LC_AGTCOD       AS  CHAR    NO-UNDO.
DEF VAR LC_SPC          AS  CHAR    NO-UNDO.
DEF VAR LD_TOTALP       AS  DEC     NO-UNDO.
DEF VAR LD_NETP         AS  DEC     NO-UNDO.
DEF VAR LD_CHGES        AS  DEC     NO-UNDO.
DEF VAR LD_COST         AS  DEC     NO-UNDO.
DEF VAR LD_FIXSTPS      AS  DEC     NO-UNDO.
DEF VAR LD_STPS         AS  DEC     NO-UNDO.
DEF VAR LD_TXES         AS  DEC     NO-UNDO.
DEF VAR LD_TOTAL        AS  DEC     NO-UNDO.    
DEF VAR LD_SBNET        AS  DEC     NO-UNDO FORMAT ">,>>>,>>>,>>9.99<".
DEF VAR LD_SBCHG        AS  DEC     NO-UNDO FORMAT ">,>>>,>>>,>>9.99<".
DEF VAR LD_SBCOST       AS  DEC     NO-UNDO FORMAT ">,>>>,>>>,>>9.99<".
DEF VAR LD_SBFIX        AS  DEC     NO-UNDO FORMAT ">,>>>,>>>,>>9.99<".
DEF VAR LD_SBSTP        AS  DEC     NO-UNDO FORMAT ">,>>>,>>>,>>9.99<".
DEF VAR LD_SBTAX        AS  DEC     NO-UNDO FORMAT ">,>>>,>>>,>>9.99<".
DEF VAR LD_SBTOT        AS  DEC     NO-UNDO FORMAT ">,>>>,>>>,>>9.99<".
DEF VAR LC_SBNET        AS  CHAR    NO-UNDO.
DEF VAR LC_SBCHG        AS  CHAR    NO-UNDO.
DEF VAR LC_SBCOST       AS  CHAR    NO-UNDO.
DEF VAR LC_SBFIX        AS  CHAR    NO-UNDO.
DEF VAR LC_SBSTP        AS  CHAR    NO-UNDO.
DEF VAR LC_SBTAX        AS  CHAR    NO-UNDO.
DEF VAR LC_SBTOT        AS  CHAR    NO-UNDO.
DEF VAR LD_ISSUEDATE    AS  DATE    NO-UNDO.
DEF VAR LC_CUR1         AS  CHAR    NO-UNDO.    
DEF VAR LC_NBCOPIES     AS  INT     NO-UNDO.
DEF VAR LC_COVCOD       AS  CHAR    NO-UNDO.
DEF VAR LC_COVDESC      AS  CHAR    NO-UNDO.
DEF VAR LD_SUMINS       AS  DEC     NO-UNDO.
DEF VAR LD_RATE         AS  DEC     NO-UNDO.
DEF VAR LD_COVP         AS  DEC     NO-UNDO.
DEF VAR LC_FREQUENCY    AS  CHAR    NO-UNDO.
DEF VAR LC_STRING       AS CHAR     NO-UNDO.
DEF VAR LC_OLDSYS       AS CHAR     NO-UNDO.
DEF VAR LI_SERNO        AS INT      NO-UNDO.
DEF VAR LC_SRC          AS CHAR     NO-UNDO.
DEF VAR LD_PERIOD       AS DATE     NO-UNDO.
DEF VAR LD_ENDORS       AS DEC      NO-UNDO.
DEF VAR LC_INTCODE      AS CHAR     NO-UNDO.
DEF VAR LC_INTDESC      AS CHAR     NO-UNDO.
DEF VAR LD_INTCOM1      AS INT      NO-UNDO.    
DEF VAR LD_INTCOM2      AS INT      NO-UNDO.
DEF VAR LC_INTCDE       AS CHAR     NO-UNDO.
DEF VAR LC_COLDESC      AS CHAR     NO-UNDO.
DEF VAR LD_DISCAMT      AS CHAR     NO-UNDO.
DEF VAR LC_LINE1        AS CHAR     NO-UNDO.
DEF VAR LC_LINE2        AS CHAR     NO-UNDO.
DEF VAR LC_LINE3        AS CHAR     NO-UNDO.
DEF VAR P-PIN           AS INT      NO-UNDO.
DEF VAR LC_BORDERAU_AGT AS CHAR     NO-UNDO.
DEF VAR LC_PaidBy       AS CHAR     NO-UNDO.
DEF VAR LC_PaidMode     AS CHAR     NO-UNDO.
DEF VAR LC_PrintFormat  AS CHAR     NO-UNDO.
DEF VAR LI_PageNo       AS INT      NO-UNDO.
DEF VAR LI_NPrinted     AS INT      NO-UNDO.
DEF VAR LC_COMAMT       AS CHAR     NO-UNDO.
DEF VAR LC_RISARBasis   AS CHAR     NO-UNDO.

DEF VAR LL_FleetPolicy  AS LOG  NO-UNDO.
DEF VAR LL_MainFleetOK  AS LOG  NO-UNDO. 
DEF VAR iStrNo      AS INT  NO-UNDO.
DEF VAR lMainFleet  AS LOG  NO-UNDO.
DEF VAR lFleetMbr   AS LOG  NO-UNDO.
DEF VAR cFleetMain  AS CHAR NO-UNDO.
DEF VAR cFleetStr   AS CHAR NO-UNDO.
DEF VAR iFleetStrNo AS INT  NO-UNDO.
DEF VAR cProdStr    AS CHAR NO-UNDO.
DEF VAR cFleetLabel AS CHAR NO-UNDO.

{insur\reports\PolSerNo.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-68 LL_UserDef LL_GenInfo LC_Options ~
LI_PageSize LL_Agent LL_Premium LL_Covers LL_Components LC_SMA LC_RI ~
LL_ExternalCopy Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LL_UserDef LL_GenInfo LC_Options ~
LI_PageSize LL_Agent LL_Premium LL_Covers LL_Components LC_SMA LC_RI ~
LL_ExternalCopy 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LL_GenInfo LI_PageSize LL_Agent LL_Premium LL_Covers ~
LL_Components LC_SMA LC_RI 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 24.2 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_Print 
     LABEL "Print Technical Sheet" 
     SIZE 24.2 BY 1.14 TOOLTIP "Start Printing"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
     VIEW-AS FILL-IN 
     SIZE 64.6 BY 1.05
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
     VIEW-AS FILL-IN 
     SIZE 64.6 BY 1.05
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Options AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Internal Filing", "1",
"Facultative R/I Copy", "2",
"User-Defined 1", "3",
"User-Defined 2", "4",
"User-Defined 3", "5",
"User-Defined 4", "6",
"User-Defined 5", "7",
"User-Defined 6", "8",
"Manual Settings", "9"
     SIZE 44.6 BY 7.81 TOOLTIP "For what usage are you Printing?"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RI AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Do&n't Print", "1",
"&w/o Facultative", "2",
"with &Facultative (if any)", "3"
     SIZE 27.6 BY 2.33 TOOLTIP "Print R/I Distribution?"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_SMA AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "D&on't Print", "1",
"as per &Design", "2",
"All Data Ite&ms", "3"
     SIZE 19.4 BY 2.38 TOOLTIP "Print Subject Matter Assured?"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_PageSize AS INTEGER INITIAL 86 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Lazer Page", 86,
"Lineflow Page", 86
     SIZE 18.2 BY 1.76 TOOLTIP "Select Paper Size"
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-67
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 106 BY 9.48.

DEFINE RECTANGLE RECT-68
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 48 BY 9.48.

DEFINE RECTANGLE RECT-69
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27.6 BY 3.1.

DEFINE RECTANGLE RECT-70
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31.2 BY 3.1.

DEFINE RECTANGLE RECT-72
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20.4 BY 2.62.

DEFINE VARIABLE LL_Agent AS LOGICAL INITIAL yes 
     LABEL "&Agent's Information" 
     VIEW-AS TOGGLE-BOX
     SIZE 22.8 BY .81 TOOLTIP "Print Agent/Introducer/Collector Information?"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Components AS LOGICAL INITIAL yes 
     LABEL "&Policy Components" 
     VIEW-AS TOGGLE-BOX
     SIZE 22.2 BY .81 TOOLTIP "Print Special Conditions, Clauses, Exclusions & Provisions?"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Covers AS LOGICAL INITIAL yes 
     LABEL "&Insurance Covers" 
     VIEW-AS TOGGLE-BOX
     SIZE 21.4 BY .81 TOOLTIP "Print Insurance Covers?"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Developer AS LOGICAL INITIAL no 
     LABEL "Developer View" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.6 BY .81
     FGCOLOR 7 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_ExternalCopy AS LOGICAL INITIAL no 
     LABEL "External" 
     VIEW-AS TOGGLE-BOX
     SIZE 12 BY .81 TOOLTIP "Externa; Copy"
     FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_GenInfo AS LOGICAL INITIAL yes 
     LABEL "&General Information" 
     VIEW-AS TOGGLE-BOX
     SIZE 22.8 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Premium AS LOGICAL INITIAL yes 
     LABEL "Premium &Ventilations" 
     VIEW-AS TOGGLE-BOX
     SIZE 24.6 BY .81 TOOLTIP "Print Premiums?"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_UserDef AS LOGICAL INITIAL no 
     LABEL "Modifiable Settings" 
     VIEW-AS TOGGLE-BOX
     SIZE 22 BY .81
     FGCOLOR 3 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LL_UserDef AT ROW 1.14 COL 84.8
     LL_GenInfo AT ROW 2.05 COL 4.4
     LC_Options AT ROW 2.05 COL 62.2 NO-LABEL
     LI_PageSize AT ROW 2.14 COL 41.2 NO-LABEL
     LL_Agent AT ROW 2.95 COL 4.4
     LL_Premium AT ROW 3.95 COL 4.4
     LL_Covers AT ROW 4.86 COL 4.4
     LL_Components AT ROW 5.81 COL 4.4
     LL_Developer AT ROW 5.81 COL 31.6
     LC_SMA AT ROW 8.38 COL 6.8 NO-LABEL
     LC_RI AT ROW 8.43 COL 31.6 NO-LABEL
     LL_ExternalCopy AT ROW 9.95 COL 94.8
     Btn_Print AT ROW 11.24 COL 84
     REP-MSG1 AT ROW 11.29 COL 16 COLON-ALIGNED
     Btn_Cancel AT ROW 12.52 COL 84
     REP-MSG2 AT ROW 12.57 COL 16 COLON-ALIGNED
     RECT-69 AT ROW 7.91 COL 2.2
     " Reinsurance Distribution" VIEW-AS TEXT
          SIZE 24.8 BY .67 AT ROW 7.67 COL 31
          FGCOLOR 1 FONT 4
     " Subject Matter Assured" VIEW-AS TEXT
          SIZE 23.6 BY .67 AT ROW 7.67 COL 3.6
          FGCOLOR 1 FONT 4
     RECT-70 AT ROW 7.91 COL 29.4
     RECT-68 AT ROW 1.52 COL 60.2
     " Print" VIEW-AS TEXT
          SIZE 5.8 BY .67 AT ROW 1.24 COL 3.6
          FGCOLOR 0 FONT 4
     RECT-72 AT ROW 1.52 COL 40.2
     RECT-67 AT ROW 1.52 COL 2.2
     " Purpose" VIEW-AS TEXT
          SIZE 9.2 BY .67 AT ROW 1.24 COL 62
          FONT 4
     " Paper" VIEW-AS TEXT
          SIZE 7 BY .67 AT ROW 1.24 COL 41.2
          FONT 4
     SPACE(60.39) SKIP(11.84)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Technical Sheet Printing Options...".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR RADIO-SET LC_RI IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET LC_SMA IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET LI_PageSize IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Agent IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Components IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Covers IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Developer IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Developer:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_GenInfo IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Premium IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-67 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-69 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-70 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-72 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Technical Sheet Printing Options... */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   ASSIGN LL_Cancel = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print MAIN-FRAME
ON CHOOSE OF Btn_Print IN FRAME MAIN-FRAME /* Print Technical Sheet */
DO:
   ASSIGN {&LIST-2} 
          LI_NPrinted = 0
          REP-MSG1 = ""
          REP-MSG2 = "".
   RUN PrintSheet.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Options
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Options MAIN-FRAME
ON VALUE-CHANGED OF LC_Options IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Options.
   DISPLAY LC_Options WITH FRAME MAIN-FRAME.
   ASSIGN LC_Work       = LC_PrintFlags[INTEGER(LC_Options)]
          LL_GenInfo    = (SUBSTR(LC_Work, 1, 1) = "1")
          LL_Agent      = (SUBSTR(LC_Work, 2, 1) = "1")
          LL_Premium    = (SUBSTR(LC_Work, 3, 1) = "1")
          LL_Covers     = (SUBSTR(LC_Work, 4, 1) = "1")
          LL_Components = (SUBSTR(LC_Work, 5, 1) = "1")
          LC_SMA        =  SUBSTR(LC_Work, 6, 1)
          LC_RI         =  SUBSTR(LC_Work, 7, 1)
          LL_UserDef    = (SUBSTR(LC_Work, 8, 1) = "U")
          LL_ExternalCopy = (SUBSTR(LC_Work, 9, 1) = "X")
          LI_Work       = INTEGER(LC_Options)
          LC_OptLabel   = CAPS(TRIM(LC_PrintOptions[LI_Work]))
          LC_OptLine    = FILL("-", LENGTH(LC_OptLabel)).
   DISPLAY {&LIST-2} LL_UserDef LL_ExternalCopy WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_RI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_RI MAIN-FRAME
ON VALUE-CHANGED OF LC_RI IN FRAME MAIN-FRAME
DO:
   IF NOT LL_UserDef THEN DO:
      {incl\NoChgRB.i}
   END.
   ELSE DO:
      ASSIGN {&SELF-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_SMA
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_SMA MAIN-FRAME
ON VALUE-CHANGED OF LC_SMA IN FRAME MAIN-FRAME
DO:
   IF NOT LL_UserDef THEN DO:
      {incl\NoChgRB.i}
   END.
   ELSE DO:
      ASSIGN {&SELF-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PageSize
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PageSize MAIN-FRAME
ON VALUE-CHANGED OF LI_PageSize IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_PageSize.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Agent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Agent MAIN-FRAME
ON VALUE-CHANGED OF LL_Agent IN FRAME MAIN-FRAME /* Agent's Information */
DO:
   IF NOT LL_UserDef THEN DO:
      {incl\NoChgTB.i}
   END.
   ELSE DO:
      ASSIGN {&SELF-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Components
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Components MAIN-FRAME
ON VALUE-CHANGED OF LL_Components IN FRAME MAIN-FRAME /* Policy Components */
DO:
   IF NOT LL_UserDef THEN DO:
      {incl\NoChgTB.i}
   END.
   ELSE DO:
      ASSIGN {&SELF-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Covers
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Covers MAIN-FRAME
ON VALUE-CHANGED OF LL_Covers IN FRAME MAIN-FRAME /* Insurance Covers */
DO:
   IF NOT LL_UserDef THEN DO:
      {incl\NoChgTB.i}
   END.
   ELSE DO:
      ASSIGN {&SELF-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Developer
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Developer MAIN-FRAME
ON VALUE-CHANGED OF LL_Developer IN FRAME MAIN-FRAME /* Developer View */
DO:
   ASSIGN LL_Developer.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ExternalCopy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ExternalCopy MAIN-FRAME
ON VALUE-CHANGED OF LL_ExternalCopy IN FRAME MAIN-FRAME /* External */
DO:
   {incl\NoCHgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_GenInfo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_GenInfo MAIN-FRAME
ON VALUE-CHANGED OF LL_GenInfo IN FRAME MAIN-FRAME /* General Information */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Premium
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Premium MAIN-FRAME
ON VALUE-CHANGED OF LL_Premium IN FRAME MAIN-FRAME /* Premium Ventilations */
DO:
   IF NOT LL_UserDef THEN DO:
      {incl\NoChgTB.i}
   END.
   ELSE DO:
      ASSIGN {&SELF-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_UserDef
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_UserDef MAIN-FRAME
ON VALUE-CHANGED OF LL_UserDef IN FRAME MAIN-FRAME /* Modifiable Settings */
DO:
   {incl\NoCHgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetFrame.
   RUN enable_UI.
   ASSIGN LL_Cancel = no.
   IF PI_PolSerNo = 0 THEN
      FRAME MAIN-FRAME:TITLE = "Technical Sheets Printing Options...".
   ELSE
      FRAME MAIN-FRAME:TITLE = "Technical Sheet Printing Options...".
   APPLY "VALUE-CHANGED" TO LC_Options.
   APPLY "ENTRY" TO LC_Options.
   WAIT-FOR "CHOOSE" OF Btn_Cancel. 
END.
RUN disable_UI.
IF LL_Cancel THEN
   RETURN "ERROR".
ELSE
   RETURN "".

{insur\reports\TchSheet.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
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
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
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
  DISPLAY LL_UserDef LL_GenInfo LC_Options LI_PageSize LL_Agent LL_Premium 
          LL_Covers LL_Components LC_SMA LC_RI LL_ExternalCopy 
      WITH FRAME MAIN-FRAME.
  ENABLE RECT-68 LL_UserDef LL_GenInfo LC_Options LI_PageSize LL_Agent 
         LL_Premium LL_Covers LL_Components LC_SMA LC_RI LL_ExternalCopy 
         Btn_Print Btn_Cancel 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintSheet MAIN-FRAME 
PROCEDURE PrintSheet :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_NbrPrinted    AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   LI_NbrPrinted = 0.
   FOR EACH T-POLSERNO NO-LOCK:
       LI_NbrPrinted = LI_NbrPrinted + 1.
   END.
   LI_NbrPrinted = 0.
   OUTPUT STREAM R-STREAM TO VALUE(PC_FileName) PAGED PAGE-SIZE VALUE(LI_PageSize).
   IF PI_PolSerNo = 0 THEN DO:
      /* Printing a Batch of Technical Sheets */
      FOR EACH T-POLSERNO WHERE T-POLSERNO.ToPrint = yes USE-INDEX By-OrderKey NO-LOCK,
          EACH POLCOM WHERE POLCOM.Pol_SerNo = T-POLSERNO.PolSerNo NO-LOCK:
          LI_NbrPrinted = LI_NbrPrinted + 1.
          RUN PrinTechSheet (POLCOM.Pol_SerNo, T-POLSERNO.RenewalNotes).
          IF RETURN-VALUE = "ERROR" THEN 
             MESSAGE RETURN-VALUE SKIP
                     "Policy:" POLCOM.Product POLCOM.Policy_No.
      END.
   END.
   ELSE DO:
      FIND POLCOM WHERE POLCOM.Pol_SerNo = PI_PolSerNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN RETURN "ERROR".
      /* Printing 1 Technical Sheet */
      LI_NbrPrinted = LI_NbrPrinted + 1.
      RUN PrinTechSheet (PI_PolSerNo, "").
   END.
   OUTPUT STREAM R-STREAM CLOSE.  /* == CLOSING  OUTPUT STREAM == */ 
   ASSIGN  REP-MSG1 = ""
           REP-MSG2 = TRIM(STRING(LI_NbrPrinted)) + " Records were Printed.".
   DISPLAY REP-MSG1 REP-MSG2
           WITH FRAME MAIN-FRAME. 
   IF PI_PolSerNo = 0 THEN DO:
      LL_Work = yes.
      MESSAGE "Print File Without Viewing it?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Print/View File..."
       UPDATE LL_Work.
       IF LL_Work THEN
          RUN SenToPrinter.
       ELSE
          RUN util\ViewFilD.w (PC_FileName).
   END.
   ELSE DO:
      RUN util\ViewFilD.w (PC_FileName).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SenToPrinter MAIN-FRAME 
PROCEDURE SenToPrinter :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN util\_osprint.p( ACTIVE-WINDOW,  /* Window Handle */
                        PC_FileName,    /* File Name */
                        2,              /* Progress Font no. */
                        1,              /* Print Flags: 1=Portrait, 3=Landscape */
                        66,             /* Page Size in Lines */
                        0,              /* Allways 0 to Print the whole File */
                        OUTPUT LL_Work).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i   AS INT   NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   DO i = 1 TO NUM-ENTRIES(LC_Flags):
      ASSIGN LC_PrintFlags[i] = ENTRY(i, LC_Flags).
   END.
   
   FOR EACH CODES WHERE CODES.Tbl_Name = "_TECH-SHEET" NO-LOCK:
       ASSIGN i = INTEGER(CODES.Code)
              LC_PrintOptions[i] = CODES.Eng_Full
              LC_PrintFlags  [i] = CODES.Eng_Short.
       CASE i:
          WHEN 1 THEN DO:
               LC_Options:REPLACE(LC_PrintOptions[1], "", "Internal Filing").
               IF SUBSTR(CODES.Eng_Short,8,1) = "R" THEN
                  LC_Options:DISABLE(LC_PrintOptions[1]).
           END.
          WHEN 2 THEN DO:
               LC_Options:REPLACE(LC_PrintOptions[2], "", "Facultative R/I Copy").
               IF SUBSTR(CODES.Eng_Short,8,1) = "R" THEN
                  LC_Options:DISABLE(LC_PrintOptions[2]).
           END.
          WHEN 3 THEN DO:
               LC_Options:REPLACE(LC_PrintOptions[3], "", "User-Defined 1").
               IF SUBSTR(CODES.Eng_Short,8,1) = "R" THEN
                  LC_Options:DISABLE(LC_PrintOptions[3]).
           END.
          WHEN 4 THEN DO:
               LC_Options:REPLACE(LC_PrintOptions[4], "", "User-Defined 2").
               IF SUBSTR(CODES.Eng_Short,8,1) = "R" THEN
                  LC_Options:DISABLE(LC_PrintOptions[4]).
           END.
          WHEN 5 THEN DO:
               LC_Options:REPLACE(LC_PrintOptions[5], "", "User-Defined 3").
               IF SUBSTR(CODES.Eng_Short,8,1) = "R" THEN
                  LC_Options:DISABLE(LC_PrintOptions[5]).
           END.
          WHEN 6 THEN DO:
               LC_Options:REPLACE(LC_PrintOptions[6], "", "User-Defined 4").
               IF SUBSTR(CODES.Eng_Short,8,1) = "R" THEN
                  LC_Options:DISABLE(LC_PrintOptions[6]).
           END.
          WHEN 7 THEN DO:
               LC_Options:REPLACE(LC_PrintOptions[7], "", "User-Defined 5").
               IF SUBSTR(CODES.Eng_Short,8,1) = "R" THEN
                  LC_Options:DISABLE(LC_PrintOptions[7]).
           END.
          WHEN 8 THEN DO:
               LC_Options:REPLACE(LC_PrintOptions[8], "", "User-Defined 6").
               IF SUBSTR(CODES.Eng_Short,8,1) = "R" THEN
                  LC_Options:DISABLE(LC_PrintOptions[8]).
           END.
          WHEN 9 THEN DO:
               LC_Options:REPLACE(LC_PrintOptions[9], "", "Manual Settings").
               IF SUBSTR(CODES.Eng_Short,8,1) = "R" THEN
                  LC_Options:DISABLE(LC_PrintOptions[9]).
           END.
       END CASE.
   END.
   LC_FILL = FILL("=", 107).
   IF GL_Develop THEN DO:
      DISPLAY LL_Developer WITH FRAME MAIN-FRAME.
      ENABLE  LL_Developer WITH FRAME MAIN-FRAME.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


