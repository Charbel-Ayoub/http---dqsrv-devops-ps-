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
       FIELD ADD_SUBR          AS DEC
       FIELD ADD_SUBRYR        AS INT
       FIELD DTH_SUBR          AS DEC
       FIELD PTD_SUBR          AS DEC
       FIELD ACC_SUBR          AS DEC
       FIELD WAR_SUBR          AS DEC
       FIELD TRMP_CVRDTHPTD    AS CHAR
       FIELD TRMP_SIAmt        AS DEC
       FIELD TRMP_SARAmt       AS DEC
       .


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
  The Name of the .w must be the same  saved on the TABTREE table
         File: KYN-SCDINS.w
  Description: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
DEFINE INPUT PARAMETER hParent  AS HANDLE.
DEFINE INPUT PARAMETER P_ACTION AS CHAR.

/* Local Variable Definitions ---                                       */
&SCOPED-DEFINE MODULE           ALPINS    /* Change to desired module name*/
&SCOPED-DEFINE MAIN-TABLE       T-ALPINS1   /* Change to desired main table */
/* &SCOPED-DEFINE MANDATORY-LIST */
/* &SCOPED-DEFINE RETURN-LIST */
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
{INSUR\PROD\ALP\kyn-smaalp.i}
DEF SHARED TEMP-TABLE t-polcom NO-UNDO LIKE polcom.
/*DEF SHARED TEMP-TABLE t-smaalp NO-UNDO LIKE smaalp.*/
DEF SHARED VAR  LL_RECMODIFIED AS LOG      NO-UNDO.

DEF VAR LH_LASTENTRY          AS HANDLE NO-UNDO.
DEF VAR ld_date               AS DATE   NO-UNDO.
DEF VAR li_age                AS INT    NO-UNDO.
DEF VAR LC_SELF               AS CHAR   NO-UNDO.
DEF VAR PC_MSG                AS CHAR   NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS F_dthsub F_ptdsub F_addsub F_addsubyr ~
F_accsub F_warsub F_dthsub-2 F_ptdsub-2 F_addsub-2 F_addsubyr-2 F_accsub-2 ~
F_warsub-2 RECT-155 RECT-156 
&Scoped-Define DISPLAYED-OBJECTS FILL-IN-4 F_dthsub F_ptdsub F_addsub ~
TT_2INS-2 TT_2INS F_addsubyr F_accsub F_warsub F_dthsub-2 F_ptdsub-2 ~
F_addsub-2 F_addsubyr-2 FILL-IN-5 F_accsub-2 F_warsub-2 FILL-IN-6 FILL-IN-7 ~
FILL-IN-8 FILL-IN-9 F_AcumSar F_AcumSar-2 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 FILL-IN-4 F_dthsub F_ptdsub F_addsub F_addsubyr ~
F_accsub F_warsub FILL-IN-7 FILL-IN-9 F_AcumSar RECT-155 
&Scoped-define List-4 RT-2INS RT-2INS-4 TT_2INS F_dthsub-2 F_ptdsub-2 ~
F_addsub-2 F_addsubyr-2 FILL-IN-5 F_accsub-2 F_warsub-2 FILL-IN-6 FILL-IN-8 ~
F_AcumSar-2 RECT-156 
&Scoped-define List-6 F_dthsub-2 F_ptdsub-2 F_addsub-2 F_addsubyr-2 ~
F_accsub-2 F_warsub-2 F_AcumSar-2 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE VARIABLE FILL-IN-4 AS CHARACTER FORMAT "X(256)":U INITIAL "Additional" 
      VIEW-AS TEXT 
     SIZE 12.4 BY .62
     FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE FILL-IN-5 AS CHARACTER FORMAT "X(256)":U INITIAL "Additional" 
      VIEW-AS TEXT 
     SIZE 12.4 BY .62
     FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE FILL-IN-6 AS CHARACTER FORMAT "X(256)":U INITIAL "Year(s)" 
      VIEW-AS TEXT 
     SIZE 8.6 BY .62 NO-UNDO.

DEFINE VARIABLE FILL-IN-7 AS CHARACTER FORMAT "X(256)":U INITIAL "Year(s)" 
      VIEW-AS TEXT 
     SIZE 8.6 BY .62 NO-UNDO.

DEFINE VARIABLE FILL-IN-8 AS CHARACTER FORMAT "X(256)":U INITIAL "Additional" 
      VIEW-AS TEXT 
     SIZE 12.4 BY .62
     FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE FILL-IN-9 AS CHARACTER FORMAT "X(256)":U INITIAL "Additional" 
      VIEW-AS TEXT 
     SIZE 12.4 BY .62
     FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE F_accsub AS DECIMAL FORMAT ">>>9.99" INITIAL 0 
     LABEL "Accident Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.8 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE F_accsub-2 AS DECIMAL FORMAT ">>>9.99" INITIAL 0 
     LABEL "Accident Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.8 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE F_AcumSar AS DECIMAL FORMAT ">,>>>,>>>,>>9.99" INITIAL 0 
     LABEL "Accum. S@R" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.8 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE F_AcumSar-2 AS DECIMAL FORMAT ">,>>>,>>>,>>9.99" INITIAL 0 
     LABEL "Accum. S@R" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.8 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE F_addsub AS DECIMAL FORMAT ">>>9.99" INITIAL 0 
     LABEL "Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.8 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE F_addsub-2 AS DECIMAL FORMAT ">>>9.99" INITIAL 0 
     LABEL "Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.8 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE F_addsubyr AS INTEGER FORMAT ">9" INITIAL 0 
     LABEL "For" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.4 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE F_addsubyr-2 AS INTEGER FORMAT ">9" INITIAL 0 
     LABEL "For" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.4 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE F_dthsub AS DECIMAL FORMAT ">>>9.99" INITIAL 0 
     LABEL "Death Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.8 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE F_dthsub-2 AS DECIMAL FORMAT ">>>9.99" INITIAL 0 
     LABEL "Death Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.8 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE F_ptdsub AS DECIMAL FORMAT ">>>9.99" INITIAL 0 
     LABEL "PTD Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.8 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE F_ptdsub-2 AS DECIMAL FORMAT ">>>9.99" INITIAL 0 
     LABEL "PTD Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.8 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE F_warsub AS DECIMAL FORMAT ">>>9.99" INITIAL 0 
     LABEL "War Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.8 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE F_warsub-2 AS DECIMAL FORMAT ">>>9.99" INITIAL 0 
     LABEL "War Rate" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.8 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE TT_2INS AS CHARACTER FORMAT "X(20)":U INITIAL " 2nd Insured" 
      VIEW-AS TEXT 
     SIZE 14.2 BY .86 TOOLTIP "Date use to compute Age"
     FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE TT_2INS-2 AS CHARACTER FORMAT "X(20)":U INITIAL "1st Insured" 
      VIEW-AS TEXT 
     SIZE 11.4 BY .86 TOOLTIP "Date use to compute Age"
     FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-155
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 42.6 BY 5.19.

DEFINE RECTANGLE RECT-156
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 42.4 BY 5.19.

DEFINE RECTANGLE RT-2INS
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 114.6 BY 5.19.

DEFINE RECTANGLE RT-2INS-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 114.6 BY 5.19.

DEFINE RECTANGLE RT-2INS-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 114.6 BY 3.67.

DEFINE RECTANGLE RT-2INS-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 114.6 BY 3.52.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     FILL-IN-4 AT ROW 1.91 COL 79 COLON-ALIGNED NO-LABEL
     F_dthsub AT ROW 2.43 COL 24.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     F_ptdsub AT ROW 2.43 COL 55.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     F_addsub AT ROW 4 COL 24.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     TT_2INS-2 AT ROW 1.33 COL 7.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     TT_2INS AT ROW 6.95 COL 7.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     F_addsubyr AT ROW 4 COL 55.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     F_accsub AT ROW 2.52 COL 98.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     F_warsub AT ROW 4.05 COL 99 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     F_dthsub-2 AT ROW 7.91 COL 24.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     F_ptdsub-2 AT ROW 7.91 COL 55.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     F_addsub-2 AT ROW 9.43 COL 24.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     F_addsubyr-2 AT ROW 9.43 COL 55.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     FILL-IN-5 AT ROW 7.52 COL 78.8 COLON-ALIGNED NO-LABEL
     F_accsub-2 AT ROW 8.05 COL 99 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     F_warsub-2 AT ROW 9.57 COL 99.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     FILL-IN-6 AT ROW 9.67 COL 65.6 COLON-ALIGNED NO-LABEL
     FILL-IN-7 AT ROW 4.29 COL 65.6 COLON-ALIGNED NO-LABEL
     FILL-IN-8 AT ROW 9 COL 8.2 COLON-ALIGNED NO-LABEL
     FILL-IN-9 AT ROW 3.38 COL 8.8 COLON-ALIGNED NO-LABEL
     F_AcumSar AT ROW 5.52 COL 24.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     F_AcumSar-2 AT ROW 11.05 COL 24.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     RT-2INS AT ROW 7.33 COL 7.8
     RT-2INS-2 AT ROW 1.71 COL 7.8
     RT-2INS-3 AT ROW 1.71 COL 7.8
     RT-2INS-4 AT ROW 7.33 COL 7.8
     RECT-155 AT ROW 1.71 COL 79.8
     RECT-156 AT ROW 7.33 COL 79.8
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
          FIELD ADD_SUBR          AS DEC
          FIELD ADD_SUBRYR        AS INT
          FIELD DTH_SUBR          AS DEC
          FIELD PTD_SUBR          AS DEC
          FIELD ACC_SUBR          AS DEC
          FIELD WAR_SUBR          AS DEC
          FIELD TRMP_CVRDTHPTD    AS CHAR
          FIELD TRMP_SIAmt        AS DEC
          FIELD TRMP_SARAmt       AS DEC
          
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
         TITLE              = "Substandards"
         COLUMN             = 65
         ROW                = 15.76
         HEIGHT             = 21.38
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
/* SETTINGS FOR FILL-IN FILL-IN-4 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN FILL-IN-5 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN FILL-IN-6 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN FILL-IN-7 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN FILL-IN-8 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN FILL-IN-9 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN F_accsub IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN F_accsub-2 IN FRAME MAIN-FRAME
   4 6                                                                  */
/* SETTINGS FOR FILL-IN F_AcumSar IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN F_AcumSar-2 IN FRAME MAIN-FRAME
   NO-ENABLE 4 6                                                        */
/* SETTINGS FOR FILL-IN F_addsub IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN F_addsub-2 IN FRAME MAIN-FRAME
   4 6                                                                  */
/* SETTINGS FOR FILL-IN F_addsubyr IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN F_addsubyr-2 IN FRAME MAIN-FRAME
   4 6                                                                  */
/* SETTINGS FOR FILL-IN F_dthsub IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN F_dthsub-2 IN FRAME MAIN-FRAME
   4 6                                                                  */
/* SETTINGS FOR FILL-IN F_ptdsub IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN F_ptdsub-2 IN FRAME MAIN-FRAME
   4 6                                                                  */
/* SETTINGS FOR FILL-IN F_warsub IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN F_warsub-2 IN FRAME MAIN-FRAME
   4 6                                                                  */
/* SETTINGS FOR RECTANGLE RECT-155 IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RECTANGLE RECT-156 IN FRAME MAIN-FRAME
   4                                                                    */
/* SETTINGS FOR RECTANGLE RT-2INS IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR RECTANGLE RT-2INS-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RT-2INS-3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RT-2INS-4 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN TT_2INS IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN TT_2INS-2 IN FRAME MAIN-FRAME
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
ON END-ERROR OF MAIN-WIN /* Substandards */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Substandards */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RUN CloseWindow IN hParent.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_accsub
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_accsub MAIN-WIN
ON LEAVE OF F_accsub IN FRAME MAIN-FRAME /* Accident Rate */
DO:
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_accsub-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_accsub-2 MAIN-WIN
ON LEAVE OF F_accsub-2 IN FRAME MAIN-FRAME /* Accident Rate */
DO:
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_addsub
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_addsub MAIN-WIN
ON LEAVE OF F_addsub IN FRAME MAIN-FRAME /* Rate */
DO:
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_addsub-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_addsub-2 MAIN-WIN
ON LEAVE OF F_addsub-2 IN FRAME MAIN-FRAME /* Rate */
DO:
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_addsubyr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_addsubyr MAIN-WIN
ON LEAVE OF F_addsubyr IN FRAME MAIN-FRAME /* For */
DO:
    ASSIGN LC_SELF = "t-alpins1.ADD_SUBRYR".
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}
           t-alpins1.ADD_SUBRYR = {&SELF-NAME}.
   RUN INSUR\PROD\ALP\KYN-VAL.P(LC_SELF,OUTPUT PC_MSG).
   IF PC_MSG <> "" THEN DO:
       MESSAGE PC_MSG.
       RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_addsubyr-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_addsubyr-2 MAIN-WIN
ON LEAVE OF F_addsubyr-2 IN FRAME MAIN-FRAME /* For */
DO:
   ASSIGN LC_SELF = "t-alpins2.ADD_SUBRYR".
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}
          t-alpins2.ADD_SUBRYR = {&SELF-NAME}.
   RUN INSUR\PROD\ALP\KYN-VAL.P(LC_SELF,OUTPUT PC_MSG).
   IF PC_MSG <> "" THEN DO:
       MESSAGE PC_MSG.
       RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_dthsub
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_dthsub MAIN-WIN
ON LEAVE OF F_dthsub IN FRAME MAIN-FRAME /* Death Rate */
DO:
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_dthsub-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_dthsub-2 MAIN-WIN
ON LEAVE OF F_dthsub-2 IN FRAME MAIN-FRAME /* Death Rate */
DO:
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_ptdsub
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_ptdsub MAIN-WIN
ON LEAVE OF F_ptdsub IN FRAME MAIN-FRAME /* PTD Rate */
DO:
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_ptdsub-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_ptdsub-2 MAIN-WIN
ON LEAVE OF F_ptdsub-2 IN FRAME MAIN-FRAME /* PTD Rate */
DO:
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_warsub
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_warsub MAIN-WIN
ON LEAVE OF F_warsub IN FRAME MAIN-FRAME /* War Rate */
DO:
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_warsub-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_warsub-2 MAIN-WIN
ON LEAVE OF F_warsub-2 IN FRAME MAIN-FRAME /* War Rate */
DO:
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN LL_RECMODIFIED = TRUE.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CLOSE_PROG MAIN-WIN 
PROCEDURE CLOSE_PROG :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
IF P_ACTION = "VIEW" THEN RETURN "".
    IF AVAILABLE t-alpins1 THEN DO:
        ASSIGN  t-alpins1.DTH_SUBR    = F_dthsub  
                t-alpins1.PTD_SUBR    = F_ptdsub  
                t-alpins1.ACC_SUBR    = F_accsub    
                t-alpins1.WAR_SUBR    = F_warsub    
                t-alpins1.ADD_SUBR    = F_addsub    
                t-alpins1.ADD_SUBRYR  = F_addsubyr. 
    END.
    IF AVAILABLE t-alpins2 AND T-ALPINS2.PIN <> 0 THEN DO:
        ASSIGN  t-alpins2.DTH_SUBR    = F_dthsub-2  
                t-alpins2.PTD_SUBR    = F_ptdsub-2  
                t-alpins2.ACC_SUBR    = F_accsub-2  
                t-alpins2.WAR_SUBR    = F_warsub-2  
                t-alpins2.ADD_SUBR    = F_addsub-2  
                t-alpins2.ADD_SUBRYR  = F_addsubyr-2.
    END.
    IF AVAILABLE t-alpins3 AND T-ALPINS2.PIN = 0 THEN DO:
        ASSIGN  t-alpins3.DTH_SUBR    = F_dthsub-2  
                t-alpins3.PTD_SUBR    = F_ptdsub-2  
                t-alpins3.ACC_SUBR    = F_accsub-2  
                t-alpins3.WAR_SUBR    = F_warsub-2  
                t-alpins3.ADD_SUBR    = F_addsub-2  
                t-alpins3.ADD_SUBRYR  = F_addsubyr-2.
    END.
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
  DISPLAY FILL-IN-4 F_dthsub F_ptdsub F_addsub TT_2INS-2 TT_2INS F_addsubyr 
          F_accsub F_warsub F_dthsub-2 F_ptdsub-2 F_addsub-2 F_addsubyr-2 
          FILL-IN-5 F_accsub-2 F_warsub-2 FILL-IN-6 FILL-IN-7 FILL-IN-8 
          FILL-IN-9 F_AcumSar F_AcumSar-2 
      WITH FRAME MAIN-FRAME.
  ENABLE F_dthsub F_ptdsub F_addsub F_addsubyr F_accsub F_warsub F_dthsub-2 
         F_ptdsub-2 F_addsub-2 F_addsubyr-2 F_accsub-2 F_warsub-2 RECT-155 
         RECT-156 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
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
    FIND FIRST T-STRALP NO-LOCK NO-ERROR.
    FIND FIRST t-polcom NO-LOCK NO-ERROR.
    FIND FIRST t-smaalp NO-LOCK NO-ERROR.
    FIND FIRST t-alpins1 SHARE-LOCK NO-WAIT NO-ERROR.
    FIND FIRST t-alpins2 SHARE-LOCK NO-WAIT NO-ERROR.
    FIND FIRST t-alpins3 SHARE-LOCK NO-WAIT NO-ERROR.

    IF AVAILABLE t-alpins1 THEN DO:
        ASSIGN  F_dthsub    = t-alpins1.DTH_SUBR
                F_ptdsub    = (IF T-SMAALP.CVR_DTHPTD <> "*" THEN t-alpins1.PTD_SUBR ELSE 0)
                F_accsub    = (IF T-SMAALP.CVR_DTHACC THEN t-alpins1.ACC_SUBR ELSE 0)  
                F_warsub    = (IF T-SMAALP.CVR_DTHWAR THEN t-alpins1.WAR_SUBR ELSE 0)
                F_addsub    = t-alpins1.ADD_SUBR  
                F_addsubyr  = t-alpins1.ADD_SUBRYR
                F_AcumSar   = T-ALPINS1.Acum_sar.
        DISPLAY {&LIST-1} WITH FRAME MAIN-FRAME.
    END.
    IF AVAILABLE t-alpins2 THEN DO:
        
       IF NOT AVAIL t-alpins3 OR T-ALPINS3.PIN = 0 THEN DO:
            ASSIGN  F_dthsub-2    = (IF T-ALPINS2.PIN  = 0 THEN 0 ELSE t-alpins2.DTH_SUBR)
                    F_ptdsub-2    = (IF T-SMAALP.CVR_DTHPTD <> "*" THEN  
                                     (IF T-ALPINS2.PIN = 0 THEN 0 ELSE t-alpins2.PTD_SUBR) ELSE 0)
                    F_accsub-2    = (IF T-SMAALP.CVR_DTHACC THEN
                                     (IF T-ALPINS2.PIN = 0 THEN 0 ELSE t-alpins2.ACC_SUBR) ELSE 0)
                    F_warsub-2    = (IF T-SMAALP.CVR_DTHWAR THEN 
                                     (IF T-ALPINS2.PIN = 0 THEN 0 ELSE t-alpins2.WAR_SUBR) ELSE 0)
                    F_addsub-2    = (IF T-ALPINS2.PIN  = 0 THEN 0 ELSE t-alpins2.ADD_SUBR)
                    F_addsubyr-2  = (IF T-ALPINS2.PIN  = 0 THEN 0 ELSE t-alpins2.ADD_SUBRYR)
                    F_AcumSar-2   = (IF T-ALPINS2.PIN  = 0 THEN 0 ELSE T-ALPINS2.Acum_sar).
            DISPLAY {&LIST-4} WITH FRAME MAIN-FRAME.
            
        END.
    END.
    IF AVAILABLE t-alpins3 THEN DO:
      
       IF NOT AVAIL t-alpins2 OR T-ALPINS2.PIN = 0 THEN DO:
            ASSIGN  F_dthsub-2    = (IF T-ALPINS3.PIN  = 0 THEN 0 ELSE t-alpins3.DTH_SUBR)
                    F_ptdsub-2    = (IF T-ALPINS3.TRMP_CVRDTHPTD <> "*" THEN  
                                     (IF T-ALPINS3.PIN = 0 THEN 0 ELSE t-alpins3.PTD_SUBR) ELSE 0)
                    F_accsub-2    = 0
                    F_warsub-2    = 0
                    F_addsub-2    = (IF T-ALPINS3.PIN  = 0 THEN 0 ELSE t-alpins3.ADD_SUBR)
                    F_addsubyr-2  = (IF T-ALPINS3.PIN  = 0 THEN 0 ELSE t-alpins3.ADD_SUBRYR)
                    F_AcumSar-2   = (IF T-ALPINS3.PIN  = 0 THEN 0 ELSE T-ALPINS3.Acum_sar).
            DISPLAY {&LIST-4} WITH FRAME MAIN-FRAME.
       END.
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
   IF T-SMAALP.CVR_DTHPTD = "*"  THEN ASSIGN F_ptdsub:SENSITIVE = NO.
   IF NOT T-SMAALP.CVR_DTHACC    THEN ASSIGN F_accsub:SENSITIVE = NO.
   IF NOT T-SMAALP.CVR_DTHWAR    THEN ASSIGN F_warsub:SENSITIVE = NO.

   IF NOT AVAILABLE t-alpins2 AND NOT AVAILABLE t-alpins3 THEN DO:
      HIDE {&LIST-4}.
   END.
   ELSE DO:
       IF T-ALPINS2.PIN = 0 AND AVAILABLE T-ALPINS3 AND t-alpins3.pin = 0 THEN DISABLE {&LIST-6}.
       IF t-alpins2.pin <> 0 THEN DO:
           IF T-SMAALP.CVR_DTHPTD = "*"  THEN ASSIGN F_ptdsub-2:SENSITIVE = NO.
           IF NOT T-SMAALP.CVR_DTHACC    THEN ASSIGN F_accsub-2:SENSITIVE = NO.
           IF NOT T-SMAALP.CVR_DTHWAR    THEN ASSIGN F_warsub-2:SENSITIVE = NO.
       END.
       ELSE IF (AVAILABLE T-ALPINS3 AND t-alpins3.pin <> 0) THEN DO:
           IF T-ALPINS3.TRMP_CVRDTHPTD = "*"  THEN ASSIGN F_ptdsub-2:SENSITIVE = NO.
           ASSIGN F_accsub-2:SENSITIVE = NO
                  F_warsub-2:SENSITIVE = NO.
       END.
   END.
   IF P_ACTION = "VIEW" THEN DISABLE ALL WITH FRAME MAIN-FRAME.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

