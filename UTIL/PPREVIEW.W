&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME Print-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Print-Win 
/*------------------------------------------------------------------------
               File: util\PPreview.w
        Description: Print Preview Called from Printing Programs
   Input Parameters: PR_FileName
  Output Parameters: <none>
             Author: Nabil J. Salloum
            Created: August 23, 1996
  ------------------------------------------------------------------------*/
CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\SYSVAR.i "new" "global"}
{incl\UIBisRun.i}              
DEF VAR PR_FileName AS CHAR INIT "PView" NO-UNDO.
DEF VAR PR_Direct   AS LOG  INIT True    NO-UNDO.
DEF VAR PR_Printed  AS LOG               NO-UNDO.
DEF VAR PR_Saved    AS LOG               NO-UNDO.
&ELSE
{incl\SYSVAR.i}
DEF INPUT  PARAMETER PR_FileName AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PR_Direct   AS LOG  NO-UNDO.
DEF OUTPUT PARAMETER PR_Printed  AS LOG  NO-UNDO.
DEF OUTPUT PARAMETER PR_Saved     AS LOG  NO-UNDO.
&ENDIF

/* APPLICATION LOCAL VARIABLES:                     */
def var ans as logical NO-UNDO.
def var x as int NO-UNDO.

DEF VAR LC_File AS CHAR NO-UNDO.
DEF VAR LC_PTR  AS CHAR NO-UNDO.
DEF VAR I       AS INT  NO-UNDO.

DEF STREAM PRN-FILE.

DEF VAR WH_FIELD-WIDGET     AS WIDGET-HANDLE         NO-UNDO.

DEF VAR LC_REPORT      AS CHAR FORMAT "x(20)" NO-UNDO.
DEF VAR LI_NFiles      AS INT  NO-UNDO.
DEF VAR LL_FPage       AS LOG  NO-UNDO.
DEF VAR LC_User        AS CHAR FORMAT "x(12)" NO-UNDO.
DEF VAR LD_Date        AS DATE NO-UNDO.
DEF VAR LC_Time        AS CHAR FORMAT "x(10)" NO-UNDO.
DEF VAR LC_Printer     AS CHAR FORMAT "x(40)" NO-UNDO.
DEF VAR LC_Paper       AS CHAR FORMAT "x(40)" NO-UNDO.
DEF VAR LC_Orientation AS CHAR FORMAT "x(1)" NO-UNDO.
DEF VAR LI_Font        AS INT  NO-UNDO.
DEF VAR LI_Lines       AS INT  NO-UNDO.
DEF VAR LC_RepDesc     AS CHAR FORMAT "x(40)" NO-UNDO.
DEF VAR LC_RepName     AS CHAR FORMAT "x(40)" EXTENT 3 NO-UNDO.
DEF VAR LC_Files       AS CHAR FORMAT "x(40)" EXTENT 3 NO-UNDO.
DEF VAR LC_RepFile     AS CHAR FORMAT "x(40)" NO-UNDO.
DEF VAR LC_Line        AS CHAR FORMAT "x(255)" NO-UNDO.
DEF VAR LC_Token       AS CHAR FORMAT "x(255)" NO-UNDO.
DEF VAR LI_FileNo      AS INT  NO-UNDO.
DEF VAR LI_Pointer     AS INT  NO-UNDO.
DEF VAR CRLF           AS CHAR NO-UNDO.

DEF TEMP-TABLE PAGE-PTR NO-UNDO LIKE REPOINTR.

ASSIGN CRLF = chr(13) + chr(10)
       LC_RepName = ""
       LC_Files = "".

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-PRINT-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-1 Btn_First Btn_Prev Btn_Next Btn_Last ~
Bn-Save Bn-Print Bn-Help Btn_Done Rep-List LI_Page Print-Editor 
&Scoped-Define DISPLAYED-OBJECTS Rep-List Results LI_Page Nbr-Pages ~
Print-Editor 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR Print-Win AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-Print-Editor 
       MENU-ITEM m_First_Page   LABEL "&First Page"   
       MENU-ITEM m_Previous_Page LABEL "&Previous Page"
       MENU-ITEM m_Next_Page    LABEL "&Next Page"    
       MENU-ITEM m_Last_Page    LABEL "&Last Page"    
       MENU-ITEM m_Go_to_Page   LABEL "&Go to Page..."
       RULE
       MENU-ITEM m_FindString   LABEL "&Find String..."
       MENU-ITEM m_Find_Next    LABEL "Find &Next"    
       RULE
       MENU-ITEM m_Save_to_File LABEL "&Save to File..."
       MENU-ITEM m_Print_File   LABEL "&Print File"   
       RULE
       MENU-ITEM m_Exit         LABEL "&Exit"         .


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn-Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U NO-FOCUS
     LABEL "Help":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Help"
     BGCOLOR 8 .

DEFINE BUTTON Bn-Print 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U NO-FOCUS
     LABEL "Print":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Print Report..."
     BGCOLOR 8 .

DEFINE BUTTON Bn-Save 
     IMAGE-UP FILE "icons/save_u":U
     IMAGE-DOWN FILE "icons/save_d":U
     IMAGE-INSENSITIVE FILE "icons/save_h":U NO-FOCUS
     LABEL "Save":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Save As..."
     BGCOLOR 8 .

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U NO-FOCUS
     LABEL "&Done":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Exit"
     BGCOLOR 8 .

DEFINE BUTTON Btn_First 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U NO-FOCUS
     LABEL "&First":L 
     SIZE 5.6 BY 1.38 TOOLTIP "First Page"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Last 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U NO-FOCUS
     LABEL "&Last":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Last Page"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Next 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U NO-FOCUS
     LABEL "&Next":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Next Page"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Prev 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U NO-FOCUS
     LABEL "&Prev":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Previous Page"
     BGCOLOR 8 .

DEFINE VARIABLE Rep-List AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 3
     LIST-ITEMS "","" 
     SIZE 64.2 BY 1.05 TOOLTIP "Select Report"
     FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE Print-Editor AS CHARACTER 
     VIEW-AS EDITOR NO-WORD-WRAP SCROLLBAR-HORIZONTAL SCROLLBAR-VERTICAL
     SIZE 150 BY 21.62
     BGCOLOR 15 FGCOLOR 1 FONT 3 NO-UNDO.

DEFINE VARIABLE LI_Page AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 9.6 BY 1.05 TOOLTIP "Displayed Page no"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Nbr-Pages AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 9.6 BY 1.05 TOOLTIP "Total #Pages"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE Results AS INTEGER FORMAT ">>,>>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 11.4 BY 1.05 TOOLTIP "#Records"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 23 BY 1.86
     BGCOLOR 8 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 127.6 BY 1.86
     BGCOLOR 8 .

DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel":L 
     SIZE 14 BY 1
     BGCOLOR 8 .

DEFINE BUTTON Btn_Find AUTO-GO DEFAULT 
     LABEL "Find":L 
     SIZE 14 BY 1
     BGCOLOR 8 .

DEFINE VARIABLE LC_String AS CHARACTER FORMAT "X(40)":U 
     LABEL "String" 
     VIEW-AS FILL-IN 
     SIZE 37.2 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LL_CaseSensitive AS LOGICAL INITIAL no 
     LABEL "Case Sensitive":L 
     VIEW-AS TOGGLE-BOX
     SIZE 18.4 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME SEARCH-FRAME
     LC_String AT ROW 1.57 COL 10 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Btn_Find AT ROW 1.57 COL 52.6
     LL_CaseSensitive AT ROW 2.71 COL 12
     Btn_Cancel AT ROW 2.86 COL 52.6
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 41.2 ROW 6.81
         SIZE 70.2 BY 5.36
         FONT 8
         TITLE "Search For...":L
         DEFAULT-BUTTON Btn_Find.

DEFINE FRAME MAIN-PRINT-FRAME
     Btn_First AT ROW 1.81 COL 2.4 HELP
          "Display First Page"
     Btn_Prev AT ROW 1.81 COL 7.8 HELP
          "Display Previous Page"
     Btn_Next AT ROW 1.81 COL 12.8 HELP
          "Display Next Page"
     Btn_Last AT ROW 1.81 COL 18 HELP
          "Display Last Page"
     Bn-Save AT ROW 1.81 COL 25 HELP
          "Save Report as Text file"
     Bn-Print AT ROW 1.81 COL 30.6 HELP
          "Produce a Printout of the Report"
     Bn-Help AT ROW 1.86 COL 139.8 HELP
          "Get Help on Viewing/Printing a Report"
     Btn_Done AT ROW 1.86 COL 145.2 HELP
          "Quit Viewing Report"
     Rep-List AT ROW 1.95 COL 34.2 COLON-ALIGNED HELP
          "Select Report to View / Print" NO-LABEL
     Results AT ROW 2 COL 101 COLON-ALIGNED NO-LABEL
     LI_Page AT ROW 2 COL 114.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     Nbr-Pages AT ROW 2 COL 126.6 COLON-ALIGNED NO-LABEL
     Print-Editor AT ROW 3.62 COL 2.2 HELP
          "Viewing Report data" NO-LABEL
     " Scroll" VIEW-AS TEXT
          SIZE 7.8 BY .71 AT ROW 1.14 COL 2.4
          FGCOLOR 1 FONT 4
     " Reports" VIEW-AS TEXT
          SIZE 10.6 BY .71 AT ROW 1.14 COL 36.2
          FGCOLOR 1 FONT 4
     " #Rec" VIEW-AS TEXT
          SIZE 6.8 BY .76 AT ROW 1.14 COL 103
          FGCOLOR 1 FONT 4
     " #Pages" VIEW-AS TEXT
          SIZE 9.6 BY .76 AT ROW 1.14 COL 128.6
          FGCOLOR 1 FONT 4
     " Page of" VIEW-AS TEXT
          SIZE 9.8 BY .71 AT ROW 1.19 COL 116.4
          FGCOLOR 1 FONT 4
     RECT-1 AT ROW 1.57 COL 1.2
     RECT-2 AT ROW 1.57 COL 24.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 152 BY 24.66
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
  CREATE WINDOW Print-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "Printing Window"
         COLUMN             = 4.8
         ROW                = 1.14
         HEIGHT             = 24.67
         WIDTH              = 152
         MAX-HEIGHT         = 24.67
         MAX-WIDTH          = 152
         VIRTUAL-HEIGHT     = 24.67
         VIRTUAL-WIDTH      = 152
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
/* SETTINGS FOR WINDOW Print-Win
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-PRINT-FRAME
                                                                        */
ASSIGN 
       Bn-Help:PRIVATE-DATA IN FRAME MAIN-PRINT-FRAME     = 
                "DQR-PREVIEW".

/* SETTINGS FOR FILL-IN Nbr-Pages IN FRAME MAIN-PRINT-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Print-Editor:POPUP-MENU IN FRAME MAIN-PRINT-FRAME       = MENU POPUP-MENU-Print-Editor:HANDLE
       Print-Editor:READ-ONLY IN FRAME MAIN-PRINT-FRAME        = TRUE.

/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-PRINT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Results IN FRAME MAIN-PRINT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME SEARCH-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME SEARCH-FRAME:HIDDEN           = TRUE
       FRAME SEARCH-FRAME:SENSITIVE        = FALSE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(Print-Win)
THEN Print-Win:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME SEARCH-FRAME
/* Query rebuild information for FRAME SEARCH-FRAME
     _Options          = "NO-LOCK"
     _Query            is NOT OPENED
*/  /* FRAME SEARCH-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-PRINT-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-PRINT-FRAME Print-Win
ON HELP OF FRAME MAIN-PRINT-FRAME
DO:
   APPLY "CHOOSE" TO Bn-Help.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEARCH-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEARCH-FRAME Print-Win
ON END-ERROR OF FRAME SEARCH-FRAME /* Search For... */
DO:
   APPLY "CHOOSE" TO Btn_Cancel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn-Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn-Help Print-Win
ON CHOOSE OF Bn-Help IN FRAME MAIN-PRINT-FRAME /* Help */
DO:
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn-Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn-Print Print-Win
ON CHOOSE OF Bn-Print IN FRAME MAIN-PRINT-FRAME /* Print */
DO:
   /*
   RUN util\_osprint.p ( INPUT  p_Window,
                         INPUT  p_PrintFile,
                         INPUT  p_FontNumber,
                         INPUT  p_UseDialog,
                         INPUT  p_PageSize,
                         INPUT  p_PageCount,
                         OUTPUT p_Printed ).
   */
DEF VAR LL_Orientation AS LOG NO-UNDO.

   LL_Orientation = (LC_Orientation = "P").
   RUN util\isprint.p ( LC_Files[LI_FileNo],
                        LC_RepName[LI_FileNo],
                        LC_Printer,
                        LI_Font,
                        LL_Orientation,
                        False).

    ASSIGN PR_Printed = (RETURN-VALUE = "").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn-Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn-Save Print-Win
ON CHOOSE OF Bn-Save IN FRAME MAIN-PRINT-FRAME /* Save */
DO:
   RUN Save_As. 
   IF RETURN-VALUE <> "ERROR" THEN  Assign PR_Saved = True.   
   APPLY "ENTRY" TO Print-Editor. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME SEARCH-FRAME
&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Print-Win
ON CHOOSE OF Btn_Cancel IN FRAME SEARCH-FRAME /* Cancel */
DO:
   APPLY "GO" TO FRAME SEARCH-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-PRINT-FRAME
&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done Print-Win
ON CHOOSE OF Btn_Done IN FRAME MAIN-PRINT-FRAME /* Done */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME SEARCH-FRAME
&Scoped-define SELF-NAME Btn_Find
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Find Print-Win
ON CHOOSE OF Btn_Find IN FRAME SEARCH-FRAME /* Find */
DO:
   DEF VAR LI_Flag AS INT NO-UNDO.
   ASSIGN LC_String
          LL_CaseSensitive.
   IF LL_CaseSensitive 
      THEN LI_Flag = 37.
      ELSE LI_Flag = 33.
   HIDE FRAME SEARCH-FRAME.
   ASSIGN FRAME MAIN-PRINT-FRAME:SENSITIVE = True.
   DO WITH FRAME MAIN-PRINT-FRAME:
      IF NOT PRINT-EDITOR:SEARCH(LC_STRING,LI_Flag) THEN DO: /* Find Next */
         LI_Flag = LI_Flag + 1.
         IF NOT PRINT-EDITOR:SEARCH(LC_STRING,LI_Flag) THEN  /* Find Previous */
            MESSAGE "String: [" + LC_String + "] Not Found!"
               VIEW-AS ALERT-BOX INFORMATION.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-PRINT-FRAME
&Scoped-define SELF-NAME Btn_First
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_First Print-Win
ON CHOOSE OF Btn_First IN FRAME MAIN-PRINT-FRAME /* First */
DO:
   ASSIGN LI_PAGE = 1.
   Run Seek_Page. 
   APPLY "ENTRY" TO Print-Editor.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Last
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Last Print-Win
ON CHOOSE OF Btn_Last IN FRAME MAIN-PRINT-FRAME /* Last */
DO:
   ASSIGN LI_PAGE = Nbr-Pages.
   Run Seek_Page. 
   APPLY "ENTRY" TO Print-Editor.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Next
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Next Print-Win
ON CHOOSE OF Btn_Next IN FRAME MAIN-PRINT-FRAME /* Next */
DO:
   IF LI_PAGE < Nbr-Pages THEN DO:
      ASSIGN LI_PAGE = LI_PAGE + 1.
      Run Seek_Page. 
   END.
   APPLY "ENTRY" TO Print-Editor.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Prev
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Prev Print-Win
ON CHOOSE OF Btn_Prev IN FRAME MAIN-PRINT-FRAME /* Prev */
DO:
   IF LI_PAGE > 1 THEN DO:
      ASSIGN LI_PAGE = LI_PAGE - 1.
      Run Seek_Page. 
   END.
   APPLY "ENTRY" TO Print-Editor.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Page
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Page Print-Win
ON LEAVE OF LI_Page IN FRAME MAIN-PRINT-FRAME
DO:
   ASSIGN i = INTEGER({&SELF-NAME}:SCREEN-VALUE).
   IF i < 1 OR i > Nbr-Pages THEN DO:
      MESSAGE "Invalid Page No"
         VIEW-AS ALERT-BOX ERROR.
      DISPLAY LI_Page
         WITH FRAME MAIN-PRINT-FRAME.
   END.
   ELSE DO:
      ASSIGN LI_Page.
   Run Seek_Page. 
   END.
   APPLY "ENTRY" TO Print-Editor.      
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Page Print-Win
ON RETURN OF LI_Page IN FRAME MAIN-PRINT-FRAME
DO:
   APPLY "LEAVE" TO {&SELF-NAME}.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Exit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Exit Print-Win
ON CHOOSE OF MENU-ITEM m_Exit /* Exit */
DO:
   APPLY "CHOOSE" TO Btn_Done IN FRAME MAIN-PRINT-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_FindString
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_FindString Print-Win
ON CHOOSE OF MENU-ITEM m_FindString /* Find String... */
DO:
   IF PRINT-EDITOR:TEXT-SELECTED IN FRAME MAIN-PRINT-FRAME THEN DO:
      ASSIGN LC_String = TRIM(SUBSTR(PRINT-EDITOR:SELECTION-TEXT,1,40))
             LL_CaseSensitive = False.
   END.
   UPDATE LC_String 
          LL_CaseSensitive
          Btn_Find 
          Btn_Cancel 
     WITH FRAME SEARCH-FRAME VIEW-AS DIALOG-BOX.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Find_Next
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Find_Next Print-Win
ON CHOOSE OF MENU-ITEM m_Find_Next /* Find Next */
DO:
   APPLY "CTRL-F" TO PRINT-EDITOR IN FRAME MAIN-PRINT-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_First_Page
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_First_Page Print-Win
ON CHOOSE OF MENU-ITEM m_First_Page /* First Page */
DO:
   IF Btn_First:SENSITIVE IN FRAME MAIN-PRINT-FRAME
      THEN APPLY "CHOOSE" TO Btn_First IN FRAME MAIN-PRINT-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Go_to_Page
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Go_to_Page Print-Win
ON CHOOSE OF MENU-ITEM m_Go_to_Page /* Go to Page... */
DO:
   IF LI_PAGE:SENSITIVE IN FRAME MAIN-PRINT-FRAME
      THEN APPLY "ENTRY" TO LI_PAGE IN FRAME MAIN-PRINT-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Last_Page
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Last_Page Print-Win
ON CHOOSE OF MENU-ITEM m_Last_Page /* Last Page */
DO:
   IF Btn_Last:SENSITIVE IN FRAME MAIN-PRINT-FRAME
      THEN APPLY "CHOOSE" TO Btn_Last IN FRAME MAIN-PRINT-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Next_Page
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Next_Page Print-Win
ON CHOOSE OF MENU-ITEM m_Next_Page /* Next Page */
DO:
   IF Btn_Next:SENSITIVE IN FRAME MAIN-PRINT-FRAME
      THEN APPLY "CHOOSE" TO Btn_Next IN FRAME MAIN-PRINT-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Previous_Page
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Previous_Page Print-Win
ON CHOOSE OF MENU-ITEM m_Previous_Page /* Previous Page */
DO:
   IF Btn_Prev:SENSITIVE IN FRAME MAIN-PRINT-FRAME
      THEN APPLY "CHOOSE" TO Btn_Prev IN FRAME MAIN-PRINT-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Print_File
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Print_File Print-Win
ON CHOOSE OF MENU-ITEM m_Print_File /* Print File */
DO:
   APPLY "CHOOSE" TO Bn-Print IN FRAME MAIN-PRINT-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Save_to_File
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Save_to_File Print-Win
ON CHOOSE OF MENU-ITEM m_Save_to_File /* Save to File... */
DO:
   IF Bn-Save:SENSITIVE IN FRAME MAIN-PRINT-FRAME
      THEN APPLY "CHOOSE" TO Bn-Save IN FRAME MAIN-PRINT-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Print-Editor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Print-Editor Print-Win
ON CTRL-F OF Print-Editor IN FRAME MAIN-PRINT-FRAME
DO:
   DEF VAR LI_FLAG AS INT NO-UNDO.
   IF PRINT-EDITOR:TEXT-SELECTED THEN DO:
      ASSIGN LC_String = TRIM(SUBSTR(PRINT-EDITOR:SELECTION-TEXT,1,40))
             LL_CaseSensitive = False.
   END.
   IF LC_String = "" THEN DO:
      UPDATE LC_String 
             LL_CaseSensitive
             Btn_Find 
             Btn_Cancel 
        WITH FRAME SEARCH-FRAME VIEW-AS DIALOG-BOX.
   END. 
   ELSE DO WITH FRAME MAIN-PRINT-FRAME:
      IF LL_CaseSensitive 
         THEN LI_Flag = 37.
         ELSE LI_Flag = 33.
      IF NOT PRINT-EDITOR:SEARCH(LC_STRING,LI_Flag) THEN DO: /* Find Next */
         LI_Flag = LI_Flag + 1.
         IF NOT PRINT-EDITOR:SEARCH(LC_STRING,LI_Flag) THEN  /* Find Previous */
            MESSAGE "String: [" + LC_String + "] Not Found!"
               VIEW-AS ALERT-BOX INFORMATION.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Print-Editor Print-Win
ON HELP OF Print-Editor IN FRAME MAIN-PRINT-FRAME
DO:
   APPLY "CHOOSE" TO Bn-Help.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Rep-List
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Rep-List Print-Win
ON VALUE-CHANGED OF Rep-List IN FRAME MAIN-PRINT-FRAME
DO:
   ASSIGN {&SELF-NAME}
          i = LOOKUP({&SELF-NAME}, REP-LIST:LIST-ITEMS).
   IF i = LI_FileNo THEN DO:
      APPLY "ENTRY" TO Print-Editor.
      RETURN NO-APPLY.
   END.
   ASSIGN Print-Editor = ""
          PRINT-Editor:SCREEN-VALUE = ""
          LI_FileNo = i
          LC_RepFile = LC_Files[i]
          LI_PAGE = 1.
   FIND PAGE-PTR WHERE PAGE-PTR.Rep_File = LI_FileNo
                   AND PAGE-PTR.Rep_Page = 0 NO-LOCK NO-ERROR.
   IF AVAILABLE PAGE-PTR 
      THEN ASSIGN Results = PAGE-PTR.Rep_Pointer.
      ELSE ASSIGN Results = 0.
   FIND LAST PAGE-PTR WHERE PAGE-PTR.Rep_File = LI_FileNo NO-LOCK NO-ERROR.
   IF AVAILABLE PAGE-PTR 
      THEN ASSIGN Nbr-Pages = PAGE-PTR.Rep_Page.
      ELSE ASSIGN Nbr-Pages = 0.
   DISPLAY Results
           Nbr-Pages
      WITH FRAME MAIN-PRINT-FRAME.          
   ASSIGN Btn_First:SENSITIVE = (Nbr-Pages > 1)
          Btn_Last:SENSITIVE  = Btn_First:SENSITIVE
          Btn_Next:SENSITIVE  = Btn_First:SENSITIVE
          Btn_Prev:SENSITIVE  = Btn_First:SENSITIVE
          LI_Page:SENSITIVE   = (Nbr-Pages > 1).
   Run Seek_Page. 
   APPLY "ENTRY" TO Print-Editor.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Print-Win 


/* ***************************  Main Block  *************************** */


/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN Print-Win:STATUS-AREA-FONT = 4
       CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI.

/* These events will close the window and terminate the procedure.      */
/* (NOTE: this will override any user-defined triggers previously       */
/*  defined on the window.)                                             */
ON WINDOW-CLOSE OF {&WINDOW-NAME} DO:
  IF FRAME MAIN-PRINT-FRAME:SENSITIVE THEN DO:
     APPLY "CLOSE":U TO THIS-PROCEDURE.
  END.
  RETURN NO-APPLY.
END.
ON ENDKEY, END-ERROR OF {&WINDOW-NAME} ANYWHERE DO:
  IF FRAME MAIN-PRINT-FRAME:SENSITIVE THEN DO:
     APPLY "CLOSE":U TO THIS-PROCEDURE.
  END.
  RETURN NO-APPLY.
END.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN LC_File = GC_Dir + PR_FileName
          LC_PTR  = LC_File + "1.PTR".
   
   INPUT FROM VALUE(LC_PTR) NO-ECHO.
   
   PROMPT-FOR LC_REPORT LI_NFiles LL_FPage LC_User LD_Date LC_Time.
   
   PROMPT-FOR LC_Printer LC_Paper LC_Orientation LI_Font LI_Lines. 
   ASSIGN LC_REPORT LI_NFiles LL_FPage LC_User LD_Date LC_Time
          LC_Printer LC_Paper LC_Orientation LI_Font LI_Lines.
   DO i = 1 TO LI_NFiles:
      PROMPT-FOR LC_RepDesc.
      ASSIGN LC_RepName[i] = INPUT LC_RepDesc
             LC_Files[i]   = LC_File + String(i,"9") + ".DQR".
   END.
   REPEAT:
      PROMPT-FOR PAGE-PTR.Rep_File PAGE-PTR.Rep_Page PAGE-PTR.Rep_Pointer.
      CREATE PAGE-PTR.
      ASSIGN PAGE-PTR.Rep_File PAGE-PTR.Rep_Page PAGE-PTR.Rep_Pointer.
   END. 
   INPUT CLOSE.
   IF NOT PR_Direct THEN
      Print-Editor = LC_Report + CRLF +
                  STRING(LI_NFiles, "9") + " Reports" + CRLF +
                  "Front Page: " + STRING(LL_FPage, "yes/no") + CRLF +
                  "User: " + LC_User + CRLF +
                  "Date: " + STRING(LD_Date, "99/99/9999") + " " + LC_Time + CRLF +
                  "Printer: " + LC_Printer + CRLF +
                  "  Paper: " + LC_Paper + CRLF +
                  "Orient.: " + LC_Orientation + CRLF +
                  "   Font: " + STRING(LI_Font, "999") + CRLF +
                  " #Lines: " + STRING(LI_Lines, "999") + CRLF +
                  "RepName: " + LC_RepName[1] + CRLF + 
                                LC_RepName[2] + CRLF + 
                                LC_RepName[3].
   RUN enable_UI.
   HIDE FRAME SEARCH-FRAME.
   ASSIGN  Rep-List:LIST-ITEMS = " ".
   DO i = 1 to LI_NFiles:
      ASSIGN Rep-List:LIST-ITEMS = Rep-List:LIST-ITEMS + "," +
                                   LC_RepName[i].
   END. 
   ASSIGN Rep-List:LIST-ITEMS = SUBSTR(Rep-List:LIST-ITEMS,2)
          LC_String = "".
   IF PR_Direct THEN DO:
      ASSIGN Print-Editor = ""
             Rep-List:SCREEN-VALUE = LC_RepName[1]
             Bn-Save:SENSITIVE = True.
      APPLY "VALUE-CHANGED" TO REP-LIST.
   END. 
   ELSE
      ASSIGN Bn-Save:SENSITIVE = False. 

   IF NOT THIS-PROCEDURE:PERSISTENT THEN
      WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Print-Win _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(Print-Win)
  THEN DELETE WIDGET Print-Win.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Print-Win _DEFAULT-ENABLE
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
  DISPLAY Rep-List Results LI_Page Nbr-Pages Print-Editor 
      WITH FRAME MAIN-PRINT-FRAME IN WINDOW Print-Win.
  ENABLE RECT-1 Btn_First Btn_Prev Btn_Next Btn_Last Bn-Save Bn-Print Bn-Help 
         Btn_Done Rep-List LI_Page Print-Editor 
      WITH FRAME MAIN-PRINT-FRAME IN WINDOW Print-Win.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-PRINT-FRAME}
  DISPLAY LC_String LL_CaseSensitive 
      WITH FRAME SEARCH-FRAME IN WINDOW Print-Win.
  ENABLE LC_String Btn_Find LL_CaseSensitive Btn_Cancel 
      WITH FRAME SEARCH-FRAME IN WINDOW Print-Win.
  {&OPEN-BROWSERS-IN-QUERY-SEARCH-FRAME}
  FRAME SEARCH-FRAME:SENSITIVE = NO.
  VIEW Print-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Read_Page Print-Win 
PROCEDURE Read_Page :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
 DEF VAR LL_OneLine AS LOG NO-UNDO.
 ASSIGN Print-Editor = "".
 DO WITH FRAME MAIN-PRINT-FRAME:
   INPUT FROM VALUE(LC_RepFile) BINARY NO-ECHO NO-CONVERT.
   SEEK INPUT TO LI_Pointer.
   DO i = 1 TO LI_Lines:
      IMPORT UNFORMATTED LC_LINE.
      Print-Editor = Print-Editor + CRLF + LC_Line.
   END.
   INPUT CLOSE.  
   ASSIGN Print-Editor = SUBSTR(Print-Editor,3).
 END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Save_As Print-Win 
PROCEDURE Save_As :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
   DEF VAR FileName   AS CHAR       NO-UNDO.
   DEF VAR FileOnly   AS CHAR       NO-UNDO.
   DEF VAR DirName    AS CHAR       NO-UNDO.
   DEF VAR LC_Dest    AS CHAR       NO-UNDO.
   DEF VAR OK_Pressed AS LOG        NO-UNDO.
   DEF VAR i          AS INT        NO-UNDO.
   DEF VAR LI_Error   AS INT        NO-UNDO.
   DEF VAR LC_Error   AS CHAR       NO-UNDO.
   DEF VAR LC_WORK    AS CHAR       NO-UNDO.
   
   ASSIGN DirName  = GC_Dir
          FileName = "".
   
   DO WHILE True:
      SYSTEM-DIALOG GET-FILE FileName
                    TITLE "Save Report(s) as..."
                    FILTERS "Saved Reports"  "*.dqr"
                    INITIAL-DIR DirName
                    DEFAULT-EXTENSION "dqr"
                    RETURN-TO-START-DIR
                    ASK-OVERWRITE
                    SAVE-AS
                    UPDATE OK_Pressed
                 IN WINDOW ACTIVE-WINDOW.
      IF OK_Pressed THEN DO:
         ASSIGN i = NUM-ENTRIES(FileName, "\").
         IF i > 0
            THEN ASSIGN FileOnly = ENTRY(i, FileName, "\")
                        DirName  = REPLACE(FileName,FileOnly, "").
            ELSE ASSIGN FileOnly = FileName
                        DirName  = "".
         ASSIGN FileOnly = ENTRY(1,FileOnly,".").
         IF LENGTH(FileOnly) > 7 THEN DO:
            MESSAGE "File Name cannot exceed 7 Characters!"
               VIEW-AS ALERT-BOX ERROR.
         END.
         ELSE LEAVE.
      END.
      ELSE RETURN "ERROR".
   END.
   /* Copy Pointer File */
   LC_Dest = DirName + FileOnly + "1.PTR".
   OS-COPY VALUE(LC_PTR) Value(LC_Dest).
   LI_Error = OS-ERROR.
   IF LI_Error > 0 THEN DO:
      LC_Error = "OS" + String(LI_Error,"9999").
      {incl\MsgErr.i LC_ERROR} 
   END.
   DO i = 1 TO LI_NFiles:
      LC_Dest = DirName + FileOnly + STRING(i,"9") + ".DQR".
      OS-COPY VALUE(LC_FILES[i]) Value(LC_Dest).
      LI_Error = OS-ERROR.
      IF LI_Error > 0 THEN DO:
         LC_Error = "OS" + String(LI_Error,"9999").
         {incl\MsgErr.i LC_ERROR} 
      END.
   END.
   RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Seek_Page Print-Win 
PROCEDURE Seek_Page :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
   FIND PAGE-PTR WHERE PAGE-PTR.Rep_File = LI_FileNo
                   AND PAGE-PTR.Rep_Page = LI_Page NO-LOCK NO-ERROR.
   IF AVAILABLE PAGE-PTR THEN DO:
      ASSIGN LI_Pointer = PAGE-PTR.Rep_Pointer.
      RUN Read_Page.
   END.
   ELSE
      ASSIGN Print-Editor = "ERROR".
      
   IF Nbr-Pages > 1 THEN DO WITH FRAME MAIN-PRINT-FRAME:
      ASSIGN Btn_First:SENSITIVE = (LI_Page > 1)
             Btn_Prev:SENSITIVE  = (LI_Page > 1)
             Btn_Next:SENSITIVE  = (LI_Page < Nbr-Pages)
             Btn_Last:SENSITIVE  = (LI_Page < Nbr-Pages).
   END.
   DISPLAY LI_Page
           Print-Editor
      WITH FRAME MAIN-PRINT-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


