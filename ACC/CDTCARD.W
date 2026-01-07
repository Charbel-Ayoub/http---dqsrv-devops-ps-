&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  CDTCARD.w
  Description:  Credit cards management
   Parameters:  Input        <none>
                Output       <none>
       Author:  Rana Saliba
      Created:  January 10 th,1997
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE DIR              

&SCOPED-DEFINE MODULE           CDTCARD
&SCOPED-DEFINE SUB-MODULE       CRCARDS
&SCOPED-DEFINE MAIN-TABLE       CCARDSP
&SCOPED-DEFINE MAIN-KEY         CCARDSP.CC_ID
&SCOPED-DEFINE MAIN-LOG         CCARDSP.CC_ID
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        BY CCARDSP.CC_ID
&SCOPED-DEFINE MAIN-BY-2        BY CCARDSP.CC_Name
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     LC_FullName1

/*&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE BUT2-LIST        */

&SCOPED-DEFINE MKL              {&MAIN-KEY} 
&SCOPED-DEFINE M-DESC           CCARDSP.CC_NAME
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
/*&SCOPED-DEFINE M-ANXT-P       used for Add button   */
&SCOPED-DEFINE M-NXT-P          CCARDSP.CC_NAME
&SCOPED-DEFINE M-DEL-MSG        "Credit Card ID: " + {&MAIN-KEY} SKIP(1) ~
    "Note: All of its Related Records will be Deleted too!" SKIP(1)~
    "Proceed with DELETE"

&SCOPED-DEFINE MAIN-VALIDATE    acc\CDTCARD.VLD

&SCOPED-DEFINE CHILD-TABLE      CRCARDS
&IF DEFINED(CHILD-TABLE) > 0 &THEN
&SCOPED-DEFINE CHILD-RELKEY     CRCARDS.CC_ID
&SCOPED-DEFINE CHILD-KEY        CRCARDS.CC_NO
&SCOPED-DEFINE CHILD-LOG        CRCARDS.CC_ID + "-" + STRING(CRCARDS.CC_NO)
&SCOPED-DEFINE CHILD-WHERE      WHERE CRCARDS.CC_ID = CCARDSP.CC_ID
&SCOPED-DEFINE CHILD-By-1       BY CRCARDS.CC_ID BY CRCARDS.CC_NO
&SCOPED-DEFINE CHILD-ADD-ONE    True
&SCOPED-DEFINE CHILD-DISPLAY    LC_CardName2 LC_FullName2 CRCARDS.PIN CRCARDS.CC_Seq
/*&SCOPED-DEFINE BUTTONS-3        
&SCOPED-DEFINE BUT3-LIST        */
&SCOPED-DEFINE CKL              {&CHILD-KEY}
&SCOPED-DEFINE ACK              {&CHILD-RELKEY} = {&MAIN-KEY} 
&SCOPED-DEFINE CKOFF            {&CHILD-KEY}:SENSITIVE = no                             
&SCOPED-DEFINE C-NXT-P          CRCARDS.CC_Expiry
&SCOPED-DEFINE C-DEL-MSG        "Credit Card: " + {&MAIN-KEY}  SKIP(1)~
                                "Card #" + {&CHILD-KEY} SKIP(1)~
                                "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      False

/* &SCOPED-DEFINE CHILD-VALIDATE    */
&ENDIF

&SCOPED-DEFINE MANDATORY-LIST   CC_Expiry CC_ID CC_NO CC_Seq PIN
/* &SCOPED-DEFINE CALCULATOR-LIST   */
&SCOPED-DEFINE CALENDAR-LIST    CRCARDS.CC_Expiry
&SCOPED-DEFINE CAPS-LIST        CCARDSP.CC_ID, CCARDSP.CC_NAME
&SCOPED-DEFINE RETURN-LIST      CCARDSP.CC_Status,CRCARDS.CC_Stopped

/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}                /* Define and Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 2                       /* Disabled            */
       LC_ORDLST_MAIN        = "Credit Card ID,1,Credit Card Name,2"
       LI_ORD_CHILD          = 0                       /* Disabled            */
       LC_ORDLST_CHILD       = "Credit Card ID,1".

/* APPLICATION LOCAL VARIABLES:                                               */

DEF VAR LC_FORMAT LIKE CCARDSP.CC_Format NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CRCARDS CCARDSP

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW ~
(STRING (CRCARDS.CC_NO, LC_FORMAT)) CRCARDS.PIN CRCARDS.CC_Seq ~
CRCARDS.CC_Expiry 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-CHILD-BRW
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH CRCARDS ~
      WHERE CRCARDS.CC_ID = CCARDSP.CC_ID NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW CRCARDS
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW CRCARDS


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CCARDSP.CC_ID CCARDSP.CC_NAME ~
CCARDSP.CC_Format 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CCARDSP NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CCARDSP
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CCARDSP


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CRCARDS.CC_Stopped 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES CRCARDS
&Scoped-define FIRST-ENABLED-TABLE CRCARDS
&Scoped-Define ENABLED-OBJECTS IMAGE-1 B_OK_CHILD B_Cancel_CHILD ~
BN_First_Child BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
&Scoped-Define DISPLAYED-FIELDS CCARDSP.CC_ID CRCARDS.CC_NO CRCARDS.PIN ~
CRCARDS.CC_Seq CRCARDS.CC_Expiry CRCARDS.CC_Stopped 
&Scoped-Define DISPLAYED-OBJECTS LC_CardName2 LC_FullName2 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 CCARDSP.PIN LC_FullName ORDER-FILL CCARDSP.CC_Status ~
CCARDSP.CC_Our_No CCARDSP.CC_Serial CCARDSP.CC_Rate CCARDSP.CC_Per ~
CCARDSP.CC_Minimum 
&Scoped-define List-2 CCARDSP.CC_NAME CCARDSP.PIN CCARDSP.CC_Format ~
CCARDSP.CC_Our_No CCARDSP.CC_Rate CCARDSP.CC_Per CCARDSP.CC_Minimum ~
CCARDSP.CC_Serial CCARDSP.CC_Status 
&Scoped-define List-3 CRCARDS.PIN CRCARDS.CC_Seq CRCARDS.CC_Expiry ~
CRCARDS.CC_Stopped 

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

DEFINE VARIABLE LC_CardName2 AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN 
     SIZE 60 BY 1.05
     BGCOLOR 8 FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_FullName2 AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 60 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE IMAGE IMAGE-1
     FILENAME "/dqprog/graphics/icons/misc\misc25":U
     SIZE 7.8 BY 1.62.

DEFINE RECTANGLE RECT-150
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 74.8 BY 10.05.

DEFINE RECTANGLE RECT-151
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 73 BY .1
     BGCOLOR 0 FGCOLOR 0 .

DEFINE RECTANGLE RECT-152
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 73 BY .1
     BGCOLOR 0 FGCOLOR 0 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 74.8 BY 1.86.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "Order":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE LC_CardHolder AS CHARACTER FORMAT "X(50)":U 
     LABEL "Client" 
     VIEW-AS FILL-IN 
     SIZE 71.2 BY 1.05
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FullName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 38 BY 1.14
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     LABEL "Order" 
     VIEW-AS FILL-IN 
     SIZE 28 BY 1.05
     FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE MAIN-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 117.6 BY 3.14.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 117.6 BY 1.86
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

DEFINE VARIABLE LC_FullName1 AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 64.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 84.2 BY 1.81.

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
     FGCOLOR 9  NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 9  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CHILD-BRW FOR 
      CRCARDS SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      CCARDSP SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      (STRING (CRCARDS.CC_NO, LC_FORMAT)) COLUMN-LABEL "Card No." FORMAT "X(23)"
            COLUMN-FGCOLOR 4
      CRCARDS.PIN COLUMN-LABEL "Client PIN" COLUMN-FGCOLOR 3
      CRCARDS.CC_Seq COLUMN-LABEL "S#" COLUMN-FGCOLOR 3
      CRCARDS.CC_Expiry COLUMN-LABEL "Expiry date" COLUMN-FGCOLOR 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 55.8 BY 12.19
         BGCOLOR 15 FGCOLOR 9 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CCARDSP.CC_ID COLUMN-LABEL "I.D." FORMAT "X(5)" COLUMN-FGCOLOR 4
      CCARDSP.CC_NAME COLUMN-LABEL "Card Issuer" FORMAT "X(22)"
            COLUMN-FONT 4
      CCARDSP.CC_Format FORMAT "X(23)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 56.6 BY 12.19
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME CHILD-UPDATE-FRAME
     CCARDSP.CC_ID AT ROW 4.91 COL 35.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 9.2 BY 1.05
          FGCOLOR 4 
     LC_CardName2 AT ROW 6.1 COL 35.2 COLON-ALIGNED NO-LABEL
     CRCARDS.CC_NO AT ROW 7.76 COL 35.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Card No"
          VIEW-AS FILL-IN 
          SIZE 60 BY 1.05
          FGCOLOR 4 FONT 23
     CRCARDS.PIN AT ROW 9 COL 35.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          FGCOLOR 1 
     LC_FullName2 AT ROW 10.29 COL 35.2 COLON-ALIGNED NO-LABEL
     CRCARDS.CC_Seq AT ROW 11.48 COL 35.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5 BY 1.05
          FGCOLOR 1 
     CRCARDS.CC_Expiry AT ROW 13.33 COL 47.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Valid Until"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          FGCOLOR 1 
     CRCARDS.CC_Stopped AT ROW 13.43 COL 80.8
          VIEW-AS TOGGLE-BOX
          SIZE 16 BY .95
          FGCOLOR 1 FONT 23
     B_OK_CHILD AT ROW 18.1 COL 26.6 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 18.1 COL 42.2 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 18.1 COL 70.6
     BN_Prev_Child AT ROW 18.1 COL 76.2
     BN_Next_Child AT ROW 18.1 COL 81.8
     BN_Last_Child AT ROW 18.1 COL 87.4
     B_HELP_CHILD AT ROW 18.1 COL 93.8 HELP
          "Help"
     RECT-150 AT ROW 4.71 COL 25.6
     RECT-151 AT ROW 7.38 COL 26.6
     RECT-152 AT ROW 12.86 COL 26.6
     IMAGE-1 AT ROW 13 COL 26.8
     RECT-2 AT ROW 17.86 COL 25.6
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 121 BY 19.86
         FONT 8
         TITLE "Credit Card Holder":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     CCARDSP.CC_ID AT ROW 1.24 COL 18.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          FGCOLOR 4 
     CCARDSP.CC_NAME AT ROW 2.48 COL 18.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 59.8 BY 1.05
          FGCOLOR 1 FONT 4
     CCARDSP.PIN AT ROW 3.71 COL 18.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          FGCOLOR 1 
     LC_FullName1 AT ROW 3.71 COL 32.4 COLON-ALIGNED NO-LABEL
     CCARDSP.CC_Format AT ROW 5.05 COL 18.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 26.6 BY 1.05
          FGCOLOR 1 
     CCARDSP.CC_Our_No AT ROW 6.33 COL 18.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 16.8 BY 1.05
          FGCOLOR 1 
     CCARDSP.CC_Rate AT ROW 7.57 COL 18.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          FGCOLOR 1 
     CCARDSP.CC_Per AT ROW 7.57 COL 38.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Per Cent", 100,
"Per Mil", 1000
          SIZE 14.8 BY 1.48
          FGCOLOR 1 FONT 4
     CCARDSP.CC_Minimum AT ROW 8.81 COL 18.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          FGCOLOR 1 
     CCARDSP.CC_Serial AT ROW 10.05 COL 18.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          FGCOLOR 1 
     CCARDSP.CC_Status AT ROW 10.05 COL 70.8
          VIEW-AS TOGGLE-BOX
          SIZE 17 BY .95
          FGCOLOR 1 FONT 23
     B_OK_MAIN AT ROW 18.05 COL 3.2 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 18.05 COL 19.6 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 18.05 COL 55.4
     BN_Prev_Main AT ROW 18.05 COL 61
     BN_Next_Main AT ROW 18.05 COL 66.6
     BN_Last_Main AT ROW 18.05 COL 72.2
     B_HELP_MAIN AT ROW 18.05 COL 78.8 HELP
          "Help"
     RECT-1 AT ROW 17.86 COL 1.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 121 BY 19.86
         FONT 8
         TITLE "Credit Cards":L.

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
         AT COL 30.01 ROW 3.88
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.52 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.52 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 96.2 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 101.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 107.4 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 113 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 4.38 COL 2.4 HELP
          "Select Credit Card Provider"
     CHILD-BRW AT ROW 4.38 COL 62.8 HELP
          "Select Credit Card Client"
     CCARDSP.PIN AT ROW 17.67 COL 9 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1.05
          FGCOLOR 9 
     LC_FullName AT ROW 17.67 COL 22.6 COLON-ALIGNED NO-LABEL
     ORDER-FILL AT ROW 17.67 COL 88.8 COLON-ALIGNED
     LC_CardHolder AT ROW 17.76 COL 9.6 COLON-ALIGNED
     CCARDSP.CC_Status AT ROW 17.81 COL 66.6
          VIEW-AS TOGGLE-BOX
          SIZE 14.2 BY .95
          FGCOLOR 9 FONT 23
     CCARDSP.CC_Our_No AT ROW 18.95 COL 9.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 12.4 BY 1.05
          FGCOLOR 9 
     CCARDSP.CC_Serial AT ROW 18.95 COL 31.2 COLON-ALIGNED
          LABEL "Serial#"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          FGCOLOR 9 
     CCARDSP.CC_Rate AT ROW 18.95 COL 52 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 12 BY 1.05
          FGCOLOR 9 
     CCARDSP.CC_Per AT ROW 18.95 COL 66.6 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "Per Cent", 100,
"Per Mil", 1000
          SIZE 30.6 BY .95
          FGCOLOR 9 FONT 23
     CCARDSP.CC_Minimum AT ROW 18.95 COL 106.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 10.8 BY 1.05
          FGCOLOR 9 
     TOOLBAR-RECT AT ROW 1.24 COL 2.4
     "Credit Cards" VIEW-AS TEXT
          SIZE 17.4 BY .71 AT ROW 3.38 COL 2.4
          FGCOLOR 0 FONT 23
     "Card Holders" VIEW-AS TEXT
          SIZE 18.8 BY .71 AT ROW 3.38 COL 62.8
          FGCOLOR 0 FONT 23
     MAIN-RECT AT ROW 17.29 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 120.81 BY 19.71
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
         TITLE              = "Credit Cards Maintenance"
         COLUMN             = 13.2
         ROW                = 2.86
         HEIGHT             = 19.86
         WIDTH              = 121
         MAX-HEIGHT         = 19.86
         MAX-WIDTH          = 121
         VIRTUAL-HEIGHT     = 19.86
         VIRTUAL-WIDTH      = 121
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
/* SETTINGS FOR FRAME CHILD-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "CRCARDS-FORM".

/* SETTINGS FOR FILL-IN CRCARDS.CC_Expiry IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE 3 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN CCARDSP.CC_ID IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CRCARDS.CC_NO IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN CRCARDS.CC_Seq IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR TOGGLE-BOX CRCARDS.CC_Stopped IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN LC_CardName2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FullName2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CRCARDS.PIN IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       CRCARDS.PIN:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-150 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-151 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-152 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW TEXT-2 MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW MAIN-BRW MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "CCARDSP-MAIN".

/* SETTINGS FOR FILL-IN CCARDSP.CC_Minimum IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CCARDSP.CC_Our_No IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET CCARDSP.CC_Per IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CCARDSP.CC_Rate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CCARDSP.CC_Serial IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR TOGGLE-BOX CCARDSP.CC_Status IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CardHolder IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_CardHolder:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_FullName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE MAIN-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CCARDSP.PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "CCARDSP-FORM".

/* SETTINGS FOR FILL-IN CCARDSP.CC_Format IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN CCARDSP.CC_Minimum IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN CCARDSP.CC_NAME IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN CCARDSP.CC_Our_No IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR RADIO-SET CCARDSP.CC_Per IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN CCARDSP.CC_Rate IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN CCARDSP.CC_Serial IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX CCARDSP.CC_Status IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LC_FullName1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CCARDSP.PIN IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
ASSIGN 
       CCARDSP.PIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

ASSIGN 
       ORDER-RADIO:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9501".

ASSIGN 
       USE_PRIMARY:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9502".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "ims.CRCARDS"
     _Options          = "NO-LOCK"
     _Where[1]         = "CRCARDS.CC_ID = CCARDSP.CC_ID"
     _FldNameList[1]   > "_<CALC>"
"(STRING (CRCARDS.CC_NO, LC_FORMAT))" "Card No." "X(23)" ? ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.CRCARDS.PIN
"CRCARDS.PIN" "Client PIN" ? "integer" ? 3 ? ? ? ? no ?
     _FldNameList[3]   > ims.CRCARDS.CC_Seq
"CRCARDS.CC_Seq" "S#" ? "integer" ? 3 ? ? ? ? no ?
     _FldNameList[4]   > ims.CRCARDS.CC_Expiry
"CRCARDS.CC_Expiry" "Expiry date" ? "date" ? 4 ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME CHILD-UPDATE-FRAME
/* Query rebuild information for FRAME CHILD-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME CHILD-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CCARDSP"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.CCARDSP.CC_ID
"CCARDSP.CC_ID" "I.D." "X(5)" "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.CCARDSP.CC_NAME
"CCARDSP.CC_NAME" "Card Issuer" "X(22)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.CCARDSP.CC_Format
"CCARDSP.CC_Format" ? "X(23)" "character" ? ? ? ? ? ? no ?
     _Query            is OPENED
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
ON ENTRY OF FRAME CHILD-UPDATE-FRAME /* Credit Card Holder */
DO:
  IF LC_ACTION = "EDIT" THEN  CRCARDS.PIN:SENSITIVE IN FRAME CHILD-UPDATE-FRAME = NO.
  CRCARDS.CC_Seq:SENSITIVE IN FRAME CHILD-UPDATE-FRAME = NO.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME CHILD-UPDATE-FRAME /* Credit Card Holder */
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
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* Credit Cards */
DO:
  IF LC_ACTION = "EDIT" THEN 
     CCARDSP.PIN:SENSITIVE IN FRAME MAIN-UPDATE-FRAME = NO.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Credit Cards */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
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
    {incl\TM-ADD.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_CHILD MAIN-WIN
ON CHOOSE OF B_Cancel_CHILD IN FRAME CHILD-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KCLC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KCLM.i}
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_CHILD MAIN-WIN
ON CHOOSE OF B_OK_CHILD IN FRAME CHILD-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OKC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OKM.i}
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


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   {incl\TM-Reprt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME CCARDSP.CC_ID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.CC_ID MAIN-WIN
ON LEAVE OF CCARDSP.CC_ID IN FRAME MAIN-UPDATE-FRAME /* Card ID */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.CC_ID = {&SELF-NAME}:SCREEN-VALUE
  {incl\TM-MUNIQ.i}
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME CRCARDS.CC_NO
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRCARDS.CC_NO MAIN-WIN
ON LEAVE OF CRCARDS.CC_NO IN FRAME CHILD-UPDATE-FRAME /* Card No */
DO:
  DEF VAR LC_CardNo AS CHAR NO-UNDO.
  ASSIGN LC_CardNo = REPLACE(REPLACE(REPLACE({&SELF-NAME}:SCREEN-VALUE, "-",""),".",""),"/","").
  FIND CHILD-BUFFER
              WHERE CHILD-BUFFER.CC_ID = CCARDSP.CC_ID 
                AND CHILD-BUFFER.CC_NO = LC_CardNo    NO-LOCK NO-ERROR.
  IF AVAILABLE CHILD-BUFFER THEN DO:
     IF RECID({&CHILD-TABLE}) <> RECID(CHILD-BUFFER) THEN 
        {incl\MsgRNA.i "CC0010"}
  END.
  ASSIGN {&SELF-NAME} = LC_CardNo.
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
      {incl\TM-Del.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON ENTRY OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-CHEnt.i}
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
ON VALUE-CHANGED OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-CHVCh.i}
   IF AVAILABLE {&CHILD-TABLE} THEN DO:
      DISPLAY LC_CardHolder
         WITH FRAME MAIN-FRAME.
   END.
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
   ASSIGN LC_CardHolder:VISIBLE = no.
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
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      ASSIGN LC_FORMAT = LC_FORMAT.
      DO WITH FRAME CHILD-UPDATE-FRAME:
         CRCARDS.CC_NO:FORMAT = LC_FORMAT.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME CRCARDS.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRCARDS.PIN MAIN-WIN
ON HELP OF CRCARDS.PIN IN FRAME CHILD-UPDATE-FRAME /* PIN */
OR "MOUSE-SELECT-DBLCLICK" OF CRCARDS.PIN IN FRAME CHILD-UPDATE-FRAME
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_FullName2
  &SCOPED-DEFINE DISPLAY-MSG     Yes
         
  {incl\PINHelp.i}

  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG     
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRCARDS.PIN MAIN-WIN
ON LEAVE OF CRCARDS.PIN IN FRAME CHILD-UPDATE-FRAME /* PIN */
DO:
  &SCOPED-DEFINE MULTIPLE-SEL  No
  &SCOPED-DEFINE DESC-FIELD    LC_FullName2
  &SCOPED-DEFINE DISPLAY-MSG   Yes

  {Incl\PINLeave.I}
  
  &UNDEFINE MULTIPLE-SEL
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
  
  DEF VAR Seqnum AS INTEGER.      
  DO WITH FRAME CHILD-UPDATE-FRAME:
     FIND LAST CHILD-BUFFER WHERE CHILD-BUFFER.PIN = INT({&CHILD-TABLE}.PIN:Screen-Value)
                                                       NO-LOCK NO-ERROR.
     IF AVAILABLE CHILD-BUFFER THEN Seqnum = CHILD-BUFFER.CC_Seq + 1.
     ELSE Seqnum = 1.
     ASSIGN CRCARDS.CC_Seq:Screen-value = string(Seqnum).
  END.  
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME CCARDSP.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.PIN MAIN-WIN
ON HELP OF CCARDSP.PIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
OR "MOUSE-SELECT-DBLCLICK" OF CCARDSP.PIN IN FRAME MAIN-UPDATE-FRAME
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_FullName1
  &SCOPED-DEFINE DISPLAY-MSG     Yes
  &SCOPED-DEFINE DEF-FILTER      "C"

     {incl\PINHelp.i}

  &UNDEFINE DEF-FILTER
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG     
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.PIN MAIN-WIN
ON LEAVE OF CCARDSP.PIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
  &SCOPED-DEFINE MULTIPLE-SEL  No
  &SCOPED-DEFINE DESC-FIELD    LC_FullName1
  &SCOPED-DEFINE DISPLAY-MSG   Yes
  {Incl\PINLeave.I}
  ASSIGN {&SELF-NAME}.
  FIND PERSONS WHERE PERSONS.PIN = {&SELF-NAME} NO-LOCK NO-ERROR.
  IF AVAILABLE PERSONS AND 
     (INDEX("MFJG", PERSONS.Gender) > 0) THEN
     {incl\MsgRNA.i "GR0832"}
  
  &UNDEFINE MULTIPLE-SEL
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

/* SPECIAL CODE: Replace the following 2 includes by appropriate files */

{acc\cdtcard.msc}                   /* MAIN  Table SPECIAL Code - Void file */
&IF DEFINED(CHILD-TABLE) > 0 &THEN
{acc\cdtcard.csc}                   /* CHILD Table SPECIAL Code - Void file */
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  DISPLAY LC_CardName2 LC_FullName2 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CCARDSP THEN 
    DISPLAY CCARDSP.CC_ID 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CRCARDS THEN 
    DISPLAY CRCARDS.CC_NO CRCARDS.PIN CRCARDS.CC_Seq CRCARDS.CC_Expiry 
          CRCARDS.CC_Stopped 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE IMAGE-1 CRCARDS.CC_Stopped B_OK_CHILD B_Cancel_CHILD BN_First_Child 
         BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  DISPLAY LC_FullName ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CCARDSP THEN 
    DISPLAY CCARDSP.PIN CCARDSP.CC_Status CCARDSP.CC_Our_No CCARDSP.CC_Serial 
          CCARDSP.CC_Rate CCARDSP.CC_Per CCARDSP.CC_Minimum 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW CHILD-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_FullName1 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CCARDSP THEN 
    DISPLAY CCARDSP.CC_ID CCARDSP.CC_NAME CCARDSP.PIN CCARDSP.CC_Format 
          CCARDSP.CC_Our_No CCARDSP.CC_Rate CCARDSP.CC_Per CCARDSP.CC_Minimum 
          CCARDSP.CC_Serial CCARDSP.CC_Status 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE CCARDSP.CC_ID CCARDSP.CC_Per B_OK_MAIN B_Cancel_MAIN BN_First_Main 
         BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY RECT-3 B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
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

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    acc\OQ-CARDS.i
 &SCOPED-DEFINE CHILD-OTHER-INDEXES   incl\void.i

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

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


