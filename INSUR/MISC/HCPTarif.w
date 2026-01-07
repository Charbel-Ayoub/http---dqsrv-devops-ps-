&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-HCPTARIF NO-UNDO LIKE HCPTARIF
       FIELD RecCode AS CHAR
       FIELD Empty AS LOG
       FIELD Kteg AS CHAR
       FIELD ServiceName AS CHAR
       FIELD GroupCode AS LOG.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\misc\...\HCPTarif.w
  Description: HCP Tarif
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE-NAME      "HCPTarif"
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF PARAMETER BUFFER HOSPCONT FOR HOSPCONT.
DEF SHARED TEMP-TABLE T-TOS NO-UNDO
    FIELD TOSCode   AS CHAR COLUMN-LABEL "Service"  FORMAT "X(20)"
    FIELD ServiceName  AS CHAR COLUMN-LABEL "Description" FORMAT "X(60)"
    FIELD IsOK      AS LOG COLUMN-LABEL "Exists?" FORMAT "Yes/No"
    FIELD Cover     AS CHAR COLUMN-LABEL "Cover" FORMAT "X(5)"
    FIELD DetTable  AS CHAR COLUMN-LABEL "Codes" FORMAT "X(5)"
    FIELD Unit      AS CHAR COLUMN-LABEL "Unit" FORMAT "X(1)"
    FIELD Valid     AS LOG  
    INDEX T-TOS TOSCode.

&ELSE
DEF NEW SHARED TEMP-TABLE T-TOS NO-UNDO
    FIELD TOSCode   AS CHAR COLUMN-LABEL "Service"  FORMAT "X(20)"
    FIELD ServiceName  AS CHAR COLUMN-LABEL "Description" FORMAT "X(60)"
    FIELD IsOK      AS LOG COLUMN-LABEL "Exists?" FORMAT "Yes/No"
    FIELD Cover     AS CHAR COLUMN-LABEL "Cover" FORMAT "X(5)"
    FIELD DetTable  AS CHAR COLUMN-LABEL "Codes" FORMAT "X(5)"
    FIELD Unit      AS CHAR COLUMN-LABEL "Unit" FORMAT "X(1)"
    FIELD Valid     AS LOG  
    INDEX T-TOS TOSCode.

FOR EACH CODES WHERE CODES.Tbl_Name = "_MED-TOS" NO-LOCK:
    CREATE T-TOS.
    ASSIGN T-TOS.TOSCode = CODES.CODE
           T-TOS.ServiceName = CODES.Eng_Full
           T-TOS.IsOK = NO
           T-TOS.Cover = CODES.Eng_Short
           T-TOS.DetTable = CODES.Frn_Short
           T-TOS.Unit  = CODES.Arb_Short
           T-TOS.Valid = (IF CODES.Protected OR 
                             ENTRY(1, CODES.Arb_Full) = "no"
                             THEN NO
                             ELSE YES).
END.

FIND FIRST HOSPCONT NO-LOCK NO-ERROR.
{incl\UIBisRun.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LL_Stopped  AS LOG  NO-UNDO.
DEF VAR LL_Running  AS LOG  NO-UNDO.

DEF VAR LC_CCDesc   AS CHAR NO-UNDO.
DEF VAR LC_CCShort  AS CHAR NO-UNDO.
DEF VAR LC_CCCur    AS CHAR NO-UNDO.
DEF VAR LD_CYRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CCRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CurRate  AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LI_CCDec    AS INT  NO-UNDO.

DEF VAR cKteg AS CHAR NO-UNDO.
DEF VAR iWork AS INT NO-UNDO.
DEF VAR LL_CanEdit     AS LOG  NO-UNDO.
DEF VAR LL_Edit     AS LOG  NO-UNDO.
DEF VAR cCurCode AS CHAR NO-UNDO.

DEF STREAM R-STREAM.

DEF BUFFER BT-HCPTARIF FOR T-HCPTARIF.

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
&Scoped-define INTERNAL-TABLES T-HCPTARIF HOSPCONT

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-HCPTARIF.RecCode T-HCPTARIF.ServiceName T-HCPTARIF.UnitCode T-HCPTARIF.Price[1] T-HCPTARIF.Price[2] T-HCPTARIF.Price[3] T-HCPTARIF.Price[4] T-HCPTARIF.Price[5] T-HCPTARIF.NbrDays   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-HCPTARIF.NbrDays ~
T-HCPTARIF.Price[1] ~
T-HCPTARIF.Price[2] ~
T-HCPTARIF.Price[3] ~
T-HCPTARIF.Price[4] ~
T-HCPTARIF.Price[5]   
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW T-HCPTARIF
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-HCPTARIF
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-HCPTARIF      WHERE T-HCPTARIF.Kteg = cKteg NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-HCPTARIF      WHERE T-HCPTARIF.Kteg = cKteg NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-HCPTARIF
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-HCPTARIF


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define FIELDS-IN-QUERY-MAIN-FRAME HOSPCONT.PIN HOSPCONT.DealCode ~
HOSPCONT.Effective_Date HOSPCONT.Contract_Ref 
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}
&Scoped-define QUERY-STRING-MAIN-FRAME FOR EACH HOSPCONT SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH HOSPCONT SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME HOSPCONT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME HOSPCONT


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Help B_Done CB_TOS LL_ViewAll MAIN-BRW ~
cMedAct B_SendFile B_LoadFile 
&Scoped-Define DISPLAYED-FIELDS HOSPCONT.PIN HOSPCONT.DealCode ~
HOSPCONT.Effective_Date HOSPCONT.Contract_Ref 
&Scoped-define DISPLAYED-TABLES HOSPCONT
&Scoped-define FIRST-DISPLAYED-TABLE HOSPCONT
&Scoped-Define DISPLAYED-OBJECTS CB_TOS LL_ViewAll cMedAct cHCPName ~
cCurDesc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u.bmp":U
     IMAGE-DOWN FILE "icons/new_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/new_h.bmp":U
     LABEL "Add" 
     SIZE 5.6 BY 1.24 TOOLTIP "Add"
     BGCOLOR 8 .

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u.bmp":U
     IMAGE-DOWN FILE "icons/del_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/del_h.bmp":U
     LABEL "Delete" 
     SIZE 5.6 BY 1.24 TOOLTIP "Delete"
     BGCOLOR 8 .

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u.bmp":U
     IMAGE-DOWN FILE "icons/edit_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/edit_h.bmp":U
     LABEL "Edit" 
     SIZE 5.6 BY 1.24 TOOLTIP "Edit"
     BGCOLOR 8 .

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "Help" 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_LoadFile 
     IMAGE-UP FILE "icons\import-u":U
     IMAGE-DOWN FILE "icons\import-d":U
     IMAGE-INSENSITIVE FILE "icons\import-i":U
     LABEL "Load Tarif":L 
     SIZE 7.2 BY 1.62 TOOLTIP "Load Tarif from (.CSV)".

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "icons/save_u.bmp":U
     IMAGE-DOWN FILE "icons/save_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/save_h.bmp":U
     LABEL "Save" 
     SIZE 5.6 BY 1.24 TOOLTIP "Save your Changes"
     BGCOLOR 8 .

DEFINE BUTTON B_SendFile 
     IMAGE-UP FILE "icons/export-u.bmp":U
     IMAGE-DOWN FILE "icons/export-d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/export-i.bmp":U
     LABEL "Send File":L 
     SIZE 7.2 BY 1.62 TOOLTIP "Send File to Excel as (.CSV)".

DEFINE VARIABLE CB_TOS AS CHARACTER FORMAT "X(256)":U INITIAL "1. In-Patient" 
     LABEL "Category" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "1. In-Patient","2. Out-Patient","3. Doctor Visits","4. Physiotherapy","5. Dental Care","6. Optical Care" 
     DROP-DOWN-LIST
     SIZE 22 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cMedAct AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 119.2 BY 2.95
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE cCurDesc AS CHARACTER FORMAT " X(256)":U 
     LABEL "Currency" 
      VIEW-AS TEXT 
     SIZE 22 BY .62
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cHCPName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 65.8 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 59.2 BY 1.71.

DEFINE RECTANGLE RECT-146
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 13.4 BY 1.71.

DEFINE RECTANGLE RECT-147
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.8 BY 1.95.

DEFINE VARIABLE LL_ViewAll AS LOGICAL INITIAL yes 
     LABEL "View All Entries" 
     VIEW-AS TOGGLE-BOX
     SIZE 18.4 BY .81
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-HCPTARIF SCROLLING.

DEFINE QUERY MAIN-FRAME FOR 
      HOSPCONT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _FREEFORM
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-HCPTARIF.RecCode COLUMN-LABEL "Service Type" FORMAT "X(20)":U
            WIDTH 14.3
      T-HCPTARIF.ServiceName COLUMN-LABEL " Description" FORMAT "X(50)":U
            WIDTH 43.5
      T-HCPTARIF.UnitCode COLUMN-LABEL " Unit" FORMAT "X(4)":U WIDTH 5.5
      T-HCPTARIF.Price[1] COLUMN-LABEL " De Luxe" FORMAT ">>>,>>>,>>9.99<":U
            WIDTH 13.6
      T-HCPTARIF.Price[2] COLUMN-LABEL " 1st Class" FORMAT ">>>,>>>,>>9.99<":U
            WIDTH 13.6
      T-HCPTARIF.Price[3] COLUMN-LABEL " 2nd Class" FORMAT ">>>,>>>,>>9.99<":U
            WIDTH 13.6
      T-HCPTARIF.Price[4] COLUMN-LABEL " 3rd Class" FORMAT ">>>,>>>,>>9.99<":U
            WIDTH 13.6
      T-HCPTARIF.Price[5] COLUMN-LABEL " SS Class" FORMAT ">>>,>>>,>>9.99<":U
            WIDTH 13.6
      T-HCPTARIF.NbrDays COLUMN-LABEL "#Days" FORMAT ">>9":U
            WIDTH 6.0
  ENABLE
      T-HCPTARIF.NbrDays
      T-HCPTARIF.Price[1]
      T-HCPTARIF.Price[2]
      T-HCPTARIF.Price[3]
      T-HCPTARIF.Price[4]
      T-HCPTARIF.Price[5]
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 148.2 BY 13.05
         FGCOLOR 1  EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Add AT ROW 1.29 COL 91.8
     B_Delete AT ROW 1.29 COL 97.6
     B_Edit AT ROW 1.29 COL 104.6
     B_Save AT ROW 1.29 COL 110.6
     B_Print AT ROW 1.29 COL 132
     B_Help AT ROW 1.29 COL 138
     B_Done AT ROW 1.29 COL 144
     CB_TOS AT ROW 2.76 COL 10 COLON-ALIGNED
     LL_ViewAll AT ROW 2.91 COL 35
     MAIN-BRW AT ROW 3.86 COL 1.6
     cMedAct AT ROW 17.1 COL 1.6 NO-LABEL
     B_SendFile AT ROW 17.29 COL 132.2 HELP
          "Load Social Security Codes file"
     B_LoadFile AT ROW 17.29 COL 142.4 HELP
          "Load Social Security Codes file"
     HOSPCONT.PIN AT ROW 1.1 COL 10 COLON-ALIGNED
          LABEL "HCP PIN" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 12 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 8
     cHCPName AT ROW 1.1 COL 22.4 COLON-ALIGNED NO-LABEL
     HOSPCONT.DealCode AT ROW 1.81 COL 10 COLON-ALIGNED
          LABEL "Deal" FORMAT " X(20)"
           VIEW-AS TEXT 
          SIZE 22 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     HOSPCONT.Effective_Date AT ROW 1.81 COL 42 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 12 BY .67
          BGCOLOR 15 FGCOLOR 1 FONT 8
     HOSPCONT.Contract_Ref AT ROW 1.81 COL 66.2 COLON-ALIGNED FORMAT " X(20)"
           VIEW-AS TEXT 
          SIZE 22 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     cCurDesc AT ROW 3.14 COL 66.2 COLON-ALIGNED
     RECT-147 AT ROW 17.14 COL 131.6
     RECT-146 AT ROW 1.05 COL 103.8
     RECT-145 AT ROW 1.05 COL 91
     SPACE(1.19) SKIP(17.52)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "HCP Tarif".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-HCPTARIF T "?" NO-UNDO ims HCPTARIF
      ADDITIONAL-FIELDS:
          FIELD RecCode AS CHAR
          FIELD Empty AS LOG
          FIELD Kteg AS CHAR
          FIELD ServiceName AS CHAR
          FIELD GroupCode AS LOG
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LL_ViewAll MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       CB_TOS:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "H-IP,H-OP,H-DRV,H-PHS,H-DNT,H-OPT".

/* SETTINGS FOR FILL-IN cCurDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cHCPName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       cMedAct:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN HOSPCONT.Contract_Ref IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN HOSPCONT.DealCode IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN HOSPCONT.Effective_Date IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN HOSPCONT.PIN IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-146 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-147 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-HCPTARIF
     WHERE T-HCPTARIF.Kteg = cKteg NO-LOCK INDEXED-REPOSITION.
     _END_FREEFORM
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _TblList          = "ims.HOSPCONT"
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* HCP Tarif */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-FRAME
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   RUN AddForfait.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-FRAME
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   RUN DeleteForfait.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF LL_Edit THEN DO:
      LL_Work = NO.
      MESSAGE "You did not Save your Changes" SKIP(1)
              "All Changes will be Lost!" SKIP(1)
              "Sure you Still want to Leave Now?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         TITLE "Please Confirm..."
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
   ASSIGN LL_Edit = YES
          B_Edit:SENSITIVE = NO
          B_Save:SENSITIVE = YES.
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


&Scoped-define SELF-NAME B_LoadFile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_LoadFile MAIN-FRAME
ON CHOOSE OF B_LoadFile IN FRAME MAIN-FRAME /* Load Tarif */
DO:
   RUN LoadTarif.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print MAIN-FRAME
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN ExportToExcel.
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


&Scoped-define SELF-NAME B_SendFile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SendFile MAIN-FRAME
ON CHOOSE OF B_SendFile IN FRAME MAIN-FRAME /* Send File */
DO:
   RUN SendToExcel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_TOS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_TOS MAIN-FRAME
ON VALUE-CHANGED OF CB_TOS IN FRAME MAIN-FRAME /* Category */
DO:
   ASSIGN CB_TOS
          iWork = INTEGER(SUBSTR(CB_TOS:SCREEN-VALUE,1,1)).
   IF iWork = 0 THEN DO:
      CLOSE QUERY MAIN-BRW.
   END.
   ELSE DO:
       cKteg = ENTRY(iWork, CB_TOS:PRIVATE-DATA).
       RUN OpenQuery.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ViewAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ViewAll MAIN-FRAME
ON VALUE-CHANGED OF LL_ViewAll IN FRAME MAIN-FRAME /* View All Entries */
DO:
   ASSIGN {&SELF-NAME}.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ROW-DISPLAY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF T-HCPTARIF.GroupCode THEN DO:
      ASSIGN T-HCPTARIF.RecCode:FONT IN BROWSE MAIN-BRW = 8
             T-HCPTARIF.RecCode:BGCOLOR IN BROWSE MAIN-BRW = 8
             T-HCPTARIF.ServiceName:FONT IN BROWSE MAIN-BRW = 8
             T-HCPTARIF.ServiceName:BGCOLOR IN BROWSE MAIN-BRW = 8
             T-HCPTARIF.UnitCode:BGCOLOR IN BROWSE MAIN-BRW = 8
             T-HCPTARIF.Price[1]:BGCOLOR IN BROWSE MAIN-BRW = 8.
      IF cKteg = "H-IP" THEN DO:
          ASSIGN T-HCPTARIF.Price[2]:BGCOLOR IN BROWSE MAIN-BRW = 8
                 T-HCPTARIF.Price[3]:BGCOLOR IN BROWSE MAIN-BRW = 8
                 T-HCPTARIF.Price[4]:BGCOLOR IN BROWSE MAIN-BRW = 8
                 T-HCPTARIF.Price[5]:BGCOLOR IN BROWSE MAIN-BRW = 8
                 T-HCPTARIF.NbrDays:BGCOLOR IN BROWSE MAIN-BRW = 8.
      END.
   END.
   ELSE DO:
       IF TRIM(T-HCPTARIF.RecCode) = "000.Z99" THEN DO:
           ASSIGN T-HCPTARIF.RecCode:FONT IN BROWSE MAIN-BRW = 8
                  T-HCPTARIF.RecCode:BGCOLOR IN BROWSE MAIN-BRW = 10
                  T-HCPTARIF.ServiceName:FONT IN BROWSE MAIN-BRW = 8
                  T-HCPTARIF.ServiceName:BGCOLOR IN BROWSE MAIN-BRW = 10
                  T-HCPTARIF.UnitCode:BGCOLOR IN BROWSE MAIN-BRW = 10
                  T-HCPTARIF.Price[1]:BGCOLOR IN BROWSE MAIN-BRW = 10
                  T-HCPTARIF.Price[2]:BGCOLOR IN BROWSE MAIN-BRW = 10
                  T-HCPTARIF.Price[3]:BGCOLOR IN BROWSE MAIN-BRW = 10
                  T-HCPTARIF.Price[4]:BGCOLOR IN BROWSE MAIN-BRW = 10
                  T-HCPTARIF.Price[5]:BGCOLOR IN BROWSE MAIN-BRW = 10
                  T-HCPTARIF.NbrDays:BGCOLOR IN BROWSE MAIN-BRW = 10.
       END.
       ELSE DO:
           ASSIGN T-HCPTARIF.RecCode:FONT IN BROWSE MAIN-BRW = 4
                  T-HCPTARIF.RecCode:BGCOLOR IN BROWSE MAIN-BRW = (IF T-HCPTARIF.MedAct = "" THEN 15 ELSE 14)
                  T-HCPTARIF.ServiceName:FONT IN BROWSE MAIN-BRW = 4
                  T-HCPTARIF.ServiceName:BGCOLOR IN BROWSE MAIN-BRW = (IF T-HCPTARIF.MedAct = "" THEN 15 ELSE 14)
                  T-HCPTARIF.UnitCode:BGCOLOR IN BROWSE MAIN-BRW = (IF T-HCPTARIF.MedAct = "" THEN 15 ELSE 14)
                  T-HCPTARIF.Price[1]:BGCOLOR IN BROWSE MAIN-BRW = (IF T-HCPTARIF.MedAct = "" THEN 15 ELSE 14).
           IF cKteg = "H-IP" THEN DO:
               ASSIGN T-HCPTARIF.Price[2]:BGCOLOR IN BROWSE MAIN-BRW = (IF T-HCPTARIF.MedAct = "" THEN 15 ELSE 14)
                      T-HCPTARIF.Price[3]:BGCOLOR IN BROWSE MAIN-BRW = (IF T-HCPTARIF.MedAct = "" THEN 15 ELSE 14)
                      T-HCPTARIF.Price[4]:BGCOLOR IN BROWSE MAIN-BRW = (IF T-HCPTARIF.MedAct = "" THEN 15 ELSE 14)
                      T-HCPTARIF.Price[5]:BGCOLOR IN BROWSE MAIN-BRW = (IF T-HCPTARIF.MedAct = "" THEN 15 ELSE 14)
                      T-HCPTARIF.NbrDays:BGCOLOR IN BROWSE MAIN-BRW = (IF T-HCPTARIF.MedAct = "" THEN 15 ELSE 14).
           END.
       END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-HCPTARIF THEN DO:
      IF T-HCPTARIF.GroupCode THEN DO:
         ASSIGN T-HCPTARIF.Price[1]:READ-ONLY IN BROWSE MAIN-BRW = YES
                B_Add:SENSITIVE = NO
                B_Delete:SENSITIVE = NO.
         IF cKteg = "H-IP" THEN DO:
             ASSIGN T-HCPTARIF.NbrDays:READ-ONLY IN BROWSE MAIN-BRW = YES
                    T-HCPTARIF.Price[2]:READ-ONLY IN BROWSE MAIN-BRW = YES
                    T-HCPTARIF.Price[3]:READ-ONLY IN BROWSE MAIN-BRW = YES
                    T-HCPTARIF.Price[4]:READ-ONLY IN BROWSE MAIN-BRW = YES
                    T-HCPTARIF.Price[5]:READ-ONLY IN BROWSE MAIN-BRW = YES.
         END.
      END.
      ELSE DO:
          ASSIGN B_Add:SENSITIVE = LL_Edit AND TRIM(T-HCPTARIF.RecCode) = "000.Z99"
                 T-HCPTARIF.Price[1]:READ-ONLY IN BROWSE MAIN-BRW = NOT LL_Edit OR B_Add:SENSITIVE
                 B_Delete:SENSITIVE = LL_Edit AND 
                                      TRIM(T-HCPTARIF.TOSCode) = "000.Z99" AND
                                      T-HCPTARIF.MedAct <> "".
          IF cKteg = "H-IP" THEN DO:
              ASSIGN T-HCPTARIF.NbrDays:READ-ONLY IN BROWSE MAIN-BRW = NOT LL_Edit OR B_Add:SENSITIVE OR (TRIM(T-HCPTARIF.MedAct) = "")
                     T-HCPTARIF.Price[2]:READ-ONLY IN BROWSE MAIN-BRW = NOT LL_Edit OR B_Add:SENSITIVE
                     T-HCPTARIF.Price[3]:READ-ONLY IN BROWSE MAIN-BRW = NOT LL_Edit OR B_Add:SENSITIVE
                     T-HCPTARIF.Price[4]:READ-ONLY IN BROWSE MAIN-BRW = NOT LL_Edit OR B_Add:SENSITIVE
                     T-HCPTARIF.Price[5]:READ-ONLY IN BROWSE MAIN-BRW = NOT LL_Edit OR B_Add:SENSITIVE.
          END.
          ELSE DO:
              T-HCPTARIF.NbrDays:READ-ONLY IN BROWSE MAIN-BRW = YES.
          END.
      END.
      IF T-HCPTARIF.MedAct = "" THEN DO:
         ASSIGN cMedAct:SCREEN-VALUE = ""
                cMedAct:BGCOLOR = (IF T-HCPTARIF.GroupCode THEN 8 ELSE 15).
         IF LL_CanEdit THEN DO:
            IF TRIM(T-HCPTARIF.RecCode) = "000.Z99" THEN DO:
               cMedAct:BGCOLOR = 8.
               IF B_Edit:SENSITIVE = YES THEN DO:
                  ASSIGN cMedAct:SCREEN-VALUE = "Press the [EDIT] Button First then Press the [ADD] Button in order to Add new Forfait Deals.".
               END.
               ELSE DO:
                  ASSIGN cMedAct:SCREEN-VALUE = "Press the [ADD] Button to Add new Forfait Deals. No Values Can be Entered on this Level.".
               END.
            END.
            ELSE DO:
               IF B_Edit:SENSITIVE = YES THEN DO:
                  ASSIGN cMedAct:SCREEN-VALUE = "Press the [EDIT] Button to Enter Tarif." +
                       (IF T-HCPTARIF.GroupCode 
                           THEN (CHR(10) + "No Values Can be Entered on this Level.")
                           ELSE "").
               END.
               ELSE DO:
                  ASSIGN cMedAct:SCREEN-VALUE = "Select Price/Amount Cell and Double-Click to Enter Tarif Value." +
                         (IF T-HCPTARIF.GroupCode 
                             THEN (CHR(10) + "No Values Can be Entered on this Level.")
                             ELSE "").
               END.
            END.
         END.
      END.
      ELSE DO:
         ASSIGN cMedAct:SCREEN-VALUE = T-HCPTARIF.ServiceName
                cMedAct:BGCOLOR = 14.
      END.
   END.
   ELSE DO:
      ASSIGN B_Add:SENSITIVE = NO
             B_Delete:SENSITIVE = NO.
   END.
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
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   ASSIGN B_Edit:SENSITIVE = LL_CanEdit
          B_LoadFile:SENSITIVE = LL_CanEdit
          B_SendFile:SENSITIVE = LL_CanEdit.
   APPLY "VALUE-CHANGED" TO CB_TOS.
   WAIT-FOR CHOOSE OF B_Done.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddForfait MAIN-FRAME 
PROCEDURE AddForfait :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR nCodes AS INT NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR cList AS CHAR NO-UNDO.
DEF VAR cEntry AS CHAR NO-UNDO.
DEF VAR LR_RecID AS RECID NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   cList = "".
   RUN help\XSel-Illness.w (NO, "12", INPUT-OUTPUT cList).
   IF cList = "" THEN RETURN "".
   ASSIGN nCodes = NUM-ENTRIES(cList)
          LR_RecID = ?.
   DO i = 1 TO nCodes:
      ASSIGN cEntry = ENTRY(i, cList).
      FIND BT-HCPTARIF WHERE BT-HCPTARIF.PIN = HOSPCONT.PIN
                         AND BT-HCPTARIF.DealCode = HOSPCONT.DealCode
                         AND BT-HCPTARIF.Effective_Date = HOSPCONT.Effective_Date 
                         AND BT-HCPTARIF.TOSCode = T-HCPTARIF.TOSCode
                         AND BT-HCPTARIF.MedAct = cEntry NO-LOCK NO-ERROR.
      IF NOT AVAILABLE BT-HCPTARIF THEN DO:
          CREATE BT-HCPTARIF.
          ASSIGN BT-HCPTARIF.PIN = HOSPCONT.PIN
                 BT-HCPTARIF.DealCode = HOSPCONT.DealCode
                 BT-HCPTARIF.Effective_Date = HOSPCONT.Effective_Date 
                 BT-HCPTARIF.TOSCode = T-HCPTARIF.TOSCode
                 BT-HCPTARIF.MedAct = cEntry
                 BT-HCPTARIF.KTeg = T-HCPTARIF.KTeg
                 BT-HCPTARIF.Unit = cCurCode
                 BT-HCPTARIF.GroupCode = NO
                 BT-HCPTARIF.RecCode = "    " + cEntry.
          RUN lib\GetxMedAct.p (cEntry, OUTPUT LC_Work).
          ASSIGN BT-HCPTARIF.ServiceName = " - " + LC_Work.         
          IF LR_RecID = ? THEN 
             LR_RecID = RECID(BT-HCPTARIF).
      END.
   END.
   LL_ViewAll = YES.
   DISPLAY LL_ViewAll WITH FRAME MAIN-FRAME.
   RUN OpenQuery.
   REPOSITION MAIN-BRW TO RECID(LR_RecID).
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteForfait MAIN-FRAME 
PROCEDURE DeleteForfait :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   MESSAGE "Sure you want to Delete Selected Record?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Please Confirm..."
     UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "".
   LC_Work = T-HCPTARIF.RecCode.
   FIND CURRENT T-HCPTARIF EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-HCPTARIF THEN DO:
      DELETE T-HCPTARIF.
   END.
   RUN OpenQuery.
   FIND FIRST BT-HCPTARIF WHERE BT-HCPTARIF.TOSCode BEGINS "000.Z99"
                            AND BT-HCPTARIF.MedAct > LC_Work NO-LOCK NO-ERROR.
   IF AVAILABLE BT-HCPTARIF THEN DO:
      REPOSITION MAIN-BRW TO RECID RECID(BT-HCPTARIF) NO-ERROR.
   END.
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
  DISPLAY CB_TOS LL_ViewAll cMedAct cHCPName cCurDesc 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE HOSPCONT THEN 
    DISPLAY HOSPCONT.PIN HOSPCONT.DealCode HOSPCONT.Effective_Date 
          HOSPCONT.Contract_Ref 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Help B_Done CB_TOS LL_ViewAll MAIN-BRW cMedAct B_SendFile B_LoadFile 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadTarif MAIN-FRAME 
PROCEDURE LoadTarif :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cFileName AS CHAR NO-UNDO.
DEF VAR iPIN AS INT NO-UNDO.
DEF VAR cDeal AS CHAR NO-UNDO.
DEF VAR cDate AS CHAR NO-UNDO.
DEF VAR cCateg AS CHAR NO-UNDO.
DEF VAR cTOSCode AS CHAR NO-UNDO.
DEF VAR dPrice AS DEC EXTENT 5 NO-UNDO.
DEF VAR nErrors AS INT NO-UNDO.
DEF VAR nLine AS INT NO-UNDO.
DEF VAR cLine AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR iNbrDays AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    ASSIGN cFileName = "c:\ims\" +
                "HCP-" + TRIM(STRING(HOSPCONT.PIN)) + "-" +
                (IF TRIM(HOSPCONT.DealCode) <> ""
                    THEN (TRIM(HOSPCONT.DealCode) + "-")
                    ELSE "") +
                REPLACE(STRING(HOSPCONT.Effective_Date, "99/99/9999"), "/", "") + "-" +
                SUBSTR(CB_TOS:SCREEN-VALUE,4) + ".csv"
            LL_Work = NO.
    MESSAGE "This will Save the Displayed Tarif on" SKIP(1)
            "File:" cFilename SKIP(1)
            "That you can Open and Edit in Excel" SKIP(1)
            "To Import Back the New Updated Tarif," SKIP
            "You must save it as (.CSV) file" SKIP(1)
       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Please Confirm..."
     UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN "".
   IF SEARCH(cFileName) = ? THEN DO:
      MESSAGE "File:" cFileName SKIP(1)
              "was Not Found!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   INPUT STREAM R-STREAM FROM VALUE(cFileName).
   IMPORT STREAM R-STREAM UNFORMATTED LC_Work.
   IMPORT STREAM R-STREAM UNFORMATTED LC_Work.
   IMPORT STREAM R-STREAM UNFORMATTED LC_Work.
   ASSIGN nLine = 0  nErrors = 0.
   REPEAT:
       ASSIGN dPrice = 0  iNbrDays = 0.
       IMPORT STREAM R-STREAM DELIMITER ","
           iPIN cDeal cDate cCateg cTOSCode cMedAct ^ ^
           dPrice[1] dPrice[2] dPrice[3] dPrice[4] dPrice[5] iNbrDays.
       IF cKteg <> "H-IP" THEN DO:
          ASSIGN dPrice[2] = 0
                 dPrice[3] = 0
                 dPrice[4] = 0
                 dPrice[5] = 0.
       END.
       nLine = nLine + 1.
       FIND BT-HCPTARIF WHERE BT-HCPTARIF.PIN = iPIN
                          AND BT-HCPTARIF.DealCode = cDeal
                          AND BT-HCPTARIF.Effective_Date = DATE(cDate) 
                          AND BT-HCPTARIF.TOSCode = SUBSTR(cTOSCode,3)
                          AND BT-HCPTARIF.MedAct = cMedAct 
                          AND BT-HCPTARIF.Kteg = cCateg NO-ERROR.
       IF NOT AVAILABLE BT-HCPTARIF THEN DO:
          ASSIGN nErrors = nErrors + 1
                 cLine = cLine + "," + TRIM(STRING(nLine)).
       END.
       ELSE DO:
          LI_Work = (IF cKteg = "H-IP" THEN 5 ELSE 1).
          DO i = 1 TO LI_Work:
             BT-HCPTARIF.Price[i] = dPrice[i].
          END.
          BT-HCPTARIF.NbrDays = (IF cKteg = "H-IP" THEN iNbrDays ELSE 0).
       END.
   END.
   MAIN-BRW:REFRESH().
   INPUT STREAM R-STREAM CLOSE.
   ASSIGN B_Edit:SENSITIVE = no
          B_Save:SENSITIVE = yes
          LL_Edit = yes
          LC_Work = (IF nErrors = 0 THEN "" ELSE "in Lines: " + cLine).
   MESSAGE "File:" cFileName SKIP(1)
           "was IMPORTED, with" nErrors "Error(s)" SKIP(1)
           LC_Work  SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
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
   IF LL_ViewAll THEN DO:
       OPEN QUERY MAIN-BRW 
              FOR EACH T-HCPTARIF 
                  WHERE T-HCPTARIF.Kteg = cKteg NO-LOCK.
   END.
   ELSE DO:
       OPEN QUERY MAIN-BRW 
              FOR EACH T-HCPTARIF 
                  WHERE T-HCPTARIF.Kteg = cKteg 
                    AND (T-HCPTARIF.GroupCode OR 
                         (T-HCPTARIF.TOSCode = "000.Z99" AND T-HCPTARIF.MedAct = "") OR
                         (T-HCPTARIF.Price[1] + T-HCPTARIF.Price[2] +
                          T-HCPTARIF.Price[3] + T-HCPTARIF.Price[4] +
                          T-HCPTARIF.Price[5] > 0)
                        ) NO-LOCK.
   END.
   
   CASE cKteg:
        WHEN "H-IP" THEN DO:
            ASSIGN T-HCPTARIF.Price[1]:LABEL IN BROWSE MAIN-BRW = "De Luxe"
                   T-HCPTARIF.Price[2]:VISIBLE IN BROWSE MAIN-BRW = YES
                   T-HCPTARIF.Price[3]:VISIBLE IN BROWSE MAIN-BRW = YES
                   T-HCPTARIF.Price[4]:VISIBLE IN BROWSE MAIN-BRW = YES
                   T-HCPTARIF.Price[5]:VISIBLE IN BROWSE MAIN-BRW = YES
                   T-HCPTARIF.NbrDays:VISIBLE IN BROWSE MAIN-BRW = YES
                   MAIN-BRW:WIDTH-CHARS = 149.30
                .
        END.
        OTHERWISE DO:
            ASSIGN T-HCPTARIF.Price[1]:LABEL IN BROWSE MAIN-BRW = "Amount"
                   T-HCPTARIF.Price[2]:VISIBLE IN BROWSE MAIN-BRW = NO
                   T-HCPTARIF.Price[3]:VISIBLE IN BROWSE MAIN-BRW = NO
                   T-HCPTARIF.Price[4]:VISIBLE IN BROWSE MAIN-BRW = NO
                   T-HCPTARIF.Price[5]:VISIBLE IN BROWSE MAIN-BRW = NO
                   T-HCPTARIF.NbrDays:VISIBLE IN BROWSE MAIN-BRW = NO
                   MAIN-BRW:WIDTH-CHARS = 84.5
                .
        END.
   END CASE.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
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
DEF VAR i AS INT NO-UNDO.
DEF VAR lUpdate AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   SAVE-LOOP:
   DO TRANSACTION
      ON ERROR  UNDO SAVE-LOOP, RETURN "ERROR"
      ON ENDKEY UNDO SAVE-LOOP, RETURN "ERROR"
      ON STOP   UNDO SAVE-LOOP, RETURN "ERROR"
      ON QUIT   UNDO SAVE-LOOP, RETURN "ERROR":
      FOR EACH HCPTARIF WHERE HCPTARIF.PIN = HOSPCONT.PIN
                          AND HCPTARIF.DealCode = HOSPCONT.DealCode
                          AND HCPTARIF.Effective_Date = HOSPCONT.Effective_Date:
          DELETE HCPTARIF.
      END.
      FOR EACH T-HCPTARIF WHERE T-HCPTARIF.GroupCode = NO NO-LOCK:
          lUpdate = NO.
          DO i = 1 TO 5:
             IF T-HCPTARIF.Price[i] > 0 THEN DO:
                lUpdate = YES.
                LEAVE.
             END.
          END.
          IF NOT lUpdate THEN NEXT.
          CREATE HCPTARIF.
          BUFFER-COPY T-HCPTARIF
                   TO   HCPTARIF.
          IF HCPTARIF.Unit = cCurCode THEN 
             HCPTARIF.Unit = "".
      END.
      ASSIGN LL_Edit = NO
             B_Edit:SENSITIVE = YES
             B_Save:SENSITIVE = NO.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SendToExcel MAIN-FRAME 
PROCEDURE SendToExcel :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cFileName AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN cFileName = "c:\ims\" +
               "HCP-" + TRIM(STRING(HOSPCONT.PIN)) + "-" +
               (IF TRIM(HOSPCONT.DealCode) <> ""
                   THEN (TRIM(HOSPCONT.DealCode) + "-")
                   ELSE "") +
               REPLACE(STRING(HOSPCONT.Effective_Date, "99/99/9999"), "/", "") + "-" +
               SUBSTR(CB_TOS:SCREEN-VALUE,4) + ".csv"
           LL_Work = NO.
   MESSAGE "This will Save the Displayed Tarif on" SKIP(1)
           "File:" cFilename SKIP(1)
           "That you can Open and Edit in Excel" SKIP(1)
           "To Import Back the New Updated Tarif," SKIP
           "You must save it as (.CSV) file" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "".
   OUTPUT STREAM R-STREAM TO VALUE(cFileName).
   EXPORT STREAM R-STREAM DELIMITER ","
          ""  ""  ""  ""  ""  "HCP:" 
          REPLACE(cHCPName, ",", "")
          .
   EXPORT STREAM R-STREAM DELIMITER ","
          ""  ""  ""  ""  ""  "Note:" 
          "Update Only Columns with Header having (*)"
          .
   EXPORT STREAM R-STREAM DELIMITER ","
        "HCP PIN"
        "Deal Code"
        "Effective"
        "Category"
        "TOS Code"
        "Medical Act"
        "Description"
        "Unit"
        (IF cKteg = "H-IP" THEN "De Luxe (*)" ELSE "Amount (*)")
        "1st Class (*)" WHEN cKteg = "H-IP"
        "2nd Class (*)" WHEN cKteg = "H-IP"
        "3rd Class (*)" WHEN cKteg = "H-IP"
        "SS Class (*)"  WHEN cKteg = "H-IP"
        "#Days" WHEN cKteg = "H-IP"
        .
        
   FOR EACH BT-HCPTARIF 
       WHERE BT-HCPTARIF.Kteg = cKteg NO-LOCK:
       EXPORT STREAM R-STREAM DELIMITER ","
         BT-HCPTARIF.PIN 
         BT-HCPTARIF.DealCode 
         STRING(BT-HCPTARIF.Effective_Date, "99/99/9999")
         BT-HCPTARIF.Kteg
         "S-" + BT-HCPTARIF.TOSCode 
         BT-HCPTARIF.MedAct 
         " " + REPLACE(BT-HCPTARIF.ServiceName, "," , " ")
         BT-HCPTARIF.UnitCode 
         BT-HCPTARIF.Price[1] WHEN BT-HCPTARIF.GroupCode = NO AND cKteg = "H-IP"
         BT-HCPTARIF.Price[2] WHEN BT-HCPTARIF.GroupCode = NO AND cKteg = "H-IP"
         BT-HCPTARIF.Price[3] WHEN BT-HCPTARIF.GroupCode = NO AND cKteg = "H-IP"
         BT-HCPTARIF.Price[4] WHEN BT-HCPTARIF.GroupCode = NO AND cKteg = "H-IP"
         BT-HCPTARIF.Price[5] WHEN BT-HCPTARIF.GroupCode = NO AND cKteg = "H-IP"
         BT-HCPTARIF.NbrDays  WHEN BT-HCPTARIF.GroupCode = NO AND cKteg = "H-IP"
         .
   END.
   OUTPUT STREAM R-STREAM CLOSE.
   MESSAGE "File:" cFileName SKIP(1)
           "was Created, Please:" SKIP(1)
           " 1- Open this File using Excel" SKIP
           " 2- Update Figures as indicated" SKIP
           " 3- Save it as .CSV, and" SKIP
           " 4- Reload it using the Load Button" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  "Hospital", "1":U,
"Medical Doctor", "2":U,
"Clinic", "C":U,
"Pharmacy", "P":U,
"Dental Care", "D":U,
"Optical Care", "V":U,
"Other HCP", "Z":U
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN lib\CanDoIt.p ({&MODULE-NAME}, "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   RUN lib\CanDoIt.p ({&MODULE-NAME}, "Edit", OUTPUT LL_CanEdit).
   FIND FIRST SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN DO:
      MESSAGE "Could Not Find Company:" GC_CoNo "System Record!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   LC_CCCur = SYSENV.Budget_Cur.
   FIND CURRENCY WHERE CURRENCY.Cur_Code = LC_CCCur NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN DO:
      MESSAGE "Could Not Find Control C/Y:" LC_CCCur SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LC_CCDesc  = CURRENCY.Cur_Desc
          LC_CCShort = CURRENCY.Cur_Short
          LI_CCDec   = CURRENCY.Nbr_Dec.
   FIND HOSPITAL WHERE HOSPITAL.PIN = HOSPCONT.PIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE HOSPITAL THEN RETURN "NO-HOSPITAL".
   CASE HOSPITAL.HCP-Type:
        WHEN "1" THEN ASSIGN CB_TOS:LIST-ITEMS = "1. In-Patient,2. Out-Patient".
        WHEN "2" THEN ASSIGN CB_TOS:LIST-ITEMS = "2. Out-Patient,3. Doctor Visits,4. Physiotherapy,5. Dental Care,6. Optical Care".
        WHEN "C" THEN ASSIGN CB_TOS:LIST-ITEMS = "2. Out-Patient,3. Doctor Visits,4. Physiotherapy,5. Dental Care,6. Optical Care".
        WHEN "P" THEN ASSIGN CB_TOS:LIST-ITEMS = "".
        WHEN "D" THEN ASSIGN CB_TOS:LIST-ITEMS = "5. Dental Care".
        WHEN "V" THEN ASSIGN CB_TOS:LIST-ITEMS = "6. Optical Care".
        WHEN "Z" THEN ASSIGN CB_TOS:LIST-ITEMS = "2. Out-Patient,3. Doctor Visits,4. Physiotherapy,5. Dental Care,6. Optical Care".
   END CASE.
   CB_TOS = ENTRY(1, CB_TOS:LIST-ITEMS).
   RUN lib\GetPName.p (HOSPCONT.PIN, NO, OUTPUT cHCPName).
   FIND CURRENCY WHERE CURRENCY.Cur_Code = LC_CCCur NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN RETURN "NO-CY".
   ASSIGN cCurCode = CURRENCY.Cur_Short
          cCurDesc = CURRENCY.Cur_Desc.
   FOR EACH HCPTARIF WHERE HCPTARIF.PIN = HOSPCONT.PIN
                       AND HCPTARIF.DealCode = HOSPCONT.DealCode
                       AND HCPTARIF.Effective_Date = HOSPCONT.Effective_Date NO-LOCK:
       CREATE T-HCPTARIF.
       BUFFER-COPY   HCPTARIF
                TO T-HCPTARIF.
   END.
   FOR EACH T-TOS WHERE T-TOS.Valid = YES NO-LOCK:
       FIND T-HCPTARIF WHERE T-HCPTARIF.PIN = HOSPCONT.PIN
                         AND T-HCPTARIF.DealCode = HOSPCONT.DealCode
                         AND T-HCPTARIF.Effective_Date = HOSPCONT.Effective_Date 
                         AND T-HCPTARIF.TOSCode = T-TOS.TOSCode NO-ERROR.
       IF NOT AVAILABLE T-HCPTARIF THEN DO:
          CREATE T-HCPTARIF.
          ASSIGN T-HCPTARIF.PIN = HOSPCONT.PIN
                 T-HCPTARIF.DealCode = HOSPCONT.DealCode
                 T-HCPTARIF.Effective_Date = HOSPCONT.Effective_Date 
                 T-HCPTARIF.TOSCode = T-TOS.TOSCode.
       END.
       ASSIGN T-HCPTARIF.KTeg = T-TOS.Cover
              T-HCPTARIF.Unit = T-TOS.Unit
              T-HCPTARIF.ServiceName = "- " + T-TOS.ServiceName
              T-HCPTARIF.GroupCode = NO.
       IF T-TOS.TOSCODE = "000.Z99" THEN DO:
          FOR EACH T-HCPTARIF WHERE T-HCPTARIF.PIN = HOSPCONT.PIN
                                AND T-HCPTARIF.DealCode = HOSPCONT.DealCode
                                AND T-HCPTARIF.Effective_Date = HOSPCONT.Effective_Date 
                                AND T-HCPTARIF.TOSCode BEGINS T-TOS.TOSCode:
              ASSIGN T-HCPTARIF.KTeg = T-TOS.Cover
                     T-HCPTARIF.GroupCode = NO.
          END.
       END.
   END.
   FOR EACH T-HCPTARIF NO-LOCK
       BREAK BY ENTRY(1,T-HCPTARIF.TOSCode, "."):
       IF FIRST-OF(ENTRY(1,T-HCPTARIF.TOSCode, ".")) THEN DO:
          FIND CODES WHERE CODES.Tbl_Name = "_MED-CLAIM"
                       AND CODES.CODE = ENTRY(1,T-HCPTARIF.TOSCode, ".") NO-LOCK NO-ERROR.
          IF AVAILABLE CODES THEN DO:
             CREATE BT-HCPTARIF.
             ASSIGN BT-HCPTARIF.PIN = HOSPCONT.PIN
                    BT-HCPTARIF.DealCode = HOSPCONT.DealCode
                    BT-HCPTARIF.Effective_Date = HOSPCONT.Effective_Date 
                    BT-HCPTARIF.TOSCode = CODES.CODE
                    BT-HCPTARIF.ServiceName = CODES.Eng_Full
                    BT-HCPTARIF.GroupCode = YES
                    BT-HCPTARIF.KTeg = T-HCPTARIF.KTeg
                    BT-HCPTARIF.Unit = "".
                    BT-HCPTARIF.RecCode = (IF BT-HCPTARIF.GroupCode THEN "" ELSE " " ) +
                                           BT-HCPTARIF.TOSCode +  
                                           (IF BT-HCPTARIF.MedAct <>  ""
                                               THEN ("/" + BT-HCPTARIF.MedAct) 
                                               ELSE "").
          END.
       END.
       IF T-HCPTARIF.MedAct = "" THEN DO:
          ASSIGN T-HCPTARIF.RecCode = (IF T-HCPTARIF.GroupCode THEN "" ELSE " " ) +
                                      T-HCPTARIF.TOSCode +  
                                      (IF T-HCPTARIF.MedAct <>  ""
                                          THEN ("/" + T-HCPTARIF.MedAct) 
                                          ELSE "").
       END.
       ELSE DO:
          RUN lib\GetxMedAct.p (T-HCPTARIF.MedAct, OUTPUT LC_Work).
          ASSIGN T-HCPTARIF.ServiceName = " - " + LC_Work
                 T-HCPTARIF.RecCode = "    " + T-HCPTARIF.MedAct.
       END.
       IF T-HCPTARIF.Unit = "" OR
          T-HCPTARIF.Unit = cCurCode THEN DO:
          IF T-HCPTARIF.RecCode <> " 000.Z99" THEN DO:
             T-HCPTARIF.Unit = cCurCode.
          END.
       END.
       ELSE DO:
          T-HCPTARIF.Unit = T-HCPTARIF.Unit + "=".
       END.
   END.
   ASSIGN T-HCPTARIF.Price[1]:READ-ONLY IN BROWSE MAIN-BRW = YES
          T-HCPTARIF.Price[2]:READ-ONLY IN BROWSE MAIN-BRW = YES
          T-HCPTARIF.Price[3]:READ-ONLY IN BROWSE MAIN-BRW = YES
          T-HCPTARIF.Price[4]:READ-ONLY IN BROWSE MAIN-BRW = YES
          T-HCPTARIF.Price[5]:READ-ONLY IN BROWSE MAIN-BRW = YES
          T-HCPTARIF.NbrDays:READ-ONLY IN BROWSE MAIN-BRW = YES.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

