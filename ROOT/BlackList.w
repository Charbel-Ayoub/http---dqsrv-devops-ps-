&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-PERSONS FOR PERSONS.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  root\BlackList.w
      PURPOSE:  Black List
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 17, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           BLACKLST
&SCOPED-DEFINE MAIN-TABLE       BLACKLST
&SCOPED-DEFINE MAIN-KEY         BLACKLST.PIN
&SCOPED-DEFINE MAIN-KEY1        BLACKLST.Src_Type 
&SCOPED-DEFINE MAIN-KEY2        BLACKLST.Src_Date
&SCOPED-DEFINE MAIN-LOG         String(BLACKLST.PIN,"->>>>>>>9") + "-" + BLACKLST.Src_Type + String(BLACKLST.Src_Date,"99/99/9999")
&SCOPED-DEFINE MAIN-WHERE       WHERE BLACKLST.PIN = LI_PIN NO-LOCK, EACH USERS OF BLACKLST
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     
&SCOPED-DEFINE MKL              BLACKLST.Src_Type BLACKLST.Src_Date
&SCOPED-DEFINE M-DEL-MSG        "Black List Record: " + {&MAIN-KEY1} + "-" + STRING({&MAIN-KEY2},"99/99/9999") SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY1}:SENSITIVE = no {&MAIN-KEY2}:SENSITIVE = no
&SCOPED-DEFINE M-ANXT-P         BLACKLST.Src_Type
&SCOPED-DEFINE M-NXT-P          BLACKLST.Source
&SCOPED-DEFINE MANDATORY-LIST   BLACKLST.Source
&SCOPED-DEFINE RETURN-LIST      BLACKLST.Src_Type, BLACKLST.Rec_Status
/* &SCOPED-DEFINE CAPS-LIST     */
&SCOPED-DEFINE MAIN-VALIDATE    root\BlackList.vld
/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER ENTITY-RECID AS RECID         NO-UNDO.
    DEF INPUT PARAMETER WIN-HANDLE   AS WIDGET-HANDLE NO-UNDO.
&ELSE
   DO:
      DEF VAR ENTITY-RECID AS RECID        NO-UNDO.
      FIND FIRST PERSONS WHERE PERSONS.Gender = "M" NO-LOCK NO-ERROR.
      IF AVAILABLE PERSONS THEN ENTITY-RECID = RECID(PERSONS).
                           ELSE ENTITY-RECID = ?.
   END.
&ENDIF


{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

DEF VAR LI_PIN   LIKE BLACKLST.PIN  NO-UNDO.
DEF VAR LD_Date  AS DATE NO-UNDO.
DEFINE VARIABLE LL_ShowCom AS LOGICAL    NO-UNDO.
DEFINE VARIABLE LC_OLD_Rec_Stat AS CHARACTER  NO-UNDO.
DEFINE VARIABLE LC_OLD_Source   AS CHARACTER  NO-UNDO.
DEFINE VARIABLE LC_OLD_Comments AS CHARACTER  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES BLACKLST USERS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
ENTRY(INTEGER(BLACKLST.Src_Type), "M,F,H,D,,,,,O") +  "-" + string(BLACKLST.Src_Date,"99/99/9999") ~
BLACKLST.Source USERS.User_Id 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH BLACKLST ~
      WHERE BLACKLST.PIN = LI_PIN NO-LOCK, ~
      EACH USERS OF BLACKLST NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH BLACKLST ~
      WHERE BLACKLST.PIN = LI_PIN NO-LOCK, ~
      EACH USERS OF BLACKLST NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW BLACKLST USERS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW BLACKLST
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW USERS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS BLACKLST.Rec_Status BLACKLST.Source 
&Scoped-define ENABLED-TABLES BLACKLST
&Scoped-define FIRST-ENABLED-TABLE BLACKLST
&Scoped-Define ENABLED-OBJECTS B_Add B_Edit B_Delete B_ORDER B_Reports ~
B_HELP Btn_Done MAIN-BRW LC_Comments 
&Scoped-Define DISPLAYED-FIELDS BLACKLST.Src_Type BLACKLST.Src_Date ~
BLACKLST.Rec_Status BLACKLST.Source 
&Scoped-define DISPLAYED-TABLES BLACKLST
&Scoped-define FIRST-DISPLAYED-TABLE BLACKLST
&Scoped-Define DISPLAYED-OBJECTS Li_MPIN ORDER-FILL LC_MName LC_Comments 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL BLACKLST.Rec_Status BLACKLST.Source 
&Scoped-define List-2 BLACKLST.Rec_Status BLACKLST.Source 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "&Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "&Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "&Edit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "&Order":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE LC_Comments AS CHARACTER 
     VIEW-AS EDITOR NO-WORD-WRAP SCROLLBAR-HORIZONTAL SCROLLBAR-VERTICAL
     SIZE 52.8 BY 8.86
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_MName AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN 
     SIZE 105.6 BY 1.05
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE Li_MPIN AS INTEGER FORMAT "->>>>>>>9":U INITIAL 0 
     LABEL "Black List Records of PIN" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 3.6 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE Btn-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 50.8 BY 1.76.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 105.6 BY 1.86.

DEFINE BUTTON B_Cancel_ORDER AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Help_ORDER DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_OK_ORDER AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE ORDER-RADIO AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Order 1", "1",
"Order 2", "2",
"Order 3", "3"
     SIZE 35 BY 2.48
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      BLACKLST, 
      USERS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ENTRY(INTEGER(BLACKLST.Src_Type), "M,F,H,D,,,,,O") +  "-" + string(BLACKLST.Src_Date,"99/99/9999") COLUMN-LABEL "Type - Date" FORMAT "X(14)":U
            COLUMN-FONT 8
      BLACKLST.Source COLUMN-LABEL "Information Source" FORMAT "X(18)":U
            COLUMN-FONT 4
      USERS.User_Id COLUMN-LABEL "User ID" FORMAT "X(12)":U COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 50.8 BY 11.52
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.48 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 4.33 COL 6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 5.71 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.71 COL 21.2 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 5.71 COL 55.8 HELP
          "Help"
     RECT-3 AT ROW 5.43 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 21.01 ROW 3.17
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.62 COL 3.6 HELP
          "View  Selected Record"
     B_Add AT ROW 1.62 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.62 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.62 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.62 COL 83.8 HELP
          "Change Order"
     B_Reports AT ROW 1.62 COL 89.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.62 COL 95 HELP
          "Help"
     Btn_Done AT ROW 1.62 COL 101 HELP
          "Exit this Process"
     Li_MPIN AT ROW 1.76 COL 57.8 COLON-ALIGNED
     ORDER-FILL AT ROW 1.81 COL 77.6 COLON-ALIGNED NO-LABEL
     LC_MName AT ROW 3.29 COL 2.4 NO-LABEL
     MAIN-BRW AT ROW 4.52 COL 2.6 HELP
          "Select Message"
     BLACKLST.Src_Type AT ROW 4.52 COL 54.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Morality", "1":U,
"Financial", "2":U,
"Health", "3":U,
"Disabled", "4":U,
"Others", "9":U
          SIZE 12.4 BY 4.38 TOOLTIP "Record Type"
          FGCOLOR 1 FONT 4
     BLACKLST.Src_Date AT ROW 4.71 COL 74.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     BLACKLST.Rec_Status AT ROW 5.67 COL 91.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Active", "1":U,
"Disregard", "9":U
          SIZE 16.8 BY 2.1 TOOLTIP "Status"
          FGCOLOR 4 FONT 23
     BLACKLST.Source AT ROW 7.86 COL 74.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 31.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_Comments AT ROW 9.24 COL 55.4 NO-LABEL
     B_OK_MAIN AT ROW 16.67 COL 4.4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 16.67 COL 20.4 HELP
          "Abort Update & Exit"
     B_HELP_MAIN AT ROW 16.67 COL 46.8 HELP
          "Help"
     Btn-RECT AT ROW 16.43 COL 2.6
     TOOLBAR-RECT AT ROW 1.29 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 108.2 BY 17.38
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-PERSONS B "?" ? ims PERSONS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* SUPPRESS Window definition (used by the UIB) 
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Person's Black List Records"
         COLUMN             = 31.4
         ROW                = 7.52
         HEIGHT             = 17.57
         WIDTH              = 108.4
         MAX-HEIGHT         = 24.76
         MAX-WIDTH          = 128
         VIRTUAL-HEIGHT     = 24.76
         VIRTUAL-WIDTH      = 128
         RESIZE             = yes
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
                                                                        */
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME
ASSIGN MAIN-WIN = CURRENT-WINDOW.




/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_MName MAIN-FRAME */
/* SETTINGS FOR RECTANGLE Btn-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn-RECT:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Cancel_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "BLACKLST-MAIN".

/* SETTINGS FOR BUTTON B_HELP_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ADDRESS-FORM".

/* SETTINGS FOR BUTTON B_OK_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_OK_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_MName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN Li_MPIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET BLACKLST.Rec_Status IN FRAME MAIN-FRAME
   1 2                                                                  */
/* SETTINGS FOR FILL-IN BLACKLST.Source IN FRAME MAIN-FRAME
   1 2                                                                  */
/* SETTINGS FOR FILL-IN BLACKLST.Src_Date IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET BLACKLST.Src_Type IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.BLACKLST,ims.USERS OF ims.BLACKLST"
     _Options          = "NO-LOCK"
     _Where[1]         = "BLACKLST.PIN = LI_PIN"
     _FldNameList[1]   > "_<CALC>"
"ENTRY(INTEGER(BLACKLST.Src_Type), ""M,F,H,D,,,,,O"") +  ""-"" + string(BLACKLST.Src_Date,""99/99/9999"")" "Type - Date" "X(14)" ? ? ? 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.BLACKLST.Source
"BLACKLST.Source" "Information Source" "X(18)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.USERS.User_Id
"USERS.User_Id" "User ID" ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME ORDER-FRAME
/* Query rebuild information for FRAME ORDER-FRAME
     _Query            is NOT OPENED
*/  /* FRAME ORDER-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Exit */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   LC_COmments:HIDDEN = FALSE .
   {incl\TM-Add.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-FRAME /* Cancel */
DO:
  {incl\TM-KCLM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   DEFINE BUFFER BF-BlackLst FOR BlackLst .
   DEFINE VARIABLE LC_Src_Type AS CHARACTER  NO-UNDO .
   DEFINE VARIABLE LC_Src_TypeRB AS CHARACTER  NO-UNDO.
   DEFINE VARIABLE LD_SRC_DATE AS DATE       NO-UNDO .
   DEFINE VARIABLE LC_DelComments AS CHARACTER  NO-UNDO.
   ASSIGN LC_Src_Type    = BlackLst.SRC_Type
          LC_Src_TypeRB  = blacklst.src_type:RADIO-BUTTONS
          LD_SRC_DATE    = BlackLst.SRC_Date
          LC_DelComments = BlackLst.Comments  .
   {incl\TM-Del.i}
   
   FIND BF-BlackLst WHERE BF-BlackLst.PIN = LI_MPIN 
                      AND BF-BlackLst.Src_Type = LC_Src_Type
                      AND BF-BlackLst.Src_Date = LD_SRC_DATE NO-LOCK NO-ERROR.
   IF NOT AVAILABLE BF-BlackLst THEN DO:
      LC_Work = "PIN  : " + TRIM(STRING(Li_MPIN,">>>>>>>>9")) + " : " + LC_MName + " black listed details was Deleted  " + CHR(10) +
                "TYPE [ " + ENTRY (LOOKUP(LC_Src_Type,LC_Src_TypeRB) - 1,LC_Src_TypeRB) + " ] "  + 
                "COMMENTS [ " +  LC_DelComments + " ] " +
                "Dated [ " + STRING (LD_SRC_DATE,"99/99/9999") + " ]" .
      RUN DBSysLog IN DQ-LIB1 ("IBP","DEL-BLACKLISTED",60,LC_Work).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO: 
  IF NOT LL_ShowCom THEN
     LC_COmments:HIDDEN = TRUE .
  {incl\TM-Edit.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-FRAME /* Help */
DO:
  {incl\OnHelp.i}
  MESSAGE PERSONS.Word_Index
     VIEW-AS ALERT-BOX INFORMATION.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_MAIN MAIN-WIN
ON CHOOSE OF B_HELP_MAIN IN FRAME MAIN-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ORDER-FRAME
&Scoped-define SELF-NAME B_Help_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help_ORDER MAIN-WIN
ON CHOOSE OF B_Help_ORDER IN FRAME ORDER-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-FRAME /* OK */
DO:
  {incl\TM-OKM.i}
  IF LC_Action = "ADD" THEN DO:
     LC_Work = "PIN  : " + TRIM(STRING(Li_MPIN,">>>>>>>>9")) + " : " + LC_MName + " was set to BLACK LISTED  " + CHR(10) +
               "TYPE [ " + ENTRY (LOOKUP(blacklst.src_type,blacklst.src_type:RADIO-BUTTONS) - 1,blacklst.src_type:RADIO-BUTTONS) + " ] "  + 
               "STATUS [ " + ENTRY (LOOKUP(blacklst.Rec_status,blacklst.Rec_Status:RADIO-BUTTONS) - 1,blacklst.Rec_Status:RADIO-BUTTONS) + " ] " +
               "Dated [ " + STRING (blacklst.Src_Date,"99/99/9999") + " ]" .
     RUN DBSysLog IN DQ-LIB1 ("IBP","NEW-BLACKLISTED",60,LC_Work).
  END.

  IF LC_Action = "Edit" AND 
     ( LC_OLD_Rec_Stat <> BLACKLST.Rec_stat OR
       LC_OLD_Source <> BLACKLST.SOURCE  OR
       LC_OLD_Comments <> BLACKLST.Comments ) THEN DO:

     LC_Work = "PIN  : " + TRIM(STRING(Li_MPIN,">>>>>>>>9")) + " : " + LC_MName +
               " black listed details was Changed  " + CHR(10) +
          (IF (LC_OLD_Rec_Stat <> BLACKLST.Rec_stat) THEN 
               ("STATUS [" + ENTRY (LOOKUP(LC_OLD_Rec_stat,blacklst.Rec_Status:RADIO-BUTTONS) - 1,blacklst.Rec_Status:RADIO-BUTTONS) +
               " ] TO ["   + ENTRY (LOOKUP(blacklst.Rec_status,blacklst.Rec_Status:RADIO-BUTTONS) - 1,blacklst.Rec_Status:RADIO-BUTTONS) + " ]"+ CHR(10) ) 
          ELSE "" ) +
          (IF LC_OLD_Source <> BLACKLST.SOURCE THEN 
               ("SOURCE [ " + LC_OLD_Source + " ] TO [" + BLACKLST.SOURCE + " ]"  + CHR(10))
          ELSE "" ) +
          (IF LC_OLD_Comments <> BLACKLST.Comments THEN 
             ("COMMENTS [ " + LC_OLD_Comments + " ] TO [ " + BLACKLST.Comments + "]" )
          ELSE "" )   .
     RUN DBSysLog IN DQ-LIB1 ("IBP","AMD-BLACKLISTED",20,LC_Work).
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ORDER-FRAME
&Scoped-define SELF-NAME B_OK_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_ORDER MAIN-WIN
ON CHOOSE OF B_OK_ORDER IN FRAME ORDER-FRAME /* OK */
DO:
  {incl\TM-OKORD.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open MAIN-WIN
ON CHOOSE OF B_Open IN FRAME MAIN-FRAME /* View */
DO:
   {incl\TM-Del.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ORDER MAIN-WIN
ON CHOOSE OF B_ORDER IN FRAME MAIN-FRAME /* Order */
DO:
   {incl\TM-Order.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   {incl\TM-Reprt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Comments
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Comments MAIN-WIN
ON LEAVE OF LC_Comments IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Comments MAIN-WIN
ON VALUE-CHANGED OF LC_Comments IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     {incl\TM-Edit.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     {incl\TM-Del.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Add:SENSITIVE = yes THEN DO:
     {incl\TM-Add.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     {incl\TM-Edit.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  {incl\TM-MNVCh.i}
  DO WITH FRAME MAIN-FRAME :
     IF AVAILABLE BLACKLST THEN DO:
        LC_COmments = BLACKLST.Comments .
        DISPLAY {&LIST-1} BLACKLST.Src_Type BLACKLST.Src_Date  .
        IF NOT LL_ShowCom THEN
           LC_COmments:HIDDEN = TRUE .
        ELSE 
           DISPLAY LC_COmments .

        DISABLE {&LIST-1} LC_COmments .
        ASSIGN LC_COmments:READ-ONLY = yes
               LC_COmments:SENSITIVE = yes.
     END.
     ELSE DO:
        HIDE {&LIST-1} BLACKLST.Src_Type BLACKLST.Src_Date LC_COmments .
   END.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BLACKLST.Src_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BLACKLST.Src_Date MAIN-WIN
ON LEAVE OF BLACKLST.Src_Date IN FRAME MAIN-FRAME /* Date */
DO:
  ASSIGN BLACKLST.Src_Type
         LD_Date = DATE({&SELF-NAME}:SCREEN-VALUE) NO-ERROR.
         
  IF ERROR-STATUS:ERROR OR
     LD_Date > TODAY THEN DO:
     MESSAGE "Invalid Date - Please Retry." SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  FIND MAIN-BUFFER WHERE MAIN-BUFFER.PIN = LI_PIN /*BLACKLST.PIN = LI_PIN*/
                     AND MAIN-BUFFER.Src_Type = BLACKLST.Src_Type
                     AND MAIN-BUFFER.Src_Date = LD_Date NO-LOCK NO-ERROR.
  IF AVAILABLE MAIN-BUFFER THEN DO:
     MESSAGE "Record Already Exists with Same Type and Date!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BLACKLST.Src_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BLACKLST.Src_Type MAIN-WIN
ON VALUE-CHANGED OF BLACKLST.Src_Type IN FRAME MAIN-FRAME /* Type */
DO:
   IF LC_Action = "View" THEN DO:
      {incl\NoChgRB.i}
   END.
   ELSE DO:
      ASSIGN {&SELF-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
FIND PERSONS WHERE RECID(PERSONS) = ENTITY-RECID NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN DO:
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.
ASSIGN LI_PIN   = PERSONS.PIN
       LI_MPin  = LI_PIN
       LC_MNAME = {incl\FullName.i}.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
IF NOT VALID-HANDLE(WIN-HANDLE) THEN DO:
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN           = YES
         TITLE            = "Person's Black List Records"
         COLUMN           = 1.57
         ROW              = 1.25
         HEIGHT           = 18.5
         WIDTH            = 108.20 /* 88.86 */
         MAX-HEIGHT       = 18.5
         MAX-WIDTH        = 108.20 /* 88.86 */
         VIRTUAL-HEIGHT   = 18.5
         VIRTUAL-WIDTH    = 108.20 /* 88.86 */
         RESIZE           = yes
         SCROLL-BARS      = yes
         STATUS-AREA      = no
         BGCOLOR          = ?
         FGCOLOR          = ?
         MESSAGE-AREA     = no
         THREE-D          = yes
         SENSITIVE        = yes.
   CURRENT-WINDOW = MAIN-WIN.
END.
ELSE
ASSIGN MAIN-WIN = WIN-HANDLE             /* DO NOT REMOVE */
       CURRENT-WINDOW:TITLE = "Person's Black List Records".
&ELSE
{incl\UIB_NOW.i}                         /* DO NOT REMOVE */
&ENDIF

{incl\TM-Main1.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLb1.i}                   /* TBLMAINT  Template Library #1        */

{root\BlackList.msc}                  /* Address SPECIAL Code */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  HIDE FRAME ORDER-FRAME.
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
  DISPLAY Li_MPIN ORDER-FILL LC_MName LC_Comments 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE BLACKLST THEN 
    DISPLAY BLACKLST.Src_Type BLACKLST.Src_Date BLACKLST.Rec_Status 
          BLACKLST.Source 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done MAIN-BRW 
         BLACKLST.Rec_Status BLACKLST.Source LC_Comments 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER RECT-3 
      WITH FRAME ORDER-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW based on EACH BUTTON's PRIVATE-DATA which 
              holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUB1.i}
  
  /*** Note: In case you wish to add a new Button then insert the
             following lines

  IF MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0 THEN
     ASSIGN B_xxxx:SENSITIVE = yes AND (ENTRY(Pos,B_xxxx:PRIVATE-DATA) = "1")
            B_yyyy:SENSITIVE = yes AND (ENTRY(Pos,B_yyyy:PRIVATE-DATA) = "1")
            etc... .
   ELSE
     ASSIGN B_xxxx:SENSITIVE = no
            B_yyyy:SENSITIVE = no
            etc... .

   where B_xxxx and B_yyyy are new Button Names that will be SENSITIVE
   if the relative Browse contains any record, otherwise it will not.

  ***/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

