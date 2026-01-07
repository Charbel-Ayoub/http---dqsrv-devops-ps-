&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE SHARED TEMP-TABLE T-ALPINS1 NO-UNDO LIKE ALPINS
       FIELD ADD_SUBR      AS DEC
       FIELD ADD_SUBRYR    AS INT
       FIELD DTH_SUBR      AS DEC
       FIELD PTD_SUBR      AS DEC
       FIELD ACC_SUBR      AS DEC
       FIELD WAR_SUBR      AS DEC
       .
DEFINE SHARED TEMP-TABLE T-ALPINS2 NO-UNDO LIKE ALPINS
       FIELD ADD_SUBR      AS DEC
       FIELD ADD_SUBRYR    AS INT
       FIELD DTH_SUBR      AS DEC
       FIELD PTD_SUBR      AS DEC
       FIELD ACC_SUBR      AS DEC
       FIELD WAR_SUBR      AS DEC
       .
DEFINE SHARED TEMP-TABLE T-ALPINS3 NO-UNDO LIKE ALPINS
       FIELD ADD_SUBR      AS DEC
       FIELD ADD_SUBRYR    AS INT
       FIELD DTH_SUBR      AS DEC
       FIELD PTD_SUBR      AS DEC
       FIELD ACC_SUBR      AS DEC
       FIELD WAR_SUBR      AS DEC
       FIELD TRMP_CVRDTHPTD AS CHAR
       FIELD TRMP_SIAmt        AS DEC
       FIELD TRMP_SARAmt       AS DEC
       .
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
  Description: Tremplin Rider Tab
         File: Insur\Prod\ALP\Kyn-Tremplin.w
  Parameters: None
     Author: HAVATIAN SEBOUH
------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
DEFINE INPUT PARAMETER hParent  AS HANDLE.
DEFINE INPUT PARAMETER P_ACTION AS CHAR.

/* Local Variable Definitions ---                                       */
&SCOPED-DEFINE MODULE           TREMPLIN    /* Change to desired module name*/
&SCOPED-DEFINE MAIN-TABLE       T-ALPINS3   /* Change to desired main table */
/* &SCOPED-DEFINE MANDATORY-LIST */
/* &SCOPED-DEFINE RETURN-LIST */
&SCOPED-DEFINE CAPS-LIST        
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE B-CANCEL         YES
&SCOPED-DEFINE MAX-CHAR-SIZE    240
&SCOPED-DEFINE MAX-NBR-LINES    4
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

{incl\TM-InitX.i}
{incl\GetProg.i}            /* Forward Declaration */
{INSUR\PROD\ALP\KYNCVRS.I}

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN

&ELSE
    MESSAGE "IN UIB".
    {incl\UIBisRUN.i}
&ENDIF

{INSUR\PROD\ALPSTR.I "SHARED"} /*T-STRALP*/
/*{INSUR\PROD\ALP\KYN-SMAALP.i}  /*T-SMAALP*/*/
DEF SHARED TEMP-TABLE T-POLCOM   NO-UNDO LIKE POLCOM.


DEF SHARED VAR  LL_RECMODIFIED AS LOG      NO-UNDO.

DEF VAR LH_LASTENTRY            AS HANDLE NO-UNDO.
DEF VAR LD_Date                 AS DATE   NO-UNDO.
DEF VAR LI_Age                  AS INT    NO-UNDO.

DEF VAR LC_SELF                 AS CHAR   NO-UNDO.
DEF VAR LC_MSG                  AS CHAR   NO-UNDO.
DEF VAR LC_PTDtype              AS CHAR   NO-UNDO.
DEF VAR LD_TOTPRM               AS DEC    NO-UNDO.


DEF VAR PI_MinPolTerm           AS INT INIT  5  NO-UNDO. /* STARTEGY PARAMETER */
DEF VAR PL_Tremplin             AS LOG INIT YES NO-UNDO. /* STARTEGY PARAMETER */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS T-ALPINS3.PIN T-ALPINS3.Prof_code ~
T-ALPINS3.Gender 
&Scoped-define ENABLED-TABLES T-ALPINS3
&Scoped-define FIRST-ENABLED-TABLE T-ALPINS3
&Scoped-Define ENABLED-OBJECTS LI_Period CB_ptd Bn_Edit1 
&Scoped-Define DISPLAYED-FIELDS T-ALPINS3.PIN T-ALPINS3.InsDob ~
T-ALPINS3.InsAge T-ALPINS3.TrmAge T-ALPINS3.Prof_code T-ALPINS3.Gender 
&Scoped-define DISPLAYED-TABLES T-ALPINS3
&Scoped-define FIRST-DISPLAYED-TABLE T-ALPINS3
&Scoped-Define DISPLAYED-OBJECTS LC_InsName1 TT_2INS-2 LC_Prof1 LD_AnlPrm ~
LD_FRQPrm LI_Period LD_SIAmt tg-DTHPTD CB_ptd F_can TT_2INS-3 TT_2INS-4 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 T-ALPINS3.PIN T-ALPINS3.Prof_code 
&Scoped-define List-2 T-ALPINS3.Prof_code 
&Scoped-define List-3 T-ALPINS3.PIN LC_InsName1 T-ALPINS3.InsDob ~
T-ALPINS3.InsAge T-ALPINS3.TrmAge T-ALPINS3.Prof_code LC_Prof1 ~
T-ALPINS3.Gender 
&Scoped-define List-5 T-ALPINS3.PIN LC_InsName1 T-ALPINS3.InsDob ~
T-ALPINS3.InsAge T-ALPINS3.TrmAge T-ALPINS3.Prof_code LC_Prof1 ~
T-ALPINS3.Gender LI_Period tg-DTHPTD CB_ptd 
&Scoped-define List-6 F_can 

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
     SIZE 5.6 BY 1.24.

DEFINE BUTTON Bn_Save1 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Save"
     FONT 4.

DEFINE VARIABLE CB_ptd AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Not Applicable" 
     DROP-DOWN-LIST
     SIZE 59 BY 1 TOOLTIP "Select Investment Profile"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE F_can AS CHARACTER FORMAT "X(256)":U INITIAL "  Not   Applicable" 
      VIEW-AS TEXT 
     SIZE 22 BY 1.1
     BGCOLOR 14 FGCOLOR 12 FONT 29 NO-UNDO.

DEFINE VARIABLE LC_InsName1 AS CHARACTER FORMAT " X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 44 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Prof1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 44 BY 1 TOOLTIP "Insured's Profession Description"
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_AnlPrm AS DECIMAL FORMAT ">,>>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Rider Annual Premium" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_FRQPrm AS DECIMAL FORMAT ">,>>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Rider Frequency Premium" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_SIAmt AS DECIMAL FORMAT ">,>>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Rider Sum Insured" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Period AS INTEGER FORMAT ">9":U INITIAL 0 
     LABEL "Rider Period" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 6 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE TT_2INS-2 AS CHARACTER FORMAT "X(20)":U INITIAL "Tremplin Rider" 
      VIEW-AS TEXT 
     SIZE 15.8 BY .86 TOOLTIP "Date use to compute Age"
     FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE TT_2INS-3 AS CHARACTER FORMAT "X(20)":U INITIAL "Covers" 
      VIEW-AS TEXT 
     SIZE 8.2 BY .86 TOOLTIP "Date use to compute Age"
     FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE TT_2INS-4 AS CHARACTER FORMAT "X(20)":U INITIAL "Rider Premiums" 
      VIEW-AS TEXT 
     SIZE 13.6 BY .86 TOOLTIP "Date use to compute Age"
     FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE RECTANGLE RT-2INS-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 115.6 BY 4.81.

DEFINE RECTANGLE RT-2INS-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 115.6 BY 2.05.

DEFINE RECTANGLE RT-2INS-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 115.6 BY 4.05.

DEFINE VARIABLE tg-DTHPTD AS LOGICAL INITIAL yes 
     LABEL "Death Cover" 
     VIEW-AS TOGGLE-BOX
     SIZE 18.8 BY .81
     FGCOLOR 1  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     T-ALPINS3.PIN AT ROW 2.33 COL 30.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Insured"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          FGCOLOR 1 
     LC_InsName1 AT ROW 2.33 COL 49.2 NO-LABEL
     T-ALPINS3.InsDob AT ROW 3.71 COL 30.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 7 FGCOLOR 14 
     T-ALPINS3.InsAge AT ROW 3.71 COL 62.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 6 BY 1
          BGCOLOR 7 FGCOLOR 14 
     T-ALPINS3.TrmAge AT ROW 3.71 COL 85.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 6 BY 1
          BGCOLOR 7 FGCOLOR 14 
     T-ALPINS3.Prof_code AT ROW 5.14 COL 30.6 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT ">>>>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          FGCOLOR 1 
     TT_2INS-2 AT ROW 1.48 COL 7.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LC_Prof1 AT ROW 5.14 COL 49.2 NO-LABEL
     T-ALPINS3.Gender AT ROW 3.19 COL 97.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Male", "M":U,
"Female", "F":U
          SIZE 11 BY 2
          FGCOLOR 1 FONT 4
     LD_AnlPrm AT ROW 7.48 COL 97.6 COLON-ALIGNED
     LD_FRQPrm AT ROW 8.86 COL 97.6 COLON-ALIGNED
     LI_Period AT ROW 7.48 COL 30.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_SIAmt AT ROW 8.86 COL 30.6 COLON-ALIGNED
     tg-DTHPTD AT ROW 11.24 COL 10.4
     CB_ptd AT ROW 11.1 COL 49.2 COLON-ALIGNED NO-LABEL
     Bn_Edit1 AT ROW 3.62 COL 49 HELP
          "Edit"
     Bn_Save1 AT ROW 3.62 COL 49 HELP
          "Save"
     F_can AT ROW 1.1 COL 52 COLON-ALIGNED NO-LABEL
     TT_2INS-3 AT ROW 10.05 COL 7.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     TT_2INS-4 AT ROW 6.24 COL 7.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     RT-2INS-2 AT ROW 1.86 COL 7.2
     RT-2INS-3 AT ROW 10.52 COL 7.2
     RT-2INS-4 AT ROW 6.57 COL 7.2
     "Disability Cover:" VIEW-AS TEXT
          SIZE 17.4 BY .67 AT ROW 11.29 COL 32.8
          FGCOLOR 1 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1.2 ROW 10
         SIZE 128 BY 11.76
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Temp-Tables and Buffers:
      TABLE: T-ALPINS1 T "SHARED" NO-UNDO ims ALPINS
      ADDITIONAL-FIELDS:
          FIELD ADD_SUBR      AS DEC
          FIELD ADD_SUBRYR    AS INT
          FIELD DTH_SUBR      AS DEC
          FIELD PTD_SUBR      AS DEC
          FIELD ACC_SUBR      AS DEC
          FIELD WAR_SUBR      AS DEC
          
      END-FIELDS.
      TABLE: T-ALPINS2 T "SHARED" NO-UNDO ims ALPINS
      ADDITIONAL-FIELDS:
          FIELD ADD_SUBR      AS DEC
          FIELD ADD_SUBRYR    AS INT
          FIELD DTH_SUBR      AS DEC
          FIELD PTD_SUBR      AS DEC
          FIELD ACC_SUBR      AS DEC
          FIELD WAR_SUBR      AS DEC
          
      END-FIELDS.
      TABLE: T-ALPINS3 T "SHARED" NO-UNDO ims ALPINS
      ADDITIONAL-FIELDS:
          FIELD ADD_SUBR      AS DEC
          FIELD ADD_SUBRYR    AS INT
          FIELD DTH_SUBR      AS DEC
          FIELD PTD_SUBR      AS DEC
          FIELD ACC_SUBR      AS DEC
          FIELD WAR_SUBR      AS DEC
          FIELD TRMP_CVRDTHPTD AS CHAR
          FIELD TRMP_SIAmt        AS DEC
          FIELD TRMP_SARAmt       AS DEC
          
      END-FIELDS.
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
         TITLE              = "Second Insured"
         COLUMN             = 70
         ROW                = 10
         HEIGHT             = 20.76
         WIDTH              = 128.2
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
ASSIGN 
       Bn_Edit1:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "0".

/* SETTINGS FOR BUTTON Bn_Save1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Save1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR COMBO-BOX CB_ptd IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR FILL-IN F_can IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR RADIO-SET T-ALPINS3.Gender IN FRAME MAIN-FRAME
   3 5                                                                  */
/* SETTINGS FOR FILL-IN T-ALPINS3.InsAge IN FRAME MAIN-FRAME
   NO-ENABLE 3 5                                                        */
/* SETTINGS FOR FILL-IN T-ALPINS3.InsDob IN FRAME MAIN-FRAME
   NO-ENABLE 3 5                                                        */
/* SETTINGS FOR FILL-IN LC_InsName1 IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 3 5                                                */
/* SETTINGS FOR FILL-IN LC_Prof1 IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 3 5                                                */
/* SETTINGS FOR FILL-IN LD_AnlPrm IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_FRQPrm IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_SIAmt IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Period IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR FILL-IN T-ALPINS3.PIN IN FRAME MAIN-FRAME
   1 3 5 EXP-LABEL                                                      */
/* SETTINGS FOR FILL-IN T-ALPINS3.Prof_code IN FRAME MAIN-FRAME
   1 2 3 5 EXP-FORMAT                                                   */
/* SETTINGS FOR RECTANGLE RT-2INS-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RT-2INS-3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RT-2INS-4 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX tg-DTHPTD IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN T-ALPINS3.TrmAge IN FRAME MAIN-FRAME
   NO-ENABLE 3 5                                                        */
/* SETTINGS FOR FILL-IN TT_2INS-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TT_2INS-3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TT_2INS-4 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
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

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON END-ERROR OF MAIN-WIN /* Second Insured */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Second Insured */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RUN CloseWindow IN hParent.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Edit1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Edit1 MAIN-WIN
ON CHOOSE OF Bn_Edit1 IN FRAME MAIN-FRAME /* Edit */
DO:
    ASSIGN Bn_Save1:VISIBLE = TRUE
           Bn_Edit1:VISIBLE = FALSE
           T-ALPINS3.InsDOB:SENSITIVE = TRUE
           T-ALPINS3.InsDOB:BGCOLOR = 15
           T-ALPINS3.InsDOB:FGCOLOR = 1.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Save1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Save1 MAIN-WIN
ON CHOOSE OF Bn_Save1 IN FRAME MAIN-FRAME /* Save */
DO:
    ASSIGN Bn_Edit1:VISIBLE = TRUE
           Bn_Save1:VISIBLE = FALSE
           T-ALPINS3.InsDOB:SENSITIVE = FALSE
           T-ALPINS3.InsDOB:BGCOLOR = 7
           T-ALPINS3.InsDOB:FGCOLOR = 14.
    RUN GetAge (DATE(T-ALPINS3.InsDOB:SCREEN-VALUE), T-ALPINS3.InsAge, OUTPUT LL_Work).
    IF LL_Work THEN DO:
        ASSIGN T-ALPINS3.InsDOB.
        FIND ALPINS WHERE ALPINS.POL_SERNO = T-ALPINS3.POL_SERNO
                      AND ALPINS.PIN       = T-ALPINS3.PIN EXCLUSIVE-LOCK NO-ERROR.
        IF AVAIL ALPINS THEN ASSIGN ALPINS.InsDOB = T-ALPINS3.InsDOB.
        ELSE DO :
            MESSAGE "Insured record is locked!" VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
        END.
    END.
    ELSE ASSIGN T-ALPINS3.InsDOB:SCREEN-VALUE = STRING(T-ALPINS3.InsDOB,"99/99/9999").


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_ptd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_ptd MAIN-WIN
ON VALUE-CHANGED OF CB_ptd IN FRAME MAIN-FRAME
DO:
    IF {&SELF-NAME} <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}.
    {Incl\GETCOMBO.I LC_PTDtype CB_PTD}. 
   
    ASSIGN T-ALPINS3.TRMP_CVRDTHPTD = LC_PTDtype
           LC_SELF = "T-ALPINS3.TrmAge".   

    RUN INSUR\PROD\ALP\KYN-VAL.P(LC_SELF,OUTPUT LC_MSG).
    IF LC_MSG <> "" THEN DO:
      MESSAGE LC_MSG.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ALPINS3.Gender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPINS3.Gender MAIN-WIN
ON VALUE-CHANGED OF T-ALPINS3.Gender IN FRAME MAIN-FRAME
DO:
    {incl\NoChgRB.i}  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Period
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Period MAIN-WIN
ON LEAVE OF LI_Period IN FRAME MAIN-FRAME /* Rider Period */
DO:
    ASSIGN LC_SELF = "T-SMAALP.TRMP_PRD".
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}
           T-ALPINS3.TrmAge   = T-ALPINS3.InsAge + LI_Period
           T-SMAALP.Trmp_Prd = LI_Period.

    DISPLAY T-ALPINS3.TrmAge WITH FRAME MAIN-FRAME.
    
    RUN INSUR\PROD\ALP\KYN-VAL.P(LC_SELF,OUTPUT LC_MSG).
    IF LC_MSG <> "" THEN DO:
      MESSAGE LC_MSG.
      RETURN NO-APPLY.
    END.

    RUN INSUR\PROD\ALP\GET_TremplinSI.P(T-POLCOM.ANL_PREMIUM, T-SMAALP.Trmp_Prd,
                                        T-SMAALP.VarRate, T-STRALP.TrmpTchRate, OUTPUT LD_SIAmt,OUTPUT LD_TOTPRM).
    ASSIGN LD_SIAmt:SCREEN-VALUE = STRING(LD_SIAmt)
           T-ALPINS3.TRMP_SIAmt  = LD_SIAmt.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ALPINS3.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPINS3.PIN MAIN-WIN
ON HELP OF T-ALPINS3.PIN IN FRAME MAIN-FRAME /* Insured */
DO:
  &SCOPED-DEFINE DESC-FIELD         LC_InsName1
  &SCOPED-DEFINE DISPLAY-MSG        YES
  &SCOPED-DEFINE NO-ASSIGN          YES
  {Incl\PINhelp.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE NO-ASSIGN
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPINS3.PIN MAIN-WIN
ON LEAVE OF T-ALPINS3.PIN IN FRAME MAIN-FRAME /* Insured */
DO:
    DEF VAR LSAV        AS INT NO-UNDO.

    ASSIGN LSAV = {&SELF-NAME}.

    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}
           T-SMAALP.TRMP_PIN = T-ALPINS3.PIN.
    IF {&SELF-NAME} <> 0 THEN DO:
        FIND PERSONS WHERE PERSONS.PIN = {&SELF-NAME} NO-LOCK NO-ERROR.
        IF NOT AVAILABLE PERSONS THEN DO:
           APPLY "HELP" TO {&SELF-NAME}.
           RETURN NO-APPLY.
        END.

        ASSIGN LC_InsName1:SCREEN-VALUE      = {incl\FullName.i}
               T-ALPINS3.Prof_Code:SENSITIVE = YES
               LC_InsName1
               LI_Period:SENSITIVE           = YES
               CB_PTD:SENSITIVE              = YES.
        IF INDEX("MF",PERSONS.GENDER) = 0 THEN DO:
           MESSAGE "Invalid Person Gender type".
           RETURN NO-APPLY.
        END.

        ASSIGN LD_Date = ?
               LD_Date = DATE(PERSONS.DOB_Month, PERSONS.DOB_Day, PERSONS.DOB_Year) NO-ERROR.

        IF LD_DATE = ? THEN DO:
           MESSAGE "Invalid Date of birth ".
           RETURN NO-APPLY.
        END.
        ASSIGN T-ALPINS3.InsDOB              = LD_DATE
               T-ALPINS3.InsDOB:SCREEN-VALUE = STRING(LD_DATE,"99/99/9999")
               T-ALPINS3.Gender              = PERSONS.Gender
               T-ALPINS3.Gender:SCREEN-VALUE = PERSONS.Gender
               T-ALPINS3.Prof_Code   = (IF lsav <> {&SELF-NAME} THEN PERSONS.Prof_Code ELSE T-ALPINS3.Prof_Code).

        RUN Lib\CMP-Age.p (T-ALPINS3.InsDob, T-POLCOM.Inception,T-SMAALP.AgeCompMthod,OUTPUT LI_Age).
        ASSIGN LI_Age                        = MAX(LI_Age,1)
               T-ALPINS3.InsAge              = LI_AGE
               T-ALPINS3.InsAge:SCREEN-VALUE = STRING(LI_AGE).

        FIND PROFESSION WHERE PROFESSION.Prof_Code = T-ALPINS3.Prof_code
                      NO-LOCK NO-ERROR.
        IF AVAILABLE PROFESSION THEN DO:
           ASSIGN LC_Prof1              = PROFESSION.Prof_Desc
                  LC_Prof1:SCREEN-VALUE = PROFESSION.Prof_Desc.
        END.
        ELSE DO:
            MESSAGE "Attention Profession is not valid. ".
            ASSIGN LC_Prof1 = "".
        END.

        /* CHECK FOR 1ST AND 3RD INSURED */
        IF ({&SELF-NAME} = T-ALPINS1.PIN OR {&SELF-NAME} = T-ALPINS2.PIN) THEN DO:
            MESSAGE "Father can not be the same as the first insured or the second insured.".
            RETURN NO-APPLY.
        END.

        /* CHECK FOR MIN CHILD AGE */
        IF T-ALPINS1.InsAge < T-STRALP.TrmpMinFirstInsAge THEN DO:
            MESSAGE "Invalid 1st Insured Age!" SKIP
                    "Minimum Age of 1st Insured is:" T-STRALP.TrmpMinFirstInsAge.
        END.

        IF T-ALPINS1.InsAge > T-STRALP.TrmpMaxFirstInsAge THEN DO:
            MESSAGE "Invalid 1st Insured Age!" SKIP
                    "Maximum Age of 1st Insured is:" T-STRALP.TrmpMaxFirstInsAge.
        END.

        /* CHECK FOR MIN MAX FATHER AGE */ 
        IF LI_Age > T-STRALP.TrmpMaxEntryAge THEN DO:
            MESSAGE "Invalid Date of Birth!" SKIP
                    "Maximum Date of Birth is:" T-STRALP.TrmpMaxEntryAge.
            RETURN NO-APPLY.
        END.
        ELSE IF LI_Age < T-STRALP.TrmpMinEntryAge THEN DO:
            MESSAGE "Invalid Date of Birth!" SKIP
                    "Minimum Date of Birth is:" T-STRALP.TrmpMinEntryAge.
            RETURN NO-APPLY.
        END.

        RUN INSUR\PROD\ALP\GET_TremplinSI.P(T-POLCOM.ANL_PREMIUM, T-SMAALP.Trmp_Prd, 
                                            T-SMAALP.VarRate, T-STRALP.TrmpTchRate, OUTPUT LD_SIAmt,OUTPUT LD_TOTPRM).
        ASSIGN LD_SIAmt:SCREEN-VALUE = STRING(LD_SIAmt)
               T-ALPINS3.TRMP_SIAmt  = LD_SIAmt.

    END.
    ELSE DO:
        ASSIGN T-ALPINS3.Prof_Code:SENSITIVE = NO
               LI_Period:SENSITIVE           = NO
               CB_PTD:SENSITIVE              = NO.
        RUN ClearValues.
    END.
    DISPLAY {&LIST-2} WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ALPINS3.Prof_code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPINS3.Prof_code MAIN-WIN
ON HELP OF T-ALPINS3.Prof_code IN FRAME MAIN-FRAME /* Profession */
DO:
  &SCOPED-DEFINE DESC-FIELD         LC_Prof1
  &SCOPED-DEFINE DISPLAY-MSG        YES
  {Incl/FldHelp.i "help\Profess.w(True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPINS3.Prof_code MAIN-WIN
ON LEAVE OF T-ALPINS3.Prof_code IN FRAME MAIN-FRAME /* Profession */
DO:
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}.
    FIND PROFESSION WHERE PROFESSION.Prof_Code = {&SELF-NAME} NO-LOCK NO-ERROR.
    IF AVAILABLE PROFESSION THEN DO:
        ASSIGN LC_Prof1:SCREEN-VALUE = PROFESSION.Prof_Desc.
    END.
    ELSE DO:
        APPLY "HELP" TO {&SELF-NAME}.
        RETURN NO-APPLY.
    END.
    IF {&SELF-NAME} = 0 THEN DO:
       MESSAGE "Invalid Profession Code".
       APPLY "HELP" TO {&SELF-NAME}.
       RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tg-DTHPTD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tg-DTHPTD MAIN-WIN
ON VALUE-CHANGED OF tg-DTHPTD IN FRAME MAIN-FRAME /* Death Cover */
DO:
  /* IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ALPINS3.TrmAge
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPINS3.TrmAge MAIN-WIN
ON LEAVE OF T-ALPINS3.TrmAge IN FRAME MAIN-FRAME /* Term Age */
DO:
    /*
    IF (INT({&SELF-NAME}:SCREEN-VALUE) < T-ALPINS3.InsAge OR
        (INT({&SELF-NAME}:SCREEN-VALUE) > PI_MaxTermAgeDth)) 
        THEN DO:

        MESSAGE "Invalid Term Age.".
        RETURN NO-APPLY.
    END.
    */

    IF INT({&SELF-NAME}:SCREEN-VALUE) < T-ALPINS3.InsAge THEN DO:
        MESSAGE "Invalid Term Age!" SKIP 
                "Term Age must be greater than Insured Age.".
        RETURN NO-APPLY.
    END.
    ELSE IF LC_PTDtype = "*" THEN DO:
        IF INT({&SELF-NAME}:SCREEN-VALUE) > T-STRALP.TrmpMaxTrmDthAge THEN DO:
            MESSAGE "Invalid Term Age!" SKIP 
                    "Term Age must be less than" TrmpMaxTrmDthAge.
        END.
    END.
    ELSE DO:
        IF INT({&SELF-NAME}:SCREEN-VALUE) > TrmpMaxTrmPTDAge THEN DO:
            MESSAGE "Invalid Term Age!" SKIP 
                    "Term Age must be less than" TrmpMaxTrmPTDAge.
        END.
    END.


    ASSIGN {&SELF-NAME}.    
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ClearValues MAIN-WIN 
PROCEDURE ClearValues :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:    
    ASSIGN T-ALPINS3.PIN                    = 0
           T-ALPINS3.PIN:SCREEN-VALUE       = STRING(0)
           LC_InsName1                      = ""
           LC_InsName1:SCREEN-VALUE         = ""
           T-ALPINS3.InsDOB                 = ?
           T-ALPINS3.InsDOB:SCREEN-VALUE    = ""
           T-ALPINS3.InsAge                 = 0
           T-ALPINS3.InsAge:SCREEN-VALUE    = STRING(0)
           T-ALPINS3.TrmAge                 = 0
           T-ALPINS3.TrmAge:SCREEN-VALUE    = STRING(0)
           T-ALPINS3.Prof_Code              = 0
           T-ALPINS3.Prof_Code:SCREEN-VALUE = STRING(0)
           T-SMAALP.TRMP_PRD                = 0
           T-SMAALP.TRMP_AnlPrm             = 0
           T-SMAALP.TRMP_FRQPrm             = 0
           LC_Prof1                         = ""
           LC_Prof1:SCREEN-VALUE            = ""
           LI_Period                        = 0
           LI_Period:SCREEN-VALUE           = "0"
           LD_SIAmt                         = 0
           LD_SIAmt:SCREEN-VALUE            = "0".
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Display_Tremplin MAIN-WIN 
PROCEDURE Display_Tremplin :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME: 
    IF (T-STRALP.Allowtrmpl AND T-ALPINS2.PIN = 0) THEN DO:
        HIDE {&LIST-6} IN FRAME MAIN-FRAME.
    END.
    ELSE DO:
        VIEW {&LIST-6}.
        DISABLE {&LIST-5}.

        /*RUN ClearValues.*/
    END. 
END.
          
RETURN "".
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
  DISPLAY LC_InsName1 TT_2INS-2 LC_Prof1 LD_AnlPrm LD_FRQPrm LI_Period LD_SIAmt 
          tg-DTHPTD CB_ptd F_can TT_2INS-3 TT_2INS-4 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-ALPINS3 THEN 
    DISPLAY T-ALPINS3.PIN T-ALPINS3.InsDob T-ALPINS3.InsAge T-ALPINS3.TrmAge 
          T-ALPINS3.Prof_code T-ALPINS3.Gender 
      WITH FRAME MAIN-FRAME.
  ENABLE T-ALPINS3.PIN T-ALPINS3.Prof_code T-ALPINS3.Gender LI_Period CB_ptd 
         Bn_Edit1 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_Combo MAIN-WIN 
PROCEDURE Fill_Combo :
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
    /* TREMPLIN PTD COVERS */
    ASSIGN LC_STRCVRCODE = T-STRALP.TrmpPTDCoverCode.
    DO I = 1 TO NUM-ENTRIES(LC_STRCVRCODE):
        FIND COVERAGE WHERE COVERAGE.Cover = ENTRY(I,LC_STRCVRCODE) NO-LOCK NO-ERROR.
        IF AVAILABLE COVERAGE THEN
            ASSIGN LC_CODEDES    = LC_CODEDES    + "," + COVERAGE.Eng_Desc
                   LC_COVERSCODE = LC_COVERSCODE + "," + ENTRY(I,LC_STRCVRCODE).
    END.
    ASSIGN LC_CODEDES          = SUBSTR(LC_CODEDES,2)
           LC_COVERSCODE       = SUBSTR(LC_COVERSCODE,2)
           LC_CODEDES          = "Not Applicable" + (IF LC_CODEDES = "" THEN "" ELSE "," + LC_codEdes)
           LC_COVERSCODE       = "*" + (IF LC_COVERSCODE = "" THEN "" ELSE "," + LC_COVERSCODE).

    ASSIGN LC_PTDtype = T-ALPINS3.TRMP_CVRDTHPTD.
    IF LOOKUP(T-ALPINS3.TRMP_CVRDTHPTD,LC_COVERSCODE) = 0 THEN DO:
       IF P_ACTION = "VIEW" THEN DO:
          ASSIGN LC_COVERSCODE   = LC_COVERSCODE + "," + T-ALPINS3.TRMP_CVRDTHPTD.
          FIND COVERAGE WHERE  COVERAGE.Cover = T-ALPINS3.TRMP_CVRDTHPTD NO-LOCK NO-ERROR.
          IF AVAILABLE COVERAGE THEN ASSIGN LC_CODEDES = LC_CODEDES + "," + COVERAGE.Eng_Desc.
                                ELSE ASSIGN LC_CODEDES = LC_CODEDES + "," + "<<< Cover no more available >>>".
       END.
       ELSE ASSIGN LC_PTDtype               = "*"
                   T-ALPINS3.TRMP_CVRDTHPTD = "*".
    END.

    IF T-STRALP.ApplyTRMPDisabilityCover = "N" AND P_ACTION <> "VIEW" THEN
       ASSIGN LC_PTDtype = "*"
              T-ALPINS3.TRMP_CVRDTHPTD = "*".

   ASSIGN CB_ptd:PRIVATE-DATA = LC_CODEDES + "|" + LC_COVERSCODE.
          {INCL\INICOMBO.I CB_PTD}.
          {INCL\SETCOMBO.I LC_PTDtype CB_PTD}.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetAge MAIN-WIN 
PROCEDURE GetAge :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT  PARAM LD_InsDob AS DATE NO-UNDO.
DEF INPUT  PARAM LI_InsAge AS INT  NO-UNDO.
DEF OUTPUT PARAM PL_Update AS LOG  NO-UNDO.

DEF VAR LI_NewAge AS INT NO-UNDO.

RUN lib\CMP-Age.p (LD_InsDob, T-POLCOM.Inception,T-SMAALP.AgeCompMthod, OUTPUT LI_NewAge).
ASSIGN LI_NewAge = MAX(LI_NewAge,1).  

IF  LI_InsAge = LI_NewAge + (T-SMAALP.Pol_year - 1) THEN 
    ASSIGN PL_Update = TRUE.
ELSE DO:
    PL_Update = NO.
    MESSAGE "Age Will Not Remain the Same!" SKIP(1)
            "Cannot Update Date of Birth!"
        VIEW-AS ALERT-BOX ERROR.
END.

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
DO WITH FRAME MAIN-FRAME:
    FIND FIRST T-STRALP  NO-LOCK NO-ERROR.
    FIND FIRST T-POLCOM  NO-LOCK NO-ERROR.
    FIND FIRST T-SMAALP  NO-LOCK NO-ERROR.
    FIND FIRST T-ALPINS1 SHARE-LOCK NO-WAIT NO-ERROR.
    FIND FIRST T-ALPINS2 SHARE-LOCK NO-WAIT NO-ERROR.
    FIND FIRST T-ALPINS3 SHARE-LOCK NO-WAIT NO-ERROR.

    ASSIGN LC_InsName1              = ""
           LC_Prof1                 = "".

    IF AVAILABLE T-ALPINS3 AND T-ALPINS3.PIN <> 0 THEN DO:
       FIND PERSONS WHERE PERSONS.PIN = T-ALPINS3.PIN NO-LOCK NO-ERROR.
       IF AVAILABLE PERSONS THEN DO:
          ASSIGN LC_InsName1 = {incl\FullName.i}.
       END.
       FIND PROFESSION WHERE PROFESSION.Prof_Code = T-ALPINS3.Prof_code NO-LOCK NO-ERROR.
       IF AVAILABLE PROFESSION THEN DO:
          ASSIGN LC_Prof1 = PROFESSION.Prof_Desc.
       END.
       
       RUN INSUR\PROD\ALP\GET_TremplinSI.P(T-POLCOM.ANL_PREMIUM, T-SMAALP.Trmp_Prd, 
                                            T-SMAALP.VarRate, T-STRALP.TrmpTchRate, OUTPUT LD_SIAmt,OUTPUT LD_TOTPRM).
       ASSIGN LD_SIAmt:SCREEN-VALUE = STRING(LD_SIAmt)
              T-ALPINS3.TRMP_SIAmt  = LD_SIAmt
              /*LD_SIAMT = T-ALPINS3.TRMP_SIAmt
              LD_SIAmt:SCREEN-VALUE = STRING(T-ALPINS3.TRMP_SIAmt)*/
              LI_Period                = T-SMAALP.TRMP_Prd
              LI_Period:SCREEN-VALUE   = STRING(T-SMAALP.TRMP_Prd)
              LD_AnlPrm                = T-SMAALP.TRMP_AnlPrm
              LD_AnlPrm:SCREEN-VALUE   = STRING(T-SMAALP.TRMP_AnlPrm)
              LD_FRQPRM                = T-SMAALP.TRMP_FRQPRM
              LD_FRQPRM:SCREEN-VALUE   = STRING(T-SMAALP.TRMP_FRQPRM).
    END.
    IF T-STRALP.Allowtrmpl THEN
        RUN FILL_Combo.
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
    RUN Display_Tremplin.
    
    IF NOT AVAILABLE t-alpins2 THEN DO:
      HIDE {&LIST-4}.
    END.
    IF P_ACTION = "VIEW" THEN DO:
      DISABLE ALL WITH FRAME MAIN-FRAME.
    END.
    
    /*
    IF P_ACTION = "VIEW" OR T-POLCOM.POLICY_SEQ <> 0 THEN DO:
      DISABLE ALL WITH FRAME MAIN-FRAME.
      IF P_ACTION <> "VIEW" THEN DO:
          ENABLE T-ALPINS1.PROF_CODE.
          IF AVAILABLE T-ALPINS2 AND T-ALPINS2.PIN <> 0 THEN
              ENABLE T-ALPINS2.PROF_CODE.
      END.
    END.
    */
    
    IF T-POLCOM.Rec_Type = "1" AND INDEX("IA",T-POLCOM.Status_Code) > 0
       THEN ASSIGN Bn_Edit1:SENSITIVE = TRUE
                   Bn_Save1:SENSITIVE = TRUE.
       ELSE ASSIGN Bn_Edit1:SENSITIVE = FALSE
                   Bn_Save1:SENSITIVE = FALSE.

    IF AVAIL T-ALPINS3 AND T-ALPINS3.PIN = 0 THEN DO:
        ASSIGN T-ALPINS3.Prof_Code:SENSITIVE = NO
               LI_Period:SENSITIVE           = NO
               CB_PTD:SENSITIVE              = NO.
        RUN ClearValues.
    END.
    IF T-STRALP.ApplyTrmpDisabilityCover = "N" THEN ASSIGN CB_PTD:SENSITIVE = NO.

    /*added on 12-05-06 (rima)*/
    IF P_ACTION = "VIEW" AND (NOT AVAIL T-ALPINS3 OR T-ALPINS3.PIN = 0) THEN 
        ASSIGN Bn_Edit1:SENSITIVE = FALSE  
               Bn_Save1:SENSITIVE = FALSE. 

END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

