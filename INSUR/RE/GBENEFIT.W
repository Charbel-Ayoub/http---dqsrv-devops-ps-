&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  insur\re\gbenefit.w
      PURPOSE:  Group Insurance Benefits
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           GBENEFIT
&SCOPED-DEFINE SUB-MODULE       GBOPTION
&SCOPED-DEFINE MAIN-TABLE       GBENEFIT
&SCOPED-DEFINE MAIN-KEY         GBENEFIT.GB_Minor
&SCOPED-DEFINE MAIN-LOG         GBENEFIT.GB_Minor
&SCOPED-DEFINE MAIN-WHERE       WHERE GBENEFIT.GB_Minor BEGINS LC_Benefit
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     LC_BenDesc LC_Rider
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-DESC           LC_BenDesc
&SCOPED-DEFINE M-NXT-P          GBENEFIT.GB_EngDesc
&SCOPED-DEFINE M-DEL-MSG        "  Class: " + LC_BenDesc SKIP ~
                                "Benefit: " + {&MAIN-KEY} SKIP(1) ~
                                "Proceed with DELETE"
/* &SCOPED-DEFINE BUTTONS-2     */
/* &SCOPED-DEFINE BUT2-LIST     */

&SCOPED-DEFINE CHILD-TABLE      GBOPTION
/*&SCOPED-DEFINE CHILD-RELKEY     */
&SCOPED-DEFINE CHILD-KEY        GBOPTION.GB_OptID
&SCOPED-DEFINE CHILD-LOG        GBOPTION.GB_Minor + "." + GBOPTION.GB_OptID
&SCOPED-DEFINE CHILD-WHERE      WHERE GBOPTION.GB_Minor = GBENEFIT.GB_Minor
&SCOPED-DEFINE CHILD-By-1       
&SCOPED-DEFINE CHILD-By-2       
&SCOPED-DEFINE CHILD-ADD-ONE    False
&SCOPED-DEFINE BUTTONS-3        
&SCOPED-DEFINE CKL              {&CHILD-KEY}
&SCOPED-DEFINE CHILD-DISPLAY    LC_BenDesc1 GBENEFIT.GB_EngDesc

&SCOPED-DEFINE ACK              GBOPTION.GB_Minor = GBENEFIT.GB_Minor
&SCOPED-DEFINE C-DEL-MSG        "Benefit: " + GBOPTION.GB_Minor SKIP(1) ~
                                " Option: " + {&CHILD-KEY} SKIP(1)~
      "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      False
&SCOPED-DEFINE CKOFF            {&CHILD-KEY}:SENSITIVE = no
&SCOPED-DEFINE C-NXT-P          GBOPTION.GB_OptEng
/*&SCOPED-DEFINE MAIN-VALIDATE     */
&SCOPED-DEFINE MANDATORY-LIST    GB_EngDesc GB_Minor GB_OptID
/* &SCOPED-DEFINE CALCULATOR-LIST  */
/* &SCOPED-DEFINE CALENDAR-LIST    */
&SCOPED-DEFINE CAPS-LIST        GBENEFIT.GB_Minor, GBOPTION.GB_OptID
&SCOPED-DEFINE RETURN-LIST      GBENEFIT.GB_Prem, GBENEFIT.Apply_Loading, GBENEFIT.GB_Catastrophic, GBENEFIT.GB_Geographic, GBENEFIT.GB_SIBase, CB_VolDisc, ~
GBENEFIT.GB_Accelerator
&SCOPED-DEFINE CHILD-VALIDATE   insur\re\GBOption.vld


/* PARAMETERS DEFINITIONS:                                              */

{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = "Benefit ID,1"
       LI_ORD_CHILD          = 0                       /* Disabled      */
       LC_ORDLST_CHILD       = "Benefit Option,1".

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR LC_BnfList  AS CHAR NO-UNDO.
DEF VAR LC_BnfCodes AS CHAR NO-UNDO.
DEF VAR LC_Benefit  AS CHAR NO-UNDO.
DEF VAR LC_VolList  AS CHAR NO-UNDO.
DEF VAR LC_VolCodes AS CHAR NO-UNDO.
DEF VAR LC_GeoList  AS CHAR NO-UNDO.
DEF VAR LC_GeoCodes AS CHAR NO-UNDO.

ASSIGN LC_BnfList = ""
       LC_BnfCodes = ""
       LC_VolList = "None"
       LC_VolCodes = ""
       LC_GeoList  = "None,Life,Accident,Dread Disease,LTD,LOL,Health,War"
       LC_GeoCodes = "0,1,2,3,4,5,6,7".

FOR EACH CODES WHERE CODES.Tbl_Name = "_GRP-BENEFIT" NO-LOCK:
    ASSIGN LC_BnfCodes = LC_BnfCodes + "," + CODES.Code
           LC_BnfList  = LC_BnfList  + "," + CODES.Eng_Full.
END.
ASSIGN LC_BnfCodes = SUBSTR(LC_BnfCodes,2)
       LC_BnfList  = SUBSTR(LC_BnfList,2)
       LC_Benefit  = ENTRY(1, LC_BnfCodes).

FOR EACH CODES WHERE CODES.Tbl_Name = "_GRP-VOLDISC" NO-LOCK:
    ASSIGN LC_VolList  = LC_VolList + "," + CODES.Eng_Full
           LC_VolCodes = LC_VolCodes  + "," + CODES.Code.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GBOPTION GBENEFIT

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW GBOPTION.GB_OptID ~
GBOPTION.GB_OptEng 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-CHILD-BRW
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH GBOPTION ~
      WHERE GBOPTION.GB_Minor = GBENEFIT.GB_Minor NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW GBOPTION
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW GBOPTION


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW GBENEFIT.GB_Minor ~
GBENEFIT.GB_EngDesc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH GBENEFIT ~
      WHERE GBENEFIT.GB_Minor BEGINS LC_Benefit NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW GBENEFIT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW GBENEFIT


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS GBOPTION.QXType GBOPTION.GB_OptID ~
GBOPTION.GB_OptEng GBOPTION.GB_OptFrn GBOPTION.GB_OptArb ~
GBOPTION.GB_NbrWeeks GBOPTION.DedWeeks GBOPTION.FreeCoverPct 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}GB_OptID ~{&FP2}GB_OptID ~{&FP3}~
 ~{&FP1}GB_OptEng ~{&FP2}GB_OptEng ~{&FP3}~
 ~{&FP1}GB_OptFrn ~{&FP2}GB_OptFrn ~{&FP3}~
 ~{&FP1}GB_OptArb ~{&FP2}GB_OptArb ~{&FP3}~
 ~{&FP1}GB_NbrWeeks ~{&FP2}GB_NbrWeeks ~{&FP3}~
 ~{&FP1}DedWeeks ~{&FP2}DedWeeks ~{&FP3}~
 ~{&FP1}FreeCoverPct ~{&FP2}FreeCoverPct ~{&FP3}
&Scoped-define ENABLED-TABLES GBOPTION
&Scoped-define FIRST-ENABLED-TABLE GBOPTION
&Scoped-Define ENABLED-OBJECTS SEL-Covers B_OK_CHILD B_Cancel_CHILD ~
BN_First_Child BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
&Scoped-Define DISPLAYED-FIELDS GBOPTION.QXType GBENEFIT.GB_Minor ~
GBENEFIT.GB_EngDesc GBOPTION.GB_OptID GBOPTION.GB_OptEng GBOPTION.GB_OptFrn ~
GBOPTION.GB_OptArb GBOPTION.GB_NbrWeeks GBOPTION.DedWeeks ~
GBOPTION.FreeCoverPct 
&Scoped-Define DISPLAYED-OBJECTS SEL-Covers LC_BenDesc1 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 GBENEFIT.GB_EngDesc GBENEFIT.GB_FrnDesc ~
GBENEFIT.GB_ArbDesc GBENEFIT.GB_MaxAge GBENEFIT.GB_MaxSI GBENEFIT.GB_Prem ~
GBENEFIT.GB_Rider LC_Rider0 GBENEFIT.GB_Accelerator GBENEFIT.GB_Geographic ~
GBENEFIT.GB_SIBase GBENEFIT.GB_Catastrophic GBENEFIT.Apply_Loading ~
ORDER-FILL 
&Scoped-define List-2 GBENEFIT.GB_EngDesc GBENEFIT.GB_FrnDesc ~
GBENEFIT.GB_ArbDesc GBENEFIT.GB_MaxAge GBENEFIT.GB_MaxSI GBENEFIT.GB_Rider ~
GBENEFIT.GB_Prem GBENEFIT.GB_SIBase GBENEFIT.GB_Accelerator ~
GBENEFIT.GB_Catastrophic GBENEFIT.GB_Geographic CB_GeoCode ~
GBENEFIT.Apply_Loading CB_VolDisc 
&Scoped-define List-3 SEL-Covers GBOPTION.QXType GBOPTION.GB_OptEng ~
GBOPTION.GB_OptFrn GBOPTION.GB_OptArb GBOPTION.GB_NbrWeeks ~
GBOPTION.DedWeeks GBOPTION.FreeCoverPct 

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

DEFINE VARIABLE LC_BenDesc1 AS CHARACTER FORMAT "X(40)":U 
     LABEL "Class" 
     VIEW-AS FILL-IN 
     SIZE 66.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 78.2 BY 1.86.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 78.2 BY 4.57.

DEFINE VARIABLE SEL-Covers AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 15.8 BY 6.67 TOOLTIP "Related Coverages"
     FGCOLOR 1  NO-UNDO.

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

DEFINE VARIABLE CB_Benefits AS CHARACTER FORMAT "X(40)":U 
     LABEL "Group Class" 
     VIEW-AS COMBO-BOX INNER-LINES 8
     LIST-ITEMS "Item 1" 
     SIZE 27.8 BY 1 TOOLTIP "Select Group Insurance Benefit"
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_Rider0 AS CHARACTER FORMAT "X(45)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 40.2 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     LABEL "Order" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 28 BY 1.05
     BGCOLOR 8 FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE RECT-13
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 79.2 BY 5.14.

DEFINE RECTANGLE RECT-14
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 79.2 BY 3.67.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 122 BY 1.86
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

DEFINE VARIABLE CB_GeoCode AS CHARACTER FORMAT "X(40)":U 
     LABEL "Category" 
     VIEW-AS COMBO-BOX INNER-LINES 9
     LIST-ITEMS "Item 1" 
     SIZE 28.6 BY 1 TOOLTIP "Geographical Loading Category"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_VolDisc AS CHARACTER FORMAT "X(40)":U 
     LABEL "Vol.Disc" 
     VIEW-AS COMBO-BOX INNER-LINES 9
     LIST-ITEMS "Item 1" 
     SIZE 28.6 BY 1 TOOLTIP "Volume Discount Table"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_BenDesc AS CHARACTER FORMAT "X(40)":U 
     LABEL "Class" 
     VIEW-AS FILL-IN 
     SIZE 55.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Rider AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 76.2 BY 1.81.

DEFINE RECTANGLE RECT-15
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 43.4 BY 2.19.

DEFINE RECTANGLE RECT-16
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 43.4 BY 6.76.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 77 BY 4.76.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 77 BY 1.95.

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
      GBOPTION SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      GBENEFIT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      GBOPTION.GB_OptID COLUMN-FGCOLOR 4
      GBOPTION.GB_OptEng COLUMN-LABEL "Option English Descr." COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 62.8 BY 7.86
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      GBENEFIT.GB_Minor COLUMN-LABEL "Bnf.ID" COLUMN-FGCOLOR 4
      GBENEFIT.GB_EngDesc COLUMN-LABEL "English Description" FORMAT "X(30)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 41.8 BY 15.57
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     LC_BenDesc AT ROW 1.19 COL 7.4
     GBENEFIT.GB_Minor AT ROW 2.48 COL 12.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 7.4 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     GBENEFIT.GB_EngDesc AT ROW 4.95 COL 12.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 63 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     GBENEFIT.GB_FrnDesc AT ROW 6.19 COL 12.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 63 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     GBENEFIT.GB_ArbDesc AT ROW 7.43 COL 12.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 63 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     GBENEFIT.GB_MaxAge AT ROW 7.43 COL 85.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Age"
          VIEW-AS FILL-IN 
          SIZE 5.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     GBENEFIT.GB_MaxSI AT ROW 7.43 COL 99.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "SI"
          VIEW-AS FILL-IN 
          SIZE 15.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     GBENEFIT.GB_Rider AT ROW 9.67 COL 12.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_Rider AT ROW 9.67 COL 20 COLON-ALIGNED NO-LABEL
     GBENEFIT.GB_Prem AT ROW 11.52 COL 19.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Rate/Ktg", "C":U,
"Qx Rate", "Q":U,
"Table/Group", "T":U
          SIZE 17 BY 2.48
          FGCOLOR 1 FONT 4
     GBENEFIT.GB_SIBase AT ROW 11.52 COL 56.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "BSI", "B":U,
"Monthly Salary", "S":U,
"Case Defined", "C":U
          SIZE 18.4 BY 2.67
          FGCOLOR 1 FONT 4
     GBENEFIT.GB_Accelerator AT ROW 14.91 COL 19.4
          VIEW-AS TOGGLE-BOX
          SIZE 15.4 BY .86
          FGCOLOR 1 FONT 4
     GBENEFIT.GB_Catastrophic AT ROW 11.67 COL 93.2
          VIEW-AS TOGGLE-BOX
          SIZE 24.8 BY .95
          FGCOLOR 1 FONT 4
     GBENEFIT.GB_Geographic AT ROW 12.62 COL 93.2
          VIEW-AS TOGGLE-BOX
          SIZE 23.8 BY .95
          FGCOLOR 1 FONT 4
     CB_GeoCode AT ROW 13.62 COL 91.2 COLON-ALIGNED HELP
          "Select Geographical Loading Category"
     GBENEFIT.Apply_Loading AT ROW 14.91 COL 93.2
          LABEL "Apply Group Loading"
          VIEW-AS TOGGLE-BOX
          SIZE 24.4 BY .95
          FGCOLOR 1 FONT 4
     CB_VolDisc AT ROW 16 COL 91.2 COLON-ALIGNED HELP
          "Select Volume Discount Table (None is n/a)"
     B_OK_MAIN AT ROW 19.14 COL 3.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 19.14 COL 20 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 19.14 COL 47.4
     BN_Prev_Main AT ROW 19.14 COL 53
     BN_Next_Main AT ROW 19.14 COL 58.6
     BN_Last_Main AT ROW 19.14 COL 64.2
     B_HELP_MAIN AT ROW 19.14 COL 71.2 HELP
          "Help"
     RECT-1 AT ROW 18.91 COL 2.4
     RECT-15 AT ROW 6.81 COL 80.2
     RECT-16 AT ROW 11.14 COL 80.2
     RECT-5 AT ROW 4.24 COL 2.6
     RECT-6 AT ROW 9.24 COL 2.6
     "Sum Ins.Base:" VIEW-AS TEXT
          SIZE 15.4 BY .71 AT ROW 11.52 COL 40.8
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     " Benefit Description in" VIEW-AS TEXT
          SIZE 31 BY 1 AT ROW 3.67 COL 27.4
          FGCOLOR 4 FONT 23
     " Maximum" VIEW-AS TEXT
          SIZE 14.4 BY 1 AT ROW 6.24 COL 94.6
          FGCOLOR 4 FONT 23
     "USD" VIEW-AS TEXT
          SIZE 5.6 BY 1.05 AT ROW 7.43 COL 117.2
     " Apply?" VIEW-AS TEXT
          SIZE 10.8 BY .95 AT ROW 10.67 COL 96
          FGCOLOR 4 FONT 23
     "Premium Base:" VIEW-AS TEXT
          SIZE 17 BY .71 AT ROW 11.52 COL 2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 124 BY 20.95
         FONT 8
         TITLE "Group Insurance Benefit":L.

DEFINE FRAME CHILD-UPDATE-FRAME
     SEL-Covers AT ROW 11.95 COL 15.2 HELP
          "Coverages List" NO-LABEL
     GBOPTION.QXType AT ROW 4.05 COL 82 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "N/A", "",
"Mortality", "1":U,
"Disabilty", "2":U,
"Dread Disease", "3":U,
"LTD", "4":U,
"LOL", "5":U,
"Annuity", "A":U
          SIZE 19 BY 6 TOOLTIP "Qx Table Type"
          FGCOLOR 1 FONT 4
     LC_BenDesc1 AT ROW 1.24 COL 7.8
     GBENEFIT.GB_Minor AT ROW 2.81 COL 13.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 7.4 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     GBENEFIT.GB_EngDesc AT ROW 2.81 COL 21.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 58.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     GBOPTION.GB_OptID AT ROW 4.05 COL 13.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 7.4 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     GBOPTION.GB_OptEng AT ROW 7.76 COL 13.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 65 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     GBOPTION.GB_OptFrn AT ROW 9 COL 13.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 65 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     GBOPTION.GB_OptArb AT ROW 10.24 COL 13.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 65 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     GBOPTION.GB_NbrWeeks AT ROW 11.95 COL 69.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Total Nbr. of Indemnity Weeks"
          VIEW-AS FILL-IN 
          SIZE 8.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     GBOPTION.DedWeeks AT ROW 13.24 COL 69.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Nbr. of Deductible Weeks"
          VIEW-AS FILL-IN 
          SIZE 8.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     B_OK_CHILD AT ROW 19.14 COL 3.6 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 19.14 COL 21 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 19.14 COL 49
     BN_Prev_Child AT ROW 19.14 COL 54.6
     BN_Next_Child AT ROW 19.14 COL 60.2
     BN_Last_Child AT ROW 19.14 COL 65.8
     B_HELP_CHILD AT ROW 19.14 COL 71.8 HELP
          "Help"
     GBOPTION.FreeCoverPct AT ROW 5.43 COL 69.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Contribution in Free Cover Computation"
          VIEW-AS FILL-IN 
          SIZE 8.4 BY 1.1
          BGCOLOR 15 FGCOLOR 1 
     RECT-2 AT ROW 18.86 COL 2.2
     RECT-7 AT ROW 7.14 COL 3
     "Qx Table Type:" VIEW-AS TEXT
          SIZE 16 BY .67 AT ROW 4.1 COL 65
     "Coverages:" VIEW-AS TEXT
          SIZE 12.4 BY .67 AT ROW 11.95 COL 2.2
     " Option Description in" VIEW-AS TEXT
          SIZE 30.8 BY 1.05 AT ROW 6.52 COL 28.8
          FGCOLOR 4 FONT 23
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 124 BY 20.95
         FONT 8
         TITLE "Group Insurance Benefit Option":L.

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
         AT COL 30.81 ROW 3.43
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
     B_ORDER AT ROW 1.52 COL 100.4 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 106 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 111.6 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 117.2 HELP
          "Exit this Process"
     CB_Benefits AT ROW 3.38 COL 2.2 HELP
          "Select Group Insurance Benefit"
     MAIN-BRW AT ROW 4.71 COL 2.6 HELP
          "Select Benefit"
     CHILD-BRW AT ROW 4.71 COL 45 HELP
          "Select Benefit Option"
     GBENEFIT.GB_EngDesc AT ROW 13.14 COL 55.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 65.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     GBENEFIT.GB_FrnDesc AT ROW 14.24 COL 55.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 65.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     GBENEFIT.GB_ArbDesc AT ROW 15.33 COL 55.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 65.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     GBENEFIT.GB_MaxAge AT ROW 16.76 COL 55.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.8 BY 1
          BGCOLOR 7 FGCOLOR 14 
     GBENEFIT.GB_MaxSI AT ROW 16.86 COL 71 COLON-ALIGNED
          LABEL "Max.SI"
          VIEW-AS FILL-IN NATIVE 
          SIZE 15.2 BY 1
          BGCOLOR 7 FGCOLOR 14 
     GBENEFIT.GB_Prem AT ROW 17 COL 104.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Rate/Ktg", "C":U,
"Qx Rate", "Q":U,
"Table/Group", "T":U
          SIZE 16.8 BY 2.14
          FGCOLOR 1 FONT 4
     GBENEFIT.GB_Rider AT ROW 17.86 COL 55.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.8 BY 1
          BGCOLOR 7 FGCOLOR 14 
     LC_Rider0 AT ROW 17.86 COL 61.6 COLON-ALIGNED NO-LABEL
     GBENEFIT.GB_Accelerator AT ROW 19.05 COL 46
          VIEW-AS TOGGLE-BOX
          SIZE 15.4 BY .71
          FGCOLOR 4 FONT 4
     GBENEFIT.GB_Geographic AT ROW 19.05 COL 73
          VIEW-AS TOGGLE-BOX
          SIZE 23.6 BY .71
          FGCOLOR 4 FONT 4
     GBENEFIT.GB_SIBase AT ROW 19.38 COL 104.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "BSI", "B":U,
"Monthly Salary", "S":U,
"Case Defined", "C":U
          SIZE 18.2 BY 2.19 TOOLTIP "Sum Insured Base"
          FGCOLOR 3 FONT 4
     GBENEFIT.GB_Catastrophic AT ROW 19.95 COL 46
          VIEW-AS TOGGLE-BOX
          SIZE 24.4 BY .71
          FGCOLOR 4 FONT 4
     GBENEFIT.Apply_Loading AT ROW 19.95 COL 73
          VIEW-AS TOGGLE-BOX
          SIZE 24 BY .71
          FGCOLOR 4 FONT 4
     ORDER-FILL AT ROW 20.71 COL 10 COLON-ALIGNED
     TOOLBAR-RECT AT ROW 1.24 COL 2.4
     "Benefit Options" VIEW-AS TEXT
          SIZE 23.2 BY 1.05 AT ROW 3.62 COL 45.6
          FGCOLOR 4 FONT 23
     RECT-14 AT ROW 12.91 COL 45
     RECT-13 AT ROW 16.62 COL 45
     "USD" VIEW-AS TEXT
          SIZE 4.6 BY 1 AT ROW 16.86 COL 88.6
          FGCOLOR 1 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     "Prem:" VIEW-AS TEXT
          SIZE 6.8 BY .86 AT ROW 16.86 COL 97
     "S.I:" VIEW-AS TEXT
          SIZE 3.2 BY 1.05 AT ROW 19.19 COL 100.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 124 BY 20.95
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
         TITLE              = "Group Insurance Benefits"
         COLUMN             = 15.6
         ROW                = 2.29
         HEIGHT             = 20.95
         WIDTH              = 124
         MAX-HEIGHT         = 21.38
         MAX-WIDTH          = 124
         VIRTUAL-HEIGHT     = 21.38
         VIRTUAL-WIDTH      = 124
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
   NOT-VISIBLE Custom                                                   */
ASSIGN 
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "GBENEFIT-FORM".

/* SETTINGS FOR FILL-IN GBOPTION.DedWeeks IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN GBOPTION.FreeCoverPct IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN GBENEFIT.GB_EngDesc IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GBENEFIT.GB_Minor IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GBOPTION.GB_NbrWeeks IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN GBOPTION.GB_OptArb IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN GBOPTION.GB_OptEng IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN GBOPTION.GB_OptFrn IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN LC_BenDesc1 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RADIO-SET GBOPTION.QXType IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST SEL-Covers IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW TEXT-10 MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW MAIN-BRW MAIN-FRAME */
/* SETTINGS FOR TOGGLE-BOX GBENEFIT.Apply_Loading IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "GBENEFIT-MAIN".

/* SETTINGS FOR COMBO-BOX CB_Benefits IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR TOGGLE-BOX GBENEFIT.GB_Accelerator IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN GBENEFIT.GB_ArbDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX GBENEFIT.GB_Catastrophic IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN GBENEFIT.GB_EngDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN GBENEFIT.GB_FrnDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX GBENEFIT.GB_Geographic IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN GBENEFIT.GB_MaxAge IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN GBENEFIT.GB_MaxSI IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR RADIO-SET GBENEFIT.GB_Prem IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN GBENEFIT.GB_Rider IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET GBENEFIT.GB_SIBase IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LC_Rider0 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-13 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-14 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE Custom                                                   */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR TOGGLE-BOX GBENEFIT.Apply_Loading IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "GBENEFIT-FORM".

/* SETTINGS FOR COMBO-BOX CB_GeoCode IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR COMBO-BOX CB_VolDisc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX GBENEFIT.GB_Accelerator IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN GBENEFIT.GB_ArbDesc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX GBENEFIT.GB_Catastrophic IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN GBENEFIT.GB_EngDesc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN GBENEFIT.GB_FrnDesc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX GBENEFIT.GB_Geographic IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN GBENEFIT.GB_MaxAge IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN GBENEFIT.GB_MaxSI IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR RADIO-SET GBENEFIT.GB_Prem IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN GBENEFIT.GB_Rider IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET GBENEFIT.GB_SIBase IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_BenDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Rider IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-15 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-16 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME MAIN-UPDATE-FRAME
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
                "ORDER-HELP".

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
     _TblList          = "ims.GBOPTION"
     _Options          = "NO-LOCK"
     _Where[1]         = "GBOPTION.GB_Minor = GBENEFIT.GB_Minor"
     _FldNameList[1]   > ims.GBOPTION.GB_OptID
"GBOPTION.GB_OptID" ? ? "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.GBOPTION.GB_OptEng
"GBOPTION.GB_OptEng" "Option English Descr." ? "character" ? ? 4 ? ? ? no ?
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
     _TblList          = "ims.GBENEFIT"
     _Options          = "NO-LOCK"
     _Where[1]         = "GBENEFIT.GB_Minor BEGINS LC_Benefit"
     _FldNameList[1]   > ims.GBENEFIT.GB_Minor
"GBENEFIT.GB_Minor" "Bnf.ID" ? "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.GBENEFIT.GB_EngDesc
"GBENEFIT.GB_EngDesc" "English Description" "X(30)" "character" ? ? 4 ? ? ? no ?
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
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* Group Insurance Benefit */
DO:
  ASSIGN CB_VolDisc:INNER-LINES = 9.
  IF LC_Action <> "View" THEN DO:
     IF LC_Action = "Add" THEN CB_VolDisc = ENTRY(1, LC_VolList).
     IF GBENEFIT.GB_Prem = "T" THEN DO:
        ASSIGN GBENEFIT.Apply_Loading:SENSITIVE = no
               GBENEFIT.GB_SIBase:SENSITIVE = no.
     END.
     ELSE DO:
        ASSIGN GBENEFIT.Apply_Loading:SENSITIVE = yes
               GBENEFIT.GB_SIBase:SENSITIVE = yes.
     END.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Group Insurance Benefit */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME GBENEFIT.Apply_Loading
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GBENEFIT.Apply_Loading MAIN-WIN
ON VALUE-CHANGED OF GBENEFIT.Apply_Loading IN FRAME MAIN-FRAME /* Apply Group Loading */
DO:
  {incl\NoChgTB.i} 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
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


&Scoped-define SELF-NAME CB_Benefits
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Benefits MAIN-WIN
ON VALUE-CHANGED OF CB_Benefits IN FRAME MAIN-FRAME /* Group Class */
DO:
   ASSIGN {&SELF-NAME}
          LI_WORK = LOOKUP(CB_Benefits, LC_BnfList)
          LC_WORK = ENTRY(LI_WORK, LC_BnfCodes)
          LC_BenDesc = ENTRY(LI_Work, LC_BnfList).
   IF LC_WORK <> LC_Benefit THEN DO:
      ASSIGN LC_Benefit = LC_Work.
      CLOSE QUERY CHILD-BRW.
      CLOSE QUERY MAIN-BRW.
      OPEN QUERY MAIN-BRW
             FOR EACH GBENEFIT
                     {&MAIN-WHERE} NO-LOCK.
      GET FIRST MAIN-BRW.
      IF AVAILABLE {&MAIN-TABLE} THEN DO:
         MAIN-REC = RECID({&MAIN-TABLE}).
         REPOSITION MAIN-BRW TO RECID(MAIN-REC).
      END.
      ELSE DO:
         OPEN QUERY CHILD-BRW
                FOR EACH GBOPTION
                    WHERE GBOPTION.GB_Minor = ? NO-LOCK.
      END.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME CB_GeoCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_GeoCode MAIN-WIN
ON VALUE-CHANGED OF CB_GeoCode IN FRAME MAIN-UPDATE-FRAME /* Category */
DO:
   ASSIGN {&SELF-NAME}
          LI_WORK = LOOKUP(CB_GeoCode, LC_GeoList)
          GBENEFIT.GB_GeoCode = ENTRY(LI_WORK, LC_GeoCodes).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_VolDisc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_VolDisc MAIN-WIN
ON VALUE-CHANGED OF CB_VolDisc IN FRAME MAIN-UPDATE-FRAME /* Vol.Disc */
DO:
   ASSIGN {&SELF-NAME}
          LI_WORK = LOOKUP(CB_VolDisc, LC_VolList)
          GBENEFIT.GB_VolDisc = ENTRY(LI_WORK, LC_VolCodes).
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
   ASSIGN CB_Benefits:INNER-LINES = 8.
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
   {incl\TM-ChVCh.i}
   IF AVAILABLE {&CHILD-TABLE} THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN GBENEFIT.GB_EngDesc:SCREEN-VALUE = 
                      GBENEFIT.GB_EngDesc + " " + GBOPTION.GB_OptEng
             GBENEFIT.GB_FrnDesc:SCREEN-VALUE = 
                      GBENEFIT.GB_FrnDesc + " " + GBOPTION.GB_OptFrn
             GBENEFIT.GB_ArbDesc:SCREEN-VALUE = 
                      GBENEFIT.GB_ArbDesc + " " + GBOPTION.GB_OptArb.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME GBOPTION.FreeCoverPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GBOPTION.FreeCoverPct MAIN-WIN
ON LEAVE OF GBOPTION.FreeCoverPct IN FRAME CHILD-UPDATE-FRAME /* Contribution in Free Cover Computation */
DO:
   IF LC_Action = "Edit" THEN 
         RUN SetChildFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME GBENEFIT.GB_Accelerator
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GBENEFIT.GB_Accelerator MAIN-WIN
ON VALUE-CHANGED OF GBENEFIT.GB_Accelerator IN FRAME MAIN-FRAME /* Accelerator */
DO:
  {incl\NoChgTB.i} 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GBENEFIT.GB_Catastrophic
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GBENEFIT.GB_Catastrophic MAIN-WIN
ON VALUE-CHANGED OF GBENEFIT.GB_Catastrophic IN FRAME MAIN-FRAME /* Catastrophic Loading */
DO:
  {incl\NoChgTB.i} 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME GBENEFIT.GB_EngDesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GBENEFIT.GB_EngDesc MAIN-WIN
ON ENTRY OF GBENEFIT.GB_EngDesc IN FRAME MAIN-UPDATE-FRAME /* English */
DO:
   APPLY "VALUE-CHANGED" TO GBENEFIT.GB_Prem.
   ASSIGN GBENEFIT.GB_Accelerator:SENSITIVE = (GBENEFIT.GB_Rider <> "") AND
                                              (GBENEFIT.GB_Prem <> "T")
          CB_GeoCode:SENSITIVE = GBENEFIT.GB_Geographic.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GBENEFIT.GB_Geographic
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GBENEFIT.GB_Geographic MAIN-WIN
ON VALUE-CHANGED OF GBENEFIT.GB_Geographic IN FRAME MAIN-UPDATE-FRAME /* Geographic Loading */
DO:
   ASSIGN {&SELF-NAME}.
   IF GBENEFIT.GB_Geographic THEN DO:
      ASSIGN CB_GeoCode:SENSITIVE = yes.
   END.
   ELSE DO:
      ASSIGN GBENEFIT.GB_GeoCode = "0"
             CB_GeoCode:SENSITIVE = no
             CB_GeoCode = "None"
             CB_GeoCode:SCREEN-VALUE = "None".
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME GBENEFIT.GB_Geographic
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GBENEFIT.GB_Geographic MAIN-WIN
ON VALUE-CHANGED OF GBENEFIT.GB_Geographic IN FRAME MAIN-FRAME /* Geographic Loading */
DO:
  {incl\NoChgTB.i} 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME GBENEFIT.GB_Minor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GBENEFIT.GB_Minor MAIN-WIN
ON ENTRY OF GBENEFIT.GB_Minor IN FRAME MAIN-UPDATE-FRAME /* Benefit ID */
DO:
   APPLY "VALUE-CHANGED" TO GBENEFIT.GB_Prem.
   ASSIGN GBENEFIT.GB_Accelerator:SENSITIVE = (GBENEFIT.GB_Rider <> "") AND
                                              (GBENEFIT.GB_Prem <> "T")
          CB_GeoCode:SENSITIVE = GBENEFIT.GB_Geographic.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GBENEFIT.GB_Minor MAIN-WIN
ON LEAVE OF GBENEFIT.GB_Minor IN FRAME MAIN-UPDATE-FRAME /* Benefit ID */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE  MAIN-BUFFER.GB_Minor = {&SELF-NAME}:SCREEN-VALUE
   {incl\TM-MUniq.i}
   ASSIGN {&SELF-NAME}.
   IF NOT ({&SELF-NAME} BEGINS LC_Benefit) THEN DO:
      MESSAGE "Benefit Code must Start with: (" + LC_Benefit + ")"
         VIEW-AS ALERT-BOX ERROR
           IN WINDOW MAIN-WIN.
      RETURN NO-APPLY.
   END.
   &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME GBOPTION.GB_OptEng
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GBOPTION.GB_OptEng MAIN-WIN
ON ENTRY OF GBOPTION.GB_OptEng IN FRAME CHILD-UPDATE-FRAME /* English */
DO:
   IF LC_Action = "Edit" THEN 
         RUN SetChildFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GBOPTION.GB_OptID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GBOPTION.GB_OptID MAIN-WIN
ON ENTRY OF GBOPTION.GB_OptID IN FRAME CHILD-UPDATE-FRAME /* Option */
DO:
   RUN SetChildFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GBOPTION.GB_OptID MAIN-WIN
ON LEAVE OF GBOPTION.GB_OptID IN FRAME CHILD-UPDATE-FRAME /* Option */
DO:
   &SCOPED-DEFINE CHILD-UNIQUE CHILD-BUFFER.GB_Minor = GBENEFIT.GB_Minor AND ~
                               CHILD-BUFFER.GB_OptID = {&SELF-NAME}:SCREEN-VALUE
   {incl\TM-CUniq.i}
   ASSIGN {&SELF-NAME}.
   &UNDEFINE CHILD-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME GBENEFIT.GB_Prem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GBENEFIT.GB_Prem MAIN-WIN
ON VALUE-CHANGED OF GBENEFIT.GB_Prem IN FRAME MAIN-FRAME /* Premium */
DO:
  {incl\NoChgRB.i} 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME GBENEFIT.GB_Prem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GBENEFIT.GB_Prem MAIN-WIN
ON VALUE-CHANGED OF GBENEFIT.GB_Prem IN FRAME MAIN-UPDATE-FRAME /* Premium */
DO:
  ASSIGN {&SELF-NAME}.
  IF {&SELF-NAME} = "T" THEN DO:
     ASSIGN GBENEFIT.Apply_Loading = no
            GBENEFIT.Apply_Loading:SENSITIVE = no
            GBENEFIT.Apply_Loading:SCREEN-VALUE = "no"
            GBENEFIT.GB_Catastrophic = no
            GBENEFIT.GB_Catastrophic:SENSITIVE = no
            GBENEFIT.GB_Catastrophic:SCREEN-VALUE = "no"
            GBENEFIT.GB_Accelerator = no
            GBENEFIT.GB_Accelerator:SENSITIVE = no
            GBENEFIT.GB_Accelerator:SCREEN-VALUE = "no"
            GBENEFIT.GB_Geographic   = no
            GBENEFIT.GB_Geographic:SENSITIVE = no
            GBENEFIT.GB_Geographic:SCREEN-VALUE = "no"
            GBENEFIT.GB_SIBase = "C"
            GBENEFIT.GB_SIBase:SENSITIVE = no
            GBENEFIT.GB_SIBase:SCREEN-VALUE = "C"
            GBENEFIT.GB_GeoCode = "0"
            CB_GeoCode          = "None"
            CB_GeoCode:SCREEN-VALUE = "None"
            CB_GeoCode:SENSITIVE = no
            CB_VolDisc:SENSITIVE = no
            CB_VolDisc:SCREEN-VALUE = ENTRY(1, CB_VolDisc:LIST-ITEMS)
            GBENEFIT.GB_VolDisc = ENTRY(1, LC_VolCodes).
            
  END.
  ELSE DO:
     ASSIGN GBENEFIT.Apply_Loading:SENSITIVE   = yes
            GBENEFIT.GB_Catastrophic:SENSITIVE = yes
            GBENEFIT.GB_Geographic:SENSITIVE   = yes
            GBENEFIT.GB_Accelerator:SENSITIVE  = (GBENEFIT.GB_Rider <> "")
            CB_VolDisc:SENSITIVE               = yes
            GBENEFIT.GB_SIBase:SENSITIVE       = yes.
     GBENEFIT.GB_SIBase:DISABLE("Case Defined").
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GBENEFIT.GB_Rider
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GBENEFIT.GB_Rider MAIN-WIN
ON LEAVE OF GBENEFIT.GB_Rider IN FRAME MAIN-UPDATE-FRAME /* Rider to */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <> "" THEN DO:
      IF {&SELF-NAME} = GBENEFIT.GB_Minor THEN
         {incl\MsgRNA.i "GR0802"}     /* Cannot be Rider to Self */
      IF NOT ({&SELF-NAME} BEGINS LC_Benefit) THEN DO:
         MESSAGE "Rider Code must Start with: (" + LC_Benefit + ")"
            VIEW-AS ALERT-BOX ERROR
              IN WINDOW MAIN-WIN.
         RETURN NO-APPLY.
      END.
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.GB_Minor = {&SELF-NAME} 
                    NO-LOCK NO-ERROR.
      IF NOT AVAILABLE MAIN-BUFFER THEN
         {incl\MsgRNA.i "GR0803"}     /* Benefit not Found */
      ASSIGN LC_Rider:SCREEN-VALUE = MAIN-BUFFER.GB_EngDesc.
      IF MAIN-BUFFER.GB_Rider = GBENEFIT.GB_Minor:SCREEN-VALUE THEN
         {incl\MsgRNA.i "GR0804"}     /* Invalid Recursive Reference */
      ASSIGN GBENEFIT.GB_Accelerator:SENSITIVE = (GBENEFIT.GB_Prem <> "T").
   END.
   ELSE DO:
      ASSIGN LC_Rider:SCREEN-VALUE = ""
             GBENEFIT.GB_Accelerator           = no
             GBENEFIT.GB_Accelerator:SENSITIVE = no.
      DISPLAY GBENEFIT.GB_Accelerator
         WITH FRAME MAIN-UPDATE-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME GBENEFIT.GB_SIBase
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GBENEFIT.GB_SIBase MAIN-WIN
ON VALUE-CHANGED OF GBENEFIT.GB_SIBase IN FRAME MAIN-FRAME /* SI Base */
DO:
  {incl\NoChgRB.i} 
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
   ASSIGN CB_Benefits:INNER-LINES = 8
          GBENEFIT.GB_EngDesc:LABEL IN BROWSE MAIN-BRW = CB_Benefits + " Benefits".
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
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF NOT AVAILABLE {&MAIN-TABLE} THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN GBENEFIT.GB_FrnDesc:SCREEN-VALUE = ""
             GBENEFIT.GB_MaxAge:SCREEN-VALUE = ""
             GBENEFIT.GB_MaxSI:SCREEN-VALUE = ""
             GBENEFIT.GB_Rider:SCREEN-VALUE = ""
             LC_Rider0:SCREEN-VALUE = "".
      HIDE GBENEFIT.Apply_Loading GBENEFIT.GB_Accelerator 
           GBENEFIT.GB_Catastrophic GBENEFIT.GB_Geographic.
   END.
   ELSE DO:
      ASSIGN GBOPTION.GB_OptEng:LABEL IN BROWSE CHILD-BRW = 
                     GBENEFIT.GB_EngDesc + " Option"
             CHILD-BRW:TOOLTIP = GBENEFIT.GB_EngDesc + " Benefit Options"
             CHILD-BRW:HELP    = CHILD-BRW:TOOLTIP.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME SEL-Covers
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Covers MAIN-WIN
ON HELP OF SEL-Covers IN FRAME CHILD-UPDATE-FRAME
DO:
   ASSIGN LC_Work = "".
   RUN help\CoverSel.w (False, INPUT-OUTPUT LC_WORK).
   ASSIGN GBOPTION.CoverList = LC_WORK
          SEL-Covers:LIST-ITEMS = LC_Work
          SEL-Covers = ENTRY(1,LC_Work).
   DISPLAY {&SELF-NAME}
      WITH FRAME CHILD-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
ASSIGN CB_Benefits:LIST-ITEMS = LC_BnfList
       CB_Benefits = ENTRY(1, LC_BnfList)
       LC_Benefit  = ENTRY(1, LC_BnfCodes)
       LC_BenDesc  = ENTRY(1, LC_BnfList)
       LC_BenDesc1 = LC_BenDesc
       CB_VolDisc:LIST-ITEMS IN FRAME MAIN-UPDATE-FRAME = LC_VolList
       CB_GeoCode:LIST-ITEMS IN FRAME MAIN-UPDATE-FRAME = LC_GeoList.

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\re\gbenefit.msc}             /* MAIN  Table SPECIAL Code - Void file */
{insur\re\GBOPTION.csc}              /* CHILD Table SPECIAL Code - Void file */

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
  DISPLAY SEL-Covers LC_BenDesc1 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE GBENEFIT THEN 
    DISPLAY GBENEFIT.GB_Minor GBENEFIT.GB_EngDesc 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE GBOPTION THEN 
    DISPLAY GBOPTION.QXType GBOPTION.GB_OptID GBOPTION.GB_OptEng 
          GBOPTION.GB_OptFrn GBOPTION.GB_OptArb GBOPTION.GB_NbrWeeks 
          GBOPTION.DedWeeks GBOPTION.FreeCoverPct 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE SEL-Covers GBOPTION.QXType GBOPTION.GB_OptID GBOPTION.GB_OptEng 
         GBOPTION.GB_OptFrn GBOPTION.GB_OptArb GBOPTION.GB_NbrWeeks 
         GBOPTION.DedWeeks B_OK_CHILD B_Cancel_CHILD BN_First_Child 
         BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
         GBOPTION.FreeCoverPct 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  DISPLAY CB_Benefits LC_Rider0 ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE GBENEFIT THEN 
    DISPLAY GBENEFIT.GB_EngDesc GBENEFIT.GB_FrnDesc GBENEFIT.GB_ArbDesc 
          GBENEFIT.GB_MaxAge GBENEFIT.GB_MaxSI GBENEFIT.GB_Prem 
          GBENEFIT.GB_Rider GBENEFIT.GB_Accelerator GBENEFIT.GB_Geographic 
          GBENEFIT.GB_SIBase GBENEFIT.GB_Catastrophic GBENEFIT.Apply_Loading 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         CB_Benefits MAIN-BRW CHILD-BRW GBENEFIT.GB_Prem 
         GBENEFIT.GB_Accelerator GBENEFIT.GB_Geographic GBENEFIT.GB_SIBase 
         GBENEFIT.GB_Catastrophic GBENEFIT.Apply_Loading 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_BenDesc LC_Rider CB_GeoCode CB_VolDisc 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE GBENEFIT THEN 
    DISPLAY GBENEFIT.GB_Minor GBENEFIT.GB_EngDesc GBENEFIT.GB_FrnDesc 
          GBENEFIT.GB_ArbDesc GBENEFIT.GB_MaxAge GBENEFIT.GB_MaxSI 
          GBENEFIT.GB_Rider GBENEFIT.GB_Prem GBENEFIT.GB_SIBase 
          GBENEFIT.GB_Accelerator GBENEFIT.GB_Catastrophic 
          GBENEFIT.GB_Geographic GBENEFIT.Apply_Loading 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE GBENEFIT.GB_Minor GBENEFIT.GB_EngDesc GBENEFIT.GB_FrnDesc 
         GBENEFIT.GB_ArbDesc GBENEFIT.GB_MaxAge GBENEFIT.GB_MaxSI 
         GBENEFIT.GB_Rider GBENEFIT.GB_Prem GBENEFIT.GB_SIBase 
         GBENEFIT.GB_Accelerator GBENEFIT.GB_Catastrophic 
         GBENEFIT.GB_Geographic CB_GeoCode GBENEFIT.Apply_Loading CB_VolDisc 
         B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main 
         BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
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

 &SCOPED-DEFINE MAIN-OTHER-INDEXES        incl\void.i
&IF DEFINED(CHILD-TABLE) > 0 &THEN
 &SCOPED-DEFINE CHILD-OTHER-INDEXES       incl\void.i
&ENDIF

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
&IF DEFINED(CHILD-TABLE) > 0 &THEN
 &UNDEFINE CHILD-OTHER-INDEXES
&ENDIF

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetChildFrame MAIN-WIN 
PROCEDURE SetChildFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME CHILD-UPDATE-FRAME:
   IF GBENEFIT.GB_Prem = "Q" THEN DO:
      ENABLE GBOPTION.QXType GBOPTION.FreeCoverPct.
   END.
   ELSE DO:
      ASSIGN GBOPTION.FreeCoverPct = 0
             GBOPTION.QXType = "".
      DISABLE GBOPTION.QXType GBOPTION.FreeCoverPct.
   END.

   IF GBENEFIT.GB_SIBase = "S" THEN DO:
      ASSIGN GBOPTION.GB_NbrWeeks = (IF LC_Action = "Add" 
                                        THEN 52 ELSE GBOPTION.GB_NbrWeeks).
      ENABLE  GBOPTION.GB_NbrWeeks GBOPTION.DedWeeks.
   END.
   ELSE DO:
      ASSIGN GBOPTION.GB_NbrWeeks = 0
             GBOPTION.DedWeeks    = 0.
      DISABLE GBOPTION.GB_NbrWeeks GBOPTION.DedWeeks.
   END.
   DISPLAY GBOPTION.FreeCoverPct GBOPTION.GB_NbrWeeks GBOPTION.DedWeeks.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* -------------------------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
  Parameters: <none>
       Notes: In case you wish to add a new Button then insert the
              following lines:

              IF (LC_FOCUS = "M" AND
                  MAIN-BRW:NUM-ITERATIONS  IN FRAME MAIN-FRAME > 0) OR
                 (LC_FOCUS = "C" AND 
                  CHILD-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) THEN
                 ASSIGN B_xxxx:SENSITIVE = yes AND 
                                           (ENTRY(Pos,B_xxxx:PRIVATE-DATA) = "1")
                        B_yyyy:SENSITIVE = yes AND 
                                           (ENTRY(Pos,B_yyyy:PRIVATE-DATA) = "1")
                        etc... .
              ELSE
                 ASSIGN B_xxxx:SENSITIVE = no
                        B_yyyy:SENSITIVE = no
                        etc... .

              where B_xxxx and B_yyyy are new Button Names that will be SENSITIVE
              if the relative Browse contains any record, otherwise it will not.
--------------------------------------------------------------------------------*/

  {incl\TM-IPUBt.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


