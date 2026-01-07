&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
     TEMPLATE:  TBLMAINT.W
       AUTHOR:  DATA QUEST - Nabil J. Salloum
         DATE:  September 20th, 1995.

      PURPOSE:  Maintenance of TWO Tables Related in a PARENT/CHILD RELATION

  --- PROGRAM SPECIFIC DOCUMENTATION -----------------------------------------

         File:  root\modules.w
  Description:  System Modules & Access Record for Buttons
   Parameters:  Input        <none>
                Output       <none>
       Author:  Nabil J. Salloum
      Created:  October 11, 1995

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE DIR              dev\<username>\

&SCOPED-DEFINE MODULE           MODULES
&SCOPED-DEFINE SUB-MODULE       ACCESS
&SCOPED-DEFINE MAIN-TABLE       MODULES
&SCOPED-DEFINE MAIN-KEY         MODULES.Module
&SCOPED-DEFINE MAIN-LOG         MODULES.Module
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        BY MODULES.Module
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE BUTTONS-2        B_Files
&SCOPED-DEFINE BUT2-LIST        B_Files
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DESC           MODULES.Module_Desc
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
/*&SCOPED-DEFINE M-ANXT-P       used for Add button   */
&SCOPED-DEFINE M-NXT-P          MODULES.Module_Desc
&SCOPED-DEFINE M-DEL-MSG        "Table: " + {&MAIN-KEY} SKIP(1) ~
    "Note: All of its Related Records will be Deleted too!" SKIP(1)~
    "Proceed with DELETE"

/* DQ-CHANGE - The MAIN-VALIDATE is an include file for TABLE Validation
   on OK Button, UNCOMMENT and use if REQUIRED...
&SCOPED-DEFINE MAIN-VALIDATE    
*/


&SCOPED-DEFINE CHILD-TABLE      ACCESS
&IF DEFINED(CHILD-TABLE) > 0 &THEN
&SCOPED-DEFINE CHILD-RELKEY     ACCESS.Module
&SCOPED-DEFINE CHILD-KEY        ACCESS.Button
&SCOPED-DEFINE CHILD-LOG        ACCESS.Module + "-" + ACCESS.Button
&SCOPED-DEFINE CHILD-WHERE      WHERE ACCESS.Module = MODULES.Module
&SCOPED-DEFINE CHILD-By-1       BY ACCESS.Module BY ACCESS.Button
&SCOPED-DEFINE CHILD-By-2       
&SCOPED-DEFINE CHILD-ADD-ONE    False
&SCOPED-DEFINE BUTTONS-3        
/* &SCOPED-DEFINE BUT3-LIST        */
&SCOPED-DEFINE CKL              {&CHILD-KEY}
&SCOPED-DEFINE ACK              {&CHILD-RELKEY} = {&MAIN-KEY} 
&SCOPED-DEFINE CKOFF            {&CHILD-KEY}:SENSITIVE = no  
&SCOPED-DEFINE C-NXT-P          Button_Desc
&SCOPED-DEFINE C-DEL-MSG        "Table: " + {&MAIN-KEY}  SKIP(1)~
                                " Code: " + {&CHILD-KEY} SKIP(1)~
                                "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      True

/* DQ-CHANGE - The CHILD-VALIDATE is an include file for TABLE Validation
   on OK Button, UNCOMMENT and use if REQUIRED...
&SCOPED-DEFINE CHILD-VALIDATE    
*/
&ENDIF

/* DQ-CHANGE - The MANDATORY-LIST is a SPACE separated list of fields in 
   BOTH the MAIN-UPDATE-FRAME and CHILD-UPDATE-FRAME that must not be left
   empty when OK Button is Pressed */
&SCOPED-DEFINE MANDATORY-LIST     MODULES.Module ACCESS.Button

/* DQ-CHANGE - The CALCULATOR-LIST is a COMMA separated list of NUMERIC fields 
   where HELP will invoke the util\Calc.w program
&SCOPED-DEFINE CALCULATOR-LIST
*/

/* DQ-CHANGE - The CALENDAR-LIST is a COMMA separated list of DATE fields 
   where HELP will invoke the util\Calendar.w program */
&SCOPED-DEFINE CALENDAR-LIST    MODULES.Installed

/* DQ-CHANGE - The CAPS-LIST is a COMMA separated list of fields in 
   BOTH the MAIN-UPDATE-FRAME and CHILD-UPDATE-FRAME that will be changed
   to CAPS on ANY PRINTABLE */
&SCOPED-DEFINE CAPS-LIST      MODULES.Module, ACCESS.Button


/* DQ-CHANGE - The RETURN-LIST is a COMMA separated list of fields of type
   CHECKBOX, RADIO-BUTTONS or COMBO-BOX that will move ON RETURN */
&SCOPED-DEFINE RETURN-LIST     ACCESS.Log_Event, MODULES.Module_Status


/* PARAMETERS DEFINITIONS:                                                    */


{incl\TM-Init.i}                /* Define and Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
       LC_ORDLST_MAIN        = "Module Name,1"
       LI_ORD_CHILD          = 0                       /* Disabled            */
       LC_ORDLST_CHILD       = "Module,1".

/* APPLICATION LOCAL VARIABLES:                                               */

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
&Scoped-define INTERNAL-TABLES ACCESS MODULES

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW ACCESS.Button ACCESS.Button_Desc ~
ACCESS.Level ACCESS.Log_Event 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define QUERY-STRING-CHILD-BRW FOR EACH ACCESS NO-LOCK
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH ACCESS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW ACCESS
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW ACCESS


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW MODULES.Module 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH MODULES NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH MODULES NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW MODULES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW MODULES


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS ACCESS.Button_Desc ACCESS.Calls_Module ~
ACCESS.Log_Event ACCESS.Level ACCESS.Password ACCESS.HideSecurity ~
ACCESS.Units ACCESS.Users 
&Scoped-define ENABLED-TABLES ACCESS
&Scoped-define FIRST-ENABLED-TABLE ACCESS
&Scoped-Define ENABLED-OBJECTS B_OK_CHILD B_Cancel_CHILD BN_First_Child ~
BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
&Scoped-Define DISPLAYED-FIELDS MODULES.Module ACCESS.Button ~
ACCESS.Button_Desc ACCESS.Calls_Module ACCESS.Log_Event ACCESS.Level ~
ACCESS.Password ACCESS.HideSecurity ACCESS.Units ACCESS.Users 
&Scoped-define DISPLAYED-TABLES MODULES ACCESS
&Scoped-define FIRST-DISPLAYED-TABLE MODULES
&Scoped-define SECOND-DISPLAYED-TABLE ACCESS


/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 MODULES.Module_Desc ORDER-FILL MODULES.Module_Status 
&Scoped-define List-2 MODULES.Module_Desc MODULES.Module_Status ~
MODULES.Author MODULES.Installed MODULES.Pathname MODULES.Program ~
MODULES.ModDetails MODULES.SysModule 
&Scoped-define List-3 ACCESS.Button_Desc ACCESS.Calls_Module ~
ACCESS.Log_Event ACCESS.Level ACCESS.Password ACCESS.HideSecurity ~
ACCESS.Units ACCESS.Users 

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

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 101.6 BY 1.86.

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

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     LABEL "Order" 
     VIEW-AS FILL-IN 
     SIZE 28 BY 1.05
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE MAIN-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 117.6 BY 2.91.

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

DEFINE BUTTON B_Files 
     IMAGE-UP FILE "icons/bfile3-u":U
     IMAGE-DOWN FILE "icons/bfile3-d":U
     IMAGE-INSENSITIVE FILE "icons/bfile3-h":U NO-FOCUS
     LABEL "Files...":L 
     SIZE 8 BY 1.91 TOOLTIP "Select Program".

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
      ACCESS SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      MODULES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      ACCESS.Button FORMAT "X(80)":U COLUMN-FGCOLOR 4 COLUMN-FONT 4
      ACCESS.Button_Desc FORMAT "X(44)":U COLUMN-FONT 4
      ACCESS.Level FORMAT ">9":U
      ACCESS.Log_Event FORMAT "yes/no":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 87.2 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      MODULES.Module FORMAT "X(23)":U COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 27.8 BY 12.14
         BGCOLOR 15 FGCOLOR 9 FONT 8.


/* ************************  Frame Definitions  *********************** */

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
          "Select System Module"
     CHILD-BRW AT ROW 4.38 COL 32.6 HELP
          "Select Button"
     MODULES.Module_Desc AT ROW 16.91 COL 17.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 57.6 BY 1.05
          FGCOLOR 4 FONT 4
     ORDER-FILL AT ROW 16.91 COL 89.2 COLON-ALIGNED
     MODULES.Module_Status AT ROW 18.33 COL 19.8 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "Not Available", 0,
"Development", 1,
"Available", 2
          SIZE 64 BY 1.05
          FGCOLOR 4 FONT 4
     TOOLBAR-RECT AT ROW 1.24 COL 2.4
     MAIN-RECT AT ROW 16.67 COL 2.4
     " Modules" VIEW-AS TEXT
          SIZE 11.4 BY .81 AT ROW 3.43 COL 2.4
          FGCOLOR 4 
     "Tasks" VIEW-AS TEXT
          SIZE 8 BY .81 AT ROW 3.43 COL 32.6
          FGCOLOR 4 
     "Status:" VIEW-AS TEXT
          SIZE 6.6 BY .81 AT ROW 18.33 COL 12.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 120.8 BY 19.05.

DEFINE FRAME CHILD-UPDATE-FRAME
     MODULES.Module AT ROW 1.24 COL 12.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 29.6 BY 1.05
          FGCOLOR 4 
     ACCESS.Button AT ROW 2.33 COL 12.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 29.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     ACCESS.Button_Desc AT ROW 2.33 COL 43.6 COLON-ALIGNED NO-LABEL DEBLANK 
          VIEW-AS FILL-IN 
          SIZE 64.6 BY 1.05
          FGCOLOR 1 
     ACCESS.Calls_Module AT ROW 3.52 COL 12.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Calls"
          VIEW-AS FILL-IN 
          SIZE 29.6 BY 1.05
          FGCOLOR 1 
     ACCESS.Log_Event AT ROW 3.52 COL 85
          VIEW-AS TOGGLE-BOX
          SIZE 15 BY 1 TOOLTIP "Log Event when Fired?"
          FGCOLOR 1 FONT 4
     ACCESS.Level AT ROW 4.67 COL 12.2 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6.2 BY 1.05
          FGCOLOR 1 
     ACCESS.Password AT ROW 4.67 COL 43.8 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(16)"
          VIEW-AS FILL-IN 
          SIZE 21 BY 1.05
          FGCOLOR 1 
     ACCESS.HideSecurity AT ROW 4.67 COL 85
          VIEW-AS TOGGLE-BOX
          SIZE 18.8 BY 1 TOOLTIP "Hide in Security Administration?"
          FGCOLOR 1 FONT 4
     ACCESS.Units AT ROW 6 COL 14.4 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 89.4 BY 2.71
          FGCOLOR 1 
     ACCESS.Users AT ROW 9.24 COL 14.4 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 89.4 BY 2.71
          FGCOLOR 1 
     B_OK_CHILD AT ROW 17.29 COL 3.4 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 17.29 COL 20.8 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 17.29 COL 73
     BN_Prev_Child AT ROW 17.29 COL 78.6
     BN_Next_Child AT ROW 17.29 COL 84.2
     BN_Last_Child AT ROW 17.29 COL 89.8
     B_HELP_CHILD AT ROW 17.29 COL 96.4 HELP
          "Help"
     RECT-2 AT ROW 17.05 COL 2
     "Units:" VIEW-AS TEXT
          SIZE 6.8 BY .81 AT ROW 5.91 COL 7.4
     "Users:" VIEW-AS TEXT
          SIZE 7.6 BY .81 AT ROW 9.1 COL 6.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 121.2 BY 19.05
         FONT 8
         TITLE "Action Button":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     B_Files AT ROW 5.86 COL 74.2 HELP
          "Choose File"
     MODULES.Module AT ROW 1.29 COL 14 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 29.6 BY 1.1
          BGCOLOR 15 FGCOLOR 4 
     MODULES.Module_Desc AT ROW 2.57 COL 14 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 57.6 BY 1.1
          BGCOLOR 15 FGCOLOR 9 
     MODULES.Module_Status AT ROW 3.91 COL 16 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "Not Available", 0,
"Development", 1,
"Available", 2
          SIZE 64.6 BY .81
          FGCOLOR 9 FONT 4
     MODULES.Author AT ROW 5.14 COL 14 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.1
          FGCOLOR 9 
     MODULES.Installed AT ROW 5.14 COL 57.6 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.1
          FGCOLOR 9 
     MODULES.Pathname AT ROW 6.52 COL 14 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 57.6 BY 1.1
          BGCOLOR 15 FGCOLOR 9 
     MODULES.Program AT ROW 7.81 COL 14 COLON-ALIGNED DEBLANK  FORMAT "X(20)"
          VIEW-AS FILL-IN 
          SIZE 22.6 BY 1.1
          BGCOLOR 15 FGCOLOR 9 
     MODULES.ModDetails AT ROW 9.14 COL 16 NO-LABEL
          VIEW-AS EDITOR MAX-CHARS 500 SCROLLBAR-VERTICAL
          SIZE 61.8 BY 7.67 TOOLTIP "Detailed Description"
          BGCOLOR 15 FGCOLOR 4 FONT 4
     MODULES.SysModule AT ROW 9.14 COL 83.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Security Administration", "1SA":U,
"Central Files", "2CF":U,
"General Accounting", "3GA":U,
"Insurance Business Setup", "4IS":U,
"Insurance Business Process", "5IP":U,
"Agent System", "6AB":U,
"Undefined", ""
          SIZE 31.6 BY 6 TOOLTIP "System Module"
          FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 17.24 COL 3.4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 17.24 COL 19.6 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 17.24 COL 55.6
     BN_Prev_Main AT ROW 17.24 COL 61.2
     BN_Next_Main AT ROW 17.24 COL 66.8
     BN_Last_Main AT ROW 17.24 COL 72.4
     B_HELP_MAIN AT ROW 17.24 COL 79 HELP
          "Help"
     RECT-1 AT ROW 17 COL 2
     "Status:" VIEW-AS TEXT
          SIZE 7.6 BY .81 AT ROW 3.91 COL 7.8
     "Details:" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 9.14 COL 7.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 121.2 BY 19.05
         FONT 8
         TITLE "System Module":L.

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
         TITLE              = "System Modules"
         COLUMN             = 16.2
         ROW                = 3.76
         HEIGHT             = 19.05
         WIDTH              = 121.2
         MAX-HEIGHT         = 19.05
         MAX-WIDTH          = 121.2
         VIRTUAL-HEIGHT     = 19.05
         VIRTUAL-WIDTH      = 121.2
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
/* SETTINGS FOR FRAME CHILD-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN ACCESS.Button IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ACCESS.Button_Desc IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "ACCESS-FORM".

/* SETTINGS FOR FILL-IN ACCESS.Calls_Module IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX ACCESS.HideSecurity IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN ACCESS.Level IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX ACCESS.Log_Event IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN MODULES.Module IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ACCESS.Password IN FRAME CHILD-UPDATE-FRAME
   3 EXP-FORMAT                                                         */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR ACCESS.Units IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
ASSIGN 
       ACCESS.Units:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR EDITOR ACCESS.Users IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
ASSIGN 
       ACCESS.Users:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Btn_Done MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW MAIN-BRW MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "MODULES-MAIN".

/* SETTINGS FOR RECTANGLE MAIN-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN MODULES.Module_Desc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET MODULES.Module_Status IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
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

/* SETTINGS FOR FILL-IN MODULES.Author IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "MODULES-FORM".

/* SETTINGS FOR FILL-IN MODULES.Installed IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       MODULES.Installed:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR EDITOR MODULES.ModDetails IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       MODULES.ModDetails:AUTO-INDENT IN FRAME MAIN-UPDATE-FRAME      = TRUE.

/* SETTINGS FOR FILL-IN MODULES.Module_Desc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET MODULES.Module_Status IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN MODULES.Pathname IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN MODULES.Program IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET MODULES.SysModule IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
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
     _TblList          = "ims.ACCESS"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.ACCESS.Button
"ACCESS.Button" ? ? "character" ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.ACCESS.Button_Desc
"ACCESS.Button_Desc" ? "X(44)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   = ims.ACCESS.Level
     _FldNameList[4]   = ims.ACCESS.Log_Event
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
     _TblList          = "ims.MODULES"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.MODULES.Module
"MODULES.Module" ? "X(23)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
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
ON HELP OF FRAME CHILD-UPDATE-FRAME /* Action Button */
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* System Module */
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME ACCESS.Button
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACCESS.Button MAIN-WIN
ON LEAVE OF ACCESS.Button IN FRAME CHILD-UPDATE-FRAME /* Button */
DO:
   &SCOPED-DEFINE CHILD-UNIQUE CHILD-BUFFER.Module = ACCESS.Module AND ~
                               CHILD-BUFFER.Button = {&SELF-NAME}:SCREEN-VALUE

   {incl\TM-CUniq.i}

   &UNDEFINE CHILD-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Files
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Files MAIN-WIN
ON CHOOSE OF B_Files IN FRAME MAIN-UPDATE-FRAME /* Files... */
DO:
   DEF VAR FileName   AS CHAR       NO-UNDO.
   DEF VAR DirName    AS CHAR       NO-UNDO.
   DEF VAR OK_Pressed AS LOG        NO-UNDO.
   DEF VAR i          AS INT        NO-UNDO.

   FileName = Pathname:SCREEN-VALUE + MODULES.Program:SCREEN-VALUE.
   IF FileName = ""
      THEN ASSIGN DirName  = GC_DIR
                  FileName = GC_DIR + "*.w".
      ELSE ASSIGN DirName  = GC_DIR + Pathname:SCREEN-VALUE
                  FileName = GC_DIR + FileName.
   
   SYSTEM-DIALOG GET-FILE FileName
                 TITLE "Choose Program to Run"
                 FILTERS "Procedures   (*.p)"  "*.p",
                         "UIB Programs (*.w)"  "*.w"
                 INITIAL-FILTER 2
                 INITIAL-DIR DirName
                 DEFAULT-EXTENSION "*.w"
                 MUST-EXIST
                 USE-FILENAME
                 UPDATE OK_Pressed
              IN WINDOW ACTIVE-WINDOW.
   IF OK_Pressed THEN
      DO:
         ASSIGN FileName = LC(REPLACE(FileName, GC_DIR, ""))
                       i = NUM-ENTRIES(FileName, "\").
         IF i > 0
            THEN ASSIGN Program:SCREEN-VALUE  = ENTRY(i, FileName, "\")
                        Pathname:SCREEN-VALUE = 
                                 REPLACE(FileName,
                                                PROGRAM:SCREEN-VALUE, "").
            ELSE ASSIGN Program:SCREEN-VALUE  = FileName
                        Pathname:SCREEN-VALUE = "".
      END.
   APPLY "ENTRY" TO MODULES.Pathname IN FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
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
      RUN EDIT_BUTTON.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON DELETE-CHARACTER OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE = yes THEN DO:
      RUN DELETE_BUTTON.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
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
      RUN ADD_BUTTON.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN DO:
      RUN EDIT_BUTTON.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RETURN OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN DO:
      RUN VIEW_BUTTON.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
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


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN DO:
      RUN EDIT_BUTTON.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE = yes THEN DO:
      RUN DELETE_BUTTON.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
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
      RUN ADD_BUTTON.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN DO:
      RUN EDIT_BUTTON.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN DO:
      RUN VIEW_BUTTON.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME MODULES.Module
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MODULES.Module MAIN-WIN
ON LEAVE OF MODULES.Module IN FRAME MAIN-UPDATE-FRAME /* Module */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.Module = {&SELF-NAME}:SCREEN-VALUE

   {incl\TM-MUNIQ.i}

   &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME ACCESS.Units
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACCESS.Units MAIN-WIN
ON HELP OF ACCESS.Units IN FRAME CHILD-UPDATE-FRAME /* Dep. List */
OR "MOUSE-SELECT-DBLCLICK" OF {&SELF-NAME} IN FRAME CHILD-UPDATE-FRAME
DO:
  {incl\FldHelp.i "help\unit_idm.w('A',True, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ACCESS.Users
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACCESS.Users MAIN-WIN
ON HELP OF ACCESS.Users IN FRAME CHILD-UPDATE-FRAME /* Users List */
OR "MOUSE-SELECT-DBLCLICK" OF {&SELF-NAME} IN FRAME CHILD-UPDATE-FRAME
DO:
  {incl\FldHelp.i "help\user_idm.w(True, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

/* SPECIAL CODE: Replace the following 2 includes by appropriate files */

{incl\Void.msc}                   /* MAIN  Table SPECIAL Code - Void file */
&IF DEFINED(CHILD-TABLE) > 0 &THEN
{incl\Void.csc}                   /* CHILD Table SPECIAL Code - Void file */
&ENDIF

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
  IF AVAILABLE ACCESS THEN 
    DISPLAY ACCESS.Button ACCESS.Button_Desc ACCESS.Calls_Module ACCESS.Log_Event 
          ACCESS.Level ACCESS.Password ACCESS.HideSecurity ACCESS.Units 
          ACCESS.Users 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE MODULES THEN 
    DISPLAY MODULES.Module 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE ACCESS.Button_Desc ACCESS.Calls_Module ACCESS.Log_Event ACCESS.Level 
         ACCESS.Password ACCESS.HideSecurity ACCESS.Units ACCESS.Users 
         B_OK_CHILD B_Cancel_CHILD BN_First_Child BN_Prev_Child BN_Next_Child 
         BN_Last_Child B_HELP_CHILD 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  DISPLAY ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE MODULES THEN 
    DISPLAY MODULES.Module_Desc MODULES.Module_Status 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW CHILD-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE MODULES THEN 
    DISPLAY MODULES.Module MODULES.Module_Desc MODULES.Module_Status 
          MODULES.Author MODULES.Installed MODULES.Pathname MODULES.Program 
          MODULES.ModDetails MODULES.SysModule 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Files MODULES.Module MODULES.Module_Desc MODULES.Module_Status 
         MODULES.Author MODULES.Installed MODULES.Pathname MODULES.Program 
         MODULES.ModDetails MODULES.SysModule B_OK_MAIN B_Cancel_MAIN 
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

