&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER T-CODES FOR CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  TABLES.W
  Description:  System Tables & Codes Maintenance
   Parameters:  Input        <none>
                Output       <none>
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE MODULE           Q-TBL
&SCOPED-DEFINE SUB-MODULE       Q-CODES
&SCOPED-DEFINE MAIN-TABLE       TABLES
&SCOPED-DEFINE MAIN-KEY         TABLES.Tbl_Name
&SCOPED-DEFINE MAIN-LOG         TABLES.Tbl_Name
&SCOPED-DEFINE MAIN-WHERE       WHERE TABLES.Tbl_Name begins "_UWQST-"
&SCOPED-DEFINE MAIN-BY-1        BY TABLES.Tbl_Name
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-NXT-P          {&MAIN-KEY}
&SCOPED-DEFINE M-DESC           TABLES.Tbl_Desc
&SCOPED-DEFINE M-DEL-MSG        "Table: " + {&MAIN-KEY} SKIP(1) ~
      "Note: All of its {&CHILD-TABLE} will be Deleted too!" SKIP(1)~
      "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      True
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no


&SCOPED-DEFINE CHILD-TABLE      CODES
&SCOPED-DEFINE CHILD-RELKEY     CODES.Tbl_Name
&SCOPED-DEFINE CHILD-KEY        CODES.Code
&SCOPED-DEFINE CHILD-LOG        CODES.Tbl_Name + "-" + CODES.Code
&SCOPED-DEFINE CHILD-WHERE-DEL  WHERE CODES.Tbl_Name = TABLES.Tbl_Name
&SCOPED-DEFINE CHILD-WHERE      WHERE CODES.Tbl_Name = TABLES.Tbl_Name NO-LOCK, ~
                                EACH UWQSTION WHERE UWQSTION.UR_Code = LC_TYPE ~
                                               AND  UWQSTION.QS_CODE =  CODES.CODE ~
                                               AND  UWQSTION.QS_Scode = "00"
&SCOPED-DEFINE CHILD-BY-1       BY CODES.Eng_Short
&SCOPED-DEFINE CHILD-BY-2       BY CODES.Tbl_Name BY CODES.Eng_Full
&SCOPED-DEFINE CHILD-ADD-ONE    False
&SCOPED-DEFINE CKL              {&CHILD-KEY}
&SCOPED-DEFINE ACK              {&CHILD-RELKEY} = {&MAIN-KEY}
&SCOPED-DEFINE C-DEL-MSG        "Table: " + {&MAIN-KEY}  SKIP(1)~
                                " Code: " + {&CHILD-KEY} SKIP(1)~
                                "Proceed with DELETE"
&SCOPED-DEFINE CKOFF            {&CHILD-KEY}:SENSITIVE = no  
&SCOPED-DEFINE C-NXT-P          CODES.CODE
&SCOPED-DEFINE CHILD-DISPLAY    TABLES.Tbl_Name

&SCOPED-DEFINE CAPS-LIST        TABLES.Tbl_Name, CODES.Code
&SCOPED-DEFINE MANDATORY-LIST   Tbl_Name
&SCOPED-DEFINE RETURN-LIST      rd-type
&SCOPED-DEFINE NUM-ONLY-LIST    CODES.Eng_Short

/* PARAMETERS DEFINITIONS:                                                    */


{incl\TM-Init.i}                /* Define & Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
/*        LC_ORDLST_MAIN        = "Table Name,1"                                    */
/*        LI_ORD_CHILD          = 2                       /* 2 Indexes for CHILD */ */
/*        LC_ORDLST_CHILD       = "Code,1,Description,2"                            */
/*        LL_CHILD_ORDER        = True                    /* Primary Index */       */
/*        LL_CHILD_ORDER        = False                   /* User-Selected Index */ */
       .

/* APPLICATION LOCAL VARIABLES:                                               */

DEF VAR LC_TblList AS CHAR NO-UNDO.
DEF VAR LC_TYPE    AS CHAR NO-UNDO.
DEF BUFFER B-CODES   FOR CODES.
DEF BUFFER B-T-CODES FOR CODES.  
DEF VAR LC_PROD      AS CHAR    NO-UNDO.
DEF VAR LC_TYPES     AS CHAR    NO-UNDO.
DEF VAR LL_ANSWER    AS LOG     NO-UNDO.
DEF VAR LC_ED_ENG    AS CHAR    NO-UNDO.
DEF VAR LC_ED_FRN    AS CHAR    NO-UNDO.
DEF VAR LC_ED_ARB    AS CHAR    NO-UNDO.
DEF VAR ld_del_tbl   AS CHAR    NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CODES UWQSTION T-CODES PRODUCT TABLES

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW CODES.Eng_Short CODES.Code 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define QUERY-STRING-CHILD-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = TABLES.TBL_NAME NO-LOCK, ~
      EACH UWQSTION WHERE UWQSTION.UR_Code = LC_TYPE ~
AND  UWQSTION.QS_CODE =  CODES.CODE  ~
AND  UWQSTION.QS_Scode = "00" NO-LOCK ~
    BY CODES.Eng_Short
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = TABLES.TBL_NAME NO-LOCK, ~
      EACH UWQSTION WHERE UWQSTION.UR_Code = LC_TYPE ~
AND  UWQSTION.QS_CODE =  CODES.CODE  ~
AND  UWQSTION.QS_Scode = "00" NO-LOCK ~
    BY CODES.Eng_Short.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW CODES UWQSTION
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW CODES
&Scoped-define SECOND-TABLE-IN-QUERY-CHILD-BRW UWQSTION


/* Definitions for BROWSE LINK-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-LINK-BRW T-CODES.Code PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-LINK-BRW 
&Scoped-define QUERY-STRING-LINK-BRW FOR EACH T-CODES ~
      WHERE T-CODES.Tbl_Name = "_UWREQ-LINK"  ~
AND T-CODES.Eng_Short = ENTRY(2,TABLES.TBL_NAME,"-") NO-LOCK, ~
      EACH PRODUCT WHERE PRODUCT.Product = ENTRY(2,T-CODES.CODE,"-") NO-LOCK
&Scoped-define OPEN-QUERY-LINK-BRW OPEN QUERY LINK-BRW FOR EACH T-CODES ~
      WHERE T-CODES.Tbl_Name = "_UWREQ-LINK"  ~
AND T-CODES.Eng_Short = ENTRY(2,TABLES.TBL_NAME,"-") NO-LOCK, ~
      EACH PRODUCT WHERE PRODUCT.Product = ENTRY(2,T-CODES.CODE,"-") NO-LOCK.
&Scoped-define TABLES-IN-QUERY-LINK-BRW T-CODES PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-LINK-BRW T-CODES
&Scoped-define SECOND-TABLE-IN-QUERY-LINK-BRW PRODUCT


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ENTRY (2,ims.TABLES.Tbl_Name,"-") ~
TABLES.Tbl_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH TABLES ~
      WHERE TABLES.Tbl_Name begins "_UWQST-" NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH TABLES ~
      WHERE TABLES.Tbl_Name begins "_UWQST-" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW TABLES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW TABLES


/* Definitions for FRAME FRAME-link                                     */
&Scoped-define QUERY-STRING-FRAME-link FOR EACH T-CODES SHARE-LOCK
&Scoped-define OPEN-QUERY-FRAME-link OPEN QUERY FRAME-link FOR EACH T-CODES SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-FRAME-link T-CODES
&Scoped-define FIRST-TABLE-IN-QUERY-FRAME-link T-CODES


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-LINK-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CODES.Code 
&Scoped-define ENABLED-TABLES CODES
&Scoped-define FIRST-ENABLED-TABLE CODES
&Scoped-Define ENABLED-OBJECTS ED-ENG T-ENG ED-FRN T-frn ED-ARB T-arb ~
F_Short B_OK_CHILD B_Cancel_CHILD BN_First_Child BN_Prev_Child ~
BN_Next_Child BN_Last_Child B_HELP_CHILD 
&Scoped-Define DISPLAYED-FIELDS TABLES.Tbl_Name CODES.Code 
&Scoped-define DISPLAYED-TABLES TABLES CODES
&Scoped-define FIRST-DISPLAYED-TABLE TABLES
&Scoped-define SECOND-DISPLAYED-TABLE CODES
&Scoped-Define DISPLAYED-OBJECTS ED-ENG T-ENG ED-FRN T-frn ED-ARB T-arb ~
F_Short 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 
&Scoped-define List-2 TABLES.Tbl_Desc 
&Scoped-define List-3 F_Short 
&Scoped-define List-5 cb_Prod 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN_First_Child 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Last_Child 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Next_Child 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Prev_Child 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_CHILD AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38.

DEFINE BUTTON B_HELP_CHILD 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK_CHILD AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE ED-ARB AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 80.8 BY 2.52
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE ED-ENG AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 80.8 BY 2.52
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE ED-FRN AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 81 BY 2.52
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE F_Short AS INTEGER FORMAT "99" INITIAL 0 
     LABEL "Order" 
     VIEW-AS FILL-IN 
     SIZE 5.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 101.2 BY 1.86.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 101.2 BY 10.29.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 101.6 BY 1.71.

DEFINE VARIABLE T-arb AS LOGICAL INITIAL no 
     LABEL "Overwrite" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.6 BY .81 NO-UNDO.

DEFINE VARIABLE T-ENG AS LOGICAL INITIAL no 
     LABEL "Overwrite" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.6 BY .81 NO-UNDO.

DEFINE VARIABLE T-frn AS LOGICAL INITIAL no 
     LABEL "Overwrite" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.6 BY .81 NO-UNDO.

DEFINE BUTTON B_CANCEL_GEN DEFAULT 
     IMAGE-UP FILE "ICONS\cancel-u":U
     IMAGE-DOWN FILE "ICONS\cancel-d":U
     IMAGE-INSENSITIVE FILE "ICONS\cancel":U
     LABEL "CANCEL" 
     SIZE 15.2 BY 1.38.

DEFINE BUTTON B_OK_GEN AUTO-GO DEFAULT 
     IMAGE-UP FILE "ICONS\ok-u":U
     IMAGE-DOWN FILE "ICONS\ok-d":U
     IMAGE-INSENSITIVE FILE "ICONS\ok-h":U
     LABEL "OK" 
     SIZE 15.2 BY 1.38.

DEFINE VARIABLE cb_Prod AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 50.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE CB_TYPE AS CHARACTER FORMAT "X(256)":U 
     LABEL "Type" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 27 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_del_LINK 
     LABEL "&Delete Link" 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_LINK 
     LABEL "&Add Link" 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "Order":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 3.6 BY .33
     FGCOLOR 8 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-151
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 71.2 BY 9.67.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 127.4 BY 1.86
     BGCOLOR 8 .

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE RD-TYPE AS CHARACTER INITIAL "M" 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Medical", "M",
"Special", "S"
     SIZE 32.8 BY 1.1 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 70.4 BY 1.81.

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
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CHILD-BRW FOR 
      CODES, 
      UWQSTION SCROLLING.

DEFINE QUERY LINK-BRW FOR 
      T-CODES, 
      PRODUCT SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      TABLES SCROLLING.

DEFINE QUERY FRAME-link FOR 
      T-CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      CODES.Eng_Short COLUMN-LABEL "Order" FORMAT "X(4)":U WIDTH 7
      CODES.Code COLUMN-LABEL "Question" FORMAT "X(10)":U COLUMN-FGCOLOR 4 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 23 BY 9.62
         BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE BROWSE LINK-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS LINK-BRW MAIN-WIN _STRUCTURED
  QUERY LINK-BRW NO-LOCK DISPLAY
      T-CODES.Code FORMAT "X(12)":U
      PRODUCT.Prod_Desc FORMAT "X(38)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 55.6 BY 6.14
         BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ENTRY (2,ims.TABLES.Tbl_Name,"-") COLUMN-LABEL "Code" FORMAT "X(3)":U
      TABLES.Tbl_Desc FORMAT "X(21)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 32.2 BY 9.62
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.43 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.43 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.43 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.43 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.43 COL 105.6 HELP
          "Set Display Order"
     B_Reports AT ROW 1.43 COL 111.2 HELP
          "Generate Reports"
     B_HELP AT ROW 1.43 COL 116.8 HELP
          "Help"
     Btn_Done AT ROW 1.43 COL 122.4 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 3.29 COL 2.8 HELP
          "Select Code"
     CHILD-BRW AT ROW 3.29 COL 35.2
     ED-ENG AT ROW 4 COL 72.4 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 55.2 BY 2.52
          BGCOLOR 15 FGCOLOR 1 FONT 4
     T-ENG AT ROW 4.91 COL 59
          LABEL "Overwrite"
          VIEW-AS TOGGLE-BOX
          SIZE 13.2 BY .81
          FONT 4
     ED-FRN AT ROW 6.71 COL 72.4 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 55.2 BY 2.52
          BGCOLOR 15 FGCOLOR 1 FONT 4
     T-frn AT ROW 7.67 COL 59
          LABEL "Overwrite"
          VIEW-AS TOGGLE-BOX
          SIZE 13 BY .81
          FONT 4
     ED-ARB AT ROW 9.57 COL 72.4 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 55.2 BY 2.52
          BGCOLOR 15 FGCOLOR 1 FONT 4
     T-arb AT ROW 10.38 COL 58.8
          LABEL "Overwrite"
          VIEW-AS TOGGLE-BOX
          SIZE 13.2 BY .81
          FGCOLOR 0 FONT 4
     LINK-BRW AT ROW 13.86 COL 2.8
     B_LINK AT ROW 13.95 COL 59.4 HELP
          "Add Link"
     B_del_LINK AT ROW 15.33 COL 59.2 HELP
          "Delete Link"
     ORDER-FILL AT ROW 1.52 COL 70 COLON-ALIGNED NO-LABEL
     RECT-151 AT ROW 3.29 COL 58.4
     TOOLBAR-RECT AT ROW 1.14 COL 2.4
     "English" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 4.14 COL 59
          FGCOLOR 1 FONT 4
     "French" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 6.86 COL 59
          FGCOLOR 1 FONT 4
     "Arabic" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 9.62 COL 59.4
          FGCOLOR 1 FONT 4
     "Questions" VIEW-AS TEXT
          SIZE 10.6 BY .67 AT ROW 3.05 COL 59.6
          FGCOLOR 4 FONT 4
     "Link" VIEW-AS TEXT
          SIZE 5.6 BY .67 AT ROW 12.95 COL 3.6
          FGCOLOR 4 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 129.6 BY 19.33
         FONT 8.

DEFINE FRAME FRAME-link
     CB_TYPE AT ROW 1.52 COL 10.8 COLON-ALIGNED
     cb_Prod AT ROW 2.86 COL 10.6 COLON-ALIGNED
     B_OK_GEN AT ROW 5.19 COL 6.2 HELP
          "CREATE RECORDS AND EXIT"
     B_CANCEL_GEN AT ROW 5.24 COL 24.2 HELP
          "ABORT AND EXIT"
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 59.6 ROW 13.24
         SIZE 66 BY 6.76
         TITLE "Link Detail".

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
         AT COL 34.2 ROW 7.05
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME CHILD-UPDATE-FRAME
     TABLES.Tbl_Name AT ROW 1.57 COL 18.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 27 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CODES.Code AT ROW 1.62 COL 74.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 24.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     ED-ENG AT ROW 3.91 COL 20.6 NO-LABEL
     T-ENG AT ROW 4.81 COL 4
     ED-FRN AT ROW 6.62 COL 20.4 NO-LABEL
     T-frn AT ROW 7.57 COL 4
     ED-ARB AT ROW 9.48 COL 20.4 NO-LABEL
     T-arb AT ROW 10.24 COL 4
     F_Short AT ROW 12.33 COL 93.8 COLON-ALIGNED HELP
          "English Short Description" DEBLANK  AUTO-RETURN 
     B_OK_CHILD AT ROW 14.14 COL 3.6 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 14.14 COL 21 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 14.14 COL 72
     BN_Prev_Child AT ROW 14.14 COL 77.6
     BN_Next_Child AT ROW 14.14 COL 83.2
     BN_Last_Child AT ROW 14.14 COL 88.8
     B_HELP_CHILD AT ROW 14.14 COL 95.8 HELP
          "Help"
     RECT-7 AT ROW 1.24 COL 2.2
     RECT-2 AT ROW 13.91 COL 2.2
     RECT-6 AT ROW 3.43 COL 2.2
     "Questions" VIEW-AS TEXT
          SIZE 13 BY .67 AT ROW 3.1 COL 3.8
          FGCOLOR 1 
     "English" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 4.05 COL 4.4
          FGCOLOR 1 
     "French" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 6.86 COL 4.4
          FGCOLOR 1 
     "Arabic" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 9.52 COL 4.4
          FGCOLOR 1 
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 10.4 ROW 2.19
         SIZE 104 BY 16
         FONT 8
         TITLE "Questionnaire":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     TABLES.Tbl_Name AT ROW 1.24 COL 18.8 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(3)"
          VIEW-AS FILL-IN 
          SIZE 10.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     TABLES.Tbl_Desc AT ROW 2.48 COL 18.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 48.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     RD-TYPE AT ROW 4 COL 21.2 NO-LABEL
     B_OK_MAIN AT ROW 5.81 COL 4.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 5.81 COL 20.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 5.81 COL 41.8
     BN_Prev_Main AT ROW 5.81 COL 47.4
     BN_Next_Main AT ROW 5.81 COL 53
     BN_Last_Main AT ROW 5.81 COL 58.6
     B_HELP_MAIN AT ROW 5.81 COL 65.2 HELP
          "Help"
     RECT-1 AT ROW 5.57 COL 2.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 25.4 ROW 5.14
         SIZE 76 BY 7.86
         FONT 8
         TITLE "Questionnaire Types":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-CODES B "?" ? ims CODES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Update Questions"
         COLUMN             = 15
         ROW                = 4.43
         HEIGHT             = 19.43
         WIDTH              = 129.6
         MAX-HEIGHT         = 26.62
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.62
         VIRTUAL-WIDTH      = 160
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
/* REPARENT FRAME */
ASSIGN FRAME FRAME-link:FRAME = FRAME MAIN-FRAME:HANDLE.

/* SETTINGS FOR FRAME CHILD-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME CHILD-UPDATE-FRAME:MOVABLE          = TRUE
       FRAME CHILD-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "CODES-FORM".

/* SETTINGS FOR FILL-IN F_Short IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TABLES.Tbl_Name IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME FRAME-link
                                                                        */
/* SETTINGS FOR COMBO-BOX cb_Prod IN FRAME FRAME-link
   5                                                                    */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Btn_Done MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW MAIN-BRW MAIN-FRAME */
/* BROWSE-TAB LINK-BRW FRAME-link MAIN-FRAME */
ASSIGN 
       B_del_LINK:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "delete-Link".

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "TABLES-MAIN".

ASSIGN 
       B_LINK:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Add-Link".

ASSIGN 
       ED-ARB:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

ASSIGN 
       ED-ENG:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

ASSIGN 
       ED-FRN:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-151 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN TABLES.Tbl_Desc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN TABLES.Tbl_Name IN FRAME MAIN-UPDATE-FRAME
   EXP-FORMAT                                                           */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME ORDER-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "ims.CODES,ims.UWQSTION WHERE ims.CODES ..."
     _Options          = "NO-LOCK"
     _OrdList          = "ims.CODES.Eng_Short|yes"
     _Where[1]         = "CODES.Tbl_Name = TABLES.TBL_NAME"
     _JoinCode[2]      = "UWQSTION.UR_Code = LC_TYPE
AND  UWQSTION.QS_CODE =  CODES.CODE 
AND  UWQSTION.QS_Scode = ""00"""
     _FldNameList[1]   > ims.CODES.Eng_Short
"CODES.Eng_Short" "Order" "X(4)" "character" ? ? ? ? ? ? no ? no no "7" yes no no "U" "" ""
     _FldNameList[2]   > ims.CODES.Code
"CODES.Code" "Question" "X(10)" "character" ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME CHILD-UPDATE-FRAME
/* Query rebuild information for FRAME CHILD-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME CHILD-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME FRAME-link
/* Query rebuild information for FRAME FRAME-link
     _TblList          = "Temp-Tables.T-CODES"
     _Query            is OPENED
*/  /* FRAME FRAME-link */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE LINK-BRW
/* Query rebuild information for BROWSE LINK-BRW
     _TblList          = "T-CODES,ims.PRODUCT WHERE T-CODES ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "T-CODES.Tbl_Name = ""_UWREQ-LINK"" 
AND T-CODES.Eng_Short = ENTRY(2,TABLES.TBL_NAME,""-"")"
     _JoinCode[2]      = "ims.PRODUCT.Product = ENTRY(2,T-CODES.CODE,""-"")"
     _FldNameList[1]   > Temp-Tables.T-CODES.Code
"T-CODES.Code" ? "X(12)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" ? "X(38)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE LINK-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.TABLES"
     _Options          = "NO-LOCK"
     _Where[1]         = "TABLES.Tbl_Name begins ""_UWQST-"""
     _FldNameList[1]   > "_<CALC>"
"ENTRY (2,ims.TABLES.Tbl_Name,""-"")" "Code" "X(3)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.TABLES.Tbl_Desc
"TABLES.Tbl_Desc" ? "X(21)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME ORDER-FRAME
/* Query rebuild information for FRAME ORDER-FRAME
     _Query            is NOT OPENED
*/  /* FRAME ORDER-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME CHILD-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON ENTRY OF FRAME CHILD-UPDATE-FRAME /* Questionnaire */
DO:
  RUN child_display.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME CHILD-UPDATE-FRAME /* Questionnaire */
DO:
  APPLY "CHOOSE" TO B_HELP_CHILD.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* Questionnaire Types */
DO:
  IF LC_ACTION <> "ADD" THEN DO:
      FIND B-CODES WHERE B-CODES.TBL_NAME = "_UWREQ-QSTION"
                     AND B-CODES.CODE     = ENTRY(2,TABLES.TBL_NAME,"-")
                   NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-CODES THEN DO:
          MESSAGE "Record Is Missing From Sysytem Table".
          RETURN NO-APPLY.
      END.
      ASSIGN RD-TYPE:SCREEN-VALUE = B-CODES.Eng_Short
             TABLES.TBL_NAME:SCREEN-VALUE = ENTRY(2,TABLES.TBL_NAME,"-").
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Questionnaire Types */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ORDER-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDER-FRAME MAIN-WIN
ON END-ERROR OF FRAME ORDER-FRAME /* Set Order To */
DO:
  APPLY "CHOOSE" TO B_Cancel_ORDER.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDER-FRAME MAIN-WIN
ON GO OF FRAME ORDER-FRAME /* Set Order To */
DO:
  FRAME MAIN-FRAME:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDER-FRAME MAIN-WIN
ON HELP OF FRAME ORDER-FRAME /* Set Order To */
DO:
  APPLY "CHOOSE" TO B_Help_ORDER.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_First_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Child MAIN-WIN
ON CHOOSE OF BN_First_Child IN FRAME CHILD-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_First_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Main MAIN-WIN
ON CHOOSE OF BN_First_Main IN FRAME MAIN-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Last_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Child MAIN-WIN
ON CHOOSE OF BN_Last_Child IN FRAME CHILD-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Next_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Child MAIN-WIN
ON CHOOSE OF BN_Next_Child IN FRAME CHILD-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Prev_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Child MAIN-WIN
ON CHOOSE OF BN_Prev_Child IN FRAME CHILD-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Done */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   IF LC_FOCUS = "C" 
      THEN APPLY "ENTRY" TO CHILD-BRW IN FRAME MAIN-FRAME.
   {incl\TM-ADD.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_CHILD MAIN-WIN
ON CHOOSE OF B_Cancel_CHILD IN FRAME CHILD-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KclC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME FRAME-link
&Scoped-define SELF-NAME B_CANCEL_GEN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_CANCEL_GEN MAIN-WIN
ON CHOOSE OF B_CANCEL_GEN IN FRAME FRAME-link /* CANCEL */
DO:
{INCL\TM-ANYBT.I}
FRAME FRAME-link:VISIBLE  = NO.
FRAME MAIN-FRAME:VISIBLE = YES.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KclM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
    {incl\TM-Del.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_del_LINK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_del_LINK MAIN-WIN
ON CHOOSE OF B_del_LINK IN FRAME MAIN-FRAME /* Delete Link */
DO:
  MESSAGE "Are you sure you want to delete this Link?"
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         UPDATE LL_ANSWER.
  IF NOT LL_ANSWER THEN RETURN NO-APPLY.

  FIND CURRENT T-CODES EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
  IF NOT AVAILABLE T-CODES THEN DO:
      MESSAGE "Not Available Record".
      RETURN NO-APPLY.
  END.
  DELETE T-CODES.
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   {incl\TM-Edit.i}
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_HELP_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_CHILD MAIN-WIN
ON CHOOSE OF B_HELP_CHILD IN FRAME CHILD-UPDATE-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_HELP_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_MAIN MAIN-WIN
ON CHOOSE OF B_HELP_MAIN IN FRAME MAIN-UPDATE-FRAME /* Help */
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
&Scoped-define SELF-NAME B_LINK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_LINK MAIN-WIN
ON CHOOSE OF B_LINK IN FRAME MAIN-FRAME /* Add Link */
DO:
FRAME MAIN-FRAME:VISIBLE  = NO.
FRAME FRAME-link:VISIBLE  = YES.
APPLY "ENTRY" TO FRAME FRAME-link.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_CHILD MAIN-WIN
ON CHOOSE OF B_OK_CHILD IN FRAME CHILD-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OkC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME FRAME-link
&Scoped-define SELF-NAME B_OK_GEN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_GEN MAIN-WIN
ON CHOOSE OF B_OK_GEN IN FRAME FRAME-link /* OK */
DO:
RUN UPD_RETURN.
IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
FRAME FRAME-link:VISIBLE  = NO.
FRAME MAIN-FRAME:VISIBLE = YES.
APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OkM.i}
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
   {incl\TM-Open.i}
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


&Scoped-define FRAME-NAME FRAME-link
&Scoped-define SELF-NAME cb_Prod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cb_Prod MAIN-WIN
ON VALUE-CHANGED OF cb_Prod IN FRAME FRAME-link /* Product */
DO: 
    ASSIGN {&SELF-NAME}.
   {incl\GETCOMBO.I LC_PROD CB_PROD}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_TYPE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_TYPE MAIN-WIN
ON VALUE-CHANGED OF CB_TYPE IN FRAME FRAME-link /* Type */
DO:
   ASSIGN {&SELF-NAME}.
   {incl\GETCOMBO.I LC_TYPES CB_TYPE}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON CTRL-J OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN DO:
      {incl\TM-Edit.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON DELETE-CHARACTER OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE = yes THEN DO:
      {incl\TM-DEL.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON ENTRY OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
    {incl/tm-chent.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON INSERT-MODE OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE = yes THEN DO:
      {incl\TM-Add.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN DO:
      {incl\TM-Edit.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RETURN OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN DO:
      {incl\TM-Open.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN DO:
      {incl\TM-Open.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON VALUE-CHANGED OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-CHVCh.i}
   RUN FLD_DISPLAY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME CODES.Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Code MAIN-WIN
ON LEAVE OF CODES.Code IN FRAME CHILD-UPDATE-FRAME /* Code */
DO:
   &SCOPED-DEFINE CHILD-UNIQUE CHILD-BUFFER.Tbl_Name = CODES.Tbl_Name AND ~
                               CHILD-BUFFER.Code     = {&SELF-NAME}:SCREEN-VALUE
   {incl\TM-CUniq.i}
   &UNDEFINE CHILD-UNIQUE
   
   FIND UWQSTION WHERE UWQSTION.UR_Code = LC_TYPE
                   AND UWQSTION.QS_CODE =  CODES.CODE 
                   AND UWQSTION.QS_Scode = "00" NO-LOCK NO-ERROR.
      
    IF NOT AVAILABLE UWQSTION THEN DO:  
        MESSAGE "Unavailable QUESTION".
        RETURN NO-APPLY.               
    END.                               
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ED-ARB
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ED-ARB MAIN-WIN
ON LEAVE OF ED-ARB IN FRAME CHILD-UPDATE-FRAME
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ED-ENG
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ED-ENG MAIN-WIN
ON LEAVE OF ED-ENG IN FRAME CHILD-UPDATE-FRAME
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ED-FRN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ED-FRN MAIN-WIN
ON LEAVE OF ED-FRN IN FRAME CHILD-UPDATE-FRAME
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_Short
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_Short MAIN-WIN
ON LEAVE OF F_Short IN FRAME CHILD-UPDATE-FRAME /* Order */
DO:
    /*must be unique*/
    ASSIGN {&SELF-NAME}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME LINK-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LINK-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LINK-BRW MAIN-WIN
ON VALUE-CHANGED OF LINK-BRW IN FRAME MAIN-FRAME
DO:
  ASSIGN LC_FOCUS = "T".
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
     {incl\TM-DEL.i}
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
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     {incl\TM-Open.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     {incl\TM-Open.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  {incl\TM-MNVCh.i}
  FIND B-CODES WHERE B-CODES.TBL_NAME = "_UWREQ-QSTION"
                    AND B-CODES.CODE     = ENTRY(2,TABLES.TBL_NAME,"-")
                   NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-CODES THEN DO:
          MESSAGE "Record Is Missing From Sysytem Table".
          RETURN NO-APPLY.
      END.
  ASSIGN LC_TYPE = B-CODES.Eng_Short.
  RUN Fill-type.
  APPLY "VALUE-CHANGED" TO CHILD-BRW.
  {&OPEN-QUERY-LINK-BRW}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME RD-TYPE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RD-TYPE MAIN-WIN
ON VALUE-CHANGED OF RD-TYPE IN FRAME MAIN-UPDATE-FRAME
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME T-arb
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-arb MAIN-WIN
ON VALUE-CHANGED OF T-arb IN FRAME CHILD-UPDATE-FRAME /* Overwrite */
DO:
  ASSIGN {&SELF-NAME}
         ED-ARB:SENSITIVE = T-ARB.
  IF NOT T-ARB THEN ASSIGN ED-Arb:SCREEN-VALUE = UWQSTION.QS_ADESC
                           ED-ARB.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME T-arb
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-arb MAIN-WIN
ON VALUE-CHANGED OF T-arb IN FRAME MAIN-FRAME /* Overwrite */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME T-ENG
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ENG MAIN-WIN
ON VALUE-CHANGED OF T-ENG IN FRAME CHILD-UPDATE-FRAME /* Overwrite */
DO:
  ASSIGN {&SELF-NAME}
         ED-ENG:SENSITIVE  = (T-ENG).
  IF NOT T-ENG THEN ASSIGN ED-ENG:SCREEN-VALUE = UWQSTION.QS_DESC
                           ED-ENG.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME T-ENG
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ENG MAIN-WIN
ON VALUE-CHANGED OF T-ENG IN FRAME MAIN-FRAME /* Overwrite */
DO:
 {INCL\NOCHGTB.I}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-frn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-frn MAIN-WIN
ON VALUE-CHANGED OF T-frn IN FRAME MAIN-FRAME /* Overwrite */
DO:
{INCL\NOCHGTB.I}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME T-frn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-frn MAIN-WIN
ON VALUE-CHANGED OF T-frn IN FRAME CHILD-UPDATE-FRAME /* Overwrite */
DO:
  ASSIGN {&SELF-NAME}
         ED-FRN:SENSITIVE = T-FRN.
  IF NOT T-FRN THEN ASSIGN ED-Frn:SCREEN-VALUE = UWQSTION.QS_FDESC
                           ED-FRN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME TABLES.Tbl_Desc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TABLES.Tbl_Desc MAIN-WIN
ON LEAVE OF TABLES.Tbl_Desc IN FRAME MAIN-UPDATE-FRAME /* Description */
DO:
   {incl\NotEmpty.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TABLES.Tbl_Name
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TABLES.Tbl_Name MAIN-WIN
ON LEAVE OF TABLES.Tbl_Name IN FRAME MAIN-UPDATE-FRAME /* Table */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.Tbl_Name = {&SELF-NAME}:SCREEN-VALUE
   {incl\TM-MUNIQ.i}
   {incl\NotEmpty.i}
   &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
ASSIGN CHILD-BRW:NUM-LOCKED-COLUMNS = 1.
RUN Open_Query.
RUN Fill-prod.



/* OPEN QUERY MAIN-BRW              */
/*      FOR EACH TABLES             */
/*          {&MAIN-WHERE} NO-LOCK.  */

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

{insur\re\Uwqst_upd.msc}            /* MAIN  Table SPECIAL Code - Void file */
{insur\re\Uwqst_upd.csc}            /* CHILD Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE child_display MAIN-WIN 
PROCEDURE child_display :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME CHILD-UPDATE-FRAME:
/*     FIND UWQSTION WHERE UWQSTION.UR_Code  = RD-TYPE    */
/*                     AND UWQSTION.QS_CODE  = CODES.CODE */
/*                     AND UWQSTION.QS_Scode = "00"       */
/*                   NO-LOCK NO-ERROR.                    */
/*     IF NOT AVAILABLE UWQSTION THEN DO:                 */
/*         ASSIGN ED-ENG:SCREEN-VALUE = "."               */
/*                ED-Frn:SCREEN-VALUE = "."               */
/*                ED-Arb:SCREEN-VALUE = "."               */
/*                T-ENG:SCREEN-VALUE  = STRING(TRUE)      */
/*                T-Frn:SCREEN-VALUE  = STRING(TRUE)      */
/*                T-Arb:SCREEN-VALUE  = STRING(TRUE).     */
/*     END.                                               */
    ASSIGN ED-ENG:SCREEN-VALUE = (IF CODES.Eng_Full = "." THEN UWQSTION.QS_DESC  ELSE CODES.Eng_Full)
           ED-Frn:SCREEN-VALUE = (IF CODES.Frn_Full = "." THEN UWQSTION.QS_FDESC ELSE CODES.Frn_Full)
           ED-Arb:SCREEN-VALUE = (IF CODES.Arb_Full = "." THEN UWQSTION.QS_ADESC ELSE CODES.Arb_Full)
           T-ENG:SCREEN-VALUE  = (IF CODES.Eng_Full <> "." THEN STRING(TRUE)  ELSE STRING(FALSE))
           T-Frn:SCREEN-VALUE  = (IF CODES.Frn_Full <> "." THEN STRING(TRUE)  ELSE STRING(FALSE))
           T-Arb:SCREEN-VALUE  = (IF CODES.Arb_Full <> "." THEN STRING(TRUE)  ELSE STRING(FALSE))
           F_SHORT:SCREEN-VALUE = CODES.Eng_Short
           F_SHORT
           t-eng
           T-FRN
           T-ARB
           ED-ENG
           ED-FRN
           ED-ARB.
    
    ASSIGN ED-ENG:SENSITIVE = (T-ENG AND LC_ACTION <> "VIEW")
           ED-Frn:SENSITIVE = (T-Frn AND LC_ACTION <> "VIEW")
           ED-Arb:SENSITIVE = (T-Arb AND LC_ACTION <> "VIEW")
           T-ENG:SENSITIVE  = (LC_ACTION <> "VIEW")
           T-Frn:SENSITIVE  = (LC_ACTION <> "VIEW")
           T-Arb:SENSITIVE  = (LC_ACTION <> "VIEW").
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CREATE_TBLS MAIN-WIN 
PROCEDURE CREATE_TBLS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/******************* CREATE THE CODES RECORD FOR THE NEW TABLE CODE**********/
/* FOR EACH UWQSTION WHERE UWQSTION.UR_Code = RD-TYPE NO-LOCK:     */
/*     CREATE CODES.                                               */
/*         ASSIGN  CODES.TBL_NAME  = TABLES.Tbl_Name               */
/*                 CODES.CODE      = ENTRY(2,TABLES.Tbl_Name,"-")  */
/*                 CODES.Eng_Full  = "."                           */
/*                 CODES.Arb_Full  = "."                           */
/*                 CODES.Frn_Full  = "."                           */
/*                 CODES.Eng_Short = UWQSTION.QS_ORDER.            */
/* END.                                                            */
/****************** CREATE CODES RECORD FOR TABLE _UWREQ-QSTION**************/
CREATE CODES.
     ASSIGN CODES.TBL_NAME  = "_UWREQ-QSTION"
            CODES.CODE      = ENTRY(2,TABLES.Tbl_Name,"-")
            CODES.Eng_Full  = TABLES.Tbl_Desc
            CODES.Eng_Short = RD-TYPE.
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
  DISPLAY ED-ENG T-ENG ED-FRN T-frn ED-ARB T-arb ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW CHILD-BRW ED-ENG T-ENG ED-FRN T-frn ED-ARB T-arb LINK-BRW 
         B_LINK B_del_LINK 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY ED-ENG T-ENG ED-FRN T-frn ED-ARB T-arb F_Short 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CODES THEN 
    DISPLAY CODES.Code 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE TABLES THEN 
    DISPLAY TABLES.Tbl_Name 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE CODES.Code ED-ENG T-ENG ED-FRN T-frn ED-ARB T-arb F_Short B_OK_CHILD 
         B_Cancel_CHILD BN_First_Child BN_Prev_Child BN_Next_Child 
         BN_Last_Child B_HELP_CHILD 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  FRAME CHILD-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY RD-TYPE 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE TABLES THEN 
    DISPLAY TABLES.Tbl_Name TABLES.Tbl_Desc 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE TABLES.Tbl_Name TABLES.Tbl_Desc RD-TYPE B_OK_MAIN B_Cancel_MAIN 
         BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
         RECT-1 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.

  {&OPEN-QUERY-FRAME-link}
  GET FIRST FRAME-link.
  DISPLAY CB_TYPE cb_Prod 
      WITH FRAME FRAME-link IN WINDOW MAIN-WIN.
  ENABLE CB_TYPE cb_Prod B_OK_GEN B_CANCEL_GEN 
      WITH FRAME FRAME-link IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-FRAME-link}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill-prod MAIN-WIN 
PROCEDURE Fill-prod :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-PRODUCT FOR PRODUCT.
DEF VAR LC_PRODC        AS CHAR     NO-UNDO.
DEF VAR LC_PRODT        AS CHAR     NO-UNDO.
DO WITH FRAME FRAME-link:
    assign LC_PRODC = ""
           LC_PRODT = "".
    FOR EACH B-PRODUCT NO-LOCK:
        ASSIGN LC_PRODC = LC_PRODC  + "," + B-PRODUCT.PRODUCT 
               LC_PRODT = LC_PRODT  + "," + B-PRODUCT.Prod_Desc + "  (" + B-PRODUCT.PRODUCT + ")".
    END.
    
    ASSIGN LC_PRODC = SUBSTR(LC_PRODC,2)
           LC_PRODT = SUBSTR(LC_PRODT,2).
    ASSIGN cb_PROD:PRIVATE-DATA = LC_PRODT + "|" + LC_PRODC
           LC_PRODc = ENTRY(1,LC_PRODC)
           LC_PROD = LC_PRODC
           {INCL\INICOMBO.I CB_PROD}
           {INCL\SETCOMBO.I lc_PRODc CB_PROD}
           CB_PROD:SCREEN-VALUE = CB_PROD.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill-type MAIN-WIN 
PROCEDURE Fill-type :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_UWR        AS CHAR     NO-UNDO.
DEF VAR LC_UWRT       AS CHAR     NO-UNDO.
DO WITH FRAME FRAME-link:
    assign LC_UWR = ""
           LC_UWRT = "".
    FOR EACH UWREQ WHERE NO-LOCK:
        IF UWREQ.Req_Type <> (LC_TYPE + "Q") THEN NEXT.
        ASSIGN LC_UWR  = LC_UWR   + "," + UWREQ.UR_Code  
               LC_UWRT = LC_UWRT  + "," + UWREQ.UR_Desc.
    END.
    
    ASSIGN LC_UWR  = SUBSTR(LC_UWR,2)
           LC_UWRT = SUBSTR(LC_UWRT,2).
    ASSIGN cb_TYPE:PRIVATE-DATA = LC_UWRT + "|" + LC_UWR
           LC_UWR = ENTRY(1,LC_UWR)
           LC_TYPES = LC_UWR
           {INCL\INICOMBO.I CB_TYPE}
           {INCL\SETCOMBO.I lC_UWR CB_TYPE}
           CB_TYPE:SCREEN-VALUE = CB_TYPE.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FLD_DISPLAY MAIN-WIN 
PROCEDURE FLD_DISPLAY :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE CODES THEN
         ASSIGN ED-ENG:SCREEN-VALUE = (IF CODES.Eng_Full = "." THEN UWQSTION.QS_DESC  ELSE CODES.Eng_Full)
                ED-Frn:SCREEN-VALUE = (IF CODES.Frn_Full = "." THEN UWQSTION.QS_FDESC ELSE CODES.Frn_Full)
                ED-Arb:SCREEN-VALUE = (IF CODES.Arb_Full = "." THEN UWQSTION.QS_ADESC ELSE CODES.Arb_Full)
                T-ENG:SCREEN-VALUE  = (IF CODES.Eng_Full <> "." THEN STRING(TRUE)  ELSE STRING(FALSE))
                T-Frn:SCREEN-VALUE  = (IF CODES.Frn_Full <> "." THEN STRING(TRUE)  ELSE STRING(FALSE))
                T-Arb:SCREEN-VALUE  = (IF CODES.Arb_Full <> "." THEN STRING(TRUE)  ELSE STRING(FALSE))
                T-ENG
                T-FRN
                T-ARB.
    ELSE ASSIGN ED-ENG:SCREEN-VALUE = ""
                ED-Frn:SCREEN-VALUE = ""
                ED-Arb:SCREEN-VALUE = ""
                T-ENG:SCREEN-VALUE  = STRING(NO)
                T-Frn:SCREEN-VALUE  = STRING(NO)
                T-Arb:SCREEN-VALUE  = STRING(NO) 
                T-ENG
                T-FRN
                T-ARB .

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
/* -----------------------------------------------------------
  Purpose:    Open Query and Set Index using the BY clause
  Parameters:  <none>
  Notes:      IF No B_ORDER Button is needed adjust this code.
-------------------------------------------------------------*/

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i
 &SCOPED-DEFINE CHILD-OTHER-INDEXES   \dqprog\util\OQ-Codes.i

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
 &UNDEFINE CHILD-OTHER-INDEXES

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}
  
  /*** Note: In case you wish to add a new Button then insert the
             following lines

  IF (LC_FOCUS = "M" AND MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) OR
     (LC_FOCUS = "C" AND CHILD-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) THEN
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
    ASSIGN B_Delete:SENSITIVE = (LC_FOCUS = "C" OR GL_DEVELOP)
           B_ADD:SENSITIVE    = (LC_FOCUS <> "T")
           B_EDIT:SENSITIVE   = (LC_FOCUS <> "T")
           B_Open:SENSITIVE   = (LC_FOCUS <> "T").
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UPD_RETURN MAIN-WIN 
PROCEDURE UPD_RETURN :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME FRAME-link:
    FIND B-T-CODES WHERE B-T-CODES.Tbl_Name = "_UWREQ-LINK"
                     AND B-T-CODES.CODE     = LC_TYPES + "-" +  LC_PROD
               NO-LOCK NO-ERROR.
    IF AVAILABLE B-T-CODES THEN DO:
          RUN AppMsg IN DQ-LIB1 ("GN0201", "E", OUTPUT LC_WORK).
          RETURN "ERROR".
    END.
    CREATE T-CODES.
        ASSIGN   T-CODES.Tbl_Name   = "_UWREQ-LINK"
                 T-CODES.Code       =  LC_TYPES + "-" +  LC_PROD
                 T-CODES.Eng_Full   = cb_Prod:SCREEN-VALUE
                 T-CODES.Eng_Short  = ENTRY (2,TABLES.Tbl_Name,"-").
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

