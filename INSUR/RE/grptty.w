&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  insur\re\grptty.w
      PURPOSE:  Group R/Insurance Treaty
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

&SCOPED-DEFINE DEATH-TABLE      1
&SCOPED-DEFINE PTD-TABLE        2
&SCOPED-DEFINE DREAD-TABLE      3
&SCOPED-DEFINE LTD-TABLE        4
&SCOPED-DEFINE LOL-TABLE        5

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */


&SCOPED-DEFINE MODULE           GRPTTY
&SCOPED-DEFINE SUB-MODULE       GTTYRATE
&SCOPED-DEFINE MAIN-TABLE       GRPTTY
&SCOPED-DEFINE MAIN-KEY         GRPTTY.GT_Year
&SCOPED-DEFINE MAIN-LOG         STRING(GRPTTY.GT_Year,"9999")
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     LC_AccDrdTable LC_DeathTable LC_DrdTable
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-DESC           GRPTTY.GT_Desc
&SCOPED-DEFINE M-NXT-P          GRPTTY.GT_Desc
&SCOPED-DEFINE M-DEL-MSG        "Treaty: " + STRING(GRPTTY.GT_Year,"9999") SKIP ~
                                "Proceed with DELETE"
/* &SCOPED-DEFINE BUTTONS-2     */
/* &SCOPED-DEFINE BUT2-LIST     */

&SCOPED-DEFINE CHILD-TABLE      GTTYRATE
/*&SCOPED-DEFINE CHILD-RELKEY     */
&SCOPED-DEFINE CHILD-KEY        GTTYRATE.GB_Minor
&SCOPED-DEFINE CHILD-KEY1       GTTYRATE.GB_OptID
&SCOPED-DEFINE CHILD-LOG        "TTY: "+ STRING(GRPTTY.GT_Year,"9999") + "/" + GTTYRATE.GB_Minor + "." + GTTYRATE.GB_OptID
&SCOPED-DEFINE CHILD-WHERE      WHERE GTTYRATE.GT_Year = GRPTTY.GT_Year NO-LOCK, ~
      EACH GBENEFIT OF GTTYRATE NO-LOCK, EACH GBOPTION OF GTTYRATE
&SCOPED-DEFINE CHILD-WHERE-DEL  WHERE GTTYRATE.GT_Year = GRPTTY.GT_Year 
&SCOPED-DEFINE CHILD-By-1       
&SCOPED-DEFINE CHILD-By-2       
&SCOPED-DEFINE CHILD-ADD-ONE    False
&SCOPED-DEFINE BUTTONS-3        
&SCOPED-DEFINE CKL              {&CHILD-KEY} {&CHILD-KEY1}
&SCOPED-DEFINE CHILD-DISPLAY    LC_Benefit LC_Option LC_Type GRPTTY.GT_Desc

&SCOPED-DEFINE ACK              GTTYRATE.GT_Year = {&MAIN-KEY}
&SCOPED-DEFINE C-DEL-MSG        "TTY: "+ STRING(GRPTTY.GT_Year,"9999") SKIP(1) ~
                                " Benefit: " + {&CHILD-KEY} + "." + {&CHILD-KEY1} SKIP(1)~
      "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      True
&SCOPED-DEFINE CKOFF            {&CHILD-KEY}:SENSITIVE = no {&CHILD-KEY1}:SENSITIVE = no
&SCOPED-DEFINE C-NXT-P          GTTYRATE.RI_Bord_Rate
/*&SCOPED-DEFINE MAIN-VALIDATE     */
&SCOPED-DEFINE MANDATORY-LIST   Dth_Qx FCvr_MinLives GT_Desc GT_Year UR_Grill GB_Minor GB_OptID
/* &SCOPED-DEFINE CALCULATOR-LIST  */
/* &SCOPED-DEFINE CALENDAR-LIST    */
/* &SCOPED-DEFINE CAPS-LIST        GRPTTY.DrdAcl_Qx, GRPTTY.Drd_Qx, GRPTTY.Dth_Qx, GRPTTY.LOL_Qx, GRPTTY.LTD_Qx */
/* &SCOPED-DEFINE RETURN-LIST      */


/* PARAMETERS DEFINITIONS:                                              */

{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = ",1"
       LI_ORD_CHILD          = 0                       /* Disabled      */
       LC_ORDLST_CHILD       = ",1".

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR LC_TblList  AS CHAR NO-UNDO.
DEF VAR LC_TblCodes AS CHAR NO-UNDO.
DEF VAR LC_VolTbl   AS CHAR NO-UNDO.
DEF VAR LI_DelKey   LIKE GRPTTY.GT_YEAR NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LL_Update   AS LOG  NO-UNDO.

ASSIGN LC_TblList = ""
       LC_TblCodes = "".
FOR EACH CODES WHERE CODES.Tbl_Name = "_GRP-VOLDISC" NO-LOCK:
    ASSIGN LC_TblCodes = LC_TblCodes + "," + CODES.Code
           LC_TblList  = LC_TblList  + "," + CODES.Eng_Full.
END.
ASSIGN LC_TblCodes = SUBSTR(LC_TblCodes,2)
       LC_TblList  = SUBSTR(LC_TblList,2).

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GTTYRATE GBENEFIT GBOPTION GVOLDISC GEOGADJR ~
CODES GRPTTY

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW ~
(GTTYRATE.GB_Minor +  "."  + GTTYRATE.GB_OptID) ~
(IF (GBENEFIT.GB_Rider =  "" ) THEN ("") ELSE (" (" + GBENEFIT.GB_Rider + ") ")) + (GBENEFIT.GB_EngDesc +  " "  + GBOPTION.GB_OptEng) ~
IF (GBENEFIT.GB_Prem = "C") THEN ("Rate/mil") ELSE ( IF (GBENEFIT.GB_Prem = "Q") THEN "Loading" ELSE "Loading") ~
GTTYRATE.FemaleLoading GTTYRATE.GB_Rates[1] GTTYRATE.GB_Rates[2] ~
GTTYRATE.GB_Rates[3] GTTYRATE.GB_Rates[4] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW GTTYRATE.FemaleLoading ~
GTTYRATE.GB_Rates[1] GTTYRATE.GB_Rates[2] GTTYRATE.GB_Rates[3] ~
GTTYRATE.GB_Rates[4] 
&Scoped-define FIELD-PAIRS-IN-QUERY-CHILD-BRW~
 ~{&FP1}FemaleLoading ~{&FP2}FemaleLoading ~{&FP3}~
 ~{&FP1}GB_Rates[1] ~{&FP2}GB_Rates[1] ~{&FP3}~
 ~{&FP1}GB_Rates[2] ~{&FP2}GB_Rates[2] ~{&FP3}~
 ~{&FP1}GB_Rates[3] ~{&FP2}GB_Rates[3] ~{&FP3}~
 ~{&FP1}GB_Rates[4] ~{&FP2}GB_Rates[4] ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-CHILD-BRW GTTYRATE
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-CHILD-BRW GTTYRATE
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH GTTYRATE ~
      WHERE GTTYRATE.GT_Year = GRPTTY.GT_Year NO-LOCK, ~
      EACH GBENEFIT OF GTTYRATE NO-LOCK, ~
      EACH GBOPTION OF GTTYRATE NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW GTTYRATE GBENEFIT GBOPTION
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW GTTYRATE


/* Definitions for BROWSE FREEC-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-FREEC-BRW GVOLDISC.VD_Nbr GVOLDISC.VD_Rate ~
GVOLDISC.Max_FreeCover 
&Scoped-define ENABLED-FIELDS-IN-QUERY-FREEC-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-FREEC-BRW
&Scoped-define OPEN-QUERY-FREEC-BRW OPEN QUERY FREEC-BRW FOR EACH GVOLDISC ~
      WHERE GVOLDISC.GT_Year = GRPTTY.GT_Year ~
 AND GVOLDISC.VD_Table = "FC" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-FREEC-BRW GVOLDISC
&Scoped-define FIRST-TABLE-IN-QUERY-FREEC-BRW GVOLDISC


/* Definitions for BROWSE GEOG-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-GEOG-BRW CODES.Eng_Full ~
GEOGADJR.GA_Loading[1] GEOGADJR.GA_Loading[2] GEOGADJR.GA_Loading[6] ~
GEOGADJR.GA_Loading[7] GEOGADJR.GA_Loading[3] GEOGADJR.GA_Loading[4] ~
GEOGADJR.GA_Loading[5] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-GEOG-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-GEOG-BRW
&Scoped-define OPEN-QUERY-GEOG-BRW OPEN QUERY GEOG-BRW FOR EACH GEOGADJR ~
      WHERE GEOGADJR.GT_Year = GRPTTY.GT_Year NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "_COUNTRIES" ~
  AND CODES.Code = GEOGADJR.GA_Country NO-LOCK.
&Scoped-define TABLES-IN-QUERY-GEOG-BRW GEOGADJR CODES
&Scoped-define FIRST-TABLE-IN-QUERY-GEOG-BRW GEOGADJR


/* Definitions for BROWSE GUAR-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-GUAR-BRW GVOLDISC.VD_Nbr GVOLDISC.VD_Rate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-GUAR-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-GUAR-BRW
&Scoped-define OPEN-QUERY-GUAR-BRW OPEN QUERY GUAR-BRW FOR EACH GVOLDISC ~
      WHERE GVOLDISC.GT_Year = GRPTTY.GT_Year ~
 AND GVOLDISC.VD_Table = "GR" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-GUAR-BRW GVOLDISC
&Scoped-define FIRST-TABLE-IN-QUERY-GUAR-BRW GVOLDISC


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW GRPTTY.GT_Year GRPTTY.GT_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH GRPTTY NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW GRPTTY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW GRPTTY


/* Definitions for BROWSE VOLD-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-VOLD-BRW GVOLDISC.VD_Nbr GVOLDISC.VD_Rate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-VOLD-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-VOLD-BRW
&Scoped-define OPEN-QUERY-VOLD-BRW OPEN QUERY VOLD-BRW FOR EACH GVOLDISC ~
      WHERE GVOLDISC.GT_Year = GRPTTY.GT_Year ~
 AND GVOLDISC.VD_Table = LC_VolTbl NO-LOCK.
&Scoped-define TABLES-IN-QUERY-VOLD-BRW GVOLDISC
&Scoped-define FIRST-TABLE-IN-QUERY-VOLD-BRW GVOLDISC


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS GTTYRATE.GB_Minor GTTYRATE.GB_OptID ~
GTTYRATE.GB_Rates[1] GTTYRATE.GB_Rates[2] GTTYRATE.GB_Rates[3] ~
GTTYRATE.GB_Rates[4] GTTYRATE.FemaleLoading 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}GB_Minor ~{&FP2}GB_Minor ~{&FP3}~
 ~{&FP1}GB_OptID ~{&FP2}GB_OptID ~{&FP3}~
 ~{&FP1}GB_Rates[1] ~{&FP2}GB_Rates[1] ~{&FP3}~
 ~{&FP1}GB_Rates[2] ~{&FP2}GB_Rates[2] ~{&FP3}~
 ~{&FP1}GB_Rates[3] ~{&FP2}GB_Rates[3] ~{&FP3}~
 ~{&FP1}GB_Rates[4] ~{&FP2}GB_Rates[4] ~{&FP3}~
 ~{&FP1}FemaleLoading ~{&FP2}FemaleLoading ~{&FP3}
&Scoped-define ENABLED-TABLES GTTYRATE
&Scoped-define FIRST-ENABLED-TABLE GTTYRATE
&Scoped-Define ENABLED-OBJECTS B_OK_CHILD B_Cancel_CHILD BN_First_Child ~
BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
&Scoped-Define DISPLAYED-FIELDS GRPTTY.GT_Year GRPTTY.GT_Desc ~
GTTYRATE.GB_Minor GTTYRATE.GB_OptID GTTYRATE.GB_Rates[1] ~
GTTYRATE.GB_Rates[2] GTTYRATE.GB_Rates[3] GTTYRATE.GB_Rates[4] ~
GTTYRATE.FemaleLoading 
&Scoped-Define DISPLAYED-OBJECTS LC_Benefit LC_Option LC_Type 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 GRPTTY.GT_Desc 
&Scoped-define List-2 GRPTTY.GT_Desc GRPTTY.Dth_Qx GRPTTY.DrdAcl_Qx ~
GRPTTY.Drd_Qx GRPTTY.Guar_NRisks GRPTTY.FCvr_MinLives 
&Scoped-define List-3 GTTYRATE.GB_Rates[1] GTTYRATE.GB_Rates[2] ~
GTTYRATE.GB_Rates[3] GTTYRATE.GB_Rates[4] GTTYRATE.FemaleLoading 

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

DEFINE VARIABLE LC_Benefit AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 52.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Option AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 52.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Type AS CHARACTER FORMAT "X(10)":U 
     VIEW-AS FILL-IN 
     SIZE 14.8 BY 1.05 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 78.2 BY 1.86.

DEFINE RECTANGLE RECT-26
     EDGE-PIXELS 1 GRAPHIC-EDGE  NO-FILL 
     SIZE 68.4 BY 3.76.

DEFINE RECTANGLE RECT-27
     EDGE-PIXELS 1 GRAPHIC-EDGE  NO-FILL 
     SIZE .2 BY 3.71.

DEFINE RECTANGLE RECT-28
     EDGE-PIXELS 1 GRAPHIC-EDGE  NO-FILL 
     SIZE .2 BY 3.71.

DEFINE RECTANGLE RECT-29
     EDGE-PIXELS 1 GRAPHIC-EDGE  NO-FILL 
     SIZE .2 BY 3.71.

DEFINE RECTANGLE RECT-30
     EDGE-PIXELS 1 GRAPHIC-EDGE  NO-FILL 
     SIZE .2 BY 3.71.

DEFINE RECTANGLE RECT-31
     EDGE-PIXELS 1 GRAPHIC-EDGE  NO-FILL 
     SIZE 68.4 BY .05.

DEFINE BUTTON Bn_Discount 
     LABEL "&Discount Rates":L 
     SIZE 24.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Duplicate 
     IMAGE-UP FILE "icons\copy_u":U
     IMAGE-DOWN FILE "icons\copy_d":U
     IMAGE-INSENSITIVE FILE "icons\copy_h":U
     LABEL "Duplicate Treaty":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON Bn_FCover 
     LABEL "&Free Cover":L 
     SIZE 33.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_GeoAdj 
     LABEL "&Geographic Loading":L 
     SIZE 21 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_GRates 
     LABEL "&Loading":L 
     SIZE 19.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_UWReq 
     LABEL "&U/w Requirements":L 
     SIZE 21 BY 1.14
     FONT 4.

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

DEFINE VARIABLE CB_VolTbl AS CHARACTER FORMAT "X(20)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 25 BY 1 TOOLTIP "Volume Discount Options"
     FGCOLOR 9 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_Current AS CHARACTER FORMAT "X(20)":U 
     VIEW-AS FILL-IN 
     SIZE 23 BY 1.29 TOOLTIP "Treaty Status"
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 3 BY 1.05
     FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE RECT-36
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE .8 BY 9.14.

DEFINE RECTANGLE RECT-37
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE .8 BY 9.14.

DEFINE RECTANGLE RECT-38
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE .8 BY 9.14.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 139.8 BY 1.86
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

DEFINE VARIABLE LC_AccDrdTable AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 78.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_DeathTable AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 78.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_DrdTable AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 78.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 82.2 BY 1.81.

DEFINE RECTANGLE RECT-90
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 139.8 BY 5.1.

DEFINE RECTANGLE RECT-91
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 2.95.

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
      GTTYRATE, 
      GBENEFIT, 
      GBOPTION SCROLLING.

DEFINE QUERY FREEC-BRW FOR 
      GVOLDISC SCROLLING.

DEFINE QUERY GEOG-BRW FOR 
      GEOGADJR, 
      CODES SCROLLING.

DEFINE QUERY GUAR-BRW FOR 
      GVOLDISC SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      GRPTTY SCROLLING.

DEFINE QUERY VOLD-BRW FOR 
      GVOLDISC SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      (GTTYRATE.GB_Minor +  "."  + GTTYRATE.GB_OptID) COLUMN-LABEL "Benfit" FORMAT "x(5)"
            COLUMN-FGCOLOR 4
      (IF (GBENEFIT.GB_Rider =  "" ) THEN ("") ELSE (" (" + GBENEFIT.GB_Rider + ") ")) + (GBENEFIT.GB_EngDesc +  " "  + GBOPTION.GB_OptEng) COLUMN-LABEL "Group Benefit Description" FORMAT "X(69)"
            COLUMN-FONT 4
      IF (GBENEFIT.GB_Prem = "C") THEN ("Rate/mil") ELSE ( IF (GBENEFIT.GB_Prem = "Q") THEN "Loading" ELSE "Loading") COLUMN-LABEL " T y p e" FORMAT "X(9)"
            COLUMN-FONT 4
      GTTYRATE.FemaleLoading COLUMN-LABEL " Fem x" COLUMN-FGCOLOR 4
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 3
      GTTYRATE.GB_Rates[1] COLUMN-LABEL " Class  1" LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      GTTYRATE.GB_Rates[2] COLUMN-LABEL " Class  2" LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      GTTYRATE.GB_Rates[3] COLUMN-LABEL " Class  3" LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      GTTYRATE.GB_Rates[4] COLUMN-LABEL " Class  4" LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
  ENABLE
      GTTYRATE.FemaleLoading
      GTTYRATE.GB_Rates[1]
      GTTYRATE.GB_Rates[2]
      GTTYRATE.GB_Rates[3]
      GTTYRATE.GB_Rates[4]
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 139.8 BY 10.48
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Benefits Rates".

DEFINE BROWSE FREEC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS FREEC-BRW MAIN-WIN _STRUCTURED
  QUERY FREEC-BRW NO-LOCK DISPLAY
      GVOLDISC.VD_Nbr COLUMN-LABEL "#Lives<=" COLUMN-FGCOLOR 4
      GVOLDISC.VD_Rate COLUMN-LABEL "Rate" FORMAT ">>9.99%"
      GVOLDISC.Max_FreeCover COLUMN-LABEL "Maximum"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 33.8 BY 6.1
         FGCOLOR 9 FONT 8 TOOLTIP "Free Cover /#Lives".

DEFINE BROWSE GEOG-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS GEOG-BRW MAIN-WIN _STRUCTURED
  QUERY GEOG-BRW NO-LOCK DISPLAY
      CODES.Eng_Full COLUMN-LABEL "Country" FORMAT "X(16)" COLUMN-FGCOLOR 4 COLUMN-FONT 4
      GEOGADJR.GA_Loading[1] COLUMN-LABEL "L i f e"
      GEOGADJR.GA_Loading[2] COLUMN-LABEL "Accid."
      GEOGADJR.GA_Loading[6] COLUMN-LABEL "Health"
      GEOGADJR.GA_Loading[7] COLUMN-LABEL "W  a  r"
      GEOGADJR.GA_Loading[3] COLUMN-LABEL "Dread"
      GEOGADJR.GA_Loading[4] COLUMN-LABEL " L T D"
      GEOGADJR.GA_Loading[5] COLUMN-LABEL " L O L"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 42.4 BY 7
         FGCOLOR 2 FONT 8 TOOLTIP "Geographical Adjustment Rates".

DEFINE BROWSE GUAR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS GUAR-BRW MAIN-WIN _STRUCTURED
  QUERY GUAR-BRW NO-LOCK DISPLAY
      GVOLDISC.VD_Nbr COLUMN-LABEL "#Yrs" FORMAT ">9" COLUMN-FGCOLOR 4
      GVOLDISC.VD_Rate COLUMN-LABEL "Loading" FORMAT ">9.99%"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 19.6 BY 5.24
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Rates Guarantee Loading".

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      GRPTTY.GT_Year COLUMN-FGCOLOR 4
      GRPTTY.GT_Desc FORMAT "X(50)" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 62.8 BY 7.86
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Group R/I Treaties".

DEFINE BROWSE VOLD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS VOLD-BRW MAIN-WIN _STRUCTURED
  QUERY VOLD-BRW NO-LOCK DISPLAY
      GVOLDISC.VD_Nbr COLUMN-LABEL "#Lives<=" COLUMN-FGCOLOR 4
      GVOLDISC.VD_Rate
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 25 BY 5.24
         FGCOLOR 5 FONT 8 TOOLTIP "Volume Discount Rates".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     GRPTTY.GT_Year AT ROW 1.14 COL 10 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 7.2 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     GRPTTY.GT_Desc AT ROW 1.14 COL 36 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 102.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     GRPTTY.Dth_Qx AT ROW 3.05 COL 36 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Death" FORMAT "X(10)"
          VIEW-AS FILL-IN 
          SIZE 23 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_DeathTable AT ROW 3.05 COL 59.8 COLON-ALIGNED NO-LABEL
     GRPTTY.DrdAcl_Qx AT ROW 5.24 COL 36 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Accelerator Dread Disease" FORMAT "X(10)"
          VIEW-AS FILL-IN 
          SIZE 23 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_AccDrdTable AT ROW 5.24 COL 59.8 COLON-ALIGNED NO-LABEL
     GRPTTY.Drd_Qx AT ROW 6.33 COL 36 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Additional Dread Disease" FORMAT "X(10)"
          VIEW-AS FILL-IN 
          SIZE 23 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_DrdTable AT ROW 6.33 COL 59.8 COLON-ALIGNED NO-LABEL
     GRPTTY.Guar_NRisks AT ROW 9.33 COL 51 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Rates Guarantee" FORMAT ">,>>9"
          VIEW-AS FILL-IN 
          SIZE 8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     GRPTTY.FCvr_MinLives AT ROW 10.52 COL 51 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Free Cover Computation"
          VIEW-AS FILL-IN 
          SIZE 8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     B_OK_MAIN AT ROW 20.67 COL 3.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 20.67 COL 20 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 20.67 COL 53.8
     BN_Prev_Main AT ROW 20.67 COL 59.8
     BN_Next_Main AT ROW 20.67 COL 65.4
     BN_Last_Main AT ROW 20.67 COL 71
     B_HELP_MAIN AT ROW 20.67 COL 77.6 HELP
          "Help"
     " Rates Tables for" VIEW-AS TEXT
          SIZE 17 BY .67 AT ROW 2.43 COL 3.8
          FONT 4
     RECT-90 AT ROW 2.71 COL 1.8
     " Minimum Nbr of Lives for" VIEW-AS TEXT
          SIZE 25.2 BY .67 AT ROW 8.62 COL 3.8
          FONT 4
     RECT-91 AT ROW 8.95 COL 1.8
     RECT-1 AT ROW 20.43 COL 2.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 141.8 BY 22.43
         FONT 8
         TITLE "Group Insurance Treaty":L.

DEFINE FRAME CHILD-UPDATE-FRAME
     GRPTTY.GT_Year AT ROW 1.24 COL 12.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 7.2 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     GRPTTY.GT_Desc AT ROW 1.24 COL 21.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 52.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     GTTYRATE.GB_Minor AT ROW 2.81 COL 12.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 7 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LC_Benefit AT ROW 2.81 COL 21.6 COLON-ALIGNED NO-LABEL
     GTTYRATE.GB_OptID AT ROW 4.05 COL 12.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 7 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LC_Option AT ROW 4.05 COL 21.6 COLON-ALIGNED NO-LABEL
     GTTYRATE.RI_Bord_Rate AT ROW 5.52 COL 57.8 COLON-ALIGNED
          LABEL "Report Rate on R/I Bordereau Column"
          VIEW-AS FILL-IN 
          SIZE 6.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_Type AT ROW 8.95 COL 10 COLON-ALIGNED NO-LABEL
     GTTYRATE.GB_Rates[1] AT ROW 8.95 COL 27.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 10.6 BY 1.05
          FGCOLOR 1 
     GTTYRATE.GB_Rates[2] AT ROW 8.95 COL 40.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 10.6 BY 1.05
          FGCOLOR 1 
     GTTYRATE.GB_Rates[3] AT ROW 8.95 COL 52.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 10.6 BY 1.05
          FGCOLOR 1 
     GTTYRATE.GB_Rates[4] AT ROW 8.95 COL 65.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 10.6 BY 1.05
          FGCOLOR 1 
     GTTYRATE.FemaleLoading AT ROW 11 COL 36 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.1
          BGCOLOR 15 FGCOLOR 1 
     B_OK_CHILD AT ROW 13.43 COL 4.4 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 13.43 COL 21.8 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 13.43 COL 49.8
     BN_Prev_Child AT ROW 13.43 COL 55.4
     BN_Next_Child AT ROW 13.43 COL 61
     BN_Last_Child AT ROW 13.43 COL 66.6
     B_HELP_CHILD AT ROW 13.43 COL 72.6 HELP
          "Help"
     RECT-26 AT ROW 6.81 COL 10.8
     RECT-30 AT ROW 6.81 COL 27.6
     RECT-27 AT ROW 6.81 COL 41.4
     RECT-28 AT ROW 6.81 COL 53.6
     RECT-29 AT ROW 6.81 COL 66.6
     "1" VIEW-AS TEXT
          SIZE 3.4 BY 1.14 AT ROW 6.95 COL 33.8
          FGCOLOR 4 FONT 23
     "2" VIEW-AS TEXT
          SIZE 3.4 BY 1.14 AT ROW 6.95 COL 47
          FGCOLOR 4 FONT 23
     "3" VIEW-AS TEXT
          SIZE 3.4 BY 1.14 AT ROW 6.95 COL 59.2
          FGCOLOR 4 FONT 23
     "4" VIEW-AS TEXT
          SIZE 3.4 BY 1.14 AT ROW 6.95 COL 71
          FGCOLOR 4 FONT 23
     "Class" VIEW-AS TEXT
          SIZE 7.8 BY .86 AT ROW 7.1 COL 19
          FONT 23
     RECT-31 AT ROW 8.19 COL 11
     RECT-2 AT ROW 13.14 COL 3
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 141.8 BY 22.43
         FONT 8
         TITLE "Group Insurance Benefit Rates":L.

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
         AT COL 43.8 ROW 4.33
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.29 COL 3.6 HELP
          "View Selected Record"
     B_Add AT ROW 1.29 COL 9.2 HELP
          "Add a New Record"
     B_Edit AT ROW 1.29 COL 14.8 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.29 COL 20.4 HELP
          "Delete Selected Record"
     Bn_Duplicate AT ROW 1.29 COL 26 HELP
          "Create a Duplicate of Selected Treaty"
     B_ORDER AT ROW 1.29 COL 118.6 HELP
          "Set Display Order"
     B_Reports AT ROW 1.29 COL 124.2 HELP
          "Generate Reports"
     B_HELP AT ROW 1.29 COL 129.8 HELP
          "Help"
     Btn_Done AT ROW 1.29 COL 135.4 HELP
          "Exit this Process"
     LC_Current AT ROW 1.33 COL 91.8 NO-LABEL
     GRPTTY.GT_Desc AT ROW 1.48 COL 40 COLON-ALIGNED
          LABEL "Treaty"
          VIEW-AS FILL-IN 
          SIZE 48.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ORDER-FILL AT ROW 1.48 COL 113 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 3.24 COL 2.2 HELP
          "Select Group R/I Treaty"
     Bn_FCover AT ROW 3.24 COL 65.6 HELP
          "Update Free Cover"
     GEOG-BRW AT ROW 4.1 COL 99.4 HELP
          "Geographical Adjustment"
     CB_VolTbl AT ROW 4.62 COL 70.6 COLON-ALIGNED HELP
          "Select Option" NO-LABEL
     GRPTTY.FCvr_MinLives AT ROW 4.67 COL 38.8 COLON-ALIGNED
          LABEL "Minimum #Lives"
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.2 BY 1 TOOLTIP "Free Cover Minimum #Lives"
          BGCOLOR 7 FGCOLOR 14 
     GRPTTY.Guar_NRisks AT ROW 4.67 COL 60.6 COLON-ALIGNED
          LABEL "#Lives"
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.2 BY 1 TOOLTIP "Rates Guarantee Min. #Lives"
          BGCOLOR 7 FGCOLOR 14 
     FREEC-BRW AT ROW 5 COL 65.6 HELP
          "Free Cover per #Lives"
     GUAR-BRW AT ROW 5.86 COL 51.2 HELP
          "Rates Guarantee Loading"
     VOLD-BRW AT ROW 5.86 COL 72.6 HELP
          "Volume Discount Rates"
     Bn_GRates AT ROW 11.24 COL 51.4 HELP
          "Update Rates Guarantee Loading"
     Bn_Discount AT ROW 11.24 COL 73 HELP
          "Update Colume Discount Rates"
     Bn_GeoAdj AT ROW 11.24 COL 99.4 HELP
          "Update Geographic Adjustment Rates"
     Bn_UWReq AT ROW 11.24 COL 120.8 HELP
          "Update U/Writing Requirements /SI Limit"
     CHILD-BRW AT ROW 12.67 COL 2.2 HELP
          "Select Benefit Option"
     TOOLBAR-RECT AT ROW 1.05 COL 2.2
     "" VIEW-AS TEXT
          SIZE 12.4 BY .76 AT ROW 3.24 COL 14.8
          FGCOLOR 4 
     RECT-36 AT ROW 3.24 COL 49.6
     "" VIEW-AS TEXT
          SIZE 18.6 BY .71 AT ROW 3.24 COL 50.8
          FGCOLOR 4 
     RECT-37 AT ROW 3.24 COL 71.4
     "" VIEW-AS TEXT
          SIZE 19.4 BY .71 AT ROW 3.24 COL 72.6
          FGCOLOR 4 
     RECT-38 AT ROW 3.24 COL 98.2
     "" VIEW-AS TEXT
          SIZE 26.6 BY .71 AT ROW 3.24 COL 99.4
          FGCOLOR 4 
     "Benefits" VIEW-AS TEXT
          SIZE 10.4 BY .62 AT ROW 11.95 COL 2.2
          FGCOLOR 0 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 141.8 BY 22.43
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
         TITLE              = "Group Insurance Treaty"
         COLUMN             = 13.8
         ROW                = 2.48
         HEIGHT             = 22.43
         WIDTH              = 141.8
         MAX-HEIGHT         = 22.43
         MAX-WIDTH          = 141.8
         VIRTUAL-HEIGHT     = 22.43
         VIRTUAL-WIDTH      = 141.8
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
                "GTTYRATE-FORM".

/* SETTINGS FOR FILL-IN GTTYRATE.FemaleLoading IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN GTTYRATE.GB_Rates[1] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN GTTYRATE.GB_Rates[2] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN GTTYRATE.GB_Rates[3] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN GTTYRATE.GB_Rates[4] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN GRPTTY.GT_Desc IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GRPTTY.GT_Year IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Benefit IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Option IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Type IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-26 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-27 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-28 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-29 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-30 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-31 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GTTYRATE.RI_Bord_Rate IN FRAME CHILD-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       GTTYRATE.RI_Bord_Rate:HIDDEN IN FRAME CHILD-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW ORDER-FILL MAIN-FRAME */
/* BROWSE-TAB GEOG-BRW TEXT-11 MAIN-FRAME */
/* BROWSE-TAB FREEC-BRW Guar_NRisks MAIN-FRAME */
/* BROWSE-TAB GUAR-BRW FREEC-BRW MAIN-FRAME */
/* BROWSE-TAB VOLD-BRW GUAR-BRW MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW TEXT-12 MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_Discount IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Discount:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_FCover IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_GeoAdj IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_GeoAdj:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_GRates IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_GRates:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_UWReq IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_UWReq:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "GRPTTY-MAIN".

/* SETTINGS FOR COMBO-BOX CB_VolTbl IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       CB_VolTbl:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       CHILD-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME = 2.

/* SETTINGS FOR FILL-IN GRPTTY.FCvr_MinLives IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       GRPTTY.FCvr_MinLives:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BROWSE GEOG-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       GEOG-BRW:HIDDEN  IN FRAME MAIN-FRAME            = TRUE
       GEOG-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME = 1.

/* SETTINGS FOR FILL-IN GRPTTY.GT_Desc IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR BROWSE GUAR-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       GUAR-BRW:HIDDEN  IN FRAME MAIN-FRAME            = TRUE.

/* SETTINGS FOR FILL-IN GRPTTY.Guar_NRisks IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       GRPTTY.Guar_NRisks:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Current IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR RECTANGLE RECT-36 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       RECT-36:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-37 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       RECT-37:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-38 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       RECT-38:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BROWSE VOLD-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       VOLD-BRW:HIDDEN  IN FRAME MAIN-FRAME            = TRUE.

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "GRPTTY-FORM".

/* SETTINGS FOR FILL-IN GRPTTY.DrdAcl_Qx IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN GRPTTY.Drd_Qx IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN GRPTTY.Dth_Qx IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN GRPTTY.FCvr_MinLives IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN GRPTTY.GT_Desc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN GRPTTY.Guar_NRisks IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN LC_AccDrdTable IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_DeathTable IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_DrdTable IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-90 IN FRAME MAIN-UPDATE-FRAME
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
     _TblList          = "ims.GTTYRATE,ims.GBENEFIT OF ims.GTTYRATE,ims.GBOPTION OF ims.GTTYRATE"
     _Options          = "NO-LOCK"
     _Where[1]         = "GTTYRATE.GT_Year = GRPTTY.GT_Year"
     _FldNameList[1]   > "_<CALC>"
"(GTTYRATE.GB_Minor +  "".""  + GTTYRATE.GB_OptID)" "Benfit" "x(5)" ? ? 4 ? ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"(IF (GBENEFIT.GB_Rider =  """" ) THEN ("""") ELSE ("" ("" + GBENEFIT.GB_Rider + "") "")) + (GBENEFIT.GB_EngDesc +  "" ""  + GBOPTION.GB_OptEng)" "Group Benefit Description" "X(69)" ? ? ? 4 ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"IF (GBENEFIT.GB_Prem = ""C"") THEN (""Rate/mil"") ELSE ( IF (GBENEFIT.GB_Prem = ""Q"") THEN ""Loading"" ELSE ""Loading"")" " T y p e" "X(9)" ? ? ? 4 ? ? ? no ?
     _FldNameList[4]   > ims.GTTYRATE.FemaleLoading
"GTTYRATE.FemaleLoading" " Fem x" ? "decimal" ? 4 ? 3 15 ? yes ?
     _FldNameList[5]   > ims.GTTYRATE.GB_Rates[1]
"GTTYRATE.GB_Rates[1]" " Class  1" ? "decimal" ? ? ? 15 1 ? yes ?
     _FldNameList[6]   > ims.GTTYRATE.GB_Rates[2]
"GTTYRATE.GB_Rates[2]" " Class  2" ? "decimal" ? ? ? 15 1 ? yes ?
     _FldNameList[7]   > ims.GTTYRATE.GB_Rates[3]
"GTTYRATE.GB_Rates[3]" " Class  3" ? "decimal" ? ? ? 15 1 ? yes ?
     _FldNameList[8]   > ims.GTTYRATE.GB_Rates[4]
"GTTYRATE.GB_Rates[4]" " Class  4" ? "decimal" ? ? ? 15 1 ? yes ?
     _Query            is NOT OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME CHILD-UPDATE-FRAME
/* Query rebuild information for FRAME CHILD-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME CHILD-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE FREEC-BRW
/* Query rebuild information for BROWSE FREEC-BRW
     _TblList          = "ims.GVOLDISC"
     _Options          = "NO-LOCK"
     _Where[1]         = "GVOLDISC.GT_Year = GRPTTY.GT_Year
 AND GVOLDISC.VD_Table = ""FC"""
     _FldNameList[1]   > ims.GVOLDISC.VD_Nbr
"GVOLDISC.VD_Nbr" "#Lives<=" ? "integer" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.GVOLDISC.VD_Rate
"GVOLDISC.VD_Rate" "Rate" ">>9.99%" "decimal" ? ? ? ? ? ? no ?
     _FldNameList[3]   > ims.GVOLDISC.Max_FreeCover
"GVOLDISC.Max_FreeCover" "Maximum" ? "integer" ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE FREEC-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE GEOG-BRW
/* Query rebuild information for BROWSE GEOG-BRW
     _TblList          = "ims.GEOGADJR,ims.CODES WHERE ims.GEOGADJR ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "GEOGADJR.GT_Year = GRPTTY.GT_Year"
     _JoinCode[2]      = "CODES.Tbl_Name = ""_COUNTRIES""
  AND CODES.Code = GEOGADJR.GA_Country"
     _FldNameList[1]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Country" "X(16)" "character" ? 4 4 ? ? ? no ?
     _FldNameList[2]   > ims.GEOGADJR.GA_Loading[1]
"GEOGADJR.GA_Loading[1]" "L i f e" ? "integer" ? ? ? ? ? ? no ?
     _FldNameList[3]   > ims.GEOGADJR.GA_Loading[2]
"GEOGADJR.GA_Loading[2]" "Accid." ? "integer" ? ? ? ? ? ? no ?
     _FldNameList[4]   > ims.GEOGADJR.GA_Loading[6]
"GEOGADJR.GA_Loading[6]" "Health" ? "integer" ? ? ? ? ? ? no ?
     _FldNameList[5]   > ims.GEOGADJR.GA_Loading[7]
"GEOGADJR.GA_Loading[7]" "W  a  r" ? "integer" ? ? ? ? ? ? no ?
     _FldNameList[6]   > ims.GEOGADJR.GA_Loading[3]
"GEOGADJR.GA_Loading[3]" "Dread" ? "integer" ? ? ? ? ? ? no ?
     _FldNameList[7]   > ims.GEOGADJR.GA_Loading[4]
"GEOGADJR.GA_Loading[4]" " L T D" ? "integer" ? ? ? ? ? ? no ?
     _FldNameList[8]   > ims.GEOGADJR.GA_Loading[5]
"GEOGADJR.GA_Loading[5]" " L O L" ? "integer" ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE GEOG-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE GUAR-BRW
/* Query rebuild information for BROWSE GUAR-BRW
     _TblList          = "ims.GVOLDISC"
     _Options          = "NO-LOCK"
     _Where[1]         = "GVOLDISC.GT_Year = GRPTTY.GT_Year
 AND GVOLDISC.VD_Table = ""GR"""
     _FldNameList[1]   > ims.GVOLDISC.VD_Nbr
"GVOLDISC.VD_Nbr" "#Yrs" ">9" "integer" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.GVOLDISC.VD_Rate
"GVOLDISC.VD_Rate" "Loading" ">9.99%" "decimal" ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE GUAR-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.GRPTTY"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.GRPTTY.GT_Year
"GRPTTY.GT_Year" ? ? "integer" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.GRPTTY.GT_Desc
"GRPTTY.GT_Desc" ? "X(50)" "character" ? ? 4 ? ? ? no ?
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE VOLD-BRW
/* Query rebuild information for BROWSE VOLD-BRW
     _TblList          = "ims.GVOLDISC"
     _Options          = "NO-LOCK"
     _Where[1]         = "GVOLDISC.GT_Year = GRPTTY.GT_Year
 AND GVOLDISC.VD_Table = LC_VolTbl"
     _FldNameList[1]   > ims.GVOLDISC.VD_Nbr
"GVOLDISC.VD_Nbr" "#Lives<=" ? "integer" ? 4 ? ? ? ? no ?
     _FldNameList[2]   = ims.GVOLDISC.VD_Rate
     _Query            is NOT OPENED
*/  /* BROWSE VOLD-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON ENTRY OF FRAME MAIN-FRAME
DO:
   ASSIGN CB_VolTbl:INNER-LINES = 5.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Group Insurance Treaty */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Discount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Discount MAIN-WIN
ON CHOOSE OF Bn_Discount IN FRAME MAIN-FRAME /* Discount Rates */
DO:
    RUN Vol-Disc.
    ASSIGN FRAME MAIN-FRAME:Sensitive = yes
           FRAME MAIN-FRAME:Visible = yes.
    APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Duplicate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Duplicate MAIN-WIN
ON CHOOSE OF Bn_Duplicate IN FRAME MAIN-FRAME /* Duplicate Treaty */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN Duplicate-TTY.
   IF RETURN-VALUE = "" THEN DO:
      RUN Open_Query.
      REPOSITION MAIN-BRW TO RECID MAIN-REC.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_FCover
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_FCover MAIN-WIN
ON CHOOSE OF Bn_FCover IN FRAME MAIN-FRAME /* Free Cover */
DO:
    RUN Free-Cover.
    ASSIGN FRAME MAIN-FRAME:Sensitive = yes
           FRAME MAIN-FRAME:Visible = yes.
    APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_GeoAdj
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_GeoAdj MAIN-WIN
ON CHOOSE OF Bn_GeoAdj IN FRAME MAIN-FRAME /* Geographic Loading */
DO:
    RUN Geog-Adjust.
    APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_GRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_GRates MAIN-WIN
ON CHOOSE OF Bn_GRates IN FRAME MAIN-FRAME /* Loading */
DO:
    RUN Guar-Rates.
    ASSIGN FRAME MAIN-FRAME:Sensitive = yes
           FRAME MAIN-FRAME:Visible = yes.
    APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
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
&Scoped-define SELF-NAME Bn_UWReq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_UWReq MAIN-WIN
ON CHOOSE OF Bn_UWReq IN FRAME MAIN-FRAME /* U/w Requirements */
DO:
    RUN UWReq-Limit.
    APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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


&Scoped-define SELF-NAME CB_VolTbl
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_VolTbl MAIN-WIN
ON VALUE-CHANGED OF CB_VolTbl IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}
          LI_WORK = LOOKUP(CB_VolTbl, LC_TblList)
          LC_WORK = ENTRY(LI_WORK, LC_TblCodes).
   IF LC_WORK <> LC_VolTbl THEN DO:
      ASSIGN LC_VolTbl = LC_Work.
      CLOSE QUERY VOLD-BRW.
      OPEN QUERY VOLD-BRW
             FOR EACH GVOLDISC
                      WHERE GVOLDISC.GT_Year = GRPTTY.GT_Year
                        AND GVOLDISC.VD_Table = LC_VolTbl NO-LOCK.
   END.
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
ON VALUE-CHANGED OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-ChVCh.i}
   IF AVAILABLE {&CHILD-TABLE} THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN B_Add:SENSITIVE = GL_Develop
             B_Delete:SENSITIVE = GL_Develop 
             B_Edit:SENSITIVE = GL_Develop
             LC_Benefit = GBENEFIT.GB_EngDesc +  " "  + GBOPTION.GB_OptEng
             LC_Type    = (IF GBENEFIT.GB_Prem <> "C" 
                              THEN "Loading" ELSE "Rate/1000").
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME GRPTTY.DrdAcl_Qx
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPTTY.DrdAcl_Qx MAIN-WIN
ON HELP OF GRPTTY.DrdAcl_Qx IN FRAME MAIN-UPDATE-FRAME /* Accelerator Dread Disease */
DO:
   &SCOPED-DEFINE DESC-FIELD   LC_AccDrdTable
   &SCOPED-DEFINE DISPLAY-MSG  no
   {incl\FldHelp.i "help\qxrates.w ("3", False, OUTPUT LC_RETURN)"}
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPTTY.DrdAcl_Qx MAIN-WIN
ON LEAVE OF GRPTTY.DrdAcl_Qx IN FRAME MAIN-UPDATE-FRAME /* Accelerator Dread Disease */
DO:
  &SCOPED-DEFINE DESC-FIELD   LC_AccDrdTable
  &SCOPED-DEFINE DISPLAY-MSG  no
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "" THEN DO:
      ASSIGN LC_AccDrdTable = "Not Applicable"
             LC_AccDrdTable:SCREEN-VALUE = "Not Applicable".
      RETURN.
   END.
   {incl\IFHelpGo.i}
   RUN lib\GetQxTbl.p ("3", {&SELF-NAME}, {&DISPLAY-MSG},
                       OUTPUT {&DESC-FIELD}).
   {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GRPTTY.Drd_Qx
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPTTY.Drd_Qx MAIN-WIN
ON HELP OF GRPTTY.Drd_Qx IN FRAME MAIN-UPDATE-FRAME /* Additional Dread Disease */
DO:
   &SCOPED-DEFINE DESC-FIELD   LC_DrdTable
   &SCOPED-DEFINE DISPLAY-MSG  no
   {incl\FldHelp.i "help\qxrates.w ("3", False, OUTPUT LC_RETURN)"}
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPTTY.Drd_Qx MAIN-WIN
ON LEAVE OF GRPTTY.Drd_Qx IN FRAME MAIN-UPDATE-FRAME /* Additional Dread Disease */
DO:
  &SCOPED-DEFINE DESC-FIELD   LC_DrdTable
  &SCOPED-DEFINE DISPLAY-MSG  no
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "" THEN DO:
      ASSIGN LC_DrdTable = "Not Applicable"
             LC_DrdTable:SCREEN-VALUE = "Not Applicable".
      RETURN.
   END.
   {incl\IFHelpGo.i}
   RUN lib\GetQxTbl.p ("3", {&SELF-NAME}, {&DISPLAY-MSG},
                       OUTPUT {&DESC-FIELD}).
   {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GRPTTY.Dth_Qx
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPTTY.Dth_Qx MAIN-WIN
ON HELP OF GRPTTY.Dth_Qx IN FRAME MAIN-UPDATE-FRAME /* Death */
DO:
   &SCOPED-DEFINE DESC-FIELD   LC_DeathTable
   &SCOPED-DEFINE DISPLAY-MSG  no
   {incl\FldHelp.i "help\qxrates.w ("1", False, OUTPUT LC_RETURN)"}
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPTTY.Dth_Qx MAIN-WIN
ON LEAVE OF GRPTTY.Dth_Qx IN FRAME MAIN-UPDATE-FRAME /* Death */
DO:
  &SCOPED-DEFINE DESC-FIELD   LC_DeathTable
  &SCOPED-DEFINE DISPLAY-MSG  no
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "" THEN DO:
      ASSIGN LC_DeathTable = ""
             LC_DeathTable:SCREEN-VALUE = "Death Rate Table is Mandatory".
      RETURN NO-APPLY.
   END.
   {incl\IFHelpGo.i}
   RUN lib\GetQxTbl.p ("1", {&SELF-NAME}, {&DISPLAY-MSG},
                       OUTPUT {&DESC-FIELD}).
   {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME FREEC-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME FREEC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FREEC-BRW MAIN-WIN
ON ENTRY OF FREEC-BRW IN FRAME MAIN-FRAME
DO:
   RUN Disable-Buttons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME GTTYRATE.GB_Minor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GTTYRATE.GB_Minor MAIN-WIN
ON LEAVE OF GTTYRATE.GB_Minor IN FRAME CHILD-UPDATE-FRAME /* Benefit ID */
DO:
   &SCOPED-DEFINE DESC-FIELD   LC_Benefit
   &SCOPED-DEFINE DISPLAY-MSG  yes
    ASSIGN {&SELF-NAME}.
    {incl\IFHelpGo.i}
    RUN lib\GetGBnf.p({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
    {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
    IF RETURN-VALUE = "ERROR" THEN DO:
       APPLY "HELP" TO SELF.
       RETURN NO-APPLY.
    END.
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GTTYRATE.GB_OptID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GTTYRATE.GB_OptID MAIN-WIN
ON LEAVE OF GTTYRATE.GB_OptID IN FRAME CHILD-UPDATE-FRAME /* Option */
DO:
   &SCOPED-DEFINE CHILD-UNIQUE CHILD-BUFFER.GT_Year = {&MAIN-KEY} AND CHILD-BUFFER.GB_Minor = GTTYRATE.GB_Minor:SCREEN-VALUE AND CHILD-BUFFER.GB_OptID = {&SELF-NAME}:SCREEN-VALUE
   &SCOPED-DEFINE DESC-FIELD   LC_Option
   &SCOPED-DEFINE DISPLAY-MSG  yes
    {incl\TM-CUniq.i}
    ASSIGN {&SELF-NAME}.
    {incl\IFHelpGo.i}
    RUN lib\GetGBOpt.p({&CHILD-KEY}, {&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
    {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
    IF RETURN-VALUE = "ERROR" THEN DO:
       APPLY "HELP" TO SELF.
       RETURN NO-APPLY.
    END.
   &UNDEFINE CHILD-UNIQUE
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME GEOG-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME GEOG-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GEOG-BRW MAIN-WIN
ON ENTRY OF GEOG-BRW IN FRAME MAIN-FRAME
DO:
   RUN Disable-Buttons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME GRPTTY.GT_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPTTY.GT_Year MAIN-WIN
ON LEAVE OF GRPTTY.GT_Year IN FRAME MAIN-UPDATE-FRAME /* U/Year */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE   MAIN-BUFFER.GT_Year = INTEGER({&SELF-NAME}:SCREEN-VALUE)
   {incl\TM-MUniq.i}
   &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME GUAR-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME GUAR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GUAR-BRW MAIN-WIN
ON ENTRY OF GUAR-BRW IN FRAME MAIN-FRAME
DO:
   RUN Disable-Buttons.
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
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE GRPTTY THEN DO:
      ASSIGN B_Open:SENSITIVE = GL_Develop
             B_Edit:SENSITIVE = GL_Develop
             CB_VolTbl:SENSITIVE = yes
             Bn_FCover:SENSITIVE = yes
             LI_WORK = YEAR(TODAY) - GRPTTY.GT_Year.
      IF LI_WORK = 0 THEN DO:
         ASSIGN LC_Current = "Current Treaty"
                LL_Update  = (ENTRY(2,B_Edit:PRIVATE-DATA) = "1") OR GL_Develop.
      END.
      ELSE DO:
         LL_Update = (ENTRY(2,B_Edit:PRIVATE-DATA) = "1") OR GL_Develop.
         IF LI_WORK > 0 THEN 
            IF LI_WORK = 1 THEN LC_Current = "Previous Treaty".
                           ELSE LC_Current = "Old Treaty".
         ELSE 
            LC_Current = "Future Treaty".
      END.
      ASSIGN LC_Current:SCREEN-VALUE = LC_Current
             GTTYRATE.FemaleLoading:READ-ONLY IN BROWSE CHILD-BRW = NOT LL_Update
             GTTYRATE.GB_Rates[1]:READ-ONLY IN BROWSE CHILD-BRW = NOT LL_Update
             GTTYRATE.GB_Rates[2]:READ-ONLY IN BROWSE CHILD-BRW = NOT LL_Update
             GTTYRATE.GB_Rates[3]:READ-ONLY IN BROWSE CHILD-BRW = NOT LL_Update
             GTTYRATE.GB_Rates[4]:READ-ONLY IN BROWSE CHILD-BRW = NOT LL_Update.
      OPEN QUERY FREEC-BRW
             FOR EACH GVOLDISC
                         WHERE GVOLDISC.GT_Year = GRPTTY.GT_Year
                           AND GVOLDISC.VD_Table = "FC" NO-LOCK.
      /*
      OPEN QUERY GUAR-BRW
             FOR EACH GVOLDISC
                         WHERE GVOLDISC.GT_Year = GRPTTY.GT_Year
                           AND GVOLDISC.VD_Table = "GR" NO-LOCK.
      OPEN QUERY VOLD-BRW
             FOR EACH GVOLDISC
                         WHERE GVOLDISC.GT_Year = GRPTTY.GT_Year
                           AND GVOLDISC.VD_Table = LC_VolTbl NO-LOCK.
      OPEN QUERY GEOG-BRW
             FOR EACH GEOGADJR
                         WHERE GEOGADJR.GT_Year = GRPTTY.GT_Year NO-LOCK,
                 EACH CODES 
                         WHERE CODES.Tbl_Name = "_COUNTRIES"  
                           AND CODES.Code = GEOGADJR.GA_Country NO-LOCK. 
      */
   END.
   ELSE DO:
      ASSIGN CB_VolTbl:SENSITIVE = no
             Bn_FCover:SENSITIVE = no.
      OPEN QUERY FREEC-BRW
             FOR EACH GVOLDISC
                         WHERE GVOLDISC.GT_Year = ? NO-LOCK.
      /*
      OPEN QUERY GUAR-BRW
             FOR EACH GVOLDISC
                         WHERE GVOLDISC.GT_Year = ? NO-LOCK.
      OPEN QUERY VOLD-BRW
             FOR EACH GVOLDISC
                         WHERE GVOLDISC.GT_Year = ? NO-LOCK.
      OPEN QUERY GEOG-BRW
             FOR EACH GEOGADJR
                         WHERE GEOGADJR.GT_Year = ? NO-LOCK,
                 EACH CODES 
                         WHERE CODES.Tbl_Name = "Nationality"  
                           AND CODES.Code = ? NO-LOCK.
      */
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME VOLD-BRW
&Scoped-define SELF-NAME VOLD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL VOLD-BRW MAIN-WIN
ON ENTRY OF VOLD-BRW IN FRAME MAIN-FRAME
DO:
   RUN Disable-Buttons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
ASSIGN CB_VolTbl:LIST-ITEMS = LC_TblList
       CB_VolTbl = ENTRY(1, LC_TblList)
       LC_VolTbl = ENTRY(1, LC_TblCodes).

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\re\grptty.msc}             /* MAIN  Table SPECIAL Code - Void file */
{insur\re\gttyrate.csc}              /* CHILD Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Disable-Buttons MAIN-WIN 
PROCEDURE Disable-Buttons :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  DO WITH FRAME MAIN-FRAME:
     ASSIGN B_Add:SENSITIVE = no
            B_Delete:SENSITIVE = no
            B_Edit:SENSITIVE = no
            B_Open:SENSITIVE = no.
  END.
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Duplicate-TTY MAIN-WIN 
PROCEDURE Duplicate-TTY :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  RUN Ask-Question IN DQ-LIB1 ("QS0011", OUTPUT LL_WORK).
  IF NOT LL_WORK THEN RETURN "ERROR".

  DEF VAR LI_Year     AS INT  FORMAT "9999" NO-UNDO.
  DEF VAR LI_NewYear  AS INT  FORMAT "9999" NO-UNDO.
  DEF VAR LC_Year     AS CHAR FORMAT "9999" NO-UNDO.
  DEF VAR LC_MSG      AS CHAR NO-UNDO.
  DEF VAR LL_ERROR    AS LOG  NO-UNDO.
  
  DEF BUFFER B-GTTYRATE FOR GTTYRATE.
  DEF BUFFER B-GVOLDISC FOR GVOLDISC.
  DEF BUFFER B-GEOGADJR FOR GEOGADJR.
  
  ASSIGN LC_Year     = STRING(GRPTTY.GT_Year,"9999")
         LI_Year     = GRPTTY.GT_Year.

  {incl\wait.i}

  Assign LC_WORK  = "Duplicating Group Treaty: " + LC_Year + " - Please wait...,,"
         LC_MSG   = LC_WORK + "Creating Treaty Record...,"
         LL_ERROR = True.
  RUN lib\Message.p (MAIN-WIN, LC_MSG,
                     24, 2, yes, yes, INPUT-OUTPUT WH_WORK).
  /*** Create NEW RIPATH Record ***/
  MAKE-DUPL:
  DO TRANSACTION 
     ON ERROR  UNDO MAKE-DUPL, LEAVE MAKE-DUPL
     ON ENDKEY UNDO MAKE-DUPL, LEAVE MAKE-DUPL
     ON STOP   UNDO MAKE-DUPL, LEAVE MAKE-DUPL
     ON QUIT   UNDO MAKE-DUPL, LEAVE MAKE-DUPL:

     /*** Creating GRPTTY Record ***/

     FIND FIRST MAIN-BUFFER NO-LOCK NO-ERROR.
     IF NOT AVAILABLE MAIN-BUFFER 
        THEN ASSIGN LI_NewYear = Year(TODAY).
        ELSE ASSIGN LI_NewYear = MAIN-BUFFER.GT_Year + 1.
     CREATE MAIN-BUFFER.
     BUFFER-COPY GRPTTY
              TO MAIN-BUFFER
          ASSIGN MAIN-BUFFER.GT_Year = LI_NewYear
                 MAIN-BUFFER.GT_Desc = "*** DUPLICATE of Treaty: " + LC_Year + " ***".
     MAIN-REC = RECID(GRPTTY).

     /*** Creating ALL GTTYRATE Records OF GRPTTY ***/
     Assign LC_MSG  = LC_WORK + "Creating Benefit Rates...,".
     RUN lib\Message.p (MAIN-WIN, LC_MSG,
                     24, 2, yes, yes, INPUT-OUTPUT WH_WORK).     
     FOR EACH GTTYRATE WHERE GTTYRATE.GT_Year = LI_Year NO-LOCK:
         CREATE B-GTTYRATE.
         BUFFER-COPY GTTYRATE
                  TO B-GTTYRATE
              ASSIGN B-GTTYRATE.GT_Year = LI_NewYear.
     END.

     /*** Creating ALL TREATY Bound Tables ***/
     Assign LC_MSG  = LC_WORK + "Creating Treaty Bound Tables...,".
     RUN lib\Message.p (MAIN-WIN, LC_MSG,
                        24, 2, yes, yes, INPUT-OUTPUT WH_WORK).              
     
     FOR EACH GVOLDISC WHERE GVOLDISC.GT_Year = LI_Year NO-LOCK:
         CREATE B-GVOLDISC.
         BUFFER-COPY GVOLDISC
                  TO B-GVOLDISC
              ASSIGN B-GVOLDISC.GT_Year = LI_NewYear.
     END.
     
     FOR EACH GEOGADJR WHERE GEOGADJR.GT_Year = LI_Year NO-LOCK:
         CREATE B-GEOGADJR.
         BUFFER-COPY GEOGADJR
                  TO B-GEOGADJR
              ASSIGN B-GEOGADJR.GT_Year = LI_NewYear.
     END.
     LL_ERROR = False.
  END.
  RUN lib\Message.p (MAIN-WIN, "",
                     24, 2, yes, yes, INPUT-OUTPUT WH_WORK).              
  IF LL_ERROR THEN DO:
     ASSIGN LC_WORK = "FAILED to DUPLICATE Group TTY: " + 
                      STRING(LI_NewYear,"9999") + " From TTY: " + LC_Year.
     RUN SYSLOG IN DQ-LIB1 (LC_WORK).
     MESSAGE LC_WORK
        VIEW-AS ALERT-BOX ERROR
          IN WINDOW ACTIVE-WINDOW.
     RETURN "ERROR".
  END.
  ELSE DO:
     LC_WORK = "Group TTY: " + STRING(LI_NewYear,"9999") + 
                    " DUPLICATED From TTY: " + LC_Year.
     RUN SYSLOG IN DQ-LIB1 (LC_WORK).
     MESSAGE LC_WORK
        VIEW-AS ALERT-BOX INFORMATION
          IN WINDOW ACTIVE-WINDOW.
     RETURN "".
  END.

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
  DISPLAY LC_Benefit LC_Option LC_Type 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE GRPTTY THEN 
    DISPLAY GRPTTY.GT_Year GRPTTY.GT_Desc 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE GTTYRATE THEN 
    DISPLAY GTTYRATE.GB_Minor GTTYRATE.GB_OptID GTTYRATE.GB_Rates[1] 
          GTTYRATE.GB_Rates[2] GTTYRATE.GB_Rates[3] GTTYRATE.GB_Rates[4] 
          GTTYRATE.FemaleLoading 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE GTTYRATE.GB_Minor GTTYRATE.GB_OptID GTTYRATE.GB_Rates[1] 
         GTTYRATE.GB_Rates[2] GTTYRATE.GB_Rates[3] GTTYRATE.GB_Rates[4] 
         GTTYRATE.FemaleLoading B_OK_CHILD B_Cancel_CHILD BN_First_Child 
         BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  DISPLAY LC_Current 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE GRPTTY THEN 
    DISPLAY GRPTTY.GT_Desc 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE TOOLBAR-RECT B_Open B_Add B_Edit B_Delete Bn_Duplicate B_ORDER 
         B_Reports B_HELP Btn_Done MAIN-BRW FREEC-BRW CHILD-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_DeathTable LC_AccDrdTable LC_DrdTable 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE GRPTTY THEN 
    DISPLAY GRPTTY.GT_Year GRPTTY.GT_Desc GRPTTY.Dth_Qx GRPTTY.DrdAcl_Qx 
          GRPTTY.Drd_Qx GRPTTY.Guar_NRisks GRPTTY.FCvr_MinLives 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE GRPTTY.GT_Year GRPTTY.GT_Desc GRPTTY.Dth_Qx GRPTTY.DrdAcl_Qx 
         GRPTTY.Drd_Qx RECT-91 GRPTTY.Guar_NRisks GRPTTY.FCvr_MinLives 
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Free-Cover MAIN-WIN 
PROCEDURE Free-Cover :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
 DO WITH FRAME MAIN-FRAME:  
    ASSIGN FRAME MAIN-UPDATE-FRAME:Visible = no
           FRAME CHILD-UPDATE-FRAME:Visible = no
           FRAME ORDER-FRAME:Visible = no
           FRAME MAIN-FRAME:Sensitive = no
           FRAME MAIN-FRAME:Visible = no
           GH_MENU-ITEM = ?
           GI_RUNNING   = GI_RUNNING + 1.
    RUN insur\re\freecovr.w (GRPTTY.GT_Year, MAIN-WIN).
 END.  

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Geog-Adjust MAIN-WIN 
PROCEDURE Geog-Adjust :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
 DO WITH FRAME MAIN-FRAME:  
    ASSIGN MAIN-WIN:Visible = no.
    RUN insur\re\geogadjr.w (GRPTTY.GT_Year).
    ASSIGN MAIN-WIN:Visible = yes.
 END.  
   
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Guar-Rates MAIN-WIN 
PROCEDURE Guar-Rates :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
 DO WITH FRAME MAIN-FRAME:  
    ASSIGN FRAME MAIN-UPDATE-FRAME:Visible = no
           FRAME CHILD-UPDATE-FRAME:Visible = no
           FRAME ORDER-FRAME:Visible = no
           FRAME MAIN-FRAME:Sensitive = no
           FRAME MAIN-FRAME:Visible = no
           GH_MENU-ITEM = ?
           GI_RUNNING   = GI_RUNNING + 1.
    RUN insur\re\guarload.w (GRPTTY.GT_Year, MAIN-WIN).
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* -------------------------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
  Parameters: <none>
--------------------------------------------------------------------------------*/

  {incl\TM-IPUBt.i}

  IF (LC_FOCUS = "M" AND
      MAIN-BRW:NUM-ITERATIONS  IN FRAME MAIN-FRAME > 0) THEN
      ASSIGN Bn_Duplicate:SENSITIVE = (ENTRY(Pos,Bn_Duplicate:PRIVATE-DATA) = "1")
             /*
             Bn_FCover:SENSITIVE = (ENTRY(Pos,Bn_FCover:PRIVATE-DATA) = "1")
             Bn_GRates:SENSITIVE = (ENTRY(Pos,Bn_GRates:PRIVATE-DATA) = "1")
             Bn_Discount:SENSITIVE = (ENTRY(Pos,Bn_Discount:PRIVATE-DATA) = "1")
             Bn_UWReq:SENSITIVE = (ENTRY(Pos,Bn_UWReq:PRIVATE-DATA) = "1")
             Bn_GeoAdj:SENSITIVE = (ENTRY(Pos,Bn_GeoAdj:PRIVATE-DATA) = "1") */ .
  ELSE
      ASSIGN Bn_Duplicate:SENSITIVE = no
             /*
             Bn_FCover:SENSITIVE = no
             Bn_GRates:SENSITIVE = no
             Bn_Discount:SENSITIVE = no
             Bn_UWReq:SENSITIVE = no
             Bn_GeoAdj:SENSITIVE = no */ .
      
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UWReq-Limit MAIN-WIN 
PROCEDURE UWReq-Limit :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
   ASSIGN MAIN-WIN:Visible = no.
   RUN insur\re\uwrgrill.w.
   ASSIGN MAIN-WIN:Visible = yes.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Vol-Disc MAIN-WIN 
PROCEDURE Vol-Disc :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
 DO WITH FRAME MAIN-FRAME:  
    ASSIGN FRAME MAIN-UPDATE-FRAME:Visible = no
           FRAME CHILD-UPDATE-FRAME:Visible = no
           FRAME ORDER-FRAME:Visible = no
           FRAME MAIN-FRAME:Sensitive = no
           FRAME MAIN-FRAME:Visible = no
           GH_MENU-ITEM = ?
           GI_RUNNING   = GI_RUNNING + 1.
    RUN insur\re\gvoldisc.w (GRPTTY.GT_Year, MAIN-WIN).
 END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


