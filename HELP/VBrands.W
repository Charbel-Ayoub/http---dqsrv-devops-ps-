&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\VBrands.w
  Description:  Help Vehicle Brands
   Parameters:  
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    VBRANDS
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    insur\prod\VBrands.w
&SCOPED-DEFINE MAIN-TABLE       VBRANDS
&SCOPED-DEFINE MAIN-KEY         VBRANDS.BrandName
&SCOPED-DEFINE MAIN-DESC        ""
&SCOPED-DEFINE WHERE-CLAUSE     WHERE VBRANDS.BrandName BEGINS cBegins
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False
/* &SCOPED-DEFINE NO-FIND-KEY      yes */

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW    AS LOG  INIT True  NO-UNDO.            /* DNC */
    DEF VAR P_RETURN AS CHAR INIT  "Honda Accord EX"  NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW    AS LOG.                   /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR.            /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES VBRANDS

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW VBRANDS.BrandName VBRANDS.BodyType ~
VBRANDS.HorsePower VBRANDS.NbrSeats VBRANDS.IsExcluded ~
VBRANDS.ExcludeOwnDamage VBRANDS.ExcludeTheft VBRANDS.ExcludeHoldUp ~
VBRANDS.Substandard 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH VBRANDS ~
      WHERE VBRANDS.BrandName BEGINS "" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW VBRANDS
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW VBRANDS


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help cBegins HELP-BRW 
&Scoped-Define DISPLAYED-OBJECTS FILL-IN-4 cBegins cLookingFor 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 FILL-IN-4 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_AddBrandName 
     LABEL "Add Brand Name..." 
     SIZE 23.8 BY 1
     FONT 4.

DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancl1_u":U
     IMAGE-DOWN FILE "icons/cancl1_d":U
     IMAGE-INSENSITIVE FILE "icons/cancl1_h":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Help DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_NEW 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "New Unit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE cBegins AS CHARACTER FORMAT "X(40)":U 
     LABEL "Starting with" 
     VIEW-AS FILL-IN 
     SIZE 49 BY 1.05
     BGCOLOR 15  NO-UNDO.

DEFINE VARIABLE cLookingFor AS CHARACTER FORMAT " X(256)":U 
     LABEL "Looking for" 
      VIEW-AS TEXT 
     SIZE 80.8 BY .81
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE FILL-IN-4 AS CHARACTER FORMAT "X(256)":U INITIAL " System Vehicle Brands" 
     VIEW-AS FILL-IN 
     SIZE 39 BY 1.24
     FGCOLOR 0 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      VBRANDS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      VBRANDS.BrandName COLUMN-LABEL "! Brand Name" FORMAT "X(50)"
            COLUMN-FONT 4
      VBRANDS.BodyType COLUMN-LABEL " Body Type" FORMAT "X(12)"
            COLUMN-FONT 4
      VBRANDS.HorsePower COLUMN-LABEL "Horse!Power" FORMAT ">>>>"
      VBRANDS.NbrSeats COLUMN-LABEL "Nbr!Seats" FORMAT ">>>"
      VBRANDS.IsExcluded COLUMN-LABEL "! Exl?" FORMAT " Yes/" LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      VBRANDS.ExcludeOwnDamage COLUMN-LABEL " Own!Dmg" FORMAT " Excl/"
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      VBRANDS.ExcludeTheft COLUMN-LABEL "! Theft" FORMAT " Excl/"
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      VBRANDS.ExcludeHoldUp COLUMN-LABEL " Hold!  Up" FORMAT " Excl/"
      VBRANDS.Substandard COLUMN-LABEL "Loading! Pct" FORMAT ">>9.99"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 119.6 BY 10.24
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.14 COL 1.6 HELP
          "Add a New User"
     B_OK AT ROW 1.14 COL 7.4 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.14 COL 12.8
     B_Help AT ROW 1.14 COL 115.8 HELP
          "Help"
     FILL-IN-4 AT ROW 1.24 COL 39.2 COLON-ALIGNED NO-LABEL
     cBegins AT ROW 2.71 COL 15 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     HELP-BRW AT ROW 3.95 COL 1.8 HELP
          "Available Branches"
     Bn_AddBrandName AT ROW 14.38 COL 97.6
     cLookingFor AT ROW 14.48 COL 13.8 COLON-ALIGNED
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1 SCROLLABLE 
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
  CREATE WINDOW HELP-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Help on Vehicle Brand Names"
         COLUMN             = 24.4
         ROW                = 4.19
         HEIGHT             = 16.1
         WIDTH              = 133.8
         MAX-HEIGHT         = 17.95
         MAX-WIDTH          = 133.8
         VIRTUAL-HEIGHT     = 17.95
         VIRTUAL-WIDTH      = 133.8
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = no.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW HELP-WIN
  NOT-VISIBLE,,RUN-PERSISTENT                                           */
/* SETTINGS FOR FRAME HELP-FRAME
   Size-to-Fit                                                          */
/* BROWSE-TAB HELP-BRW cBegins HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Bn_AddBrandName IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR FILL-IN cLookingFor IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FILL-IN-4 IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.VBRANDS"
     _Options          = "NO-LOCK"
     _Where[1]         = "VBRANDS.BrandName BEGINS """""
     _FldNameList[1]   > ims.VBRANDS.BrandName
"VBRANDS.BrandName" "! Brand Name" "X(50)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > ims.VBRANDS.BodyType
"VBRANDS.BodyType" " Body Type" "X(12)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.VBRANDS.HorsePower
"VBRANDS.HorsePower" "Horse!Power" ">>>>" "integer" ? ? ? ? ? ? no ?
     _FldNameList[4]   > ims.VBRANDS.NbrSeats
"VBRANDS.NbrSeats" "Nbr!Seats" ">>>" "integer" ? ? ? ? ? ? no ?
     _FldNameList[5]   > ims.VBRANDS.IsExcluded
"VBRANDS.IsExcluded" "! Exl?" " Yes/" "logical" ? ? ? 12 15 ? no ?
     _FldNameList[6]   > ims.VBRANDS.ExcludeOwnDamage
"VBRANDS.ExcludeOwnDamage" " Own!Dmg" " Excl/" "logical" ? ? ? 12 15 ? no ?
     _FldNameList[7]   > ims.VBRANDS.ExcludeTheft
"VBRANDS.ExcludeTheft" "! Theft" " Excl/" "logical" ? ? ? 12 15 ? no ?
     _FldNameList[8]   > ims.VBRANDS.ExcludeHoldUp
"VBRANDS.ExcludeHoldUp" " Hold!  Up" " Excl/" "logical" ? ? ? ? ? ? no ?
     _FldNameList[9]   > ims.VBRANDS.Substandard
"VBRANDS.Substandard" "Loading! Pct" ">>9.99" "decimal" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME HELP-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-FRAME HELP-WIN
ON END-ERROR OF FRAME HELP-FRAME
DO:
  HIDE FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_AddBrandName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_AddBrandName HELP-WIN
ON CHOOSE OF Bn_AddBrandName IN FRAME HELP-FRAME /* Add Brand Name... */
DO:
   RUN AddBrandName.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel HELP-WIN
ON CHOOSE OF B_Cancel IN FRAME HELP-FRAME /* Cancel */
DO:
  {help\FH-Cancl.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help HELP-WIN
ON CHOOSE OF B_Help IN FRAME HELP-FRAME /* Help */
DO:
  RUN help\AppHelp.p(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_NEW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_NEW HELP-WIN
ON CHOOSE OF B_NEW IN FRAME HELP-FRAME /* New Unit */
DO:
  {help\FH-New.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK HELP-WIN
ON CHOOSE OF B_OK IN FRAME HELP-FRAME /* Select */
DO:
  APPLY "DEFAULT-ACTION" TO HELP-BRW IN FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cBegins
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cBegins HELP-WIN
ON LEAVE OF cBegins IN FRAME HELP-FRAME /* Starting with */
DO:
   ASSIGN cBegins.
   OPEN QUERY HELP-BRW 
          FOR EACH VBRANDS {&WHERE-CLAUSE} NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cBegins HELP-WIN
ON RETURN OF cBegins IN FRAME HELP-FRAME /* Starting with */
DO:
   ASSIGN cBegins.
   OPEN QUERY HELP-BRW 
          FOR EACH VBRANDS {&WHERE-CLAUSE} NO-LOCK.
   APPLY "ENTRY" TO HELP-BRW.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HELP-BRW
&Scoped-define SELF-NAME HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON DEFAULT-ACTION OF HELP-BRW IN FRAME HELP-FRAME
OR ENTER OF HELP-BRW IN FRAME HELP-FRAME
DO:
  {help\FH-Deflt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON ENTRY OF HELP-BRW IN FRAME HELP-FRAME
DO:
  {help\FH-Entry.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
ASSIGN cLookingFor = P_RETURN
       
Bn_AddBrandName:SENSITIVE = (cLookingFor <> "")
       cBegins = ENTRY(1, P_RETURN, " ").
{help\FH-MainB.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddBrandName HELP-WIN 
PROCEDURE AddBrandName :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Create AS LOG NO-UNDO.
DO WITH FRAME HELP-FRAME:
   
IF CAN-FIND (VBRANDS WHERE VBRANDS.BrandName = cLookingFor NO-LOCK) THEN DO:
      MESSAGE "Vehicle Brand Name:" cLookingFor SKIP(1)
              "Already Exists on File!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "".
   END.
   LL_Create = no.
   MESSAGE "This will Add the Vehicle Brand Name:" SKIP(1)
           cLookingFor SKIP(1)
           "To the System List of Vehicle Brand Names." SKIP(1)
           "Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Adding a Vehicle Brand Name..."
    UPDATE LL_Create.
   IF NOT LL_Create THEN RETURN "".
   CREATE VBRANDS.
   ASSIGN VBRANDS.BrandName = cLookingFor
          cBegins = ENTRY(1, cLookingFor, " ").
   OPEN QUERY HELP-BRW 
          FOR EACH VBRANDS {&WHERE-CLAUSE} NO-LOCK.
   APPLY "ENTRY" TO HELP-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI HELP-WIN _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
  THEN DELETE WIDGET HELP-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI HELP-WIN _DEFAULT-ENABLE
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
  DISPLAY FILL-IN-4 cBegins cLookingFor 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help cBegins HELP-BRW 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


