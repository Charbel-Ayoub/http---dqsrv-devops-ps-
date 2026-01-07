&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-EQXPOSUR FOR EQXPOSUR.
DEFINE BUFFER B-LOCATION FOR LOCATION.
DEFINE BUFFER B-RIEQLIM FOR RIEQLIM.
DEFINE BUFFER B-RIPATH FOR RIPATH.
DEFINE TEMP-TABLE T-RIEQLIM NO-UNDO LIKE RIEQLIM.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: 
  Description: Dialog Box Template
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE-NAME      "EQLIMITS"

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF PARAMETER BUFFER RIPATH FOR RIPATH.
&ELSE
 FIND RIPATH WHERE RIPATH.Class_Code = "FAP"
               AND RIPATH.Path_Seq = 13 NO-LOCK NO-ERROR.
{incl\UIBisRUN.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LL_Edit     AS LOG  NO-UNDO.
DEF VAR LL_IsEmpty  AS LOG  NO-UNDO.
DEF VAR LC_CYShort  AS CHAR NO-UNDO.
DEF VAR cLocation AS CHAR NO-UNDO.
DEF VAR cLocDesc  AS CHAR NO-UNDO.
DEF VAR MAIN-REC AS RECID NO-UNDO.
DEF VAR dShield AS DEC NO-UNDO.
DEF VAR dRemaining AS DEC NO-UNDO.
DEF VAR dExcess AS DEC NO-UNDO.
DEF VAR cFocus AS CHAR NO-UNDO.
DEF VAR LL_Changed AS LOG  NO-UNDO.
DEF VAR cCountry AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME EXP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES EQXPOSUR B-LOCATION RIEQLIM LOCATION

/* Definitions for BROWSE EXP-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-EXP-BRW ~
EQXPOSUR.Loc_Code +  " - "  + B-LOCATION.Latin_Name EQXPOSUR.Exposure ~
EQXPOSUR.ShieldPct ROUND(EQXPOSUR.Exposure *  EQXPOSUR.ShieldPct  / 100,0) ~
EQXPOSUR.NbrRisks EQXPOSUR.WrittenSoFar EQXPOSUR.Remaining 
&Scoped-define ENABLED-FIELDS-IN-QUERY-EXP-BRW EQXPOSUR.ShieldPct 
&Scoped-define ENABLED-TABLES-IN-QUERY-EXP-BRW EQXPOSUR
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-EXP-BRW EQXPOSUR
&Scoped-define QUERY-STRING-EXP-BRW FOR EACH EQXPOSUR ~
      WHERE EQXPOSUR.Class_Code = RIPATH.Class_Code ~
 AND EQXPOSUR.Path_Seq = RIPATH.Path_Seq NO-LOCK, ~
      EACH B-LOCATION OF EQXPOSUR NO-LOCK
&Scoped-define OPEN-QUERY-EXP-BRW OPEN QUERY EXP-BRW FOR EACH EQXPOSUR ~
      WHERE EQXPOSUR.Class_Code = RIPATH.Class_Code ~
 AND EQXPOSUR.Path_Seq = RIPATH.Path_Seq NO-LOCK, ~
      EACH B-LOCATION OF EQXPOSUR NO-LOCK.
&Scoped-define TABLES-IN-QUERY-EXP-BRW EQXPOSUR B-LOCATION
&Scoped-define FIRST-TABLE-IN-QUERY-EXP-BRW EQXPOSUR
&Scoped-define SECOND-TABLE-IN-QUERY-EXP-BRW B-LOCATION


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
RIEQLIM.Loc_Code +  " - "  + LOCATION.Latin_Name RIEQLIM.EQLimit ~
RIEQLIM.ShieldPct 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW RIEQLIM.EQLimit ~
RIEQLIM.ShieldPct 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW RIEQLIM
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW RIEQLIM
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH RIEQLIM ~
      WHERE RIEQLIM.Class_Code = RIPATH.Class_Code ~
 AND RIEQLIM.Path_Seq = RIPATH.Path_Seq NO-LOCK, ~
      EACH LOCATION OF RIEQLIM NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH RIEQLIM ~
      WHERE RIEQLIM.Class_Code = RIPATH.Class_Code ~
 AND RIEQLIM.Path_Seq = RIPATH.Path_Seq NO-LOCK, ~
      EACH LOCATION OF RIEQLIM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW RIEQLIM LOCATION
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW RIEQLIM
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW LOCATION


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RB_EQLevel lUYBased B_Help B_Done MAIN-BRW ~
cEditor EXP-BRW 
&Scoped-Define DISPLAYED-FIELDS EQXPOSUR.FacNbrRisks EQXPOSUR.TTYNbrRisks ~
EQXPOSUR.FacShare EQXPOSUR.TreatyShare 
&Scoped-define DISPLAYED-TABLES EQXPOSUR
&Scoped-define FIRST-DISPLAYED-TABLE EQXPOSUR
&Scoped-Define DISPLAYED-OBJECTS RB_EQLevel LC_CYDesc lUYBased dTotalLimit ~
cRIPath cPathName dEffective iUYear dLastRan iNbrRisks dTotalWritten ~
dTotalRemaining cLocHdr 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-4 cLocHdr EQXPOSUR.FacNbrRisks EQXPOSUR.TTYNbrRisks ~
dFacNbrPct dTTYNbrPct EQXPOSUR.FacShare EQXPOSUR.TreatyShare dFacSharePct ~
dTTYSharePct 
&Scoped-define List-6 B_Add B_Edit B_Delete B_Print 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "Add" 
     SIZE 5.6 BY 1.24 TOOLTIP "Add a New Location"
     BGCOLOR 8 .

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "Delete" 
     SIZE 5.6 BY 1.24 TOOLTIP "Delete Location's Limit"
     BGCOLOR 8 .

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "Edit" 
     SIZE 5.6 BY 1.24 TOOLTIP "Edit Earthquake Limits"
     BGCOLOR 8 .

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "Help" 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save" 
     SIZE 5.6 BY 1.24 TOOLTIP "Save New Limits and Exit"
     BGCOLOR 8 .

DEFINE VARIABLE cEditor AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 51 BY 3.29
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cLocHdr AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 27.2 BY .62 NO-UNDO.

DEFINE VARIABLE cPathName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 75.4 BY .67
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cRIPath AS CHARACTER FORMAT " X(256)":U 
     LABEL "R/I Path" 
      VIEW-AS TEXT 
     SIZE 12 BY .67
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dEffective AS DATE FORMAT "99/99/9999":U 
     LABEL "Effective" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dFacNbrPct AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
     LABEL "% of Total #Risks" 
      VIEW-AS TEXT 
     SIZE 10.4 BY .67
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dFacSharePct AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
     LABEL "% of Total Sum at Risk" 
      VIEW-AS TEXT 
     SIZE 10.4 BY .67
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dLastRan AS DATE FORMAT "99/99/9999":U 
     LABEL "Last Date Checked" 
      VIEW-AS TEXT 
     SIZE 20.8 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE dTotalLimit AS DECIMAL FORMAT " >>>,>>>,>>>,>>9":U INITIAL 0 
     LABEL "R/I Path Limit" 
     VIEW-AS FILL-IN 
     SIZE 25.4 BY 1
     BGCOLOR 15 FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE dTotalRemaining AS DECIMAL FORMAT " >>>,>>>,>>>,>>9":U INITIAL 0 
     LABEL "Remaining Country Wide" 
      VIEW-AS TEXT 
     SIZE 20.8 BY .67
     BGCOLOR 12 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE dTotalWritten AS DECIMAL FORMAT " >>>,>>>,>>>,>>9":U INITIAL 0 
     LABEL "USD" 
      VIEW-AS TEXT 
     SIZE 20.8 BY .67
     BGCOLOR 1 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE dTTYNbrPct AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 10.4 BY .67
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dTTYSharePct AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 10.4 BY .67
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE iNbrRisks AS DECIMAL FORMAT " >>>,>>>,>>9":U INITIAL 0 
     LABEL "#Risks" 
      VIEW-AS TEXT 
     SIZE 20.8 BY .67
     BGCOLOR 1 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE iUYear AS INTEGER FORMAT " 9999":U INITIAL 0 
     LABEL "U/Year" 
      VIEW-AS TEXT 
     SIZE 6.2 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_CYDesc AS CHARACTER FORMAT " X(256)":U 
     LABEL "Earthquake Limits in" 
     VIEW-AS FILL-IN 
     SIZE 25.4 BY 1
     BGCOLOR 1 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE VARIABLE RB_EQLevel AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Country Wide", "0":U,
"Mouhafazat", "1":U,
"Caza", "2":U,
"Region", "3":U
     SIZE 16.8 BY 3.33 TOOLTIP "Earthquake Control Level"
     FGCOLOR 1 .

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 51.4 BY 1.52.

DEFINE RECTANGLE RECT-146
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19.8 BY 3.86.

DEFINE RECTANGLE RECT-147
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 99.4 BY 1.52.

DEFINE RECTANGLE RECT-148
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 51.4 BY 3.33.

DEFINE RECTANGLE RECT-149
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 82 BY 4.05.

DEFINE RECTANGLE RECT-150
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 58.8 BY 4.05.

DEFINE VARIABLE lUYBased AS LOGICAL INITIAL no 
     LABEL "U/Y Based" 
     VIEW-AS TOGGLE-BOX
     SIZE 14.6 BY .62
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY EXP-BRW FOR 
      EQXPOSUR, 
      B-LOCATION SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      RIEQLIM, 
      LOCATION SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE EXP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS EXP-BRW MAIN-FRAME _STRUCTURED
  QUERY EXP-BRW NO-LOCK DISPLAY
      EQXPOSUR.Loc_Code +  " - "  + B-LOCATION.Latin_Name COLUMN-LABEL " Exposure / Location! at Last date Checked" FORMAT "X(31)":U
            WIDTH 29 COLUMN-FONT 4 LABEL-FGCOLOR 14 LABEL-BGCOLOR 0
      EQXPOSUR.Exposure COLUMN-LABEL "R/I Path !Exposure Limit" FORMAT ">>>,>>>,>>>,>>9":U
            WIDTH 17.2 COLUMN-FGCOLOR 1 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      EQXPOSUR.ShieldPct COLUMN-LABEL " Shield!%" FORMAT ">>9 %":U
            WIDTH 7
      ROUND(EQXPOSUR.Exposure *  EQXPOSUR.ShieldPct  / 100,0) COLUMN-LABEL " R/I Path!Shield Limit" FORMAT ">>>,>>>,>>>,>>9":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      EQXPOSUR.NbrRisks FORMAT ">>>,>>9":U COLUMN-FGCOLOR 1 LABEL-FGCOLOR 14 LABEL-BGCOLOR 1
      EQXPOSUR.WrittenSoFar COLUMN-LABEL "Written since!last Check" FORMAT ">>>,>>>,>>>,>>9":U
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 14 LABEL-BGCOLOR 1
      EQXPOSUR.Remaining COLUMN-LABEL "Remaining!Sum at Risk" FORMAT ">>>,>>>,>>>,>>9":U
            WIDTH 16.6 COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
  ENABLE
      EQXPOSUR.ShieldPct
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 118 BY 7.62
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .67 EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      RIEQLIM.Loc_Code +  " - "  + LOCATION.Latin_Name COLUMN-LABEL "L o c a t i o n" FORMAT "X(31)":U
            COLUMN-FONT 4
      RIEQLIM.EQLimit COLUMN-LABEL " Earthquake Limit" FORMAT ">>>,>>>,>>>,>>9":U
            WIDTH 19.8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      RIEQLIM.ShieldPct COLUMN-LABEL " Shield%" FORMAT ">>9 %":U
            WIDTH 9.2 COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 1
  ENABLE
      RIEQLIM.EQLimit
      RIEQLIM.ShieldPct
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 66 BY 7
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .67 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     RB_EQLevel AT ROW 1.76 COL 4.4 HELP
          "Location Level for Eathquake Limits and Control" NO-LABEL
     LC_CYDesc AT ROW 2.33 COL 41.8 COLON-ALIGNED
     lUYBased AT ROW 2.62 COL 80
     B_Add AT ROW 3.91 COL 70.4
     B_Edit AT ROW 3.91 COL 76.2
     B_Delete AT ROW 3.91 COL 82
     B_Save AT ROW 3.91 COL 97.8
     B_Print AT ROW 3.91 COL 103.6
     B_Help AT ROW 3.91 COL 109.4
     B_Done AT ROW 3.91 COL 114.8
     dTotalLimit AT ROW 4 COL 41.8 COLON-ALIGNED
     MAIN-BRW AT ROW 5.38 COL 3.2
     cEditor AT ROW 9.1 COL 70 NO-LABEL
     EXP-BRW AT ROW 12.52 COL 3.2
     cRIPath AT ROW 1.24 COL 30 COLON-ALIGNED
     cPathName AT ROW 1.24 COL 43.2 COLON-ALIGNED NO-LABEL
     dEffective AT ROW 1.95 COL 104.6 COLON-ALIGNED
     iUYear AT ROW 2.62 COL 104.6 COLON-ALIGNED
     dLastRan AT ROW 5.81 COL 97.6 COLON-ALIGNED
     iNbrRisks AT ROW 6.52 COL 97.6 COLON-ALIGNED
     dTotalWritten AT ROW 7.29 COL 97.6 COLON-ALIGNED
     dTotalRemaining AT ROW 8.05 COL 97.6 COLON-ALIGNED
     cLocHdr AT ROW 20.24 COL 39.4 COLON-ALIGNED NO-LABEL
     EQXPOSUR.FacNbrRisks AT ROW 21.05 COL 74.4 COLON-ALIGNED
          LABEL "#Risks" FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 17.4 BY .67
          FGCOLOR 1 FONT 8
     EQXPOSUR.TTYNbrRisks AT ROW 21.05 COL 97.6 COLON-ALIGNED NO-LABEL FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 17.4 BY .67
          FGCOLOR 1 FONT 8
     dFacNbrPct AT ROW 21.81 COL 74.4 COLON-ALIGNED
     dTTYNbrPct AT ROW 21.81 COL 97.6 COLON-ALIGNED NO-LABEL
     EQXPOSUR.FacShare AT ROW 22.86 COL 74.4 COLON-ALIGNED
          LABEL "Sum at Risk Share" FORMAT " >>>,>>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 20.8 BY .67
          FGCOLOR 1 FONT 8
     EQXPOSUR.TreatyShare AT ROW 22.86 COL 97.6 COLON-ALIGNED NO-LABEL FORMAT " >>>,>>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 20.8 BY .67
          FGCOLOR 1 FONT 8
     dFacSharePct AT ROW 23.62 COL 74.4 COLON-ALIGNED
     dTTYSharePct AT ROW 23.62 COL 97.6 COLON-ALIGNED NO-LABEL
     RECT-145 AT ROW 3.76 COL 69.6
     RECT-149 AT ROW 20.52 COL 39.2
     RECT-148 AT ROW 5.62 COL 69.8
     RECT-150 AT ROW 20.52 COL 39.2
     RECT-146 AT ROW 1.43 COL 2.4
     RECT-147 AT ROW 3.76 COL 21.8
     " R/I Path (Treaty)" VIEW-AS TEXT
          SIZE 17.6 BY .62 AT ROW 20.24 COL 98.8
     " Control Level" VIEW-AS TEXT
          SIZE 14.2 BY .62 AT ROW 1.1 COL 3.6
     " Facultative" VIEW-AS TEXT
          SIZE 12.2 BY .62 AT ROW 20.24 COL 75.4
     " Country Wide" VIEW-AS TEXT
          SIZE 14.2 BY .62 AT ROW 3.48 COL 23.2
     " Written" VIEW-AS TEXT
          SIZE 8.4 BY .62 AT ROW 5.29 COL 71
     SPACE(42.39) SKIP(18.89)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "R/I Path Earthquake Limits by Region".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-EQXPOSUR B "?" ? ims EQXPOSUR
      TABLE: B-LOCATION B "?" ? ims LOCATION
      TABLE: B-RIEQLIM B "?" ? ims RIEQLIM
      TABLE: B-RIPATH B "?" ? ims RIPATH
      TABLE: T-RIEQLIM T "?" NO-UNDO ims RIEQLIM
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW dTotalLimit MAIN-FRAME */
/* BROWSE-TAB EXP-BRW cEditor MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "EQLIMITS-MAIN".

/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR cEditor IN FRAME MAIN-FRAME
   NO-DISPLAY                                                           */
ASSIGN 
       cEditor:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       cEditor:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cLocHdr IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN cPathName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cRIPath IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN dEffective IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN dFacNbrPct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       dFacNbrPct:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN dFacSharePct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       dFacSharePct:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN dLastRan IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN dTotalLimit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN dTotalRemaining IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN dTotalWritten IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN dTTYNbrPct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       dTTYNbrPct:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN dTTYSharePct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       dTTYSharePct:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN EQXPOSUR.FacNbrRisks IN FRAME MAIN-FRAME
   NO-ENABLE 4 EXP-LABEL EXP-FORMAT                                     */
ASSIGN 
       EQXPOSUR.FacNbrRisks:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN EQXPOSUR.FacShare IN FRAME MAIN-FRAME
   NO-ENABLE 4 EXP-LABEL EXP-FORMAT                                     */
ASSIGN 
       EQXPOSUR.FacShare:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN iNbrRisks IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN iUYear IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CYDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-146 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-147 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-148 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-149 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-150 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN EQXPOSUR.TreatyShare IN FRAME MAIN-FRAME
   NO-ENABLE 4 EXP-FORMAT                                               */
ASSIGN 
       EQXPOSUR.TreatyShare:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN EQXPOSUR.TTYNbrRisks IN FRAME MAIN-FRAME
   NO-ENABLE 4 EXP-FORMAT                                               */
ASSIGN 
       EQXPOSUR.TTYNbrRisks:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE EXP-BRW
/* Query rebuild information for BROWSE EXP-BRW
     _TblList          = "ims.EQXPOSUR,ims.B-LOCATION OF ims.EQXPOSUR"
     _Options          = "NO-LOCK"
     _Where[1]         = "EQXPOSUR.Class_Code = RIPATH.Class_Code
 AND EQXPOSUR.Path_Seq = RIPATH.Path_Seq"
     _FldNameList[1]   > "_<CALC>"
"EQXPOSUR.Loc_Code +  "" - ""  + B-LOCATION.Latin_Name" " Exposure / Location! at Last date Checked" "X(31)" ? ? ? 4 0 14 ? no ? no no "29" yes no no "U" "" ""
     _FldNameList[2]   > ims.EQXPOSUR.Exposure
"EQXPOSUR.Exposure" "R/I Path !Exposure Limit" ? "decimal" ? 1 ? 15 1 ? no ? no no "17.2" yes no no "U" "" ""
     _FldNameList[3]   > ims.EQXPOSUR.ShieldPct
"EQXPOSUR.ShieldPct" " Shield!%" ? "integer" ? ? ? ? ? ? yes ? no no "7" yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"ROUND(EQXPOSUR.Exposure *  EQXPOSUR.ShieldPct  / 100,0)" " R/I Path!Shield Limit" ">>>,>>>,>>>,>>9" ? 15 12 ? 15 12 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.EQXPOSUR.NbrRisks
"EQXPOSUR.NbrRisks" ? ">>>,>>9" "integer" ? 1 ? 1 14 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.EQXPOSUR.WrittenSoFar
"EQXPOSUR.WrittenSoFar" "Written since!last Check" ? "decimal" ? 4 ? 1 14 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.EQXPOSUR.Remaining
"EQXPOSUR.Remaining" "Remaining!Sum at Risk" ? "decimal" ? 9 ? 9 15 ? no ? no no "16.6" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE EXP-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.RIEQLIM,ims.LOCATION OF ims.RIEQLIM"
     _Options          = "NO-LOCK"
     _Where[1]         = "RIEQLIM.Class_Code = RIPATH.Class_Code
 AND RIEQLIM.Path_Seq = RIPATH.Path_Seq"
     _FldNameList[1]   > "_<CALC>"
"RIEQLIM.Loc_Code +  "" - ""  + LOCATION.Latin_Name" "L o c a t i o n" "X(31)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.RIEQLIM.EQLimit
"RIEQLIM.EQLimit" " Earthquake Limit" ? "decimal" ? ? ? 12 15 ? yes ? no no "19.8" yes no no "U" "" ""
     _FldNameList[3]   > ims.RIEQLIM.ShieldPct
"RIEQLIM.ShieldPct" " Shield%" ? "integer" ? 9 ? 1 15 ? yes ? no no "9.2" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* R/I Path Earthquake Limits by Region */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* R/I Path Earthquake Limits by Region */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-FRAME
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   IF RB_EQLevel = "0" THEN DO:
      MESSAGE "Treaty Control Level is Country Wide, therefore" SKIP(1)
              "there is No Need to Add any more Locations!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN NO-APPLY.
   END.
   ELSE DO:
      RUN AddLocation.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-FRAME
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   RUN DeleteLocation.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF LL_Changed THEN DO:
      LL_Work = ?.
      MESSAGE "Eartquake Limits were Changed but NOT SAVED!" SKIP(1)
              "   Would you like to SAVE Changes Now?" SKIP(1)
              " (Answering NO will Loose your Changes)" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
        TITLE "Save Changes?"
       UPDATE LL_Work.
      IF LL_Work = ? THEN RETURN NO-APPLY.
      IF NOT LL_Work THEN DO:
         RUN RollBackChanges.
         IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-FRAME
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   RUN SetEditOn.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-FRAME
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
   RUN CallHelp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print MAIN-FRAME
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN PrintLimits.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-FRAME
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN ValidateLimits.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN LL_Changed = no.
   APPLY "CHOOSE" TO B_Done.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME EXP-BRW
&Scoped-define SELF-NAME EXP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL EXP-BRW MAIN-FRAME
ON ENTRY OF EXP-BRW IN FRAME MAIN-FRAME
DO:
   cFocus = "C".
   RUN OVC-EXP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL EXP-BRW MAIN-FRAME
ON VALUE-CHANGED OF EXP-BRW IN FRAME MAIN-FRAME
DO:
    RUN OVC-EXP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME lUYBased
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL lUYBased MAIN-FRAME
ON VALUE-CHANGED OF lUYBased IN FRAME MAIN-FRAME /* U/Y Based */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE THEN APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   cFocus = "M".
   RUN OVC-MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE THEN APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ROW-LEAVE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF LL_Edit THEN RUN ComputeTotalLimit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
    RUN OVC-MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_EQLevel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_EQLevel MAIN-FRAME
ON VALUE-CHANGED OF RB_EQLevel IN FRAME MAIN-FRAME
DO:
   IF NOT LL_IsEmpty THEN DO:
      IF LL_Edit THEN DO:
          MESSAGE "Earthquake Limits /Locations Already Exist!" SKIP(1)
                  "The Current Control Level Cannot be Changed" SKIP(1)
                  "Unless You Delete ALL Existing Limits." SKIP(1)
             VIEW-AS ALERT-BOX WARNING.
      END.
      {incl\NoChgRB.i}
   END.
   ELSE DO:
     ASSIGN RB_EQLevel.
     IF RB_EQLevel <> RIPATH.EQLevel THEN DO:
        FIND B-RIPATH WHERE RECID(B-RIPATH) = RECID(RIPATH) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE B-RIPATH THEN DO:
           MESSAGE "R/I Path is Locked by another User," SKIP
                   "Please try sometimes Later." SKIP(1)
              VIEW-AS ALERT-BOX INFORMATION.
           RB_EQLevel = RIPATH.EQLevel.
           IF RB_EQLevel= "" THEN RB_EQLevel = "0".
           DISPLAY RB_EQLevel WITH FRAME MAIN-FRAME.
           RETURN NO-APPLY.     
        END.
        ASSIGN RIPATH.EQLevel = RB_EQLevel.
        IF RB_EQLevel = "0" THEN DO:
           CREATE RIEQLIM.
           ASSIGN RIEQLIM.Class_Code = RIPATH.Class_Code
                  RIEQLIM.Path_Seq = RIPATH.Path_Seq
                  RIEQLIM.Loc_Code = "0000" + cCountry
                  RIEQLIM.EQLimit = 0
                  RIEQLIM.ShieldPct = 100.
           RUN OpenQuery.
        END.
        FIND B-RIPATH WHERE RECID(B-RIPATH) = RECID(RIPATH) NO-LOCK NO-ERROR.
     END.
     IF RB_EQLevel = "0" THEN
        APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME EXP-BRW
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
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   RUN lib\CanDoIt.p ({&MODULE-NAME}, "CheckLimits", OUTPUT LL_Work).
   ASSIGN RIEQLIM.EQLimit:READ-ONLY IN BROWSE MAIN-BRW = yes
          RIEQLIM.ShieldPct:READ-ONLY IN BROWSE MAIN-BRW = yes
          EQXPOSUR.ShieldPct:READ-ONLY IN BROWSE EXP-BRW = yes
          dTotalWritten:LABEL = "Total Treaty Share /" + LC_CYShort.
   RUN OpenExpQuery.
   RUN ComputeTotalLimit.
   MAIN-BRW:SET-REPOSITIONED-ROW(4, "CONDITIONAL").
   EXP-BRW:SET-REPOSITIONED-ROW(4, "CONDITIONAL").
   APPLY "ENTRY" TO MAIN-BRW.
   WAIT-FOR CHOOSE OF B_Done.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddLocation MAIN-FRAME 
PROCEDURE AddLocation :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LR_AddRec AS RECID NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   LC_Work = "".
   RUN help\Location.w (no, "", INPUT-OUTPUT LC_Work).
   IF LC_Work = ? OR
      NUM-ENTRIES(LC_Work) <> 2 THEN RETURN "ERROR".
   ASSIGN cLocation = ENTRY(1,LC_Work)
          cLocDesc = ENTRY(2,LC_Work).
   IF SUBSTR(cLocation,1,1) = "0" THEN DO:
      MESSAGE "Earthquake Limits are defined ONLY for your Local Country!" SKIP(1)
              cLocDesc "is a Foreign Location. No Earthquake Limit can be Defined." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF LENGTH(TRIM(cLocation)) < INTEGER(RB_EQLevel) THEN DO:
      MESSAGE "The Selected Location:" cLocDesc SKIP
              "is WIDER than the Minimum Required Level!" SKIP(1)
              "Please Select a Location Equal to the Required Level." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF LENGTH(TRIM(cLocation)) > INTEGER(RB_EQLevel) THEN DO:
      cLocation = SUBSTR(cLocation,1,INTEGER(RB_EQLevel)).
      RUN lib\GetLoc.p (cLocation, no, OUTPUT cLocDesc).
   END.
   FIND B-RIEQLIM WHERE B-RIEQLIM.Class_Code = RIPATH.Class_Code
                    AND B-RIEQLIM.Path_Seq = RIPATH.Path_Seq
                    AND B-RIEQLIM.Loc_Code = cLocation NO-LOCK NO-ERROR.
   IF AVAILABLE B-RIEQLIM THEN DO:
      MESSAGE "The Selected Location:" cLocDesc
              "Already have a Defined Limit of:" TRIM(STRING(B-RIEQLIM.EQLimit,">>>,>>>,>>>,>>9")) LC_CYShort SKIP(1)
              "Please Edit Location Record to Change Limit" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   CREATE RIEQLIM.
   ASSIGN RIEQLIM.Class_Code = RIPATH.Class_Code
          RIEQLIM.Path_Seq = RIPATH.Path_Seq
          RIEQLIM.Loc_Code = cLocation
          RIEQLIM.EQLimit = 0
          RIEQLIM.ShieldPct = 100.
   LR_AddRec = RECID(RIEQLIM).
   IF RIEQLIM.EQLimit:READ-ONLY IN BROWSE MAIN-BRW THEN
      ASSIGN RIEQLIM.EQLimit:READ-ONLY IN BROWSE MAIN-BRW = no
             RIEQLIM.ShieldPct:READ-ONLY IN BROWSE MAIN-BRW = no
             B_Edit:SENSITIVE = no
             B_Save:SENSITIVE = yes
             LL_Changed = yes.   
   RUN OpenQuery.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
   REPOSITION MAIN-BRW TO RECID LR_AddRec.
   DISPLAY RIEQLIM.EQLimit WITH BROWSE MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallHelp MAIN-FRAME 
PROCEDURE CallHelp :
DO WITH FRAME MAIN-FRAME:
   IF SELF:PRIVATE-DATA = "NYD" THEN DO:
      MESSAGE "HELP IS NOT YET DEFINED!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "".
   END.
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
   APPLY "ENTRY" TO SELF.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeTotalLimit MAIN-FRAME 
PROCEDURE ComputeTotalLimit :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_IsEmpty = yes 
          dTotalLimit = 0.
   FOR EACH B-RIEQLIM WHERE B-RIEQLIM.Class_Code = RIPATH.Class_Code
                        AND B-RIEQLIM.Path_Seq = RIPATH.Path_Seq NO-LOCK:
       ASSIGN dTotalLimit = dTotalLimit + B-RIEQLIM.EQLimit
              LL_IsEmpty = no.
   END.
   dTotalRemaining = dTotalLimit - dTotalWritten.
   IF dTotalRemaining >= 0 THEN DO:
      ASSIGN dTotalRemaining:LABEL = "Remaining Country Wide"
             dTotalRemaining:BGCOLOR = 9.
   END.
   ELSE DO:
      ASSIGN dTotalRemaining = - dTotalRemaining
             dTotalRemaining:LABEL = "EXCESS Country Wide"
             dTotalRemaining:BGCOLOR = 12.
   END.
   DISPLAY dTotalLimit dTotalRemaining.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteLocation MAIN-FRAME 
PROCEDURE DeleteLocation :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LR_NewRec AS RECID NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LR_NewRec = ?
          LL_Work = no.
   MESSAGE "This will Delete Limit of Location:" SKIP
           RIEQLIM.Loc_Code +  " - "  + LOCATION.Latin_Name SKIP(1)
           "Sure you want to Delete this Entry?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Deleting Location Limit?"
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "".
   GET NEXT MAIN-BRW.
   IF NOT AVAILABLE RIEQLIM THEN DO:
      GET LAST MAIN-BRW.
      GET PREV MAIN-BRW.
      IF AVAILABLE RIEQLIM THEN
         LR_NewRec = RECID(RIEQLIM).
   END.
   ELSE DO:
      LR_NewRec = RECID(RIEQLIM).
   END.
   FIND B-RIEQLIM WHERE RECID(B-RIEQLIM) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-RIEQLIM THEN DO:
      MESSAGE "Location Earthquake Limit Record is Currently Locked" SKIP
              "Another User, Please try sometimes later" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   DELETE B-RIEQLIM.
   ASSIGN RIEQLIM.EQLimit:READ-ONLY IN BROWSE MAIN-BRW = yes
          RIEQLIM.ShieldPct:READ-ONLY IN BROWSE MAIN-BRW = yes
          B_Edit:SENSITIVE = yes
          B_Save:SENSITIVE = yes
          LL_Changed = yes.
   RUN ComputeTotalLimit.
   RUN OpenQuery.
   IF LR_NewRec <> ? THEN DO:
      REPOSITION MAIN-BRW TO RECID LR_NewRec NO-ERROR.
   END.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME  _DEFAULT-ENABLE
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
  DISPLAY RB_EQLevel LC_CYDesc lUYBased dTotalLimit cRIPath cPathName dEffective 
          iUYear dLastRan iNbrRisks dTotalWritten dTotalRemaining cLocHdr 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE EQXPOSUR THEN 
    DISPLAY EQXPOSUR.FacNbrRisks EQXPOSUR.TTYNbrRisks EQXPOSUR.FacShare 
          EQXPOSUR.TreatyShare 
      WITH FRAME MAIN-FRAME.
  ENABLE RB_EQLevel lUYBased B_Help B_Done MAIN-BRW cEditor EXP-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenExpQuery MAIN-FRAME 
PROCEDURE OpenExpQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND FIRST EQXPOSUR WHERE EQXPOSUR.Class_Code = RIPATH.Class_Code
                         AND EQXPOSUR.Path_Seq = RIPATH.Path_Seq NO-LOCK NO-ERROR.
   ASSIGN iNbrRisks = 0
          dTotalWritten = 0
          dLastRan = (IF AVAILABLE EQXPOSUR
                         THEN EQXPOSUR.RunDate
                         ELSE ?).
   FOR EACH EQXPOSUR WHERE EQXPOSUR.Class_Code = RIPATH.Class_Code
                       AND EQXPOSUR.Path_Seq = RIPATH.Path_Seq NO-LOCK:
       ASSIGN iNbrRisks = iNbrRisks + EQXPOSUR.TTYNbrRisks  
              dTotalWritten = dTotalWritten + EQXPOSUR.TreatyShare.
   END.
   DISPLAY iNbrRisks dTotalWritten dLastRan.
   OPEN QUERY EXP-BRW
          FOR EACH EQXPOSUR WHERE EQXPOSUR.Class_Code = RIPATH.Class_Code
                              AND EQXPOSUR.Path_Seq = RIPATH.Path_Seq NO-LOCK,
              EACH B-LOCATION OF EQXPOSUR NO-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY MAIN-BRW
          FOR EACH RIEQLIM WHERE RIEQLIM.Class_Code = RIPATH.Class_Code
                             AND RIEQLIM.Path_Seq = RIPATH.Path_Seq NO-LOCK,
              EACH LOCATION OF RIEQLIM NO-LOCK.
   RUN ComputeTotalLimit.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-EXP-BRW MAIN-FRAME 
PROCEDURE OVC-EXP-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE EQXPOSUR THEN DO:
       cLocHdr = EQXPOSUR.Loc_Code +  " - "  + B-LOCATION.Latin_Name.
       IF EQXPOSUR.NbrRisks > 0 THEN DO:
          ASSIGN dFacNbrPct   = ROUND(EQXPOSUR.FacNbrRisks * 100 / EQXPOSUR.NbrRisks,2)
                 dFacSharePct = ROUND(EQXPOSUR.FacShare * 100 / EQXPOSUR.WrittenSoFar,2)
                 dTTYNbrPct   = ROUND(EQXPOSUR.TTYNbrRisks * 100 / EQXPOSUR.NbrRisks,2)
                 dTTYSharePct = ROUND(EQXPOSUR.TreatyShare * 100 / EQXPOSUR.WrittenSoFar,2).
          DISPLAY {&LIST-4} WITH FRAME MAIN-FRAME.
       END.
       ELSE DO:
          HIDE {&LIST-4} IN FRAME MAIN-FRAME.
       END.
       IF cFocus = "C" THEN DO:
          FIND B-RIEQLIM WHERE B-RIEQLIM.Class_Code = RIPATH.Class_Code
                           AND B-RIEQLIM.Path_Seq = RIPATH.Path_Seq
                           AND B-RIEQLIM.Loc_Code = EQXPOSUR.Loc_Code NO-LOCK NO-ERROR.
          IF AVAILABLE B-RIEQLIM THEN DO:
             REPOSITION MAIN-BRW TO RECID RECID(B-RIEQLIM) NO-ERROR.
          END.
       END.
    END.
    ELSE DO:
       HIDE {&LIST-4} IN FRAME MAIN-FRAME.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-MAIN-BRW MAIN-FRAME 
PROCEDURE OVC-MAIN-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE RIEQLIM THEN DO:
       MAIN-REC = RECID(RIEQLIM).
       IF LL_Edit THEN DO:
          ENABLE {&LIST-6} WITH FRAME MAIN-FRAME.
       END.
       ELSE DO:
          DISABLE {&LIST-6} WITH FRAME MAIN-FRAME.
       END.
       FIND B-EQXPOSUR WHERE B-EQXPOSUR.Class_Code = RIPATH.Class_Code
                         AND B-EQXPOSUR.Path_Seq = RIPATH.Path_Seq
                         AND B-EQXPOSUR.Loc_Code = RIEQLIM.Loc_Code NO-LOCK NO-ERROR.
       IF NOT AVAILABLE B-EQXPOSUR THEN DO:
          ASSIGN cEditor = " Current Portfolio Exposure Not Found, perhaps it is Not yet Computed!."
                 cEditor:VISIBLE = yes
                 cEditor:SCREEN-VALUE = cEditor
                 cEditor:BGCOLOR = 12
                 cEditor:FGCOLOR = 15.
          HIDE {&LIST-4} IN FRAME MAIN-FRAME.
       END.
       ELSE DO:
          ASSIGN dShield = ROUND(RIEQLIM.EQLimit * RIEQLIM.ShieldPct / 100, 0)
                 dRemaining = MAXIMUM(0,RIEQLIM.EQLimit - B-EQXPOSUR.TreatyShare).
          IF B-EQXPOSUR.WrittenSoFar > dShield THEN DO:
             ASSIGN dExcess = dShield - B-EQXPOSUR.TreatyShare
                    cEditor = " Current Remaining Limit: " + TRIM(STRING(dRemaining,">>>,>>>,>>>,>>9")) + " " + LC_CYShort + chr(10) + chr(10) +
                              " Location has Exceeded the Current Treaty:" + chr(10) + 
                              " - Shield Limit of: " +
                              TRIM(STRING(dShield,">>>,>>>,>>>,>>9")) + " " + LC_CYShort + chr(10) +
                              " - Excess over Sheild Limit: " + TRIM(STRING(ABSOLUTE(dExcess),">>>,>>>,>>>,>>9")) + " " + LC_CYShort
                    cEditor:VISIBLE = yes
                    cEditor:SCREEN-VALUE = cEditor
                    cEditor:BGCOLOR = 12
                    cEditor:FGCOLOR = 15.
          END.
          ELSE DO:
             IF B-EQXPOSUR.Exposure = RIEQLIM.EQLimit AND 
                B-EQXPOSUR.ShieldPct = RIEQLIM.ShieldPct THEN DO:
                ASSIGN cEditor = ""
                       cEditor:SCREEN-VALUE = cEditor
                       cEditor:VISIBLE = no.
             END.
             ELSE DO:
             ASSIGN dExcess = dShield - B-EQXPOSUR.WrittenSoFar
                    cEditor = " Current Remaining Limit: " + TRIM(STRING(dRemaining,">>>,>>>,>>>,>>9")) + " " + LC_CYShort + chr(10) + chr(10) +
                              " Limit &/or Shield% were Changed Since Last Check!"
                    cEditor:VISIBLE = yes
                    cEditor:SCREEN-VALUE = cEditor
                    cEditor:BGCOLOR = 9
                    cEditor:FGCOLOR = 15.
             END.
          END.
          REPOSITION EXP-BRW TO RECID RECID(B-EQXPOSUR).
          APPLY "VALUE-CHANGED" TO EXP-BRW.
       END.
    END.
    ELSE DO:
       DISABLE {&LIST-6} WITH FRAME MAIN-FRAME.
       B_Add:SENSITIVE = LL_Edit.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintLimits MAIN-FRAME 
PROCEDURE PrintLimits :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF cFocus = "M" THEN DO:
      ASSIGN MAIN-REC = RECID(RIEQLIM)
             MAIN-BRW:PRIVATE-DATA = "Earthquake Limits for R/I Path: " + cPathName + " - " + cRIPath +
                                     " Defined per: " + ENTRY(INTEGER(RB_EQLevel), "Mouhafazat,Caza,Region") +
                                     " (Country Wide Limit: " + dTotalLimit:SCREEN-VALUE + " " + LC_CYShort + ")".
      RUN util\BrwSend.w (MAIN-BRW:Handle).
      REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
    END.
    ELSE DO:
      ASSIGN MAIN-REC = RECID(EQXPOSUR)
             EXP-BRW:PRIVATE-DATA = "IN FORCE Earthquake Limits for R/I Path: " + cPathName + " - " + cRIPath +
                                     " Defined per: " + ENTRY(INTEGER(RB_EQLevel), "Mouhafazat,Caza,Region") +
                                     " (Country Wide Limit: " + dTotalLimit:SCREEN-VALUE + " " + LC_CYShort + ") " +
                                     "Written #Risks: " + iNbrRisks:SCREEN-VALUE + 
                                     " Total/" + LC_CYShort + ": " + dTotalWritten:SCREEN-VALUE + 
                                     " Last Date Ran: " + dLastRan:SCREEN-VALUE.
      RUN util\BrwSend.w (EXP-BRW:Handle).
      REPOSITION EXP-BRW TO RECID MAIN-REC NO-ERROR.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RollBackChanges MAIN-FRAME 
PROCEDURE RollBackChanges :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO TRANSACTION
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   FOR EACH RIEQLIM WHERE RIEQLIM.Class_Code = RIPATH.Class_Code
                      AND RIEQLIM.Path_Seq = RIPATH.Path_Seq:
       DELETE RIEQLIM.
   END.
   FOR EACH T-RIEQLIM NO-LOCK:
       CREATE RIEQLIM.
       BUFFER-COPY T-RIEQLIM
                TO   RIEQLIM.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetEditOn MAIN-FRAME 
PROCEDURE SetEditOn :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN RIEQLIM.EQLimit:READ-ONLY IN BROWSE MAIN-BRW = no
          RIEQLIM.ShieldPct:READ-ONLY IN BROWSE MAIN-BRW = no
          B_Edit:SENSITIVE = no
          B_Save:SENSITIVE = yes
          LL_Changed = yes.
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
DO WITH FRAME MAIN-FRAME:
   RUN lib\GetParam.p ("_SYSTEM.INI", "_INSTALLED-IN", OUTPUT cCountry).
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "System Country Code is Not Defined!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   RUN lib\CanDoIt.p ({&MODULE-NAME}, "View", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   RUN lib\CanDoIt.p ({&MODULE-NAME}, "Edit", OUTPUT LL_Edit).
   FIND CURRENCY WHERE CURRENCY.Cur_Code = RIPATH.Path_Cur NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN DO:
      MESSAGE "Could Not Find R/I Path Currency:" RIPATH.Path_Cur SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.

   ASSIGN LC_CYDesc  = CURRENCY.Cur_Desc
          LC_CYShort = CURRENCY.Cur_Short.

   /*** COMPANY SPECIFIC SETTINGS
   CASE GC_CoDir:
        WHEN "SNA"  THEN iCur = 3.
        WHEN "NISR" THEN iCur = 3.
               OTHERWISE iCur = 3.
   END CASE.
   ***/
   IF LL_Edit THEN DO:
      LL_Changed = no.
      FOR EACH RIEQLIM WHERE RIEQLIM.Class_Code = RIPATH.Class_Code
                         AND RIEQLIM.Path_Seq = RIPATH.Path_Seq NO-LOCK:
          CREATE T-RIEQLIM.
          BUFFER-COPY   RIEQLIM
                   TO T-RIEQLIM.
      END.
   END.
   ASSIGN cPathName = RIPATH.RIPathName
          cRIPath = RIPATH.Class_Code + "-" + STRING(RIPATH.Path_Seq,"999")
          RB_EQLevel = RIPATH.EQLevel
          dEffective = RIPATH.Path_Date
          iUYear = RIPATH.Und_Year 
          lUYBased = RIPATH.UY_Based.
   IF RB_EQLevel= "" THEN RB_EQLevel = "1".
   RUN ComputeTotalLimit.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateLimits MAIN-FRAME 
PROCEDURE ValidateLimits :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iError AS INT INIT 0 NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   FOR EACH B-RIEQLIM WHERE B-RIEQLIM.Class_Code = RIPATH.Class_Code
                        AND B-RIEQLIM.Path_Seq = RIPATH.Path_Seq:
       IF B-RIEQLIM.EQLimit > 0 THEN DO:
          IF B-RIEQLIM.ShieldPct < 1 OR
             B-RIEQLIM.ShieldPct > 100 THEN DO:
             MESSAGE "Invalid Shield Pct:" STRING(B-RIEQLIM.ShieldPct,">>9 %") 
                     "for Location:" B-RIEQLIM.Loc_Code SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             iError = iError + 1.
          END.
       END.
       ELSE DO:
          IF B-RIEQLIM.ShieldPct <> 0 THEN DO:
             MESSAGE "Location:" B-RIEQLIM.Loc_Code "Have No Limit, with a Shield Pct:" STRING(B-RIEQLIM.ShieldPct,">>9 %") SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             iError = iError + 1.
          END.
       END.
   END.
   IF iError > 0 THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

