&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: \dqprog\util\Support.w
  Description: DQ Support Form
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\SYSVAR.i "new" "global"}
{incl\UIBisRun.i}              
&ELSE
{incl\SYSVAR.i}
&ENDIF

/* Local Variable Definitions ---                                       */
DEF VAR LC_Support      AS CHAR             NO-UNDO.
DEF VAR CRLF            AS CHAR             NO-UNDO.
DEF VAR LC_WinList      AS CHAR             NO-UNDO.
DEF VAR LC_ProcList     AS CHAR             NO-UNDO.
DEF VAR LC_PPList       AS CHAR             NO-UNDO.
DEF VAR LC_SSList       AS CHAR             NO-UNDO.
DEF VAR LL_Update       AS LOG              NO-UNDO.
DEF VAR LL_Save         AS LOG              NO-UNDO.
DEF VAR LR_Recid        AS RECID            NO-UNDO.
DEF VAR LC_OrgMessage   AS CHAR             NO-UNDO.
DEF VAR LC_OrgType      AS CHAR             NO-UNDO.
DEF VAR LL_Work         AS LOG              NO-UNDO.
DEF VAR LL_Warning      AS LOG              NO-UNDO.
DEF VAR LC_Work         AS CHAR             NO-UNDO.
DEF VAR LI_Work         AS INT              NO-UNDO.
DEF VAR i               AS INT              NO-UNDO.
DEF VAR LL_Clean        AS LOG              NO-UNDO.
DEF VAR LL_AllUsers     AS LOG              NO-UNDO.

DEF VAR LC_FName        AS CHAR             NO-UNDO.
DEF VAR LC_FullName     AS CHAR             NO-UNDO.
DEF VAR LC_FileType     AS CHAR             NO-UNDO.
DEF VAR LI_Nbr          AS INT              NO-UNDO.
DEF VAR LH_Parent       AS WIDGET-HANDLE    NO-UNDO.
DEF VAR LC_SupportDir   AS CHAR             NO-UNDO.

DEF STREAM DQSupport.

DEF TEMP-TABLE T-SUPPORT NO-UNDO
    FIELD  T_Date    AS CHAR FORMAT "X(12)"  LABEL "Date"
    FIELD  T_Time    AS CHAR FORMAT "X(5)"   LABEL "Time"
    FIELD  T_User    AS CHAR FORMAT "X(15)"  LABEL "User ID"
    FIELD  T_Level   AS INT  FORMAT ">>9"    LABEL "Lvl"
    FIELD  T_Dep     AS CHAR FORMAT "XXX"    LABEL "Dep"
    FIELD  T_DepList AS CHAR FORMAT "X(15)"  LABEL "Units"
    FIELD  T_StNo    AS CHAR FORMAT "XXX"    LABEL "St#"
    FIELD  T_Module  AS CHAR FORMAT "X(40)"  LABEL "Module"
    FIELD  T_Window  AS CHAR FORMAT "X(40)"  LABEL " Window Name"
    FIELD  T_Type    AS CHAR FORMAT "X(1)"   LABEL "Type"
    FIELD  T_Message AS CHAR FORMAT "X(800)" LABEL "Message"
   INDEX T-SUPPORT T_Date T_Time.

{incl\ExcelDef.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME SUP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-SUPPORT

/* Definitions for BROWSE SUP-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-SUP-BRW T-SUPPORT.T_Date T-SUPPORT.T_Time T-SUPPORT.T_Window   
&Scoped-define ENABLED-FIELDS-IN-QUERY-SUP-BRW   
&Scoped-define FIELD-PAIRS-IN-QUERY-SUP-BRW
&Scoped-define SELF-NAME SUP-BRW
&Scoped-define OPEN-QUERY-SUP-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-SUPPORT NO-LOCK.
&Scoped-define TABLES-IN-QUERY-SUP-BRW T-SUPPORT
&Scoped-define FIRST-TABLE-IN-QUERY-SUP-BRW T-SUPPORT


/* Definitions for DIALOG-BOX Dialog-Frame                              */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_Frame LC_Module Btn_Show LC_Help ~
LC_Message LC_Type Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LD_Today LC_Time LC_User LI_Level ~
LC_Station LC_Dep LC_DepList LC_Frame LC_Module LC_Help LC_Message LC_Type 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LC_Module LC_Message LC_Type 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-LC_Help 
       MENU-ITEM m_Introduction LABEL "&Introduction" 
       MENU-ITEM m_When         LABEL "&When to Use it"
       MENU-ITEM m_How          LABEL "How to &Use it"
       MENU-ITEM m_HowtoSend    LABEL "How to &Send it"
       MENU-ITEM m_Notes        LABEL "&Notes"        
       RULE
       MENU-ITEM m_HelpUs       LABEL "&Help Us"      .


/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Close" 
     SIZE 16.8 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Delete 
     LABEL "Delete Message" 
     SIZE 16.8 BY 1.14 TOOLTIP "Change Selected Message"
     FONT 4.

DEFINE BUTTON Btn_Edit 
     LABEL "Edit Message" 
     SIZE 16.8 BY 1.14 TOOLTIP "Change Selected Message"
     FONT 4.

DEFINE BUTTON Btn_OK 
     LABEL "OK" 
     SIZE 16.8 BY 1.14 TOOLTIP "Save Message for Later Dispatch"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Save 
     LABEL "Save Changes" 
     SIZE 16.8 BY 1.14 TOOLTIP "Save your Changes"
     FONT 4.

DEFINE BUTTON Btn_Send 
     LABEL ">>>>>> DQ" 
     SIZE 16.8 BY 1.14 TOOLTIP "Send file to Data Quest"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_Show 
     LABEL "Show >>" 
     SIZE 10.6 BY 1.14 TOOLTIP "Show Pending Support Issues"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_Frame AS CHARACTER FORMAT "X(256)":U 
     LABEL "Window" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 62.4 BY 1 TOOLTIP "Select Related Window"
     BGCOLOR 14 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LC_Help AS CHARACTER INITIAL "Test" 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 105.6 BY 7 TOOLTIP "Right-click to navigate"
     BGCOLOR 8 FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Message AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 5000 SCROLLBAR-VERTICAL
     SIZE 105.6 BY 7.67 TOOLTIP "Details explaining the Issue"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Dep AS CHARACTER FORMAT "X(256)":U 
     LABEL "Dep#" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_DepList AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Module AS CHARACTER FORMAT "X(50)":U 
     LABEL "Sub-win" 
     VIEW-AS FILL-IN 
     SIZE 48.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Station AS CHARACTER FORMAT "XXX":U 
     LABEL "St#" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 6 BY 1.05 TOOLTIP "Station No"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Time AS CHARACTER FORMAT "x(8)":U 
     LABEL "Time" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_User AS CHARACTER FORMAT "X(256)":U 
     LABEL "User" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Level AS INTEGER FORMAT ">9":U INITIAL 0 
     LABEL "Level" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_NbrMsg AS INTEGER FORMAT ">,>>9":U INITIAL 0 
     LABEL "#Msg" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 9.4 BY 1.05 TOOLTIP "# of Pending Messages"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Type AS CHARACTER INITIAL "Q" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Error/Bug", "B",
"Enhancement", "E",
"Question", "Q"
     SIZE 17 BY 2.29 TOOLTIP "Message type"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_All AS LOGICAL INITIAL no 
     LABEL "All" 
     VIEW-AS TOGGLE-BOX
     SIZE 6.8 BY .81 TOOLTIP "Check this Box to Get All the Users' Messages"
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY SUP-BRW FOR 
      T-SUPPORT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE SUP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SUP-BRW Dialog-Frame _FREEFORM
  QUERY SUP-BRW DISPLAY
      T-SUPPORT.T_Date      COLUMN-FGCOLOR 4
      T-SUPPORT.T_Time      COLUMN-FGCOLOR 4
      T-SUPPORT.T_Window    COLUMN-FONT 4 FORMAT "X(81)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 105.6 BY 7
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Pending Support Issues".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     LD_Today AT ROW 1.14 COL 10.4 COLON-ALIGNED
     LC_Time AT ROW 1.14 COL 31.8 COLON-ALIGNED
     LC_User AT ROW 1.14 COL 52.8 COLON-ALIGNED
     LI_Level AT ROW 1.14 COL 84.8 COLON-ALIGNED
     LC_Station AT ROW 1.14 COL 95.4 COLON-ALIGNED
     LC_Dep AT ROW 1.14 COL 109 COLON-ALIGNED
     LC_DepList AT ROW 1.14 COL 116.2 COLON-ALIGNED NO-LABEL
     LC_Frame AT ROW 2.33 COL 10.4 COLON-ALIGNED
     LC_Module AT ROW 2.33 COL 84.8 COLON-ALIGNED HELP
          "Enter Screen Name" DEBLANK  AUTO-RETURN 
     Btn_Show AT ROW 3.76 COL 1.4
     LC_Help AT ROW 3.76 COL 12.4 NO-LABEL
     SUP-BRW AT ROW 3.76 COL 12.4
     LI_NbrMsg AT ROW 3.76 COL 124.2 COLON-ALIGNED
     LL_All AT ROW 5 COL 4.8
     Btn_Edit AT ROW 5.24 COL 118.8
     Btn_Delete AT ROW 6.52 COL 118.8
     Btn_Save AT ROW 7.81 COL 118.8
     Btn_Send AT ROW 9.62 COL 118.8
     LC_Message AT ROW 11 COL 12.4 HELP
          "Enter Message to Log" NO-LABEL
     LC_Type AT ROW 11.1 COL 118.6 HELP
          "Message type" NO-LABEL
     Btn_OK AT ROW 16.24 COL 118.8
     Btn_Cancel AT ROW 17.48 COL 118.8
     "Details:" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 11 COL 3.8
     SPACE(124.99) SKIP(7.13)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Data Quest - Technical Support Form".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
/* BROWSE-TAB SUP-BRW LC_Help Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Delete IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Delete:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR BUTTON Btn_Edit IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Edit:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR BUTTON Btn_Save IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Save:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR BUTTON Btn_Send IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Send:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LC_Dep IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_DepList IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       LC_Help:POPUP-MENU IN FRAME Dialog-Frame       = MENU POPUP-MENU-LC_Help:HANDLE.

/* SETTINGS FOR EDITOR LC_Message IN FRAME Dialog-Frame
   2                                                                    */
ASSIGN 
       LC_Message:AUTO-INDENT IN FRAME Dialog-Frame      = TRUE
       LC_Message:RETURN-INSERTED IN FRAME Dialog-Frame  = TRUE.

/* SETTINGS FOR FILL-IN LC_Module IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_Station IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Time IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LC_Type IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_User IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Level IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_NbrMsg IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_NbrMsg:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_All IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_All:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR BROWSE SUP-BRW IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       SUP-BRW:HIDDEN  IN FRAME Dialog-Frame            = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Dialog-Frame
/* Query rebuild information for DIALOG-BOX Dialog-Frame
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Dialog-Frame */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SUP-BRW
/* Query rebuild information for BROWSE SUP-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-SUPPORT NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE SUP-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON END-ERROR OF FRAME Dialog-Frame /* Data Quest - Technical Support Form */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON GO OF FRAME Dialog-Frame /* Data Quest - Technical Support Form */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Data Quest - Technical Support Form */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Dialog-Frame
ON CHOOSE OF Btn_Cancel IN FRAME Dialog-Frame /* Close */
DO:
   ASSIGN LC_Message.   
   LL_Work = yes.
   IF SUP-BRW:VISIBLE THEN DO:
      IF LL_Save THEN DO:
         MESSAGE "Would you like to Save your Changes?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
           TITLE "Please Confirm..."
          UPDATE LL_Work.
         IF LL_Work = ? THEN RETURN NO-APPLY.
         IF LL_Work     THEN RUN SaveChanges.
      END.
   END.
   ELSE DO:
      IF LC_Message <> "" THEN DO:
         MESSAGE "You did not Save your Message -  Save it now?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
           TITLE "Please Confirm..."
          UPDATE LL_Work.
         IF LL_Work = ? THEN RETURN NO-APPLY.
         IF LL_Work     THEN RUN ValidateForm.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Delete Dialog-Frame
ON CHOOSE OF Btn_Delete IN FRAME Dialog-Frame /* Delete Message */
DO:
   DEF VAR LR_NewRecID AS RECID NO-UNDO.
   GET NEXT SUP-BRW NO-LOCK.
   IF AVAILABLE T-SUPPORT THEN
      LR_NewRecID = RECID(T-SUPPORT).
   ELSE DO:
      GET PREV SUP-BRW NO-LOCK.
      IF AVAILABLE T-SUPPORT THEN
         LR_NewRecID = RECID(T-SUPPORT).
      ELSE 
         LR_NewRecID = LR_RecID.
   END.
   FIND T-SUPPORT WHERE RECID(T-SUPPORT) = LR_RecID EXCLUSIVE-LOCK NO-ERROR.
   DELETE T-SUPPORT.
   ASSIGN LI_NbrMsg = LI_NbrMsg - 1
          LL_Save = yes
          Btn_Save:SENSITIVE = yes.
   DISPLAY LI_NbrMsg WITH FRAME Dialog-Frame.
   OPEN QUERY SUP-BRW 
          FOR EACH T-SUPPORT NO-LOCK.
   REPOSITION SUP-BRW TO RECID LR_NewRecID NO-ERROR.
   APPLY "ENTRY" TO SUP-BRW.
   APPLY "VALUE-CHANGED" TO SUP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Edit Dialog-Frame
ON CHOOSE OF Btn_Edit IN FRAME Dialog-Frame /* Edit Message */
DO:
   ASSIGN LC_Message:READ-ONLY = no
          LC_Message:BGCOLOR = 15
          LC_Message:FGCOLOR = 4
          LL_Update = yes.
   APPLY "ENTRY" TO LC_Message.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* OK */
DO:
   IF SUP-BRW:VISIBLE THEN RETURN NO-APPLY.
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   ASSIGN LC_Message = ""
          LC_Message:SCREEN-VALUE = "".
   APPLY "ENTRY" TO LC_Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Save Dialog-Frame
ON CHOOSE OF Btn_Save IN FRAME Dialog-Frame /* Save Changes */
DO:
   IF LL_Save THEN RUN SaveChanges.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Send
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Send Dialog-Frame
ON CHOOSE OF Btn_Send IN FRAME Dialog-Frame /* >>>>>> DQ */
DO:
   DEF VAR LC_FileName   AS CHAR NO-UNDO.
   DEF VAR LC_DQFile     AS CHAR NO-UNDO.
   DEF VAR LI_Line       AS INT  NO-UNDO.
   DEF VAR LI_Nbr        AS INT  NO-UNDO.
   
   ASSIGN LC_FileName = GC_Dir + "Support.DSF"
          LI_Nbr      = 0.
   OUTPUT STREAM DataStream TO VALUE(LC_FileName).
   FOR EACH T-SUPPORT NO-LOCK:
       ASSIGN LC_Work = REPLACE(T-SUPPORT.T_Message, chr(10), " | ")
              LC_Work = REPLACE(LC_Work, chr(13), "")
              LI_Nbr  = LI_Nbr + 1
              LI_Work = NUM-ENTRIES(LC_Work, "|")
              LI_Line = 1.
       EXPORT STREAM DataStream DELIMITER ","
              T-SUPPORT.T_Date    
              T-SUPPORT.T_Time    
              T-SUPPORT.T_User    
              T-SUPPORT.T_Level   
              T-SUPPORT.T_Dep     
              T-SUPPORT.T_DepList 
              T-SUPPORT.T_StNo    
              T-SUPPORT.T_Module  
              T-SUPPORT.T_Window  
              "" ""
              T-SUPPORT.T_Type    
              ENTRY(LI_Line, LC_Work, "|").
       IF LI_Work > 1 THEN DO:
          DO i = 2 TO LI_Work:
             ASSIGN LI_Nbr = LI_Nbr + 1.
             EXPORT STREAM DataStream DELIMITER ","
                    ""  ""  ""  0  ""  ""  ""  ""  ""  ""  ""  ""
                    ENTRY(i, LC_Work, "|").
          END.
             ASSIGN LI_Nbr = LI_Nbr + 1.
             EXPORT STREAM DataStream DELIMITER ","
                    ""  ""  ""  0  ""  ""  ""  ""  ""  ""  ""  ""  "".
       END.
   END.
   OUTPUT STREAM DataStream CLOSE.
   /* Create Header File */
   ASSIGN cSheetsList     = LC_FileName
          cDestSheetCol   = ""            /* Destination Sheet Column */
          cXLSNRec        = TRIM(String(LI_Nbr,">>>>>9")) /* #Records */
          hXLSParentHndl  = FRAME Dialog-Frame:Handle
          cOrgXLS         = "util\Excel\Support.xls"
          cXLSFile        = GC_Dir + "Support.xls"
          cXLSCaption     = "Data Quest Support Forms of: " + 
                            (IF LL_AllUsers THEN ("All Users (" + GC_UserID + ")")
                                ELSE GC_UserID)
          iXLSSetupSheet  = 2
          iHideSheetsFrom = 2
          lXLSDelFiles    = no.
   RUN CreateExcel.
   ASSIGN LC_DQFile = GC_Dir + "SendToDQ.XLS"
          LL_Work   = no.
   MESSAGE "Would you Like to Send File to Data Quest?" SKIP(1)
           "Answer YES, Only if you Printed 2 Copies of" SKIP
           "the Report, and you Intend to Start another" SKIP
           "Series of Support Forms. This will Generate" SKIP
           "the File:" LC_DQFile "to Send to DQ." SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Sending Support Forms to Data Quest"
    UPDATE LL_Work.
   IF LL_Work THEN DO:
      OS-COPY VALUE(cXLSFile) VALUE(LC_DQFile).
      LL_Clean = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Show
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Show Dialog-Frame
ON CHOOSE OF Btn_Show IN FRAME Dialog-Frame /* Show >> */
DO:
   IF Btn_Show:LABEL = "Show >>" THEN DO:
       IF SEARCH(LC_Support) = ? AND NOT LL_All THEN DO:
          MESSAGE "No Support Messages were Found!"
             VIEW-AS ALERT-BOX INFORMATION.
          RETURN NO-APPLY.
       END.
       ASSIGN LC_OrgMessage      = LC_Message:SCREEN-VALUE
              LC_OrgType         = LC_Type
              Btn_OK:SENSITIVE   = no
              Btn_Cancel:LABEL   = "Close"
              Btn_Delete:VISIBLE   = yes
              Btn_Edit:VISIBLE   = yes
              Btn_Save:VISIBLE   = yes
              Btn_Send:VISIBLE   = yes
              Btn_Delete:SENSITIVE = yes
              Btn_Edit:SENSITIVE = yes
              Btn_Save:SENSITIVE = no
              Btn_Send:SENSITIVE = yes
              LC_Frame:VISIBLE   = no
              LC_Message:FGCOLOR = 14
              LC_Message:BGCOLOR = 7
              LC_Message:READ-ONLY = yes
              LC_Module:SENSITIVE = no
              SUP-BRW:VISIBLE    = yes
              SUP-BRW:SENSITIVE  = yes
              LL_Update          = no
              LL_Save            = no
              Btn_Show:LABEL = "<< Hide"
              Btn_Show:TOOLTIP = "Hide Issues and Enter a New One"
              LI_NbrMsg:VISIBLE = yes.
       RUN ImportFile.
       ASSIGN Btn_Show:SENSITIVE = NOT LL_AllUsers OR GL_Develop
              LL_All:SENSITIVE   = no.
       LC_Type:ENABLE("Error/Bug").
       LC_Type:ENABLE("Enhancement").
       LC_Type:ENABLE("Question").
       APPLY "ENTRY" TO SUP-BRW.
   END.
   ELSE DO:
       LL_Work = yes.
       IF LL_Save THEN DO:
          MESSAGE "Would you like to Save your Changes?" SKIP(1)
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
            TITLE "Please Confirm..."
           UPDATE LL_Work.
          IF LL_Work = ? THEN RETURN NO-APPLY.
          IF LL_Work     THEN RUN SaveChanges.
       END.
       ASSIGN LC_Support   = LC_SupportDir + "\" + GC_UserID + ".DSF"
              Btn_OK:SENSITIVE   = yes
              Btn_Cancel:LABEL   = "Cancel"
              LL_All:SENSITIVE   = GL_Admin OR GL_Develop
              Btn_Delete:VISIBLE = no
              Btn_Edit:VISIBLE   = no
              Btn_Save:VISIBLE   = no
              Btn_Send:VISIBLE   = no
              LC_Frame:VISIBLE   = yes
              LC_Message:FGCOLOR = 4
              LC_Message:BGCOLOR = 15
              LC_Message:READ-ONLY = no
              SUP-BRW:VISIBLE    = no
              LL_Update          = yes
              Btn_Show:LABEL = "Show >>"
              Btn_Show:TOOLTIP = "Show Pending Support Issues"
              LC_Message = LC_OrgMessage
              LC_Type    = LC_OrgType
              LI_NbrMsg:VISIBLE = no
              LC_Module:SENSITIVE = yes
              LC_Module = "".
       DISPLAY LC_Message LC_Type LC_Frame LC_Module
          WITH FRAME Dialog-Frame.
       APPLY "VALUE-CHANGED" TO LC_Frame.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Frame Dialog-Frame
ON VALUE-CHANGED OF LC_Frame IN FRAME Dialog-Frame /* Window */
DO:
   DEF VAR LC_Choice AS CHAR    NO-UNDO.
   ASSIGN {&SELF-NAME}
          LC_Choice = {&SELF-NAME}:SCREEN-VALUE.
   CASE LC_Choice:
        WHEN "<< Enhancement >>" THEN DO:
             LC_Type:DISABLE("Error/Bug").
             LC_Type:ENABLE("Enhancement").
             LC_Type:DISABLE("Question").
             LC_Type = "E".
         END.
        WHEN "<< Question >>" THEN DO:
             LC_Type:DISABLE("Error/Bug").
             LC_Type:DISABLE("Enhancement").
             LC_Type:ENABLE("Question").
             LC_Type = "Q".
         END.
        OTHERWISE DO:
             LC_Type:ENABLE("Error/Bug").
             LC_Type:ENABLE("Enhancement").
             LC_Type:ENABLE("Question").
         END.
   END CASE.
   DISPLAY LC_Type WITH FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Message
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Message Dialog-Frame
ON LEAVE OF LC_Message IN FRAME Dialog-Frame
DO:
   ASSIGN {&SELF-NAME}.
   IF LL_Update THEN DO:
      IF SUP-BRW:VISIBLE THEN RUN UpdateRecord.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Module
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Module Dialog-Frame
ON LEAVE OF LC_Module IN FRAME Dialog-Frame /* Sub-win */
DO:
   ASSIGN LC_Module.
   IF LL_Update THEN DO:
      IF SUP-BRW:VISIBLE THEN RUN UpdateRecord.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Type Dialog-Frame
ON VALUE-CHANGED OF LC_Type IN FRAME Dialog-Frame
DO:
   IF NOT LL_Update THEN DO:
      DISPLAY LC_Type WITH FRAME Dialog-Frame.
      RETURN NO-APPLY.
   END.
   ASSIGN {&SELF-NAME}.
   IF SUP-BRW:VISIBLE THEN RUN UpdateRecord.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_All
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_All Dialog-Frame
ON VALUE-CHANGED OF LL_All IN FRAME Dialog-Frame /* All */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_HelpUs
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_HelpUs Dialog-Frame
ON CHOOSE OF MENU-ITEM m_HelpUs /* Help Us */
DO:
   LC_Help:MOVE-TO-EOF()   IN FRAME Dialog-Frame.
   LC_Help:SEARCH("____",17) IN FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_How
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_How Dialog-Frame
ON CHOOSE OF MENU-ITEM m_How /* How to Use it */
DO:
   LC_Help:MOVE-TO-EOF()   IN FRAME Dialog-Frame.
   LC_Help:SEARCH("B-",17) IN FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_HowtoSend
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_HowtoSend Dialog-Frame
ON CHOOSE OF MENU-ITEM m_HowtoSend /* How to Send it */
DO:
   LC_Help:MOVE-TO-EOF()   IN FRAME Dialog-Frame.
   LC_Help:SEARCH("C-",17) IN FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Introduction
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Introduction Dialog-Frame
ON CHOOSE OF MENU-ITEM m_Introduction /* Introduction */
DO:
   LC_Help:MOVE-TO-EOF()   IN FRAME Dialog-Frame.
   LC_Help:SEARCH(GC_UserID,17) IN FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Notes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Notes Dialog-Frame
ON CHOOSE OF MENU-ITEM m_Notes /* Notes */
DO:
   LC_Help:MOVE-TO-EOF()   IN FRAME Dialog-Frame.
   LC_Help:SEARCH("Notes:",17) IN FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_When
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_When Dialog-Frame
ON CHOOSE OF MENU-ITEM m_When /* When to Use it */
DO:
   LC_Help:MOVE-TO-EOF()   IN FRAME Dialog-Frame.
   LC_Help:SEARCH("A-",17) IN FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SUP-BRW
&Scoped-define SELF-NAME SUP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUP-BRW Dialog-Frame
ON CTRL-J OF SUP-BRW IN FRAME Dialog-Frame
DO:
   IF NOT LL_AllUsers THEN APPLY "CHOOSE" TO Btn_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUP-BRW Dialog-Frame
ON DELETE-CHARACTER OF SUP-BRW IN FRAME Dialog-Frame
DO:
   IF NOT LL_AllUsers THEN APPLY "CHOOSE" TO Btn_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUP-BRW Dialog-Frame
ON ENTRY OF SUP-BRW IN FRAME Dialog-Frame
DO:
  IF NOT AVAILABLE T-SUPPORT THEN DO:
     DISABLE Btn_Delete Btn_Edit Btn_Send
        WITH FRAME Dialog-Frame.
  END.
  ELSE DO:
     ASSIGN LL_Update = no
            LC_Message:READ-ONLY = yes
            LC_Message:FGCOLOR = 14
            LC_Message:BGCOLOR = 7
            Btn_Delete:SENSITIVE = NOT LL_AllUsers
            Btn_Edit:SENSITIVE = NOT LL_AllUsers.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUP-BRW Dialog-Frame
ON LEFT-MOUSE-DBLCLICK OF SUP-BRW IN FRAME Dialog-Frame
DO:
   IF NOT LL_AllUsers THEN APPLY "CHOOSE" TO Btn_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUP-BRW Dialog-Frame
ON VALUE-CHANGED OF SUP-BRW IN FRAME Dialog-Frame
DO:
   IF AVAILABLE T-SUPPORT THEN DO:
      ASSIGN LR_Recid   = RECID(T-SUPPORT)
             LC_User    = T_User
             LI_Level   = T_Level
             LC_Dep     = T_Dep
             LC_DepList = T_DepList
             LC_Station = T_StNo
             LC_Module  = T_Module
             LC_Type    = T_Type
             LC_SSList  = "".
      IF LC_Type = "B" THEN DO:
         LI_Work = INDEX(T_Message, "SS-PP:").
         IF LI_Work > 0 THEN DO:
            ASSIGN LC_Message = SUBSTR(T_Message, 1, LI_Work - 2)
                   LC_SSList  = SUBSTR(T_Message, LI_Work - 2).
         END.
         ELSE 
            ASSIGN LC_Message = T_Message. 
      END.
      ELSE 
         ASSIGN LC_Message = T_Message.

      DISPLAY LC_User LI_Level LC_Dep LC_DepList LC_Station LC_Type LC_Module
              LC_Message
         WITH FRAME Dialog-Frame.
      IF NOT LL_AllUsers THEN
         ENABLE Btn_Delete Btn_Edit Btn_Send
           WITH FRAME Dialog-Frame.
   END.
   ELSE DO:
      ASSIGN LC_Module = ""
             LC_Message = "".
      DISPLAY LC_Module LC_Message
         WITH FRAME Dialog-Frame.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.
RUN lib\GetParam.p ("_SYSTEM.INI", "_SUPPORT-FILES", OUTPUT LC_SupportDir).
IF RETURN-VALUE = "ERROR" THEN LC_SupportDir = "".

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN LL_Update    = yes
          LL_Clean     = no
          LL_AllUsers  = no
          LD_Today     = TODAY
          LC_Time      = STRING(TIME,"HH:MM")
          LC_User      = GC_UserID
          LI_Level     = GI_UserLevel
          LC_Dep       = GC_UserDept
          LC_DepList   = GC_UserUnits
          LC_Station   = GC_Station
          LC_Support   = LC_SupportDir + "\" + GC_UserID + ".DSF"
          CRLF         = chr(13) + chr(10).
   ASSIGN LC_ProcList = ""
          i = 2.
   DO WHILE PROGRAM-NAME(i) <> ?:
      IF INDEX(PROGRAM-NAME(i),"MenuRead.p") > 0 OR
         INDEX(PROGRAM-NAME(i),"Menu.w")     > 0 THEN LEAVE.
      IF INDEX(PROGRAM-NAME(i),"_") = 0 AND
         INDEX(PROGRAM-NAME(i),"SYSTEM-TRIGGER") = 0 THEN DO:
         ASSIGN LC_Work = REPLACE(PROGRAM-NAME(i),"USER-INTERFACE-TRIGGER ", "").
         IF INDEX(LC_ProcList, LC_Work) = 0 THEN
            ASSIGN LC_ProcList = LC_ProcList + "," + LC_Work.
      END.
      i = i + 1.
   END.
   LC_ProcList = SUBSTR(LC_ProcList,2).
   
   ASSIGN LH_Parent = FRAME {&FRAME-NAME}:PARENT
          LC_Frame:LIST-ITEMS = LH_Parent:TITLE + ",<< Enhancement >>,<< Question >>"
          LC_Frame  = LH_Parent:TITLE.

   RUN enable_UI.
   ASSIGN LL_All:SENSITIVE = GL_Admin OR GL_Develop
          LL_All:VISIBLE   = LL_All:SENSITIVE.
   LC_Help:READ-FILE("Util\Support.hlp").
   LC_Help:REPLACE("%1%", GC_UserID, 8).
   LC_Help:REPLACE("%2%", "IMS.2",8).
   WAIT-FOR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.

OS-DELETE VALUE(cXLSFile).
IF LL_Clean THEN DO:
   OS-DELETE VALUE(LC_Support).
   IF LL_AllUsers THEN
      RUN DeleteAllFiles.
END.
ELSE
   IF LL_AllUsers THEN
      OS-DELETE VALUE(LC_Support).

RETURN.

{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AppendAllFiles Dialog-Frame 
PROCEDURE AppendAllFiles :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
INPUT STREAM DQSupport FROM OS-DIR(LC_SupportDir) NO-ECHO.
ASSIGN LI_Nbr = 0.
REPEAT:
  IMPORT STREAM DQSupport
         LC_FName LC_FullName LC_FileType.
  IF LC_FileType = "F" THEN DO:
     ASSIGN LC_Work = SUBSTR(LC_FName,LENGTH(LC_FName) - 2).
     IF LC_Work = "DSF" THEN DO:
        ASSIGN LI_Nbr = LI_Nbr + 1.
        OS-APPEND VALUE(LC_FullName) VALUE(LC_Support).
     END.
  END.
END.
IF LI_Nbr > 1 THEN
   MESSAGE LI_nbr "Users Files will be Sent."
      VIEW-AS ALERT-BOX INFORMATION.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteAllFiles Dialog-Frame 
PROCEDURE DeleteAllFiles :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
INPUT STREAM DQSupport FROM OS-DIR(LC_SupportDir) NO-ECHO.
REPEAT:
  IMPORT STREAM DQSupport
         LC_FName LC_FullName LC_FileType.
  IF LC_FileType = "F" THEN DO:
     ASSIGN LC_Work = SUBSTR(LC_FName,LENGTH(LC_FName) - 2).
     IF LC_Work = "DSF" THEN DO:
        OS-DELETE VALUE(LC_FullName).
     END.
  END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame _DEFAULT-DISABLE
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
  HIDE FRAME Dialog-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame _DEFAULT-ENABLE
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
  DISPLAY LD_Today LC_Time LC_User LI_Level LC_Station LC_Dep LC_DepList 
          LC_Frame LC_Module LC_Help LC_Message LC_Type 
      WITH FRAME Dialog-Frame.
  ENABLE LC_Frame LC_Module Btn_Show LC_Help LC_Message LC_Type Btn_OK 
         Btn_Cancel 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ImportFile Dialog-Frame 
PROCEDURE ImportFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_Days   AS INT   NO-UNDO.
DO WITH FRAME Dialog-Frame:
   FOR EACH T-SUPPORT:
       DELETE T-SUPPORT.
   END.
   ASSIGN LL_AllUsers = LL_All.
   /*
   IF GL_Admin OR GL_Develop THEN DO:
      ASSIGN LL_AllUsers = no.
      MESSAGE "Would you Like to Get Task Forms of ALL Users?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Sending Support Forms to Data Quest"
       UPDATE LL_AllUsers.
      IF LL_AllUsers THEN DO:
         ASSIGN LC_Support  = GC_Dir + "AllUsers.DSF"
                LL_AllUsers = yes.
         IF SEARCH(LC_Support) <> ? THEN
            OS-DELETE VALUE(LC_Support).
         RUN AppendAllFiles.
      END.
   END. */

   IF LL_AllUsers THEN DO:
      ASSIGN LC_Support  = GC_Dir + "AllUsers.DSF"
             LL_AllUsers = yes.
      IF SEARCH(LC_Support) <> ? THEN
         OS-DELETE VALUE(LC_Support).
      RUN AppendAllFiles.
   END.
   
   INPUT  STREAM DQSupport FROM VALUE(LC_Support).
   REPEAT:
      CREATE T-SUPPORT.
      IMPORT STREAM DQSupport DELIMITER ","
             T-SUPPORT.
      ASSIGN T_Message = REPLACE(T_Message, "^", chr(10))
             T_Message = REPLACE(T_Message, "`", chr(13)).
   END.
   ASSIGN LI_NbrMsg = 0.
   INPUT STREAM DQSupport CLOSE.
   FOR EACH T-SUPPORT:
      IF T-SUPPORT.T_Date = "" THEN
         DELETE T-SUPPORT.
      ELSE
         ASSIGN LI_NbrMsg = LI_NbrMsg + 1.
   END.
   FIND FIRST T-SUPPORT NO-LOCK NO-ERROR.
   IF NOT AVAILABLE T-SUPPORT THEN DO:
      MESSAGE "Someone has messed up the Support File!"
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   ELSE DO:
      ASSIGN LI_Days = TODAY - DATE(T-SUPPORT.T_Date).
      IF NOT LL_Warning AND LI_Days > 7 THEN DO:
         MESSAGE "You have" LI_Days "Days Old Support Messages!" SKIP(1)
                 "You must Send them to Data Quest."
            VIEW-AS ALERT-BOX INFORMATION.
         LL_Warning = yes.
      END.
   END.
   OPEN QUERY SUP-BRW
          FOR EACH T-SUPPORT NO-LOCK.
   DISPLAY SUP-BRW LI_NbrMsg
      WITH FRAME Dialog-Frame.
   APPLY "VALUE-CHANGED" TO SUP-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProceduresList Dialog-Frame 
PROCEDURE ProceduresList :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LH_WinHandle    AS WIDGET-HANDLE NO-UNDO.
DEF VAR LH_ProcHandle   AS HANDLE        NO-UNDO.
DEF VAR LC_File         AS CHAR          NO-UNDO.

ASSIGN LC_WinList  = ""
       LC_PPList = ""
       LH_ProcHandle = SESSION:LAST-PROCEDURE.
DO WITH FRAME Dialog-Frame:
   DO WHILE VALID-HANDLE(LH_ProcHandle):
      ASSIGN LC_File = TRIM(LH_ProcHandle:FILENAME).
      IF SUBSTR(LC_File, LENGTH(LC_File), 1) = "w" AND
         LC_File <> "adecomm/_winmenu.w" THEN DO:
         ASSIGN LH_WinHandle = LH_ProcHandle:CURRENT-WINDOW.
         IF VALID-HANDLE(LH_WinHandle) THEN DO:
            IF LH_WinHandle:TITLE <> ? AND
               LH_WinHandle:TITLE <> "" THEN 
               ASSIGN LC_WinList = LC_WinList + "," + REPLACE(LH_WinHandle:TITLE, ",", " ")
                      LC_PPList  = LC_PPList  + "," + LC_File.
         END.
      END.
      LH_ProcHandle = LH_ProcHandle:PREV-SIBLING.
   END.
   IF LC_WinList <> "" THEN
      ASSIGN LC_WinList = SUBSTR(LC_WinList, 2)
             LC_PPList  = SUBSTR(LC_PPList,2).
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveChanges Dialog-Frame 
PROCEDURE SaveChanges :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   ASSIGN LI_Work = 0.
   OUTPUT STREAM DQSupport TO VALUE(LC_Support).
   FOR EACH T-SUPPORT NO-LOCK:
       ASSIGN LC_Work = REPLACE(T-SUPPORT.T_Message, chr(10), "^")
              LC_Work = REPLACE(LC_Work, chr(13), "`")
              LI_Work = LI_Work + 1.
       EXPORT STREAM DQSupport DELIMITER ","
              T-SUPPORT.T_Date    
              T-SUPPORT.T_Time    
              T-SUPPORT.T_User    
              T-SUPPORT.T_Level   
              T-SUPPORT.T_Dep     
              T-SUPPORT.T_DepList 
              T-SUPPORT.T_StNo    
              T-SUPPORT.T_Module  
              T-SUPPORT.T_Window  
              T-SUPPORT.T_Type    
              LC_Work.
   END.
   OUTPUT STREAM DQSupport CLOSE.
   ASSIGN LL_Save = no
          Btn_Save:SENSITIVE = no.
   IF LI_Work = 0 THEN DO:
      OS-DELETE VALUE(LC_Support).
      DISABLE Btn_Delete Btn_Edit Btn_Send.
   END.
   ELSE DO:
      FIND T-SUPPORT WHERE RECID(T-SUPPORT) = LR_RecID NO-LOCK NO-ERROR.
      IF NOT AVAILABLE T-SUPPORT THEN DO:
         FIND FIRST T-SUPPORT NO-LOCK NO-ERROR.
         LR_RecID = RECID(T-SUPPORT).
      END.
      REPOSITION SUP-BRW TO RECID(LR_RecID) NO-ERROR.
      APPLY "ENTRY" TO SUP-BRW.
      APPLY "VALUE-CHANGED" TO SUP-BRW.
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateRecord Dialog-Frame 
PROCEDURE UpdateRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   ASSIGN LC_Message
          LC_Type.
   FIND T-SUPPORT WHERE RECID(T-SUPPORT) = LR_RecID EXCLUSIVE-LOCK NO-ERROR.
   IF AVAILABLE T-SUPPORT THEN DO:
      ASSIGN T-SUPPORT.T_Message = LC_Message + 
                                   (IF LC_SSList <> "" THEN LC_SSList ELSE "")
             T-SUPPORT.T_Type    = LC_Type
             T-SUPPORT.T_Module  = LC_Module
             LL_Save = yes
             Btn_Save:SENSITIVE = yes.
      FIND T-SUPPORT WHERE RECID(T-SUPPORT) = LR_RecID NO-LOCK NO-ERROR.
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Dialog-Frame 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   ASSIGN {&LIST-2}.
   IF LC_Message = "" THEN DO:
      MESSAGE "Would you Please Care to Include Details," SKIP
              "So that we understand your Problem, and" SKIP
              "are able to Better Support you!" SKIP(1)
              "                                   Data Quest Team" SKIP(1)
              "                                       Thank you"
         VIEW-AS ALERT-BOX INFORMATION
        TITLE "Help us to Support you!".
      RETURN "ERROR".
   END.
   ASSIGN LC_Work = REPLACE(LC_Message, "^", " ")
          LC_Work = REPLACE(LC_Work,    "`", " ")
          LC_Message = REPLACE(LC_Work, chr(10), "^")
          LC_Message = REPLACE(LC_Message, chr(13), "`").
   IF LC_Type = "B" THEN DO:   /* Error/Bug */
      RUN ProceduresList.
      ASSIGN LC_Message = LC_Message + "^" +
                          "SS-PP: "  + LC_PPList + "^" + 
                          "SS-AP: "  + LC_ProcList.
   END.
   OUTPUT STREAM DQSupport TO VALUE(LC_Support) APPEND.
   EXPORT STREAM DQSupport DELIMITER ","
          STRING(LD_Today, "99/99/9999")
          LC_Time
          GC_UserID
          LI_Level
          LC_Dep
          REPLACE(LC_DepList,",","-")
          LC_Station
          LC_Module
          LC_Frame
          LC_Type
          LC_Message. 
   OUTPUT STREAM DQSupport CLOSE.
   RETURN "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


