&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME Print-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Print-Win 
/*------------------------------------------------------------------------
     Template:  template\R-Report.w
         File:  root\reports\R-LOC01.w
      Purpose:  Print Locations List 
        Notes:  see incl\TR-Notes.txt
                
   Parameters:  Name         Type Description
                ------------ ---- ----------------------------------
      - Input:  PR_RECID      I   - if &RECORD-SCOPE = yes
                <none>            - if &RECORD-SCOPE = no
     - Output:  <none>
    Called by:  util\Reports.p
       Author:  Put your name here...
         Date:  
------------------------------------------------------------------------*/
CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** 
                                ....+....1....+....2                    */
&SCOPED-DEFINE REPORT-NAME      LOCATION

&SCOPED-DEFINE MAIN-TABLE       LOCATION
&SCOPED-DEFINE USE-BUFFER       yes   /* Do you need a BUFFER for MAIN-TABLE? */
&SCOPED-DEFINE RECORD-SCOPE     no    /* Record Scope? */
&SCOPED-DEFINE TIME-EVERY       5     /* Records (must be > 0) */
&SCOPED-DEFINE NBR_REPORTS      1     /* Must match REPORTS.Nbr_Reports */

&SCOPED-DEFINE REPORT1-WIDTH    80    /* Columns */ 
&SCOPED-DEFINE PRINT-HEADER1    yes
&SCOPED-DEFINE PRINT-FOOTER1    yes
&SCOPED-DEFINE HEADER1-SIZE     6     /* Standard Heading 4 + Column-Headers */
&SCOPED-DEFINE FOOTER1-SIZE     2     /* Standard Footer  2 */
&SCOPED-DEFINE REPORT-REF       "Ref: LOC-0001"  /* Report Ref.- Max. 15 char */
&SCOPED-DEFINE REP1-COL-HDR     incl\void.col      /* Report 1 Columns Hdr */

&IF {&NBR_REPORTS} > 1 &THEN
  &SCOPED-DEFINE REPORT2-WIDTH  80 /* Columns */
  &SCOPED-DEFINE PRINT-HEADER2  yes
  &SCOPED-DEFINE PRINT-FOOTER2  yes
  &SCOPED-DEFINE HEADER2-SIZE   6     /* Standard Heading 4 + Column-Headers */
  &SCOPED-DEFINE FOOTER2-SIZE   2     /* Standard Footer  2 */
  &SCOPED-DEFINE REP2-COL-HDR   incl\void.col      /* Report 2 Columns Hdr */
&ENDIF
&IF {&NBR_REPORTS} > 2 &THEN
  &SCOPED-DEFINE REPORT3-WIDTH  80 /* Columns */
  &SCOPED-DEFINE PRINT-HEADER3  yes
  &SCOPED-DEFINE PRINT-FOOTER3  yes
  &SCOPED-DEFINE HEADER3-SIZE   6     /* Standard Heading 4 + Column-Headers */
  &SCOPED-DEFINE FOOTER3-SIZE   2     /* Standard Footer  2 */
  &SCOPED-DEFINE REP3-COL-HDR   incl\void.col      /* Report 3 Columns Hdr */
&ENDIF

{incl\TR-Init.i}               /* Define Report Template Variables */

/* PARAMETERS DEFINITIONS:                                              */

&IF {&RECORD-SCOPE} &THEN
 &IF DEFINED(UIB_is_Running) NE 0 &THEN
  DEF VAR PR_RECID AS RECID NO-UNDO.
  FIND FIRST {&MAIN-TABLE} NO-LOCK NO-ERROR.
  IF AVAILABLE {&MAIN-TABLE} THEN DO:
     Assign PR_RECID = RECID({&MAIN-TABLE}).
  END.
  ELSE
     {incl\MsgErr.i "GN7003"}
 &ELSE
  DEF INPUT PARAMETER PR_RECID AS RECID.
 &ENDIF
&ENDIF

/* DEFINE REPORT(s) TITLE(s):       DQ-CHANGE                           */

Assign LC_TITLE1 = "Locations List by Location No."
&IF {&NBR_REPORTS} > 1 &THEN
       LC_TITLE2 = ""
&ENDIF
&IF {&NBR_REPORTS} > 1 &THEN
       LC_TITLE2 = ""
&ENDIF
       LC_LOGMSG = "Report: " + LC_TITLE1.


/*&SCOPED-DEFINE CAPS-LIST               */
/*&SCOPED-DEFINE RETURN-LIST             */
/*&SCOPED-DEFINE CALCULATOR-LIST         */
/*&SCOPED-DEFINE CALENDAR-LIST           */

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Print-Frame

/* Standard List Definitions                                            */
&Scoped-Define DISPLAYED-FIELDS LOCATION.Loc_Code LOCATION.Latin_Name 
&Scoped-Define DISPLAYED-OBJECTS LC_P_Start LI_P_NRec LI_P_Page LC_P_Since 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_AddHdr 
&Scoped-define List-3 LOCATION.Loc_Code LOCATION.Latin_Name 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR Print-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Stop DEFAULT 
     LABEL "Stop Printing":L 
     SIZE 18 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LC_P_Since AS CHARACTER FORMAT "X(8)":U 
     LABEL "Running since" 
     VIEW-AS FILL-IN 
     SIZE 12.4 BY 1.05
     BGCOLOR 9 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_P_Start AS CHARACTER FORMAT "X(8)":U 
     LABEL "Started" 
     VIEW-AS FILL-IN 
     SIZE 12.4 BY 1.05
     BGCOLOR 9 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LI_P_NRec AS INTEGER FORMAT ">>,>>>,>>9":U INITIAL 0 
     LABEL "#Rec" 
     VIEW-AS FILL-IN 
     SIZE 12.4 BY 1.14
     BGCOLOR 9 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LI_P_Page AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     LABEL "#Pages" 
     VIEW-AS FILL-IN 
     SIZE 12.4 BY 1.14
     BGCOLOR 9 FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 32.2 BY 5.81.

DEFINE BUTTON Bn_Generate DEFAULT 
     LABEL "Generate":L 
     SIZE 14.2 BY 1.14 TOOLTIP "Generate Report"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Bn_Help_Query 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U NO-FOCUS
     LABEL "Help":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Help".

DEFINE VARIABLE LC_AddHdr AS CHARACTER FORMAT "X(60)":U 
     LABEL "Query header" 
     VIEW-AS FILL-IN 
     SIZE 106.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Q_Since AS CHARACTER FORMAT "X(8)":U 
     LABEL "Time" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Q_Start AS CHARACTER FORMAT "X(8)":U 
     LABEL "Started" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Q_Status AS CHARACTER FORMAT "X(9)":U 
     VIEW-AS FILL-IN 
     SIZE 12.8 BY 1.05
     FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LI_Q_NREC AS INTEGER FORMAT ">>,>>>,>>9":U INITIAL 0 
     LABEL "#Rec" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12.4 BY 1.14
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Q_Page AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     LABEL "#Pages" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12.4 BY 1.14
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 122.4 BY 1.76.

DEFINE BUTTON Bn_Exit 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U NO-FOCUS
     LABEL "Exit":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Exit".

DEFINE BUTTON Bn_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U NO-FOCUS
     LABEL "Help":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Help".

DEFINE BUTTON Bn_Preview 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U NO-FOCUS
     LABEL "Preview":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Print Hard-copy".

DEFINE BUTTON Bn_Prn_Setup 
     LABEL "Setup Printer":L 
     SIZE 17.4 BY 1.14 TOOLTIP "Setup Printer"
     FONT 4.

DEFINE BUTTON Bn_Save 
     IMAGE-UP FILE "icons/save_u":U
     IMAGE-DOWN FILE "icons/save_d":U
     IMAGE-INSENSITIVE FILE "icons/save_h":U NO-FOCUS
     LABEL "Save":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Save Report".

DEFINE BUTTON Bn_Save_As 
     LABEL "Save as...":L 
     SIZE 13.8 BY 1.14 TOOLTIP "Save Report as..."
     FONT 4.

DEFINE VARIABLE LC_Font AS CHARACTER FORMAT "X(40)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 43 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4.

DEFINE VARIABLE Lc_Paper AS CHARACTER FORMAT "X(40)" 
     LABEL "Paper" 
     VIEW-AS FILL-IN 
     SIZE 49 BY 1.05
     BGCOLOR 15 FGCOLOR 4 .

DEFINE VARIABLE LC_Port AS CHARACTER FORMAT "X(5)" 
     LABEL "Port" 
     VIEW-AS FILL-IN 
     SIZE 10.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LC_Printer AS CHARACTER FORMAT "X(40)" 
     LABEL "Printer" 
     VIEW-AS FILL-IN 
     SIZE 49 BY 1.05
     BGCOLOR 15 FGCOLOR 4 .

DEFINE VARIABLE LC_Query AS CHARACTER FORMAT "X(80)":U INITIAL "<< Untitled >>" 
     VIEW-AS FILL-IN 
     SIZE 102.8 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_Queue AS CHARACTER FORMAT "X(40)" 
     LABEL "Queue" 
     VIEW-AS FILL-IN 
     SIZE 53.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LC_Sample AS CHARACTER FORMAT "X(8)":U INITIAL "  Sample" 
     VIEW-AS FILL-IN 
     SIZE 19 BY 1.52
     FGCOLOR 1 FONT 24 NO-UNDO.

DEFINE VARIABLE LI_Copies AS INTEGER FORMAT ">>9" INITIAL 1 
     LABEL "#Copies" 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_Font AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "Font" 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Lines AS INTEGER FORMAT ">>9" INITIAL 55 
     LABEL "#Lines" 
     VIEW-AS FILL-IN 
     SIZE 7.4 BY 1.05
     BGCOLOR 15 FGCOLOR 4 .

DEFINE VARIABLE LI_Query AS INTEGER FORMAT ">>>>9":U INITIAL 0 
     LABEL "Query" 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_Orientation AS CHARACTER 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Portrait", "0",
"Landscape", "1"
     SIZE 31.4 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 61.8 BY 1.81.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20.2 BY 1.91.

DEFINE VARIABLE LL_FrontPage AS LOGICAL INITIAL no 
     LABEL "Print Front Page":L 
     VIEW-AS TOGGLE-BOX
     SIZE 20.8 BY 1
     FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME REPORT-FRAME
     LC_Printer AT ROW 1.14 COL 10.2 COLON-ALIGNED
     Bn_Save AT ROW 1.48 COL 96.2 HELP
          "Save & Replace Query (using same Query #)"
     Bn_Preview AT ROW 1.48 COL 101.6 HELP
          "Preview Report(s)"
     Bn_Help AT ROW 1.48 COL 112.2 HELP
          "Help on Printing Concept"
     Bn_Exit AT ROW 1.48 COL 117.4 HELP
          "Exit Printing Utility"
     Bn_Prn_Setup AT ROW 1.57 COL 63.8 HELP
          "Setup your Printing Environment"
     Bn_Save_As AT ROW 1.57 COL 82 HELP
          "Save Query under a New Query #"
     Lc_Paper AT ROW 2.24 COL 10.2 COLON-ALIGNED
     LC_Orientation AT ROW 3.33 COL 12.2 NO-LABEL
     LC_Port AT ROW 3.33 COL 49.2 COLON-ALIGNED
     LC_Queue AT ROW 3.33 COL 69 COLON-ALIGNED
     LI_Font AT ROW 4.43 COL 10.2 COLON-ALIGNED HELP
          "Enter Font# you want to use for Printing (F1 = Help)"
     LC_Font AT ROW 4.43 COL 16.4 COLON-ALIGNED NO-LABEL
     LC_Sample AT ROW 4.57 COL 60.8 COLON-ALIGNED NO-LABEL
     LI_Copies AT ROW 5.52 COL 10.2 COLON-ALIGNED HELP
          "Enter Nbr of copies" DEBLANK  AUTO-RETURN 
     LL_FrontPage AT ROW 5.52 COL 22 HELP
          "Check Box to Print Front Page"
     LI_Lines AT ROW 5.52 COL 52 COLON-ALIGNED HELP
          "Report's Page length in lines using 6 Lpi"
     LI_Query AT ROW 6.62 COL 10.2 COLON-ALIGNED HELP
          "Enter Query # (0 = NEW Query) - Press F1 for Queries list." DEBLANK  AUTO-RETURN 
     LC_Query AT ROW 6.62 COL 19.8 COLON-ALIGNED NO-LABEL
     RECT-1 AT ROW 1.24 COL 62.6
     "Orient:" VIEW-AS TEXT
          SIZE 8.2 BY .71 AT ROW 3.33 COL 4.6
     RECT-3 AT ROW 4.43 COL 62.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 124.8 BY 7.91
         FONT 8
         TITLE "Generating ...":L.

DEFINE FRAME Print-Frame
     LOCATION.Loc_Code AT ROW 1.19 COL 13 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 15.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_P_Start AT ROW 2.29 COL 102.4 COLON-ALIGNED
     LOCATION.Latin_Name AT ROW 2.48 COL 13 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 60 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LI_P_NRec AT ROW 3.52 COL 102.4 COLON-ALIGNED
     LI_P_Page AT ROW 4.86 COL 102.4 COLON-ALIGNED
     LC_P_Since AT ROW 6.14 COL 102.4 COLON-ALIGNED
     Btn_Stop AT ROW 6.62 COL 50.8 HELP
          "Press this Button to Stop Printing"
     RECT-4 AT ROW 1.95 COL 86.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 3.2 ROW 10.76
         SIZE 119.8 BY 8.98
         BGCOLOR 4 FGCOLOR 15 FONT 8
         TITLE FGCOLOR 15 "Printing in Progress ...":L
         CANCEL-BUTTON Btn_Stop.

DEFINE FRAME Query-FRAME
     LC_AddHdr AT ROW 1.19 COL 2.4 HELP
          "Query Header that will be printed on Report(s)" AUTO-RETURN 
     Bn_Help_Query AT ROW 11.57 COL 117.4 HELP
          "Help on Query Concept"
     Bn_Generate AT ROW 11.67 COL 3.6 HELP
          "Press this Button to Start Generating the Report"
     LC_Q_Start AT ROW 11.71 COL 26.4 COLON-ALIGNED
     LI_Q_NREC AT ROW 11.71 COL 46 COLON-ALIGNED
     LI_Q_Page AT ROW 11.71 COL 68.2 COLON-ALIGNED
     LC_Q_Since AT ROW 11.71 COL 88 COLON-ALIGNED
     LC_Q_Status AT ROW 11.71 COL 101.4 COLON-ALIGNED NO-LABEL
     RECT-2 AT ROW 11.38 COL 2.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 8.95
         SIZE 124.8 BY 12.38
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
         COLUMN             = 1.4
         ROW                = 1.29
         HEIGHT             = 21.33
         WIDTH              = 124.8
         MAX-HEIGHT         = 30.95
         MAX-WIDTH          = 159.8
         VIRTUAL-HEIGHT     = 30.95
         VIRTUAL-WIDTH      = 159.8
         RESIZE             = yes
         SCROLL-BARS        = yes
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.

IF NOT Print-Win:LOAD-ICON("icons/report2":U) THEN
    MESSAGE "Unable to load icon: icons/report2"
            VIEW-AS ALERT-BOX WARNING BUTTONS OK.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW Print-Win
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME Print-Frame
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME Print-Frame:HIDDEN           = TRUE
       FRAME Print-Frame:SENSITIVE        = FALSE.

/* SETTINGS FOR BUTTON Btn_Stop IN FRAME Print-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LOCATION.Latin_Name IN FRAME Print-Frame
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN LC_P_Since IN FRAME Print-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_P_Start IN FRAME Print-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_P_NRec IN FRAME Print-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_P_Page IN FRAME Print-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LOCATION.Loc_Code IN FRAME Print-Frame
   NO-ENABLE 3                                                          */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME Print-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME Query-FRAME
                                                                        */
/* SETTINGS FOR BUTTON Bn_Generate IN FRAME Query-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Help_Query:PRIVATE-DATA IN FRAME Query-FRAME     = 
                "QUERY-CONCEPT".

/* SETTINGS FOR FILL-IN LC_AddHdr IN FRAME Query-FRAME
   ALIGN-L 1                                                            */
ASSIGN 
       LC_AddHdr:PRIVATE-DATA IN FRAME Query-FRAME     = 
                "Header".

/* SETTINGS FOR FILL-IN LC_Q_Since IN FRAME Query-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Q_Start IN FRAME Query-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Q_Status IN FRAME Query-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Q_NREC IN FRAME Query-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Q_Page IN FRAME Query-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Query-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME REPORT-FRAME
                                                                        */
ASSIGN 
       Bn_Help:PRIVATE-DATA IN FRAME REPORT-FRAME     = 
                "REPORT2-CONCEPT".

/* SETTINGS FOR BUTTON Bn_Preview IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Prn_Setup IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Save IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Save_As IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Font IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LC_Orientation IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Lc_Paper IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Port IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Printer IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Query IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Queue IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Sample IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Font IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LI_Font:PRIVATE-DATA IN FRAME REPORT-FRAME     = 
                "HELP-TBL:Progress Fonts".

/* SETTINGS FOR FILL-IN LI_Lines IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Query IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LI_Query:PRIVATE-DATA IN FRAME REPORT-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR TOGGLE-BOX LL_FrontPage IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME REPORT-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(Print-Win)
THEN Print-Win:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME Print-Frame
/* Query rebuild information for FRAME Print-Frame
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME Print-Frame */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME Query-FRAME
/* Query rebuild information for FRAME Query-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME Query-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME REPORT-FRAME
/* Query rebuild information for FRAME REPORT-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME REPORT-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define FRAME-NAME REPORT-FRAME
&Scoped-define SELF-NAME Bn_Exit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Exit Print-Win
ON CHOOSE OF Bn_Exit IN FRAME REPORT-FRAME /* Exit */
DO:
   APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME Query-FRAME
&Scoped-define SELF-NAME Bn_Generate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Generate Print-Win
ON CHOOSE OF Bn_Generate IN FRAME Query-FRAME /* Generate */
DO:
   Assign {&LIST-1}.
   RUN PRINTING.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME REPORT-FRAME
&Scoped-define SELF-NAME Bn_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Help Print-Win
ON CHOOSE OF Bn_Help IN FRAME REPORT-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME Query-FRAME
&Scoped-define SELF-NAME Bn_Help_Query
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Help_Query Print-Win
ON CHOOSE OF Bn_Help_Query IN FRAME Query-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME REPORT-FRAME
&Scoped-define SELF-NAME Bn_Preview
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Preview Print-Win
ON CHOOSE OF Bn_Preview IN FRAME REPORT-FRAME /* Preview */
DO:
   RUN PRINT-PREVIEW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Prn_Setup
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Prn_Setup Print-Win
ON CHOOSE OF Bn_Prn_Setup IN FRAME REPORT-FRAME /* Setup Printer */
DO:
  {incl\TR-Setup.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Save Print-Win
ON CHOOSE OF Bn_Save IN FRAME REPORT-FRAME /* Save */
DO:
   {incl\TR-Save.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Save_As
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Save_As Print-Win
ON CHOOSE OF Bn_Save_As IN FRAME REPORT-FRAME /* Save as... */
DO:
   {incl\TR-SavAs.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME Print-Frame
&Scoped-define SELF-NAME Btn_Stop
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Stop Print-Win
ON CHOOSE OF Btn_Stop IN FRAME Print-Frame /* Stop Printing */
DO:
   RUN COMPUTE-TIME.
   IF LC_Time >= "{&TIME-TRESHOLD}" THEN DO:
      {incl\Question.i "QS0701" LL_CHOICE}
      IF LL_CHOICE THEN DO:
         Assign LL_Cancelled = yes.      
      END.   
      ELSE RETURN NO-APPLY.
   END.
   ELSE Assign LL_Cancelled = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME Query-FRAME
&Scoped-define SELF-NAME LC_AddHdr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_AddHdr Print-Win
ON LEAVE OF LC_AddHdr IN FRAME Query-FRAME /* Query header */
DO:
  Assign {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME REPORT-FRAME
&Scoped-define SELF-NAME LI_Copies
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Copies Print-Win
ON LEAVE OF LI_Copies IN FRAME REPORT-FRAME /* #Copies */
DO:
   Assign {&SELF-NAME}.
   IF LI_Copies < REPORTS.Min_Copies THEN
      {incl\MsgRNA.i "GN7009"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Font
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Font Print-Win
ON HELP OF LI_Font IN FRAME REPORT-FRAME /* Font */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_Font
  {incl\CodeHelp.i}
  &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Font Print-Win
ON LEAVE OF LI_Font IN FRAME REPORT-FRAME /* Font */
DO:
  &SCOPED-DEFINE DESC-FIELD     LC_Font
  &SCOPED-DEFINE TABLE-NAME     "Progress Fonts"
  &SCOPED-DEFINE DISPLAY-MSG    no
  {incl\CodeLeav.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE TABLE-NAME
  &UNDEFINE DISPLAY-MSG
  
/*
   RUN lib\GetFull.p("Progress Fonts", string(LI_Font,"zz9"), "0",
                     No, OUTPUT LC_Font).
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO LI_Font.
      RETURN NO-APPLY.
   END.
   ELSE */
   DO WITH FRAME REPORT-FRAME:
        Assign LC_Sample:FONT = LI_Font.
        {incl\TR-Lines.i}
        DISPLAY LC_Font
                LI_Lines.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Query
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Query Print-Win
ON HELP OF LI_Query IN FRAME REPORT-FRAME /* Query */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_Query
  {incl\FldHelp.i "help\RepQuery.w('{&REPORT-NAME}',False,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Query Print-Win
ON LEAVE OF LI_Query IN FRAME REPORT-FRAME /* Query */
DO:
   ASSIGN {&SELF-NAME}.
   RUN VALIDATE-QUERY.
   IF RETURN-VALUE = "HELP" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   APPLY "ENTRY" TO FRAME QUERY-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_FrontPage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_FrontPage Print-Win
ON RETURN OF LL_FrontPage IN FRAME REPORT-FRAME /* Print Front Page */
DO:
   {incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_FrontPage Print-Win
ON VALUE-CHANGED OF LL_FrontPage IN FRAME REPORT-FRAME /* Print Front Page */
DO:
   Assign {&SELF-NAME}
           LC_FPP = IF LL_FrontPage THEN "(w/FP)" ELSE "(w/o FP)".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME Print-Frame
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Print-Win 


/* ***************************  Main Block  *************************** */
{incl\Status.DQS}        /* Use Data Quest Window Status Format */
{incl\TR-STD.hdr}        /* Change this include file to use Special Headers */
{incl\TR-MainB.i}
{incl\TR-IPLib.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AFTER-Enable_UI Print-Win 
PROCEDURE AFTER-Enable_UI :
/* -----------------------------------------------------------
     Purpose:  Code to Run AFTER Enabling UI
  Parameters:  <none>
       Notes:  RETURN "ERROR" to stop the program.
-------------------------------------------------------------*/
  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BEFORE-Enable_UI Print-Win 
PROCEDURE BEFORE-Enable_UI :
/* -----------------------------------------------------------
     Purpose:  Code to Run BEFORE Enabling UI
  Parameters:  <none>
       Notes:  RETURN "ERROR" to stop the program.
-------------------------------------------------------------*/
  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CLOSE-REPORT Print-Win 
PROCEDURE CLOSE-REPORT :
{incl\TR-Close.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE COMPUTE-TIME Print-Win 
PROCEDURE COMPUTE-TIME :
/* -----------------------------------------------------------
     Purpose:  Computes Time since LI_START
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  DEF VAR LI_HRS AS INT NO-UNDO.
  DEF VAR LI_MIN AS INT NO-UNDO.
  DEF VAR LI_SEC AS INT NO-UNDO.
  
  Assign LI_WORK = TIME - LI_START
         LI_SEC  = LI_WORK MOD 60
         LI_WORK = (LI_WORK - LI_SEC) / 60
         LI_MIN  = LI_WORK MOD 60
         LI_HRS  = (LI_WORK - LI_MIN) / 60
         LC_TIME = string(LI_HRS,"99") + ":" +
                   string(LI_MIN,"99") + ":" +
                   string(LI_SEC,"99").
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CREATE-POINTER Print-Win 
PROCEDURE CREATE-POINTER :
/* -----------------------------------------------------------
   Purpose:  Create TEMP-TABLE Record
   -----------------------------------------------------------*/
  DEF INPUT PARAMETER P_FILE    AS INT NO-UNDO.
  DEF VAR LI_PAGE               AS INT NO-UNDO.
  
  IF P_FILE = 1 THEN Assign LI_WORK = SEEK(REPORT-1)
                            LI_PAGE = PAGE-NUMBER(REPORT-1).
 &IF {&Nbr_Reports} > 1 &THEN
  IF P_FILE = 2 THEN Assign LI_WORK = SEEK(REPORT-2)
                            LI_PAGE = PAGE-NUMBER(REPORT-2).
 &IF {&Nbr_Reports} > 2 &THEN
  IF P_FILE = 3 THEN Assign LI_WORK = SEEK(REPORT-3)
                            LI_PAGE = PAGE-NUMBER(REPORT-3).
 &ENDIF
 &ENDIF
  CREATE PAGE-POINTER.
  Assign PAGE-POINTER.Rep_File    = P_FILE
         PAGE-POINTER.Rep_Page    = LI_PAGE
         PAGE-POINTER.Rep_Pointer = LI_WORK.
  RETURN "".         
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE dll_api Print-Win 
PROCEDURE dll_api :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  
END PROCEDURE.

PROCEDURE WinExec EXTERNAL "krnl386.exe":
   DEFINE INPUT PARAMETER Prog_Name  AS CHARACTER.
   DEFINE INPUT PARAMETER Prog_Style AS SHORT.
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
  DISPLAY LC_Printer Lc_Paper LC_Orientation LC_Port LC_Queue LI_Font LC_Font 
          LC_Sample LI_Copies LL_FrontPage LI_Lines LI_Query LC_Query 
      WITH FRAME REPORT-FRAME IN WINDOW Print-Win.
  ENABLE Bn_Help Bn_Exit LI_Copies 
      WITH FRAME REPORT-FRAME IN WINDOW Print-Win.
  {&OPEN-BROWSERS-IN-QUERY-REPORT-FRAME}
  DISPLAY LC_AddHdr LC_Q_Start LI_Q_NREC LI_Q_Page LC_Q_Since LC_Q_Status 
      WITH FRAME Query-FRAME IN WINDOW Print-Win.
  ENABLE LC_AddHdr Bn_Help_Query 
      WITH FRAME Query-FRAME IN WINDOW Print-Win.
  {&OPEN-BROWSERS-IN-QUERY-Query-FRAME}
  DISPLAY LC_P_Start LI_P_NRec LI_P_Page LC_P_Since 
      WITH FRAME Print-Frame IN WINDOW Print-Win.
  IF AVAILABLE LOCATION THEN 
    DISPLAY LOCATION.Loc_Code LOCATION.Latin_Name 
      WITH FRAME Print-Frame IN WINDOW Print-Win.
  {&OPEN-BROWSERS-IN-QUERY-Print-Frame}
  FRAME Print-Frame:SENSITIVE = NO.
  VIEW Print-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EXPORT-POINTER Print-Win 
PROCEDURE EXPORT-POINTER :
/* -----------------------------------------------------------
     Purpose:  Export PAGE-POINTER TEMP-TABLE TO LC_Export
  Parameters:  
-------------------------------------------------------------*/
{incl\TR-Xport.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FRONT-PAGE Print-Win 
PROCEDURE FRONT-PAGE :
/* -----------------------------------------------------------
     Purpose:  Print Front Page
  Parameters:  <none>
       Notes:       
-------------------------------------------------------------*/
{incl\TR-Front.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRINT-PREVIEW Print-Win 
PROCEDURE PRINT-PREVIEW :
/* -----------------------------------------------------------
     Purpose:     
  Parameters:  <none>
       Notes:       
-------------------------------------------------------------*/
  {incl\TR-PView.i}
RETURN "".
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRINTING Print-Win 
PROCEDURE PRINTING :
/* ----------------------------------------------------------------------------
     Purpose:  Report Logic Goes Here
  ---------------------------------------------------------------------------*/
  DEF VAR i         AS INT NO-UNDO.               /* DO NOT CHANGE THIS LINE */
  DEF VAR LC_STATUS AS CHAR NO-UNDO.              /* DO NOT CHANGE THIS LINE */

  /* Add Your Variables Here .... */

  {incl\TR-PrePr.i}   /* Pre-Printing Housekeeping - DO NOT CHANGE THIS LINE */
     
  RUN REPORT-LOGIC.

  {incl\TR-AftPr.i} /* After Printing Housekeeping - DO NOT CHANGE THIS LINE */             
  RUN adecomm\_statdsp.p (hStatus, 3, "Waiting...").
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE REPORT-LOGIC Print-Win 
PROCEDURE REPORT-LOGIC :
/* -------------------------------------------------------------------------
     Purpose:  Code your Report Logic Here
  Parameters:  <none>
       Notes:  IF Error is ENCOUNTERED you may RETURN "ERROR"
               to Calling Procedure.
   ------------------------------------------------------------------------- */
/* REPORT LOGIC PRIVATE VARIABLES                                            */
DEF VAR i         AS INT  NO-UNDO.                /* DO NOT CHANGE THIS LINE */
DEF VAR LC_STATUS AS CHAR NO-UNDO.                /* DO NOT CHANGE THIS LINE */

DEF VAR LC_CODE   AS CHAR NO-UNDO.
DEF VAR LC_CNTRY  AS CHAR NO-UNDO.
DEF VAR LC_CCODE  AS CHAR NO-UNDO.

PRINT-BLOCK:                                      /* DO NOT CHANGE THIS LINE */
DO WITH FRAME PRINT-FRAME:                        /* DO NOT CHANGE THIS LINE */
  
   /*** REPORT MAIN-LOGIC STARTS HERE ****************************************/

   FOR EACH LOCATION NO-LOCK:

       {incl\TR-Count.i}                          /* DO NOT CHANGE THIS LINE */

       /*** PRINT ON STREAM(s) Here... ***************************************/
       LC_CODE = (IF (LENGTH(TRIM(LOCATION.Loc_Code)) > 3) 
                     THEN (IF SUBSTR(LOCATION.Loc_Code,1,1)= "0" 
                              THEN STRING(LOCATION.Loc_Code,"XXXX-XXX") 
                              ELSE STRING(LOCATION.Loc_Code,"XXXXX-XX")) 
                     ELSE (LOCATION.Loc_Code)). 
       IF LENGTH(TRIM(LOCATION.Loc_Code)) = 1 AND
          SUBSTR(LOCATION.Loc_Code,1,1) > "0" THEN DO:
          PAGE STREAM REPORT-1.
          RUN CREATE-POINTER (1).
       END.
       ELSE DO:
          IF LENGTH(TRIM(LOCATION.Loc_Code)) < 4 THEN
             DOWN STREAM REPORT-1 1 WITH FRAME REPORT-1.
       END.
       IF SUBSTR(LOCATION.Loc_Code,1,1) > "0" THEN
          LC_CNTRY = "".
       ELSE DO:
          IF INTEGER(SUBSTR(LOCATION.Loc_Code,2,3)) > 0 THEN DO:
             LC_CCode = "0000" + SUBSTR(LOCATION.Loc_Code,2,3).
             FIND MAIN-BUFFER WHERE MAIN-BUFFER.Loc_Code = LC_CCode
                                 NO-LOCK NO-ERROR.
             IF AVAILABLE MAIN-BUFFER
                THEN LC_CNTRY = MAIN-BUFFER.Latin_Name.
                ELSE LC_CNTRY = "*** Not Found ***".
          END.
          ELSE LC_CNTRY = "". 
       END.
       DISPLAY STREAM REPORT-1
               LC_CODE   FORMAT "X(8)" LABEL "Location"
               (FILL (" ",LENGTH(TRIM(LOCATION.Loc_Code))) + LOCATION.Latin_Name) 
                         FORMAT "X(45)" LABEL "Description"
               LC_CNTRY  FORMAT "X(20)" LABEL "Country"   
          WITH FRAME REPORT-1 DOWN 
               WIDTH {&REPORT1-WIDTH} NO-BOX STREAM-IO.    /* DO NOT CHANGE */

       {incl\TR-EOP1.i}              /* Check for EOP and ADD 1 to LI_NREC1 */

       /*** END OF PRINT ON STREAMs)  ***************************************/

   END. /* FOR EACH... */

   /*** END OF REPORT MAIN-LOGIC ********************************************/

END.    /* PRINT-BLOCK */

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SET-REPORT Print-Win 
PROCEDURE SET-REPORT :
{incl\TR-SetRp.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE VALIDATE-QUERY Print-Win 
PROCEDURE VALIDATE-QUERY :
/* -----------------------------------------------------------
     Purpose:  Validate LI_Query against REPQUERY.
  Parameters:  <none>
       Notes:       
-------------------------------------------------------------*/
{incl\TR-Query.i}  

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


