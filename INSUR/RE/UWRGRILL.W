&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  insur\re\uwrgrill.w
  Description:  Underwriting Requirements Grills
   Parameters:  Input        <none>
                Output       <none>
       Author:  Nabil J. Salloum
      Created:  October 11, 1995
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE MODULE           UWRGRILL
&SCOPED-DEFINE SUB-MODULE       UWRGRILL
&SCOPED-DEFINE MAIN-TABLE       CODES
&SCOPED-DEFINE MAIN-KEY         CODES.Code
&SCOPED-DEFINE MAIN-LOG         "U/W Grill: " + CODES.Code
&SCOPED-DEFINE MAIN-WHERE       WHERE CODES.Tbl_Name = LC_UWGrill
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
/* &SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE BUT2-LIST        */
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DESC           CODES.Eng_Full
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          CODES.Eng_Full
&SCOPED-DEFINE M-DEL-MSG        "Grill: " + {&MAIN-KEY} SKIP(1) ~
    "Note: All of its Related Records will be Deleted too!" SKIP(1)~
    "Proceed with DELETE"

/* &SCOPED-DEFINE MAIN-VALIDATE    */

&SCOPED-DEFINE CHILD-TABLE      UWRGRILL
&IF DEFINED(CHILD-TABLE) > 0 &THEN
&SCOPED-DEFINE CHILD-RELKEY     UWRGRILL.UW_Grill
&SCOPED-DEFINE CHILD-KEY        UWRGRILL.UW_SI
&SCOPED-DEFINE CHILD-LOG        UWRGRILL.UW_Grill + "-" + STRING(UWRGRILL.UW_SI)
&SCOPED-DEFINE CHILD-WHERE      WHERE UWRGRILL.UW_Grill = SUBSTR(CODES.Code,1,3)
&SCOPED-DEFINE CHILD-By-1       
&SCOPED-DEFINE CHILD-By-2       
&SCOPED-DEFINE CHILD-ADD-ONE    False
&SCOPED-DEFINE BUTTONS-3        REQ1-BRW
&SCOPED-DEFINE BUT3-LIST        REQ1-BRW
&SCOPED-DEFINE CKL              {&CHILD-KEY}
&SCOPED-DEFINE ACK              {&CHILD-RELKEY} = {&MAIN-KEY} 
&SCOPED-DEFINE CKOFF            {&CHILD-KEY}:SENSITIVE = no  
&SCOPED-DEFINE C-ANXT-P         {&CHILD-KEY}
&SCOPED-DEFINE C-NXT-P          UW_ReqList[1]
&SCOPED-DEFINE C-DEL-MSG        "   Grill: " + {&MAIN-KEY}  SKIP(1)~
                                "SI Limit: " + STRING({&CHILD-KEY},">,>>>,>>9") SKIP(1)~
                                "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      False
&SCOPED-DEFINE CHILD-DISPLAY    LC_GrillName2 LI2_Age-1 LI2_Age-2 LI2_Age-3 LI2_Age-4 LI2_Age-5 LI2_Age-6 LI2_Age-7
/* &SCOPED-DEFINE CHILD-VALIDATE    */
&ENDIF

&SCOPED-DEFINE MANDATORY-LIST     CODES.Code UW_SI
/* &SCOPED-DEFINE CALCULATOR-LIST  */
/* &SCOPED-DEFINE CALENDAR-LIST    */
&SCOPED-DEFINE CAPS-LIST      CODES.Code, UWRGRILL.UW_ReqList[1], UWRGRILL.UW_ReqList[2], UWRGRILL.UW_ReqList[3], ~
UWRGRILL.UW_ReqList[4], UWRGRILL.UW_ReqList[5], UWRGRILL.UW_ReqList[6], UWRGRILL.UW_ReqList[7]
&SCOPED-DEFINE RETURN-LIST      LL_AgeRelated

/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}                /* Define and Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
       LC_ORDLST_MAIN        = ",1"
       LI_ORD_CHILD          = 0                       /* Disabled            */
       LC_ORDLST_CHILD       = ",1".

/* APPLICATION LOCAL VARIABLES:                                               */

DEF VAR LC_UWGrill AS CHAR NO-UNDO.
DEF VAR LC_Age-1   AS CHAR NO-UNDO.
DEF VAR LC_Age-2   AS CHAR NO-UNDO.
DEF VAR i          AS INT  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES UWRGRILL CODES UWREQ

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW UWRGRILL.UW_SI ~
UWRGRILL.UW_ReqList[1] UWRGRILL.UW_ReqList[2] UWRGRILL.UW_ReqList[3] ~
UWRGRILL.UW_ReqList[4] UWRGRILL.UW_ReqList[5] UWRGRILL.UW_ReqList[6] ~
UWRGRILL.UW_ReqList[7] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-CHILD-BRW
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH UWRGRILL ~
      WHERE UWRGRILL.UW_Grill = SUBSTR(CODES.Code,1,3) NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW UWRGRILL
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW UWRGRILL


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CODES.Code 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = LC_UWGrill NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CODES


/* Definitions for BROWSE REQ-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-REQ-BRW UWREQ.UR_Code UWREQ.UR_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-REQ-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-REQ-BRW
&Scoped-define OPEN-QUERY-REQ-BRW OPEN QUERY REQ-BRW FOR EACH UWREQ NO-LOCK.
&Scoped-define TABLES-IN-QUERY-REQ-BRW UWREQ
&Scoped-define FIRST-TABLE-IN-QUERY-REQ-BRW UWREQ


/* Definitions for BROWSE REQ1-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-REQ1-BRW UWREQ.UR_Code UWREQ.UR_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-REQ1-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-REQ1-BRW
&Scoped-define OPEN-QUERY-REQ1-BRW OPEN QUERY REQ1-BRW FOR EACH UWREQ NO-LOCK.
&Scoped-define TABLES-IN-QUERY-REQ1-BRW UWREQ
&Scoped-define FIRST-TABLE-IN-QUERY-REQ1-BRW UWREQ


/* Definitions for FRAME CHILD-UPDATE-FRAME                             */
&Scoped-define OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME ~
    ~{&OPEN-QUERY-REQ1-BRW}

/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-REQ-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS UWRGRILL.UW_SI UWRGRILL.UW_ReqList[1] ~
UWRGRILL.UW_ReqList[2] UWRGRILL.UW_ReqList[3] UWRGRILL.UW_ReqList[4] ~
UWRGRILL.UW_ReqList[5] UWRGRILL.UW_ReqList[6] UWRGRILL.UW_ReqList[7] 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}UW_SI ~{&FP2}UW_SI ~{&FP3}~
 ~{&FP1}UW_ReqList[1] ~{&FP2}UW_ReqList[1] ~{&FP3}~
 ~{&FP1}UW_ReqList[2] ~{&FP2}UW_ReqList[2] ~{&FP3}~
 ~{&FP1}UW_ReqList[3] ~{&FP2}UW_ReqList[3] ~{&FP3}~
 ~{&FP1}UW_ReqList[4] ~{&FP2}UW_ReqList[4] ~{&FP3}~
 ~{&FP1}UW_ReqList[5] ~{&FP2}UW_ReqList[5] ~{&FP3}~
 ~{&FP1}UW_ReqList[6] ~{&FP2}UW_ReqList[6] ~{&FP3}~
 ~{&FP1}UW_ReqList[7] ~{&FP2}UW_ReqList[7] ~{&FP3}
&Scoped-define ENABLED-TABLES UWRGRILL
&Scoped-define FIRST-ENABLED-TABLE UWRGRILL
&Scoped-Define ENABLED-OBJECTS REQ1-BRW RECT-2 B_OK_CHILD B_Cancel_CHILD ~
BN_First_Child BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
&Scoped-Define DISPLAYED-FIELDS CODES.Code UWRGRILL.UW_SI ~
UWRGRILL.UW_ReqList[1] UWRGRILL.UW_ReqList[2] UWRGRILL.UW_ReqList[3] ~
UWRGRILL.UW_ReqList[4] UWRGRILL.UW_ReqList[5] UWRGRILL.UW_ReqList[6] ~
UWRGRILL.UW_ReqList[7] 
&Scoped-Define DISPLAYED-OBJECTS LC_GrillName2 LI2_Age-1 LI2_Age-2 ~
LI2_Age-3 LI2_Age-4 LI2_Age-5 LI2_Age-6 LI2_Age-7 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_GrillName 
&Scoped-define List-2 CODES.Eng_Full LL_AgeRelated LI_Age-1 LI_Age-2 ~
LI_Age-3 LI_Age-4 LI_Age-5 LI_Age-6 LI_Age-7 
&Scoped-define List-3 UWRGRILL.UW_ReqList[1] UWRGRILL.UW_ReqList[2] ~
UWRGRILL.UW_ReqList[3] UWRGRILL.UW_ReqList[4] UWRGRILL.UW_ReqList[5] ~
UWRGRILL.UW_ReqList[6] UWRGRILL.UW_ReqList[7] 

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

DEFINE VARIABLE LC_GrillName2 AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 77 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI2_Age-1 AS INTEGER FORMAT "ZZ":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LI2_Age-2 AS INTEGER FORMAT "zz":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LI2_Age-3 AS INTEGER FORMAT "zz":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LI2_Age-4 AS INTEGER FORMAT "zz":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LI2_Age-5 AS INTEGER FORMAT "zz":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LI2_Age-6 AS INTEGER FORMAT "zz":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LI2_Age-7 AS INTEGER FORMAT "zz":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 95 BY 1.86.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 10 BY 10.05.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 24.6 BY 10.05.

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

DEFINE VARIABLE LC_GrillName AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 50.4 BY 1.05 TOOLTIP "Selected Grill Description"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 3.6 BY 1
     BGCOLOR 8 FGCOLOR 8 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 101.6 BY 15.86.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 114 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE LL_AgeRelated1 AS LOGICAL INITIAL no 
     LABEL "Age Related":L 
     VIEW-AS TOGGLE-BOX
     SIZE 16.2 BY 1 TOOLTIP "Active if Grill is Age Related"
     FGCOLOR 9 FONT 4 NO-UNDO.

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

DEFINE VARIABLE LI_Age-1 AS INTEGER FORMAT ">9":U INITIAL 0 
     LABEL "Age Upper Limit" 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Age-2 AS INTEGER FORMAT ">9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Age-3 AS INTEGER FORMAT ">9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Age-4 AS INTEGER FORMAT ">9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Age-5 AS INTEGER FORMAT ">9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Age-6 AS INTEGER FORMAT ">9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Age-7 AS INTEGER FORMAT ">9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 87.6 BY 1.81.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 87.6 BY 3.05.

DEFINE VARIABLE LL_AgeRelated AS LOGICAL INITIAL no 
     LABEL "Age Related":L 
     VIEW-AS TOGGLE-BOX
     SIZE 19.8 BY 1 TOOLTIP "Check box if Grill is Age Related"
     FGCOLOR 1 FONT 4 NO-UNDO.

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
      UWRGRILL SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      CODES SCROLLING.

DEFINE QUERY REQ-BRW FOR 
      UWREQ SCROLLING.

DEFINE QUERY REQ1-BRW FOR 
      UWREQ SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      UWRGRILL.UW_SI COLUMN-LABEL " Sum Ins/USD" FORMAT ">>>,>>>,>>9"
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      UWRGRILL.UW_ReqList[1] FORMAT "X(15)" LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      UWRGRILL.UW_ReqList[2] FORMAT "X(15)" LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      UWRGRILL.UW_ReqList[3] FORMAT "X(15)" LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      UWRGRILL.UW_ReqList[4] FORMAT "X(15)" LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      UWRGRILL.UW_ReqList[5] FORMAT "X(15)" LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      UWRGRILL.UW_ReqList[6] FORMAT "X(15)" LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      UWRGRILL.UW_ReqList[7] FORMAT "X(15)" LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 98.8 BY 9.52
         BGCOLOR 8 FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CODES.Code COLUMN-LABEL "Grill ID" FORMAT "X(3)" COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 11.4 BY 16.33
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE REQ-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS REQ-BRW MAIN-WIN _STRUCTURED
  QUERY REQ-BRW NO-LOCK DISPLAY
      UWREQ.UR_Code COLUMN-LABEL "RQ" COLUMN-FGCOLOR 4
      UWREQ.UR_Desc COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 58.6 BY 5.29
         BGCOLOR 15 FGCOLOR 9 FONT 8 TOOLTIP "Underwriting Requirements List".

DEFINE BROWSE REQ1-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS REQ1-BRW MAIN-WIN _STRUCTURED
  QUERY REQ1-BRW NO-LOCK DISPLAY
      UWREQ.UR_Code COLUMN-LABEL "RQ" COLUMN-FGCOLOR 4
      UWREQ.UR_Desc COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 58.6 BY 11.29
         BGCOLOR 8 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     CODES.Code AT ROW 1.24 COL 22.2 COLON-ALIGNED HELP
          "Grill Identification Code" DEBLANK  AUTO-RETURN 
          LABEL "Grill ID" FORMAT "X(3)"
          VIEW-AS FILL-IN 
          SIZE 10.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     CODES.Eng_Full AT ROW 2.52 COL 22.2 COLON-ALIGNED HELP
          "Grill Description" DEBLANK  AUTO-RETURN 
          LABEL "Description"
          VIEW-AS FILL-IN 
          SIZE 66.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LL_AgeRelated AT ROW 3.71 COL 24.2 HELP
          "Check box if Grill is Age Related"
     LI_Age-1 AT ROW 6.67 COL 22.2 COLON-ALIGNED HELP
          "Age Upper Limit" DEBLANK  AUTO-RETURN 
     LI_Age-2 AT ROW 6.67 COL 31.2 COLON-ALIGNED HELP
          "Age Upper Limit" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_Age-3 AT ROW 6.67 COL 41 COLON-ALIGNED HELP
          "Age Upper Limit" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_Age-4 AT ROW 6.67 COL 50.8 COLON-ALIGNED HELP
          "Age Upper Limit" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_Age-5 AT ROW 6.67 COL 60.6 COLON-ALIGNED HELP
          "Age Upper Limit" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_Age-6 AT ROW 6.67 COL 70.4 COLON-ALIGNED HELP
          "Age Upper Limit" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_Age-7 AT ROW 6.67 COL 80.2 COLON-ALIGNED HELP
          "Age Upper Limit" NO-LABEL DEBLANK  AUTO-RETURN 
     B_OK_MAIN AT ROW 16.81 COL 3.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 16.81 COL 20 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 16.81 COL 59.4
     BN_Prev_Main AT ROW 16.81 COL 65
     BN_Next_Main AT ROW 16.81 COL 70.6
     BN_Last_Main AT ROW 16.81 COL 76.2
     B_HELP_MAIN AT ROW 16.81 COL 82.8 HELP
          "Help"
     RECT-6 AT ROW 5.05 COL 2.4
     "1" VIEW-AS TEXT
          SIZE 3.4 BY 1.1 AT ROW 5.24 COL 24.2
          FONT 23
     "2" VIEW-AS TEXT
          SIZE 3.4 BY 1.1 AT ROW 5.24 COL 33.8
          FONT 23
     "3" VIEW-AS TEXT
          SIZE 3.4 BY 1.1 AT ROW 5.24 COL 43.2
          FONT 23
     "4" VIEW-AS TEXT
          SIZE 3.4 BY 1.1 AT ROW 5.24 COL 53
          FONT 23
     "5" VIEW-AS TEXT
          SIZE 3.4 BY 1.1 AT ROW 5.24 COL 62.8
          FONT 23
     "6" VIEW-AS TEXT
          SIZE 3.4 BY 1.1 AT ROW 5.24 COL 72.4
          FONT 23
     "7" VIEW-AS TEXT
          SIZE 3.4 BY 1.1 AT ROW 5.24 COL 82.2
          FONT 23
     RECT-1 AT ROW 16.57 COL 2.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 116.6 BY 18.71
         FONT 8
         TITLE "Underwriting Requirements Grill":L.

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
         AT COL 29.8 ROW 3.64
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME CHILD-UPDATE-FRAME
     CODES.Code AT ROW 1.48 COL 8.4 COLON-ALIGNED
          LABEL "Grill ID" FORMAT "X(3)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 9.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_GrillName2 AT ROW 1.48 COL 19 COLON-ALIGNED NO-LABEL
     UWRGRILL.UW_SI AT ROW 3.71 COL 18.8 COLON-ALIGNED AUTO-RETURN  FORMAT ">>>,>>>,>>9"
          VIEW-AS FILL-IN 
          SIZE 16 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     REQ1-BRW AT ROW 3.71 COL 38.8 HELP
          "Underwriting Requirement Codes"
     LI2_Age-1 AT ROW 6.14 COL 2.4 COLON-ALIGNED NO-LABEL
     UWRGRILL.UW_ReqList[1] AT ROW 6.14 COL 11.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 21 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LI2_Age-2 AT ROW 7.38 COL 2.4 COLON-ALIGNED NO-LABEL
     UWRGRILL.UW_ReqList[2] AT ROW 7.38 COL 11.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 21 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LI2_Age-3 AT ROW 8.62 COL 2.4 COLON-ALIGNED NO-LABEL
     UWRGRILL.UW_ReqList[3] AT ROW 8.62 COL 11.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 21 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LI2_Age-4 AT ROW 9.91 COL 2.4 COLON-ALIGNED NO-LABEL
     UWRGRILL.UW_ReqList[4] AT ROW 9.91 COL 11.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 21 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LI2_Age-5 AT ROW 11.1 COL 2.4 COLON-ALIGNED NO-LABEL
     UWRGRILL.UW_ReqList[5] AT ROW 11.1 COL 11.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 21 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LI2_Age-6 AT ROW 12.33 COL 2.4 COLON-ALIGNED NO-LABEL
     UWRGRILL.UW_ReqList[6] AT ROW 12.33 COL 11.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 21 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LI2_Age-7 AT ROW 13.57 COL 2.4 COLON-ALIGNED NO-LABEL
     UWRGRILL.UW_ReqList[7] AT ROW 13.57 COL 11.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 21 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     B_OK_CHILD AT ROW 16.91 COL 3.8 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 16.91 COL 21.2 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 16.91 COL 66.2
     BN_Prev_Child AT ROW 16.91 COL 71.8
     BN_Next_Child AT ROW 16.91 COL 77.4
     BN_Last_Child AT ROW 16.91 COL 83
     B_HELP_CHILD AT ROW 16.91 COL 89.6 HELP
          "Help"
     "USD" VIEW-AS TEXT
          SIZE 5.4 BY .71 AT ROW 2.86 COL 21.4
          FGCOLOR 4 
     "Undewriting Requirement Codes" VIEW-AS TEXT
          SIZE 37 BY .71 AT ROW 2.86 COL 49.8
          FGCOLOR 9 
     RECT-7 AT ROW 4.95 COL 2.2
     RECT-8 AT ROW 4.95 COL 12.2
     "Age<=" VIEW-AS TEXT
          SIZE 7 BY .71 AT ROW 5.24 COL 4
     "Requirements" VIEW-AS TEXT
          SIZE 16 BY .71 AT ROW 5.24 COL 14
     RECT-2 AT ROW 16.67 COL 2.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 116.6 BY 18.71
         FONT 8
         TITLE "Sum Insured Requirements":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.33 COL 4 HELP
          "View Selected Record"
     B_Add AT ROW 1.33 COL 9.6 HELP
          "Add a New Record"
     B_Edit AT ROW 1.33 COL 15.2 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.33 COL 20.8 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.33 COL 92.6 HELP
          "Set Display Order"
     B_Reports AT ROW 1.33 COL 98.2 HELP
          "Generate Reports"
     B_HELP AT ROW 1.33 COL 103.8 HELP
          "Help"
     Btn_Done AT ROW 1.33 COL 109.4 HELP
          "Exit this Process"
     ORDER-FILL AT ROW 1.57 COL 86 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 3.1 COL 2.4 HELP
          "Select Requirements Grill"
     LC_GrillName AT ROW 3.1 COL 14.4 COLON-ALIGNED NO-LABEL
     LL_AgeRelated1 AT ROW 3.1 COL 69.4
     CHILD-BRW AT ROW 4.29 COL 16.4 HELP
          "Select Sum Insured Limit"
     REQ-BRW AT ROW 13.95 COL 56.6 HELP
          "Underwriting Requirements List"
     TOOLBAR-RECT AT ROW 1.1 COL 2.6
     RECT-5 AT ROW 3.62 COL 15
     "Notes: Sum Insured Limits in USD" VIEW-AS TEXT
          SIZE 32.6 BY .71 AT ROW 13.95 COL 16.4
          FGCOLOR 4 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 116.6 BY 18.71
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
         TITLE              = "Underwriting Requirement Grills"
         COLUMN             = 17.6
         ROW                = 3.48
         HEIGHT             = 18.71
         WIDTH              = 116.6
         MAX-HEIGHT         = 18.71
         MAX-WIDTH          = 116.6
         VIRTUAL-HEIGHT     = 18.71
         VIRTUAL-WIDTH      = 116.6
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
/* BROWSE-TAB REQ1-BRW UW_SI CHILD-UPDATE-FRAME */
ASSIGN 
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "UWLIMITS-FORM".

/* SETTINGS FOR FILL-IN CODES.Code IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN LC_GrillName2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI2_Age-1 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI2_Age-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI2_Age-3 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI2_Age-4 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI2_Age-5 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI2_Age-6 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI2_Age-7 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN UWRGRILL.UW_ReqList[1] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
ASSIGN 
       UWRGRILL.UW_ReqList[1]:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN UWRGRILL.UW_ReqList[2] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
ASSIGN 
       UWRGRILL.UW_ReqList[2]:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN UWRGRILL.UW_ReqList[3] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
ASSIGN 
       UWRGRILL.UW_ReqList[3]:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN UWRGRILL.UW_ReqList[4] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
ASSIGN 
       UWRGRILL.UW_ReqList[4]:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN UWRGRILL.UW_ReqList[5] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
ASSIGN 
       UWRGRILL.UW_ReqList[5]:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN UWRGRILL.UW_ReqList[6] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
ASSIGN 
       UWRGRILL.UW_ReqList[6]:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN UWRGRILL.UW_ReqList[7] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
ASSIGN 
       UWRGRILL.UW_ReqList[7]:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN UWRGRILL.UW_SI IN FRAME CHILD-UPDATE-FRAME
   EXP-FORMAT                                                           */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW ORDER-FILL MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW RECT-5 MAIN-FRAME */
/* BROWSE-TAB REQ-BRW TEXT-12 MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "UWRGRILL-MAIN".

/* SETTINGS FOR FILL-IN LC_GrillName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME MAIN-FRAME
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
                "UWRGRILL-FORM".

/* SETTINGS FOR FILL-IN CODES.Code IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL EXP-FORMAT EXP-HELP                                        */
/* SETTINGS FOR FILL-IN CODES.Eng_Full IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-HELP                                                 */
/* SETTINGS FOR FILL-IN LI_Age-1 IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_Age-2 IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_Age-3 IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_Age-4 IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_Age-5 IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_Age-6 IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_Age-7 IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_AgeRelated IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME MAIN-UPDATE-FRAME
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

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME ORDER-FRAME
   NO-ENABLE                                                            */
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
     _TblList          = "ims.UWRGRILL"
     _Options          = "NO-LOCK"
     _Where[1]         = "UWRGRILL.UW_Grill = SUBSTR(CODES.Code,1,3)"
     _FldNameList[1]   > ims.UWRGRILL.UW_SI
"UWRGRILL.UW_SI" " Sum Ins/USD" ">>>,>>>,>>9" "integer" ? 4 ? 12 15 ? no ?
     _FldNameList[2]   > ims.UWRGRILL.UW_ReqList[1]
"UWRGRILL.UW_ReqList[1]" ? "X(15)" "character" ? ? ? 15 1 ? no ?
     _FldNameList[3]   > ims.UWRGRILL.UW_ReqList[2]
"UWRGRILL.UW_ReqList[2]" ? "X(15)" "character" ? ? ? 15 1 ? no ?
     _FldNameList[4]   > ims.UWRGRILL.UW_ReqList[3]
"UWRGRILL.UW_ReqList[3]" ? "X(15)" "character" ? ? ? 15 1 ? no ?
     _FldNameList[5]   > ims.UWRGRILL.UW_ReqList[4]
"UWRGRILL.UW_ReqList[4]" ? "X(15)" "character" ? ? ? 15 1 ? no ?
     _FldNameList[6]   > ims.UWRGRILL.UW_ReqList[5]
"UWRGRILL.UW_ReqList[5]" ? "X(15)" "character" ? ? ? 15 1 ? no ?
     _FldNameList[7]   > ims.UWRGRILL.UW_ReqList[6]
"UWRGRILL.UW_ReqList[6]" ? "X(15)" "character" ? ? ? 15 1 ? no ?
     _FldNameList[8]   > ims.UWRGRILL.UW_ReqList[7]
"UWRGRILL.UW_ReqList[7]" ? "X(15)" "character" ? ? ? 15 1 ? no ?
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
     _TblList          = "ims.CODES"
     _Options          = "NO-LOCK"
     _Where[1]         = "CODES.Tbl_Name = LC_UWGrill"
     _FldNameList[1]   > ims.CODES.Code
"CODES.Code" "Grill ID" "X(3)" "character" 15 4 ? ? ? ? no ?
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE REQ-BRW
/* Query rebuild information for BROWSE REQ-BRW
     _TblList          = "ims.UWREQ"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.UWREQ.UR_Code
"UWREQ.UR_Code" "RQ" ? "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.UWREQ.UR_Desc
"UWREQ.UR_Desc" ? ? "character" ? ? 4 ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE REQ-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE REQ1-BRW
/* Query rebuild information for BROWSE REQ1-BRW
     _TblList          = "ims.UWREQ"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.UWREQ.UR_Code
"UWREQ.UR_Code" "RQ" ? "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.UWREQ.UR_Desc
"UWREQ.UR_Desc" ? ? "character" ? ? 4 ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE REQ1-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME CHILD-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON ENTRY OF FRAME CHILD-UPDATE-FRAME /* Sum Insured Requirements */
DO:
  IF LC_ACTION = "View"
     THEN ENABLE REQ1-BRW WITH FRAME CHILD-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME CHILD-UPDATE-FRAME /* Sum Insured Requirements */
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Underwriting Requirements Grill */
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


&Scoped-define BROWSE-NAME CHILD-BRW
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
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME CODES.Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Code MAIN-WIN
ON LEAVE OF CODES.Code IN FRAME MAIN-UPDATE-FRAME /* Grill ID */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.Tbl_Name = LC_UWGrill AND MAIN-BUFFER.Code = {&SELF-NAME}:SCREEN-VALUE
   {incl\TM-MUniq.i}
   &UNDEFINE  MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CODES.Eng_Full
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Eng_Full MAIN-WIN
ON ENTRY OF CODES.Eng_Full IN FRAME MAIN-UPDATE-FRAME /* Description */
DO:
   APPLY "VALUE-CHANGED" TO LL_AgeRelated.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_AgeRelated
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AgeRelated MAIN-WIN
ON VALUE-CHANGED OF LL_AgeRelated IN FRAME MAIN-UPDATE-FRAME /* Age Related */
DO:
   ASSIGN LL_AgeRelated.
   IF NOT LL_AgeRelated THEN DO:
      ASSIGN LI_Age-1 = 99
             LI_Age-2 = 0
             LI_Age-3 = 0
             LI_Age-4 = 0
             LI_Age-5 = 0
             LI_Age-6 = 0
             LI_Age-7 = 0.
      DISABLE LI_Age-1 LI_Age-2 LI_Age-3 LI_Age-4 LI_Age-5 LI_Age-6 LI_Age-7 
         WITH FRAME MAIN-UPDATE-FRAME.
   END.
   ELSE DO:
      ASSIGN LI_Age-1 = LI2_Age-1 
             LI_Age-2 = LI2_Age-2 
             LI_Age-3 = LI2_Age-3 
             LI_Age-4 = LI2_Age-4 
             LI_Age-5 = LI2_Age-5 
             LI_Age-6 = LI2_Age-6 
             LI_Age-7 = LI2_Age-7.
      ENABLE  LI_Age-1 LI_Age-2 LI_Age-3 LI_Age-4 LI_Age-5 LI_Age-6 LI_Age-7 
         WITH FRAME MAIN-UPDATE-FRAME.
   END.
   DISPLAY LI_Age-1 LI_Age-2 LI_Age-3 LI_Age-4 LI_Age-5 LI_Age-6 LI_Age-7 
         WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LL_AgeRelated1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AgeRelated1 MAIN-WIN
ON VALUE-CHANGED OF LL_AgeRelated1 IN FRAME MAIN-FRAME /* Age Related */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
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
   IF AVAILABLE CODES THEN DO:
      ASSIGN LC_GrillName  = CODES.Eng_Full
             LC_GrillName2 = LC_GrillName
             CHILD-BRW:TOOLTIP = LC_GrillName + " Limits in USD".
      IF LL_AgeRelated THEN DO:
         ASSIGN LC_Age-1 = STRING(INTEGER(ENTRY(1,CODES.Frn_Full)),">9")
                UWRGRILL.UW_ReqList[1]:LABEL IN BROWSE CHILD-BRW = "Age <= " + LC_Age-1.
         DO i = 2 TO 7:
            LI_Work = INTEGER(ENTRY(i,CODES.Frn_Full)).
            IF LI_Work > 0 THEN DO:
               ASSIGN LC_Age-2 = STRING(INTEGER(ENTRY(i,CODES.Frn_Full)),">9")
                      LC_Work  = LC_Age-1 + "< Age <=" + LC_Age-2
                      LC_Age-1 = LC_Age-2.
            END.
            ELSE DO:
               ASSIGN LC_Work = "".
            END.
            CASE i:
               WHEN 2 THEN UWRGRILL.UW_ReqList[2]:LABEL IN BROWSE CHILD-BRW = LC_Work.
               WHEN 3 THEN UWRGRILL.UW_ReqList[3]:LABEL IN BROWSE CHILD-BRW = LC_Work.
               WHEN 4 THEN UWRGRILL.UW_ReqList[4]:LABEL IN BROWSE CHILD-BRW = LC_Work.
               WHEN 5 THEN UWRGRILL.UW_ReqList[5]:LABEL IN BROWSE CHILD-BRW = LC_Work.
               WHEN 6 THEN UWRGRILL.UW_ReqList[6]:LABEL IN BROWSE CHILD-BRW = LC_Work.
               WHEN 7 THEN UWRGRILL.UW_ReqList[7]:LABEL IN BROWSE CHILD-BRW = LC_Work.
            END CASE.
         END.
      END.
      ELSE DO:
         ASSIGN UWRGRILL.UW_ReqList[1]:LABEL IN BROWSE CHILD-BRW = "Required"
                UWRGRILL.UW_ReqList[2]:LABEL IN BROWSE CHILD-BRW = ""
                UWRGRILL.UW_ReqList[3]:LABEL IN BROWSE CHILD-BRW = ""
                UWRGRILL.UW_ReqList[4]:LABEL IN BROWSE CHILD-BRW = ""
                UWRGRILL.UW_ReqList[5]:LABEL IN BROWSE CHILD-BRW = ""
                UWRGRILL.UW_ReqList[6]:LABEL IN BROWSE CHILD-BRW = ""
                UWRGRILL.UW_ReqList[7]:LABEL IN BROWSE CHILD-BRW = "".
      END.
   END.
   ELSE
      ASSIGN LC_GrillName = "".
   DISPLAY LC_GrillName
           LL_AgeRelated1
      WITH FRAME MAIN-FRAME.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME REQ-BRW
&Scoped-define SELF-NAME REQ-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REQ-BRW MAIN-WIN
ON ENTRY OF REQ-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN B_Add:SENSITIVE = no
          B_Delete:SENSITIVE = no
          B_Edit:SENSITIVE = no
          B_Open:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME UWRGRILL.UW_ReqList[1]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UWRGRILL.UW_ReqList[1] MAIN-WIN
ON ENTRY OF UWRGRILL.UW_ReqList[1] IN FRAME CHILD-UPDATE-FRAME /* Req[1] */
DO:
   IF LC_Action = "Edit" THEN
      ASSIGN UWRGRILL.UW_ReqList[2]:SENSITIVE = (LI2_Age-2 > 0)
             UWRGRILL.UW_ReqList[3]:SENSITIVE = (LI2_Age-3 > 0)
             UWRGRILL.UW_ReqList[4]:SENSITIVE = (LI2_Age-4 > 0)
             UWRGRILL.UW_ReqList[5]:SENSITIVE = (LI2_Age-5 > 0)
             UWRGRILL.UW_ReqList[6]:SENSITIVE = (LI2_Age-6 > 0)
             UWRGRILL.UW_ReqList[7]:SENSITIVE = (LI2_Age-7 > 0).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UWRGRILL.UW_ReqList[1] MAIN-WIN
ON HELP OF UWRGRILL.UW_ReqList[1] IN FRAME CHILD-UPDATE-FRAME /* Req[1] */
DO:
   &SCOPED-DEFINE MULTIPLE-SEL     yes
   {incl\FldHelp.i "help\UWReqm.w(False, INPUT-OUTPUT LC_WORK)"}
   IF LC_WORK <> "" THEN
      ASSIGN SELF:SCREEN-VALUE = REPLACE(LC_WORK, ",", "").
   &UNDEFINE MULTIPLE-SEL
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UWRGRILL.UW_ReqList[1] MAIN-WIN
ON LEAVE OF UWRGRILL.UW_ReqList[1] IN FRAME CHILD-UPDATE-FRAME /* Req[1] */
DO:
   RUN CHECK-REQ-LIST({&SELF-NAME}:SCREEN-VALUE).
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME UWRGRILL.UW_ReqList[2]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UWRGRILL.UW_ReqList[2] MAIN-WIN
ON HELP OF UWRGRILL.UW_ReqList[2] IN FRAME CHILD-UPDATE-FRAME /* Req[2] */
DO:
   &SCOPED-DEFINE MULTIPLE-SEL     yes
   {incl\FldHelp.i "help\UWReqm.w(False, INPUT-OUTPUT LC_WORK)"}
   IF LC_WORK <> "" THEN
      ASSIGN SELF:SCREEN-VALUE = REPLACE(LC_WORK, ",", "").
   &UNDEFINE MULTIPLE-SEL
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UWRGRILL.UW_ReqList[2] MAIN-WIN
ON LEAVE OF UWRGRILL.UW_ReqList[2] IN FRAME CHILD-UPDATE-FRAME /* Req[2] */
DO:
   RUN CHECK-REQ-LIST({&SELF-NAME}:SCREEN-VALUE).
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME UWRGRILL.UW_ReqList[3]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UWRGRILL.UW_ReqList[3] MAIN-WIN
ON HELP OF UWRGRILL.UW_ReqList[3] IN FRAME CHILD-UPDATE-FRAME /* Req[3] */
DO:
   &SCOPED-DEFINE MULTIPLE-SEL     yes
   {incl\FldHelp.i "help\UWReqm.w(False, INPUT-OUTPUT LC_WORK)"}
   IF LC_WORK <> "" THEN
      ASSIGN SELF:SCREEN-VALUE = REPLACE(LC_WORK, ",", "").
   &UNDEFINE MULTIPLE-SEL
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UWRGRILL.UW_ReqList[3] MAIN-WIN
ON LEAVE OF UWRGRILL.UW_ReqList[3] IN FRAME CHILD-UPDATE-FRAME /* Req[3] */
DO:
   RUN CHECK-REQ-LIST({&SELF-NAME}:SCREEN-VALUE).
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME UWRGRILL.UW_ReqList[4]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UWRGRILL.UW_ReqList[4] MAIN-WIN
ON HELP OF UWRGRILL.UW_ReqList[4] IN FRAME CHILD-UPDATE-FRAME /* Req[4] */
DO:
   &SCOPED-DEFINE MULTIPLE-SEL     yes
   {incl\FldHelp.i "help\UWReqm.w(False, INPUT-OUTPUT LC_WORK)"}
   IF LC_WORK <> "" THEN
      ASSIGN SELF:SCREEN-VALUE = REPLACE(LC_WORK, ",", "").
   &UNDEFINE MULTIPLE-SEL
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UWRGRILL.UW_ReqList[4] MAIN-WIN
ON LEAVE OF UWRGRILL.UW_ReqList[4] IN FRAME CHILD-UPDATE-FRAME /* Req[4] */
DO:
   RUN CHECK-REQ-LIST({&SELF-NAME}:SCREEN-VALUE).
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME UWRGRILL.UW_ReqList[5]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UWRGRILL.UW_ReqList[5] MAIN-WIN
ON HELP OF UWRGRILL.UW_ReqList[5] IN FRAME CHILD-UPDATE-FRAME /* Req[5] */
DO:
   &SCOPED-DEFINE MULTIPLE-SEL     yes
   {incl\FldHelp.i "help\UWReqm.w(False, INPUT-OUTPUT LC_WORK)"}
   IF LC_WORK <> "" THEN
      ASSIGN SELF:SCREEN-VALUE = REPLACE(LC_WORK, ",", "").
   &UNDEFINE MULTIPLE-SEL
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UWRGRILL.UW_ReqList[5] MAIN-WIN
ON LEAVE OF UWRGRILL.UW_ReqList[5] IN FRAME CHILD-UPDATE-FRAME /* Req[5] */
DO:
   RUN CHECK-REQ-LIST({&SELF-NAME}:SCREEN-VALUE).
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME UWRGRILL.UW_ReqList[6]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UWRGRILL.UW_ReqList[6] MAIN-WIN
ON HELP OF UWRGRILL.UW_ReqList[6] IN FRAME CHILD-UPDATE-FRAME /* Req[6] */
DO:
   &SCOPED-DEFINE MULTIPLE-SEL     yes
   {incl\FldHelp.i "help\UWReqm.w(False, INPUT-OUTPUT LC_WORK)"}
   IF LC_WORK <> "" THEN
      ASSIGN SELF:SCREEN-VALUE = REPLACE(LC_WORK, ",", "").
   &UNDEFINE MULTIPLE-SEL
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UWRGRILL.UW_ReqList[6] MAIN-WIN
ON LEAVE OF UWRGRILL.UW_ReqList[6] IN FRAME CHILD-UPDATE-FRAME /* Req[6] */
DO:
   RUN CHECK-REQ-LIST({&SELF-NAME}:SCREEN-VALUE).
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME UWRGRILL.UW_ReqList[7]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UWRGRILL.UW_ReqList[7] MAIN-WIN
ON HELP OF UWRGRILL.UW_ReqList[7] IN FRAME CHILD-UPDATE-FRAME /* Req[7] */
DO:
   &SCOPED-DEFINE MULTIPLE-SEL     yes
   {incl\FldHelp.i "help\UWReqm.w(False, INPUT-OUTPUT LC_WORK)"}
   IF LC_WORK <> "" THEN
      ASSIGN SELF:SCREEN-VALUE = REPLACE(LC_WORK, ",", "").
   &UNDEFINE MULTIPLE-SEL
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UWRGRILL.UW_ReqList[7] MAIN-WIN
ON LEAVE OF UWRGRILL.UW_ReqList[7] IN FRAME CHILD-UPDATE-FRAME /* Req[7] */
DO:
   RUN CHECK-REQ-LIST({&SELF-NAME}:SCREEN-VALUE).
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME UWRGRILL.UW_SI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UWRGRILL.UW_SI MAIN-WIN
ON ENTRY OF UWRGRILL.UW_SI IN FRAME CHILD-UPDATE-FRAME /* Sum Insured */
DO:
   ASSIGN UWRGRILL.UW_ReqList[2]:SENSITIVE = (LI2_Age-2 > 0)
          UWRGRILL.UW_ReqList[3]:SENSITIVE = (LI2_Age-3 > 0)
          UWRGRILL.UW_ReqList[4]:SENSITIVE = (LI2_Age-4 > 0)
          UWRGRILL.UW_ReqList[5]:SENSITIVE = (LI2_Age-5 > 0)
          UWRGRILL.UW_ReqList[6]:SENSITIVE = (LI2_Age-6 > 0)
          UWRGRILL.UW_ReqList[7]:SENSITIVE = (LI2_Age-7 > 0).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UWRGRILL.UW_SI MAIN-WIN
ON LEAVE OF UWRGRILL.UW_SI IN FRAME CHILD-UPDATE-FRAME /* Sum Insured */
DO:
   &SCOPED-DEFINE CHILD-UNIQUE CHILD-BUFFER.UW_Grill = {&MAIN-KEY} AND CHILD-BUFFER.UW_SI = INTEGER({&SELF-NAME}:SCREEN-VALUE)
   {incl\TM-CUniq.i}
   &UNDEFINE  CHILD-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
ASSIGN LC_UWGrill = "_UWREQ-GRILLS"
       CHILD-BRW:NUM-LOCKED-COLUMNS = 1.

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

{insur\re\uwrgrill.msc}             /* MAIN  Table SPECIAL Code - Void file */
&IF DEFINED(CHILD-TABLE) > 0 &THEN
{incl\Void.csc}                     /* CHILD Table SPECIAL Code - Void file */
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CHECK-REQ-LIST MAIN-WIN 
PROCEDURE CHECK-REQ-LIST :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DEF INPUT PARAMETER P_LIST AS CHAR NO-UNDO.

DEF VAR i                  AS INT  NO-UNDO.
DEF VAR LI_Length          AS INT  NO-UNDO.
DEF VAR LC_ERRORS          AS CHAR NO-UNDO.
DEF VAR LC_List            AS CHAR NO-UNDO.

IF TRIM(P_LIST) = "" THEN RETURN "".

ASSIGN LC_List   = REPLACE(TRIM(P_LIST)," ", "_")
       LI_Length = LENGTH(TRIM(LC_LIST))
       LC_ERRORS = "".
DO i = 1 TO LI_Length:
   FIND UWREQ WHERE UWREQ.UR_Code = SUBSTR(LC_LIST, i, 1) NO-LOCK NO-ERROR.
   IF NOT AVAILABLE UWREQ
      THEN LC_ERRORS = LC_ERRORS + SUBSTR(LC_LIST, i, 1).
END.
IF LC_ERRORS <> "" THEN DO:
   MESSAGE "The following Codes: [" + LC_ERRORS + "] are Invalid!"
      VIEW-AS ALERT-BOX ERROR
        IN WINDOW MAIN-WIN.
   RETURN "ERROR".
END.
RETURN "".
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
  DISPLAY LC_GrillName2 LI2_Age-1 LI2_Age-2 LI2_Age-3 LI2_Age-4 LI2_Age-5 
          LI2_Age-6 LI2_Age-7 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CODES THEN 
    DISPLAY CODES.Code 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE UWRGRILL THEN 
    DISPLAY UWRGRILL.UW_SI UWRGRILL.UW_ReqList[1] UWRGRILL.UW_ReqList[2] 
          UWRGRILL.UW_ReqList[3] UWRGRILL.UW_ReqList[4] UWRGRILL.UW_ReqList[5] 
          UWRGRILL.UW_ReqList[6] UWRGRILL.UW_ReqList[7] 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE UWRGRILL.UW_SI REQ1-BRW UWRGRILL.UW_ReqList[1] UWRGRILL.UW_ReqList[2] 
         UWRGRILL.UW_ReqList[3] UWRGRILL.UW_ReqList[4] UWRGRILL.UW_ReqList[5] 
         UWRGRILL.UW_ReqList[6] UWRGRILL.UW_ReqList[7] RECT-2 B_OK_CHILD 
         B_Cancel_CHILD BN_First_Child BN_Prev_Child BN_Next_Child 
         BN_Last_Child B_HELP_CHILD 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  DISPLAY LC_GrillName LL_AgeRelated1 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE TOOLBAR-RECT B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP 
         Btn_Done MAIN-BRW LL_AgeRelated1 CHILD-BRW REQ-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LL_AgeRelated LI_Age-1 LI_Age-2 LI_Age-3 LI_Age-4 LI_Age-5 LI_Age-6 
          LI_Age-7 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CODES THEN 
    DISPLAY CODES.Code CODES.Eng_Full 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE CODES.Code CODES.Eng_Full LL_AgeRelated LI_Age-1 LI_Age-2 LI_Age-3 
         LI_Age-4 LI_Age-5 LI_Age-6 LI_Age-7 B_OK_MAIN B_Cancel_MAIN 
         BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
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

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i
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


