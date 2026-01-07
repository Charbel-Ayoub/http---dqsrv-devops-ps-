&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-RIPATH FOR RIPATH.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  insur\re\ripath.w
  Description:  R/I Path and R/I Path Risk Maintenance
   Parameters:  Input        <none>
                Output       <none>
       Author:  Nabil J. Salloum
      Created:  July 11, 1996
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE MODULE           RIPATH
&SCOPED-DEFINE SUB-MODULE       RIPTHRSK
&SCOPED-DEFINE MAIN-TABLE       RIPATH
&SCOPED-DEFINE MAIN-KEY         RIPATH.Class_Code
&SCOPED-DEFINE MAIN-KEY1        RIPATH.Path_Seq
&SCOPED-DEFINE MAIN-LOG         RIPATH.Class_Code + "-" + string(RIPATH.Path_Seq, "999")
&SCOPED-DEFINE MAIN-WHERE       WHERE RIPATH.Class_Code >= LC_BEGIN AND RIPATH.Class_Code <= LC_END ~
 AND RIPATH.Path_Status >= LC_PathFrom AND RIPATH.Path_Status <= LC_PathStatus NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = RIPATH.Path_Cur 
/* AND (LL_ShowAll OR RIPATH.ActivePath = yes) AND RIPATH.Path_Status <= LC_PathStatus NO-LOCK, ~ 
      EACH CURRENCY WHERE CURRENCY.Cur_Code = RIPATH.Path_Cur */
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE MAIN-DISPLAY     RIPATH.Path_Seq Lc_Cur Lc_Class2 RIPATH.Last_Bord LC_Status LD_WXoLP2 ~
LD_WXoLP3 LD_CXoLP2 LD_CXoLP3
&SCOPED-DEFINE M-DESC           ""
&SCOPED-DEFINE M-DEL-MSG        "R/I Path: " + {&MAIN-KEY} + "-" + string(RIPATH.Path_Seq,"999") SKIP(1) ~
      "Proceed with DELETE"
&SCOPED-DEFINE MKOFF           {&MAIN-KEY}:SENSITIVE = no ~
                               {&MAIN-KEY1}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P         RIPATH.RIPathName
&SCOPED-DEFINE MAIN-VALIDATE   insur\re\RIPath.vld

&SCOPED-DEFINE CHILD-TABLE      RIPTHRSK
/*&SCOPED-DEFINE CHILD-RELKEY     */
&SCOPED-DEFINE CHILD-KEY        RIPTHRSK.Class_Code
&SCOPED-DEFINE CHILD-KEY1       RIPTHRSK.Path_Seq
&SCOPED-DEFINE CHILD-KEY2       RIPTHRSK.Risk_ID
&SCOPED-DEFINE CHILD-LOG        RIPTHRSK.Class_Code + "-" + string(RIPTHRSK.Path_Seq, "999") ~
                                + "-" + RIPTHRSK.Risk_ID
&SCOPED-DEFINE CHILD-WHERE      WHERE RIPTHRSK.Class_Code = RIPATH.Class_Code ~
                                  AND RIPTHRSK.Path_Seq = RIPATH.Path_Seq
&SCOPED-DEFINE CHILD-By-1       
&SCOPED-DEFINE CHILD-By-2       
&SCOPED-DEFINE CHILD-ADD-ONE    False
&SCOPED-DEFINE BUTTONS-3        
&SCOPED-DEFINE CKL              {&CHILD-KEY2}
&SCOPED-DEFINE CHILD-DISPLAY    RIPTHRSK.Limit[1] RIPTHRSK.Limit[2] RIPTHRSK.Limit[3] LD_Total ~
LC_Cur1 RIPATH.Path_Seq RIPATH.Class_Code RIPATH.Quota_Share LC_SnHeader LC_FnHeader ~
LC_L1Header LC_L2Header LC_L3Header RIPATH.HeaderName RIPATH.PathType RIPATH.RIPathName ~
RIPATH.ActivePath
&SCOPED-DEFINE ACK              {&CHILD-KEY} = {&MAIN-KEY}~
                                {&CHILD-KEY1} = {&MAIN-KEY1}
&SCOPED-DEFINE C-DEL-MSG        "R/I Path: " + {&MAIN-KEY} + "-" + string(RIPATH.Path_Seq,"999") SKIP(1) ~
      " Risk ID: " + {&CHILD-KEY2} SKIP(1)~
      "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      True
&SCOPED-DEFINE CKOFF            {&CHILD-KEY2}:SENSITIVE = no
&SCOPED-DEFINE C-NXT-P          RIPTHRSK.Descr
&SCOPED-DEFINE CHILD-VALIDATE   insur\re\RIPthRsk.vld

&SCOPED-DEFINE RETURN-LIST      RIPATH.UY_Based, RIPATH.Bord_Frq, RIPATH.Use_MPL, RIPATH.Quota_Share, RIPATH.WXoLType
&SCOPED-DEFINE CAPS-LIST        RIPATH.Class_Code

/* PARAMETERS DEFINITIONS:                                                    */


{incl\TM-Init.i}                /* Define and Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
       LC_ORDLST_MAIN        = ",1"
       LI_ORD_CHILD          = 0                       /* Disabled            */
       LC_ORDLST_CHILD       = ",1".

/* APPLICATION LOCAL VARIABLES:                                               */

DEF VAR LC_CLOFBUS      AS CHAR  NO-UNDO.
DEF VAR LC_CLASS_CODES  AS CHAR  NO-UNDO.
DEF VAR LC_BEGIN        LIKE RIPATH.Class_Code NO-UNDO.
DEF VAR LC_END          LIKE RIPATH.Class_Code NO-UNDO.
DEF VAR LD_MinDate      AS DATE  NO-UNDO.
DEF VAR LL_ShowAll      AS LOG   NO-UNDO.
DEF VAR LC_FilterClass  AS CHAR  NO-UNDO.
DEF VAR LL_CanEdit      AS LOG   NO-UNDO.
DEF VAR LC_PathStatus   AS CHAR  NO-UNDO.
DEF VAR LC_PathFrom     AS CHAR  NO-UNDO.
DEF VAR LC_Show         AS CHAR  NO-UNDO.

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
&Scoped-define INTERNAL-TABLES RIPTHRSK B-RIPATH RIPATH CURRENCY

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW RIPTHRSK.Risk_ID RIPTHRSK.Descr ~
(IF RIPTHRSK.Excluded[1] OR RIPTHRSK.Excluded[2] OR RIPTHRSK.Excluded[3] OR RIPTHRSK.Excluded[4] OR RIPTHRSK.Excluded[5] OR RIPTHRSK.Excluded[6] THEN "     yes" ELSE "") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define QUERY-STRING-CHILD-BRW FOR EACH RIPTHRSK ~
      WHERE RIPTHRSK.Class_Code = RI_PATH.Class_Code ~
 AND RIPTHRSK.Path_Seq = RIPATH.Path_Seq NO-LOCK
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH RIPTHRSK ~
      WHERE RIPTHRSK.Class_Code = RI_PATH.Class_Code ~
 AND RIPTHRSK.Path_Seq = RIPATH.Path_Seq NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW RIPTHRSK
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW RIPTHRSK


/* Definitions for BROWSE LINK-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-LINK-BRW B-RIPATH.Class_Code + "-" + STRING(B-RIPATH.Path_Seq,"999") B-RIPATH.RIPathName   
&Scoped-define ENABLED-FIELDS-IN-QUERY-LINK-BRW   
&Scoped-define SELF-NAME LINK-BRW
&Scoped-define QUERY-STRING-LINK-BRW FOR EACH B-RIPATH WHERE B-RIPATH.PathType = "3"                            AND B-RIPATH.LinkClass = RIPATH.Class_Code                            AND B-RIPATH.LinkSeq = RIPATH.Path_Seq NO-LOCK
&Scoped-define OPEN-QUERY-LINK-BRW OPEN QUERY {&SELF-NAME}        FOR EACH B-RIPATH WHERE B-RIPATH.PathType = "3"                            AND B-RIPATH.LinkClass = RIPATH.Class_Code                            AND B-RIPATH.LinkSeq = RIPATH.Path_Seq NO-LOCK.
&Scoped-define TABLES-IN-QUERY-LINK-BRW B-RIPATH
&Scoped-define FIRST-TABLE-IN-QUERY-LINK-BRW B-RIPATH


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
(RIPATH.Class_Code +  "-"  +  STRING (RIPATH.Path_Seq,"999")) ~
RIPATH.Und_Year CURRENCY.Cur_Short 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH RIPATH ~
      WHERE RIPATH.Class_Code >= LC_BEGIN ~
 AND RIPATH.Class_Code <= LC_END ~
 AND RIPATH.Path_Status >= LC_PathFrom ~
 AND RIPATH.Path_Status <= LC_PathStatus NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = RIPATH.Path_Cur NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH RIPATH ~
      WHERE RIPATH.Class_Code >= LC_BEGIN ~
 AND RIPATH.Class_Code <= LC_END ~
 AND RIPATH.Path_Status >= LC_PathFrom ~
 AND RIPATH.Path_Status <= LC_PathStatus NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = RIPATH.Path_Cur NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW RIPATH CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW RIPATH
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS RIPTHRSK.Risk_ID RIPTHRSK.Descr ~
RIPTHRSK.QS_Ratio[1] RIPTHRSK.QS_Ratio[2] RIPTHRSK.QS_Ratio[3] ~
RIPTHRSK.QS_Ratio[4] RIPTHRSK.QS_Ratio[5] RIPTHRSK.Details ~
RIPTHRSK.Exclusions RIPTHRSK.QS_Limit RIPTHRSK.Corridor RIPTHRSK.QS_Min ~
RIPTHRSK.QSFillPct RIPTHRSK.Excluded[1] RIPTHRSK.Excluded[2] ~
RIPTHRSK.Excluded[3] RIPTHRSK.Excluded[4] RIPTHRSK.Excluded[5] ~
RIPTHRSK.Excluded[6] 
&Scoped-define ENABLED-TABLES RIPTHRSK
&Scoped-define FIRST-ENABLED-TABLE RIPTHRSK
&Scoped-Define ENABLED-OBJECTS B_OK_CHILD B_Cancel_CHILD BN_First_Child ~
BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD RECT-2 
&Scoped-Define DISPLAYED-FIELDS RIPATH.PathType RIPATH.ActivePath ~
RIPTHRSK.Risk_ID RIPTHRSK.Descr RIPTHRSK.QS_Ratio[1] RIPTHRSK.QS_Ratio[2] ~
RIPTHRSK.QS_Ratio[3] RIPTHRSK.QS_Ratio[4] RIPTHRSK.QS_Ratio[5] ~
RIPTHRSK.Details RIPTHRSK.Exclusions RIPATH.Quota_Share RIPTHRSK.QS_Limit ~
RIPTHRSK.Corridor RIPTHRSK.QS_Min RIPTHRSK.QSFillPct RIPTHRSK.Excluded[1] ~
RIPTHRSK.Limit[1] RIPTHRSK.Excluded[2] RIPTHRSK.Limit[2] ~
RIPTHRSK.Excluded[3] RIPTHRSK.Limit[3] RIPTHRSK.Excluded[4] ~
RIPTHRSK.Limit[4] RIPTHRSK.Excluded[5] RIPTHRSK.Limit[5] ~
RIPTHRSK.Excluded[6] RIPTHRSK.Limit[6] RIPATH.Class_Code RIPATH.Path_Seq ~
RIPATH.RIPathName RIPATH.HeaderName 
&Scoped-define DISPLAYED-TABLES RIPATH RIPTHRSK
&Scoped-define FIRST-DISPLAYED-TABLE RIPATH
&Scoped-define SECOND-DISPLAYED-TABLE RIPTHRSK
&Scoped-Define DISPLAYED-OBJECTS LC_L1Header LC_L2Header LC_L3Header ~
LC_SnHeader LC_FnHeader LD_Total LC_Cur1 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL RIPATH.PathType RIPATH.UY_Based ~
RIPATH.ActivePath LL_EQLimit LC_ClassType RIPATH.RIPathName ~
RIPATH.Path_Date RIPATH.Loss_Advice RIPATH.Nbr_Acc RIPATH.CashLoss ~
RIPATH.Last_Bord LC_Class LC_CurDesc LC_Status1 
&Scoped-define List-2 RIPATH.PathType RIPATH.RIPathName RIPATH.LinkClass ~
RIPATH.LinkSeq RIPATH.HeaderName RIPATH.Bord_Frq RIPATH.Path_Date ~
RIPATH.Und_Year RIPATH.UY_Based RIPATH.PremiumMode RIPATH.Path_Cur ~
RIPATH.Use_MPL RIPATH.Nbr_Acc RIPATH.Loss_Advice RIPATH.CashLoss ~
RIPATH.Quota_Share RIPATH.QS_AccBus RIPATH.Surplus[1] RIPATH.Surplus[2] ~
RIPATH.Surplus[3] RIPATH.Facob_Mode[1] RIPATH.Facob_Lines[1] ~
RIPATH.Facob_ABP[1] RIPATH.Facob_Type[1] RIPATH.Facob_Mode[2] ~
RIPATH.Facob_Lines[2] RIPATH.Facob_ABP[2] RIPATH.Facob_Type[2] ~
RIPATH.Facob_Mode[3] RIPATH.Facob_Lines[3] RIPATH.Facob_ABP[3] ~
RIPATH.Facob_Type[3] RIPATH.WXoLimit[1] RIPATH.WXoLPriority ~
RIPATH.CXoLimit[1] RIPATH.CXoLPriority RIPATH.SLMinLR RIPATH.SLMaxLR[1] ~
RIPATH.WXoLimit[2] RIPATH.CXoLimit[2] RIPATH.SLMaxLR[2] RIPATH.WXoLimit[3] ~
RIPATH.CXoLimit[3] RIPATH.SLMaxLR[3] RIPATH.WXoLType 
&Scoped-define List-3 RIPTHRSK.Descr RIPTHRSK.QS_Ratio[1] ~
RIPTHRSK.QS_Ratio[2] RIPTHRSK.QS_Ratio[3] RIPTHRSK.QS_Ratio[4] ~
RIPTHRSK.QS_Ratio[5] RIPTHRSK.Details RIPTHRSK.Exclusions RIPTHRSK.QS_Limit ~
RIPTHRSK.Corridor RIPTHRSK.QS_Min RIPTHRSK.QSFillPct RIPTHRSK.Excluded[1] ~
RIPTHRSK.Excluded[2] RIPTHRSK.Excluded[3] RIPTHRSK.Excluded[4] ~
RIPTHRSK.Limit[4] RIPTHRSK.Excluded[5] RIPTHRSK.Limit[5] ~
RIPTHRSK.Excluded[6] RIPTHRSK.Limit[6] 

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

DEFINE VARIABLE LC_Cur1 AS CHARACTER FORMAT " X(30)":U 
     LABEL "C/y" 
      VIEW-AS TEXT 
     SIZE 28.4 BY .62 TOOLTIP "Treaty Limits Currency"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FnHeader AS CHARACTER FORMAT "X(256)":U INITIAL " Facob" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16 BY 1.29
     BGCOLOR 7 FGCOLOR 11 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_L1Header AS CHARACTER FORMAT "X(256)":U INITIAL "       L a y e r   #1" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 29.4 BY 1.29
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_L2Header AS CHARACTER FORMAT "X(256)":U INITIAL "       L a y e r   #2" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 29.4 BY 1.29
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_L3Header AS CHARACTER FORMAT "X(256)":U INITIAL "       L a y e r   #3" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 29.4 BY 1.29
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_SnHeader AS CHARACTER FORMAT "X(256)":U INITIAL " Surplus" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16 BY 1.29
     BGCOLOR 7 FGCOLOR 11 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_Total AS DECIMAL FORMAT ">>>,>>>,>>>,>>9":U INITIAL 0 
     LABEL "Total Limit" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.4 BY 1.05 TOOLTIP "Risk Category Total Limit"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 115.4 BY 7.14.

DEFINE RECTANGLE RECT-17
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 75.8 BY 3
     BGCOLOR 7 .

DEFINE RECTANGLE RECT-19
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 46.8 BY 1.52.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 115.4 BY 1.86.

DEFINE BUTTON Bn_Accounts 
     LABEL "Treaty &Accounts":L 
     SIZE 27 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_CheckEQLimits 
     LABEL "Check EQ Limits...":L 
     SIZE 22.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Duplicate 
     IMAGE-UP FILE "icons/copy_u":U
     IMAGE-DOWN FILE "icons/copy_d":U
     IMAGE-INSENSITIVE FILE "icons/copy_h":U
     LABEL "Duplicate Path":L 
     SIZE 5.6 BY 1.38
     FONT 8.

DEFINE BUTTON Bn_Earthquake 
     LABEL "&Earthquake Limits":L 
     SIZE 22.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Facultative 
     LABEL "&Facultative Strategy":L 
     SIZE 27 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Lock 
     LABEL "&Lock R/I Path":L 
     SIZE 27 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_PathRates 
     LABEL "R/I Path Rates ...":L 
     SIZE 27 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Revise 
     LABEL "&Unlock R/I Path":L 
     SIZE 27 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Securities 
     LABEL "Treaty &Securities":L 
     SIZE 27 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_UW_Risks 
     LABEL "&Relate u/w risks":L 
     SIZE 27 BY 1.14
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

DEFINE VARIABLE CB_Clofbus AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     LABEL "Class o/Business" 
     VIEW-AS COMBO-BOX INNER-LINES 15
     LIST-ITEMS "All" 
     DROP-DOWN-LIST
     SIZE 43.6 BY 1 TOOLTIP "Select Class of Business"
     FGCOLOR 9 FONT 8 NO-UNDO.

DEFINE VARIABLE CB_Show AS CHARACTER FORMAT "X(256)":U INITIAL "1- Active R/I Paths Only" 
     LABEL "Show" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "1- Active R/I Paths Only","2- Pending/Revised R/I Paths","3- All R/I Paths" 
     DROP-DOWN-LIST
     SIZE 44.2 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Class AS CHARACTER FORMAT " X(50)":U 
     LABEL "Class of Bus." 
      VIEW-AS TEXT 
     SIZE 36 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurDesc AS CHARACTER FORMAT " X(40)":U 
     LABEL "C/y" 
      VIEW-AS TEXT 
     SIZE 36 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Hdr-3 AS CHARACTER FORMAT "X(256)":U INITIAL "R/I Path Treaties" 
      VIEW-AS TEXT 
     SIZE 24 BY .81
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Status1 AS CHARACTER FORMAT " X(256)":U 
     LABEL "Status" 
      VIEW-AS TEXT 
     SIZE 36 BY .62 TOOLTIP "Selected Path Status"
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 4 BY 1 NO-UNDO.

DEFINE VARIABLE LC_ClassType AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Standard", "",
"Life", "L",
"Accident", "A",
"Health", "H"
     SIZE 13.2 BY 3.14 TOOLTIP "Class of Business Type"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE MAIN-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 94.8 BY 7.76.

DEFINE RECTANGLE RECT-25
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 28.6 BY 9.05.

DEFINE RECTANGLE RECT-26
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 24 BY 3.86.

DEFINE RECTANGLE RECT-28
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.2 BY 3.86.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 126.2 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE SEL_Treaties AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG 
     LIST-ITEMS "Catastrophy XoL 3" 
     SIZE 28.6 BY 10.91 TOOLTIP "Selected Path Treaties"
     BGCOLOR 14 FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LL_EQLimit AS LOGICAL INITIAL no 
     LABEL "Earthquake Limits" 
     VIEW-AS TOGGLE-BOX
     SIZE 21.2 BY .71
     FGCOLOR 1 FONT 4 NO-UNDO.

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

DEFINE VARIABLE LC_Class2 AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56.8 BY 1
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Cur AS CHARACTER FORMAT "X(20)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 29.8 BY 1 TOOLTIP "Treaty Limits Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Controlled" 
     VIEW-AS FILL-IN 
     SIZE 17.4 BY 1.05 TOOLTIP "Treaty Status"
     BGCOLOR 15 FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_CXoLP2 AS DECIMAL FORMAT ">>>,>>>,>>>,>>>":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.4 BY 1
     BGCOLOR 8 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_CXoLP3 AS DECIMAL FORMAT ">>>,>>>,>>>,>>>":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.4 BY 1
     BGCOLOR 8 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_WXoLP2 AS DECIMAL FORMAT ">>>,>>>,>>>,>>>":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.4 BY 1
     BGCOLOR 8 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_WXoLP3 AS DECIMAL FORMAT ">>>,>>>,>>>,>>>":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.4 BY 1
     BGCOLOR 8 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 67.8 BY 1.81.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 121.8 BY 6.14.

DEFINE RECTANGLE RECT-12
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 29 BY 5.1 TOOLTIP "Non Proportional Treaties".

DEFINE RECTANGLE RECT-13
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 39.2 BY 5.1 TOOLTIP "Non Proportional Treaties".

DEFINE RECTANGLE RECT-27
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 54.4 BY 8.19.

DEFINE RECTANGLE RECT-29
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 121.8 BY 1.38.

DEFINE RECTANGLE RECT-30
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 19.8 BY 2.86
     BGCOLOR 15 .

DEFINE RECTANGLE RECT-31
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19.8 BY 4.62.

DEFINE RECTANGLE RECT-32
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.6 BY 3.24.

DEFINE RECTANGLE RECT-33
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.4 BY 2.91.

DEFINE RECTANGLE RECT-34
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 21.4 BY 3.14.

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
DEFINE QUERY CHILD-BRW FOR 
      RIPTHRSK SCROLLING.

DEFINE QUERY LINK-BRW FOR 
      B-RIPATH SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      RIPATH, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      RIPTHRSK.Risk_ID COLUMN-LABEL "ID" FORMAT " 99":U COLUMN-FGCOLOR 4
      RIPTHRSK.Descr FORMAT "X(50)":U COLUMN-FONT 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      (IF RIPTHRSK.Excluded[1] OR RIPTHRSK.Excluded[2] OR RIPTHRSK.Excluded[3] OR RIPTHRSK.Excluded[4] OR RIPTHRSK.Excluded[5] OR RIPTHRSK.Excluded[6] THEN "     yes" ELSE "") COLUMN-LABEL "Xcl?" FORMAT "x(4)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 64.2 BY 6.1
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE LINK-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS LINK-BRW MAIN-WIN _FREEFORM
  QUERY LINK-BRW DISPLAY
      B-RIPATH.Class_Code +  "-"  + STRING(B-RIPATH.Path_Seq,"999") COLUMN-LABEL "R/I Path ID" FORMAT "X(8)"
      B-RIPATH.RIPathName COLUMN-LABEL "Child Path Name" FORMAT "X(48)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 64.2 BY 5.29
         BGCOLOR 8 FGCOLOR 4 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      (RIPATH.Class_Code +  "-"  +  STRING (RIPATH.Path_Seq,"999")) COLUMN-LABEL "R/I Path ID" FORMAT "X(8)":U
            COLUMN-FGCOLOR 4
      RIPATH.Und_Year FORMAT "9999":U
      CURRENCY.Cur_Short COLUMN-LABEL "C/y" FORMAT "X(6)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 30.2 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "All Active R/I Paths".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     RIPATH.Class_Code AT ROW 1.38 COL 12.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "R/I Path"
          VIEW-AS FILL-IN 
          SIZE 9.4 BY 1
          BGCOLOR 15 FGCOLOR 4 
     RIPATH.Path_Seq AT ROW 1.38 COL 22.6 COLON-ALIGNED NO-LABEL FORMAT "999"
          VIEW-AS FILL-IN 
          SIZE 6.6 BY 1 TOOLTIP "R/I Path s/n"
          BGCOLOR 15 FGCOLOR 4 
     LC_Class2 AT ROW 1.38 COL 29.8 COLON-ALIGNED NO-LABEL
     RIPATH.PathType AT ROW 1.81 COL 91.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Standalone", "1":U,
"Header", "2":U,
"Child", "3":U
          SIZE 14.8 BY 2.67 TOOLTIP "R/I Path Record type"
          FGCOLOR 1 FONT 4
     LC_Status AT ROW 2.29 COL 105.8 COLON-ALIGNED NO-LABEL
     RIPATH.RIPathName AT ROW 3.57 COL 12.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Name"
          VIEW-AS FILL-IN 
          SIZE 74 BY 1 TOOLTIP "R/I Path Name"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     RIPATH.LinkClass AT ROW 4.67 COL 12.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Link to R/I"
          VIEW-AS FILL-IN 
          SIZE 9.4 BY 1
          BGCOLOR 15 FGCOLOR 4 
     RIPATH.LinkSeq AT ROW 4.67 COL 22.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6.6 BY 1
          BGCOLOR 15 FGCOLOR 4 
     RIPATH.HeaderName AT ROW 4.67 COL 39 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Header" FORMAT "X(50)"
          VIEW-AS FILL-IN 
          SIZE 65.2 BY 1 TOOLTIP "Header Path Name"
          BGCOLOR 15 FGCOLOR 4 FONT 4
     RIPATH.Bord_Frq AT ROW 5 COL 108.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "&Monthly", "4":U,
"&Quarterly", "3":U,
"&Half-yearly", "2":U,
"&Yearly", "1":U
          SIZE 14.2 BY 3.86 TOOLTIP "Bordereau Frequency"
          FGCOLOR 1 FONT 4
     RIPATH.Path_Date AT ROW 5.76 COL 12.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "&Effective"
          VIEW-AS FILL-IN 
          SIZE 16.6 BY 1
          BGCOLOR 15 FGCOLOR 4 
     RIPATH.Und_Year AT ROW 5.76 COL 39 COLON-ALIGNED AUTO-RETURN 
          LABEL "U/Yea&r" FORMAT ">>>9"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1
          BGCOLOR 15 FGCOLOR 4 
     RIPATH.UY_Based AT ROW 6.14 COL 53.6
          LABEL "U/year based"
          VIEW-AS TOGGLE-BOX
          SIZE 17.4 BY .86 TOOLTIP "Is it U/Year Based?"
          FGCOLOR 1 FONT 4
     RIPATH.PremiumMode AT ROW 6.48 COL 87 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Same as Issued", "",
"Computed", "C":U
          SIZE 18.8 BY 2.33
          FGCOLOR 1 FONT 4
     RIPATH.Path_Cur AT ROW 6.86 COL 12.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Currency"
          VIEW-AS FILL-IN 
          SIZE 5 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_Cur AT ROW 6.86 COL 18.2 COLON-ALIGNED NO-LABEL
     RIPATH.Use_MPL AT ROW 7.05 COL 53.6
          LABEL "Use Max.Probable Loss"
          VIEW-AS TOGGLE-BOX
          SIZE 26.6 BY .81 TOOLTIP "Does it Allow usage of Maximum Probable Loss?"
          FGCOLOR 1 FONT 4
     RIPATH.Nbr_Acc AT ROW 7.95 COL 12.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "#&Accounts"
          VIEW-AS FILL-IN 
          SIZE 5 BY 1
          BGCOLOR 15 FGCOLOR 4 
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 128.2 BY 23.48
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     RIPATH.Loss_Advice AT ROW 7.95 COL 33 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "&Loss Advice" FORMAT ">>>,>>>,>>>"
          VIEW-AS FILL-IN 
          SIZE 15 BY 1
          BGCOLOR 15 FGCOLOR 4 
     RIPATH.CashLoss AT ROW 7.95 COL 64.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "&Cash Loss"
          VIEW-AS FILL-IN 
          SIZE 15 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.Quota_Share AT ROW 9.19 COL 7
          VIEW-AS TOGGLE-BOX
          SIZE 20.4 BY 1 TOOLTIP "Q/Share Treaty exists"
          FGCOLOR 4 FONT 23
     RIPATH.QS_AccBus AT ROW 9.19 COL 70.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "%(Q/S Limit) if Accepted Business" FORMAT ">>9 %"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.Surplus[1] AT ROW 10.52 COL 37.4 COLON-ALIGNED AUTO-RETURN 
          LABEL "Surplus 1"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.Surplus[2] AT ROW 10.52 COL 70.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Surplus 2"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.Surplus[3] AT ROW 10.52 COL 110.2 COLON-ALIGNED AUTO-RETURN 
          LABEL "Surplus 3"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.Facob_Mode[1] AT ROW 11.81 COL 20.4
          LABEL "Exists"
          VIEW-AS TOGGLE-BOX
          SIZE 9.6 BY 1 TOOLTIP "Facob 1 Treaty exists?"
          FGCOLOR 1 FONT 4
     RIPATH.Facob_Lines[1] AT ROW 11.81 COL 37.4 COLON-ALIGNED AUTO-RETURN 
          LABEL "#Lines"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.Facob_ABP[1] AT ROW 11.81 COL 70.6 COLON-ALIGNED HELP
          "% applicable to Flat Limit if Accepted Business" AUTO-RETURN 
          LABEL "%Limit if Accepted"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.Facob_Type[1] AT ROW 11.81 COL 82.4 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "Get OK", "1":U,
"Inform", "2":U,
"Proceed", "3":U
          SIZE 41.8 BY 1 TOOLTIP "Facob 1 Ceding Condition"
          FGCOLOR 1 FONT 4
     RIPATH.Facob_Mode[2] AT ROW 12.91 COL 20.4
          LABEL "Exists"
          VIEW-AS TOGGLE-BOX
          SIZE 9.6 BY 1 TOOLTIP "Facob 2 Treaty exists?"
          FGCOLOR 1 FONT 4
     RIPATH.Facob_Lines[2] AT ROW 12.91 COL 37.4 COLON-ALIGNED AUTO-RETURN 
          LABEL "#Lines"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.Facob_ABP[2] AT ROW 12.91 COL 70.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "%Limit if Accepted"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.Facob_Type[2] AT ROW 12.91 COL 82.4 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "Get OK", "1":U,
"Inform", "2":U,
"Proceed", "3":U
          SIZE 41.8 BY 1 TOOLTIP "Facob 2 Ceding Condition"
          FGCOLOR 1 FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 128.2 BY 23.48
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     RIPATH.Facob_Mode[3] AT ROW 14 COL 20.4
          LABEL "Exists"
          VIEW-AS TOGGLE-BOX
          SIZE 9.6 BY 1 TOOLTIP "Facob 2 Treaty exists?"
          FGCOLOR 1 FONT 4
     RIPATH.Facob_Lines[3] AT ROW 14 COL 37.4 COLON-ALIGNED AUTO-RETURN 
          LABEL "#Lines"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.Facob_ABP[3] AT ROW 14 COL 70.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "%Limit if Accepted"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.Facob_Type[3] AT ROW 14 COL 82.4 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "Get OK", "1":U,
"Inform", "2":U,
"Proceed", "3":U
          SIZE 41.8 BY 1 TOOLTIP "Facob 3 Ceding Condition"
          FGCOLOR 1 FONT 4
     RIPATH.WXoLimit[1] AT ROW 16.81 COL 18.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Layer #1"
          VIEW-AS FILL-IN 
          SIZE 18.4 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.WXoLPriority AT ROW 16.81 COL 37.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 18.4 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.CXoLimit[1] AT ROW 16.81 COL 57.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 18.4 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.CXoLPriority AT ROW 16.81 COL 76.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 18.4 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.SLMinLR AT ROW 16.81 COL 96.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.SLMaxLR[1] AT ROW 16.81 COL 110.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.WXoLimit[2] AT ROW 17.86 COL 18.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "#2"
          VIEW-AS FILL-IN 
          SIZE 18.4 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LD_WXoLP2 AT ROW 17.86 COL 37.4 COLON-ALIGNED NO-LABEL
     RIPATH.CXoLimit[2] AT ROW 17.86 COL 57.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 18.4 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LD_CXoLP2 AT ROW 17.86 COL 76.2 COLON-ALIGNED NO-LABEL
     RIPATH.SLMaxLR[2] AT ROW 17.86 COL 110.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.WXoLimit[3] AT ROW 18.95 COL 18.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "#3"
          VIEW-AS FILL-IN 
          SIZE 18.4 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LD_WXoLP3 AT ROW 18.95 COL 37.4 COLON-ALIGNED NO-LABEL
     RIPATH.CXoLimit[3] AT ROW 18.95 COL 57.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 18.4 BY 1
          BGCOLOR 15 FGCOLOR 1 
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 128.2 BY 23.48
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     LD_CXoLP3 AT ROW 18.95 COL 76.2 COLON-ALIGNED NO-LABEL
     RIPATH.SLMaxLR[3] AT ROW 18.95 COL 110.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     RIPATH.Last_Bord AT ROW 20.33 COL 110.4 COLON-ALIGNED
          LABEL "Last Bordereau"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1 TOOLTIP "Last Issued Bordereau"
          BGCOLOR 7 FGCOLOR 14 FONT 23
     RIPATH.WXoLType AT ROW 20.81 COL 22.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "&N/A", "N":U,
"&Retention", "R":U,
"&Q/Share", "Q":U
          SIZE 14.8 BY 2.1 TOOLTIP "Working Excess of Loss Mode"
          FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 21.71 COL 59 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 21.71 COL 74.4 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 21.71 COL 96
     BN_Prev_Main AT ROW 21.71 COL 101.6
     BN_Next_Main AT ROW 21.71 COL 107.2
     BN_Last_Main AT ROW 21.71 COL 112.8
     B_HELP_MAIN AT ROW 21.71 COL 119.6 HELP
          "Help"
     RECT-32 AT ROW 1.38 COL 89.2
     RECT-12 AT ROW 15.1 COL 97.2
     RECT-29 AT ROW 10.33 COL 4.4
     RECT-10 AT ROW 9.05 COL 4.4
     RECT-34 AT ROW 6 COL 85.4
     RECT-13 AT ROW 15.1 COL 58.4
     RECT-33 AT ROW 20.38 COL 20.4
     RECT-31 AT ROW 4.52 COL 106.4
     RECT-27 AT ROW 15.1 COL 4.4
     RECT-30 AT ROW 1.38 COL 106.4
     RECT-1 AT ROW 21.48 COL 58.4
     "Surplus #Lines" VIEW-AS TEXT
          SIZE 20 BY 1 AT ROW 10.52 COL 6.8
          FGCOLOR 4 FONT 23
     "#2" VIEW-AS TEXT
          SIZE 3.4 BY 1 AT ROW 12.91 COL 15.4
          FGCOLOR 4 FONT 23
     "Facob #1" VIEW-AS TEXT
          SIZE 12 BY 1 AT ROW 11.81 COL 6.8
          FGCOLOR 4 FONT 23
     "Min.L/Ratio" VIEW-AS TEXT
          SIZE 12.6 BY .71 AT ROW 16.1 COL 98.2
     "Catastrophy Excess of Loss" VIEW-AS TEXT
          SIZE 36.8 BY .81 AT ROW 15.24 COL 59.6
          FGCOLOR 9 FONT 23
     " Securing" VIEW-AS TEXT
          SIZE 10.2 BY .62 AT ROW 20.05 COL 21.8
          FONT 4
     " Bordereau" VIEW-AS TEXT
          SIZE 11.6 BY .62 AT ROW 4.24 COL 107.6
          FONT 4
     "of Priority" VIEW-AS TEXT
          SIZE 11.4 BY .71 AT ROW 16.1 COL 78.2
     "Non-Prop." VIEW-AS TEXT
          SIZE 13.8 BY .81 AT ROW 15.24 COL 5.6
          FGCOLOR 9 FONT 23
     "Limit:  in Excess" VIEW-AS TEXT
          SIZE 18.4 BY .71 AT ROW 16.1 COL 20.4
     "Max.L/Ratio" VIEW-AS TEXT
          SIZE 12.8 BY .71 AT ROW 16.1 COL 112.2
     "Treaties" VIEW-AS TEXT
          SIZE 11.4 BY .86 AT ROW 16.05 COL 5.6
          FGCOLOR 9 FONT 23
     "of Priority" VIEW-AS TEXT
          SIZE 11.4 BY .71 AT ROW 16.1 COL 39.4
     "Limit:  in Excess" VIEW-AS TEXT
          SIZE 18.4 BY .71 AT ROW 16.1 COL 59.4
     "#3" VIEW-AS TEXT
          SIZE 3.6 BY 1 AT ROW 14 COL 15.2
          FGCOLOR 4 FONT 23
     " Type" VIEW-AS TEXT
          SIZE 6.4 BY .62 AT ROW 1.05 COL 90.4
          FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 128.2 BY 23.48
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     "Stop Loss Treaties" VIEW-AS TEXT
          SIZE 26.4 BY .81 AT ROW 15.24 COL 98.2
          FGCOLOR 9 FONT 23
     " Cession Premium" VIEW-AS TEXT
          SIZE 17.4 BY .62 AT ROW 5.76 COL 86.6
          FONT 4
     "Working Excess of Loss" VIEW-AS TEXT
          SIZE 32.8 BY .81 AT ROW 15.24 COL 20.4
          FGCOLOR 9 FONT 23
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 128.2 BY 23.48
         FONT 8
         TITLE "Reinsurance Path Treaties":L.

DEFINE FRAME CHILD-UPDATE-FRAME
     RIPATH.PathType AT ROW 2 COL 3 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Standalone", "1":U,
"Header", "2":U,
"Child", "3":U
          SIZE 15.2 BY 2.33 TOOLTIP "Path type"
          FGCOLOR 4 FONT 4
     RIPATH.ActivePath AT ROW 3.43 COL 108.2
          VIEW-AS TOGGLE-BOX
          SIZE 10.2 BY .86 TOOLTIP "R/I Path Active"
          FGCOLOR 3 FONT 4
     RIPTHRSK.Risk_ID AT ROW 4.48 COL 10.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 8.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     RIPTHRSK.Descr AT ROW 4.48 COL 19.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN  FORMAT "X(40)"
          VIEW-AS FILL-IN 
          SIZE 97 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     RIPTHRSK.QS_Ratio[1] AT ROW 7.38 COL 71.6 COLON-ALIGNED NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     RIPTHRSK.QS_Ratio[2] AT ROW 7.38 COL 81 COLON-ALIGNED NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     RIPTHRSK.QS_Ratio[3] AT ROW 7.38 COL 89.8 COLON-ALIGNED NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     RIPTHRSK.QS_Ratio[4] AT ROW 7.38 COL 99.4 COLON-ALIGNED NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     RIPTHRSK.QS_Ratio[5] AT ROW 7.38 COL 108 COLON-ALIGNED NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     RIPTHRSK.Details AT ROW 9.62 COL 2.6 NO-LABEL
          VIEW-AS EDITOR MAX-CHARS 200 SCROLLBAR-VERTICAL
          SIZE 57.4 BY 4.33 TOOLTIP "Risk Category Details Description"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     RIPTHRSK.Exclusions AT ROW 9.62 COL 61 NO-LABEL
          VIEW-AS EDITOR MAX-CHARS 200 SCROLLBAR-VERTICAL
          SIZE 57.4 BY 4.33 TOOLTIP "Risk Category Exclusions (if any)"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     RIPATH.Quota_Share AT ROW 14.24 COL 3.6
          VIEW-AS TOGGLE-BOX
          SIZE 20.4 BY 1
          FGCOLOR 4 FONT 23
     RIPTHRSK.QS_Limit AT ROW 14.24 COL 29.4 COLON-ALIGNED AUTO-RETURN 
          LABEL "Limit"
          VIEW-AS FILL-IN 
          SIZE 18.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     RIPTHRSK.Corridor AT ROW 14.24 COL 59.4 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     RIPTHRSK.QS_Min AT ROW 14.24 COL 83.8 COLON-ALIGNED AUTO-RETURN 
          LABEL "Min.Q/S" FORMAT ">>>,>>>,>>9"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     RIPTHRSK.QSFillPct AT ROW 14.24 COL 105.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Fill"
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.8 BY 1.05 TOOLTIP "Quota-Share Fill %"
          BGCOLOR 15 FGCOLOR 1 
     LC_L1Header AT ROW 15.43 COL 18.6 COLON-ALIGNED NO-LABEL
     LC_L2Header AT ROW 15.43 COL 52.2 COLON-ALIGNED NO-LABEL
     LC_L3Header AT ROW 15.43 COL 84.8 COLON-ALIGNED NO-LABEL
     LC_SnHeader AT ROW 16.71 COL 1.6 COLON-ALIGNED NO-LABEL
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 128.2 BY 23.48
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME CHILD-UPDATE-FRAME
     RIPTHRSK.Excluded[1] AT ROW 16.86 COL 20.6
          VIEW-AS TOGGLE-BOX
          SIZE 7.8 BY 1 TOOLTIP "Surplus 1 is Excluded?"
          FGCOLOR 1 
     RIPTHRSK.Limit[1] AT ROW 16.86 COL 29.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 18.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     RIPTHRSK.Excluded[2] AT ROW 16.86 COL 54.2
          VIEW-AS TOGGLE-BOX
          SIZE 7.8 BY 1 TOOLTIP "Surplus 2 is Excluded?"
          FGCOLOR 1 
     RIPTHRSK.Limit[2] AT ROW 16.86 COL 63 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 18.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     RIPTHRSK.Excluded[3] AT ROW 16.86 COL 86.8
          VIEW-AS TOGGLE-BOX
          SIZE 7.8 BY 1 TOOLTIP "Surplus 3 is Excluded?"
          FGCOLOR 1 
     RIPTHRSK.Limit[3] AT ROW 16.86 COL 95.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 18.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_FnHeader AT ROW 18.1 COL 1.6 COLON-ALIGNED NO-LABEL
     RIPTHRSK.Excluded[4] AT ROW 18.19 COL 20.6
          VIEW-AS TOGGLE-BOX
          SIZE 7.8 BY 1 TOOLTIP "FACOB 1 is Excluded?"
          FGCOLOR 1 
     RIPTHRSK.Limit[4] AT ROW 18.19 COL 29.4 COLON-ALIGNED NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 18.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     RIPTHRSK.Excluded[5] AT ROW 18.19 COL 54.2
          VIEW-AS TOGGLE-BOX
          SIZE 7.8 BY 1 TOOLTIP "FACOB 2 is Excluded?"
          FGCOLOR 1 
     RIPTHRSK.Limit[5] AT ROW 18.19 COL 63 COLON-ALIGNED NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 18.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     RIPTHRSK.Excluded[6] AT ROW 18.19 COL 86.8
          VIEW-AS TOGGLE-BOX
          SIZE 7.8 BY 1 TOOLTIP "FACOB 3 is Excluded?"
          FGCOLOR 1 
     RIPTHRSK.Limit[6] AT ROW 18.19 COL 95.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 18.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LD_Total AT ROW 19.71 COL 62.2 COLON-ALIGNED
     B_OK_CHILD AT ROW 21.62 COL 4.2 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 21.62 COL 21.4 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 21.62 COL 85.6
     BN_Prev_Child AT ROW 21.62 COL 91.2
     BN_Next_Child AT ROW 21.62 COL 96.8
     BN_Last_Child AT ROW 21.62 COL 102.4
     B_HELP_CHILD AT ROW 21.62 COL 110.6 HELP
          "Help"
     RIPATH.Class_Code AT ROW 1.14 COL 10.2 COLON-ALIGNED
          LABEL "R/I Path" FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 8.4 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RIPATH.Path_Seq AT ROW 1.14 COL 19 COLON-ALIGNED NO-LABEL FORMAT " 999"
           VIEW-AS TEXT 
          SIZE 5.4 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RIPATH.RIPathName AT ROW 1.14 COL 25.2 COLON-ALIGNED NO-LABEL FORMAT " X(60)"
           VIEW-AS TEXT 
          SIZE 91.2 BY .62 TOOLTIP "Path Name"
          BGCOLOR 7 FGCOLOR 14 FONT 4
     RIPATH.HeaderName AT ROW 1.86 COL 35 COLON-ALIGNED FORMAT " X(50)"
           VIEW-AS TEXT 
          SIZE 81.4 BY .62 TOOLTIP "Header Path Name if (Child Path)"
          BGCOLOR 7 FGCOLOR 11 FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 128.2 BY 23.48
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME CHILD-UPDATE-FRAME
     LC_Cur1 AT ROW 5.67 COL 10.2 COLON-ALIGNED
     RECT-11 AT ROW 14.05 COL 2.8
     RECT-17 AT ROW 5.67 COL 42.4
     RECT-19 AT ROW 19.43 COL 36.6
     RECT-2 AT ROW 21.38 COL 2.8
     "Very" VIEW-AS TEXT
          SIZE 5.8 BY .71 AT ROW 5.91 COL 73.6
          BGCOLOR 7 FGCOLOR 14 FONT 4
     "Accep-" VIEW-AS TEXT
          SIZE 8.4 BY .71 AT ROW 5.91 COL 91.8
          BGCOLOR 7 FGCOLOR 14 FONT 4
     "Very" VIEW-AS TEXT
          SIZE 5.6 BY .71 AT ROW 5.91 COL 110
          BGCOLOR 7 FGCOLOR 14 FONT 4
     "When Risk is evaluated as:" VIEW-AS TEXT
          SIZE 29.2 BY .76 AT ROW 6.57 COL 43.4
          BGCOLOR 7 FGCOLOR 11 
     "Bad" VIEW-AS TEXT
          SIZE 4.4 BY .62 AT ROW 6.67 COL 73.6
          BGCOLOR 7 FGCOLOR 14 FONT 4
     "Details:" VIEW-AS TEXT
          SIZE 9.6 BY .76 AT ROW 8.76 COL 3
     "%(Q/S limit) to consider:" VIEW-AS TEXT
          SIZE 26.4 BY .76 AT ROW 7.57 COL 46.6
          BGCOLOR 7 FGCOLOR 11 
     "Good" VIEW-AS TEXT
          SIZE 6.4 BY .71 AT ROW 6.67 COL 110
          BGCOLOR 7 FGCOLOR 14 FONT 4
     "Good" VIEW-AS TEXT
          SIZE 6.8 BY .71 AT ROW 6.67 COL 101.4
          BGCOLOR 7 FGCOLOR 14 FONT 4
     "Exclusions:" VIEW-AS TEXT
          SIZE 13.4 BY .76 AT ROW 8.76 COL 61
     "Bad" VIEW-AS TEXT
          SIZE 5 BY .71 AT ROW 6.67 COL 83
          BGCOLOR 7 FGCOLOR 14 FONT 4
     " table" VIEW-AS TEXT
          SIZE 6.2 BY .57 AT ROW 6.67 COL 92.2
          BGCOLOR 7 FGCOLOR 14 FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 128.2 BY 23.48
         FONT 8
         TITLE "R/I Path Risk Details":L.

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
         AT COL 32.2 ROW 2.91
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.29 COL 3.4 HELP
          "View Selected Record"
     B_Add AT ROW 1.29 COL 9 HELP
          "Add a New Record"
     B_Edit AT ROW 1.29 COL 14.6 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.29 COL 20.2 HELP
          "Delete Selected Record"
     Bn_Duplicate AT ROW 1.29 COL 25.8 HELP
          "Duplicate Reinsurance Path"
     B_ORDER AT ROW 1.29 COL 105.4 HELP
          "Set Display Order"
     B_Reports AT ROW 1.29 COL 111 HELP
          "Generate Reports"
     B_HELP AT ROW 1.29 COL 116.6 HELP
          "Help"
     Btn_Done AT ROW 1.29 COL 122.2 HELP
          "Exit this Process"
     CB_Clofbus AT ROW 1.43 COL 33.6 HELP
          "Select Class of Business"
     CB_Show AT ROW 3 COL 8.2 COLON-ALIGNED HELP
          "Select Path Status to Show"
     ORDER-FILL AT ROW 3.1 COL 121.8 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 4.24 COL 2.6 HELP
          "Select Reinsurance Path"
     SEL_Treaties AT ROW 4.24 COL 99.2 HELP
          "Select Treaty and press Action button" NO-LABEL
     CHILD-BRW AT ROW 4.86 COL 33.4 HELP
          "Select R/I Path Risk Category Risk"
     LINK-BRW AT ROW 11.1 COL 33.4 HELP
          "Children R/I Paths"
     Bn_Accounts AT ROW 15.43 COL 100 HELP
          "Zoom to Treaty Accounts"
     Bn_Securities AT ROW 16.62 COL 100 HELP
          "Zoom to Treaty Securities"
     RIPATH.PathType AT ROW 16.76 COL 3.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Standalone", "1":U,
"Header", "2":U,
"Child", "3":U
          SIZE 15 BY 2.19 TOOLTIP "Selected Path type"
          FGCOLOR 4 FONT 4
     RIPATH.UY_Based AT ROW 17.62 COL 20.2
          VIEW-AS TOGGLE-BOX
          SIZE 17.4 BY .62
          FGCOLOR 1 FONT 4
     Bn_Facultative AT ROW 17.81 COL 100 HELP
          "Facultative Cessions Strategy"
     RIPATH.ActivePath AT ROW 18.67 COL 20.2
          VIEW-AS TOGGLE-BOX
          SIZE 10 BY .62 TOOLTIP "Selected Path is Active?"
          FGCOLOR 0 FONT 4
     Bn_UW_Risks AT ROW 19 COL 100 HELP
          "Define Underwriter's Risks"
     Bn_PathRates AT ROW 20.19 COL 100 HELP
          "Set R/I Path Rates / Premiums"
     LL_EQLimit AT ROW 20.71 COL 74.4 HELP
          "Supports Earthquake Limits"
     LC_ClassType AT ROW 20.86 COL 58.8 HELP
          "Class of Business Type" NO-LABEL
     Bn_Earthquake AT ROW 21.62 COL 74.4 HELP
          "Set R/I Path Earthquake Limits"
     Bn_Lock AT ROW 21.62 COL 100 HELP
          "Lock Reinsurance Path"
     Bn_CheckEQLimits AT ROW 22.91 COL 74.4 HELP
          "Check R/I Path Earthquake Limits"
     Bn_Revise AT ROW 22.91 COL 100 HELP
          "Unlock Reinsurance Path"
     LC_Hdr-3 AT ROW 3.33 COL 99.4 NO-LABEL
     RIPATH.RIPathName AT ROW 16.76 COL 18.2 COLON-ALIGNED NO-LABEL FORMAT " X(60)"
           VIEW-AS TEXT 
          SIZE 76.6 BY .62 TOOLTIP "R/I Path Description"
          BGCOLOR 7 FGCOLOR 14 FONT 4
     RIPATH.Path_Date AT ROW 17.48 COL 80.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RIPATH.Loss_Advice AT ROW 18.14 COL 47.8 COLON-ALIGNED FORMAT " >>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 15.2 BY .62
          BGCOLOR 7 FGCOLOR 14 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 128.2 BY 23.48
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     RIPATH.Nbr_Acc AT ROW 18.14 COL 80.8 COLON-ALIGNED FORMAT " 9"
           VIEW-AS TEXT 
          SIZE 3 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RIPATH.CashLoss AT ROW 18.81 COL 47.8 COLON-ALIGNED FORMAT " >>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 15.2 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RIPATH.Last_Bord AT ROW 18.81 COL 80.8 COLON-ALIGNED
          LABEL "Last Bord"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Last Issued Bordereau"
          BGCOLOR 7 FGCOLOR 14 
     RIPATH.LinkClass AT ROW 19.48 COL 18.2 COLON-ALIGNED
          LABEL "Linked to" FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 8 BY .62 TOOLTIP "Header Path (if applicable)"
          BGCOLOR 7 FGCOLOR 11 
     RIPATH.LinkSeq AT ROW 19.48 COL 26.8 COLON-ALIGNED NO-LABEL FORMAT " 999"
           VIEW-AS TEXT 
          SIZE 5.4 BY .62 TOOLTIP "Header Path (if applicable)"
          BGCOLOR 7 FGCOLOR 11 
     RIPATH.HeaderName AT ROW 19.48 COL 32.8 COLON-ALIGNED NO-LABEL FORMAT " X(60)"
           VIEW-AS TEXT 
          SIZE 62 BY .62 TOOLTIP "Header Path Name"
          BGCOLOR 7 FGCOLOR 11 FONT 4
     LC_Class AT ROW 20.14 COL 18.2 COLON-ALIGNED
     LC_CurDesc AT ROW 20.81 COL 18.2 COLON-ALIGNED
     LC_Status1 AT ROW 21.48 COL 18.2 COLON-ALIGNED
     RECT-26 AT ROW 20.48 COL 73.6
     RECT-28 AT ROW 20.48 COL 56.8
     RECT-25 AT ROW 15.29 COL 99.2
     TOOLBAR-RECT AT ROW 1.05 COL 2.4
     MAIN-RECT AT ROW 16.57 COL 2.8
     " Type" VIEW-AS TEXT
          SIZE 6.2 BY .62 AT ROW 20.14 COL 58
          FONT 4
     "R/I Path Risk Categories" VIEW-AS TEXT
          SIZE 31 BY .67 AT ROW 4.1 COL 33.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 128.2 BY 23.48
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-RIPATH B "?" ? ims RIPATH
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Reinsurance Path"
         COLUMN             = 17.2
         ROW                = 4.24
         HEIGHT             = 23.48
         WIDTH              = 128.2
         MAX-HEIGHT         = 24.05
         MAX-WIDTH          = 129.6
         VIRTUAL-HEIGHT     = 24.05
         VIRTUAL-WIDTH      = 129.6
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
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME CHILD-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME CHILD-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR TOGGLE-BOX RIPATH.ActivePath IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "RIPTHRSK-FORM".

/* SETTINGS FOR FILL-IN RIPATH.Class_Code IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN RIPTHRSK.Corridor IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN RIPTHRSK.Descr IN FRAME CHILD-UPDATE-FRAME
   3 EXP-FORMAT                                                         */
/* SETTINGS FOR EDITOR RIPTHRSK.Details IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX RIPTHRSK.Excluded[1] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX RIPTHRSK.Excluded[2] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX RIPTHRSK.Excluded[3] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX RIPTHRSK.Excluded[4] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX RIPTHRSK.Excluded[5] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX RIPTHRSK.Excluded[6] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR EDITOR RIPTHRSK.Exclusions IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN RIPATH.HeaderName IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN LC_Cur1 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FnHeader IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_L1Header IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_L2Header IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_L3Header IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_SnHeader IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Total IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPTHRSK.Limit[1] IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPTHRSK.Limit[2] IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPTHRSK.Limit[3] IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPTHRSK.Limit[4] IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN RIPTHRSK.Limit[5] IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN RIPTHRSK.Limit[6] IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR RADIO-SET RIPATH.PathType IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPATH.Path_Seq IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN RIPTHRSK.QSFillPct IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN RIPTHRSK.QS_Limit IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN RIPTHRSK.QS_Min IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN RIPTHRSK.QS_Ratio[1] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN RIPTHRSK.QS_Ratio[2] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN RIPTHRSK.QS_Ratio[3] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN RIPTHRSK.QS_Ratio[4] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN RIPTHRSK.QS_Ratio[5] IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX RIPATH.Quota_Share IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-11 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-17 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-19 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPATH.RIPathName IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW ORDER-FILL MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW SEL_Treaties MAIN-FRAME */
/* BROWSE-TAB LINK-BRW CHILD-BRW MAIN-FRAME */
/* SETTINGS FOR TOGGLE-BOX RIPATH.ActivePath IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR BUTTON Bn_CheckEQLimits IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Duplicate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Earthquake IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_PathRates IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "RIPATH-MAIN".

/* SETTINGS FOR FILL-IN RIPATH.CashLoss IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR COMBO-BOX CB_Clofbus IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN RIPATH.HeaderName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-FORMAT                                      */
ASSIGN 
       RIPATH.HeaderName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN RIPATH.Last_Bord IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN LC_Class IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET LC_ClassType IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LC_CurDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Hdr-3 IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Status1 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN RIPATH.LinkClass IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       RIPATH.LinkClass:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN RIPATH.LinkSeq IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-FORMAT                                      */
ASSIGN 
       RIPATH.LinkSeq:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_EQLimit IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN RIPATH.Loss_Advice IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR RECTANGLE MAIN-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPATH.Nbr_Acc IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR RADIO-SET RIPATH.PathType IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN RIPATH.Path_Date IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-25 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-26 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-28 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPATH.RIPathName IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX RIPATH.UY_Based IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR RADIO-SET RIPATH.Bord_Frq IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "RIPATH-FORM".

/* SETTINGS FOR FILL-IN RIPATH.CashLoss IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN RIPATH.Class_Code IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL                                                            */
/* SETTINGS FOR FILL-IN RIPATH.CXoLimit[1] IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN RIPATH.CXoLimit[2] IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN RIPATH.CXoLimit[3] IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN RIPATH.CXoLPriority IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN RIPATH.Facob_ABP[1] IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-LABEL EXP-HELP                                       */
/* SETTINGS FOR FILL-IN RIPATH.Facob_ABP[2] IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN RIPATH.Facob_ABP[3] IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN RIPATH.Facob_Lines[1] IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN RIPATH.Facob_Lines[2] IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN RIPATH.Facob_Lines[3] IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR TOGGLE-BOX RIPATH.Facob_Mode[1] IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX RIPATH.Facob_Mode[2] IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX RIPATH.Facob_Mode[3] IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR RADIO-SET RIPATH.Facob_Type[1] IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR RADIO-SET RIPATH.Facob_Type[2] IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR RADIO-SET RIPATH.Facob_Type[3] IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN RIPATH.HeaderName IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN RIPATH.Last_Bord IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN LC_Class2 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Cur IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_CXoLP2 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_CXoLP3 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_WXoLP2 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_WXoLP3 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPATH.LinkClass IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN RIPATH.LinkSeq IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN RIPATH.Loss_Advice IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN RIPATH.Nbr_Acc IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR RADIO-SET RIPATH.PathType IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN RIPATH.Path_Cur IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       RIPATH.Path_Cur:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN RIPATH.Path_Date IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN RIPATH.Path_Seq IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RADIO-SET RIPATH.PremiumMode IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN RIPATH.QS_AccBus IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR TOGGLE-BOX RIPATH.Quota_Share IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-10 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-12 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-13 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-27 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-29 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-30 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-31 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-32 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-33 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-34 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPATH.RIPathName IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN RIPATH.SLMaxLR[1] IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN RIPATH.SLMaxLR[2] IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN RIPATH.SLMaxLR[3] IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN RIPATH.SLMinLR IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN RIPATH.Surplus[1] IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN RIPATH.Surplus[2] IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN RIPATH.Surplus[3] IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN RIPATH.Und_Year IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR TOGGLE-BOX RIPATH.Use_MPL IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX RIPATH.UY_Based IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN RIPATH.WXoLimit[1] IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN RIPATH.WXoLimit[2] IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN RIPATH.WXoLimit[3] IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN RIPATH.WXoLPriority IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET RIPATH.WXoLType IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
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
     _TblList          = "ims.RIPTHRSK"
     _Options          = "NO-LOCK"
     _Where[1]         = "RIPTHRSK.Class_Code = RI_PATH.Class_Code
 AND RIPTHRSK.Path_Seq = RIPATH.Path_Seq"
     _FldNameList[1]   > ims.RIPTHRSK.Risk_ID
"RIPTHRSK.Risk_ID" "ID" " 99" "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.RIPTHRSK.Descr
"RIPTHRSK.Descr" ? ? "character" ? ? 4 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(IF RIPTHRSK.Excluded[1] OR RIPTHRSK.Excluded[2] OR RIPTHRSK.Excluded[3] OR RIPTHRSK.Excluded[4] OR RIPTHRSK.Excluded[5] OR RIPTHRSK.Excluded[6] THEN ""     yes"" ELSE """")" "Xcl?" "x(4)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME CHILD-UPDATE-FRAME
/* Query rebuild information for FRAME CHILD-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME CHILD-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE LINK-BRW
/* Query rebuild information for BROWSE LINK-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
       FOR EACH B-RIPATH WHERE B-RIPATH.PathType = "3"
                           AND B-RIPATH.LinkClass = RIPATH.Class_Code
                           AND B-RIPATH.LinkSeq = RIPATH.Path_Seq NO-LOCK.
     _END_FREEFORM
     _Where[1]         = "ims.RIPATH.PathType = """"
 AND ims.RIPATH.LinkClass = """"
 AND ims.RIPATH.LinkSeq = 0"
     _Query            is NOT OPENED
*/  /* BROWSE LINK-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.RIPATH,ims.CURRENCY WHERE ims.RIPATH ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "RIPATH.Class_Code >= LC_BEGIN
 AND RIPATH.Class_Code <= LC_END
 AND RIPATH.Path_Status >= LC_PathFrom
 AND RIPATH.Path_Status <= LC_PathStatus"
     _JoinCode[2]      = "CURRENCY.Cur_Code = RIPATH.Path_Cur"
     _FldNameList[1]   > "_<CALC>"
"(RIPATH.Class_Code +  ""-""  +  STRING (RIPATH.Path_Seq,""999""))" "R/I Path ID" "X(8)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   = ims.RIPATH.Und_Year
     _FldNameList[3]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/y" "X(6)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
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
ON ENTRY OF FRAME CHILD-UPDATE-FRAME /* R/I Path Risk Details */
DO:
  Run Compute_Total.
  Display LD_Total
     WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME CHILD-UPDATE-FRAME /* R/I Path Risk Details */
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
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* Reinsurance Path Treaties */
DO:
  IF LC_Action <> "View" THEN DO:
     APPLY "VALUE-CHANGED" TO Facob_Mode[1].
     APPLY "VALUE-CHANGED" TO Facob_Mode[2].
     APPLY "VALUE-CHANGED" TO Facob_Mode[3].
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Reinsurance Path Treaties */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME RIPATH.ActivePath
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.ActivePath MAIN-WIN
ON VALUE-CHANGED OF RIPATH.ActivePath IN FRAME MAIN-FRAME /* Active */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Accounts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Accounts MAIN-WIN
ON CHOOSE OF Bn_Accounts IN FRAME MAIN-FRAME /* Treaty Accounts */
DO:
   RUN Accounts.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_CheckEQLimits
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_CheckEQLimits MAIN-WIN
ON CHOOSE OF Bn_CheckEQLimits IN FRAME MAIN-FRAME /* Check EQ Limits... */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN CheckEQLimits.
   APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Duplicate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Duplicate MAIN-WIN
ON CHOOSE OF Bn_Duplicate IN FRAME MAIN-FRAME /* Duplicate Path */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN Duplicate_Path.
   RUN Open_Query.
   REPOSITION MAIN-BRW TO RECID MAIN-REC.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Earthquake
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Earthquake MAIN-WIN
ON CHOOSE OF Bn_Earthquake IN FRAME MAIN-FRAME /* Earthquake Limits */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN EQLimits.
   APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Facultative
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Facultative MAIN-WIN
ON CHOOSE OF Bn_Facultative IN FRAME MAIN-FRAME /* Facultative Strategy */
DO:
   RUN Facultative.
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Lock
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Lock MAIN-WIN
ON CHOOSE OF Bn_Lock IN FRAME MAIN-FRAME /* Lock R/I Path */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN Lock_Path.
   APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_PathRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PathRates MAIN-WIN
ON CHOOSE OF Bn_PathRates IN FRAME MAIN-FRAME /* R/I Path Rates ... */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN RIPathRates.
   APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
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
&Scoped-define SELF-NAME Bn_Revise
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Revise MAIN-WIN
ON CHOOSE OF Bn_Revise IN FRAME MAIN-FRAME /* Unlock R/I Path */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN Revise_Path.
   APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Securities
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Securities MAIN-WIN
ON CHOOSE OF Bn_Securities IN FRAME MAIN-FRAME /* Treaty Securities */
DO:
   RUN Securities.
   ASSIGN FRAME MAIN-FRAME:Sensitive = yes
          FRAME MAIN-FRAME:Visible = yes.
   APPLY "ENTRY" TO SEL_Treaties IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_UW_Risks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_UW_Risks MAIN-WIN
ON CHOOSE OF Bn_UW_Risks IN FRAME MAIN-FRAME /* Relate u/w risks */
DO:
   RUN UW_Risks.
   ASSIGN FRAME MAIN-FRAME:Sensitive = yes
          FRAME MAIN-FRAME:Visible = yes.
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
   {incl\TM-Add.i}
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


&Scoped-define SELF-NAME CB_Clofbus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Clofbus MAIN-WIN
ON ENTRY OF CB_Clofbus IN FRAME MAIN-FRAME /* Class o/Business */
DO:
   DISABLE B_Add B_Delete B_Edit B_Open B_Order Bn_Facultative
           Bn_UW_Risks Bn_Revise Bn_Lock Bn_Accounts Bn_Securities
           Bn_Duplicate
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Clofbus MAIN-WIN
ON VALUE-CHANGED OF CB_Clofbus IN FRAME MAIN-FRAME /* Class o/Business */
DO:
   RUN OVCClass.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Show
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Show MAIN-WIN
ON VALUE-CHANGED OF CB_Show IN FRAME MAIN-FRAME /* Show */
DO:
   RUN OVCShow.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&Scoped-define SELF-NAME CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON CTRL-J OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON DELETE-CHARACTER OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON ENTRY OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-CHEnt.i}
   RUN OnEntryOfChild.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON INSERT-MODE OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RETURN OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON VALUE-CHANGED OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   RUN CHILD-BRW-VAL-CHG.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME RIPATH.Class_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Class_Code MAIN-WIN
ON ENTRY OF RIPATH.Class_Code IN FRAME MAIN-UPDATE-FRAME /* R/I Path */
DO:
   APPLY "VALUE-CHANGED" TO RIPATH.PathType.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Class_Code MAIN-WIN
ON HELP OF RIPATH.Class_Code IN FRAME MAIN-UPDATE-FRAME /* R/I Path */
DO:
   {incl/fldhelp.i "help\clofbus.w (False, INPUT-OUTPUT LC_RETURN)"}
   APPLY "LEAVE" TO RIPATH.Class_Code.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Class_Code MAIN-WIN
ON LEAVE OF RIPATH.Class_Code IN FRAME MAIN-UPDATE-FRAME /* R/I Path */
DO:
   RUN OLClass.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.CXoLimit[1]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.CXoLimit[1] MAIN-WIN
ON LEAVE OF RIPATH.CXoLimit[1] IN FRAME MAIN-UPDATE-FRAME /* CXoL[1] */
DO:
   ASSIGN {&SELF-NAME}.
   RUN SetCXoLoss.
   DISPLAY LD_CXoLP2
           LD_CXoLP3
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.CXoLimit[2]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.CXoLimit[2] MAIN-WIN
ON LEAVE OF RIPATH.CXoLimit[2] IN FRAME MAIN-UPDATE-FRAME /* CXoL[2] */
DO:
   ASSIGN {&SELF-NAME}.
   RUN SetCXoLoss.
   DISPLAY LD_CXoLP2
           LD_CXoLP3
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.CXoLimit[3]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.CXoLimit[3] MAIN-WIN
ON LEAVE OF RIPATH.CXoLimit[3] IN FRAME MAIN-UPDATE-FRAME /* CXoL[3] */
DO:
   ASSIGN {&SELF-NAME}.
   RUN SetCXoLoss.
   DISPLAY LD_CXoLP2
           LD_CXoLP3
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.CXoLPriority
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.CXoLPriority MAIN-WIN
ON LEAVE OF RIPATH.CXoLPriority IN FRAME MAIN-UPDATE-FRAME /* CXoL Priority */
DO:
   ASSIGN {&SELF-NAME}.
   RUN SetCXoLoss.
   DISPLAY LD_CXoLP2
           LD_CXoLP3
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME RIPTHRSK.Descr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.Descr MAIN-WIN
ON ENTRY OF RIPTHRSK.Descr IN FRAME CHILD-UPDATE-FRAME /* Description */
DO:
   RUN OLRiskDesc.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPTHRSK.Excluded[1]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.Excluded[1] MAIN-WIN
ON RETURN OF RIPTHRSK.Excluded[1] IN FRAME CHILD-UPDATE-FRAME /* Excl[1] */
DO:
   {incl\Tab-Ret.i}    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.Excluded[1] MAIN-WIN
ON VALUE-CHANGED OF RIPTHRSK.Excluded[1] IN FRAME CHILD-UPDATE-FRAME /* Excl[1] */
DO:
  Assign LI_WORK = 1
         RIPTHRSK.Excluded[1].
  RUN EXCL-VAL-CHG.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPTHRSK.Excluded[2]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.Excluded[2] MAIN-WIN
ON RETURN OF RIPTHRSK.Excluded[2] IN FRAME CHILD-UPDATE-FRAME /* Excl[2] */
DO:
   {incl\Tab-Ret.i}    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.Excluded[2] MAIN-WIN
ON VALUE-CHANGED OF RIPTHRSK.Excluded[2] IN FRAME CHILD-UPDATE-FRAME /* Excl[2] */
DO:
  Assign LI_WORK = 2
         RIPTHRSK.Excluded[2].
  RUN EXCL-VAL-CHG.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPTHRSK.Excluded[3]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.Excluded[3] MAIN-WIN
ON RETURN OF RIPTHRSK.Excluded[3] IN FRAME CHILD-UPDATE-FRAME /* Excl[3] */
DO:
   {incl\Tab-Ret.i}    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.Excluded[3] MAIN-WIN
ON VALUE-CHANGED OF RIPTHRSK.Excluded[3] IN FRAME CHILD-UPDATE-FRAME /* Excl[3] */
DO:
  Assign LI_WORK = 3
         RIPTHRSK.Excluded[3].
  RUN EXCL-VAL-CHG.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPTHRSK.Excluded[4]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.Excluded[4] MAIN-WIN
ON RETURN OF RIPTHRSK.Excluded[4] IN FRAME CHILD-UPDATE-FRAME /* Excl[4] */
DO:
   {incl\Tab-Ret.i}    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.Excluded[4] MAIN-WIN
ON VALUE-CHANGED OF RIPTHRSK.Excluded[4] IN FRAME CHILD-UPDATE-FRAME /* Excl[4] */
DO:
  Assign LI_WORK = 4
         RIPTHRSK.Excluded[4]
         Limit[4]:Sensitive = NOT Excluded[4].
  RUN F-EXCL-VAL-CHG.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPTHRSK.Excluded[5]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.Excluded[5] MAIN-WIN
ON RETURN OF RIPTHRSK.Excluded[5] IN FRAME CHILD-UPDATE-FRAME /* Excl[5] */
DO:
   {incl\Tab-Ret.i}    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.Excluded[5] MAIN-WIN
ON VALUE-CHANGED OF RIPTHRSK.Excluded[5] IN FRAME CHILD-UPDATE-FRAME /* Excl[5] */
DO:
  Assign LI_WORK = 5
         RIPTHRSK.Excluded[5]
         Limit[5]:Sensitive = NOT Excluded[5].
  RUN F-EXCL-VAL-CHG.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPTHRSK.Excluded[6]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.Excluded[6] MAIN-WIN
ON RETURN OF RIPTHRSK.Excluded[6] IN FRAME CHILD-UPDATE-FRAME /* Excl[6] */
DO:
   {incl\Tab-Ret.i}    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.Excluded[6] MAIN-WIN
ON VALUE-CHANGED OF RIPTHRSK.Excluded[6] IN FRAME CHILD-UPDATE-FRAME /* Excl[6] */
DO:
  Assign LI_WORK = 6
         RIPTHRSK.Excluded[6]
         Limit[6]:Sensitive = NOT Excluded[6].
  RUN F-EXCL-VAL-CHG.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME RIPATH.Facob_Mode[1]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Facob_Mode[1] MAIN-WIN
ON RETURN OF RIPATH.Facob_Mode[1] IN FRAME MAIN-UPDATE-FRAME /* Exists */
DO:
   {incl\Tab-Ret.i}  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Facob_Mode[1] MAIN-WIN
ON VALUE-CHANGED OF RIPATH.Facob_Mode[1] IN FRAME MAIN-UPDATE-FRAME /* Exists */
DO:
  IF self:SCREEN-VALUE = "yes" 
     THEN Assign Facob_Lines[1]:Sensitive = yes
                 Facob_ABP[1]:Sensitive = yes
                 Facob_Type[1]:Sensitive = yes.
     ELSE Assign 
                 Facob_Lines[1]:SCREEN-VALUE = "0.00"
                 Facob_ABP[1]:SCREEN-VALUE = "0.00"
                 Facob_Type[1]:SCREEN-VALUE = "1"
                 RIPATH.Facob_Lines[1] = 0
                 RIPATH.Facob_ABP[1] = 0
                 RIPATH.Facob_Type[1] = "1"
                 Facob_Lines[1]:Sensitive = no
                 Facob_ABP[1]:Sensitive = no
                 Facob_Type[1]:Sensitive = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.Facob_Mode[2]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Facob_Mode[2] MAIN-WIN
ON RETURN OF RIPATH.Facob_Mode[2] IN FRAME MAIN-UPDATE-FRAME /* Exists */
DO:
   {incl\Tab-Ret.i}    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Facob_Mode[2] MAIN-WIN
ON VALUE-CHANGED OF RIPATH.Facob_Mode[2] IN FRAME MAIN-UPDATE-FRAME /* Exists */
DO:
  IF self:SCREEN-VALUE = "yes" 
     THEN Assign Facob_Lines[2]:Sensitive = yes
                 Facob_ABP[2]:Sensitive = yes
                 Facob_Type[2]:Sensitive = yes.
     ELSE Assign 
                 Facob_Lines[2]:SCREEN-VALUE = "0.00"
                 Facob_ABP[2]:SCREEN-VALUE = "0.00"
                 Facob_Type[2]:SCREEN-VALUE = "1"
                 RIPATH.Facob_Lines[2] = 0
                 RIPATH.Facob_ABP[2] = 0
                 RIPATH.Facob_Type[2] = "1"
                 Facob_Lines[2]:Sensitive = no
                 Facob_ABP[2]:Sensitive = no
                 Facob_Type[2]:Sensitive = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.Facob_Mode[3]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Facob_Mode[3] MAIN-WIN
ON RETURN OF RIPATH.Facob_Mode[3] IN FRAME MAIN-UPDATE-FRAME /* Exists */
DO:
   {incl\Tab-Ret.i}    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Facob_Mode[3] MAIN-WIN
ON VALUE-CHANGED OF RIPATH.Facob_Mode[3] IN FRAME MAIN-UPDATE-FRAME /* Exists */
DO:
  IF self:SCREEN-VALUE = "yes" 
     THEN Assign Facob_Lines[3]:Sensitive = yes
                 Facob_ABP[3]:Sensitive = yes
                 Facob_Type[3]:Sensitive = yes.
     ELSE Assign 
                 Facob_Lines[3]:SCREEN-VALUE = "0.00"
                 Facob_ABP[3]:SCREEN-VALUE = "0.00"
                 Facob_Type[3]:SCREEN-VALUE = "1"
                 RIPATH.Facob_Lines[3] = 0
                 RIPATH.Facob_ABP[3] = 0
                 RIPATH.Facob_Type[3] = "1"
                 Facob_Lines[3]:Sensitive = no
                 Facob_ABP[3]:Sensitive = no
                 Facob_Type[3]:Sensitive = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.Facob_Type[1]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Facob_Type[1] MAIN-WIN
ON RETURN OF RIPATH.Facob_Type[1] IN FRAME MAIN-UPDATE-FRAME /* F1 */
DO:
   {incl\Tab-Ret.i}    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.Facob_Type[2]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Facob_Type[2] MAIN-WIN
ON RETURN OF RIPATH.Facob_Type[2] IN FRAME MAIN-UPDATE-FRAME /* F1 */
DO:
   {incl\Tab-Ret.i}    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.Facob_Type[3]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Facob_Type[3] MAIN-WIN
ON RETURN OF RIPATH.Facob_Type[3] IN FRAME MAIN-UPDATE-FRAME /* F1 */
DO:
   {incl\Tab-Ret.i}    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.HeaderName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.HeaderName MAIN-WIN
ON LEAVE OF RIPATH.HeaderName IN FRAME MAIN-UPDATE-FRAME /* Header */
DO:
   RUN OLHeaderName.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LC_ClassType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ClassType MAIN-WIN
ON VALUE-CHANGED OF LC_ClassType IN FRAME MAIN-FRAME
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME RIPTHRSK.Limit[4]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.Limit[4] MAIN-WIN
ON LEAVE OF RIPTHRSK.Limit[4] IN FRAME CHILD-UPDATE-FRAME /* Limit[4] */
DO:
  Assign RIPTHRSK.Limit[4].
  Run Compute_Total.
  Display LD_Total
     WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPTHRSK.Limit[5]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.Limit[5] MAIN-WIN
ON LEAVE OF RIPTHRSK.Limit[5] IN FRAME CHILD-UPDATE-FRAME /* Limit[5] */
DO:
  Assign RIPTHRSK.Limit[5].
  Run Compute_Total.
  Display LD_Total
     WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPTHRSK.Limit[6]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.Limit[6] MAIN-WIN
ON LEAVE OF RIPTHRSK.Limit[6] IN FRAME CHILD-UPDATE-FRAME /* Limit[6] */
DO:
  Assign RIPTHRSK.Limit[6].
  Run Compute_Total.
  Display LD_Total
     WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME LINK-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LINK-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LINK-BRW MAIN-WIN
ON ENTRY OF LINK-BRW IN FRAME MAIN-FRAME
DO:
   RUN DisableButtons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LINK-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF LINK-BRW IN FRAME MAIN-FRAME
DO:
   RUN SeekRIPath.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME RIPATH.LinkClass
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.LinkClass MAIN-WIN
ON HELP OF RIPATH.LinkClass IN FRAME MAIN-UPDATE-FRAME /* Link to R/I */
DO:
   RUN OHLinkClass.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.LinkClass MAIN-WIN
ON LEAVE OF RIPATH.LinkClass IN FRAME MAIN-UPDATE-FRAME /* Link to R/I */
DO:
   RUN OLLinkClass.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.LinkSeq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.LinkSeq MAIN-WIN
ON HELP OF RIPATH.LinkSeq IN FRAME MAIN-UPDATE-FRAME /* Seq */
DO:
   LC_Work = "".
   RUN help\RIHeadr.w (False, INPUT-OUTPUT LC_Work).
   IF LC_Work <> "" THEN DO:
      IF SUBSTR(ENTRY(1,LC_Work),1,3) = RIPATH.LinkClass THEN DO:
         ASSIGN RIPATH.LinkSeq:SCREEN-VALUE    = SUBSTR(ENTRY(1,LC_Work),4,3)
                RIPATH.HeaderName:SCREEN-VALUE = ENTRY(2,LC_Work).
         APPLY "ENTRY" TO RIPATH.LinkSeq.
      END.
      ELSE DO:
         RUN ErrorMsg ("You've Selected a Different Class than " + RIPATH.LinkClass).
         RIPATH.LinkSeq:SCREEN-VALUE = "000".
         APPLY "ENTRY" TO SELF.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.LinkSeq MAIN-WIN
ON LEAVE OF RIPATH.LinkSeq IN FRAME MAIN-UPDATE-FRAME /* Seq */
DO:
   ASSIGN {&SELF-NAME}
          RIPATH.LinkClass.
   IF RIPATH.LinkClass = RIPATH.Class_Code AND
      {&SELF-NAME}  = RIPATH.Path_Seq THEN DO:
      RUN ErrorMsg ("Cannot be Linked to Self!").
      RETURN NO-APPLY.
   END.
   FIND MAIN-BUFFER WHERE MAIN-BUFFER.Class_Code = RIPATH.LinkClass
                      AND MAIN-BUFFER.Path_Seq   = {&SELF-NAME} NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER THEN DO:
      RUN ErrorMsg ("R/I Path: " + RIPATH.LinkClass + "-" + STRING({&SELF-NAME},"999") + " was Not Found!").
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   ASSIGN RIPATH.HeaderName:SCREEN-VALUE = MAIN-BUFFER.HeaderName.
   IF MAIN-BUFFER.PathType <> "2" THEN DO:
      RUN ErrorMsg ("Selected R/I Path must be of a Header type.").
      RETURN NO-APPLY.
   END.
   IF MAIN-BUFFER.Path_Status > "4" THEN DO:
      RUN ErrorMsg ("Selected R/I Path Has an Invalid Status!").
      RETURN NO-APPLY.
   END.

   LL_Work = no.
   MESSAGE "Would you like to Copy Header Record?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF LL_Work THEN DO:
      RUN CopyRecord.
   END.
   ELSE DO:
      ASSIGN RIPATH.Path_Cur   = MAIN-BUFFER.Path_Cur 
             RIPATH.Path_Date  = MAIN-BUFFER.Path_Date
             RIPATH.Und_Year   = MAIN-BUFFER.Und_Year
             RIPATH.UY_Based   = MAIN-BUFFER.UY_Based
             RIPATH.HeaderName = MAIN-BUFFER.HeaderName.
      RUN lib\GetCYDes.p (RIPATH.Path_Cur, no, OUTPUT LC_WORK).
      LC_Cur = ENTRY(1, LC_Work).
      DISPLAY RIPATH.Path_Cur RIPATH.Path_Date LC_Cur
              RIPATH.Und_Year RIPATH.UY_Based  RIPATH.HeaderName
         WITH FRAME MAIN-UPDATE-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LL_EQLimit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_EQLimit MAIN-WIN
ON VALUE-CHANGED OF LL_EQLimit IN FRAME MAIN-FRAME /* Earthquake Limits */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
   RUN OEMainBrowse.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RUN MAIN-BRW-VAL-CHG.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.PathType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.PathType MAIN-WIN
ON VALUE-CHANGED OF RIPATH.PathType IN FRAME MAIN-FRAME /* Type */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME RIPATH.PathType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.PathType MAIN-WIN
ON VALUE-CHANGED OF RIPATH.PathType IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
   RUN OLPathType.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.Path_Cur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Path_Cur MAIN-WIN
ON HELP OF RIPATH.Path_Cur IN FRAME MAIN-UPDATE-FRAME /* Currency */
DO:
   &SCOPED-DEFINE DESC-FIELD     LC_Cur
   &SCOPED-DEFINE DISPLAY-MSG    yes
   {incl/fldhelp.i "help\cur_code.w (False, INPUT-OUTPUT LC_RETURN)"}
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Path_Cur MAIN-WIN
ON LEAVE OF RIPATH.Path_Cur IN FRAME MAIN-UPDATE-FRAME /* Currency */
DO:
   &SCOPED-DEFINE DESC-FIELD     LC_Cur
   &SCOPED-DEFINE DISPLAY-MSG    yes
   ASSIGN {&SELF-NAME}.
   {incl\IFHelpGo.i}
   RUN lib\GetCYDes.p ({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT LC_WORK).
   {&DESC-FIELD}:SCREEN-VALUE = ENTRY(1, LC_WORK).
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.Path_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Path_Date MAIN-WIN
ON ENTRY OF RIPATH.Path_Date IN FRAME MAIN-UPDATE-FRAME /* Effective */
DO:
   DISABLE BN_First_Main BN_Last_Main BN_Next_Main BN_Prev_Main
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Path_Date MAIN-WIN
ON LEAVE OF RIPATH.Path_Date IN FRAME MAIN-UPDATE-FRAME /* Effective */
DO:
   RUN OLPathDate.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME RIPTHRSK.QSFillPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.QSFillPct MAIN-WIN
ON LEAVE OF RIPTHRSK.QSFillPct IN FRAME CHILD-UPDATE-FRAME /* Fill */
DO:
   ASSIGN {&SELF-NAME}
          RIPTHRSK.QS_Min.
   IF {&SELF-NAME} = 0 OR 
      {&SELF-NAME} > 100 THEN DO:
      MESSAGE "Invalid Q/Share Fill %" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPTHRSK.QS_Limit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.QS_Limit MAIN-WIN
ON LEAVE OF RIPTHRSK.QS_Limit IN FRAME CHILD-UPDATE-FRAME /* Limit */
DO:
   RUN OLQSLimit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPTHRSK.QS_Min
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.QS_Min MAIN-WIN
ON LEAVE OF RIPTHRSK.QS_Min IN FRAME CHILD-UPDATE-FRAME /* Min.Q/S */
DO:
   RUN OLQSMin.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPTHRSK.QS_Ratio[1]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.QS_Ratio[1] MAIN-WIN
ON LEAVE OF RIPTHRSK.QS_Ratio[1] IN FRAME CHILD-UPDATE-FRAME /* Pct_[1] */
DO:
   Assign RIPTHRSK.QS_Ratio[1].
   IF QS_Ratio[1] > 100 THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPTHRSK.QS_Ratio[2]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.QS_Ratio[2] MAIN-WIN
ON LEAVE OF RIPTHRSK.QS_Ratio[2] IN FRAME CHILD-UPDATE-FRAME /* Pct_[2] */
DO:
   Assign RIPTHRSK.QS_Ratio[2].
   IF QS_Ratio[2] > 100 THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPTHRSK.QS_Ratio[3]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.QS_Ratio[3] MAIN-WIN
ON LEAVE OF RIPTHRSK.QS_Ratio[3] IN FRAME CHILD-UPDATE-FRAME /* Pct_[3] */
DO:
   Assign RIPTHRSK.QS_Ratio[3].
   IF QS_Ratio[3] > 100 THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPTHRSK.QS_Ratio[4]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.QS_Ratio[4] MAIN-WIN
ON LEAVE OF RIPTHRSK.QS_Ratio[4] IN FRAME CHILD-UPDATE-FRAME /* Pct_[4] */
DO:
   Assign RIPTHRSK.QS_Ratio[4].
   IF QS_Ratio[4] > 100 THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPTHRSK.QS_Ratio[5]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPTHRSK.QS_Ratio[5] MAIN-WIN
ON LEAVE OF RIPTHRSK.QS_Ratio[5] IN FRAME CHILD-UPDATE-FRAME /* Pct_[5] */
DO:
   Assign RIPTHRSK.QS_Ratio[5].
   IF QS_Ratio[5] > 100 THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME RIPATH.RIPathName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.RIPathName MAIN-WIN
ON ENTRY OF RIPATH.RIPathName IN FRAME MAIN-UPDATE-FRAME /* Name */
DO:
   RUN OEPathName.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.RIPathName MAIN-WIN
ON LEAVE OF RIPATH.RIPathName IN FRAME MAIN-UPDATE-FRAME /* Name */
DO:
   RUN OLPathName.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME SEL_Treaties
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL_Treaties MAIN-WIN
ON ENTRY OF SEL_Treaties IN FRAME MAIN-FRAME
DO:
   RUN DisableButtons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL_Treaties MAIN-WIN
ON VALUE-CHANGED OF SEL_Treaties IN FRAME MAIN-FRAME
DO:
   RUN OVCTreaties.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME RIPATH.Und_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Und_Year MAIN-WIN
ON LEAVE OF RIPATH.Und_Year IN FRAME MAIN-UPDATE-FRAME /* U/Year */
DO:
   ASSIGN RIPATH.Path_Date
          RIPATH.Und_Year.
   IF RIPATH.Und_Year <> YEAR(RIPATH.Path_Date) THEN
         {incl\MsgRNA.i "RI0202"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME RIPATH.UY_Based
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.UY_Based MAIN-WIN
ON VALUE-CHANGED OF RIPATH.UY_Based IN FRAME MAIN-FRAME /* U/year based */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME RIPATH.WXoLimit[1]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.WXoLimit[1] MAIN-WIN
ON LEAVE OF RIPATH.WXoLimit[1] IN FRAME MAIN-UPDATE-FRAME /* Layer #1 */
DO:
   ASSIGN {&SELF-NAME}.
   RUN SetWXoLoss.
   DISPLAY LD_WXoLP2
           LD_WXoLP3
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.WXoLimit[2]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.WXoLimit[2] MAIN-WIN
ON LEAVE OF RIPATH.WXoLimit[2] IN FRAME MAIN-UPDATE-FRAME /* #2 */
DO:
   ASSIGN {&SELF-NAME}.
   RUN SetWXoLoss.
   DISPLAY LD_WXoLP2
           LD_WXoLP3
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.WXoLimit[3]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.WXoLimit[3] MAIN-WIN
ON LEAVE OF RIPATH.WXoLimit[3] IN FRAME MAIN-UPDATE-FRAME /* #3 */
DO:
   ASSIGN {&SELF-NAME}.
   RUN SetWXoLoss.
   DISPLAY LD_WXoLP2
           LD_WXoLP3
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.WXoLPriority
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.WXoLPriority MAIN-WIN
ON LEAVE OF RIPATH.WXoLPriority IN FRAME MAIN-UPDATE-FRAME /* WXoL Priority */
DO:
   ASSIGN {&SELF-NAME}.
   RUN SetWXoLoss.
   DISPLAY LD_WXoLP2
           LD_WXoLP3
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
RUN SetFRame.
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

/* SPECIAL CODE: Replace the following 2 includes by appropriate files */

{insur\re\ripath.msc}               /* MAIN  Table SPECIAL Code - Void file */
&IF DEFINED(CHILD-TABLE) > 0 &THEN
{insur\re\ripthrsk.csc}             /* CHILD Table SPECIAL Code - Void file */
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Accounts MAIN-WIN 
PROCEDURE Accounts :
/* -----------------------------------------------------------
  Purpose: Treaty Accounts
-------------------------------------------------------------*/
DEF VAR LC_TREATY AS CHAR NO-UNDO.
DEF VAR LC_TTY    AS CHAR NO-UNDO.
 
DO WITH FRAME MAIN-FRAME:  
   ASSIGN LC_Treaty    = SEL_Treaties:SCREEN-VALUE
          MAIN-WIN:VISIBLE = no.
   CASE LC_Treaty:
        WHEN "Quota Share"       THEN LC_TTY = "QS".
        WHEN "Own Retention"     THEN LC_TTY = "QS".
        WHEN "Surplus 1"         THEN LC_TTY = "S1".
        WHEN "Surplus 2"         THEN LC_TTY = "S2".
        WHEN "Surplus 3"         THEN LC_TTY = "S3".
        WHEN "Facob 1"           THEN LC_TTY = "F1".
        WHEN "Facob 2"           THEN LC_TTY = "F2".
        WHEN "Facob 3"           THEN LC_TTY = "F3".
        WHEN "Working XoL 1"     THEN LC_TTY = "W1".
        WHEN "Working XoL 2"     THEN LC_TTY = "W2".
        WHEN "Working XoL 3"     THEN LC_TTY = "W3".
        WHEN "Catastrophy XoL 1" THEN LC_TTY = "C1".
        WHEN "Catastrophy XoL 2" THEN LC_TTY = "C2".
        WHEN "Catastrophy XoL 3" THEN LC_TTY = "C3".
        WHEN "Stop Loss 1"       THEN LC_TTY = "L1".
        WHEN "Stop Loss 2"       THEN LC_TTY = "L2".
        WHEN "Stop Loss 3"       THEN LC_TTY = "L3".
   END CASE.

   RUN insur\re\treaty.w (MAIN-REC, LC_TTY, MAIN-WIN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO Bn_Accounts.
   ASSIGN FRAME MAIN-FRAME:Sensitive = yes
          FRAME MAIN-FRAME:Visible = yes.
   APPLY "ENTRY" TO SEL_Treaties IN FRAME MAIN-FRAME.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckEQLimits MAIN-WIN 
PROCEDURE CheckEQLimits :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cFileName AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN lib\GetParam.p ("_SYSTEM.INI", "_DOCUMENTS-DIR", OUTPUT cFileName).
   cFileName = cFileName + "\ri\EQLimits.prn".
   LL_Work = no.
   MESSAGE "This Process will Scan the Current IN FORCE Portfolio" SKIP
           "related to ALL ACTIVE R/I Paths with U/Year = " + STRING(YEAR(TODAY),"9999") SKIP
           "and having EARTHQUAKE Limits." SKIP(1)
           "This Process might take a Long Time to Finish, during" SKIP
           "which you will NOT be able to do any other work!" SKIP(1)
           "        Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work IN WINDOW CURRENT-WINDOW.
   IF NOT LL_Work THEN RETURN "".
   SESSION:SET-WAIT-STATE("General").
   RUN insur\re\ChkEQLim.p.
   SESSION:SET-WAIT-STATE("").
   RUN util\ViewFilD.w (cFileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CHILD-BRW-VAL-CHG MAIN-WIN 
PROCEDURE CHILD-BRW-VAL-CHG :
/* -----------------------------------------------------------
     Purpose:  ON VALUE-CHANGED OF CHILD-BRW
  Parameters:  <none>
       Notes:  placed here to reduce code size in Main Action.
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   {incl\TM-CHVCh.i}
   ASSIGN  Bn_Facultative:Sensitive  = no
           Bn_Accounts:Sensitive     = no
           Bn_Securities:Sensitive   = no
           Bn_UW_Risks:Sensitive     = no.
           
   IF AVAILABLE RIPTHRSK THEN DO:
      IF RIPATH.Path_Status > "1" THEN     /* NOT Pending or Revised */
         ASSIGN B_Add:SENSITIVE    = GL_Develop AND ((GC_UserID = "Nabil") OR (GC_UserID = "Developr"))
                B_Edit:SENSITIVE   = GL_Develop AND ((GC_UserID = "Nabil") OR (GC_UserID = "Developr"))
                B_Delete:SENSITIVE = GL_Develop AND ((GC_UserID = "Nabil") OR (GC_UserID = "Developr")).
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Compute_Total MAIN-WIN 
PROCEDURE Compute_Total :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  Def var i as int no-undo.
  Assign LD_Total = RIPTHRSK.QS_Limit.
  DO i = 1 to 6:
     ASSIGN LD_Total = LD_Total + IF Excluded[i] THEN 0 ELSE Limit[i]. 
  End.
  DISPLAY LD_Total 
     WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyRecord MAIN-WIN 
PROCEDURE CopyRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   BUFFER-COPY MAIN-BUFFER
        EXCEPT MAIN-BUFFER.Class_Code MAIN-BUFFER.Path_Seq MAIN-BUFFER.RIPathName
               MAIN-BUFFER.LinkClass  MAIN-BUFFER.LinkSeq  MAIN-BUFFER.PathType
            TO RIPATH.
   RUN lib\GetCYDes.p (RIPATH.Path_Cur, no, OUTPUT LC_WORK).
   LC_Cur = ENTRY(1, LC_Work).
   DISPLAY {&LIST-2} LC_Cur
      WITH FRAME MAIN-UPDATE-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DisableButtons MAIN-WIN 
PROCEDURE DisableButtons :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   DISABLE B_Add B_Delete B_Edit B_Open B_Order Bn_Facultative
           Bn_UW_Risks Bn_Revise Bn_Lock Bn_Accounts Bn_Securities
           Bn_Duplicate CB_Clofbus Bn_CheckEQLimits Bn_Earthquake Bn_PathRates
      WITH FRAME MAIN-FRAME.
END.
RETURN "".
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Duplicate_Path MAIN-WIN 
PROCEDURE Duplicate_Path :
/* -----------------------------------------------------------
  Purpose:     Duplicate Selected R/I Path to Another.
  Parameters:  <none>
-------------------------------------------------------------*/
  RUN Ask-Question IN DQ-LIB1 ("QS0003", OUTPUT LL_WORK).
  IF NOT LL_WORK THEN RETURN.

  DEF VAR LC_Class    LIKE RIPATH.Class_Code  NO-UNDO.
  DEF VAR LC_FROMCL   LIKE CLOFBUS.Class_Desc NO-UNDO.
  DEF VAR LC_TOCL     LIKE CLOFBUS.Class_Desc NO-UNDO.
  DEF VAR LC_PathKey  AS CHAR FORMAT "X(8)"   NO-UNDO.
  DEF VAR LC_ORGClass LIKE RIPATH.Class_Code  NO-UNDO.
  DEF VAR LC_ORGSeq   LIKE RIPATH.Path_Seq    NO-UNDO.  
  DEF VAR LC_MSG      AS CHAR NO-UNDO.
  DEF VAR LI_NewSeq   LIKE RIPATH.Path_Seq    NO-UNDO.
  DEF VAR LD_NewDate  AS DATE NO-UNDO.
  DEF VAR LI_NewUYear AS INT  NO-UNDO.
  
  DEF BUFFER B-RIPATH   FOR RIPATH.
  DEF BUFFER B-RIPTHRSK FOR RIPTHRSK.
  DEF BUFFER B-RICOBRSK FOR RICOBRSK.
  DEF BUFFER B-TREATY   FOR TREATY.
  DEF BUFFER B-TTYSECUR FOR TTYSECUR.
  DEF BUFFER B-FACULT   FOR FACULT.
  
  ASSIGN LC_ORGClass = RIPATH.Class_Code
         LC_ORGSeq   = RIPATH.Path_Seq
         LC_PathKey  = RIPATH.Class_Code + "-" + string(RIPATH.Path_Seq,"999")
         LC_Class    = LC_ORGClass.

  RUN lib\GetClass.p (LC_Class, no, OUTPUT LC_TOCL).

  MESSAGE "Creating a NEW R/I Path under Class:" SKIP(1)
           LC_TOCL SKIP(2)
          "From Source R/I Path: " + LC_PathKey SKIP(1)
     VIEW-AS ALERT-BOX QUESTION
     BUTTONS YES-NO
     TITLE " Confirm R/I Path Duplication "
     UPDATE LL_CHOICE AS LOGICAL
     IN WINDOW MAIN-WIN.

  IF NOT LL_CHOICE THEN RETURN "ERROR".

  {incl\wait.i}
  Assign LC_WORK = "Duplicating Path: " + LC_PathKey + " - Please wait...,,"
         LC_MSG  = LC_WORK + "Creating R/I Path Record...,".
  RUN lib\Message.p (MAIN-WIN, LC_MSG,
                     MSG-FONT, MSG-COLOR, yes, yes, INPUT-OUTPUT WH_WORK).

  MAKE-DUPL:
  DO TRANSACTION 
     ON ERROR  UNDO MAKE-DUPL, RETURN "ERROR"
     ON ENDKEY UNDO MAKE-DUPL, RETURN "ERROR"
     ON STOP   UNDO MAKE-DUPL, RETURN "ERROR"
     ON QUIT   UNDO MAKE-DUPL, RETURN "ERROR":

     /*** Creating RIPATH Record ***/
     FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.Class_Code = LC_Class
                               NO-LOCK NO-ERROR.
     IF NOT AVAILABLE MAIN-BUFFER 
        THEN ASSIGN LI_NewSeq   = 1
                    LD_NewDate  = DATE(01,01,YEAR(TODAY))
                    LI_NewUYear = YEAR(TODAY).
        ELSE ASSIGN LI_NewSeq   = MAIN-BUFFER.Path_Seq + 1
                    LD_NewDate  = date(month(MAIN-BUFFER.Path_Date), 
                                       day(MAIN-BUFFER.Path_Date),
                                       year(MAIN-BUFFER.Path_Date) + 1)
                    LI_NewUYear = MAIN-BUFFER.Und_Year + 1.

     CREATE  B-RIPATH.
     BUFFER-COPY   RIPATH
              TO B-RIPATH
          ASSIGN B-RIPATH.Class_Code  = LC_Class
                 B-RIPATH.Path_Status = "0"      /* Pending */
                 B-RIPATH.ActivePath  = no
                 B-RIPATH.Path_Seq    = LI_NewSeq
                 B-RIPATH.Path_Date   = LD_NewDate
                 B-RIPATH.Und_Year    = LI_NewUYear
                 B-RIPATH.Last_Bord   = ?.
     IF RIPATH.PathType < "3" THEN
        ASSIGN B-RIPATH.LinkClass = B-RIPATH.Class_Code
               B-RIPATH.LinkSeq   = B-RIPATH.Path_Seq.
     ELSE
        ASSIGN B-RIPATH.LinkClass = RIPATH.LinkClass
               B-RIPATH.LinkSeq   = 0.
     
     MAIN-REC = RECID(B-RIPATH).
    
    /*
    OUTPUT TO VALUE("UploadSNA\Data\RIPATH-" + LC_PathKey + ".txt").
    EXPORT RIPATH.
    OUTPUT CLOSE.
    */

     /*** Creating ALL RIPTHRSK Records OF RIPATH ***/
     Assign LC_MSG  = LC_WORK + "Creating R/I Path Risk Categories...,".
     RUN lib\Message.p (MAIN-WIN, LC_MSG,
                        MSG-FONT, MSG-COLOR, yes, yes, INPUT-OUTPUT WH_WORK).
     
     /*OUTPUT TO VALUE("UploadSNA\Data\RIPTHRSK-" + LC_PathKey + ".txt").*/
     
     FOR EACH RIPTHRSK WHERE RIPTHRSK.Class_Code = LC_ORGClass
                         AND RIPTHRSK.Path_Seq   = LC_ORGSeq NO-LOCK:
         CREATE      B-RIPTHRSK.
         BUFFER-COPY   RIPTHRSK
                  TO B-RIPTHRSK
              ASSIGN B-RIPTHRSK.Class_Code = B-RIPATH.Class_Code
                     B-RIPTHRSK.Path_Seq   = B-RIPATH.Path_Seq
                     B-RIPTHRSK.Details    = RIPTHRSK.Details
                     B-RIPTHRSK.Exclusions = RIPTHRSK.Exclusions.
     
         /*EXPORT RIPTHRSK.     */
     END.
     
     /*OUTPUT CLOSE.*/

     /*** Creating ALL RICOBRSK Records OF RIPTHRSK OF RIPATH ***/
     Assign LC_MSG  = LC_WORK + "Creating Path Risk Relations to U/W Risks...,".
     RUN lib\Message.p (MAIN-WIN, LC_MSG,
                        MSG-FONT, MSG-COLOR, yes, yes, INPUT-OUTPUT WH_WORK).              
     /*OUTPUT TO VALUE("UploadSNA\Data\RICOBRSK-" + LC_PathKey + ".txt").*/
     
     FOR EACH RICOBRSK WHERE RICOBRSK.Class_Code = LC_ORGClass
                         AND RICOBRSK.Path_Seq   = LC_ORGSeq
                         USE-INDEX RICOBRSK NO-LOCK:
         CREATE      B-RICOBRSK.
         BUFFER-COPY   RICOBRSK
                  TO B-RICOBRSK
              ASSIGN B-RICOBRSK.Class_Code = B-RIPATH.Class_Code
                     B-RICOBRSK.Path_Seq   = B-RIPATH.Path_Seq.
     
         /*EXPORT RICOBRSK.*/
     
     END. 

     /*OUTPUT CLOSE.*/

     /*** Creating ALL TREATY Account Records OF RIPATH ***/
     Assign LC_MSG  = LC_WORK + "Creating Treaty Accounts...,".
     RUN lib\Message.p (MAIN-WIN, LC_MSG,
                        MSG-FONT, MSG-COLOR, yes, yes, INPUT-OUTPUT WH_WORK).              
     
     /*OUTPUT TO VALUE("UploadSNA\Data\TREATY-" + LC_PathKey + ".txt").*/

     FOR EACH TREATY WHERE TREATY.Class_Code = LC_ORGClass
                       AND TREATY.Path_Seq   = LC_ORGSeq NO-LOCK:
         CREATE      B-TREATY.
         BUFFER-COPY   TREATY
                  TO B-TREATY
              ASSIGN B-TREATY.Class_Code = B-RIPATH.Class_Code
                     B-TREATY.Path_Seq   = B-RIPATH.Path_Seq.
        /*EXPORT TREATY.*/

     END.

     /*OUTPUT CLOSE.*/

     /*** Creating ALL TTYSECUR Security Records OF RIPATH ***/
     Assign LC_MSG  = LC_WORK + "Creating Treaty Securities...,".
     RUN lib\Message.p (MAIN-WIN, LC_MSG,
                        MSG-FONT, MSG-COLOR, yes, yes, INPUT-OUTPUT WH_WORK).              
     
     /*OUTPUT TO VALUE("UploadSNA\Data\TTYSECUR-" + LC_PathKey + ".txt").*/

     FOR EACH TTYSECUR WHERE TTYSECUR.Class_Code = LC_ORGClass
                         AND TTYSECUR.Path_Seq   = LC_ORGSeq NO-LOCK:
         CREATE      B-TTYSECUR.
         BUFFER-COPY   TTYSECUR
                  TO B-TTYSECUR
              ASSIGN B-TTYSECUR.Class_Code = B-RIPATH.Class_Code
                     B-TTYSECUR.Path_Seq   = B-RIPATH.Path_Seq.
     
        /*EXPORT TTYSECUR.*/

     END.

     /*OUTPUT CLOSE.*/

  END.
  ASSIGN LC_Show = "2"
         CB_Show = "2- Pending/Revised R/I Paths" 
         MAIN-BRW:TOOLTIP IN FRAME MAIN-FRAME = LC_FilterClass + " Pending/Revised Paths"
         LC_PathFrom      = "0"
         LC_PathStatus    = "1".
  DISPLAY CB_Show WITH FRAME MAIN-FRAME.
  RUN lib\Message.p (MAIN-WIN, "",
                     MSG-FONT, MSG-COLOR, yes, yes, INPUT-OUTPUT WH_WORK).              

  MESSAGE "R/I Path: " B-RIPATH.Class_Code + "-" + 
                string(B-RIPATH.Path_Seq,"999") SKIP(1)
          "was Susccessfuly Duplicated from"  SKIP(1)
          "R/I Path: " + LC_PathKey           SKIP(1)
     VIEW-AS ALERT-BOX INFORMATION.

RETURN "".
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
  DISPLAY LC_L1Header LC_L2Header LC_L3Header LC_SnHeader LC_FnHeader LD_Total 
          LC_Cur1 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE RIPATH THEN 
    DISPLAY RIPATH.PathType RIPATH.ActivePath RIPATH.Quota_Share RIPATH.Class_Code 
          RIPATH.Path_Seq RIPATH.RIPathName RIPATH.HeaderName 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE RIPTHRSK THEN 
    DISPLAY RIPTHRSK.Risk_ID RIPTHRSK.Descr RIPTHRSK.QS_Ratio[1] 
          RIPTHRSK.QS_Ratio[2] RIPTHRSK.QS_Ratio[3] RIPTHRSK.QS_Ratio[4] 
          RIPTHRSK.QS_Ratio[5] RIPTHRSK.Details RIPTHRSK.Exclusions 
          RIPTHRSK.QS_Limit RIPTHRSK.Corridor RIPTHRSK.QS_Min RIPTHRSK.QSFillPct 
          RIPTHRSK.Excluded[1] RIPTHRSK.Limit[1] RIPTHRSK.Excluded[2] 
          RIPTHRSK.Limit[2] RIPTHRSK.Excluded[3] RIPTHRSK.Limit[3] 
          RIPTHRSK.Excluded[4] RIPTHRSK.Limit[4] RIPTHRSK.Excluded[5] 
          RIPTHRSK.Limit[5] RIPTHRSK.Excluded[6] RIPTHRSK.Limit[6] 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE RIPTHRSK.Risk_ID RIPTHRSK.Descr RIPTHRSK.QS_Ratio[1] 
         RIPTHRSK.QS_Ratio[2] RIPTHRSK.QS_Ratio[3] RIPTHRSK.QS_Ratio[4] 
         RIPTHRSK.QS_Ratio[5] RIPTHRSK.Details RIPTHRSK.Exclusions 
         RIPTHRSK.QS_Limit RIPTHRSK.Corridor RIPTHRSK.QS_Min RIPTHRSK.QSFillPct 
         RIPTHRSK.Excluded[1] RIPTHRSK.Excluded[2] RIPTHRSK.Excluded[3] 
         RIPTHRSK.Excluded[4] RIPTHRSK.Excluded[5] RIPTHRSK.Excluded[6] 
         B_OK_CHILD B_Cancel_CHILD BN_First_Child BN_Prev_Child BN_Next_Child 
         BN_Last_Child B_HELP_CHILD RECT-2 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  FRAME CHILD-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY CB_Clofbus CB_Show SEL_Treaties LL_EQLimit LC_ClassType LC_Hdr-3 
          LC_Class LC_CurDesc LC_Status1 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE RIPATH THEN 
    DISPLAY RIPATH.PathType RIPATH.UY_Based RIPATH.ActivePath RIPATH.RIPathName 
          RIPATH.Path_Date RIPATH.Loss_Advice RIPATH.Nbr_Acc RIPATH.CashLoss 
          RIPATH.Last_Bord 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         CB_Clofbus CB_Show MAIN-BRW SEL_Treaties CHILD-BRW LINK-BRW 
         Bn_Accounts Bn_Securities RIPATH.PathType RIPATH.UY_Based 
         Bn_Facultative RIPATH.ActivePath Bn_UW_Risks LL_EQLimit LC_ClassType 
         Bn_Lock Bn_Revise 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_Class2 LC_Status LC_Cur LD_WXoLP2 LD_CXoLP2 LD_WXoLP3 LD_CXoLP3 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE RIPATH THEN 
    DISPLAY RIPATH.Class_Code RIPATH.Path_Seq RIPATH.PathType RIPATH.RIPathName 
          RIPATH.LinkClass RIPATH.LinkSeq RIPATH.HeaderName RIPATH.Bord_Frq 
          RIPATH.Path_Date RIPATH.Und_Year RIPATH.UY_Based RIPATH.PremiumMode 
          RIPATH.Path_Cur RIPATH.Use_MPL RIPATH.Nbr_Acc RIPATH.Loss_Advice 
          RIPATH.CashLoss RIPATH.Quota_Share RIPATH.QS_AccBus RIPATH.Surplus[1] 
          RIPATH.Surplus[2] RIPATH.Surplus[3] RIPATH.Facob_Mode[1] 
          RIPATH.Facob_Lines[1] RIPATH.Facob_ABP[1] RIPATH.Facob_Type[1] 
          RIPATH.Facob_Mode[2] RIPATH.Facob_Lines[2] RIPATH.Facob_ABP[2] 
          RIPATH.Facob_Type[2] RIPATH.Facob_Mode[3] RIPATH.Facob_Lines[3] 
          RIPATH.Facob_ABP[3] RIPATH.Facob_Type[3] RIPATH.WXoLimit[1] 
          RIPATH.WXoLPriority RIPATH.CXoLimit[1] RIPATH.CXoLPriority 
          RIPATH.SLMinLR RIPATH.SLMaxLR[1] RIPATH.WXoLimit[2] RIPATH.CXoLimit[2] 
          RIPATH.SLMaxLR[2] RIPATH.WXoLimit[3] RIPATH.CXoLimit[3] 
          RIPATH.SLMaxLR[3] RIPATH.Last_Bord RIPATH.WXoLType 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE RIPATH.Class_Code RIPATH.PathType RIPATH.RIPathName RIPATH.LinkClass 
         RIPATH.LinkSeq RIPATH.HeaderName RIPATH.Bord_Frq RIPATH.Path_Date 
         RIPATH.Und_Year RIPATH.UY_Based RIPATH.PremiumMode RIPATH.Path_Cur 
         RIPATH.Use_MPL RIPATH.Nbr_Acc RIPATH.Loss_Advice RIPATH.CashLoss 
         RIPATH.Quota_Share RIPATH.QS_AccBus RIPATH.Surplus[1] 
         RIPATH.Surplus[2] RIPATH.Surplus[3] RIPATH.Facob_Mode[1] 
         RIPATH.Facob_Mode[2] RIPATH.Facob_Mode[3] RIPATH.WXoLimit[1] 
         RIPATH.WXoLPriority RIPATH.CXoLimit[1] RIPATH.CXoLPriority 
         RIPATH.SLMinLR RIPATH.SLMaxLR[1] RIPATH.WXoLimit[2] RIPATH.CXoLimit[2] 
         RIPATH.SLMaxLR[2] RIPATH.WXoLimit[3] RIPATH.CXoLimit[3] 
         RIPATH.SLMaxLR[3] RIPATH.WXoLType B_OK_MAIN B_Cancel_MAIN 
         BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EQLimits MAIN-WIN 
PROCEDURE EQLimits :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN insur\re\EQLimits.w (BUFFER RIPATH).
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-WIN 
PROCEDURE ErrorMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
{incl\ErrorMsg.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Excl-Val-Chg MAIN-WIN 
PROCEDURE Excl-Val-Chg :
/* -----------------------------------------------------------
     Purpose:  ON VALUE-CHANGED OF SURPLUS Excluded Check Box
  Parameters:  <none>
       Notes:  placed here to reduce code size in Main Action.
-------------------------------------------------------------*/
  IF RIPTHRSK.Excluded[LI_WORK]
     THEN Assign Limit[LI_WORK] = 0.
     ELSE Assign Limit[LI_WORK] = QS_Limit * RIPATH.Surplus[LI_WORK].
  RUN Compute_Total.
  Display Limit[LI_WORK]
          LD_Total
     WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE F-Excl-Val-Chg MAIN-WIN 
PROCEDURE F-Excl-Val-Chg :
/* -----------------------------------------------------------
     Purpose:  ON VALUE-CHANGED OF FACOB Excluded Check Box
  Parameters:  <none>
       Notes:  placed here to reduce code size in Main Action.
-------------------------------------------------------------*/
  IF RIPTHRSK.Excluded[LI_WORK]
     THEN Assign Limit[LI_WORK] = 0.
     ELSE Assign Limit[LI_WORK] = IF RIPATH.Facob_Lines[LI_WORK - 3] > 0 
                               THEN QS_Limit * RIPATH.Facob_Lines[LI_WORK - 3] 
                               ELSE 0.
  RUN Compute_Total.
  Display Limit[LI_WORK]
          LD_Total
     WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Facultative MAIN-WIN 
PROCEDURE Facultative :
/* -----------------------------------------------------------
  Purpose:  CoB Facultative Strategies
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:   
   ASSIGN MAIN-WIN:VISIBLE = no.
   RUN insur\re\facult.w (RIPATH.Class_Code, MAIN-WIN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO Bn_Facultative.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Lock_Path MAIN-WIN 
PROCEDURE Lock_Path :
/* -------------------------------------------------------------------
   Purpose:  Lock R/I Path by Changing its Status as following:
                                              --BUTTONS--
    Status Description Action                 Lock Unlock Notes Active
    ------ ----------- ---------------------- ---- ------ ----- ------
      0    Pending     Control Path Structure X(2)        if OK   No
      1    Revised     Revise Path Cessions   X(4)        if OK   No
      2    Tentative                          X(1)  X(3)          Yes
      3    Locked                                                 Yes
      4    Conrolled   Lock                   X(3)                Yes
      6    Old Path                                               No
      9    Closed                                                 No
   ------------------------------------------------------------------- */
DEF VAR LC_Msg      AS CHAR   NO-UNDO.

RUN Ask-Question IN DQ-LIB1 ("QS0002", OUTPUT LL_WORK).
IF NOT LL_WORK THEN RETURN.
DO-LOCK:
DO TRANSACTION
   ON ERROR  UNDO, LEAVE DO-LOCK
   ON ENDKEY UNDO, LEAVE DO-LOCK
   ON QUIT   UNDO, LEAVE DO-LOCK
   ON STOP   UNDO, LEAVE DO-LOCK:
  LC_Msg = "*** LOCKING R/I Path: " + RIPATH.Class_Code + "-" +
                 STRING(RIPATH.Path_Seq,"999") + " STARTED ***".
  RUN SysLog IN DQ-LIB1 (LC_Msg).
  RUN DBSysLog IN DQ-LIB1 ("R/I", "LockPath", 55, LC_Msg).
  /** Check R/I Path Integrity **/
  ASSIGN MAIN-WIN:SENSITIVE = no.
  RUN insur\re\RIStruct.p(MAIN-REC).
  LL_Work = (RETURN-VALUE = "ERROR").
  ASSIGN MAIN-WIN:SENSITIVE = yes
         LC_Msg = " - PATH STRUCTURE CONTROL: " + 
                  (IF LL_Work THEN "With Errors." ELSE "OK.").
  RUN SysLog IN DQ-LIB1 (LC_Msg).
  IF LL_Work THEN UNDO, LEAVE DO-LOCK.

  IF RIPATH.Path_Status = "0" THEN DO: 
     /* CURRENTLY PENDING - Control Path Structure and
                            IF OK Then Force Status to TENTATIVE "2", 
                                  Else Leave Status as PENDING   "0"   */
     FIND RIPATH WHERE RECID(RIPATH) = MAIN-REC EXCLUSIVE NO-WAIT NO-ERROR.
     IF NOT AVAILABLE RIPATH THEN DO:
        MESSAGE "R/I Path Currently Locked by Another User" SKIP
                "Please Try Sometimes Later."
          VIEW-AS ALERT-BOX INFORMATION.
        UNDO, LEAVE DO-LOCK.
     END.
     ASSIGN RIPATH.Path_Status = "2"            /* Tentative */
            RIPATH.ActivePath  = yes
            LC_Msg = " - Status: PENDING -> TENTATIVE.".
     RUN SysLog IN DQ-LIB1 (LC_Msg).
     FIND RIPATH WHERE RECID(RIPATH) = MAIN-REC NO-LOCK NO-ERROR.
  END.
  ELSE DO:
     IF RIPATH.Path_Status = "1" THEN DO: 
        /* CURRENTLY REVISED - Structure OK, Control Cessions
                               IF OK Then Force Status to CONTROLLED "4", 
                                     Else Leave Status as PENDING    "1"  */
        ASSIGN MAIN-WIN:SENSITIVE = no.
        RUN insur\re\RIRevise.p(MAIN-REC).
        LL_Work = (RETURN-VALUE = "ERROR").
        ASSIGN MAIN-WIN:SENSITIVE = yes
               LC_Msg = " - CESSIONS REVISED: " + 
                        (IF LL_Work THEN "With Errors." ELSE "No Error.").
        RUN SysLog IN DQ-LIB1 (LC_Msg).
        IF LL_Work THEN UNDO, LEAVE DO-LOCK.
     END.

     FIND RIPATH WHERE RECID(RIPATH) = MAIN-REC EXCLUSIVE NO-WAIT NO-ERROR.
     IF NOT AVAILABLE RIPATH THEN DO:
        MESSAGE "R/I Path Currently Locked by Another User" SKIP
                "Please Try Sometimes Later."
          VIEW-AS ALERT-BOX INFORMATION.
        UNDO, LEAVE DO-LOCK.
     END.
     LL_Work = no.
     MESSAGE "You are About to LOCK the  R/I Path" SKIP(1)
             "Named:" RIPATH.RIPathName            SKIP(1)
             "which means you will not be able to" SKIP
             "Change its Layers and their Limits," SKIP
             "     Would you like to Proceed?"     SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Please Read Carefully and Reply..."
      UPDATE LL_Work.
     IF LL_WORK THEN DO:
        IF RIPATH.Path_Status = "1" THEN
           ASSIGN RIPATH.Path_Status = "4"    /* CONTROLLED = REVISED THEN LOCKED */
                  RIPATH.ActivePath  = yes
                  LC_Msg = " - Status: REVISED -> CONTROLLED.".
        ELSE
           ASSIGN RIPATH.Path_Status = "3"    /* TENTATIVE THEN LOCKED */
                  RIPATH.ActivePath  = yes
                  LC_Msg = " - Status: TENTATIVE -> LOCKED.".
        RUN SysLog IN DQ-LIB1 (LC_Msg).
        /* Now Close all Previous Not Closed R/I Paths */
        FOR EACH MAIN-BUFFER WHERE MAIN-BUFFER.Class_Code  = RIPATH.Class_Code
                               AND MAIN-BUFFER.Path_Seq    < RIPATH.Path_Seq
                               AND MAIN-BUFFER.Path_Status < "5":
            ASSIGN MAIN-BUFFER.Path_Status = "6"     /* OLD PATH */
                   MAIN-BUFFER.ActivePath  = no.
                   LC_Msg = "    - R/I Path: " + MAIN-BUFFER.Class_Code + "-" +
                            STRING(MAIN-BUFFER.Path_Seq,"999") + " FLAGGED AS OLD.".
            RUN SysLog IN DQ-LIB1 (LC_Msg).
            RELEASE MAIN-BUFFER.
        END.
     END.
     FIND RIPATH WHERE RECID(RIPATH) = MAIN-REC NO-LOCK NO-ERROR.
  END.
  ASSIGN LC_Show = "1"
         CB_Show = "1- Active R/I Paths Only"
         MAIN-BRW:TOOLTIP IN FRAME MAIN-FRAME = LC_FilterClass + " Active R/I Paths"
         LC_PathFrom      = "2"
         LC_PathStatus    = "4"
         LC_Msg = "*** LOCKING R/I Path: " + RIPATH.Class_Code + "-" +
                  STRING(RIPATH.Path_Seq,"999") + " DONE ***".
  RUN SysLog IN DQ-LIB1 (LC_Msg).
  RUN DBSysLog IN DQ-LIB1 ("R/I", "LockPath", 55, LC_Msg).
  DISPLAY CB_Show WITH FRAME MAIN-FRAME.
  RUN Open_Query.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MAIN-BRW-VAL-CHG MAIN-WIN 
PROCEDURE MAIN-BRW-VAL-CHG :
/* -----------------------------------------------------------
     Purpose:  ON VALUE-CHANGED OF MAIN-BRW
       Notes:  placed here to reduce code size in Main Action.
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   {incl\TM-MNVCh.i}
   IF AVAILABLE RIPATH THEN DO:
      IF RIPATH.Path_Status < "2" THEN        /* Pending or Revised */
         ASSIGN B_Edit:SENSITIVE      = (ENTRY(1,B_Edit:PRIVATE-DATA) = "1")
                B_Delete:SENSITIVE    = (ENTRY(1,B_Delete:PRIVATE-DATA) = "1").
      ELSE 
         ASSIGN B_Edit:SENSITIVE      = GL_Develop
                B_Delete:SENSITIVE    = no.
      ASSIGN Bn_UW_Risks:SENSITIVE = yes
             Bn_Revise:SENSITIVE   = (RIPATH.Path_Status = "2") AND
                                     (ENTRY(1,Bn_Revise:PRIVATE-DATA) = "1")
             Bn_Lock:SENSITIVE     = (RIPATH.Path_Status < "3") AND
                                     (ENTRY(1,Bn_Lock:PRIVATE-DATA) = "1")
             CHILD-BRW:TOOLTIP     = RIPATH.RIPathName + " Risk Categories"
             SEL_Treaties:TOOLTIP  = RIPATH.RIPathName + " Treaties"
             Bn_Facultative:TOOLTIP = LC_Class + " Facultative Strategies"
             Bn_Lock:TOOLTIP = "Lock " + RIPATH.RIPathName + " Path"
             Bn_Revise:TOOLTIP = "Unlock " + RIPATH.RIPathName + " Path"
             Bn_UW_Risks:TOOLTIP = "Relate " + RIPATH.RIPathName + " Risks"
             Bn_Earthquake:SENSITIVE = (ENTRY(1,Bn_Earthquake:PRIVATE-DATA) = "1") AND
                                       LL_EQlimit
             Bn_PathRates:SENSITIVE = (ENTRY(1,Bn_PathRates:PRIVATE-DATA) = "1") AND
                                      (RIPATH.PremiumMode <> "")
             Bn_CheckEQLimits:SENSITIVE = (ENTRY(1,Bn_CheckEQLimits:PRIVATE-DATA) = "1") AND
                                          LL_EQlimit
             RIPTHRSK.Descr:LABEL IN BROWSE CHILD-BRW = RIPATH.RIPathName + " Risks".
      
      
IF LC_ClassType = "H" THEN
         Bn_PathRates:LABEL = "R/I Path Premiums...".
      ELSE
         Bn_PathRates:LABEL = "R/I Path Rates...".
      IF RIPATH.PathType > "1" THEN DO:
         IF RIPATH.PathType = "2" THEN DO:
            OPEN QUERY LINK-BRW
                   FOR EACH B-RIPATH WHERE B-RIPATH.PathType = "3"
                                       AND B-RIPATH.LinkClass = RIPATH.Class_Code
                                       AND B-RIPATH.LinkSeq = RIPATH.Path_Seq NO-LOCK.
            ASSIGN B-RIPATH.RIPathName:LABEL IN BROWSE LINK-BRW = "Child Path Name"
                   B-RIPATH.RIPathName:COLUMN-BGCOLOR IN BROWSE LINK-BRW = 14
                   LINK-BRW:HELP = "Children Path(s)".
         END.
         ELSE DO:
            OPEN QUERY LINK-BRW
                   FOR EACH B-RIPATH WHERE B-RIPATH.Class_Code = RIPATH.LinkClass
                                       AND B-RIPATH.Path_Seq = RIPATH.LinkSeq NO-LOCK.
            ASSIGN B-RIPATH.RIPathName:LABEL IN BROWSE LINK-BRW = "Header Path Name"
                   B-RIPATH.RIPathName:COLUMN-BGCOLOR IN BROWSE LINK-BRW = 15
                   LINK-BRW:HELP = "Header R/I Path".
         END.
         DISPLAY RIPATH.LinkClass RIPATH.LinkSeq RIPATH.HeaderName LINK-BRW
            WITH FRAME MAIN-FRAME.
         ENABLE LINK-BRW.
      END.
      ELSE DO:
         CLOSE QUERY LINK-BRW.
         HIDE RIPATH.LinkClass RIPATH.LinkSeq RIPATH.HeaderName LINK-BRW.
      END.
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      ASSIGN Bn_Accounts:SENSITIVE    = no
             Bn_Duplicate:SENSITIVE   = no
             Bn_UW_Risks:SENSITIVE    = no
             Bn_Facultative:SENSITIVE = no
             Bn_Lock:SENSITIVE        = no
             Bn_Revise:SENSITIVE      = no
             Bn_Securities:SENSITIVE  = no
             Bn_UW_Risks:SENSITIVE    = no
             Bn_CheckEQLimits:SENSITIVE = no
             Bn_Earthquake:SENSITIVE  = no
             Bn_Facultative:TOOLTIP   = ""
             Bn_Lock:TOOLTIP          = ""
             Bn_UW_Risks:TOOLTIP      = ""
             Bn_Revise:TOOLTIP        = ""             
             CHILD-BRW:TOOLTIP        = "No Path is Selected"
             SEL_Treaties:TOOLTIP     = "No Path is Selected"
             RIPTHRSK.Descr:LABEL IN BROWSE CHILD-BRW = CHILD-BRW:TOOLTIP.
      OPEN QUERY CHILD-BRW
             FOR EACH {&CHILD-TABLE}
                 WHERE RIPTHRSK.Class_Code = ?
                   AND RIPTHRSK.Path_Seq   = ? NO-LOCK.
      ASSIGN SEL_Treaties:LIST-ITEMS = "".
      DISPLAY SEL_Treaties.
      HIDE LC_CurDesc        RIPATH.Path_Date  RIPATH.UY_Based    RIPATH.Nbr_Acc
           RIPATH.CashLoss   RIPATH.Last_Bord  RIPATH.Loss_Advice LC_Status1
           RIPATH.PathType   RIPATH.LinkClass  RIPATH.LinkSeq     LC_Class LC_ClassType
           RIPATH.RIPathName RIPATH.HeaderName RIPATH.ActivePath  LINK-BRW. 
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OEMainBrowse MAIN-WIN 
PROCEDURE OEMainBrowse :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   Assign CB_Clofbus:SENSITIVE   = yes
          CB_ClofBus:INNER-LINES = MINIMUM(20, NUM-ENTRIES(CB_ClofBus:LIST-ITEMS))
          Bn_Duplicate:SENSITIVE = (AVAILABLE RIPATH) AND
                                   (ENTRY(1,Bn_Duplicate:PRIVATE-DATA) = "1").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OEPathName MAIN-WIN 
PROCEDURE OEPathName :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   ASSIGN RIPATH.PathType:SENSITIVE = yes.
   APPLY "VALUE-CHANGED" TO RIPATH.PathType.
   ASSIGN RIPATH.PathType:SENSITIVE = yes
          RIPATH.PremiumMode:SENSITIVE = (LC_CLassType <> "").
   IF LC_Action          = "Edit" AND
      RIPATH.Path_Status = "0"    AND      /* Pending */ 
      RIPATH.PathType    = "2"    AND      /* Header  */
      CAN-FIND(FIRST MAIN-BUFFER WHERE MAIN-BUFFER.PathType  = "3" /* Has Children */
                                   AND MAIN-BUFFER.LinkClass = RIPATH.Class_Code
                                   AND MAIN-BUFFER.LinkSeq   = RIPATH.Path_Seq)
      THEN ASSIGN RIPATH.PathType:SENSITIVE = no.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OHLinkClass MAIN-WIN 
PROCEDURE OHLinkClass :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   LC_Work = "".
   RUN help\RIHeadr.w (False, INPUT-OUTPUT LC_WORK).
   IF LC_Work <> "" THEN DO:
      ASSIGN RIPATH.LinkClass:SCREEN-VALUE = SUBSTR(ENTRY(1,LC_Work),1,3)
             RIPATH.LinkSeq:SCREEN-VALUE = SUBSTR(ENTRY(1,LC_Work),4,3)
             RIPATH.HeaderName:SCREEN-VALUE = ENTRY(2,LC_Work).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OLClass MAIN-WIN 
PROCEDURE OLClass :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   FIND CLOFBUS WHERE CLOFBUS.Class_Code = 
                      RIPATH.Class_Code:SCREEN-VALUE NO-LOCK NO-ERROR.
   IF AVAILABLE CLOFBUS THEN
      ASSIGN RIPATH.Class_Code
             LC_Class2  = CLOFBUS.Class_Desc.
   ELSE DO:
      ASSIGN LC_Class2:SCREEN-VALUE = "Invalid Class of Business".
      RETURN "ERROR".
   END.   
   DISPLAY LC_Class2
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.      
   FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.Class_Code = 
                                     RIPATH.Class_Code NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER THEN
      ASSIGN RIPATH.Path_Seq = 1.
   ELSE DO:
      IF MAIN-BUFFER.Path_Status <> "3" THEN DO:    /* NOT LOCKED */
         RUN ErrorMsg("You may not Create another Path as Long as the Previous one is Not Locked").
         RETURN "ERROR".
      END.
      ASSIGN RIPATH.Path_Seq = MAIN-BUFFER.Path_Seq + 1.
   END.

   DISPLAY RIPATH.Path_Seq
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.      
   ASSIGN RIPATH.Class_Code:SENSITIVE = no.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OLHeaderName MAIN-WIN 
PROCEDURE OLHeaderName :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   IF RIPATH.HeaderName:SCREEN-VALUE = "" THEN DO:
      MESSAGE "R/I Header Name is Mandatory"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN RIPATH.HeaderName.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OLLinkClass MAIN-WIN 
PROCEDURE OLLinkClass :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   ASSIGN RIPATH.LinkClass.
   RUN lib\GetClass.p (RIPATH.LinkClass, yes, OUTPUT LC_Work).
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO RIPATH.LinkClass.
      RETURN "ERROR".
   END.
   FIND MAIN-BUFFER WHERE MAIN-BUFFER.Class_Code = RIPATH.LinkClass
                      AND MAIN-BUFFER.Path_Seq   = RIPATH.LinkSeq NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER THEN DO:
      APPLY "ENTRY" TO RIPATH.LinkSeq.
   END.
   ELSE DO:
      IF MAIN-BUFFER.PathType <> "2" OR
         MAIN-BUFFER.Path_Status <> "0" THEN
         APPLY "ENTRY" TO RIPATH.LinkSeq.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OLPathDate MAIN-WIN 
PROCEDURE OLPathDate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   ASSIGN RIPATH.Path_Date NO-ERROR.
   IF ERROR-STATUS:ERROR OR 
      RIPATH.Path_Date = ? THEN DO:
      RUN ErrorMsg("Invalid Eddective Date!").
      RETURN "ERROR".
   END.
   ASSIGN RIPATH.Und_Year = YEAR(RIPATH.Path_Date).
   DISPLAY RIPATH.Und_Year
      WITH FRAME MAIN-UPDATE-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OLPathName MAIN-WIN 
PROCEDURE OLPathName :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   IF RIPATH.RIPathName:SCREEN-VALUE = "" THEN DO:
      RUN ErrorMsg ("R/I Path Name is Mandatory").
      RETURN "ERROR".
   END.
   ASSIGN RIPATH.RIPathName.
   IF RIPATH.PathType = "1" THEN
      ASSIGN RIPATH.HeaderName = RIPATH.RIPathName
             RIPATH.HeaderName:SCREEN-VALUE = RIPATH.RIPathName.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OLPathType MAIN-WIN 
PROCEDURE OLPathType :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:   
   ASSIGN RIPATH.PathType.
   CASE RIPATH.PathType:
        WHEN "1" OR WHEN "2" THEN DO:
            ASSIGN RIPATH.LinkClass  = RIPATH.Class_Code
                   RIPATH.LinkSeq    = RIPATH.Path_Seq
                   RIPATH.LinkClass:SENSITIVE  = no
                   RIPATH.LinkSeq:SENSITIVE    = no
                   RIPATH.HeaderName:SENSITIVE = (RIPATH.PathType = "2")
                   RIPATH.Path_Date:SENSITIVE  = yes
                   RIPATH.Path_Cur:SENSITIVE   = yes
                   RIPATH.Und_Year:SENSITIVE   = yes
                   RIPATH.UY_Based:SENSITIVE   = yes.
         END.
        OTHERWISE DO:
            ASSIGN RIPATH.LinkClass:SENSITIVE  = yes
                   RIPATH.LinkSeq:SENSITIVE    = yes
                   RIPATH.HeaderName:SENSITIVE = no
                   RIPATH.Path_Date:SENSITIVE  = no 
                   RIPATH.Path_Cur:SENSITIVE   = no 
                   RIPATH.Und_Year:SENSITIVE   = no 
                   RIPATH.UY_Based:SENSITIVE   = no.
         END.
   END CASE.
   IF LC_Action = "Edit" AND 
      RIPATH.Path_Status <> "0" THEN
      ASSIGN RIPATH.LinkClass:SENSITIVE  = no
             RIPATH.LinkSeq:SENSITIVE    = no.
   DISPLAY RIPATH.LinkClass
           RIPATH.LinkSeq
           RIPATH.HeaderName
      WITH FRAME MAIN-UPDATE-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OLQSLimit MAIN-WIN 
PROCEDURE OLQSLimit :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME CHILD-UPDATE-FRAME:
   ASSIGN RIPTHRSK.QS_Limit
          Limit[1] = QS_Limit * RIPATH.Surplus[1]
          Limit[2] = QS_Limit * Surplus[2]
          Limit[3] = QS_Limit * Surplus[3].
   IF Facob_Lines[1] > 0 THEN Limit[4] = QS_Limit * Facob_Lines[1].
   IF Facob_Lines[2] > 0 THEN Limit[5] = QS_Limit * Facob_Lines[2].
   IF Facob_Lines[3] > 0 THEN Limit[6] = QS_Limit * Facob_Lines[3].
   DISPLAY Limit[1] Limit[2] Limit[3]
           Limit[4] Limit[5] Limit[6]          
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
   RUN Compute_Total.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OLQSMin MAIN-WIN 
PROCEDURE OLQSMin :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME CHILD-UPDATE-FRAME:
   ASSIGN RIPTHRSK.QSFillPct
          RIPTHRSK.QS_Limit
          RIPTHRSK.QS_Min.
   IF RIPTHRSK.QS_Min > RIPTHRSK.QS_Limit THEN DO:
      MESSAGE "Minimum Quota-Share Cession Cannot Exceed Limit!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OLRiskDesc MAIN-WIN 
PROCEDURE OLRiskDesc :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME CHILD-UPDATE-FRAME:
   ASSIGN RIPTHRSK.Excluded[1]:Sensitive = IF RIPATH.Surplus[1] = 0 THEN no ELSE yes
          RIPTHRSK.Excluded[2]:Sensitive = IF RIPATH.Surplus[2] = 0 THEN no ELSE yes
          RIPTHRSK.Excluded[3]:Sensitive = IF RIPATH.Surplus[3] = 0 THEN no ELSE yes
          RIPTHRSK.Excluded[4]:Sensitive = RIPATH.Facob_Mode[1]
          Limit[4]:Sensitive    = RIPATH.Facob_Mode[1] AND (RIPATH.Facob_Lines[1] = 0)
          RIPTHRSK.Excluded[5]:Sensitive = RIPATH.Facob_Mode[2]
          Limit[5]:Sensitive    = RIPATH.Facob_Mode[2] AND (RIPATH.Facob_Lines[2] = 0)
          RIPTHRSK.Excluded[6]:Sensitive = RIPATH.Facob_Mode[3]
          Limit[6]:Sensitive    = RIPATH.Facob_Mode[3] AND (RIPATH.Facob_Lines[3] = 0).
   Run Compute_Total.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OnEntryOfChild MAIN-WIN 
PROCEDURE OnEntryOfChild :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN Bn_Duplicate:SENSITIVE = no
          CB_Clofbus:SENSITIVE = no
          Bn_Revise:SENSITIVE = no
          Bn_CheckEQLimits:SENSITIVE = no
          Bn_Earthquake:SENSITIVE = no
          Bn_PathRates:SENSITIVE = no
          Bn_Lock:SENSITIVE = no.
END.
RETURN "".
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVCClass MAIN-WIN 
PROCEDURE OVCClass :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN i = CB_CLOFBUS:LOOKUP(CB_CLOFBUS:SCREEN-VALUE)
          LC_BEGIN = ENTRY(i,LC_CLASS_CODES).
   IF i = 1 THEN
      ASSIGN LC_BEGIN = ""
             LC_END   = "ZZZ"
             LC_FilterClass = "All".
   ELSE DO:
      ASSIGN LC_END   = LC_BEGIN.
      RUN lib\GetClass.p (LC_END, no, OUTPUT LC_FilterClass).
   END.
   APPLY "VALUE-CHANGED" TO CB_Show.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVCShow MAIN-WIN 
PROCEDURE OVCShow :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN CB_Show.
   ASSIGN LC_Show = ENTRY(INTEGER(SUBSTR(CB_Show,1,1)),"1,2,9")
          LL_ShowAll = (LC_Show > "2").
   CASE LC_Show:
        WHEN "1" THEN ASSIGN MAIN-BRW:TOOLTIP = LC_FilterClass + " Active R/I Paths"
                             LC_PathFrom      = "2"
                             LC_PathStatus    = "4".
        WHEN "2" THEN ASSIGN MAIN-BRW:TOOLTIP = LC_FilterClass + " Pending/Revised Paths"
                             LC_PathFrom      = "0"
                             LC_PathStatus    = "1".
        WHEN "9" THEN ASSIGN MAIN-BRW:TOOLTIP = LC_FilterClass + " R/I Paths"
                             LC_PathFrom      = "0"
                             LC_PathStatus    = "9".
   END.
   RUN Open_Query.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVCTreaties MAIN-WIN 
PROCEDURE OVCTreaties :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Work = SEL_Treaties:SCREEN-VALUE.
   CASE LC_Work: 
        WHEN "Own Retention" OR
        WHEN "" THEN ASSIGN Bn_Accounts:SENSITIVE   = no
                            Bn_Securities:SENSITIVE = (LC_Work = "Own Retention")
                            Bn_Accounts:TOOLTIP     = ""
                            Bn_Securities:TOOLTIP   = "".
        OTHERWISE    ASSIGN Bn_Accounts:Sensitive   = (ENTRY(1,Bn_Accounts:PRIVATE-DATA) = "1")
                            Bn_Securities:Sensitive = (ENTRY(1,Bn_Securities:PRIVATE-DATA) = "1")
                            Bn_Accounts:TOOLTIP     = RIPATH.RIPathName + " " + 
                                                      LC_Work + " Treaty Accounts"
                            Bn_Securities:TOOLTIP   = RIPATH.HeaderName + " " + 
                                                      LC_Work + " Securities".

   END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Revise_Path MAIN-WIN 
PROCEDURE Revise_Path :
/* -----------------------------------------------------------
   Purpose:  Set Path Status to "1" so it may be edited again
             and then verified to be locked.
     Notes:       
-------------------------------------------------------------*/
  LL_Work = no.
  RUN Ask-Question IN DQ-LIB1 ("QS0001", OUTPUT LL_WORK).
  MESSAGE "You are About to UNLOCK the R/I Path" SKIP(1)
          "Named:" RIPATH.RIPathName             SKIP(1)
          "so you may Revise it,  BUT this will" SKIP
          "Disable it from Receiving any Future" SKIP
          "Cession, UNTIL you LOCK it Again."    SKIP
          "     Would you like to Proceed?"      SKIP(1)
     VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
    TITLE "Please Read Carefully and Reply..."
   UPDATE LL_Work.
  IF NOT LL_WORK THEN RETURN.
  
  FIND RIPATH WHERE RECID(RIPATH) = MAIN-REC EXCLUSIVE NO-WAIT NO-ERROR.
  IF NOT AVAILABLE RIPATH THEN
     {incl\MsgErr.i "RI0205"}
  
  ASSIGN RIPATH.Path_Status = "1"         /* REVISED */
         RIPATH.ActivePath  = no
         LC_Work = "*** UNLOCKED R/I Path: " + RIPATH.Class_Code + "-" +
                   STRING(RIPATH.Path_Seq,"999") + " ***".
  RUN SysLog IN DQ-LIB1 (LC_Work).
  RUN DBSysLog IN DQ-LIB1 ("R/I", "RevisePath", 55, LC_Work).
  FIND RIPATH WHERE RECID(RIPATH) = MAIN-REC NO-LOCK NO-ERROR.
  ASSIGN LC_Show = "2"
         CB_Show = "2- Pending/Revised R/I Paths"
         MAIN-BRW:TOOLTIP IN FRAME MAIN-FRAME = LC_FilterClass + " Pending/Revised Paths"
         LC_PathFrom      = "0"
         LC_PathStatus    = "1".
  DISPLAY CB_Show WITH FRAME MAIN-FRAME.
  RUN Open_Query.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RIPathRates MAIN-WIN 
PROCEDURE RIPathRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DEF VAR cAction AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cAction = (IF B_Edit:SENSITIVE THEN "EDIT" ELSE "VIEW").
   CASE LC_ClassType:
        WHEN "L" THEN DO:
             RUN insur\re\QxRITable.w (BUFFER RIPATH, cAction).
         END.
        WHEN "H" THEN DO:
             MESSAGE "Yet to be Coded!" SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
         END.
        WHEN "A" THEN DO:
             MESSAGE "Yet to be Coded!" SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
         END.
        OTHERWISE DO:
         END.
   END CASE.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Securities MAIN-WIN 
PROCEDURE Securities :
/* -----------------------------------------------------------
  Purpose: Treaty Securities
-------------------------------------------------------------*/
DEF VAR LC_TREATY AS CHAR  NO-UNDO.
DEF VAR LC_TTY    AS CHAR  NO-UNDO.
DEF VAR LR_RECID  AS RECID NO-UNDO.

DO WITH FRAME MAIN-FRAME:   
   ASSIGN LC_Treaty    = SEL_Treaties:SCREEN-VALUE
          MAIN-WIN:VISIBLE = no.
   CASE LC_Treaty:
        WHEN "Quota Share"       THEN LC_TTY = "QS".
        WHEN "Own Retention"     THEN LC_TTY = "QS".
        WHEN "Surplus 1"         THEN LC_TTY = "S1".
        WHEN "Surplus 2"         THEN LC_TTY = "S2".
        WHEN "Surplus 3"         THEN LC_TTY = "S3".
        WHEN "Facob 1"           THEN LC_TTY = "F1".
        WHEN "Facob 2"           THEN LC_TTY = "F2".
        WHEN "Facob 3"           THEN LC_TTY = "F3".
        WHEN "Working XoL 1"     THEN LC_TTY = "W1".
        WHEN "Working XoL 2"     THEN LC_TTY = "W2".
        WHEN "Working XoL 3"     THEN LC_TTY = "W3".
        WHEN "Catastrophy XoL 1" THEN LC_TTY = "C1".
        WHEN "Catastrophy XoL 2" THEN LC_TTY = "C2".
        WHEN "Catastrophy XoL 3" THEN LC_TTY = "C3".
        WHEN "Stop Loss 1"       THEN LC_TTY = "L1".
        WHEN "Stop Loss 2"       THEN LC_TTY = "L2".
        WHEN "Stop Loss 3"       THEN LC_TTY = "L3".
   END CASE.
   IF RIPATH.PathType = "3" THEN DO:  /* Child Treaty */
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.Class_Code = RIPATH.LinkClass
                         AND MAIN-BUFFER.Path_Seq   = RIPATH.LinkSeq NO-LOCK NO-ERROR.
      IF NOT AVAILABLE MAIN-BUFFER THEN DO:
         RUN ErrorMsg ("Couldn't Find Header Path: " + RIPATH.LinkClass + "-" +
                      STRING(RIPATH.LinkSeq,"999")).
         RETURN "ERROR".
      END.
      ASSIGN LR_RECID = RECID(MAIN-BUFFER).
   END.
   ELSE 
      ASSIGN LR_RECID = MAIN-REC.
   RUN insur\re\ttysecur.w (LR_RECID, LC_TTY, MAIN-WIN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO SEL_Treaties.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SeekRIPath MAIN-WIN 
PROCEDURE SeekRIPath :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LR_RecID AS RECID NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   LR_RecID = RECID(B-RIPATH).
   REPOSITION MAIN-BRW TO RECID LR_RecID NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      LL_Work = no.
      MESSAGE "R/I Path:" B-RIPATH.Class_Code + "-" + STRING(B-RIPATH.Path_Seq,"999")
                "is Not Part of the Displayed Query!" SKIP(1)
              "    Would you like me to Seek it anyway?" SKIP(1)
              "(Note that I'll have to modify the Query)" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Finding R/I Path..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN DO:
         REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
         RETURN "".
      END.
      ASSIGN LR_RecID = RECID(B-RIPATH)
             CB_Clofbus = ENTRY(1, CB_Clofbus:LIST-ITEMS)
             CB_Show    = ENTRY(3, CB_Show:LIST-ITEMS).
      DISPLAY CB_ClofBus CB_Show.
      APPLY "VALUE-CHANGED" TO CB_ClofBus.
      APPLY "VALUE-CHANGED" TO CB_Show.
      REPOSITION MAIN-BRW TO RECID LR_RecID NO-ERROR.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetCXoLoss MAIN-WIN 
PROCEDURE SetCXoLoss :
/* ------------------------------------------------------------------
  Purpose: Compute Catastropy Excess of Loss Priorities for Layers 2 & 3
  ------------------------------------------------------------------- */
  IF RIPATH.CXoLimit[2] > 0 THEN
     ASSIGN LD_CXoLP2 = RIPATH.CXoLimit[1] + RIPATH.CXoLPriority.
  ELSE
     ASSIGN LD_CXoLP2 = 0.
  IF RIPATH.CXoLimit[3] > 0 THEN
     ASSIGN LD_CXoLP3 = RIPATH.CXoLimit[2] + LD_CXoLP2.
  ELSE
     ASSIGN LD_CXoLP3 = 0.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_CLOFBUS     = "All"
           LC_CLASS_CODES = "".
    FOR EACH CLOFBUS NO-LOCK:
        ASSIGN LC_CLOFBUS     = LC_CLOFBUS     + "," + CLOFBUS.Class_Desc
               LC_CLASS_CODES = LC_CLASS_CODES + "," + CLOFBUS.Class_Code.
    END.
    
    ASSIGN CB_CLOFBUS:LIST-ITEMS = LC_CLOFBUS
           LC_BEGIN              = ""
           LC_END                = "ZZZ"
           LC_FilterClass        = "All"
           LC_Show               = "1"
           LC_PathFrom           = "2"
           LC_PathStatus         = "4".
    
    RUN lib\CanDoIt.p  ("RIPATH", "EditLocked", OUTPUT LL_CanEdit).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetWXoLoss MAIN-WIN 
PROCEDURE SetWXoLoss :
/* ------------------------------------------------------------------
  Purpose: Compute Working Excess of Loss Priorities for Layers 2 & 3
  ------------------------------------------------------------------- */
  IF RIPATH.WXoLimit[2] > 0 THEN
     ASSIGN LD_WXoLP2 = RIPATH.WXoLimit[1] + RIPATH.WXoLPriority.
  ELSE
     ASSIGN LD_WXoLP2 = 0.
  IF RIPATH.WXoLimit[3] > 0 THEN
     ASSIGN LD_WXoLP3 = RIPATH.WXoLimit[2] + LD_WXoLP2.
  ELSE
     ASSIGN LD_WXoLP3 = 0.
RETURN "".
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
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UW_Risks MAIN-WIN 
PROCEDURE UW_Risks :
/* -----------------------------------------------------------
  Purpose: Relate CoB Risks with R/I Path Risks
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:  
   ASSIGN MAIN-WIN:VISIBLE = no.
   RUN insur\re\ricobrsk.w (MAIN-REC, MAIN-WIN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO Bn_UW_Risks.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

