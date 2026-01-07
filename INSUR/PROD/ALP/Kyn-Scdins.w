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
    MESSAGE "IN UIB".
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
DEF VAR LL_3UWMember          AS LOG    NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS T-ALPINS1.PIN T-ALPINS1.Prof_code ~
T-ALPINS2.PIN T-ALPINS2.Prof_code T-ALPINS1.Gender T-ALPINS2.Gender 
&Scoped-define ENABLED-TABLES T-ALPINS1 T-ALPINS2
&Scoped-define FIRST-ENABLED-TABLE T-ALPINS1
&Scoped-define SECOND-ENABLED-TABLE T-ALPINS2
&Scoped-Define ENABLED-OBJECTS Bn_Edit1 Bn_Edit2 
&Scoped-Define DISPLAYED-FIELDS T-ALPINS1.PIN T-ALPINS1.Prof_code ~
T-ALPINS2.PIN T-ALPINS2.Prof_code T-ALPINS1.Gender T-ALPINS1.InsDob ~
T-ALPINS1.InsAge T-ALPINS1.TrmAge T-ALPINS2.Gender T-ALPINS2.InsDob ~
T-ALPINS2.InsAge T-ALPINS2.TrmAge 
&Scoped-define DISPLAYED-TABLES T-ALPINS1 T-ALPINS2
&Scoped-define FIRST-DISPLAYED-TABLE T-ALPINS1
&Scoped-define SECOND-DISPLAYED-TABLE T-ALPINS2
&Scoped-Define DISPLAYED-OBJECTS LC_InsName1 LC_Prof1 lc_insname2 LC_Prof2 ~
TT_2INS-2 TT_2INS 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 T-ALPINS1.PIN T-ALPINS1.Prof_code T-ALPINS2.PIN ~
T-ALPINS2.Prof_code 
&Scoped-define List-2 T-ALPINS1.Prof_code T-ALPINS2.PIN T-ALPINS2.Prof_code ~
lc_insname2 T-ALPINS2.Gender T-ALPINS2.InsDob T-ALPINS2.InsAge ~
T-ALPINS2.TrmAge LC_Prof2 
&Scoped-define List-3 T-ALPINS1.PIN T-ALPINS1.Prof_code LC_InsName1 ~
T-ALPINS1.Gender T-ALPINS1.InsDob T-ALPINS1.InsAge T-ALPINS1.TrmAge ~
LC_Prof1 
&Scoped-define List-4 RT-2INS T-ALPINS2.PIN T-ALPINS2.Prof_code lc_insname2 ~
T-ALPINS2.Gender T-ALPINS2.InsDob T-ALPINS2.InsAge T-ALPINS2.TrmAge ~
LC_Prof2 TT_2INS Bn_Edit2 Bn_Save2 
&Scoped-define List-5 T-ALPINS1.PIN T-ALPINS1.Prof_code LC_InsName1 ~
T-ALPINS1.Gender T-ALPINS1.InsDob T-ALPINS1.InsAge T-ALPINS1.TrmAge ~
LC_Prof1 
&Scoped-define List-6 T-ALPINS2.PIN T-ALPINS2.Prof_code lc_insname2 ~
T-ALPINS2.Gender T-ALPINS2.InsDob T-ALPINS2.InsAge T-ALPINS2.TrmAge ~
LC_Prof2 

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

DEFINE BUTTON Bn_Edit2 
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

DEFINE BUTTON Bn_Save2 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Save"
     FONT 4.

DEFINE VARIABLE LC_InsName1 AS CHARACTER FORMAT " X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 44 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE lc_insname2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 44 BY 1 TOOLTIP "Insured's Profession Description"
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Prof1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 44 BY 1 TOOLTIP "Insured's Profession Description"
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Prof2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 44 BY 1 TOOLTIP "2nd Insured's Profession Description"
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE TT_2INS AS CHARACTER FORMAT "X(20)":U INITIAL " 2nd Insured" 
      VIEW-AS TEXT 
     SIZE 14.2 BY .86 TOOLTIP "Date use to compute Age"
     FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE TT_2INS-2 AS CHARACTER FORMAT "X(20)":U INITIAL "Insured" 
      VIEW-AS TEXT 
     SIZE 9.8 BY .86 TOOLTIP "Date use to compute Age"
     FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE RECTANGLE RT-2INS
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 104.8 BY 5.19.

DEFINE RECTANGLE RT-2INS-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 104.8 BY 5.19.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     T-ALPINS1.PIN AT ROW 2.29 COL 25.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Insured"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     T-ALPINS1.Prof_code AT ROW 5.43 COL 25.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Profession" FORMAT ">>>>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     T-ALPINS2.PIN AT ROW 8 COL 25.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Insured"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     T-ALPINS2.Prof_code AT ROW 10.95 COL 25.2 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT ">>>>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_InsName1 AT ROW 2.29 COL 43.6 NO-LABEL
     T-ALPINS1.Gender AT ROW 3.38 COL 90.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Male", "M":U,
"Female", "F":U
          SIZE 11 BY 2
          FGCOLOR 1 FONT 4
     T-ALPINS1.InsDob AT ROW 3.91 COL 25.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Date of Birth"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 7 FGCOLOR 14 
     T-ALPINS1.InsAge AT ROW 3.91 COL 57.4 COLON-ALIGNED
          LABEL "Age"
          VIEW-AS FILL-IN 
          SIZE 6 BY 1
          BGCOLOR 7 FGCOLOR 14 
     T-ALPINS1.TrmAge AT ROW 3.91 COL 79 COLON-ALIGNED
          LABEL "Term Age"
          VIEW-AS FILL-IN 
          SIZE 6 BY 1
          BGCOLOR 7 FGCOLOR 14 
     LC_Prof1 AT ROW 5.43 COL 43.6 NO-LABEL
     lc_insname2 AT ROW 8 COL 43.6 NO-LABEL
     T-ALPINS2.Gender AT ROW 8.91 COL 91.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Male", "M":U,
"Female", "F":U
          SIZE 11 BY 2
          FGCOLOR 1 FONT 4
     T-ALPINS2.InsDob AT ROW 9.43 COL 25.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Date of Birth"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 7 FGCOLOR 14 
     T-ALPINS2.InsAge AT ROW 9.43 COL 56.4 COLON-ALIGNED
          LABEL "Age"
          VIEW-AS FILL-IN 
          SIZE 6 BY 1
          BGCOLOR 7 FGCOLOR 14 
     T-ALPINS2.TrmAge AT ROW 9.43 COL 78.8 COLON-ALIGNED
          LABEL "Term Age"
          VIEW-AS FILL-IN 
          SIZE 6 BY 1
          BGCOLOR 7 FGCOLOR 14 
     LC_Prof2 AT ROW 10.95 COL 43.6 NO-LABEL
     TT_2INS-2 AT ROW 1.33 COL 7.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     TT_2INS AT ROW 6.95 COL 7.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     Bn_Edit1 AT ROW 3.81 COL 43.4 HELP
          "Edit"
     Bn_Save1 AT ROW 3.81 COL 43.4 HELP
          "Save"
     Bn_Edit2 AT ROW 9.33 COL 43.4 HELP
          "Edit"
     Bn_Save2 AT ROW 9.33 COL 43.4 HELP
          "Save"
     RT-2INS AT ROW 7.33 COL 7.8
     RT-2INS-2 AT ROW 1.71 COL 7.8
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
         COLUMN             = 31
         ROW                = 11.05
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

/* SETTINGS FOR BUTTON Bn_Edit2 IN FRAME MAIN-FRAME
   4                                                                    */
ASSIGN 
       Bn_Edit2:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "0".

/* SETTINGS FOR BUTTON Bn_Save1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Save1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Save2 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
ASSIGN 
       Bn_Save2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET T-ALPINS1.Gender IN FRAME MAIN-FRAME
   3 5                                                                  */
/* SETTINGS FOR RADIO-SET T-ALPINS2.Gender IN FRAME MAIN-FRAME
   2 4 6                                                                */
/* SETTINGS FOR FILL-IN T-ALPINS1.InsAge IN FRAME MAIN-FRAME
   NO-ENABLE 3 5 EXP-LABEL                                              */
/* SETTINGS FOR FILL-IN T-ALPINS2.InsAge IN FRAME MAIN-FRAME
   NO-ENABLE 2 4 6 EXP-LABEL                                            */
/* SETTINGS FOR FILL-IN T-ALPINS2.InsDob IN FRAME MAIN-FRAME
   NO-ENABLE 2 4 6 EXP-LABEL                                            */
/* SETTINGS FOR FILL-IN T-ALPINS1.InsDob IN FRAME MAIN-FRAME
   NO-ENABLE 3 5 EXP-LABEL                                              */
/* SETTINGS FOR FILL-IN LC_InsName1 IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 3 5                                                */
/* SETTINGS FOR FILL-IN lc_insname2 IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 2 4 6                                              */
/* SETTINGS FOR FILL-IN LC_Prof1 IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 3 5                                                */
/* SETTINGS FOR FILL-IN LC_Prof2 IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 2 4 6                                              */
/* SETTINGS FOR FILL-IN T-ALPINS1.PIN IN FRAME MAIN-FRAME
   1 3 5 EXP-LABEL                                                      */
ASSIGN 
       T-ALPINS1.PIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN T-ALPINS2.PIN IN FRAME MAIN-FRAME
   1 2 4 6 EXP-LABEL                                                    */
/* SETTINGS FOR FILL-IN T-ALPINS1.Prof_code IN FRAME MAIN-FRAME
   1 2 3 5 EXP-LABEL EXP-FORMAT                                         */
/* SETTINGS FOR FILL-IN T-ALPINS2.Prof_code IN FRAME MAIN-FRAME
   1 2 4 6 EXP-FORMAT                                                   */
/* SETTINGS FOR RECTANGLE RT-2INS IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR RECTANGLE RT-2INS-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN T-ALPINS2.TrmAge IN FRAME MAIN-FRAME
   NO-ENABLE 2 4 6 EXP-LABEL                                            */
/* SETTINGS FOR FILL-IN T-ALPINS1.TrmAge IN FRAME MAIN-FRAME
   NO-ENABLE 3 5 EXP-LABEL                                              */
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


&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON ENTRY OF FRAME MAIN-FRAME
DO:
  APPLY "ENTRY" TO T-ALPINS1.PIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Edit1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Edit1 MAIN-WIN
ON CHOOSE OF Bn_Edit1 IN FRAME MAIN-FRAME /* Edit */
DO:

ASSIGN Bn_Save1:VISIBLE = TRUE
       Bn_Edit1:VISIBLE = FALSE
       T-ALPINS1.InsDOB:SENSITIVE = TRUE
       T-ALPINS1.InsDOB:BGCOLOR = 15
       T-ALPINS1.InsDOB:FGCOLOR = 1.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Edit2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Edit2 MAIN-WIN
ON CHOOSE OF Bn_Edit2 IN FRAME MAIN-FRAME /* Edit */
DO:

ASSIGN Bn_Save2:VISIBLE = TRUE
       Bn_Edit2:VISIBLE = FALSE
       T-ALPINS2.InsDOB:SENSITIVE = TRUE
       T-ALPINS2.InsDOB:BGCOLOR = 15
       T-ALPINS2.InsDOB:FGCOLOR = 1.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Save1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Save1 MAIN-WIN
ON CHOOSE OF Bn_Save1 IN FRAME MAIN-FRAME /* Save */
DO:
    ASSIGN Bn_Edit1:VISIBLE = TRUE
           Bn_Save1:VISIBLE = FALSE
           T-ALPINS1.InsDOB:SENSITIVE = FALSE
           T-ALPINS1.InsDOB:BGCOLOR = 7
           T-ALPINS1.InsDOB:FGCOLOR = 14.
    RUN GetAge (DATE(T-ALPINS1.InsDOB:SCREEN-VALUE), T-ALPINS1.InsAge, OUTPUT LL_Work).
    IF LL_Work THEN DO:
        ASSIGN T-ALPINS1.InsDOB.
        FIND ALPINS WHERE ALPINS.POL_SERNO = T-ALPINS1.POL_SERNO
                      AND ALPINS.PIN       = T-ALPINS1.PIN EXCLUSIVE-LOCK NO-ERROR.
        IF AVAIL ALPINS THEN ASSIGN ALPINS.InsDOB = T-ALPINS1.InsDOB.
        ELSE DO :
            MESSAGE "Insured record is locked!" VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
        END.
    END.
    ELSE ASSIGN T-ALPINS1.InsDOB:SCREEN-VALUE = STRING(T-ALPINS1.InsDOB,"99/99/9999").


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Save2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Save2 MAIN-WIN
ON CHOOSE OF Bn_Save2 IN FRAME MAIN-FRAME /* Save */
DO:
    ASSIGN Bn_Edit2:VISIBLE = TRUE
           Bn_Save2:VISIBLE = FALSE
           T-ALPINS2.InsDOB:SENSITIVE = FALSE
           T-ALPINS2.InsDOB:BGCOLOR = 7
           T-ALPINS2.InsDOB:FGCOLOR = 14.
    RUN GetAge (DATE(T-ALPINS2.InsDOB:SCREEN-VALUE), T-ALPINS2.InsAge, OUTPUT LL_Work).
    IF LL_Work THEN DO:
        ASSIGN T-ALPINS2.InsDOB.
        FIND ALPINS WHERE ALPINS.POL_SERNO = T-ALPINS2.POL_SERNO
                      AND ALPINS.PIN       = T-ALPINS2.PIN EXCLUSIVE-LOCK NO-ERROR.
        IF AVAIL ALPINS THEN ASSIGN ALPINS.InsDOB = T-ALPINS2.InsDOB.
        ELSE DO :
            MESSAGE "Insured record is locked!" VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
        END.
    END.
    ELSE ASSIGN T-ALPINS2.InsDOB:SCREEN-VALUE = STRING(T-ALPINS2.InsDOB,"99/99/9999").


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ALPINS1.Gender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPINS1.Gender MAIN-WIN
ON VALUE-CHANGED OF T-ALPINS1.Gender IN FRAME MAIN-FRAME
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ALPINS2.Gender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPINS2.Gender MAIN-WIN
ON VALUE-CHANGED OF T-ALPINS2.Gender IN FRAME MAIN-FRAME
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ALPINS2.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPINS2.PIN MAIN-WIN
ON HELP OF T-ALPINS2.PIN IN FRAME MAIN-FRAME /* Insured */
DO:
  &SCOPED-DEFINE DESC-FIELD         lc_insname2
  &SCOPED-DEFINE DISPLAY-MSG        yes
  &SCOPED-DEFINE NO-ASSIGN          yes
  {incl\PINhelp.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE NO-ASSIGN
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPINS2.PIN MAIN-WIN
ON LEAVE OF T-ALPINS2.PIN IN FRAME MAIN-FRAME /* Insured */
DO:
    DEF VAR LSAV AS INT NO-UNDO.
    ASSIGN LSAV = {&SELF-NAME}.
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}.
    IF {&self-name} <> 0 THEN DO:
        FIND PERSONS WHERE PERSONS.PIN = {&SELF-NAME} NO-LOCK NO-ERROR.
        IF NOT AVAILABLE persons THEN DO:
           APPLY "HELP" TO {&SELF-NAME}.
           RETURN NO-APPLY.
        END.
        ASSIGN LC_InsName2:SCREEN-VALUE = {incl\FullName.i}
               T-alpins2.Prof_Code:SENSITIVE = yes
               LC_InsName2.
        IF t-alpins1.pin = t-alpins2.pin THEN DO:
           MESSAGE "2nd Insured can not be same as the 1st insured".
           RETURN NO-APPLY.
        END.
        IF INDEX("MF",PERSONS.GENDER) = 0 THEN DO:
           MESSAGE "Invalid Person Gender type".
           RETURN NO-APPLY.
        END.
        ASSIGN ld_date = ?
               ld_date = DATE(PERSONS.DOB_Month, PERSONS.DOB_Day, PERSONS.DOB_Year) NO-ERROR.
        IF LD_DATE = ? THEN DO:
           MESSAGE "Invalid Date of birth ".
           RETURN NO-APPLY.
        END.
        ASSIGN T-alpins2.InsDOB      = LD_DATE
               T-alpins2.Gender      = PERSONS.Gender
               T-alpins2.Prof_Code   = (IF lsav <> {&SELF-NAME} THEN PERSONS.Prof_Code ELSE T-alpins2.Prof_Code).
        RUN lib\CMP-Age.p (T-ALPINS2.InsDob, T-POLCOM.Inception,T-SMAALP.AgeCompMthod,
                           OUTPUT LI_Age).
        ASSIGN LI_Age           = MAX(LI_Age,1)
               T-ALPINS2.InsAge = LI_AGE
               T-ALPINS2.trmAge = T-ALPINS2.InsAge + t-smaalp.cntrprd.
        FIND PROFESSION WHERE PROFESSION.Prof_Code = t-ALPINS2.Prof_code 
                      NO-LOCK NO-ERROR.
        IF AVAILABLE PROFESSION THEN DO:
           ASSIGN LC_Prof2 = PROFESSION.Prof_Desc.
        END.
        ELSE DO:
            MESSAGE "Attention Profession is not valid. ".
            ASSIGN LC_Prof2 = "".
        END.
    END.
    ELSE DO:
        ASSIGN T-alpins2.Prof_Code:SENSITIVE = NO
               T-alpins2.InsDOB      = ?
               T-alpins2.Gender      = "M"
               T-alpins2.Prof_Code   = 0
               T-ALPINS2.InsAge      = 0
               T-ALPINS2.trmAge      = 0
               LC_Prof2              = ""
               LC_InsName2           = "".
    END.
    DISPLAY {&list-2} WITH FRAME main-frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ALPINS1.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPINS1.PIN MAIN-WIN
ON HELP OF T-ALPINS1.PIN IN FRAME MAIN-FRAME /* Insured */
DO:
  &SCOPED-DEFINE DESC-FIELD         LC_InsName1
  &SCOPED-DEFINE DISPLAY-MSG        yes
  &SCOPED-DEFINE NO-ASSIGN          yes
  {incl\PINhelp.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE NO-ASSIGN
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPINS1.PIN MAIN-WIN
ON LEAVE OF T-ALPINS1.PIN IN FRAME MAIN-FRAME /* Insured */
DO:
    DEF VAR lsav AS INT NO-UNDO.
    ASSIGN lsav = {&SELF-NAME}.
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}.

    FIND PERSONS WHERE PERSONS.PIN = {&SELF-NAME} NO-LOCK NO-ERROR.
    IF NOT AVAILABLE persons THEN DO:
       APPLY "HELP" TO {&SELF-NAME}.
       RETURN NO-APPLY.
    END.
    ASSIGN LC_InsName1:SCREEN-VALUE = {incl\FullName.i}
           LC_InsName1.
    IF INDEX("MF",PERSONS.GENDER) = 0 THEN DO:
       MESSAGE "Invalid Person Gender type (# Male and Female)".
       RETURN NO-APPLY.
    END.
    ASSIGN ld_date = ?
           ld_date = DATE(PERSONS.DOB_Month, PERSONS.DOB_Day, PERSONS.DOB_Year) NO-ERROR.
    IF LD_DATE = ? THEN DO:
       MESSAGE "Invalid Date of birth (Empty) ".
       RETURN NO-APPLY.
    END.
    ASSIGN T-alpins1.InsDOB      = LD_DATE
           T-alpins1.Gender      = PERSONS.Gender
           T-alpins1.Prof_Code   = (IF lsav <> {&SELF-NAME} THEN PERSONS.Prof_Code ELSE T-alpins1.Prof_Code).

    RUN lib\CMP-Age.p (T-ALPINS1.InsDob, T-POLCOM.Inception,T-SMAALP.AgeCompMthod,
                       OUTPUT LI_Age).
    ASSIGN LI_Age           = MAX(LI_Age,1)
           T-ALPINS1.InsAge = LI_AGE
           T-ALPINS1.trmAge = T-ALPINS1.InsAge + t-smaalp.cntrprd.

    FIND PROFESSION WHERE PROFESSION.Prof_Code = t-ALPINS1.Prof_code 
                  NO-LOCK NO-ERROR.
    IF AVAILABLE PROFESSION THEN DO:
       ASSIGN LC_Prof1 = PROFESSION.Prof_Desc.
    END.
    ELSE DO:
        MESSAGE "Attention Profession is not valid. ".
        ASSIGN LC_Prof1 = "".
    END.
    

    IF t-stralp.prefixcode = "KMP" THEN DO:
        RUN Insur\Prod\Alp\GET_Info.p.
        IF RETURN-VALUE <> "" THEN DO: 
            MESSAGE RETURN-VALUE.
            RETURN NO-APPLY.
        END.
    END.
    DISPLAY {&list-5} WITH FRAME main-frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ALPINS2.Prof_code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPINS2.Prof_code MAIN-WIN
ON HELP OF T-ALPINS2.Prof_code IN FRAME MAIN-FRAME /* Profession */
DO:
  &SCOPED-DEFINE DESC-FIELD         LC_Prof2
  &SCOPED-DEFINE DISPLAY-MSG        yes
  {incl/fldhelp.i "help\Profess.w(True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPINS2.Prof_code MAIN-WIN
ON LEAVE OF T-ALPINS2.Prof_code IN FRAME MAIN-FRAME /* Profession */
DO:
  IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
  ASSIGN {&SELF-NAME}.
    FIND PROFESSION WHERE PROFESSION.Prof_Code = {&SELF-NAME} NO-LOCK NO-ERROR.
    IF AVAILABLE PROFESSION THEN DO:
        ASSIGN LC_Prof2:SCREEN-VALUE = PROFESSION.Prof_Desc.
    END.
    ELSE DO:
        APPLY "HELP" TO {&SELF-NAME}.
        RETURN NO-APPLY.
    END.
    IF {&SELF-NAME} = 0 THEN DO:
       MESSAGE "Invalid Profession Code".
       RETURN NO-APPLY.
    END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ALPINS1.Prof_code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPINS1.Prof_code MAIN-WIN
ON HELP OF T-ALPINS1.Prof_code IN FRAME MAIN-FRAME /* Profession */
DO:
  &SCOPED-DEFINE DESC-FIELD         LC_Prof1
  &SCOPED-DEFINE DISPLAY-MSG        yes
  {incl/fldhelp.i "help\Profess.w(True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPINS1.Prof_code MAIN-WIN
ON LEAVE OF T-ALPINS1.Prof_code IN FRAME MAIN-FRAME /* Profession */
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
  DISPLAY LC_InsName1 LC_Prof1 lc_insname2 LC_Prof2 TT_2INS-2 TT_2INS 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-ALPINS1 THEN 
    DISPLAY T-ALPINS1.PIN T-ALPINS1.Prof_code T-ALPINS1.Gender T-ALPINS1.InsDob 
          T-ALPINS1.InsAge T-ALPINS1.TrmAge 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-ALPINS2 THEN 
    DISPLAY T-ALPINS2.PIN T-ALPINS2.Prof_code T-ALPINS2.Gender T-ALPINS2.InsDob 
          T-ALPINS2.InsAge T-ALPINS2.TrmAge 
      WITH FRAME MAIN-FRAME.
  ENABLE T-ALPINS1.PIN T-ALPINS1.Prof_code T-ALPINS2.PIN T-ALPINS2.Prof_code 
         T-ALPINS1.Gender T-ALPINS2.Gender Bn_Edit1 Bn_Edit2 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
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
/*MESSAGE LD_InsDob LI_InsAge LI_NewAge T-SMAALP.Pol_year.*/
ASSIGN LI_NewAge = MAX (LI_NewAge,1).

IF LI_InsAge = LI_NewAge + (T-SMAALP.Pol_year - 1) THEN ASSIGN PL_Update = TRUE. 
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
    FIND FIRST T-STRALP NO-LOCK NO-ERROR.
    FIND FIRST t-polcom NO-LOCK NO-ERROR.
    FIND FIRST t-smaalp NO-LOCK NO-ERROR.
    FIND FIRST t-alpins1 SHARE-LOCK NO-WAIT NO-ERROR.
    FIND FIRST t-alpins2 SHARE-LOCK NO-WAIT NO-ERROR.

    assign lc_insname1    = ""
           lc_insname2    = ""
           LC_Prof1       = ""
           LC_Prof2       = "".
    
    RUN lib\CanDoIt.p  ("UWREQ-3RD-GROUP", T-POLCOM.Product, OUTPUT LL_3UWMember).


    IF AVAILABLE t-alpins1 THEN DO:
       FIND PERSONS WHERE PERSONS.PIN = T-alpins1.PIN NO-LOCK NO-ERROR.
       IF AVAILABLE PERSONS THEN DO:
          ASSIGN LC_InsName1 = {incl\FullName.i}.
       END.
       FIND PROFESSION WHERE PROFESSION.Prof_Code = t-ALPINS1.Prof_code 
                             NO-LOCK NO-ERROR.
       IF AVAILABLE PROFESSION THEN DO:
          ASSIGN LC_Prof1 = PROFESSION.Prof_Desc.
       END.
    END.
    IF AVAILABLE t-alpins2 THEN DO:
       FIND PERSONS WHERE PERSONS.PIN = T-alpins2.PIN NO-LOCK NO-ERROR.
       IF AVAILABLE PERSONS THEN DO:
          ASSIGN LC_InsName2 = {incl\FullName.i}.
       END.
       FIND PROFESSION WHERE PROFESSION.Prof_Code = t-ALPINS2.Prof_code 
                             NO-LOCK NO-ERROR.
       IF AVAILABLE PROFESSION THEN DO:
          ASSIGN LC_Prof2 = PROFESSION.Prof_Desc.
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
   IF NOT AVAILABLE t-alpins2 THEN DO:
      HIDE {&LIST-4}.
   END.
   IF P_ACTION = "VIEW" THEN DO:
      DISABLE ALL WITH FRAME MAIN-FRAME.
   END.

/*   IF P_ACTION = "VIEW" OR T-POLCOM.POLICY_SEQ <> 0 THEN DO:
      DISABLE ALL WITH FRAME MAIN-FRAME.
      IF P_ACTION <> "VIEW" THEN DO:
          ENABLE T-ALPINS1.PROF_CODE.
          IF AVAILABLE T-ALPINS2 AND T-ALPINS2.PIN <> 0 THEN
              ENABLE T-ALPINS2.PROF_CODE.
      END.
   END.*/
   IF T-POLCOM.Rec_Type = "1" AND INDEX("IA",T-POLCOM.Status_Code) > 0
       THEN ASSIGN Bn_Edit1:SENSITIVE = LL_3UWMember
                   Bn_Save1:SENSITIVE = LL_3UWMember
                   Bn_Edit2:SENSITIVE = LL_3UWMember AND (AVAILABLE T-ALPINS2 AND T-ALPINS2.PIN <> 0)
                   Bn_Save2:SENSITIVE = LL_3UWMember AND (AVAILABLE T-ALPINS2 AND T-ALPINS2.PIN <> 0).
       ELSE ASSIGN Bn_Edit1:SENSITIVE = FALSE
                   Bn_Save1:SENSITIVE = FALSE
                   Bn_Edit2:SENSITIVE = FALSE
                   Bn_Save2:SENSITIVE = FALSE.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

