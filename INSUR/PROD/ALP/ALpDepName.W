&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  acc\bankbr.w
      PURPOSE:  Banks Branches Table
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 17, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           AlpDepName
&SCOPED-DEFINE MAIN-TABLE       Alpdpnd
&SCOPED-DEFINE MAIN-KEY         Alpdpnd.dp_seq
&SCOPED-DEFINE MAIN-KEY1        
&SCOPED-DEFINE MAIN-LOG         String(Alpdpnd.dp_seq,"999")
&SCOPED-DEFINE MAIN-WHERE       WHERE Alpdpnd.pol_serno = pi_polserno
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     FALSE
&SCOPED-DEFINE MAIN-DISPLAY     
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DEL-MSG        "Dependant: " + string({&MAIN-KEY}) SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-ANXT-P         {&MAIN-KEY}
&SCOPED-DEFINE M-NXT-P          LC_DpName
&SCOPED-DEFINE MANDATORY-LIST   LC_DpName
/* &SCOPED-DEFINE RETURN-LIST      */
/*&SCOPED-DEFINE CAPS-LIST        */
&SCOPED-DEFINE MAIN-VALIDATE    
/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER PI_Polserno  AS INT    NO-UNDO.
    /*DEF INPUT PARAMETER WIN-HANDLE   AS WIDGET-HANDLE NO-UNDO.*/
&ELSE
   DO:
      DEF VAR pi_polserno AS INT NO-UNDO.
      FIND polcom WHERE polcom.pol_serno = 127619 NO-LOCK NO-ERROR.
      IF AVAILABLE polcom THEN pi_polserno = polcom.pol_serno.
                          ELSE pi_polserno = ?.
   END.
&ENDIF


{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

DEF VAR LI_BANK   LIKE BANKS.BANKNO   NO-UNDO.

DEF VAR cBrFormat AS CHAR NO-UNDO.
DEF VAR ll_cancel AS LOG NO-UNDO.
DEF VAR LL_EXIT AS LOG NO-UNDO.


/*{incl\Arabic.i}*/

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
&Scoped-define INTERNAL-TABLES ALPDPND POLCOM

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ALPDPND.Dp_seq ALPDPND.Dp_Name ~
ALPDPND.Dp_DoBirth 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ALPDPND ~
      WHERE ALPDPND.Pol_SerNo = pi_polserno NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ALPDPND ~
      WHERE ALPDPND.Pol_SerNo = pi_polserno NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ALPDPND
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ALPDPND


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}
&Scoped-define QUERY-STRING-MAIN-FRAME FOR EACH POLCOM SHARE-LOCK
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH POLCOM SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME POLCOM


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Edit B_ORDER B_Reports B_HELP Btn_Done ~
MAIN-BRW RECT-105 
&Scoped-Define DISPLAYED-FIELDS ALPDPND.Dp_seq 
&Scoped-define DISPLAYED-TABLES ALPDPND
&Scoped-define FIRST-DISPLAYED-TABLE ALPDPND
&Scoped-Define DISPLAYED-OBJECTS ORDER-FILL LC_DpName LI_PolicyNo ~
LC_Product LC_ProductDes LC_Holder 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL ALPDPND.Dp_seq LC_DpName 
&Scoped-define List-2 LC_DpName 
&Scoped-define List-3 LC_DpName B_OK_MAIN B_Cancel_MAIN 
&Scoped-define List-6 B_Edit MAIN-BRW 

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
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "&Add":L 
     SIZE 5.6 BY 1.24.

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
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "&Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.24.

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
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "&Order":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE LC_DpName AS CHARACTER FORMAT "X(15)" 
     LABEL "Name" 
     VIEW-AS FILL-IN 
     SIZE 38 BY 1.1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LC_Holder AS CHARACTER FORMAT "X(256)":U 
     LABEL "PolicyHolder" 
      VIEW-AS TEXT 
     SIZE 63.8 BY .62 TOOLTIP "Policy Holder"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(3)" 
     LABEL "Product" 
      VIEW-AS TEXT 
     SIZE 8.6 BY .62
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LC_ProductDes AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 54.6 BY .62 TOOLTIP "Insurance Product"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_PolicyNo AS INTEGER FORMAT " >>>>>>>>" INITIAL 0 
     LABEL "Policy No" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 6.8 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE Btn-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 47.2 BY 1.76.

DEFINE RECTANGLE RECT-105
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 105.4 BY 2.1.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 47.2 BY 7.95.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 105.6 BY 1.67.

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
      ALPDPND SCROLLING.

DEFINE QUERY MAIN-FRAME FOR 
      POLCOM SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ALPDPND.Dp_seq COLUMN-LABEL "Seq" FORMAT ">>9":U WIDTH 5
      ALPDPND.Dp_Name FORMAT "X(30)":U WIDTH 35
      ALPDPND.Dp_DoBirth COLUMN-LABEL "DOB" FORMAT "99/99/9999":U
            WIDTH 11
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 57.2 BY 9.62
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE.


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
     B_Open AT ROW 1.52 COL 3.2 HELP
          "View  Selected Record"
     B_Add AT ROW 1.52 COL 9 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.52 COL 14.6 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.52 COL 20.2 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 83.8 HELP
          "Change Order"
     B_Reports AT ROW 1.52 COL 89.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 95 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 101 HELP
          "Exit this Process"
     ORDER-FILL AT ROW 1.67 COL 70 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 5.95 COL 2.4 HELP
          "Select Branch"
     ALPDPND.Dp_seq AT ROW 6.52 COL 66.8 COLON-ALIGNED
          LABEL "Seq"
          VIEW-AS FILL-IN 
          SIZE 6.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_DpName AT ROW 7.86 COL 66.8 COLON-ALIGNED
     B_OK_MAIN AT ROW 14 COL 61 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 14 COL 76.6 HELP
          "Abort Update & Exit"
     B_HELP_MAIN AT ROW 14.05 COL 101.4 HELP
          "Help"
     LI_PolicyNo AT ROW 3.29 COL 91.4 COLON-ALIGNED AUTO-RETURN 
     LC_Product AT ROW 3.33 COL 15.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_ProductDes AT ROW 3.33 COL 27 NO-LABEL
     LC_Holder AT ROW 4.1 COL 3
     TOOLBAR-RECT AT ROW 1.33 COL 2.2
     Btn-RECT AT ROW 13.81 COL 60.6
     RECT-9 AT ROW 5.95 COL 60.6
     RECT-105 AT ROW 3.05 COL 2.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 108.8 BY 15.14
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
         TITLE              = "Dependants Name"
         COLUMN             = 27.6
         ROW                = 7.86
         HEIGHT             = 15.29
         WIDTH              = 110
         MAX-HEIGHT         = 34.29
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 34.29
         VIRTUAL-WIDTH      = 204.8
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



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW ORDER-FILL MAIN-FRAME */
/* SETTINGS FOR RECTANGLE Btn-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn-RECT:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Cancel_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   6                                                                    */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "BANKBR-MAIN".

/* SETTINGS FOR BUTTON B_HELP_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "BANKBR-FORM".

/* SETTINGS FOR BUTTON B_OK_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ALPDPND.Dp_seq IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN LC_DpName IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 3                                                      */
/* SETTINGS FOR FILL-IN LC_Holder IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Product:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LC_ProductDes IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LI_PolicyNo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BROWSE MAIN-BRW IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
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

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.ALPDPND"
     _Options          = "NO-LOCK"
     _Where[1]         = "ALPDPND.Pol_SerNo = pi_polserno"
     _FldNameList[1]   > ims.ALPDPND.Dp_seq
"ALPDPND.Dp_seq" "Seq" ? "integer" ? ? ? ? ? ? no ? no no "5" yes no no "U" "" ""
     _FldNameList[2]   > ims.ALPDPND.Dp_Name
"ALPDPND.Dp_Name" ? "X(30)" "character" ? ? ? ? ? ? no ? no no "35" yes no no "U" "" ""
     _FldNameList[3]   > ims.ALPDPND.Dp_DoBirth
"ALPDPND.Dp_DoBirth" "DOB" ? "date" ? ? ? ? ? ? no ? no no "11" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _TblList          = "ims.POLCOM"
     _Query            is OPENED
*/  /* FRAME MAIN-FRAME */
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
   {incl\TM-Add.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-FRAME /* Cancel */
DO:
  /*{incl\TM-KCLM.i}*/
   MESSAGE "Are You sure You want to cancel this operation?" 
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         TITLE "Aborting Transaction!"
         UPDATE LL_EXIT IN WINDOW {&WINDOW-NAME}.
      IF NOT LL_EXIT THEN RETURN NO-APPLY. 
      ELSE do:
          ASSIGN ll_cancel = TRUE.
          RUN MAIN-AFTER-EDIT.
          APPLY "Entry" TO BROWSE main-brw.
          RETURN NO-APPLY.
      END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   {incl\TM-Del.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
  /* {incl\TM-Edit.i}*/
    RUN MAIN-PRE-EDIT.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-FRAME /* Help */
DO:
   {incl\OnHelp.i}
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
  /*{incl\TM-OKM.i}*/
    ASSIGN ll_cancel = FALSE.
    RUN MAIN-AFTER-EDIT.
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


&Scoped-define SELF-NAME LC_DpName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DpName MAIN-WIN
ON LEAVE OF LC_DpName IN FRAME MAIN-FRAME /* Name */
DO:
  ASSIGN {&self-name}.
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
     /* {incl\TM-Edit.i}*/
      APPLY "Choose" TO B_Edit.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  DO WITH FRAME main-frame:
      {incl\TM-MNVCh.i}
       ASSIGN LC_dpName = Alpdpnd.Dp_Name.
       DISPLAY LC_dpName.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

{incl\TM-Main1.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLb1.i}                   /* TBLMAINT  Template Library #1        */

{insur\Prod\ALp\AlpDepName.msc}                       /*  */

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
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
  THEN DELETE WIDGET MAIN-WIN.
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

  {&OPEN-QUERY-MAIN-FRAME}
  GET FIRST MAIN-FRAME.
  DISPLAY ORDER-FILL LC_DpName LI_PolicyNo LC_Product LC_ProductDes LC_Holder 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ALPDPND THEN 
    DISPLAY ALPDPND.Dp_seq 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Edit B_ORDER B_Reports B_HELP Btn_Done MAIN-BRW RECT-105 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER RECT-3 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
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

