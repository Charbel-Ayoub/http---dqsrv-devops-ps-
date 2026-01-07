&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME Print-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Print-Win 
/*------------------------------------------------------------------------
               File: util\ViewFile.w SAME Version of ViewText.w
                     with FileName Passed as INPUT Parameter
        Description: View Text Files
   Input Parameters: PC_FileName
  Output Parameters: <none>
             Author: Nabil J. Salloum
            Created: August 23, 1996
  ------------------------------------------------------------------------*/
CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

{incl\SYSVAR.i}

{incl\Process.i}        /* Variables used to Disbale/Enable Menu Item */

&SCOPED-DEFINE MAX-FILE-SIZE    16000

DEF VAR PR_FileName AS CHAR INIT ""            NO-UNDO.
DEF VAR PR_Direct   AS LOG  INIT false         NO-UNDO.
DEF VAR PR_Printed  AS LOG                     NO-UNDO.
DEF VAR PR_Saved    AS LOG                     NO-UNDO.

/* APPLICATION LOCAL VARIABLES:                     */
def var ans as logical NO-UNDO.
def var x as int NO-UNDO.

DEF VAR LC_File AS CHAR NO-UNDO.
DEF VAR LC_PTR  AS CHAR NO-UNDO.
DEF VAR I       AS INT  NO-UNDO.
DEF VAR LI_WORK AS INT  NO-UNDO.

DEF STREAM PRN-FILE.
DEF STREAM OUT-FILE.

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
DEF VAR LC_Files       AS CHAR FORMAT "x(40)" EXTENT 3 NO-UNDO.
DEF VAR LC_RepFile     AS CHAR FORMAT "x(40)" NO-UNDO.
DEF VAR LC_Line        AS CHAR FORMAT "x(255)" NO-UNDO.
DEF VAR LC_Token       AS CHAR FORMAT "x(255)" NO-UNDO.
DEF VAR LI_FileNo      AS INT  NO-UNDO.
DEF VAR LI_Pointer     AS INT  NO-UNDO.
DEF VAR CRLF           AS CHAR NO-UNDO.
DEF VAR LL_Work        AS LOG  NO-UNDO.
DEF VAR DirName        AS CHAR NO-UNDO.
DEF VAR LC_PageBreak   AS CHAR NO-UNDO.
DEF VAR LL_PagedFile   AS LOG  NO-UNDO.
DEF VAR LL_ArabPrint   AS LOG  NO-UNDO.
DEF STREAM OUT-STREAM.
DEF STREAM IN-STREAM.

DEF TEMP-TABLE PAGE-PTR NO-UNDO LIKE REPOINTR.

ASSIGN CRLF         = chr(13) + chr(10)
       LC_PageBreak = chr(12)       
       LC_Files     = "".

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-PRINT-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LL_LineNbrs B_Top Bn-Save Bn-Files Bn-Help ~
Btn_Done Btn_First Btn_Prev Btn_Next Btn_Last LL_AllPages Bn-PrintArabic ~
Bn-Print LI_Page B_Bottom LL_Portrait Print-Editor 
&Scoped-Define DISPLAYED-OBJECTS LL_LineNbrs LL_AllPages LC_RepName LI_Page ~
Nbr-Pages LL_Portrait Print-Editor 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR Print-Win AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-Print-Editor 
       MENU-ITEM m_FirstPage    LABEL "&First Page"   
       MENU-ITEM m_NextPage     LABEL "&Next Page (Ctrl-PgDn)"
       MENU-ITEM m_PreviousPage LABEL "&Previous Page (Ctrl-PgUp)"
       MENU-ITEM m_LastPage     LABEL "&Last Page"    
       MENU-ITEM m_GotoPage     LABEL "&Go to Page"   
       RULE
       MENU-ITEM m_ToggleLine   LABEL "Toggle L&ine#" 
       RULE
       MENU-ITEM m_TopofPage    LABEL "&Top of Page (Ctrl-Home)"
       MENU-ITEM m_PageBottom   LABEL "Page &Bottom (Ctrl-End)"
       RULE
       MENU-ITEM m_Saveas       LABEL "&Save as..."   
       MENU-ITEM m_View_as_HTML LABEL "View as &HTML..."
       MENU-ITEM m_Printfile    LABEL "&Print file..."
       RULE
       MENU-ITEM m_Openfile     LABEL "&Open file..." 
       MENU-ITEM m_Help         LABEL "&Help"         
       MENU-ITEM m_Exit         LABEL "E&xit"         .


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn-Files 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U NO-FOCUS
     LABEL "Files...":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Open a File to View"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Bn-Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U NO-FOCUS
     LABEL "Help":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Help"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Bn-Print 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U NO-FOCUS
     LABEL "Print":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Produce Hardcopy of Report"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Bn-PrintArabic 
     IMAGE-UP FILE "icons\switch_u":U
     IMAGE-DOWN FILE "icons\switch_d":U
     IMAGE-INSENSITIVE FILE "icons\switch_h":U NO-FOCUS
     LABEL "Print":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Optimize for Arabic printing"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Bn-Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons/save_d":U
     IMAGE-INSENSITIVE FILE "icons/save_h":U NO-FOCUS
     LABEL "Save as...":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Save Report As..."
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U NO-FOCUS
     LABEL "Done":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Exit"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_First 
     IMAGE-UP FILE "gui/pvfirst":U
     IMAGE-DOWN FILE "gui/pvfirstd":U
     IMAGE-INSENSITIVE FILE "gui/pvfirstx":U NO-FOCUS
     LABEL "&First":L 
     SIZE 6.4 BY 1.14 TOOLTIP "First Page"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Last 
     IMAGE-UP FILE "gui/pvlast":U
     IMAGE-DOWN FILE "gui/pvlastd":U
     IMAGE-INSENSITIVE FILE "gui/pvlastx":U NO-FOCUS
     LABEL "&Last":L 
     SIZE 6.4 BY 1.14 TOOLTIP "Last Page"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Next 
     IMAGE-UP FILE "gui/pvforw":U
     IMAGE-DOWN FILE "gui/pvforwd":U
     IMAGE-INSENSITIVE FILE "gui/pvforwx":U NO-FOCUS
     LABEL "&Next":L 
     SIZE 6.4 BY 1.14 TOOLTIP "Next Page"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Prev 
     IMAGE-UP FILE "gui/pvback":U
     IMAGE-DOWN FILE "gui/pvbackd":U
     IMAGE-INSENSITIVE FILE "gui/pvbackx":U NO-FOCUS
     LABEL "&Prev":L 
     SIZE 6.4 BY 1.14 TOOLTIP "Previous Page"
     BGCOLOR 8 .

DEFINE BUTTON B_Bottom 
     IMAGE-UP FILE "icons/nextsmlu":U
     IMAGE-DOWN FILE "icons/nextsmld":U
     IMAGE-INSENSITIVE FILE "icons/nextsmlh":U NO-FOCUS
     LABEL "":L 
     SIZE 4.4 BY .76 TOOLTIP "Page Bottom".

DEFINE BUTTON B_Top 
     IMAGE-UP FILE "icons/prevsmlu":U
     IMAGE-DOWN FILE "icons/prevsmld":U
     IMAGE-INSENSITIVE FILE "icons/prevsmlh":U NO-FOCUS
     LABEL "":L 
     SIZE 4.4 BY .81 TOOLTIP "Top of Page".

DEFINE VARIABLE Print-Editor AS CHARACTER 
     VIEW-AS EDITOR NO-WORD-WRAP SCROLLBAR-HORIZONTAL
     SIZE 147.2 BY 21.71
     BGCOLOR 15 FGCOLOR 1 FONT 3 NO-UNDO.

DEFINE VARIABLE LC_RepName AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN 
     SIZE 48 BY 1.05 TOOLTIP "File Name"
     BGCOLOR 15 FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Page AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.8 BY 1.05 TOOLTIP "Displayed Page#"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Nbr-Pages AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.8 BY 1.05 TOOLTIP "Total #Pages"
     BGCOLOR 4 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 26.6 BY 1.67
     BGCOLOR 8 FGCOLOR 4 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 116 BY 1.67
     BGCOLOR 8 FGCOLOR 1 .

DEFINE VARIABLE LL_AllPages AS LOGICAL INITIAL yes 
     LABEL "All Pages" 
     VIEW-AS TOGGLE-BOX
     SIZE 12.6 BY .62 TOOLTIP "Print All Pages?"
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_LineNbrs AS LOGICAL INITIAL no 
     LABEL "w/&Line#":L 
     VIEW-AS TOGGLE-BOX
     SIZE 12.4 BY .71 TOOLTIP "Show/Hide Line Numbers"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Portrait AS LOGICAL INITIAL yes 
     LABEL "Portrait" 
     VIEW-AS TOGGLE-BOX
     SIZE 11 BY .62 TOOLTIP "Portrait / Landscape"
     FGCOLOR 3 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-PRINT-FRAME
     LL_LineNbrs AT ROW 1.1 COL 57 HELP
          "Show Line Numbers"
     B_Top AT ROW 1.43 COL 28.4 HELP
          "Top of Page"
     Bn-Save AT ROW 1.67 COL 33.8 HELP
          "Save Report under another name"
     Bn-Files AT ROW 1.67 COL 130.8 HELP
          "Select File to View"
     Bn-Help AT ROW 1.67 COL 136.8 HELP
          "Get Help on Viewing/Printing a Report"
     Btn_Done AT ROW 1.67 COL 142.6 HELP
          "Quit Viewing Report"
     Btn_First AT ROW 1.71 COL 2 HELP
          "Display First Page"
     Btn_Prev AT ROW 1.71 COL 8.6 HELP
          "Display Previous Page"
     Btn_Next AT ROW 1.71 COL 15 HELP
          "Display Next Page"
     Btn_Last AT ROW 1.71 COL 21.4 HELP
          "Display Last Page"
     LL_AllPages AT ROW 1.71 COL 89
     Bn-PrintArabic AT ROW 1.71 COL 102 HELP
          "Produce a Printout of the Report"
     Bn-Print AT ROW 1.71 COL 108 HELP
          "Produce a Printout of the Report"
     LC_RepName AT ROW 1.86 COL 38 COLON-ALIGNED NO-LABEL
     LI_Page AT ROW 1.86 COL 112 COLON-ALIGNED HELP
          "Enter Page Nbr. to Display" NO-LABEL DEBLANK  AUTO-RETURN 
     Nbr-Pages AT ROW 1.86 COL 120 COLON-ALIGNED NO-LABEL
     B_Bottom AT ROW 2.24 COL 28.4 HELP
          "Page Bottom"
     LL_Portrait AT ROW 2.38 COL 89
     Print-Editor AT ROW 3.29 COL 1.8 HELP
          "File contents (Press Right-mouse for options)" NO-LABEL
     " Page" VIEW-AS TEXT
          SIZE 6.8 BY .71 AT ROW 1 COL 115
          FGCOLOR 1 FONT 4
     " #Pages" VIEW-AS TEXT
          SIZE 9.6 BY .71 AT ROW 1 COL 122
          FGCOLOR 1 FONT 4
     " Scroll" VIEW-AS TEXT
          SIZE 6.8 BY .71 AT ROW 1.05 COL 2.6
          FGCOLOR 4 FONT 4
     " File" VIEW-AS TEXT
          SIZE 5 BY .71 AT ROW 1.14 COL 40
          FGCOLOR 1 FONT 4
     RECT-1 AT ROW 1.43 COL 1.6
     RECT-2 AT ROW 1.43 COL 33
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 149 BY 24.43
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
         TITLE              = "View Print File Contents"
         COLUMN             = 5.4
         ROW                = 3.71
         HEIGHT             = 24.43
         WIDTH              = 149
         MAX-HEIGHT         = 24.43
         MAX-WIDTH          = 152.4
         VIRTUAL-HEIGHT     = 24.43
         VIRTUAL-WIDTH      = 152.4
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
                "PRN-PREVIEW".

/* SETTINGS FOR FILL-IN LC_RepName IN FRAME MAIN-PRINT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Nbr-Pages IN FRAME MAIN-PRINT-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Print-Editor:POPUP-MENU IN FRAME MAIN-PRINT-FRAME       = MENU POPUP-MENU-Print-Editor:HANDLE
       Print-Editor:READ-ONLY IN FRAME MAIN-PRINT-FRAME        = TRUE.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-PRINT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-PRINT-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(Print-Win)
THEN Print-Win:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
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


&Scoped-define SELF-NAME Bn-Files
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn-Files Print-Win
ON CHOOSE OF Bn-Files IN FRAME MAIN-PRINT-FRAME /* Files... */
DO:
   DEF VAR FileName   AS CHAR       NO-UNDO.
   DEF VAR OK_Pressed AS LOG        NO-UNDO.
   DEF VAR cExtension AS CHAR       NO-UNDO.
   DEF VAR cProgram   AS CHAR       NO-UNDO.
   ASSIGN FileName = LC_File.
   SYSTEM-DIALOG GET-FILE FileName
                 TITLE "Choose Text file to view"
                 FILTERS "Printer files (*.prn)"  "*.prn",
                         "Text files    (*.txt)"  "*.txt",
                         "All files     (*.*)"    "*.*"
                 INITIAL-FILTER 1
                 /* INITIAL-DIR DirName
                    RETURN-TO-START-DIR */
                 DEFAULT-EXTENSION "*.prn"
                 MUST-EXIST
                 UPDATE OK_Pressed
              IN WINDOW ACTIVE-WINDOW.
   IF NOT OK_Pressed THEN RETURN NO-APPLY.
   ASSIGN LC_File = LC(FileName).
   IF LC_File <> "" THEN DO:
      cExtension = ENTRY(2,LC_File,".").
      CASE cExtension:
           WHEN "xls" THEN cProgram = "util\OpnExcel.w".
           WHEN "doc" THEN cProgram = "util\OpnWord.w".
           WHEN "ppt" THEN cProgram = "util\OpnPpt.w".
           OTHERWISE cProgram = "".
      END CASE.
      IF cProgram <> "" THEN DO:
         RUN VALUE(cProgram) (LC_File).
      END.
      ELSE DO:
         RUN InitialiseReport.
         IF RETURN-VALUE = "ERROR" THEN RETURN.
         RUN ShowReport.
      END.
   END.

/*
   DEF VAR FileName   AS CHAR       NO-UNDO.
   DEF VAR OK_Pressed AS LOG        NO-UNDO.

   ASSIGN FileName = LC_File.
   
   SYSTEM-DIALOG GET-FILE FileName
                 TITLE "Choose Text file to view"
                 FILTERS "Printer files (*.prn)"  "*.prn",
                         "Text files    (*.txt)"  "*.txt",
                         "All files     (*.*)"    "*.*"
                 INITIAL-FILTER 1
                 /* INITIAL-DIR DirName
                    RETURN-TO-START-DIR */
                 DEFAULT-EXTENSION "*.prn"
                 MUST-EXIST
                 UPDATE OK_Pressed
              IN WINDOW ACTIVE-WINDOW.
   IF NOT OK_Pressed THEN RETURN NO-APPLY.
   ASSIGN LC_File = LC(FileName).
   IF LC_File <> "" THEN DO:
      RUN InitialiseReport.
      IF RETURN-VALUE = "ERROR" THEN RETURN.
      RUN ShowReport.
   END.
*/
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
   DEF VAR LL_PrintedOK     AS LOG  NO-UNDO.
   DEF VAR LI_ProgressFont  AS INT  NO-UNDO.
   DEF VAR LI_PrintFlags    AS INT  NO-UNDO.
   DEF VAR LI_PageSize      AS INT  NO-UNDO.
   DEF VAR LI_Pages         AS INT  NO-UNDO.
   ASSIGN LI_ProgressFont = 2
          LI_PrintFlags   = (IF LL_Portrait THEN 1 ELSE 3)
          LI_PageSize     = 66
          LI_Pages        = (IF LL_AllPages THEN 0 ELSE Nbr-Pages).
   RUN util\_osprint.p( Print-Win,          /* Window Handle */
                        LC_File,            /* File Name */
                        LI_ProgressFont,    /* Progress Font no. */
                        LI_PrintFlags,      /* Print Flags: 1=Portrait, 3=Landscape */
                        LI_PageSize,        /* Page Size in Lines */
                        LI_Pages,           /* Allways 0 to Print the whole File */
                        OUTPUT LL_PrintedOK).
   /*
   RUN WinAPI\PrnFile.p (LC_File,           /* File name */
                         1.0,               /* Left Margin in inches */
                         8,                 /* pointsize for bodyfont */
                         no).               /* Silent? */
   */
   ASSIGN PR_Printed = LL_PrintedOK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn-PrintArabic
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn-PrintArabic Print-Win
ON CHOOSE OF Bn-PrintArabic IN FRAME MAIN-PRINT-FRAME /* Print */
DO:
    Do with frame main-print-frame:
        def var LC_Char as char no-undo.
        def var lc_line     as char no-undo.
        def var lc_prev     as char no-undo.
        def var i           as int no-undo.
        def var li_Pos      as int no-undo.
        def var lc_spc      as char no-undo.
        def var lc_ArRepName as char no-undo.
        def var li_line     as int no-undo.
        DEF VAR WH_WORK AS WIDGET-HANDLE.
        lc_ArRepName = LC_RepName + ".arb".
        input stream in-stream from value(LC_RepName).
        output stream out-stream to Value(LC_ArRepName) .
        Repeat:
            import stream in-stream unformatted lc_line.
            li_line = li_line + 1.
            RUN lib\Message.p (PRINT-WIN, "Converting line " + STRING(li_line) , 51, 14, yes, yes, INPUT-OUTPUT WH_WORK).

              assign Li_pos = 0
                   lc_char = ""
                   lc_spc = "".
            do i = 1 to length(lc_line):
                lc_prev = lc_char.
                lc_char = SUBSTRING(lc_line, i, 1).
                if asc(lc_char) > 193 then do:
                   if lookup(lc_prev + lc_char, "áÇ,áÃ,Ä,Ã,Â") > 0 then assign lc_spc = lc_spc + " ".
                   li_pos = i.
                end.   
                else if index(" .-,;-.,¿_//|&^*\%+-",lc_char) > 0  then.
                else if li_pos > 0 and li_pos < i - 1 then do:
                     Assign lc_line = substring (lc_line, 1, li_pos)
                                    + chr(253) 
                                    + LC_Spc 
                                    + substring(lc_line, li_pos + 1)
                            li_pos  = 0. 
                end.
            end.
            if length(lc_line) = 0 then
                put stream out-stream unformatted " " skip.
            Else  
                put stream out-stream unformatted lc_line skip.
            
        end.
        output stream out-stream close.
        input stream in-stream close.
    END.
    
    ASSIGN LC_File = LC(LC_ArRepName)
          LL_ArabPrint = True.
    IF LC_File <> "" THEN DO:
       PRINT-EDITOR:FONT = 51.
       RUN InitialiseReport.
       IF RETURN-VALUE = "ERROR" THEN RETURN.
       RUN ShowReport.
    END.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn-Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn-Save Print-Win
ON CHOOSE OF Bn-Save IN FRAME MAIN-PRINT-FRAME /* Save as... */
DO:
   RUN Save_As. 
   IF RETURN-VALUE <> "ERROR" THEN  Assign PR_Saved = True.   
   APPLY "ENTRY" TO Print-Editor. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done Print-Win
ON CHOOSE OF Btn_Done IN FRAME MAIN-PRINT-FRAME /* Done */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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


&Scoped-define SELF-NAME B_Bottom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Bottom Print-Win
ON CHOOSE OF B_Bottom IN FRAME MAIN-PRINT-FRAME
DO:
   ASSIGN LL_Work = Print-Editor:MOVE-TO-EOF().
   APPLY "ENTRY"    TO Print-Editor.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Top
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Top Print-Win
ON CHOOSE OF B_Top IN FRAME MAIN-PRINT-FRAME
DO:
   ASSIGN LL_Work = Print-Editor:SET-SELECTION(1,1).
   APPLY "ENTRY"     TO Print-Editor.
   RETURN NO-APPLY.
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


&Scoped-define SELF-NAME LL_AllPages
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AllPages Print-Win
ON VALUE-CHANGED OF LL_AllPages IN FRAME MAIN-PRINT-FRAME /* All Pages */
DO:
   ASSIGN LL_AllPages.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_LineNbrs
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_LineNbrs Print-Win
ON VALUE-CHANGED OF LL_LineNbrs IN FRAME MAIN-PRINT-FRAME /* w/Line# */
DO:
   ASSIGN {&SELF-NAME}.
   Run Seek_Page.
   APPLY "ENTRY" TO Print-Editor.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Portrait
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Portrait Print-Win
ON VALUE-CHANGED OF LL_Portrait IN FRAME MAIN-PRINT-FRAME /* Portrait */
DO:
   ASSIGN LL_Portrait.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Exit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Exit Print-Win
ON CHOOSE OF MENU-ITEM m_Exit /* Exit */
DO:
 DO WITH FRAME {&FRAME-NAME}:
   APPLY "CHOOSE" TO Btn_Done.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_FirstPage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_FirstPage Print-Win
ON CHOOSE OF MENU-ITEM m_FirstPage /* First Page */
DO:
 DO WITH FRAME {&FRAME-NAME}:
   IF Btn_First:SENSITIVE THEN 
      APPLY "CHOOSE" TO Btn_First.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_GotoPage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_GotoPage Print-Win
ON CHOOSE OF MENU-ITEM m_GotoPage /* Go to Page */
DO:
 DO WITH FRAME {&FRAME-NAME}:
   IF LI_Page:SENSITIVE THEN APPLY "ENTRY" TO LI_Page.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Help Print-Win
ON CHOOSE OF MENU-ITEM m_Help /* Help */
DO:
 DO WITH FRAME {&FRAME-NAME}:
   APPLY "CHOOSE" TO Bn-Help.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_LastPage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_LastPage Print-Win
ON CHOOSE OF MENU-ITEM m_LastPage /* Last Page */
DO:
 DO WITH FRAME {&FRAME-NAME}:
   IF Btn_Last:SENSITIVE THEN APPLY "CHOOSE" TO Btn_Last.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_NextPage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_NextPage Print-Win
ON CHOOSE OF MENU-ITEM m_NextPage /* Next Page (Ctrl-PgDn) */
DO:
 DO WITH FRAME {&FRAME-NAME}:
   IF Btn_Next:SENSITIVE THEN APPLY "CHOOSE" TO Btn_Next.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Openfile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Openfile Print-Win
ON CHOOSE OF MENU-ITEM m_Openfile /* Open file... */
DO:
 DO WITH FRAME {&FRAME-NAME}:
   APPLY "CHOOSE" TO Bn-Files.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_PageBottom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_PageBottom Print-Win
ON CHOOSE OF MENU-ITEM m_PageBottom /* Page Bottom (Ctrl-End) */
DO:
 DO WITH FRAME {&FRAME-NAME}:
   APPLY "CHOOSE" TO B_Bottom.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_PreviousPage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_PreviousPage Print-Win
ON CHOOSE OF MENU-ITEM m_PreviousPage /* Previous Page (Ctrl-PgUp) */
DO:
 DO WITH FRAME {&FRAME-NAME}:
   IF Btn_Prev:SENSITIVE THEN APPLY "CHOOSE" TO Btn_Prev.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Printfile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Printfile Print-Win
ON CHOOSE OF MENU-ITEM m_Printfile /* Print file... */
DO:
 DO WITH FRAME {&FRAME-NAME}:
   APPLY "CHOOSE" TO Bn-Print.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Saveas
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Saveas Print-Win
ON CHOOSE OF MENU-ITEM m_Saveas /* Save as... */
DO:
 DO WITH FRAME {&FRAME-NAME}:
   APPLY "CHOOSE" TO Bn-Save.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ToggleLine
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ToggleLine Print-Win
ON CHOOSE OF MENU-ITEM m_ToggleLine /* Toggle Line# */
DO:
   ASSIGN LL_LineNbrs = NOT LL_LineNbrs.
   DISPLAY LL_LineNbrs
      WITH FRAME {&FRAME-NAME}.
   Run Seek_Page.
   APPLY "ENTRY" TO Print-Editor.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_TopofPage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_TopofPage Print-Win
ON CHOOSE OF MENU-ITEM m_TopofPage /* Top of Page (Ctrl-Home) */
DO:
 DO WITH FRAME {&FRAME-NAME}:
   APPLY "CHOOSE" TO B_Top.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_View_as_HTML
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_View_as_HTML Print-Win
ON CHOOSE OF MENU-ITEM m_View_as_HTML /* View as HTML... */
DO:
   RUN SaveAsHTML.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Print-Editor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Print-Editor Print-Win
ON CTRL-PAGE-DOWN OF Print-Editor IN FRAME MAIN-PRINT-FRAME
DO:
   IF Btn_Next:SENSITIVE THEN
      APPLY "CHOOSE" TO Btn_Next.
   ELSE
      RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Print-Editor Print-Win
ON CTRL-PAGE-UP OF Print-Editor IN FRAME MAIN-PRINT-FRAME
DO:
   IF Btn_Prev:SENSITIVE THEN
      APPLY "CHOOSE" TO Btn_Prev.
   ELSE
      RETURN NO-APPLY.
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
DO:
  &IF DEFINED(UIB_is_Running) EQ 0 &THEN
   IF VALID-HANDLE(LH_MENU-ITEM) THEN
      RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
   Assign LI_WORK = LOOKUP(THIS-PROCEDURE:PRIVATE-DATA, GC_STACK).
   IF LI_WORK > 0 THEN 
      ASSIGN ENTRY(LI_WORK, GC_STACK) = "*"
             GC_STACK = REPLACE(GC_STACK, ",*,", ",")
             GC_STACK = REPLACE(GC_STACK, ",*", "")
             GC_STACK = REPLACE(GC_STACK, "*,", "")
             GC_STACK = REPLACE(GC_STACK, "*", "").
  &ENDIF
   RUN disable_UI.
END.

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

   ASSIGN LC_File  = LC(PR_FileName)
          GC_STACK = GC_STACK + (IF GC_STACK = "" THEN "" ELSE ",") +
                     THIS-PROCEDURE:PRIVATE-DATA
          DirName  = GC_DIR.
   IF LC_File <> "" THEN DO:
      RUN InitialiseReport.
      IF RETURN-VALUE = "ERROR" THEN RETURN.
   END.
   ASSIGN Print-Editor:SCROLLBAR-VERTICAL = yes.
   RUN enable_UI.

   ASSIGN Print-Editor = ""
          Bn-Files:SENSITIVE = NOT PR_Direct
          Bn-Save:SENSITIVE  = yes.

   IF LC_File <> "" 
      THEN RUN ShowReport.
      ELSE APPLY "CHOOSE" TO Bn-Files.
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
  DISPLAY LL_LineNbrs LL_AllPages LC_RepName LI_Page Nbr-Pages LL_Portrait 
          Print-Editor 
      WITH FRAME MAIN-PRINT-FRAME IN WINDOW Print-Win.
  ENABLE LL_LineNbrs B_Top Bn-Save Bn-Files Bn-Help Btn_Done Btn_First Btn_Prev 
         Btn_Next Btn_Last LL_AllPages Bn-PrintArabic Bn-Print LI_Page B_Bottom 
         LL_Portrait Print-Editor 
      WITH FRAME MAIN-PRINT-FRAME IN WINDOW Print-Win.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-PRINT-FRAME}
  VIEW Print-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitialiseReport Print-Win 
PROCEDURE InitialiseReport :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DEF VAR LI_TotalPages   AS INT NO-UNDO.
DEF VAR LI_FileSize     AS INT NO-UNDO.

   ASSIGN LC_PTR = GC_Dir + 
                   "V" + STRING(GI_UserNo,"999999") + ".PTR"
          LL_PagedFile = yes.
   ASSIGN LL_WORK = SESSION:SET-WAIT-STATE("GENERAL").
   RUN util\MakePtr.p (LC_File, LC_Ptr, 
                               OUTPUT LI_TotalPages, 
                               OUTPUT LI_FileSize).
   ASSIGN LL_WORK = SESSION:SET-WAIT-STATE("").
   IF RETURN-VALUE = "ERROR" THEN DO:
      MESSAGE "File: " + LC_File + " was not Found" SKIP
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.

   IF LI_TotalPages = 1 AND
      LI_FileSize   > {&MAX-FILE-SIZE} THEN DO:
      ASSIGN LL_WORK = SESSION:SET-WAIT-STATE("GENERAL").
      RUN util\MFlatPtr.p (LC_File, LC_Ptr, 
                                  OUTPUT LI_TotalPages, 
                                  OUTPUT LI_FileSize).      
      ASSIGN LL_WORK = SESSION:SET-WAIT-STATE("")
             LL_PagedFile = no.
      MESSAGE "File: [" LC_File "]" SKIP(1)
              "is not Paged, with a size of"  LI_FileSize  "bytes" SKIP
              "that's too large to fit in 1 Page." SKIP(1)
              "It was partitioned to" LI_TotalPages "Pages" SKIP
              "of 60 lines each."
         VIEW-AS ALERT-BOX INFORMATION.
   END.
      
   IF AVAILABLE PAGE-PTR THEN DO:
      FOR EACH PAGE-PTR:
          DELETE PAGE-PTR.
      END.
   END.
   
   INPUT FROM VALUE(LC_PTR) NO-ECHO.
   
   ASSIGN LC_REPORT = LC_File
          LI_NFiles = 1
          LL_FPage  = no
          LC_User   = ""
          LD_Date   = TODAY
          LC_Time   = ""
          LC_Printer = ""
          LC_Paper  = ""
          LC_Orientation =""
          LI_Font   = 4
          LI_Lines  = 66
          LC_RepName = LC(LC_File).
   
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
                  "RepName: " + LC_RepName.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Read_Page Print-Win 
PROCEDURE Read_Page :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LL_EOP         AS LOG         NO-UNDO.
DEF VAR LI_POS         AS INT         NO-UNDO.
DEF VAR LI_LineNbr     AS INT         NO-UNDO.

ASSIGN Print-Editor  = ""
       LL_EOP        = no
       LI_LineNbr    = 0.

DO WITH FRAME MAIN-PRINT-FRAME:
   INPUT FROM VALUE(LC_RepFile) BINARY NO-ECHO NO-CONVERT.
   SEEK INPUT TO LI_Pointer.
   ASSIGN LL_WORK = SESSION:SET-WAIT-STATE("GENERAL").
   READ-LOOP:
   REPEAT:
      ASSIGN LC_Line = ?.
      IMPORT UNFORMATTED LC_LINE NO-ERROR.
      ASSIGN LI_LineNbr = LI_LineNbr + 1.
      IF LL_PagedFile THEN DO:
         IF INDEX(LC_LINE, LC_PageBreak) > 0 THEN DO:
            ASSIGN LL_EOP = yes.
            LEAVE READ-LOOP.
         END.
      END.
      ELSE DO:
         IF LI_LineNbr > 60 THEN DO:
            ASSIGN LL_EOP = yes.
            LEAVE READ-LOOP.
         END.
      END.
      IF LC_Line <> ? THEN 
         ASSIGN Print-Editor = Print-Editor + CRLF + 
                               (IF LL_LineNbrs 
                                   THEN String(LI_LineNbr,">>9") + " "
                                   ELSE "") + LC_Line.
      IF Print-Editor:LENGTH > 16000 THEN DO:
         MESSAGE "File Too Big.".
         LEAVE.
      END.
   END.
   ASSIGN LL_WORK = SESSION:SET-WAIT-STATE("").
   INPUT CLOSE.  
   ASSIGN Print-Editor = SUBSTR(Print-Editor,3).
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveAsHTML Print-Win 
PROCEDURE SaveAsHTML :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cExt        AS CHAR  NO-UNDO.
DEF VAR cHTMFile    AS CHAR  NO-UNDO.
DO WITH FRAME MAIN-PRINT-FRAME:
   ASSIGN cExt = ENTRY(2,LC_File,".").
   IF cExt <> "PRN" THEN DO:
      MESSAGE "Only *.Prn File can be Saved as HTML Document!" SKIP(1) 
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   ASSIGN cHTMFile = ENTRY(1,LC_File,".")
          LI_Work  = NUM-ENTRIES(cHTMFile,"\")
          cHTMFile = ENTRY(LI_Work, cHTMFile,"\")
          cHTMFile = GC_Dir + cHTMFile + ".htm".
   OUTPUT STREAM OUT-FILE TO VALUE(cHTMFile).
   PUT STREAM OUT-FILE UNFORMATTED "<html>" + chr(10).
   PUT STREAM OUT-FILE UNFORMATTED "<head>" + chr(10).
   PUT STREAM OUT-FILE UNFORMATTED "<title>" + "IMS.2 Report" + "</title>" + chr(10).
   PUT STREAM OUT-FILE UNFORMATTED "</head>" + chr(10).
   PUT STREAM OUT-FILE UNFORMATTED "<body>" + chr(10).
   PUT STREAM OUT-FILE UNFORMATTED "<pre>" + chr(10).
   OUTPUT STREAM OUT-FILE CLOSE.
   OS-APPEND VALUE(LC_File) VALUE(cHTMFile).
   OUTPUT STREAM OUT-FILE TO VALUE(cHTMFile) APPEND.
   PUT STREAM OUT-FILE UNFORMATTED "</pre>" + chr(10).
   PUT STREAM OUT-FILE UNFORMATTED "</body>" + chr(10).
   PUT STREAM OUT-FILE UNFORMATTED "</html>" + chr(10).
   OUTPUT STREAM OUT-FILE CLOSE.
   RUN winapi\OpenDocument.p (cHTMFile).
END.
RETURN "".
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
/* DEF VAR DirName    AS CHAR       NO-UNDO. */
DEF VAR OK_Pressed AS LOG        NO-UNDO.
   
   ASSIGN /* DirName  = "USER" + STRING(GI_UserNo,"999") */
          FileName = "".
   
   DO WHILE True:
      SYSTEM-DIALOG GET-FILE FileName
                    TITLE   "Save Report(s) as..."
                    FILTERS "Saved Reports"  "*.prn"
                    DEFAULT-EXTENSION "prn"
                    /* INITIAL-DIR DirName
                       RETURN-TO-START-DIR */
                    ASK-OVERWRITE
                    SAVE-AS
                    UPDATE OK_Pressed
                 IN WINDOW ACTIVE-WINDOW.
      IF OK_Pressed THEN DO:
         OS-COPY VALUE(LC_File) Value(FileName).
         LEAVE.
      END.
      ELSE RETURN "ERROR".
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
   ASSIGN Print-Editor:HELP = "Page " + 
                Trim(String(LI_Page,  ">>>,>>9")) + " of " +
                Trim(String(Nbr-Pages,">>>,>>9")) +
                (IF LI_Page = 1 
                    THEN " (First Page)" 
                    ELSE (IF LI_Page = Nbr-Pages 
                             THEN " (Last Page)"
                             ELSE "")) +
                " (Right-Mouse-Clisk for Options)".
   DISPLAY LI_Page
           Print-Editor
      WITH FRAME MAIN-PRINT-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowReport Print-Win 
PROCEDURE ShowReport :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DO WITH FRAME MAIN-PRINT-FRAME:
   ASSIGN Print-Editor = ""
          PRINT-Editor:SCREEN-VALUE = ""
          LI_FileNo  = 1
          LC_RepFile = LC_File
          LC_RepName:SCREEN-VALUE = LC_File
          LI_PAGE = 1.

   FIND LAST PAGE-PTR WHERE PAGE-PTR.Rep_File = LI_FileNo NO-LOCK NO-ERROR.
   IF AVAILABLE PAGE-PTR 
      THEN ASSIGN Nbr-Pages = PAGE-PTR.Rep_Page.
      ELSE ASSIGN Nbr-Pages = 0.
   DISPLAY Nbr-Pages
      WITH FRAME MAIN-PRINT-FRAME.          
   ASSIGN Btn_First:SENSITIVE = (Nbr-Pages > 1)
          Btn_Last:SENSITIVE  = Btn_First:SENSITIVE
          Btn_Next:SENSITIVE  = Btn_First:SENSITIVE
          Btn_Prev:SENSITIVE  = Btn_First:SENSITIVE
          LI_Page:SENSITIVE   = (Nbr-Pages > 1).
   Run Seek_Page. 
   APPLY "ENTRY" TO Print-Editor.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


