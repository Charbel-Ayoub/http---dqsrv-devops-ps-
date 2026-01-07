&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-PRODTRF FOR PRODTRF.
DEFINE TEMP-TABLE C-PRODTRF NO-UNDO LIKE PRODTRF.
DEFINE TEMP-TABLE S-PRODTRF LIKE PRODTRF.
DEFINE TEMP-TABLE T-CODES NO-UNDO LIKE CODES.
DEFINE TEMP-TABLE T-PRODTRF NO-UNDO LIKE PRODTRF.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\tech\RIMedPrem.w
  Description: R/I Path Medical Premium/Limits Tarif
------------------------------------------------------------------------*/
{incl\sysvar.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF PARAMETER BUFFER RIPATH FOR RIPATH.
 DEF INPUT PARAMETER PI_GrpSerial AS INT NO-UNDO.
 DEF INPUT PARAMETER PC_Action AS CHAR NO-UNDO.
 DEF INPUT PARAMETER PC_TarifCode  AS CHAR NO-UNDO.
 DEF INPUT PARAMETER PC_TarifName  AS CHAR NO-UNDO.
&ELSE
 DEF VAR PI_GrpSerial AS INT INIT 201 NO-UNDO.
 DEF VAR PC_Action AS CHAR INIT "Edit" NO-UNDO.
 DEF VAR PC_TarifCode  AS CHAR INIT "" NO-UNDO.
 DEF VAR PC_TarifName  AS CHAR INIT "" NO-UNDO.
 FIND RIPATH WHERE RIPATH.Class_Code = "MED"
               AND RIPATH.Path_Seq = 3 NO-LOCK NO-ERROR.
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_ZValue                AS CHAR  NO-UNDO.
DEF VAR i                        AS INT   NO-UNDO.
DEF VAR j                        AS INT   NO-UNDO.
DEF VAR k                        AS INT   NO-UNDO.
DEF VAR LI_NbrCol                AS INT   NO-UNDO.
DEF VAR LC_LogMsg                AS CHAR  NO-UNDO.
DEF VAR LL_Logged                AS LOG   NO-UNDO.
DEF VAR LL_CanEdit               AS LOG   NO-UNDO.
DEF VAR LL_CanPrint              AS LOG   NO-UNDO.
DEF VAR LL_Work AS LOG NO-UNDO.
DEF VAR cTarif  AS CHAR NO-UNDO.
DEF VAR cRIKey  AS CHAR NO-UNDO.
DEF VAR cIPClassCodes  AS CHAR NO-UNDO.
DEF VAR cIPClassDesc   AS CHAR NO-UNDO.
DEF VAR nIPClasses     AS INT  NO-UNDO.
DEF VAR cOPClassCodes  AS CHAR NO-UNDO.
DEF VAR cOPClassDesc   AS CHAR NO-UNDO.
DEF VAR nOPClasses     AS INT  NO-UNDO.
DEF VAR nMinAge      AS INT  NO-UNDO.
DEF VAR nMaxAge      AS INT  NO-UNDO.
DEF VAR LL_Used      AS LOG  NO-UNDO.

DEF VAR iPathSeq     AS INT NO-UNDO.
DEF VAR cGroupID     AS CHAR NO-UNDO.

DEF VAR cByRelation   AS CHAR NO-UNDO.
DEF VAR LL_ByRelation AS LOG NO-UNDO.
DEF VAR cCover AS CHAR NO-UNDO.
DEF VAR cMainRIKey AS CHAR NO-UNDO.

DEF STREAM R-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-PRODTRF

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-PRODTRF.YValue T-PRODTRF.XValue[1] T-PRODTRF.XValue[6] T-PRODTRF.XValue[2] T-PRODTRF.XValue[7] T-PRODTRF.XValue[3] T-PRODTRF.XValue[8] T-PRODTRF.XValue[4] T-PRODTRF.XValue[9] T-PRODTRF.XValue[5] T-PRODTRF.XValue[10]   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-PRODTRF.XValue[1] ~
T-PRODTRF.XValue[6] ~
T-PRODTRF.XValue[2] ~
T-PRODTRF.XValue[7] ~
T-PRODTRF.XValue[3] ~
T-PRODTRF.XValue[8] ~
T-PRODTRF.XValue[4] ~
T-PRODTRF.XValue[9] ~
T-PRODTRF.XValue[5] ~
T-PRODTRF.XValue[10]   
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW T-PRODTRF
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-PRODTRF
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-PRODTRF WHERE T-PRODTRF.Product = cRIKey + PC_TarifCode + cByRelation                             AND T-PRODTRF.Str_No = iPathSeq                             AND T-PRODTRF.ZValue = cTarif NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME}        FOR EACH T-PRODTRF WHERE T-PRODTRF.Product = cRIKey + PC_TarifCode + cByRelation                             AND T-PRODTRF.Str_No = iPathSeq                             AND T-PRODTRF.ZValue = cTarif NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-PRODTRF
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-PRODTRF


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS RIPATH.Path_Date 
&Scoped-define ENABLED-TABLES RIPATH
&Scoped-define FIRST-ENABLED-TABLE RIPATH
&Scoped-Define ENABLED-OBJECTS B_Edit B_Load B_Print B_Done CB_Tarif ~
MAIN-BRW 
&Scoped-Define DISPLAYED-FIELDS RIPATH.RIPathName RIPATH.Path_Date 
&Scoped-define DISPLAYED-TABLES RIPATH
&Scoped-define FIRST-DISPLAYED-TABLE RIPATH
&Scoped-Define DISPLAYED-OBJECTS dXLRatio dXLComPct CB_Tarif cRIPath LC_Cur 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-6 dXLRatio dXLComPct 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-MAIN-BRW 
       MENU-ITEM m_CopyRow      LABEL "Copy Row"      
       RULE
       MENU-ITEM m_PasteRow     LABEL "Paste Row"     .


/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24 TOOLTIP "Close"
     BGCOLOR 8 .

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "Edit" 
     SIZE 5.6 BY 1.24 TOOLTIP "Edit Tarif"
     BGCOLOR 8 .

DEFINE BUTTON B_Load 
     IMAGE-UP FILE "icons\copy_u":U
     IMAGE-DOWN FILE "icons\copy_d":U
     IMAGE-INSENSITIVE FILE "icons\copy_h":U
     LABEL "Load" 
     SIZE 5.6 BY 1.24 TOOLTIP "Load from File"
     BGCOLOR 8 .

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24 TOOLTIP "Print Tarif"
     BGCOLOR 8 .

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save" 
     SIZE 5.6 BY 1.24 TOOLTIP "Save"
     BGCOLOR 8 .

DEFINE BUTTON B_Undo 
     IMAGE-UP FILE "icons\del-au":U
     IMAGE-DOWN FILE "icons\del-ad":U
     IMAGE-INSENSITIVE FILE "icons\del-ai":U
     LABEL "Undo Changes" 
     SIZE 5.6 BY 1.24 TOOLTIP "Undo Changes"
     BGCOLOR 8 .

DEFINE VARIABLE CB_Relation AS CHARACTER FORMAT "X(256)":U INITIAL "0 - Member" 
     LABEL "Relation" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "0 - Member","1 - Spouse","2 - Child","3 - Parent","4 - Others" 
     DROP-DOWN-LIST
     SIZE 23.6 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Tarif AS CHARACTER FORMAT "X(256)":U INITIAL "In-Patient Premiums" 
     LABEL "Table" 
     VIEW-AS COMBO-BOX INNER-LINES 2
     LIST-ITEMS "In-Patient Premiums","Out-Patient Premiums" 
     DROP-DOWN-LIST
     SIZE 30.6 BY 1 TOOLTIP "Select Tarif Table"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cGroupName AS CHARACTER FORMAT " X(256)":U 
     LABEL "Group" 
      VIEW-AS TEXT 
     SIZE 86.2 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cMedTarif AS CHARACTER FORMAT " X(256)":U 
     LABEL "Tarif" 
      VIEW-AS TEXT 
     SIZE 86.2 BY .62
     BGCOLOR 14 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cRIPath AS CHARACTER FORMAT " X(8)" 
     LABEL "R/I Path" 
      VIEW-AS TEXT 
     SIZE 12.8 BY .62
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE dXLComPct AS DECIMAL FORMAT ">9.99 %":U INITIAL 0 
     LABEL "Com" 
     VIEW-AS FILL-IN 
     SIZE 10 BY 1 TOOLTIP "R/I Commission"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE dXLRatio AS DECIMAL FORMAT ">9.99 %":U INITIAL 0 
     LABEL "X/L at" 
     VIEW-AS FILL-IN 
     SIZE 10 BY 1 TOOLTIP "R/I X/L Claim Ratio"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Cur AS CHARACTER FORMAT " X(256)":U 
     LABEL "C/Y" 
      VIEW-AS TEXT 
     SIZE 54.4 BY .62 TOOLTIP "Tarif Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-68
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 49.6 BY 1.57.

DEFINE VARIABLE LL_GroupTreaty AS LOGICAL INITIAL yes 
     LABEL "Group Treaty Rates" 
     VIEW-AS TOGGLE-BOX
     SIZE 30.6 BY .81
     FGCOLOR 9 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_SpecialAcceptance AS LOGICAL INITIAL yes 
     LABEL "Special Acceptance" 
     VIEW-AS TOGGLE-BOX
     SIZE 29.8 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-PRODTRF SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _FREEFORM
  QUERY MAIN-BRW DISPLAY
      T-PRODTRF.YValue COLUMN-LABEL " <=!Age" FORMAT "X(5)" COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 8 COLUMN-FONT 8
            LABEL-FGCOLOR 4 LABEL-BGCOLOR 15 LABEL-FONT 4
      T-PRODTRF.XValue[1] COLUMN-LABEL "Ambulatory!Co-Nil"
      T-PRODTRF.XValue[6] COLUMN-LABEL "Ambulatory!Co-NSSF"
      T-PRODTRF.XValue[2] COLUMN-LABEL "Ambulatory!Co-Nil"
      T-PRODTRF.XValue[7] COLUMN-LABEL "Ambulatory!Co-NSSF"
      T-PRODTRF.XValue[3] COLUMN-LABEL "Ambulatory!Co-Nil"
      T-PRODTRF.XValue[8] COLUMN-LABEL "Ambulatory!Co-NSSF"
      T-PRODTRF.XValue[4] COLUMN-LABEL "Ambulatory!Co-Nil"
      T-PRODTRF.XValue[9] COLUMN-LABEL "Ambulatory!Co-NSSF"
      T-PRODTRF.XValue[5] COLUMN-LABEL "Ambulatory!Co-Nil"
      T-PRODTRF.XValue[10] COLUMN-LABEL "Ambulatory!Co-NSSF"
  ENABLE
      T-PRODTRF.XValue[1]
      T-PRODTRF.XValue[6]
      T-PRODTRF.XValue[2]
      T-PRODTRF.XValue[7]
      T-PRODTRF.XValue[3]
      T-PRODTRF.XValue[8]
      T-PRODTRF.XValue[4]
      T-PRODTRF.XValue[9]
      T-PRODTRF.XValue[5]
      T-PRODTRF.XValue[10]
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 147.6 BY 18.86
         BGCOLOR 8 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Edit AT ROW 1.24 COL 100.4
     B_Load AT ROW 1.24 COL 107.2
     B_Undo AT ROW 1.24 COL 113.8
     B_Save AT ROW 1.24 COL 125.2
     B_Print AT ROW 1.24 COL 137.4
     B_Done AT ROW 1.24 COL 143
     dXLRatio AT ROW 2.91 COL 104.8 COLON-ALIGNED AUTO-RETURN 
     dXLComPct AT ROW 2.91 COL 123.6 COLON-ALIGNED AUTO-RETURN 
     CB_Tarif AT ROW 4.14 COL 5
     CB_Relation AT ROW 4.14 COL 123.6 COLON-ALIGNED
     LL_GroupTreaty AT ROW 4.24 COL 44.4
     LL_SpecialAcceptance AT ROW 4.24 COL 44.6
     MAIN-BRW AT ROW 5.33 COL 1.6
     cRIPath AT ROW 1.14 COL 10.4 COLON-ALIGNED
     RIPATH.RIPathName AT ROW 1.14 COL 23.8 COLON-ALIGNED NO-LABEL FORMAT " X(60)"
           VIEW-AS TEXT 
          SIZE 72.8 BY .62 TOOLTIP "Insurance Product"
          BGCOLOR 7 FGCOLOR 14 FONT 4
     LC_Cur AT ROW 1.81 COL 10.4 COLON-ALIGNED
     RIPATH.Path_Date AT ROW 1.81 COL 82.6 COLON-ALIGNED
          LABEL "Effective" FORMAT "99/99/9999"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "R/I Path Effective date"
          BGCOLOR 7 FGCOLOR 14 FONT 8
     cGroupName AT ROW 2.57 COL 10.4 COLON-ALIGNED
     cMedTarif AT ROW 3.33 COL 10.4 COLON-ALIGNED
     RECT-68 AT ROW 1.1 COL 99.6
     SPACE(0.99) SKIP(21.65)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "R/I Path Medical Premiums".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-PRODTRF B "?" ? ims PRODTRF
      TABLE: C-PRODTRF T "?" NO-UNDO ims PRODTRF
      TABLE: S-PRODTRF T "?" ? ims PRODTRF
      TABLE: T-CODES T "?" NO-UNDO ims CODES
      TABLE: T-PRODTRF T "?" NO-UNDO ims PRODTRF
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LL_SpecialAcceptance MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Undo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR COMBO-BOX CB_Relation IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       CB_Relation:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR COMBO-BOX CB_Tarif IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN cGroupName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cGroupName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cMedTarif IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cMedTarif:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cRIPath IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN dXLComPct IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN dXLRatio IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LC_Cur IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_GroupTreaty IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_GroupTreaty:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_SpecialAcceptance IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_SpecialAcceptance:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       MAIN-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-MAIN-BRW:HANDLE
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 1.

/* SETTINGS FOR FILL-IN RIPATH.Path_Date IN FRAME MAIN-FRAME
   EXP-LABEL EXP-FORMAT                                                 */
/* SETTINGS FOR RECTANGLE RECT-68 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPATH.RIPathName IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
       FOR EACH T-PRODTRF WHERE T-PRODTRF.Product = cRIKey + PC_TarifCode + cByRelation
                            AND T-PRODTRF.Str_No = iPathSeq
                            AND T-PRODTRF.ZValue = cTarif NO-LOCK.
     _END_FREEFORM
     _Where[1]         = "PRODTRF.Product = cRIKey
 AND PRODTRF.Str_No = RIPATH.Path_Seq
 AND PRODTRF.ZValue = cTarif"
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* R/I Path Medical Premiums */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* R/I Path Medical Premiums */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF B_Save:SENSITIVE THEN DO:
      LL_Work = no.
      MESSAGE "You did Not Save your Changes!" SKIP(1)
              "Still you wish to Exit without Saving?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Changes will be Lost!"
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-FRAME
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   ASSIGN T-PRODTRF.XValue[1]:READ-ONLY IN BROWSE MAIN-BRW = no
          T-PRODTRF.XValue[2]:READ-ONLY IN BROWSE MAIN-BRW = no
          T-PRODTRF.XValue[3]:READ-ONLY IN BROWSE MAIN-BRW = no
          T-PRODTRF.XValue[4]:READ-ONLY IN BROWSE MAIN-BRW = no
          T-PRODTRF.XValue[5]:READ-ONLY IN BROWSE MAIN-BRW = no
          dXLRatio:SENSITIVE = yes
          dXLComPct:SENSITIVE = yes
          B_Edit:SENSITIVE = no
          B_Save:SENSITIVE = yes
          B_Undo:SENSITIVE = yes.
   IF NOT LL_Logged THEN DO:
      ASSIGN LL_Logged = yes.
      /* RUN SysLog IN DQ-LIB1 (LC_LogMsg + " MODIFIED ***"). */
   END.
   IF cTarif = "I" THEN DO:
      ASSIGN T-PRODTRF.XValue[6]:READ-ONLY IN BROWSE MAIN-BRW = no
             T-PRODTRF.XValue[7]:READ-ONLY IN BROWSE MAIN-BRW = no
             T-PRODTRF.XValue[8]:READ-ONLY IN BROWSE MAIN-BRW = no
             T-PRODTRF.XValue[9]:READ-ONLY IN BROWSE MAIN-BRW = no
             T-PRODTRF.XValue[10]:READ-ONLY IN BROWSE MAIN-BRW = no.
   END.
   ELSE DO:
      ASSIGN T-PRODTRF.XValue[3]:READ-ONLY IN BROWSE MAIN-BRW = (ENTRY(3,cOPClassDesc) = "")
             T-PRODTRF.XValue[4]:READ-ONLY IN BROWSE MAIN-BRW = (ENTRY(3,cOPClassDesc) = "")
             T-PRODTRF.XValue[5]:READ-ONLY IN BROWSE MAIN-BRW = (ENTRY(3,cOPClassDesc) = "").
   END.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Load
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Load MAIN-FRAME
ON CHOOSE OF B_Load IN FRAME MAIN-FRAME /* Load */
DO:
   RUN LoadTarif.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print MAIN-FRAME
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN PrintTarif.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-FRAME
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN SaveTarif.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Undo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Undo MAIN-FRAME
ON CHOOSE OF B_Undo IN FRAME MAIN-FRAME /* Undo Changes */
DO:
   RUN UndoChanges.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Relation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Relation MAIN-FRAME
ON VALUE-CHANGED OF CB_Relation IN FRAME MAIN-FRAME /* Relation */
DO:
   IF B_Save:SENSITIVE THEN DO:
      LL_Work = no.
      MESSAGE "You did Not Save your Changes!" SKIP(1)
              "Still you wish to Exit without Saving?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Changes will be Lost!"
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
   ASSIGN CB_Relation
          cByRelation = SUBSTR(CB_Relation:SCREEN-VALUE,1,1).
   IF cByRelation = "" THEN DO:
      MESSAGE "Please Select a Valid Relation!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   cByRelation = (IF cByRelation = "0" THEN "" ELSE ("-" + cByRelation)).

   OPEN QUERY MAIN-BRW
          FOR EACH T-PRODTRF WHERE T-PRODTRF.Product = cRIKey + PC_TarifCode + cByRelation
                               AND T-PRODTRF.Str_No = iPathSeq
                               AND T-PRODTRF.ZValue = cTarif NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Tarif
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Tarif MAIN-FRAME
ON VALUE-CHANGED OF CB_Tarif IN FRAME MAIN-FRAME /* Table */
DO:
   ASSIGN CB_Tarif
          cTarif = SUBSTR(CB_Tarif:SCREEN-VALUE,1,1).
   RUN SetColumns.
   OPEN QUERY MAIN-BRW
          FOR EACH T-PRODTRF WHERE T-PRODTRF.Product = cRIKey + PC_TarifCode + cByRelation
                               AND T-PRODTRF.Str_No = iPathSeq
                               AND T-PRODTRF.ZValue = cTarif NO-LOCK.
   ASSIGN MAIN-BRW:TOOLTIP = CB_Tarif:SCREEN-VALUE.
   RUN DisableBrowse.
   B_Edit:SENSITIVE = LL_CanEdit.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dXLComPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dXLComPct MAIN-FRAME
ON LEAVE OF dXLComPct IN FRAME MAIN-FRAME /* Com */
DO:
   ASSIGN dXLComPct.
   IF dXLComPct <= 0 THEN DO:
      MESSAGE "Invalid X/L R/I Commission%"
         VIEW-AS ALERT-BOX ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dXLRatio
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dXLRatio MAIN-FRAME
ON LEAVE OF dXLRatio IN FRAME MAIN-FRAME /* X/L at */
DO:
   ASSIGN dXLRatio.
   IF dXLRatio <= 0 THEN DO:
      MESSAGE "Invalid X/L Ratio!"
         VIEW-AS ALERT-BOX ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_GroupTreaty
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_GroupTreaty MAIN-FRAME
ON VALUE-CHANGED OF LL_GroupTreaty IN FRAME MAIN-FRAME /* Group Treaty Rates */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_SpecialAcceptance
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SpecialAcceptance MAIN-FRAME
ON VALUE-CHANGED OF LL_SpecialAcceptance IN FRAME MAIN-FRAME /* Special Acceptance */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON END-ERROR OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RUN DisableBrowse.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON F4 OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF NOT LL_CanEdit THEN DO:
      MESSAGE "Applicable Only in Edit Mode!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN.
   END.
   FIND FIRST C-PRODTRF.
   IF C-PRODTRF.ZValue <> T-PRODTRF.ZValue THEN DO:
      MESSAGE "Cannot Paste between In and Out Tables!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   BUFFER-COPY C-PRODTRF
        EXCEPT C-PRODTRF.Product C-PRODTRF.Str_No C-PRODTRF.YValue C-PRODTRF.ZValue
            TO T-PRODTRF.
   DO WITH FRAME MAIN-FRAME:
      ASSIGN B_Save:SENSITIVE = yes
             B_Undo:SENSITIVE = yes.
      MAIN-BRW:REFRESH().
   END.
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


&Scoped-define SELF-NAME m_CopyRow
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_CopyRow MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_CopyRow /* Copy Row */
DO:
   IF NOT LL_CanEdit THEN DO:
      MESSAGE "Applicable Only in Edit Mode!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN.
   END.
   FIND FIRST C-PRODTRF.
   BUFFER-COPY T-PRODTRF
            TO C-PRODTRF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_PasteRow
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_PasteRow MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_PasteRow /* Paste Row */
DO:
   IF NOT LL_CanEdit THEN DO:
      MESSAGE "Applicable Only in Edit Mode!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN.
   END.
   FIND FIRST C-PRODTRF.
   IF C-PRODTRF.ZValue <> T-PRODTRF.ZValue THEN DO:
      MESSAGE "Cannot Paste between In and Out Tables!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   BUFFER-COPY C-PRODTRF
        EXCEPT C-PRODTRF.Product C-PRODTRF.Str_No C-PRODTRF.YValue C-PRODTRF.ZValue
            TO T-PRODTRF.
   DO WITH FRAME MAIN-FRAME:
      ASSIGN B_Save:SENSITIVE = yes
             B_Undo:SENSITIVE = yes.
      MAIN-BRW:REFRESH().
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   RUN SetFrame.
   APPLY "VALUE-CHANGED" TO CB_Tarif.
   IF LL_ByRelation THEN
      APPLY "VALUE-CHANGED" TO CB_Relation.
   WAIT-FOR CHOOSE OF B_Done.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckIfUsed MAIN-FRAME 
PROCEDURE CheckIfUsed :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Used = no
          LL_CanEdit = (PC_Action <> "View") AND ((NOT LL_Used) OR GL_Develop).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyTarif MAIN-FRAME 
PROCEDURE CopyTarif :
/*------------------------------------------------------------------------------
  Purpose:
------------------------------------------------------------------------------*/

/*
DEF VAR cList  AS CHAR NO-UNDO.
DEF VAR cTarif AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR nTarifs AS INT NO-UNDO.
DEF VAR cZValue AS CHAR NO-UNDO.
DEF VAR cTList AS CHAR NO-UNDO.
DEF VAR dFactor AS DEC DECIMALS 4 NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cTarif = CB_ZList:SCREEN-VALUE
          cTList = CB_ZList:LIST-ITEMS
          cList = "".
   IF INDEX(cTList, "|") > 0 THEN
      ASSIGN cTList = REPLACE(cTList, ",", " ").
             cTList = REPLACE(cTList, "|", ",").
   ASSIGN nTarifs = NUM-ENTRIES(cTList).
   DO i = 1 TO nTarifs:
      IF ENTRY(i,cTList) <> cTarif THEN
         cList = cList + "," + ENTRY(i,cTList).
   END.
   ASSIGN cList = SUBSTR(cList,2) 
          cTarif = ?.
   RUN util\InpSel.w ("Tarif", "Select Tarif to Copy From...",
                      cList, 
                      "Please Select the Tarif from which you wish to Copy the Premiums",
                      INPUT-OUTPUT cTarif).
   IF cTarif = ? THEN RETURN "ERROR".
   /* MESSAGE CB_ZList:LIST-ITEMS SKIP
           cTList SKIP
           "Passed List:" cList SKIP
           "#Tariffs:" nTarifs SKIP
           "Selected:" cTarif SKIP(1)
           "Codes:" PC_ZCodes. */
   ASSIGN CB_ZList
          i = LOOKUP(cTarif,CB_ZList:LIST-ITEMS, "|")
          cZValue = ENTRY(i, PC_ZCodes, "|")
          LL_Work = ?.
   MESSAGE "The" CAPS(cTarif) "Tarif" SKIP(1)
           "Will be Copied to:" SKIP(1)
           CAPS(CB_ZList:SCREEN-VALUE) SKIP(1)
           "Would you like to COPY it AS IS?" SKIP(1)
           "A NO Answer will Allow you to ASJUST" SKIP
           "the" cTarif "using a Multiplying Factor." SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
     TITLE "Copying Tarif..."
    UPDATE LL_Work.
   IF LL_Work = ? THEN RETURN "ERROR".
   dFactor = 1.
   IF NOT LL_Work THEN DO:
      RUN util\InpDec.w ("Multiply Premium by",
                         "Product Tariff Adjustment...",
                         ">9.9999",
                         "Enter the Multiplying Factor to use when Creating the: " +
                           CAPS(CB_ZList:SCREEN-VALUE) + " Tariff from the " + CAPS(cTarif) +
                           " Tariff",
                         INPUT-OUTPUT dFactor).
      IF dFactor = 0 THEN DO:
         MESSAGE "Tariff Adjustment Multiplying Factor Cannot be NIL!" SKIP(1)
                 "Operation was ABORTED" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   CLOSE QUERY MAIN-BRW.
   SESSION:SET-WAIT-STATE("GENERAL").
   FOR EACH B-PRODTRF WHERE B-PRODTRF.Product = PC_Product
                        AND B-PRODTRF.Str_No = PI_StrNo
                        AND B-PRODTRF.ZValue = (PC_TarifType + cZValue) NO-LOCK,
       EACH   PRODTRF WHERE   PRODTRF.Product = PC_Product
                        AND   PRODTRF.Str_No = PI_StrNo
                        AND   PRODTRF.ZValue = (PC_TarifType + LC_ZValue)
                        AND   PRODTRF.YValue = B-PRODTRF.YValue:
       DO i = 1 TO 20:
          ASSIGN PRODTRF.XValue[i] = B-PRODTRF.XValue[i] * dFactor.
       END.
   END.
   SESSION:SET-WAIT-STATE("").
   OPEN QUERY MAIN-BRW
          FOR EACH PRODTRF WHERE PRODTRF.Product = PC_Product
                             AND PRODTRF.Str_No = PI_StrNo
                             AND PRODTRF.ZValue = (PC_TarifType + LC_ZValue) NO-LOCK.
   DISPLAY MAIN-BRW.
   RUN DisableBrowse.
   B_Edit:SENSITIVE = LL_CanEdit.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateTarif MAIN-FRAME 
PROCEDURE CreateTarif :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i AS INT NO-UNDO.
DEF VAR k AS INT NO-UNDO.
DEF VAR j AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    ASSIGN dXLRatio = 0
           dXLComPct = 0.
    FIND PRODTRF WHERE PRODTRF.Product = cRIKey
                   AND PRODTRF.Str_No  = iPathSeq
                   AND PRODTRF.ZValue  = ""
                   AND PRODTRF.YValue  = "X/L" NO-LOCK NO-ERROR.
    IF AVAILABLE PRODTRF THEN DO:
       ASSIGN dXLRatio  = PRODTRF.XValue[1]
              dXLComPct = PRODTRF.XValue[2].
    END.
    DO k = 1 TO 2:
       cCover = ENTRY(k, "I,O").
       DO i = nMinAge TO nMaxAge:
          CREATE T-PRODTRF.
          ASSIGN T-PRODTRF.Product = cRIKey + PC_TarifCode + cByRelation
                 T-PRODTRF.Str_No  = iPathSeq
                 T-PRODTRF.ZValue  = cCover
                 T-PRODTRF.YValue  = STRING(i, "99").
          FIND PRODTRF OF T-PRODTRF NO-LOCK NO-ERROR.
          IF AVAILABLE PRODTRF THEN DO:
             DO j = 1 TO 20:
                T-PRODTRF.XValue [j] = PRODTRF.XValue[j].
             END.
          END.
          ELSE DO:
             IF PI_GrpSerial > 0 THEN DO:
                FIND PRODTRF WHERE PRODTRF.Product = cMainRIKey
                               AND PRODTRF.Str_No  = RIPATH.Path_Seq
                               AND PRODTRF.ZValue  = cCover
                               AND PRODTRF.YValue  = STRING(i, "99") NO-LOCK NO-ERROR.
                IF NOT AVAILABLE PRODTRF THEN DO:
                   MESSAGE "Could Not Find Main R/I Premium Table:" cMainRIKey SKIP(1)
                      VIEW-AS ALERT-BOX ERROR.
                   RETURN "NO-RIPREM".
                END.
                DO j = 1 TO 20:
                   T-PRODTRF.XValue [j] = PRODTRF.XValue[j].
                END.
             END.
          END.
       END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DisableBrowse MAIN-FRAME 
PROCEDURE DisableBrowse :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN T-PRODTRF.XValue[1]:READ-ONLY IN BROWSE MAIN-BRW = yes
          T-PRODTRF.XValue[2]:READ-ONLY IN BROWSE MAIN-BRW = yes
          T-PRODTRF.XValue[3]:READ-ONLY IN BROWSE MAIN-BRW = yes
          T-PRODTRF.XValue[4]:READ-ONLY IN BROWSE MAIN-BRW = yes
          T-PRODTRF.XValue[5]:READ-ONLY IN BROWSE MAIN-BRW = yes
          T-PRODTRF.XValue[6]:READ-ONLY IN BROWSE MAIN-BRW = yes
          T-PRODTRF.XValue[7]:READ-ONLY IN BROWSE MAIN-BRW = yes
          T-PRODTRF.XValue[8]:READ-ONLY IN BROWSE MAIN-BRW = yes
          T-PRODTRF.XValue[9]:READ-ONLY IN BROWSE MAIN-BRW = yes
          T-PRODTRF.XValue[10]:READ-ONLY IN BROWSE MAIN-BRW = yes
          dXLRatio:SENSITIVE = no
          dXLComPct:SENSITIVE = no.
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
  DISPLAY dXLRatio dXLComPct CB_Tarif cRIPath LC_Cur 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE RIPATH THEN 
    DISPLAY RIPATH.RIPathName RIPATH.Path_Date 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Edit B_Load B_Print B_Done CB_Tarif MAIN-BRW RIPATH.Path_Date 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetFileName MAIN-FRAME 
PROCEDURE GetFileName :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER pcFileName AS CHAR NO-UNDO.
DEF VAR OK_Pressed AS LOG        NO-UNDO.

DO:
   ASSIGN pcFileName = "".
   SYSTEM-DIALOG GET-FILE pcFileName
                 TITLE "Choose Text file to view"
                 FILTERS "Comma-Seperated  Values (*.csv)"  "*.csv"
                 DEFAULT-EXTENSION "*.csv"
                 MUST-EXIST
                 UPDATE OK_Pressed
              IN WINDOW ACTIVE-WINDOW.
   IF NOT OK_Pressed THEN RETURN "ERROR".
   ASSIGN pcFileName = LC(pcFileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadTarif MAIN-FRAME 
PROCEDURE LoadTarif :
/*------------------------------------------------------------------------------
  Purpose:     _SRIG-MED-003" 203 Z-VALUE "O" Y 42
------------------------------------------------------------------------------*/
DEF VAR cFileName  AS CHAR NO-UNDO.
DEF VAR iAge       AS INT  NO-UNDO.
DEF VAR dV1        AS DEC  NO-UNDO.
DEF VAR dV2        AS DEC  NO-UNDO.
DEF VAR dV3        AS DEC  NO-UNDO.
DEF VAR dV4        AS DEC  NO-UNDO.
DEF VAR dV5        AS DEC  NO-UNDO.
DEF VAR dV6        AS DEC  NO-UNDO.
DEF VAR dV7        AS DEC  NO-UNDO.
DEF VAR dV8        AS DEC  NO-UNDO.
DEF VAR dV9        AS DEC  NO-UNDO.
DEF VAR dV10       AS DEC  NO-UNDO.
DEF VAR cWork      AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN GetFileName (OUTPUT cFileName).
   IF RETURN-VALUE <> "" OR
      cFileName = "" THEN RETURN "ERROR".
   ASSIGN LL_Work = no
          cWork = (IF CB_Relation:HIDDEN THEN "" ELSE ("For: " + CB_Relation:SCREEN-VALUE)).
   MESSAGE "This will LOAD" CB_Tarif:SCREEN-VALUE SKIP
           cWork SKIP(1)
           "From File:" cFileName SKIP(1)
           "Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Loading Premiums from File"
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   IF SEARCH(cFileName) = ? THEN DO:
      MESSAGE "Could Not Find File:" cFileName SKIP(1)
              "Please Create file then Retry!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   
   INPUT STREAM R-STREAM FROM VALUE(cFileName) NO-ECHO.
   IF cTarif = "I" THEN DO:
      REPEAT:
         IMPORT STREAM R-STREAM DELIMITER ","
                iAge
                dV1 dV2 dV3 dV4 dV5 dV6 dV7 dV8 dV9 dV10.      
         IF iAge < 100 AND
            iAge > 0 THEN DO:
            FIND T-PRODTRF WHERE T-PRODTRF.Product = cRIKey + PC_TarifCode + cByRelation
                             AND T-PRODTRF.Str_No = iPathSeq
                             AND T-PRODTRF.ZValue = cTarif 
                             AND T-PRODTRF.YValue = STRING(iAge,"99") EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF AVAILABLE T-PRODTRF THEN DO:
               ASSIGN T-PRODTRF.XValue[1]  = dV1
                      T-PRODTRF.XValue[2]  = dV2
                      T-PRODTRF.XValue[3]  = dV3
                      T-PRODTRF.XValue[4]  = dV4
                      T-PRODTRF.XValue[5]  = dV5
                      T-PRODTRF.XValue[6]  = dV6
                      T-PRODTRF.XValue[7]  = dV7
                      T-PRODTRF.XValue[8]  = dV8
                      T-PRODTRF.XValue[9]  = dV9
                      T-PRODTRF.XValue[10] = dV10.
            END.
         END.
      END.
   END.
   ELSE DO:
      REPEAT:
         IMPORT STREAM R-STREAM DELIMITER ","
                iAge
                dV1 dV2 dV3 dV4 dV5 dV6 dV7 dV8 dV9 dV10.      
         IF iAge < 100 AND
            iAge > 0 THEN DO:
            FIND T-PRODTRF WHERE T-PRODTRF.Product = cRIKey + PC_TarifCode + cByRelation
                             AND T-PRODTRF.Str_No = iPathSeq
                             AND T-PRODTRF.ZValue = cTarif 
                             AND T-PRODTRF.YValue = STRING(iAge,"99") EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF AVAILABLE T-PRODTRF THEN DO:
               ASSIGN T-PRODTRF.XValue[1]  = dV1
                      T-PRODTRF.XValue[2]  = dV2
                      T-PRODTRF.XValue[3]  = dV3
                      T-PRODTRF.XValue[4]  = dV4
                      T-PRODTRF.XValue[5]  = dV5
                      T-PRODTRF.XValue[6]  = dV6
                      T-PRODTRF.XValue[7]  = dV7
                      T-PRODTRF.XValue[8]  = dV8
                      T-PRODTRF.XValue[9]  = dV9
                      T-PRODTRF.XValue[10] = dV10.
            END.
         END.
      END.
   END.
   INPUT STREAM R-STREAM CLOSE.
   IF B_Edit:SENSITIVE THEN APPLY "CHOOSE" TO B_Edit.
   APPLY "VALUE-CHANGED" TO CB_Tarif.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OldPrintTarif MAIN-FRAME 
PROCEDURE OldPrintTarif :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cFleetHdr  AS CHAR NO-UNDO.
DEF VAR cFileName  AS CHAR NO-UNDO.
DEF VAR cTarifDesc AS CHAR NO-UNDO.
DEF VAR cHeader    AS CHAR NO-UNDO.
DEF VAR cHeader0   AS CHAR NO-UNDO.
DEF VAR cULines    AS CHAR NO-UNDO.
DEF VAR nCol AS INT NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR j AS INT NO-UNDO.
DEF VAR cItem AS CHAR NO-UNDO.
DEF VAR cCode AS CHAR NO-UNDO.
DEF VAR dDate AS DATE NO-UNDO.
DEF VAR LC_Work AS CHAR NO-UNDO.

FORM HEADER
        CAPS(GC_CoName)                    AT   5  FORMAT "X(70)"
           "Date:"                         TO 89
           TODAY FORMAT "99/99/9999" SKIP(1)
        "REINSURANCE PATH MEDICAL TARIFS" AT 46
          "Page:"                          TO 89
           TRIM(STRING(PAGE-NUMBER(R-STREAM),">>>>9")) FORMAT "X(6)"  SKIP(1)
        "    R/I Path:" AT 5
           cRIKey FORMAT "X(10)"
           "-" 
           RIPATH.RIPathName FORMAT "X(60)"
        "   EFFECTIVE:" AT 5 RIPATH.Path_Date FORMAT "99/99/9999"
        "    CURRENCY:" AT 5
           LC_Cur FORMAT "X(30)"
        "      STATUS:" AT 5
        "       TABLE:" AT 5
           cTarifDesc FORMAT "X(60)" SKIP(1)
        cHeader0 AT 12 FORMAT "X(120)"
        "A g e  " AT 5
           cHeader AT 12 FORMAT "X(120)" SKIP
           cULines AT 12 FORMAT "X(120)" SKIP
 WITH FRAME REP-HEADER PAGE-TOP WIDTH 240
       NO-LABELS NO-BOX USE-TEXT STREAM-IO .

DO WITH FRAME MAIN-FRAME:
   ASSIGN cFileName = GC_Dir + TRIM(cRIKey) + "-Tarif.Prn"
          cTarifDesc = CB_Tarif:SCREEN-VALUE
          nCol = (IF cTarif = "I" THEN 10 ELSE 3)
          cHeader0 = (IF cTarif = "O" THEN "" ELSE
          "      CO-NIL     CO-NSSF      CO-NIL     CO-NSSF      CO-NIL     CO-NSSF      CO-NIL     CO-NSSF      CO-NIL     CO-NSSF"
          /* " --------------------  C O  -  N I L  ----------------------" +
             " ------------------  C O  -  N S S F -----------------------" */
                     )
          LC_Work = (IF cTarif ="I" 
                        THEN (cIPClassDesc + "," + cIPClassDesc)
                        ELSE cOPClassDesc)
          cHeader = ""
          cULines = "".
   DO i = 1 TO nCol:
      ASSIGN k = (IF cTarif = "O" THEN i 
                     ELSE INTEGER(ENTRY(i,"1,6,2,7,3,8,4,9,5,10")))
             j = LENGTH(ENTRY(k, LC_Work))
             cHeader = cHeader + FILL(" ", (12 - j)) + TRIM(ENTRY(k, LC_Work))
             cULines = cULines + " " + STRING(FILL("-", 11), "X(11)").
   END.
   OUTPUT STREAM R-STREAM TO VALUE(cFileName) PAGED PAGE-SIZE 60.
   FOR EACH T-PRODTRF WHERE T-PRODTRF.ZValue = cTarif NO-LOCK
       BREAK BY T-PRODTRF.ZValue
             BY T-PRODTRF.YValue:
       IF FIRST-OF(T-PRODTRF.ZValue) THEN DO:
          PAGE STREAM R-STREAM.
          VIEW STREAM R-STREAM FRAME REP-HEADER.
       END.
    
       IF LINE-COUNTER(R-STREAM) > 50 THEN DO:
          PAGE STREAM R-STREAM.
       END.
       cItem = T-PRODTRF.YValue.
       IF cTarif = "I" THEN DO:
          DISPLAY STREAM R-STREAM
                  cItem AT 5 FORMAT "X(7)"
                  T-PRODTRF.XVALUE[1] FORMAT ">>>>,>>9.99" WHEN T-PRODTRF.XVALUE[1] <> 0
                  T-PRODTRF.XVALUE[6] FORMAT ">>>>,>>9.99" WHEN T-PRODTRF.XVALUE[6] <> 0
                  T-PRODTRF.XVALUE[2] FORMAT ">>>>,>>9.99" WHEN T-PRODTRF.XVALUE[2] <> 0
                  T-PRODTRF.XVALUE[7] FORMAT ">>>>,>>9.99" WHEN T-PRODTRF.XVALUE[7] <> 0
                  T-PRODTRF.XVALUE[3] FORMAT ">>>>,>>9.99" WHEN T-PRODTRF.XVALUE[3] <> 0
                  T-PRODTRF.XVALUE[8] FORMAT ">>>>,>>9.99" WHEN T-PRODTRF.XVALUE[8] <> 0
                  T-PRODTRF.XVALUE[4] FORMAT ">>>>,>>9.99" WHEN T-PRODTRF.XVALUE[4] <> 0
                  T-PRODTRF.XVALUE[9] FORMAT ">>>>,>>9.99" WHEN T-PRODTRF.XVALUE[9] <> 0
                  T-PRODTRF.XVALUE[5] FORMAT ">>>>,>>9.99" WHEN T-PRODTRF.XVALUE[5] <> 0
                  T-PRODTRF.XVALUE[10] FORMAT ">>>>,>>9.99" WHEN T-PRODTRF.XVALUE[10] <> 0
             WITH FRAME TRF-FRAME DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 240.
          DOWN STREAM R-STREAM  WITH FRAME TRF-FRAME.
       END.
       ELSE DO:
          DISPLAY STREAM R-STREAM
                  cItem AT 5 FORMAT "X(7)"
                  T-PRODTRF.XVALUE[1] FORMAT ">>>>,>>9.99" WHEN T-PRODTRF.XVALUE[1] <> 0
                  T-PRODTRF.XVALUE[2] FORMAT ">>>>,>>9.99" WHEN T-PRODTRF.XVALUE[2] <> 0
                  T-PRODTRF.XVALUE[3] FORMAT ">>>>,>>9.99" WHEN T-PRODTRF.XVALUE[3] <> 0
                  T-PRODTRF.XVALUE[4] FORMAT ">>>>,>>9.99" WHEN T-PRODTRF.XVALUE[4] <> 0
                  T-PRODTRF.XVALUE[5] FORMAT ">>>>,>>9.99" WHEN T-PRODTRF.XVALUE[5] <> 0
             WITH FRAME TRF-FRAME DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 240.
          DOWN STREAM R-STREAM  WITH FRAME TRF-FRAME.
       END.
   END.
   OUTPUT STREAM R-STREAM CLOSE.
   RUN util\ViewFilD.w (cFileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintTarif MAIN-FRAME 
PROCEDURE PrintTarif :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF PI_GrpSerial <= 0 THEN DO:
      MAIN-BRW:PRIVATE-DATA = "R/I PATH: " + RIPATH.RIPathName + chr(10) +
                              "MEDICAL PREMIUMS IN " + LC_Cur + chr(10) +
                              (IF PI_GrpSerial = 0 THEN "INDIVIDUAL RATES" ELSE "GROUP BUSINESS RATES") + chr(10) +
                              "Table: " + CB_Tarif:SCREEN-VALUE + chr(10).
   END.
   ELSE DO:
      /*
      MESSAGE MAIN-BRW:PRIVATE-DATA SKIP
          RIPATH.RIPathName SKIP
          cGroupID SKIP
          cGroupName SKIP
          LC_Cur SKIP cMedTarif SKIP
          CB_Relation:SCREEN-VALUE SKIP
          CB_Tarif:SCREEN-VALUE.
      */    
      MAIN-BRW:PRIVATE-DATA = "Special Acceptance Rates" + chr(10) +
                              "R/I PATH: " + RIPATH.RIPathName + chr(10) +
                              "Group Scheme: " + cGroupID + " - " + cGroupName + chr(10) +
                              "MEDICAL PREMIUMS IN " + LC_Cur + chr(10) +
                              (IF cMedTarif:VISIBLE THEN ("Tarif: " + cMedTarif + chr(10)) ELSE "") +
                              (IF CB_Relation:VISIBLE THEN ("For: " + CB_Relation:SCREEN-VALUE + chr(10)) ELSE "") +
                              "Table: " + CB_Tarif:SCREEN-VALUE + chr(10).
   END.
   RUN util\BrwSend.w (MAIN-BRW:Handle).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveTarif MAIN-FRAME 
PROCEDURE SaveTarif :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR ii AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   MESSAGE "Sure you want to Save R/I Path Tarif" SKIP(1)
           "For Group:" cGroupName SKIP
           "(" cRIKey + PC_TarifCode + cByRelation ")" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Save Tarif?"
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   CLOSE QUERY MAIN-BRW.

   SESSION:SET-WAIT-STATE("GENERAL").

   /* Excess of Loss Parameters */
   FIND PRODTRF WHERE PRODTRF.Product = cRIKey
                  AND PRODTRF.Str_No  = iPathSeq
                  AND PRODTRF.ZValue  = ""
                  AND PRODTRF.YValue  = "X/L" EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE PRODTRF THEN DO:
      IF LOCKED PRODTRF THEN DO:
         MESSAGE "X/L Record is Cyrrently Locked!" SKIP
                 "Please Try sometimes later!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         SESSION:SET-WAIT-STATE("").
         OPEN QUERY MAIN-BRW
                FOR EACH T-PRODTRF WHERE T-PRODTRF.Product = cRIKey + PC_TarifCode + cByRelation
                                     AND T-PRODTRF.Str_No = iPathSeq
                                     AND T-PRODTRF.ZValue = cTarif NO-LOCK.
         DISPLAY MAIN-BRW.
         RETURN "ERROR".
      END.
      CREATE PRODTRF.
      ASSIGN PRODTRF.Product = cRIKey
             PRODTRF.Str_No  = iPathSeq
             PRODTRF.ZValue  = ""
             PRODTRF.YValue  = "X/L".
   END.
   ASSIGN PRODTRF.XValue[1] = dXLRatio
          PRODTRF.XValue[2] = dXLComPct.
   /* END X/L Parameters */

   FOR EACH S-PRODTRF:
       DELETE S-PRODTRF.
   END.
   
   FOR EACH PRODTRF WHERE PRODTRF.Product BEGINS cRIKey
                      AND PRODTRF.Str_No  = T-PRODTRF.Str_No NO-LOCK:
       CREATE S-PRODTRF.
       BUFFER-COPY   PRODTRF
                TO S-PRODTRF
            ASSIGN S-PRODTRF.Product = PRODTRF.Product.
   END.

   FOR EACH T-PRODTRF WHERE T-PRODTRF.Product = cRIKey + PC_TarifCode + cByRelation NO-LOCK:
       FIND PRODTRF WHERE PRODTRF.Product = T-PRODTRF.Product
                      AND PRODTRF.Str_No  = T-PRODTRF.Str_No
                      AND PRODTRF.ZValue  = T-PRODTRF.ZValue
                      AND PRODTRF.YValue  = T-PRODTRF.YValue EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE PRODTRF THEN DO:
          IF LOCKED PRODTRF THEN RETURN "ERROR".
          CREATE PRODTRF.
       END.
       BUFFER-COPY T-PRODTRF
                TO   PRODTRF
            ASSIGN PRODTRF.Product = cRIKey + PC_TarifCode + cByRelation.
   END.
   IF NOT LL_ByRelation THEN DO:
      DO ii = 1 TO 4:
         cByRelation = "-" + ENTRY(ii, "1,2,3,4").
         FOR EACH PRODTRF WHERE PRODTRF.Product = cRIKey + PC_TarifCode + cByRelation
                            AND PRODTRF.Str_No  = iPathSeq:
             DELETE PRODTRF.
         END.
      END.
      cByRelation = "".
   END. 
   SESSION:SET-WAIT-STATE("").
   /* RUN SysLog IN DQ-LIB1 (LC_LogMsg + " SAVED ***"). */
   OPEN QUERY MAIN-BRW
          FOR EACH T-PRODTRF WHERE T-PRODTRF.Product = cRIKey + PC_TarifCode + cByRelation
                               AND T-PRODTRF.Str_No = iPathSeq
                               AND T-PRODTRF.ZValue = cTarif NO-LOCK.
   DISPLAY MAIN-BRW.
   RUN DisableBrowse.
   ASSIGN B_Edit:SENSITIVE = LL_CanEdit
          B_Save:SENSITIVE = no.
   MESSAGE "New Tarif Was Successfully Saved." SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetColumns MAIN-FRAME 
PROCEDURE SetColumns :
/*------------------------------------------------------------------------------
  Purpose: BROWSE
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF cTarif = "I" THEN DO:
      ASSIGN T-PRODTRF.XValue[1]:LABEL IN BROWSE MAIN-BRW = ENTRY(1, cIPClassDesc) + "!CO-NIL"
             T-PRODTRF.XValue[1]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-PRODTRF.XValue[1]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-PRODTRF.XValue[1]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[1]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-PRODTRF.XValue[2]:LABEL IN BROWSE MAIN-BRW = ENTRY(2, cIPClassDesc) + "!CO-NIL"
             T-PRODTRF.XValue[2]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-PRODTRF.XValue[2]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-PRODTRF.XValue[2]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[2]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-PRODTRF.XValue[3]:LABEL IN BROWSE MAIN-BRW = ENTRY(3, cIPClassDesc) + "!CO-NIL"
             T-PRODTRF.XValue[3]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-PRODTRF.XValue[3]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-PRODTRF.XValue[3]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[3]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-PRODTRF.XValue[4]:LABEL IN BROWSE MAIN-BRW = ENTRY(4, cIPClassDesc) + "!CO-NIL"
             T-PRODTRF.XValue[4]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-PRODTRF.XValue[4]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-PRODTRF.XValue[4]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[4]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-PRODTRF.XValue[5]:LABEL IN BROWSE MAIN-BRW = ENTRY(5, cIPClassDesc) + "!CO-NIL"
             T-PRODTRF.XValue[5]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-PRODTRF.XValue[5]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-PRODTRF.XValue[5]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[5]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-PRODTRF.XValue[6]:LABEL IN BROWSE MAIN-BRW = ENTRY(1, cIPClassDesc) + "!CO-NSSF"
             T-PRODTRF.XValue[6]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[6]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-PRODTRF.XValue[6]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[6]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[7]:LABEL IN BROWSE MAIN-BRW = ENTRY(2, cIPClassDesc) + "!CO-NSSF"
             T-PRODTRF.XValue[7]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[7]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-PRODTRF.XValue[7]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[7]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[8]:LABEL IN BROWSE MAIN-BRW = ENTRY(3, cIPClassDesc) + "!CO-NSSF"
             T-PRODTRF.XValue[8]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[8]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-PRODTRF.XValue[8]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[8]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[9]:LABEL IN BROWSE MAIN-BRW = ENTRY(4, cIPClassDesc) + "!CO-NSSF"
             T-PRODTRF.XValue[9]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[9]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-PRODTRF.XValue[9]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[9]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[10]:LABEL IN BROWSE MAIN-BRW = ENTRY(5, cIPClassDesc) + "!CO-NSSF"
             T-PRODTRF.XValue[10]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[10]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-PRODTRF.XValue[10]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[10]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 8.
   END.
   ELSE DO:
      ASSIGN T-PRODTRF.XValue[1]:LABEL IN BROWSE MAIN-BRW = ENTRY(1, cOPClassDesc)
             T-PRODTRF.XValue[1]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15              T-PRODTRF.XValue[1]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-PRODTRF.XValue[1]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[1]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-PRODTRF.XValue[2]:LABEL IN BROWSE MAIN-BRW = ENTRY(2, cOPClassDesc)
             T-PRODTRF.XValue[2]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15              T-PRODTRF.XValue[2]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-PRODTRF.XValue[2]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[2]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-PRODTRF.XValue[3]:LABEL IN BROWSE MAIN-BRW = ENTRY(3, cOPClassDesc)
             T-PRODTRF.XValue[3]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15              T-PRODTRF.XValue[3]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-PRODTRF.XValue[3]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[3]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-PRODTRF.XValue[4]:LABEL IN BROWSE MAIN-BRW = ENTRY(4, cOPClassDesc)
             T-PRODTRF.XValue[4]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-PRODTRF.XValue[4]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-PRODTRF.XValue[4]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[4]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-PRODTRF.XValue[5]:LABEL IN BROWSE MAIN-BRW = ENTRY(5, cOPClassDesc)
             T-PRODTRF.XValue[5]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-PRODTRF.XValue[5]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-PRODTRF.XValue[5]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[5]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-PRODTRF.XValue[6]:LABEL IN BROWSE MAIN-BRW = ""
             T-PRODTRF.XValue[6]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[6]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[6]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[6]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[7]:LABEL IN BROWSE MAIN-BRW = ""
             T-PRODTRF.XValue[7]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[7]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[7]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[7]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[8]:LABEL IN BROWSE MAIN-BRW = ""
             T-PRODTRF.XValue[8]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[8]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[8]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[8]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[9]:LABEL IN BROWSE MAIN-BRW = ""
             T-PRODTRF.XValue[9]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[9]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[9]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[9]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[10]:LABEL IN BROWSE MAIN-BRW = ""
             T-PRODTRF.XValue[10]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[10]:COLUMN-FGCOLOR IN BROWSE MAIN-BRW = 8
             T-PRODTRF.XValue[10]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             T-PRODTRF.XValue[10]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 8.
   END.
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
   RUN CheckIfUsed.
   ASSIGN B_Edit:SENSITIVE = LL_CanEdit
          B_Load:SENSITIVE = LL_CanEdit
          B_Print:SENSITIVE = LL_CanPrint.
   RUN DisableBrowse.
   IF PI_GrpSerial > 0 THEN DO:
      DISPLAY cGroupName LL_SpecialAcceptance.
      ENABLE LL_SpecialAcceptance.
      IF NOT LL_ByRelation THEN DO:
         cByRelation = "".
         HIDE CB_Relation IN FRAME MAIN-FRAME.
      END.
      ELSE DO:
         DISPLAY CB_Relation WITH FRAME MAIN-FRAME.
         cByRelation = "".
      END.
      IF PC_TarifName <> "" THEN DO:
         cMedTarif = PC_TarifCode + " - " + PC_TarifName.
         DISPLAY cMedTarif WITH FRAME MAIN-FRAME.
      END.
   END.
   ELSE DO:
      HIDE CB_Relation cMedTarif IN FRAME MAIN-FRAME.
      cByRelation = "".
      IF PI_GrpSerial < 0 THEN DO:
         DISPLAY LL_GroupTreaty.
         ENABLE  LL_GroupTreaty.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTables MAIN-FRAME 
PROCEDURE SetTables :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DEF VAR ii AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    RUN lib\CanDoIt.p  ("RIPATH", "Medical Rates", OUTPUT LL_CanEdit).
    RUN lib\CanDoIt.p  ("RIPATH", "PrintMedRates", OUTPUT LL_CanPrint).
    ASSIGN cRIPath = TRIM(RIPATH.Class_Code) + "-" + STRING(RIPATH.Path_Seq,"999")
           cMainRIKey = "_RIG-" + cRIPath
           cByRelation = "".
    IF PI_GrpSerial = 0 THEN DO:
       ASSIGN iPathSeq = RIPATH.Path_Seq
              cGroupID = ""
              LL_ByRelation = no
              cRIKey = "_RI-" + cRIPath.
    END.
    ELSE DO:
       IF PI_GrpSerial < 0 THEN DO:
          ASSIGN iPathSeq = RIPATH.Path_Seq
                 cGroupID = ""
                 LL_ByRelation = no
                 cRIKey = "_RIG-" + cRIPath.
       END.
       ELSE DO:
          ASSIGN iPathSeq = PI_GrpSerial
                 cGroupID = ""
                 cRIKey = "_SRIG-" + cRIPath.
          FIND GRPBNF WHERE GRPBNF.Grp_Serial = PI_GrpSerial
                        AND GRPBNF.Major_Benefit = "6" NO-LOCK NO-ERROR.
          IF NOT AVAILABLE GRPBNF THEN RETURN "NO-GRPBNF".
          ASSIGN LL_ByRelation = (GRPBNF.LoadingType = "A").
          FIND GRPPOL WHERE GRPPOL.Grp_Serial = PI_GrpSerial NO-LOCK NO-ERROR.
          IF NOT AVAILABLE GRPPOL THEN RETURN "NO-GRPPOL".
          FIND GROUPS WHERE GROUPS.Grp_SerNo = GRPPOL.Grp_SerNo NO-LOCK NO-ERROR.
          IF NOT AVAILABLE GROUPS THEN RETURN "NO-GROUPS".
          cGroupID = GROUPS.Group_ID + "-" + TRIM(STRING(PI_GrpSerial)).
          RUN lib\GetPName.p (GROUPS.PIN, no, OUTPUT cGroupName).
          ASSIGN CB_Relation:HIDDEN = NOT LL_ByRelation
                 CB_Relation:SENSITIVE = LL_ByRelation.
       END.
    END.
    RUN lib\GetCYDes.p (RIPATH.Path_Cur, no, OUTPUT LC_Cur).
      IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
    SESSION:SET-WAIT-STATE("GENERAL").
    CREATE C-PRODTRF.
    ASSIGN LC_Cur = ENTRY(1, LC_Cur)
           LL_Logged = no
           LC_LogMsg = "*** R/I Path: " + cRIPath + " - " + REPLACE(RIPATH.RIPathName, ",", " ") + cGroupID +
                       (IF PC_TarifName <> "" THEN (" Tarif: " + PC_TarifCode + " - " + PC_TarifName) ELSE "")
           cIPClassCodes = "V,A,B,C,S"
           cIPClassDesc  = "VIP Class,1st Class,2nd Class,3rd Class,SS Class"
           nIPClasses = NUM-ENTRIES(cIPClassCodes)
           cOPClassCodes = "1,2,3,4,5"
           cOPClassDesc  = "Lab+XRay,DR.Visits,Drugs,Physio,Dental"
           nOPClasses = NUM-ENTRIES(cOPClassCodes)
           nMinAge = 17
           nMaxAge = 99.
    DO i = 1 TO nIPClasses:
       CREATE T-CODES.
       ASSIGN T-CODES.Tbl_Name = "I"
              T-CODES.Code = ENTRY(i, cIPClassCodes)
              T-CODES.Eng_Full = ENTRY(i, cIPClassDesc).
    END.
    DO i = 1 TO nOPClasses:
       CREATE T-CODES.
       ASSIGN T-CODES.Tbl_Name = "O"
              T-CODES.Code = ENTRY(i, cOPClassCodes)
              T-CODES.Eng_Full = ENTRY(i, cOPClassDesc).
    END.
    IF LL_ByRelation THEN DO:
       DO ii = 1 TO 5:
          cByRelation = ENTRY(ii, ",1,2,3,4").
          cByRelation = (IF cByRelation = "" THEN "" ELSE ("-" + cByRelation)).
          RUN CreateTarif.
       END.
    END.
    ELSE DO:
       RUN CreateTarif.
    END.
    SESSION:SET-WAIT-STATE("").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UndoChanges MAIN-FRAME 
PROCEDURE UndoChanges :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   MESSAGE "Sure you want to Undo your Changes" SKIP(1)
           "   and Restore the OLD Tarifs?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Undo Changes?"
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   CLOSE QUERY MAIN-BRW.
   SESSION:SET-WAIT-STATE("GENERAL").
   FOR EACH T-PRODTRF,
       EACH   PRODTRF WHERE PRODTRF.Product = T-PRODTRF.Product
                        AND PRODTRF.Str_No  = T-PRODTRF.Str_No
                        AND PRODTRF.ZValue  = T-PRODTRF.ZValue
                        AND PRODTRF.YValue  = T-PRODTRF.YValue NO-LOCK:
       DO i = 1 TO 20:
          ASSIGN T-PRODTRF.XValue[i] = PRODTRF.XValue[i].
       END.
   END.
   SESSION:SET-WAIT-STATE("").
   /* RUN SysLog IN DQ-LIB1 (LC_LogMsg + " RESTORED ***"). */
   OPEN QUERY MAIN-BRW
          FOR EACH T-PRODTRF WHERE T-PRODTRF.Product = cRIKey + PC_TarifCode + cByRelation
                               AND T-PRODTRF.Str_No = iPathSeq
                               AND T-PRODTRF.ZValue = cTarif NO-LOCK.
   DISPLAY MAIN-BRW.
   RUN DisableBrowse.
   ASSIGN B_Edit:SENSITIVE = LL_CanEdit
          B_Save:SENSITIVE = no.
   MESSAGE "Old Tarifs were Restored" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

