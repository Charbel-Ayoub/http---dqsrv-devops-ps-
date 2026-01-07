&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\tech\StrTmpl.w
 Description: Insurance Product Technical Strategy Template
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE RUN-FROM-MENU    Yes

&SCOPED-DEFINE MODULE           STRTMPL
&SCOPED-DEFINE MAIN-TABLE       CODES
/* &SCOPED-DEFINE CAPS-LIST        */
/* &SCOPED-DEFINE RETURN-LIST      */
&SCOPED-DEFINE PRE-RUN          InitialiseWindow
&SCOPED-DEFINE RUN-CLOSE-CODE   MAIN-CLOSE-CODE

{incl\TM-InitX.i}

/* PARAMETERS DEFINITIONS:                                                    */

DEF VAR WIN-HANDLE     AS WIDGET-HANDLE NO-UNDO.
DEF VAR PC_ProdKey     AS CHAR   INIT "_MVI-UW" NO-UNDO.
DEF VAR LC_ShowAll     AS CHAR  INIT "Z" NO-UNDO.
DEF VAR MAIN-REC       AS RECID NO-UNDO.
DEF VAR B-MVISTR-REC   AS RECID NO-UNDO.
DEF VAR LC_StrKey      AS CHAR  NO-UNDO.
DEF VAR P_Action       AS CHAR  INIT "VIEW" NO-UNDO.
DEF VAR LC_Section     AS CHAR  NO-UNDO.
DEF VAR LC_List        AS CHAR  NO-UNDO.
DEF VAR LC_Format      AS CHAR  NO-UNDO.
DEF VAR LL_Decimal     AS LOG   NO-UNDO.
DEF VAR LL_Combo       AS LOG   NO-UNDO.
DEF VAR LC_Label       AS CHAR  NO-UNDO.
DEF VAR LC_Title       AS CHAR  NO-UNDO.
DEF VAR LC_Assist      AS CHAR  NO-UNDO.
DEF VAR LD_Value       AS DEC   NO-UNDO.
DEF VAR LC_Item        AS CHAR  NO-UNDO.
DEF VAR LC_Value       AS CHAR  NO-UNDO.
DEF VAR LI_ItemPos     AS INT   NO-UNDO.
DEF VAR LC_CBList      AS CHAR  NO-UNDO.
DEF VAR LC_CBValues    AS CHAR  NO-UNDO.
DEF VAR LC_CondParam   AS CHAR  NO-UNDO.
DEF VAR LC_CondValue   AS CHAR  NO-UNDO.
DEF VAR LC_Param       AS CHAR  NO-UNDO.
DEF VAR LC_PValue      AS CHAR  NO-UNDO.
DEF VAR LC_Focus       AS CHAR  NO-UNDO.
DEF VAR SECTION-REC    AS RECID NO-UNDO.
DEF VAR ITEM-REC       AS RECID NO-UNDO.
DEF VAR LL_SectionFound AS LOG  NO-UNDO.
DEF VAR LL_ItemFound   AS LOG   NO-UNDO.
DEF VAR LC_TmpList     AS CHAR  NO-UNDO.
DEF VAR LC_TmpCodes    AS CHAR  NO-UNDO.
DEF VAR LC_StrategyName AS CHAR  NO-UNDO.
DEF VAR LC_OldCode     AS CHAR  NO-UNDO.

DEF BUFFER B-CODES FOR CODES.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME ITEMS-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CODES

/* Definitions for BROWSE ITEMS-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-ITEMS-BRW (SUBSTRING (CODES.Code,5,5)) ~
CODES.Eng_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-ITEMS-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-ITEMS-BRW
&Scoped-define OPEN-QUERY-ITEMS-BRW OPEN QUERY ITEMS-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = PC_ProdKey ~
 AND CODES.Code BEGINS LC_Section ~
 AND NOT CODES.Code_Status NO-LOCK.
&Scoped-define TABLES-IN-QUERY-ITEMS-BRW CODES
&Scoped-define FIRST-TABLE-IN-QUERY-ITEMS-BRW CODES


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CODES.Frn_Short CODES.Eng_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = PC_ProdKey ~
 AND CODES.Code_Status NO-LOCK ~
    BY CODES.Frn_Short.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CODES


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS CB_Template B_Add B_Edit B_Delete B_Reports ~
B_Help B_Done MAIN-BRW ITEMS-BRW 
&Scoped-Define DISPLAYED-OBJECTS LC_Type 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "&Done":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Report":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE VARIABLE CB_Template AS CHARACTER FORMAT "X(256)":U 
     LABEL "Template Code" 
     VIEW-AS COMBO-BOX INNER-LINES 9
     LIST-ITEMS "Item 1" 
     SIZE 58 BY 1 TOOLTIP "Select Template"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Type AS CHARACTER FORMAT "X(18)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 24 BY 1.29
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-67
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 36.2 BY 1.67.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY ITEMS-BRW FOR 
      CODES SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE ITEMS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS ITEMS-BRW MAIN-WIN _STRUCTURED
  QUERY ITEMS-BRW NO-LOCK DISPLAY
      (SUBSTRING (CODES.Code,5,5)) COLUMN-LABEL "Code" FORMAT "X(10)"
            COLUMN-FGCOLOR 4
      CODES.Eng_Full COLUMN-LABEL "Item" FORMAT "X(50)" COLUMN-FONT 4
            LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 65.6 BY 14.71
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CODES.Frn_Short COLUMN-LABEL "Code" FORMAT "X(3)" COLUMN-FGCOLOR 4
      CODES.Eng_Full COLUMN-LABEL "Section" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 51.6 BY 16.38
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     CB_Template AT ROW 1.19 COL 18.4 COLON-ALIGNED HELP
          "Select Template"
     B_Add AT ROW 1.38 COL 84.8 HELP
          "Add a New Record"
     B_Edit AT ROW 1.38 COL 90.4 HELP
          "Modify Selected Record"
     B_Delete AT ROW 1.38 COL 96 HELP
          "Delete Selected Record"
     B_Reports AT ROW 1.38 COL 102 HELP
          "Print Components"
     B_Help AT ROW 1.38 COL 107.6 HELP
          "Get Help"
     B_Done AT ROW 1.38 COL 113.6 HELP
          "Done"
     MAIN-BRW AT ROW 2.43 COL 2.2 HELP
          "Select Section"
     LC_Type AT ROW 2.67 COL 52.2 COLON-ALIGNED NO-LABEL
     ITEMS-BRW AT ROW 4.1 COL 54.2 HELP
          "Select Item and press [Enter] to Edit"
     RECT-67 AT ROW 1.24 COL 83.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 120.6 BY 18.52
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
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Product Strategy Template"
         COLUMN             = 13.8
         ROW                = 4
         HEIGHT             = 18.52
         WIDTH              = 120.6
         MAX-HEIGHT         = 18.52
         MAX-WIDTH          = 120.6
         VIRTUAL-HEIGHT     = 18.52
         VIRTUAL-WIDTH      = 120.6
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW B_Done MAIN-FRAME */
/* BROWSE-TAB ITEMS-BRW LC_Type MAIN-FRAME */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "STRTMPL-MAIN".

/* SETTINGS FOR COMBO-BOX CB_Template IN FRAME MAIN-FRAME
   NO-DISPLAY                                                           */
/* SETTINGS FOR FILL-IN LC_Type IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-67 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE ITEMS-BRW
/* Query rebuild information for BROWSE ITEMS-BRW
     _TblList          = "ims.CODES"
     _Options          = "NO-LOCK"
     _Where[1]         = "CODES.Tbl_Name = PC_ProdKey
 AND CODES.Code BEGINS LC_Section
 AND NOT CODES.Code_Status"
     _FldNameList[1]   > "_<CALC>"
"(SUBSTRING (CODES.Code,5,5))" "Code" "X(10)" ? ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Item" "X(50)" "character" ? ? 4 15 4 ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE ITEMS-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CODES"
     _Options          = "NO-LOCK"
     _OrdList          = "sna.CODES.Frn_Short|yes"
     _Where[1]         = "CODES.Tbl_Name = PC_ProdKey
 AND CODES.Code_Status"
     _FldNameList[1]   > ims.CODES.Frn_Short
"CODES.Frn_Short" "Code" "X(3)" "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Section" ? "character" ? ? 4 ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Edit */
DO:
   IF LC_Focus = "M" THEN DO:
      RUN AddSection.
   END.
   ELSE DO:
      RUN AddItem.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Edit */
DO:
   IF LC_Focus = "M" THEN DO:
      LL_Work = no.
      MESSAGE "Sure you want to Delete Section " + LC_Section + "?" SKIP
              "Note that All its Items will be Deleted Too!" SKIP
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm Deleting Section"
       UPDATE LL_WORK.
      IF NOT LL_Work THEN RETURN NO-APPLY.
      RUN DeleteSection.
   END.
   ELSE DO:
      MESSAGE "Sure you want to Delete Selected Item?"
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm Deleting Item"
       UPDATE LL_WORK.
      IF NOT LL_Work THEN RETURN NO-APPLY.
      RUN DeleteItem.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   IF LC_Focus = "M" THEN DO:
      RUN insur\tech\PSection.w (SECTION-REC, OUTPUT LL_Work).
      LL_WORK = MAIN-BRW:REFRESH().
      APPLY "ENTRY" TO MAIN-BRW.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.
   ELSE DO:
      RUN insur\tech\PSItem.w (PC_ProdKey, LC_Section, ITEM-REC, OUTPUT LL_Work).
      LL_WORK = ITEMS-BRW:REFRESH().
      APPLY "ENTRY" TO ITEMS-BRW.
      APPLY "VALUE-CHANGED" TO ITEMS-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-WIN
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
   RUN help\AppHelp.p ({&SELF-NAME}:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Report */
DO:
  RUN insur\tech\R-StrTpl.p (PC_ProdKey, OUTPUT LC_Work).
  ASSIGN MAIN-WIN:HIDDEN = yes.
  RUN util\ViewFile.w (LC_Work).
  ASSIGN MAIN-WIN:HIDDEN = no.
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Template
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Template MAIN-WIN
ON ENTRY OF CB_Template IN FRAME MAIN-FRAME /* Template Code */
DO:
   ASSIGN LC_OldCode = {&SELF-NAME}:SCREEN-VALUE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Template MAIN-WIN
ON VALUE-CHANGED OF CB_Template IN FRAME MAIN-FRAME /* Template Code */
DO:
   ASSIGN {&SELF-NAME}
          LI_WORK         = {&SELF-NAME}:LOOKUP({&SELF-NAME})
          PC_ProdKey      = ENTRY(LI_Work, LC_TmpCodes).
   IF PC_ProdKey = "<< New >>" THEN DO:
      LL_Work = no.
      MESSAGE "Sure you want to Create a New Template?"
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Please Confirm Creating a New Template"
      UPDATE LL_WORK.
      IF NOT LL_WORK THEN DO:
         ASSIGN {&SELF-NAME}:SCREEN-VALUE = LC_OldCode.
         RETURN NO-APPLY.
      END.
      ASSIGN PC_ProdKey = "".
      RUN util\InpChar.w ("Strategy Code",
                          "Creating a New Product Strategy Template",
                          "X(5)",
                          "Enter a Code of up to 5 Characters, for the New Template you are creating. ",
                          INPUT-OUTPUT PC_ProdKey,
                          INPUT-OUTPUT LL_Work).
      IF LL_Work THEN DO:
         ASSIGN {&SELF-NAME}:SCREEN-VALUE = LC_OldCode.
         RETURN NO-APPLY.
      END.
      IF PC_Prodkey = "" THEN DO:
         MESSAGE "Template Code cannot be Empty!"
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN {&SELF-NAME}:SCREEN-VALUE = LC_OldCode.
         RETURN NO-APPLY.
      END.
      FIND TABLES WHERE TABLES.Tbl_Name = "_$" + PC_Prodkey NO-LOCK NO-ERROR.
      IF AVAILABLE TABLES THEN DO:
         MESSAGE "The Code: " + PC_Prodkey + " is already in use" SKIP
                 "Please try another Code"
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN {&SELF-NAME}:SCREEN-VALUE = LC_OldCode.
         RETURN NO-APPLY.
      END.
      ASSIGN LC_StrategyName = "".
      RUN util\InpChar.w ("Strategy Description",
                          "Creating a New Product Strategy Template",
                          "X(40)",
                          "Enter a Description/Name for the New Strategy, such the Product Family Name it will Serve",
                          INPUT-OUTPUT LC_StrategyName,
                          INPUT-OUTPUT LL_Work).
      IF LL_Work THEN DO:
         ASSIGN {&SELF-NAME}:SCREEN-VALUE = LC_OldCode.
         RETURN NO-APPLY.
      END.
      IF LC_StrategyName = "" THEN DO:
         MESSAGE "Template Description cannot be Empty!"
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN {&SELF-NAME}:SCREEN-VALUE = LC_OldCode.
         RETURN NO-APPLY.
      END.
      CREATE TABLES.
      ASSIGN TABLES.Tbl_Name   = "_$" + PC_ProdKey
             TABLES.Tbl_Desc   = LC_StrategyName
             TABLES.Code_Len   = 20
             TABLES.Full_Len   = 40
             TABLES.Short_Len  = 20
             TABLES.Modifiable = no
             TABLES.Picture    = "X(20)"
             TABLES.Units      = "99"
             TABLES.Users      = ""
             TABLES.User_Level = 99.
      FIND TABLES WHERE TABLES.Tbl_Name = PC_ProdKey NO-LOCK NO-ERROR.
      ASSIGN LC_TmpList  = ""
             LC_TmpCodes = "".
      FOR EACH TABLES WHERE TABLES.Tbl_Name BEGINS "_$" NO-LOCK:
          ASSIGN LC_TmpList  = LC_TmpList  + "," + TABLES.Tbl_Desc
                 LC_TmpCodes = LC_TmpCodes + "," + TABLES.Tbl_Name.
      END.
      ASSIGN LC_TmpList  = SUBSTR(LC_TmpList,2)  + "," + "<< Add New Template >>"
             LC_TmpCodes = SUBSTR(LC_TmpCodes,2) + "," + "<< New >>"
             CB_Template:LIST-ITEMS = LC_TmpList
             CB_Template = LC_StrategyName
             CB_Template:INNER-LINES = MAXIMUM(3,MINIMUM(20,NUM-ENTRIES(LC_TmpList)))
             CB_Template:SCREEN-VALUE = LC_StrategyName.
   END.
   RUN OpenSectionsBrowse (yes).
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ITEMS-BRW
&Scoped-define SELF-NAME ITEMS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEMS-BRW MAIN-WIN
ON DELETE-CHARACTER OF ITEMS-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CODES AND B_Delete:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEMS-BRW MAIN-WIN
ON ENTRY OF ITEMS-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Focus = "C".
   IF NOT LL_ItemFound THEN
      ASSIGN B_Edit:SENSITIVE   = no
             B_Delete:SENSITIVE = no.
   ELSE
      ASSIGN B_Edit:SENSITIVE   = (ENTRY(1,B_Edit:PRIVATE-DATA) = "1")
             B_Delete:SENSITIVE = (ENTRY(1,B_Delete:PRIVATE-DATA) = "1").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEMS-BRW MAIN-WIN
ON INSERT-MODE OF ITEMS-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CODES AND B_Add:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEMS-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF ITEMS-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CODES AND B_Edit:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEMS-BRW MAIN-WIN
ON RETURN OF ITEMS-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CODES AND B_Edit:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEMS-BRW MAIN-WIN
ON VALUE-CHANGED OF ITEMS-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CODES THEN DO:
      ASSIGN ITEM-REC = RECID(CODES).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE 
      THEN APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Focus = "M".
   IF NOT LL_SectionFound THEN
      ASSIGN B_Edit:SENSITIVE   = no
             B_Delete:SENSITIVE = no.
   ELSE
      ASSIGN B_Edit:SENSITIVE   = (ENTRY(1,B_Edit:PRIVATE-DATA) = "1")
             B_Delete:SENSITIVE = (ENTRY(1,B_Delete:PRIVATE-DATA) = "1").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE THEN APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE 
      THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE 
      THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CODES THEN DO:
      ASSIGN LL_WORK = MAIN-BRW:SELECT-FOCUSED-ROW()
             SECTION-REC = RECID(CODES)
             LC_Type    = CODES.Repl_With
             LC_Section = SUBSTR(CODES.Code,1,3)
             LC_Type:SCREEN-VALUE = LC_Type
             LC_Title   = CODES.Eng_Full
             LL_Decimal = (IF LC_Type = "Loading"    OR
                              LC_Type = "Rate %"     OR
                              LC_Type = "Rate/mil"   OR
                              LC_Type = "Amount/Nbr" OR
                              LC_Type = "Premium" 
                              THEN yes ELSE no).
          /* LC_Format = (IF LC_Type = "Loading" 
                             THEN "->>9.99 %"
                             ELSE (IF LC_Type = "Premium" 
                                      THEN ">>>,>>9"
                                      ELSE CODES.Eng_Short)). */
      CASE LC_Type:
           WHEN "Loading"    THEN LC_Format = "->>9.99 %".
           WHEN "Rate %"     THEN LC_Format = ">>9.99 %".
           WHEN "Rate/mil"   THEN LC_Format = ">>9.999/mil".
           WHEN "Premium"    THEN LC_Format = ">>>,>>9".
           WHEN "Amount/Nbr" THEN LC_Format = ">>>,>>9".
           OTHERWISE             LC_Format = CODES.Eng_Short.
      END CASE.
      RUN OpenItemsBrowse.
      /* REPOSITION MAIN-BRW TO RECID SECTION-REC.*/
   END.
   ELSE DO:
      OPEN QUERY ITEMS-BRW
             FOR EACH CODES WHERE CODES.Tbl_Name = ?
                              AND CODES.Code BEGINS LC_Section
                              AND NOT CODES.Code_Status NO-LOCK.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ITEMS-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
/* HOUSEKEEPING Code */

ASSIGN WIN-HANDLE = MAIN-WIN
       CB_Template = ?
       LC_TmpList  = ""
       LC_TmpCodes = "".
FOR EACH TABLES WHERE TABLES.Tbl_Name BEGINS "_$" NO-LOCK:
    ASSIGN LC_TmpList  = LC_TmpList  + "," + TABLES.Tbl_Desc
           LC_TmpCodes = LC_TmpCodes + "," + TABLES.Tbl_Name.
END.
ASSIGN LC_TmpList  = SUBSTR(LC_TmpList,2)  + "," + "<< Add New Template >>"
       LC_TmpCodes = SUBSTR(LC_TmpCodes,2) + "," + "<< New >>".

{incl\TM-Mainx.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddItem MAIN-WIN 
PROCEDURE AddItem :
/* -----------------------------------------------------------
     Purpose:     
  Parameters:  <none>
-------------------------------------------------------------*/
   DO WITH FRAME MAIN-FRAME:
      DO TRANSACTION:
         CREATE CODES.
         ASSIGN CODES.Tbl_Name = PC_ProdKey
                CODES.Code = LC_Section + "-"
                CODES.Code_Status = no
                CODES.Protected = yes
                CODES.Repl_With = ""
                CODES.Eng_Short = ""
                CODES.Eng_Full  = "<< Describe Item Here... >>"
                CODES.Frn_Short = ""
                ITEM-REC = RECID(CODES).
         RUN insur\tech\PSItem.w (PC_ProdKey, LC_Section, ITEM-REC, 
                                  OUTPUT LL_Work).
         IF LL_WORK THEN DO:    /* Cancelled */
            MESSAGE "No Item was Added"
               VIEW-AS ALERT-BOX WARNING.
            UNDO, RETURN.
         END.
         /* Update ALL Products Strategies Here ... */
         RUN OpenItemsBrowse.
         REPOSITION ITEMS-BRW TO RECID(ITEM-REC) NO-ERROR.
         APPLY "ENTRY" TO ITEMS-BRW.       
      END.
   END.    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddSection MAIN-WIN 
PROCEDURE AddSection :
/* -----------------------------------------------------------
  Purpose: 
-------------------------------------------------------------*/
   DO WITH FRAME MAIN-FRAME:
      DO TRANSACTION:
         CREATE CODES.
         ASSIGN CODES.Tbl_Name = PC_ProdKey
                CODES.Code_Status = yes
                CODES.Protected = yes
                CODES.Repl_With = "Parameters"
                CODES.Eng_Short = "X(5)"
                CODES.Eng_Full  = "<< Describe Section Here... >>"
                CODES.Frn_Short = ""
                SECTION-REC = RECID(CODES).
         RUN insur\tech\PSection.w (SECTION-REC, OUTPUT LL_Work).
         IF LL_WORK THEN DO:    /* Cancelled */
            MESSAGE "No Section was Added"
               VIEW-AS ALERT-BOX WARNING.
            UNDO, RETURN.
         END.
         /* Update ALL Products Strategies Here ... */
         RUN OpenSectionsBrowse (no).
         REPOSITION MAIN-BRW TO RECID(SECTION-REC) NO-ERROR.
         APPLY "ENTRY" TO MAIN-BRW.
         APPLY "VALUE-CHANGED" TO MAIN-BRW.
      END.
   END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CloseItemsBrowse MAIN-WIN 
PROCEDURE CloseItemsBrowse :
/* -----------------------------------------------------------
     Purpose:     
  Parameters:  <none>
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_ItemFound = no.
   OPEN QUERY ITEMS-BRW
          FOR EACH CODES WHERE CODES.Tbl_Name = ?
                           AND CODES.Code BEGINS LC_Section
                           AND NOT CODES.Code_Status NO-LOCK.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CloseSectionsBrowse MAIN-WIN 
PROCEDURE CloseSectionsBrowse :
/* -----------------------------------------------------------
     Purpose:     
  Parameters:  <none>
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_SectionFound = no.
   OPEN QUERY MAIN-BRW
          FOR EACH CODES WHERE CODES.Tbl_Name = ? NO-LOCK.
END.    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteItem MAIN-WIN 
PROCEDURE DeleteItem :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
-------------------------------------------------------------*/
  DO WITH FRAME MAIN-FRAME:
      DO TRANSACTION:
         FIND CODES WHERE RECID(CODES) = ITEM-REC 
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF NOT AVAILABLE CODES THEN DO:
            MESSAGE "Item Record Not Available for Now - Try Later."
               VIEW-AS ALERT-BOX INFORMATION.
            UNDO, RETURN "ERROR".
         END.
         DELETE CODES.
      END.
      GET NEXT ITEMS-BRW NO-LOCK.
      IF AVAILABLE CODES THEN 
         ITEM-REC = RECID(CODES).
      ELSE DO:
         GET LAST ITEMS-BRW NO-LOCK.
         IF AVAILABLE CODES THEN
            ITEM-REC = RECID(CODES).
         ELSE
            ITEM-REC = ?.
      END.
      RUN OpenItemsBrowse.
   END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteSection MAIN-WIN 
PROCEDURE DeleteSection :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
-------------------------------------------------------------*/
   DO WITH FRAME MAIN-FRAME:
      DO TRANSACTION:
         FIND CODES WHERE RECID(CODES) = SECTION-REC 
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF NOT AVAILABLE CODES THEN DO:
            MESSAGE "Section Record Not Available for Now - Try Later."
               VIEW-AS ALERT-BOX INFORMATION.
            UNDO, RETURN "ERROR".
         END.
         /* Deleting Section Header along with Section's Items */
         FOR EACH B-CODES WHERE B-CODES.Tbl_Name = PC_ProdKey
                            AND B-CODES.Code BEGINS CODES.Code:
             DELETE B-CODES.
         END.
      END.
      GET NEXT MAIN-BRW NO-LOCK.
      IF AVAILABLE CODES THEN 
         SECTION-REC = RECID(CODES).
      ELSE DO:
         GET LAST MAIN-BRW NO-LOCK.
         IF AVAILABLE CODES THEN
            SECTION-REC = RECID(CODES).
         ELSE
            SECTION-REC = ?.
      END.
      RUN OpenSectionsBrowse (no).
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
  THEN DELETE WIDGET MAIN-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN _DEFAULT-ENABLE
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
  DISPLAY LC_Type 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE CB_Template B_Add B_Edit B_Delete B_Reports B_Help B_Done MAIN-BRW 
         ITEMS-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitialiseWindow MAIN-WIN 
PROCEDURE InitialiseWindow :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
 DO WITH FRAME MAIN-FRAME:
    ASSIGN B_REPORTS:SENSITIVE = (ENTRY(1,B_Reports:PRIVATE-DATA) = "1")
           B_Add:SENSITIVE     = (ENTRY(1,B_Add:PRIVATE-DATA) = "1")
           B_Edit:SENSITIVE     = (ENTRY(1,B_Edit:PRIVATE-DATA) = "1")
           B_Delete:SENSITIVE     = (ENTRY(1,B_Delete:PRIVATE-DATA) = "1")
           MAIN-WIN:TITLE = "Product Strategy Template"
           LL_WORK = MAIN-BRW:MOVE-AFTER(CB_Template:Handle)
           LL_WORK = ITEMS-BRW:MOVE-AFTER(MAIN-BRW:Handle)
           CB_Template:LIST-ITEMS = LC_TmpList
           CB_Template:INNER-LINES = MAXIMUM(3,MINIMUM(20,NUM-ENTRIES(LC_TmpList)))
           CB_Template = ?.
    DISPLAY CB_Template.
    APPLY "ENTRY" TO CB_Template.
 END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MAIN-CLOSE-CODE MAIN-WIN 
PROCEDURE MAIN-CLOSE-CODE :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenItemsBrowse MAIN-WIN 
PROCEDURE OpenItemsBrowse :
/* -----------------------------------------------------------
     Purpose:     
  Parameters:  <none>
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND FIRST B-CODES WHERE B-CODES.Tbl_Name = PC_ProdKey
                        AND B-CODES.Code BEGINS LC_Section
                        AND NOT B-CODES.Code_Status NO-LOCK NO-ERROR.
   IF AVAILABLE B-CODES THEN DO:
      ASSIGN LL_ItemFound = yes.
      OPEN QUERY ITEMS-BRW
             FOR EACH CODES WHERE CODES.Tbl_Name = PC_ProdKey
                              AND CODES.Code BEGINS LC_Section
                              AND NOT CODES.Code_Status NO-LOCK.
      ASSIGN ITEMS-BRW:TOOLTIP = LC_Title + ": " + LC_Type
             CODES.Eng_Full:LABEL IN BROWSE ITEMS-BRW = LC_Title.
   END.
   ELSE DO:
      RUN CloseItemsBrowse.
   END.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenSectionsBrowse MAIN-WIN 
PROCEDURE OpenSectionsBrowse :
/* -----------------------------------------------------------
     Purpose:     
  Parameters:  <none>
-------------------------------------------------------------*/
DEF INPUT PARAMETER PL_PositionToTop AS LOGICAL NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FIND FIRST B-CODES WHERE B-CODES.Tbl_Name = PC_ProdKey
                        AND B-CODES.Code_Status NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-CODES THEN DO:
      RUN CloseSectionsBrowse.
      RETURN.
   END.
   ASSIGN LL_SectionFound = yes.
   OPEN QUERY MAIN-BRW 
          FOR EACH CODES WHERE CODES.Tbl_Name = PC_ProdKey
                           AND CODES.Code_Status NO-LOCK
                            BY CODES.Frn_Short.
   IF PL_PositionToTop THEN DO:
      GET FIRST MAIN-BRW NO-LOCK.
      IF AVAILABLE CODES
         THEN SECTION-REC = RECID(CODES).
         ELSE SECTION-REC = ?.
   END.
   IF SECTION-REC <> ? THEN DO:      
      REPOSITION MAIN-BRW TO RECID(SECTION-REC) NO-ERROR.
   END.
   APPLY "ENTRY" TO MAIN-BRW.       
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


