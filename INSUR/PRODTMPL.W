&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-PRODTMPL FOR ims.PRODTMPL.
DEFINE BUFFER B-PRODUCT FOR ims.PRODUCT.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\ProdTmpl.w
      PURPOSE:  Product Template
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  Oct. 7, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           PRODTMPL
&SCOPED-DEFINE MAIN-TABLE       PRODTMPL
&SCOPED-DEFINE MAIN-KEY         PRODTMPL.Cover
&SCOPED-DEFINE MAIN-KEY1        
&SCOPED-DEFINE MAIN-LOG         PRODTMPL.Product + "-" + PRODTMPL.Cover
&SCOPED-DEFINE MAIN-WHERE       WHERE PRODTMPL.Product = LC_Product AND PRODTMPL.Str_No = LI_StrNo USE-INDEX PRODORDER NO-LOCK, ~
 EACH COVERAGE OF PRODTMPL 
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     LC_ProdDesc LC_Product PRODTMPL.Order PRODTMPL.Class_Code ~
    LC_COB LC_Cover LC_Type LI_StrNo-1 LL_Notes
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          PRODTMPL.Order
&SCOPED-DEFINE BUTTONS-2        Bn_Notes

&SCOPED-DEFINE M-DEL-MSG       "Cover: " + PRODTMPL.Product + "-" + PRODTMPL.Cover SKIP(1) ~
                               "Proceed with DELETE"
&SCOPED-DEFINE MAIN-VALIDATE   insur\ProdTmpl.vld
&SCOPED-DEFINE CAPS-LIST       PRODTMPL.Cover, PRODTMPL.Class_Code
&SCOPED-DEFINE RETURN-LIST     PRODTMPL.Main_Cover, PRODTMPL.SAR_Formula, PRODTMPL.First_Loss, PRODTMPL.SI_Related, PRODTMPL.Prem_Type, ~
 PRODTMPL.First_Loss, LC_SIList, PRODTMPL.RatePer

&SCOPED-DEFINE MANDATORY-LIST  Cover Class_Code Stamp_RegNo Tax_RegNo

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER ENTITY-RECID AS RECID.
    DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE.
&ELSE
   DO:
      DEF VAR ENTITY-RECID AS RECID NO-UNDO.
      FIND PRODUCT WHERE PRODUCT.Product = "MFA" NO-LOCK NO-ERROR.
      FIND LAST PRODSTR OF PRODUCT NO-LOCK NO-ERROR.
      IF AVAILABLE PRODSTR THEN ENTITY-RECID = RECID(PRODSTR).
                           ELSE ENTITY-RECID = ?.
   END.
&ENDIF


{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

DEF VAR LC_Journal LIKE JOURNAL.Sub_Journal NO-UNDO.
DEF VAR LL_CanDelete AS LOG  NO-UNDO.
DEF VAR LC_CurList   AS CHAR NO-UNDO.
DEF VAR LC_Errors    AS CHAR NO-UNDO.
DEF VAR LI_Errors    AS INT  NO-UNDO.
DEF VAR LI_1stRIPath AS CHAR NO-UNDO.
DEF VAR LL_EditNotes AS LOG  NO-UNDO.
DEF VAR LL_CanEditNotes AS LOG  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODTMPL COVERAGE

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PRODTMPL.Order PRODTMPL.Cover ~
COVERAGE.Eng_Desc PRODTMPL.Class_Code PRODTMPL.Main_Cover 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PRODTMPL ~
      WHERE PRODTMPL.Product = LC_Product  ~
 AND PRODTMPL.Str_No = LI_StrNo USE-INDEX PRODORDER NO-LOCK, ~
      EACH COVERAGE OF PRODTMPL NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PRODTMPL COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PRODTMPL


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Definitions for FRAME NOTES-FRAME                                    */
&Scoped-define FIELDS-IN-QUERY-NOTES-FRAME PRODTMPL.AsPerCode ~
PRODTMPL.AsPerEng PRODTMPL.AsPerFrn PRODTMPL.AsPerArb PRODTMPL.NotesEng ~
PRODTMPL.NotesFrn PRODTMPL.NotesArb 
&Scoped-define ENABLED-FIELDS-IN-QUERY-NOTES-FRAME PRODTMPL.AsPerCode ~
PRODTMPL.AsPerEng PRODTMPL.AsPerFrn PRODTMPL.AsPerArb PRODTMPL.NotesEng ~
PRODTMPL.NotesFrn PRODTMPL.NotesArb 
&Scoped-define ENABLED-TABLES-IN-QUERY-NOTES-FRAME PRODTMPL
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-NOTES-FRAME PRODTMPL

&Scoped-define FIELD-PAIRS-IN-QUERY-NOTES-FRAME~
 ~{&FP1}AsPerCode ~{&FP2}AsPerCode ~{&FP3}~
 ~{&FP1}AsPerEng ~{&FP2}AsPerEng ~{&FP3}~
 ~{&FP1}AsPerFrn ~{&FP2}AsPerFrn ~{&FP3}~
 ~{&FP1}AsPerArb ~{&FP2}AsPerArb ~{&FP3}
&Scoped-define OPEN-QUERY-NOTES-FRAME OPEN QUERY NOTES-FRAME FOR EACH PRODTMPL SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-NOTES-FRAME PRODTMPL
&Scoped-define FIRST-TABLE-IN-QUERY-NOTES-FRAME PRODTMPL


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS PRODTMPL.AsPerCode PRODTMPL.AsPerEng ~
PRODTMPL.SI_Related PRODTMPL.RatePer PRODTMPL.Prem_Type ~
PRODTMPL.SAR_Formula 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}AsPerCode ~{&FP2}AsPerCode ~{&FP3}~
 ~{&FP1}AsPerEng ~{&FP2}AsPerEng ~{&FP3}~
 ~{&FP1}SI_Related ~{&FP2}SI_Related ~{&FP3}~
 ~{&FP1}RatePer ~{&FP2}RatePer ~{&FP3}~
 ~{&FP1}Prem_Type ~{&FP2}Prem_Type ~{&FP3}~
 ~{&FP1}SAR_Formula ~{&FP2}SAR_Formula ~{&FP3}
&Scoped-define ENABLED-TABLES PRODTMPL
&Scoped-define FIRST-ENABLED-TABLE PRODTMPL
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done B_Dupl MAIN-BRW BN_MoveUp BN_AddMany BN_Reorder ~
BN_MoveDown LL_Notes1 LL_Used Bn_SAR 
&Scoped-Define DISPLAYED-FIELDS PRODTMPL.AsPerCode PRODTMPL.AsPerEng ~
PRODTMPL.SI_Related PRODTMPL.RatePer PRODTMPL.Prem_Type ~
PRODTMPL.SAR_Formula PRODTMPL.Path_Acc 
&Scoped-Define DISPLAYED-OBJECTS LC_Product-1 LC_ProdDes1 LI_StrNo ~
LL_Notes1 LC_ClassDesc LL_Used ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LI_StrNo PRODTMPL.AsPerCode PRODTMPL.AsPerEng ~
PRODTMPL.SI_Related PRODTMPL.RatePer PRODTMPL.Prem_Type ~
PRODTMPL.SAR_Formula PRODTMPL.Path_Acc LL_Used 
&Scoped-define List-2 PRODTMPL.Class_Code PRODTMPL.Order PRODTMPL.Path_Acc ~
PRODTMPL.Main_Cover PRODTMPL.First_Loss PRODTMPL.SAR_Formula ~
PRODTMPL.Prem_Type PRODTMPL.RatePer PRODTMPL.SI_Related LC_SIList ~
PRODTMPL.MinSI_Amt PRODTMPL.MaxSI_Amt PRODTMPL.MaxSI_Amt2 ~
PRODTMPL.MinSI_Pct PRODTMPL.MaxSI_Pct PRODTMPL.MaxSI_Pct2 PRODTMPL.MinRate ~
PRODTMPL.MaxRate PRODTMPL.MaxRate2 PRODTMPL.FlatPrem PRODTMPL.FlatPremMax ~
PRODTMPL.FlatPremMax2 
&Scoped-define List-6 PRODTMPL.AsPerCode 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN_AddMany 
     LABEL "Add Many":L 
     SIZE 12 BY 1.14
     FONT 4.

DEFINE BUTTON BN_MoveDown 
     IMAGE-UP FILE "icons\nextsmlu":U
     IMAGE-DOWN FILE "icons\nextsmld":U
     IMAGE-INSENSITIVE FILE "icons\nextsmlh":U
     LABEL "Move Down":L 
     SIZE 4.6 BY .81 TOOLTIP "Move Down"
     FONT 4.

DEFINE BUTTON BN_MoveUp 
     IMAGE-UP FILE "icons\prevsmlu":U
     IMAGE-DOWN FILE "icons\prevsmld":U
     IMAGE-INSENSITIVE FILE "icons\prevsmlh":U
     LABEL "Move Up":L 
     SIZE 4.6 BY .81 TOOLTIP "Move Up"
     FONT 4.

DEFINE BUTTON BN_Reorder 
     LABEL "Reorder":L 
     SIZE 10.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_SAR 
     LABEL "Sum at Risk/Class":L 
     SIZE 28.8 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "&Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "&Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Dupl 
     IMAGE-UP FILE "icons\copy_u":U
     IMAGE-DOWN FILE "icons\copy_d":U
     IMAGE-INSENSITIVE FILE "icons\copy_h":U
     LABEL "Copy":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Copy From...".

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "&Edit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "&View":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "&Order":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE LC_ClassDesc AS CHARACTER FORMAT "X(50)":U 
     LABEL "R/I Path" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 60.4 BY 1.05 TOOLTIP "Reinsurance Path"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProdDes1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 67.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product-1 AS CHARACTER FORMAT "X(5)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_WatchOut AS CHARACTER FORMAT "X(256)":U 
     LABEL "Warning" 
     VIEW-AS FILL-IN 
     SIZE 76.8 BY 1.05 TOOLTIP "WARNING! Template has been Used"
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LI_StrNo AS INTEGER FORMAT ">>>9":U INITIAL 0 
     LABEL "Stragegy No" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 5 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE RECT-14
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.4 BY 1.76.

DEFINE RECTANGLE RECT-18
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 28.8 BY .24
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-19
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 28.8 BY .24
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-20
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 28.8 BY .24
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-23
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 29.6 BY 1.33
     BGCOLOR 15 .

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.8 BY 1.86.

DEFINE VARIABLE LL_Notes1 AS LOGICAL INITIAL no 
     LABEL "Notes":L 
     VIEW-AS TOGGLE-BOX
     SIZE 12.6 BY .81 TOOLTIP "has Notes?"
     FGCOLOR 9 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Used AS LOGICAL INITIAL no 
     LABEL "Template Used":L 
     VIEW-AS TOGGLE-BOX
     SIZE 24 BY .81 TOOLTIP "is Product Template used?"
     FGCOLOR 4 FONT 23 NO-UNDO.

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

DEFINE BUTTON Bn_Notes 
     LABEL "Reference and Notes":L 
     SIZE 28.2 BY 1.14
     FONT 4.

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

DEFINE VARIABLE LC_COB AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 60 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Cover AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 78.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Cur AS CHARACTER FORMAT "X(5)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_ProdDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 58.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(4)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_RelatedCover AS CHARACTER FORMAT "X(40)":U 
     LABEL "Cover" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 75.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_StrNo-1 AS INTEGER FORMAT ">>>9":U INITIAL 0 
     LABEL "Stragegy" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Type AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Personal", "1",
"Property", "2",
"Liability", "3"
     SIZE 12.4 BY 3.48 TOOLTIP "Coverage type"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-17
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 118.2 BY 13.

DEFINE RECTANGLE RECT-22
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 93 BY 7.05
     FGCOLOR 7 .

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.4 BY 1.86.

DEFINE VARIABLE LC_SIList AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 21 BY 7.81
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LL_Notes AS LOGICAL INITIAL no 
     LABEL "Notes":L 
     VIEW-AS TOGGLE-BOX
     SIZE 9.8 BY 1
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE BUTTON Bn_EditNotes 
     LABEL "Edit Notes" 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_NotesDone 
     LABEL "Done":L 
     SIZE 11 BY 1.14 TOOLTIP "Done"
     FONT 4.

DEFINE VARIABLE LC_Cover-1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Cover" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.8 BY 1.05
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LC_CovrDes1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 93.4 BY 1.05
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProdDes3 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 80 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product-3 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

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

DEFINE BUTTON Btn_SAR-OK AUTO-GO DEFAULT 
     LABEL "Done":L 
     SIZE 12.6 BY 1.14 TOOLTIP "Done"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE SAR-EDITOR AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 117.4 BY 18.19
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_ProdDes2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 81 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product-2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      PRODTMPL, 
      COVERAGE SCROLLING.

DEFINE QUERY NOTES-FRAME FOR 
      PRODTMPL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      PRODTMPL.Order COLUMN-FGCOLOR 4
      PRODTMPL.Cover COLUMN-LABEL " C o v e r" COLUMN-FGCOLOR 4
      COVERAGE.Eng_Desc COLUMN-LABEL "Coverage Description" COLUMN-FONT 4
      PRODTMPL.Class_Code COLUMN-LABEL "Class" COLUMN-FGCOLOR 3
      PRODTMPL.Main_Cover COLUMN-LABEL "Main"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 86.2 BY 13.86
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     LC_Product AT ROW 1.24 COL 10 COLON-ALIGNED
     LC_ProdDesc AT ROW 1.24 COL 25.4 COLON-ALIGNED NO-LABEL
     LI_StrNo-1 AT ROW 1.24 COL 96.2 COLON-ALIGNED
     LC_Type AT ROW 1.24 COL 106.8 NO-LABEL
     PRODTMPL.Cover AT ROW 2.48 COL 10 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(5)"
          VIEW-AS FILL-IN 
          SIZE 14.2 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LC_Cover AT ROW 2.48 COL 25.4 COLON-ALIGNED NO-LABEL
     PRODTMPL.Class_Code AT ROW 3.71 COL 10 COLON-ALIGNED HELP
          "Reinsurance Path where Coverage wil go." DEBLANK  AUTO-RETURN 
          LABEL "R/I Path"
          VIEW-AS FILL-IN 
          SIZE 9.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_COB AT ROW 3.71 COL 25.4 COLON-ALIGNED NO-LABEL
     PRODTMPL.Order AT ROW 3.71 COL 96.2 COLON-ALIGNED HELP
          "Enter Order of Coverage as XXX (Avoid starting w/letter Z)" DEBLANK  AUTO-RETURN  FORMAT "X(3)"
          VIEW-AS FILL-IN 
          SIZE 7.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     PRODTMPL.Path_Acc AT ROW 5.19 COL 10 COLON-ALIGNED HELP
          "Treaty Account if Multiple accounts exist" AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PRODTMPL.Main_Cover AT ROW 5.19 COL 27.4 HELP
          "Allways Add this Cover?"
          VIEW-AS TOGGLE-BOX
          SIZE 16.2 BY .95
          FGCOLOR 1 FONT 4
     PRODTMPL.First_Loss AT ROW 5.19 COL 45.6 HELP
          "Is it on First Loss Basis?"
          VIEW-AS TOGGLE-BOX
          SIZE 13.4 BY .95
          FGCOLOR 1 FONT 4
     PRODTMPL.SAR_Formula AT ROW 5.19 COL 99 HELP
          "Add Sum Insured to Compute Sum at Risk?" NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Add to SAR", "0":U,
"Do not Add", "1":U
          SIZE 15.2 BY 2.29
          FGCOLOR 1 FONT 4
     PRODTMPL.Prem_Type AT ROW 6.62 COL 27.4 HELP
          "Select Premium Type" NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Rate/mil", "1":U,
"Flat Premium", "2":U,
"Rates Table", "3":U
          SIZE 16.2 BY 2.52
          FGCOLOR 1 FONT 4
     PRODTMPL.RatePer AT ROW 6.62 COL 62.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Not Applicable", "",
"Per Annum", "A":U,
"Per Period", "P":U
          SIZE 18 BY 2.52
          FGCOLOR 1 FONT 4
     PRODTMPL.SI_Related AT ROW 7.81 COL 99
          LABEL "Related to"
          VIEW-AS TOGGLE-BOX
          SIZE 14.2 BY .81
          FGCOLOR 1 FONT 4
     LC_Cur AT ROW 8.71 COL 5 NO-LABEL
     LC_SIList AT ROW 9.86 COL 96 HELP
          "Related Coverages List" NO-LABEL
     PRODTMPL.MinSI_Amt AT ROW 10.43 COL 17.4 COLON-ALIGNED AUTO-RETURN 
          LABEL "Sum Insured"
          VIEW-AS FILL-IN 
          SIZE 19 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PRODTMPL.MaxSI_Amt AT ROW 10.43 COL 38 COLON-ALIGNED HELP
          "1st U/writer Maximum Sum Insured Amount" NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 19 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PRODTMPL.MaxSI_Amt2 AT ROW 10.43 COL 58 COLON-ALIGNED HELP
          "2nd U/writer Maximum Sum Insured Amount" NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 19 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     PRODTMPL.MinSI_Pct AT ROW 11.67 COL 17.4 COLON-ALIGNED AUTO-RETURN 
          LABEL "S/I as % (A)"
          VIEW-AS FILL-IN 
          SIZE 6.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PRODTMPL.MaxSI_Pct AT ROW 11.67 COL 38 COLON-ALIGNED HELP
          "1st U/w Maximum Sum Insured as % (Sum of ...)" NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PRODTMPL.MaxSI_Pct2 AT ROW 11.67 COL 58 COLON-ALIGNED HELP
          "2nd U/w Maximum Sum Insured as % (Sum of ...)" NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PRODTMPL.MinRate AT ROW 12.91 COL 17.4 COLON-ALIGNED AUTO-RETURN 
          LABEL "Rate/1000"
          VIEW-AS FILL-IN 
          SIZE 11 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PRODTMPL.MaxRate AT ROW 12.91 COL 38 COLON-ALIGNED HELP
          "1st U/w Maximum Rate/mil" NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 11 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PRODTMPL.MaxRate2 AT ROW 12.91 COL 58 COLON-ALIGNED HELP
          "2nd U/w Maximum Rate/mil" NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 11 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PRODTMPL.FlatPrem AT ROW 14.14 COL 17.4 COLON-ALIGNED HELP
          "Minimum Flat Premium Amount" AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 17 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PRODTMPL.FlatPremMax AT ROW 14.14 COL 38 COLON-ALIGNED HELP
          "1st U/w Maximum Flat Premium Amount" NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 17 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PRODTMPL.FlatPremMax2 AT ROW 14.14 COL 58 COLON-ALIGNED HELP
          "2nd U/w Maximum Flat Premium Amount" NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 17 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_RelatedCover AT ROW 16.52 COL 17.4 COLON-ALIGNED
     B_OK_MAIN AT ROW 18.95 COL 4.2 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 18.95 COL 20.2 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 18.95 COL 87.2
     BN_Prev_Main AT ROW 18.95 COL 92.8
     BN_Next_Main AT ROW 18.95 COL 98.4
     BN_Last_Main AT ROW 18.95 COL 104
     B_HELP_MAIN AT ROW 18.95 COL 110.6 HELP
          "Help"
     Bn_Notes AT ROW 19.05 COL 53 HELP
          "Edit Additional Notes"
     LL_Notes AT ROW 19.14 COL 40.2
     RECT-17 AT ROW 4.95 COL 1
     "Sum at Risk Calculation:" VIEW-AS TEXT
          SIZE 26.4 BY .95 AT ROW 5.24 COL 72.2
     "Premium base:" VIEW-AS TEXT
          SIZE 17 BY .62 AT ROW 6.62 COL 9.6
     "Rate is:" VIEW-AS TEXT
          SIZE 8.2 BY .62 AT ROW 6.62 COL 53.4
     "Sum Insured is" VIEW-AS TEXT
          SIZE 17 BY .81 AT ROW 7.81 COL 81.4
     "the (A)  List below" VIEW-AS TEXT
          SIZE 20.8 BY .81 AT ROW 8.71 COL 96
     RECT-22 AT ROW 9.24 COL 2.4
     "Minimum" VIEW-AS TEXT
          SIZE 11.2 BY .71 AT ROW 9.48 COL 19.4
          FGCOLOR 0 
     "Max: 1st U/writer" VIEW-AS TEXT
          SIZE 18.4 BY .71 AT ROW 9.48 COL 40
     "Max: 2nd U/writer" VIEW-AS TEXT
          SIZE 19.4 BY .71 AT ROW 9.48 COL 60
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     "Note: Maximum = 0  means No Maximum." VIEW-AS TEXT
          SIZE 39.4 BY .71 AT ROW 15.38 COL 40
          FGCOLOR 12 FONT 4
     RECT-8 AT ROW 18.71 COL 2.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 119.6 BY 20.81
         FONT 8
         TITLE "Product Coverage":L.

DEFINE FRAME SAR-FRAME
     Btn_SAR-OK AT ROW 1.14 COL 106.6
     LC_Product-2 AT ROW 1.19 COL 10 COLON-ALIGNED
     LC_ProdDes2 AT ROW 1.19 COL 23 COLON-ALIGNED NO-LABEL
     SAR-EDITOR AT ROW 2.43 COL 2.2 NO-LABEL
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 119.6 BY 20.81
         FONT 8
         TITLE "Sum at Risk Formula per Class of Business":L
         DEFAULT-BUTTON Btn_SAR-OK.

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
         AT COL 30.6 ROW 4.92
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME NOTES-FRAME
     LC_Product-3 AT ROW 1.19 COL 10.4 COLON-ALIGNED
     LC_ProdDes3 AT ROW 1.19 COL 22.8 COLON-ALIGNED NO-LABEL
     LC_Cover-1 AT ROW 2.29 COL 10.4 COLON-ALIGNED
     LC_CovrDes1 AT ROW 2.29 COL 22.8 COLON-ALIGNED NO-LABEL
     PRODTMPL.AsPerCode AT ROW 3.43 COL 12.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "n/a", "0":U,
"G/Condition Article", "1":U,
"S/Clause Reference", "2":U
          SIZE 23.8 BY 2.86 TOOLTIP "Cover name Extension"
          FGCOLOR 1 FONT 4
     Bn_EditNotes AT ROW 3.62 COL 103
     PRODTMPL.AsPerEng AT ROW 5.29 COL 44.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "As per"
          VIEW-AS FILL-IN NATIVE 
          SIZE 71.2 BY 1.05
          FGCOLOR 1 FONT 4
     PRODTMPL.AsPerFrn AT ROW 6.38 COL 44.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "As per in French"
          VIEW-AS FILL-IN NATIVE 
          SIZE 71.2 BY 1.05
          FGCOLOR 1 FONT 4
     PRODTMPL.AsPerArb AT ROW 7.48 COL 44.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "As per Arabic"
          VIEW-AS FILL-IN NATIVE 
          SIZE 71.2 BY 1.05
          FGCOLOR 1 FONT 4
     PRODTMPL.NotesEng AT ROW 8.57 COL 12 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 105.8 BY 3.91 TOOLTIP "English Notes"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PRODTMPL.NotesFrn AT ROW 12.67 COL 12 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 105.8 BY 3.91 TOOLTIP "French Notes"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PRODTMPL.NotesArb AT ROW 16.71 COL 2 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 105.8 BY 3.91 TOOLTIP "Arabic Notes"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     Bn_NotesDone AT ROW 19.48 COL 108.4
     "As per:" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 3.48 COL 3.8
     "English:" VIEW-AS TEXT
          SIZE 9 BY .71 AT ROW 8.57 COL 2.8
     "French:" VIEW-AS TEXT
          SIZE 8.4 BY .71 AT ROW 12.67 COL 3.4
     ":Arabic" VIEW-AS TEXT
          SIZE 7.8 BY .71 AT ROW 16.71 COL 108.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 119.6 BY 20.81
         FONT 8
         TITLE "Coverage References and Notes":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.33 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.33 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.33 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.33 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.33 COL 95 HELP
          "Change Order"
     B_Reports AT ROW 1.33 COL 100.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.33 COL 106.2 HELP
          "Help"
     Btn_Done AT ROW 1.33 COL 111.8 HELP
          "Exit this Process"
     B_Dupl AT ROW 1.38 COL 26.4 HELP
          "Copy Covers from another Product"
     LC_Product-1 AT ROW 3.43 COL 12.8 COLON-ALIGNED
     LC_ProdDes1 AT ROW 3.43 COL 23.8 COLON-ALIGNED NO-LABEL
     LI_StrNo AT ROW 3.43 COL 106.6 COLON-ALIGNED
     MAIN-BRW AT ROW 5.24 COL 2.6 HELP
          "Select Insurance Coverage"
     BN_MoveUp AT ROW 5.24 COL 90.4 HELP
          "Move Cover Up"
     BN_AddMany AT ROW 5.24 COL 96.2 HELP
          "Add one or Many Coverages"
     BN_Reorder AT ROW 5.24 COL 108.8 HELP
          "Reorder List"
     BN_MoveDown AT ROW 6 COL 90.4 HELP
          "Move Cover Down"
     PRODTMPL.AsPerCode AT ROW 6.91 COL 90.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "n/a", "0":U,
"G/Condition Article", "1":U,
"S/Clause Reference", "2":U
          SIZE 29.4 BY 3 TOOLTIP "as per:"
          FGCOLOR 4 FONT 23
     PRODTMPL.AsPerEng AT ROW 10 COL 92.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 24.8 BY 1.05 TOOLTIP "as per Reference"
          BGCOLOR 15 FGCOLOR 4 FONT 4
     LL_Notes1 AT ROW 11.43 COL 90.4
     PRODTMPL.SI_Related AT ROW 12.38 COL 90.4
          LABEL "Related to"
          VIEW-AS TOGGLE-BOX
          SIZE 18.4 BY .81 TOOLTIP "Coverage is Related to other(s)?"
          FGCOLOR 9 FONT 23
     PRODTMPL.RatePer AT ROW 13.67 COL 101.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Not Applicable", "",
"Per Annum", "A":U,
"Per Period", "P":U
          SIZE 17.6 BY 2.67 TOOLTIP "Premium Rate Period"
          FGCOLOR 9 FONT 4
     PRODTMPL.Prem_Type AT ROW 13.71 COL 90.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Rate", "1":U,
"Flat", "2":U,
"Table", "3":U
          SIZE 9.2 BY 2.67 TOOLTIP "Premium type"
          FGCOLOR 4 FONT 4
     PRODTMPL.SAR_Formula AT ROW 16.86 COL 90.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Add to Sum @Risk", "0":U,
"Do not Add", "1":U
          SIZE 28.8 BY 1.91 TOOLTIP "Add Coverage Sum Insured to Sum at Risk?"
          FGCOLOR 9 FONT 23
     LC_ClassDesc AT ROW 19.33 COL 10 COLON-ALIGNED
     PRODTMPL.Path_Acc AT ROW 19.33 COL 80.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LL_Used AT ROW 19.33 COL 90.4
     Bn_SAR AT ROW 20.43 COL 90.4 HELP
          "Display Sum at Risk Formula per Class"
     LC_WatchOut AT ROW 20.52 COL 10 COLON-ALIGNED
     ORDER-FILL AT ROW 1.67 COL 86.4 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT AT ROW 1.1 COL 2.4
     RECT-23 AT ROW 1.38 COL 45.8
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     "  Product Template" VIEW-AS TEXT
          SIZE 26.2 BY 1 AT ROW 1.57 COL 47.2
          BGCOLOR 15 FGCOLOR 9 FONT 23
     RECT-14 AT ROW 3.05 COL 2.6
     RECT-19 AT ROW 13.29 COL 90.4
     RECT-20 AT ROW 16.48 COL 90.4
     RECT-18 AT ROW 18.86 COL 90.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 119.6 BY 20.81
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-PRODTMPL B "?" ? ims PRODTMPL
      TABLE: B-PRODUCT B "?" ? ims PRODUCT
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* SUPPRESS Window definition (used by the UIB) 
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Policy Template"
         COLUMN             = 3.2
         ROW                = 1.67
         HEIGHT             = 20.81
         WIDTH              = 119.6
         MAX-HEIGHT         = 24.76
         MAX-WIDTH          = 128
         VIRTUAL-HEIGHT     = 24.76
         VIRTUAL-WIDTH      = 128
         RESIZE             = yes
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
                                                                        */
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME
ASSIGN MAIN-WIN = CURRENT-WINDOW.



/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LI_StrNo MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

/* SETTINGS FOR RADIO-SET PRODTMPL.AsPerCode IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN PRODTMPL.AsPerEng IN FRAME MAIN-FRAME
   1 EXP-LABEL                                                          */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PRODTMPL-MAIN".

/* SETTINGS FOR FILL-IN LC_ClassDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ProdDes1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_WatchOut IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_WatchOut:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_StrNo IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Used IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PRODTMPL.Path_Acc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET PRODTMPL.Prem_Type IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RADIO-SET PRODTMPL.RatePer IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RECTANGLE RECT-14 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-18 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-19 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-20 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-23 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET PRODTMPL.SAR_Formula IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX PRODTMPL.SI_Related IN FRAME MAIN-FRAME
   1 EXP-LABEL                                                          */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:MOVABLE          = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE
       FRAME MAIN-UPDATE-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "PRODTMPL-FORM".

/* SETTINGS FOR FILL-IN PRODTMPL.Class_Code IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-HELP                                                 */
ASSIGN 
       PRODTMPL.Class_Code:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN PRODTMPL.Cover IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
ASSIGN 
       PRODTMPL.Cover:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR TOGGLE-BOX PRODTMPL.First_Loss IN FRAME MAIN-UPDATE-FRAME
   2 EXP-HELP                                                           */
/* SETTINGS FOR FILL-IN PRODTMPL.FlatPrem IN FRAME MAIN-UPDATE-FRAME
   2 EXP-HELP                                                           */
/* SETTINGS FOR FILL-IN PRODTMPL.FlatPremMax IN FRAME MAIN-UPDATE-FRAME
   2 EXP-HELP                                                           */
/* SETTINGS FOR FILL-IN PRODTMPL.FlatPremMax2 IN FRAME MAIN-UPDATE-FRAME
   2 EXP-HELP                                                           */
/* SETTINGS FOR FILL-IN LC_COB IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Cover IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Cur IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_ProdDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_RelatedCover IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_RelatedCover:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR SELECTION-LIST LC_SIList IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       LC_SIList:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RADIO-SET LC_Type IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_StrNo-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_Notes IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX PRODTMPL.Main_Cover IN FRAME MAIN-UPDATE-FRAME
   2 EXP-HELP                                                           */
/* SETTINGS FOR FILL-IN PRODTMPL.MaxRate IN FRAME MAIN-UPDATE-FRAME
   2 EXP-HELP                                                           */
/* SETTINGS FOR FILL-IN PRODTMPL.MaxRate2 IN FRAME MAIN-UPDATE-FRAME
   2 EXP-HELP                                                           */
/* SETTINGS FOR FILL-IN PRODTMPL.MaxSI_Amt IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-HELP                                                 */
/* SETTINGS FOR FILL-IN PRODTMPL.MaxSI_Amt2 IN FRAME MAIN-UPDATE-FRAME
   2 EXP-HELP                                                           */
/* SETTINGS FOR FILL-IN PRODTMPL.MaxSI_Pct IN FRAME MAIN-UPDATE-FRAME
   2 EXP-HELP                                                           */
/* SETTINGS FOR FILL-IN PRODTMPL.MaxSI_Pct2 IN FRAME MAIN-UPDATE-FRAME
   2 EXP-HELP                                                           */
/* SETTINGS FOR FILL-IN PRODTMPL.MinRate IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PRODTMPL.MinSI_Amt IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PRODTMPL.MinSI_Pct IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PRODTMPL.Order IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-FORMAT EXP-HELP                                      */
/* SETTINGS FOR FILL-IN PRODTMPL.Path_Acc IN FRAME MAIN-UPDATE-FRAME
   2 EXP-HELP                                                           */
/* SETTINGS FOR RADIO-SET PRODTMPL.Prem_Type IN FRAME MAIN-UPDATE-FRAME
   2 EXP-HELP                                                           */
/* SETTINGS FOR RADIO-SET PRODTMPL.RatePer IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR RECTANGLE RECT-17 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-22 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET PRODTMPL.SAR_Formula IN FRAME MAIN-UPDATE-FRAME
   2 EXP-HELP                                                           */
/* SETTINGS FOR TOGGLE-BOX PRODTMPL.SI_Related IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FRAME NOTES-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME NOTES-FRAME:HIDDEN           = TRUE
       FRAME NOTES-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN PRODTMPL.AsPerArb IN FRAME NOTES-FRAME
   EXP-LABEL                                                            */
/* SETTINGS FOR RADIO-SET PRODTMPL.AsPerCode IN FRAME NOTES-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN PRODTMPL.AsPerEng IN FRAME NOTES-FRAME
   EXP-LABEL                                                            */
/* SETTINGS FOR FILL-IN PRODTMPL.AsPerFrn IN FRAME NOTES-FRAME
   EXP-LABEL                                                            */
/* SETTINGS FOR BUTTON Bn_EditNotes IN FRAME NOTES-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Cover-1 IN FRAME NOTES-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CovrDes1 IN FRAME NOTES-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ProdDes3 IN FRAME NOTES-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product-3 IN FRAME NOTES-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       PRODTMPL.NotesArb:AUTO-INDENT IN FRAME NOTES-FRAME      = TRUE.

ASSIGN 
       PRODTMPL.NotesEng:AUTO-INDENT IN FRAME NOTES-FRAME      = TRUE.

ASSIGN 
       PRODTMPL.NotesFrn:AUTO-INDENT IN FRAME NOTES-FRAME      = TRUE.

/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

/* SETTINGS FOR FRAME SAR-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME SAR-FRAME:HIDDEN           = TRUE
       FRAME SAR-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN LC_ProdDes2 IN FRAME SAR-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product-2 IN FRAME SAR-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR SAR-EDITOR IN FRAME SAR-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       SAR-EDITOR:READ-ONLY IN FRAME SAR-FRAME        = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.PRODTMPL,ims.COVERAGE OF ims.PRODTMPL"
     _Options          = "NO-LOCK"
     _Where[1]         = "PRODTMPL.Product = LC_Product 
 AND PRODTMPL.Str_No = LI_StrNo USE-INDEX PRODORDER"
     _FldNameList[1]   > ims.PRODTMPL.Order
"PRODTMPL.Order" ? ? "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.PRODTMPL.Cover
"PRODTMPL.Cover" " C o v e r" ? "character" ? 4 ? ? ? ? no ?
     _FldNameList[3]   > ims.COVERAGE.Eng_Desc
"COVERAGE.Eng_Desc" "Coverage Description" ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[4]   > ims.PRODTMPL.Class_Code
"PRODTMPL.Class_Code" "Class" ? "character" ? 3 ? ? ? ? no ?
     _FldNameList[5]   > ims.PRODTMPL.Main_Cover
"PRODTMPL.Main_Cover" "Main" ? "logical" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME NOTES-FRAME
/* Query rebuild information for FRAME NOTES-FRAME
     _TblList          = "ims.PRODTMPL"
     _Query            is NOT OPENED
*/  /* FRAME NOTES-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME ORDER-FRAME
/* Query rebuild information for FRAME ORDER-FRAME
     _Query            is NOT OPENED
*/  /* FRAME ORDER-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME SAR-FRAME
/* Query rebuild information for FRAME SAR-FRAME
     _Query            is NOT OPENED
*/  /* FRAME SAR-FRAME */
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
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* Product Coverage */
DO:
   IF LC_Action = "View"
      THEN ENABLE Bn_Notes WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Product Coverage */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME NOTES-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL NOTES-FRAME MAIN-WIN
ON END-ERROR OF FRAME NOTES-FRAME /* Coverage References and Notes */
DO:
   APPLY "CHOOSE" TO Bn_NotesDone.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SAR-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SAR-FRAME MAIN-WIN
ON END-ERROR OF FRAME SAR-FRAME /* Sum at Risk Formula per Class of Business */
DO:
   APPLY "CHOOSE" TO Btn_SAR-OK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME NOTES-FRAME
&Scoped-define SELF-NAME PRODTMPL.AsPerArb
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.AsPerArb MAIN-WIN
ON LEAVE OF PRODTMPL.AsPerArb IN FRAME NOTES-FRAME /* As per Arabic */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODTMPL.AsPerCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.AsPerCode MAIN-WIN
ON END-ERROR OF PRODTMPL.AsPerCode IN FRAME NOTES-FRAME /* As per */
DO:
   APPLY "CHOOSE" TO Bn_NotesDone.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.AsPerCode MAIN-WIN
ON ENTRY OF PRODTMPL.AsPerCode IN FRAME NOTES-FRAME /* As per */
DO:
   APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.AsPerCode MAIN-WIN
ON VALUE-CHANGED OF PRODTMPL.AsPerCode IN FRAME NOTES-FRAME /* As per */
DO:
   IF LC_Action = "View" AND
      NOT LL_EditNotes THEN DO:
      DISABLE PRODTMPL.AsPerEng PRODTMPL.AsPerFrn PRODTMPL.AsPerArb
         WITH FRAME NOTES-FRAME.
      {incl\NoChgRB.i}
      RETURN NO-APPLY.
   END.
   ASSIGN {&SELF-NAME}.
   CASE {&SELF-NAME}:
        WHEN "0" THEN DO:
             ASSIGN PRODTMPL.AsPerEng = ""
                    PRODTMPL.AsPerFrn = ""
                    PRODTMPL.AsPerArb = ""
                    PRODTMPL.AsPerEng:LABEL = "As per".
             DISABLE PRODTMPL.AsPerEng PRODTMPL.AsPerFrn PRODTMPL.AsPerArb
                WITH FRAME NOTES-FRAME.
         END.
        WHEN "1" THEN DO:
             ASSIGN PRODTMPL.AsPerEng:LABEL = "As per".
             ENABLE PRODTMPL.AsPerEng PRODTMPL.AsPerFrn PRODTMPL.AsPerArb
               WITH FRAME NOTES-FRAME.
         END.
        WHEN "2" THEN DO:
             ASSIGN PRODTMPL.AsPerFrn = ""
                    PRODTMPL.AsPerArb = ""
                    PRODTMPL.AsPerEng:LABEL = "S/C".
             DISABLE PRODTMPL.AsPerFrn PRODTMPL.AsPerArb
                WITH FRAME NOTES-FRAME.
             ENABLE  PRODTMPL.AsPerEng WITH FRAME NOTES-FRAME.
         END.
   END CASE.
   DISPLAY PRODTMPL.AsPerEng PRODTMPL.AsPerFrn PRODTMPL.AsPerArb
      WITH FRAME NOTES-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME PRODTMPL.AsPerCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.AsPerCode MAIN-WIN
ON VALUE-CHANGED OF PRODTMPL.AsPerCode IN FRAME MAIN-FRAME /* As per */
DO:
   IF NOT AVAILABLE PRODTMPL THEN RETURN NO-APPLY.
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME NOTES-FRAME
&Scoped-define SELF-NAME PRODTMPL.AsPerEng
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.AsPerEng MAIN-WIN
ON HELP OF PRODTMPL.AsPerEng IN FRAME NOTES-FRAME /* As per */
DO:
  &SCOPED-DEFINE DISPLAY-MSG   no
  &SCOPED-DEFINE NO-ASSIGN     yes
   IF PRODTMPL.AsPerCode <> "2" THEN RETURN NO-APPLY.
   {incl\FldHelp.i "help\GenCond.w(False, "2", INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE NO-ASSIGN
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.AsPerEng MAIN-WIN
ON LEAVE OF PRODTMPL.AsPerEng IN FRAME NOTES-FRAME /* As per */
DO:
   ASSIGN {&SELF-NAME}.
   IF PRODTMPL.AsPerCode = "2" THEN DO:  
      FIND GENCOND WHERE GENCOND.RecType = "2"  /* Special Clause */
                     AND GENCOND.GCondRef = PRODTMPL.AsPerEng NO-LOCK NO-ERROR.
      IF NOT AVAILABLE GENCOND THEN DO:
         MESSAGE "Invalid Special Clause Reference!" SKIP(1)
                 "       Press F1 for Help." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME PRODTMPL.AsPerEng
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.AsPerEng MAIN-WIN
ON LEAVE OF PRODTMPL.AsPerEng IN FRAME MAIN-FRAME /* As per */
DO:
   DISPLAY PRODTMPL.AsPerEng WHEN AVAILABLE PRODTMPL
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME NOTES-FRAME
&Scoped-define SELF-NAME PRODTMPL.AsPerFrn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.AsPerFrn MAIN-WIN
ON LEAVE OF PRODTMPL.AsPerFrn IN FRAME NOTES-FRAME /* As per in French */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME BN_AddMany
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_AddMany MAIN-WIN
ON CHOOSE OF BN_AddMany IN FRAME MAIN-FRAME /* Add Many */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN SELECT-MANY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME NOTES-FRAME
&Scoped-define SELF-NAME Bn_EditNotes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_EditNotes MAIN-WIN
ON CHOOSE OF Bn_EditNotes IN FRAME NOTES-FRAME /* Edit Notes */
DO:
   RUN LockRecord.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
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


&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME BN_MoveDown
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_MoveDown MAIN-WIN
ON CHOOSE OF BN_MoveDown IN FRAME MAIN-FRAME /* Move Down */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   DO TRANSACTION ON ERROR UNDO, RETURN:
      FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.Product = LC_Product 
                               AND MAIN-BUFFER.Str_No  = LI_StrNo
                               AND MAIN-BUFFER.Order > PRODTMPL.Order
                              USE-INDEX PRODORDER  
                                EXCLUSIVE NO-ERROR.
      FIND PRODTMPL WHERE RECID(PRODTMPL) = MAIN-REC EXCLUSIVE NO-ERROR.
      IF AVAILABLE MAIN-BUFFER AND
         AVAILABLE PRODTMPL THEN DO:  
         Assign LC_Work           = MAIN-BUFFER.Order
                MAIN-BUFFER.Order = PRODTMPL.Order
                PRODTMPL.Order    = LC_Work.
      END.
      RELEASE MAIN-BUFFER.
      RELEASE PRODTMPL.
   END.
   OPEN QUERY MAIN-BRW 
              FOR EACH {&MAIN-TABLE} 
                       {&MAIN-WHERE} NO-LOCK
                       {&MAIN-By-1}.
   REPOSITION MAIN-BRW TO RECID(MAIN-REC).
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_MoveUp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_MoveUp MAIN-WIN
ON CHOOSE OF BN_MoveUp IN FRAME MAIN-FRAME /* Move Up */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   DO TRANSACTION ON ERROR UNDO, RETURN:
      FIND LAST  MAIN-BUFFER WHERE MAIN-BUFFER.Product = LC_Product 
                               AND MAIN-BUFFER.Str_No  = LI_StrNo
                               AND MAIN-BUFFER.Order < PRODTMPL.Order
                                EXCLUSIVE NO-ERROR.
      FIND PRODTMPL WHERE RECID(PRODTMPL) = MAIN-REC EXCLUSIVE NO-ERROR.
      IF AVAILABLE MAIN-BUFFER AND
         AVAILABLE PRODTMPL THEN DO:  
         Assign LC_Work           = MAIN-BUFFER.Order
                MAIN-BUFFER.Order = PRODTMPL.Order
                PRODTMPL.Order    = LC_Work.
      END.
      RELEASE MAIN-BUFFER.
      RELEASE PRODTMPL.
   END.
   OPEN QUERY MAIN-BRW 
              FOR EACH {&MAIN-TABLE} 
                       {&MAIN-WHERE} NO-LOCK
                       {&MAIN-By-1}.
   REPOSITION MAIN-BRW TO RECID(MAIN-REC).
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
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


&Scoped-define SELF-NAME Bn_Notes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Notes MAIN-WIN
ON CHOOSE OF Bn_Notes IN FRAME MAIN-UPDATE-FRAME /* Reference and Notes */
DO:
   RUN Edit_Notes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME NOTES-FRAME
&Scoped-define SELF-NAME Bn_NotesDone
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_NotesDone MAIN-WIN
ON CHOOSE OF Bn_NotesDone IN FRAME NOTES-FRAME /* Done */
DO:
   IF LC_Action <> "View" OR 
      LL_EditNotes THEN DO:
      ASSIGN PRODTMPL.NotesEng PRODTMPL.NotesFrn PRODTMPL.NotesArb
             PRODTMPL.AsPerCode
             PRODTMPL.AsPerEng PRODTMPL.AsPerFrn PRODTMPL.AsPerArb.
      IF (PRODTMPL.AsPerCode = "1" AND
          (PRODTMPL.AsPerEng = ""  OR
           PRODTMPL.AsPerFrn = ""  OR
           PRODTMPL.AsPerArb = "")) OR
         (PRODTMPL.AsPerCode = "2" AND
          PRODTMPL.AsPerEng = "") THEN DO:
         MESSAGE "Mandatory Fields are Missing!" SKIP(1)
            VIEW-AS ALERT-BOX WARNING.
      END.
      IF LL_EditNotes THEN DO:
         FIND CURRENT PRODTMPL NO-LOCK NO-ERROR.
      END.
   END.
   HIDE FRAME NOTES-FRAME.
   VIEW FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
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
&Scoped-define SELF-NAME BN_Reorder
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Reorder MAIN-WIN
ON CHOOSE OF BN_Reorder IN FRAME MAIN-FRAME /* Reorder */
DO:
   OPEN QUERY MAIN-BRW 
              FOR EACH {&MAIN-TABLE} 
                       {&MAIN-WHERE} NO-LOCK
                       {&MAIN-By-1}.
   REPOSITION MAIN-BRW TO RECID(MAIN-REC).
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SAR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SAR MAIN-WIN
ON CHOOSE OF Bn_SAR IN FRAME MAIN-FRAME /* Sum at Risk/Class */
DO:
  RUN Check_SAR.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Exit */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME SAR-FRAME
&Scoped-define SELF-NAME Btn_SAR-OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_SAR-OK MAIN-WIN
ON CHOOSE OF Btn_SAR-OK IN FRAME SAR-FRAME /* Done */
DO:
   HIDE FRAME SAR-FRAME.
   VIEW FRAME MAIN-FRAME.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
    {incl\TM-Add.i}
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


&Scoped-define SELF-NAME B_Dupl
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Dupl MAIN-WIN
ON CHOOSE OF B_Dupl IN FRAME MAIN-FRAME /* Copy */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN CopyFrom.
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OKM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON ENTRY OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
   IF LC_Action = "View" THEN
      ASSIGN LC_SIList:SENSITIVE = yes.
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
&Scoped-define SELF-NAME PRODTMPL.Class_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.Class_Code MAIN-WIN
ON HELP OF PRODTMPL.Class_Code IN FRAME MAIN-UPDATE-FRAME /* R/I Path */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_COB
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\FldHelp.i "help\PRODRI.w(True, LC_Product, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.Class_Code MAIN-WIN
ON LEAVE OF PRODTMPL.Class_Code IN FRAME MAIN-UPDATE-FRAME /* R/I Path */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_COB
  &SCOPED-DEFINE DISPLAY-MSG   yes
  Assign {&SELF-NAME}.
  {incl\IFHelpGo.i}
  FIND CLOFBUS WHERE CLOFBUS.Class_Code BEGINS {&SELF-NAME} NO-LOCK NO-ERROR.
  IF AVAILABLE CLOFBUS AND
     NOT AMBIGUOUS CLOFBUS THEN DO:
     ASSIGN {&SELF-NAME}:SCREEN-VALUE  = CLOFBUS.Class_Code
            {&SELF-NAME}               = CLOFBUS.Class_Code
            {&DESC-FIELD}:SCREEN-VALUE = CLOFBUS.Class_Desc.
     FIND PRODRI WHERE PRODRI.Product = LC_Product
                   AND PRODRI.Class_Code = {&SELF-NAME} NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PRODRI THEN
        {incl\MsgRNA.i "IP0001"}
  END.
  ELSE DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODTMPL.Cover
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.Cover MAIN-WIN
ON HELP OF PRODTMPL.Cover IN FRAME MAIN-UPDATE-FRAME /* Cover */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_Cover
  &SCOPED-DEFINE DISPLAY-MSG   yes
  &SCOPED-DEFINE NO-ASSIGN     yes  
  {incl\FldHelp.i "help\Coverage.w(True,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE NO-ASSIGN
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.Cover MAIN-WIN
ON LEAVE OF PRODTMPL.Cover IN FRAME MAIN-UPDATE-FRAME /* Cover */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_Cover
  &SCOPED-DEFINE DISPLAY-MSG   yes
  &SCOPED-DEFINE MAIN-UNIQUE   MAIN-BUFFER.Product = LC_PRODUCT AND ~
      MAIN-BUFFER.Str_No = LI_StrNo AND ~
      MAIN-BUFFER.Cover = {&SELF-NAME}:SCREEN-VALUE
  {incl\TM-MUniq.i}
  Assign {&SELF-NAME}.
  {incl\IFHelpGo.i}
  FIND COVERAGE WHERE COVERAGE.Cover BEGINS {&SELF-NAME} NO-LOCK NO-ERROR.
  IF AVAILABLE COVERAGE AND
     NOT AMBIGUOUS COVERAGE THEN DO:
     ASSIGN {&SELF-NAME}:SCREEN-VALUE  = COVERAGE.Cover
            {&SELF-NAME}               = COVERAGE.Cover
            {&DESC-FIELD}:SCREEN-VALUE = COVERAGE.Eng_Desc
            LC_CovrDes1                = COVERAGE.Eng_Desc
            LC_Cover-1                 = COVERAGE.Cover
            LC_Type = COVERAGE.Ins_Type.
  END.
  ELSE DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  &UNDEFINE MAIN-UNIQUE
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_SIList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_SIList MAIN-WIN
ON HELP OF LC_SIList IN FRAME MAIN-UPDATE-FRAME
DO:
   IF LC_Action = "View" THEN RETURN.
   DEF VAR LC_RETURN AS CHAR          NO-UNDO.
   DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
   ASSIGN LH_PARENT           = SELF:FRAME
          LC_RETURN           = PRODTMPL.SI_List
          LH_PARENT:SENSITIVE = no.

  RUN help\PTmplSel.w(False, PRODTMPL.Product, PRODTMPL.Str_No, INPUT-OUTPUT LC_RETURN).

  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         LH_PARENT:SENSITIVE = yes.
  IF LC_RETURN <> ? THEN DO:
     ASSIGN LC_SIList:LIST-ITEMS = LC_Return
            PRODTMPL.SI_List = LC_Return.
     DISPLAY LC_SIList
        WITH FRAME MAIN-UPDATE-FRAME.
     APPLY "ENTRY" TO LC_SIList.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_SIList MAIN-WIN
ON LEAVE OF LC_SIList IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN LC_RelatedCOver:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_SIList MAIN-WIN
ON VALUE-CHANGED OF LC_SIList IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN LC_Work = {&SELF-NAME}:SCREEN-VALUE.
   IF LC_Work <> "" THEN DO:
      FIND COVERAGE WHERE COVERAGE.Cover = LC_Work NO-LOCK NO-ERROR.
      IF NOT AVAILABLE COVERAGE THEN
         ASSIGN LC_RelatedCOver = "*** Error - Not Found ***".
      ELSE
         ASSIGN LC_RelatedCOver = COVERAGE.Eng_Desc.
      ASSIGN LC_RelatedCOver:VISIBLE = yes
             LC_RelatedCOver:SCREEN-VALUE = LC_RelatedCover.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LL_Notes1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Notes1 MAIN-WIN
ON VALUE-CHANGED OF LL_Notes1 IN FRAME MAIN-FRAME /* Notes */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Used
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Used MAIN-WIN
ON VALUE-CHANGED OF LL_Used IN FRAME MAIN-FRAME /* Template Used */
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
   B_Dupl:SENSITIVE = no.
   IF B_Add:SENSITIVE AND
      NOT CAN-FIND(FIRST POLCOM WHERE POLCOM.Rec_Type = "0"
                                  AND POLCOM.Product = LC_Product-1 NO-LOCK) AND
      NOT CAN-FIND(FIRST POLCOM WHERE POLCOM.Rec_Type = "1"
                                  AND POLCOM.Product = LC_Product-1 NO-LOCK) THEN DO:
      ASSIGN B_Dupl:SENSITIVE = yes.
   END.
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
   {incl\TM-MNVCh.i}
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      RUN lib\GetClass.p (PRODTMPL.Class_Code, no, OUTPUT LC_ClassDesc).
      ASSIGN LC_ClassDesc:SCREEN-VALUE = LC_ClassDesc
             LC_Cover-1 = PRODTMPL.Cover
             LC_CovrDes1 = COVERAGE.Eng_Desc
             LL_Notes = (TRIM(PRODTMPL.NotesEng) + 
                         TRIM(PRODTMPL.NotesFrn) + 
                         TRIM(PRODTMPL.NotesArb) <> "" )
             LL_Notes1 = LL_Notes
             PRODTMPL.AsPerEng:VISIBLE = (PRODTMPL.AsPerCode <> "0")
             BN_Reorder:SENSITIVE = B_Edit:SENSITIVE
             BN_SAR:SENSITIVE = yes
             BN_AddMany:SENSITIVE = B_Add:SENSITIVE.
      DISPLAY LC_WatchOut WHEN LL_Used
         WITH FRAME MAIN-FRAME.
      IF B_Edit:SENSITIVE THEN DO:
         FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.Product = LC_Product 
                                  AND MAIN-BUFFER.Str_No  = LI_StrNo
                                   USE-INDEX PRODORDER NO-LOCK NO-ERROR.
         BN_MoveUp:SENSITIVE = (IF MAIN-BUFFER.Cover = {&MAIN-TABLE}.Cover
                                   THEN no ELSE yes).
         FIND LAST  MAIN-BUFFER WHERE MAIN-BUFFER.Product = LC_Product 
                                  AND MAIN-BUFFER.Str_No  = LI_StrNo
                                   USE-INDEX PRODORDER NO-LOCK NO-ERROR.
         BN_MoveDown:SENSITIVE = (IF MAIN-BUFFER.Cover = {&MAIN-TABLE}.Cover
                                     THEN no ELSE yes).
      END.
      ELSE DO:
         ASSIGN BN_MoveUp:SENSITIVE = no
                BN_MoveDown:SENSITIVE = no.
      END.
   END.
   ELSE DO:
      ASSIGN BN_Reorder:SENSITIVE  = no
             BN_MoveUp:SENSITIVE   = no
             BN_SAR:SENSITIVE      = no
             BN_MoveDown:SENSITIVE = no
             BN_AddMany:SENSITIVE  = B_Add:SENSITIVE
             B_Dupl:SENSITIVE = no
             LL_Notes  = no
             LL_Notes1 = no.
      IF B_Add:SENSITIVE AND
         NOT CAN-FIND(FIRST POLCOM WHERE POLCOM.Rec_Type = "0"
                                     AND POLCOM.Product = LC_Product-1 NO-LOCK) AND
         NOT CAN-FIND(FIRST POLCOM WHERE POLCOM.Rec_Type = "1"
                                     AND POLCOM.Product = LC_Product-1 NO-LOCK) THEN DO:
         B_Dupl:SENSITIVE = yes.
      END.
   END.
   DISPLAY LL_Notes1
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME NOTES-FRAME
&Scoped-define SELF-NAME PRODTMPL.NotesArb
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.NotesArb MAIN-WIN
ON LEAVE OF PRODTMPL.NotesArb IN FRAME NOTES-FRAME /* Notes */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODTMPL.NotesEng
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.NotesEng MAIN-WIN
ON LEAVE OF PRODTMPL.NotesEng IN FRAME NOTES-FRAME /* Notes */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODTMPL.NotesFrn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.NotesFrn MAIN-WIN
ON LEAVE OF PRODTMPL.NotesFrn IN FRAME NOTES-FRAME /* Notes */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODTMPL.Order
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.Order MAIN-WIN
ON ENTRY OF PRODTMPL.Order IN FRAME MAIN-UPDATE-FRAME /* Order */
DO:
   APPLY "VALUE-CHANGED" TO PRODTMPL.Prem_Type.
   APPLY "VALUE-CHANGED" TO PRODTMPL.SI_Related.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.Order MAIN-WIN
ON LEAVE OF PRODTMPL.Order IN FRAME MAIN-UPDATE-FRAME /* Order */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} BEGINS "Z" THEN DO:
      MESSAGE "Please, Avoid Codes Starting with" SKIP
              "the letter (Z), since it has been" SKIP
              "reserved for Automatic Insertions."
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODTMPL.Path_Acc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.Path_Acc MAIN-WIN
ON LEAVE OF PRODTMPL.Path_Acc IN FRAME MAIN-UPDATE-FRAME /* TTY A/c */
DO:
   IF INTEGER({&SELF-NAME}:SCREEN-VALUE) < 1 THEN DO:
      MESSAGE "TTY A/c Valid Values are 1 to 9".
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME PRODTMPL.Prem_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.Prem_Type MAIN-WIN
ON VALUE-CHANGED OF PRODTMPL.Prem_Type IN FRAME MAIN-FRAME /* Premium Type */
DO:
   IF NOT AVAILABLE PRODTMPL THEN RETURN NO-APPLY.
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODTMPL.Prem_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.Prem_Type MAIN-WIN
ON VALUE-CHANGED OF PRODTMPL.Prem_Type IN FRAME MAIN-UPDATE-FRAME /* Premium Type */
DO:
   ASSIGN {&SELF-NAME}.
   RUN SetPremType.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME PRODTMPL.RatePer
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.RatePer MAIN-WIN
ON VALUE-CHANGED OF PRODTMPL.RatePer IN FRAME MAIN-FRAME /* Rate per */
DO:
   IF NOT AVAILABLE PRODTMPL THEN RETURN NO-APPLY.
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODTMPL.SAR_Formula
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.SAR_Formula MAIN-WIN
ON VALUE-CHANGED OF PRODTMPL.SAR_Formula IN FRAME MAIN-FRAME /* SAR Formula */
DO:
   IF NOT AVAILABLE PRODTMPL THEN RETURN NO-APPLY.
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODTMPL.SI_Related
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.SI_Related MAIN-WIN
ON VALUE-CHANGED OF PRODTMPL.SI_Related IN FRAME MAIN-FRAME /* Related to */
DO:
   IF NOT AVAILABLE PRODTMPL THEN RETURN NO-APPLY.
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODTMPL.SI_Related
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.SI_Related MAIN-WIN
ON VALUE-CHANGED OF PRODTMPL.SI_Related IN FRAME MAIN-UPDATE-FRAME /* Related to */
DO:
   ASSIGN {&SELF-NAME}.
   IF NOT {&SELF-NAME} THEN DO:
      ASSIGN PRODTMPL.MinSI_Pct:SENSITIVE     = no
             PRODTMPL.MinSI_Pct:SCREEN-VALUE  = "0"
             PRODTMPL.MaxSI_Pct:SENSITIVE     = no
             PRODTMPL.MaxSI_Pct:SCREEN-VALUE  = "0"
             PRODTMPL.MaxSI_Pct2:SENSITIVE    = no
             PRODTMPL.MaxSI_Pct2:SCREEN-VALUE = "0"
             LC_SIList:SENSITIVE = no
             LC_SIList:LIST-ITEMS = ""
             LC_SILIst = "".
   END.
   ELSE DO:
      ASSIGN PRODTMPL.MinSI_Pct:SENSITIVE     = yes
             PRODTMPL.MinSI_Pct:SCREEN-VALUE  = STRING(PRODTMPL.MinSI_Pct,">>9")
             PRODTMPL.MaxSI_Pct:SENSITIVE     = yes
             PRODTMPL.MaxSI_Pct:SCREEN-VALUE  = STRING(PRODTMPL.MaxSI_Pct,">>9")
             PRODTMPL.MaxSI_Pct2:SENSITIVE    = yes
             PRODTMPL.MaxSI_Pct2:SCREEN-VALUE = STRING(PRODTMPL.MaxSI_Pct,">>9")
             LC_SIList:SENSITIVE = yes
             LC_SIList:LIST-ITEMS = PRODTMPL.SI_List.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

FIND PRODSTR WHERE RECID(PRODSTR) = ENTITY-RECID NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODSTR THEN  RETURN "ERROR".

FIND PRODUCT WHERE PRODUCT.Product = PRODSTR.Product NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
FIND PRODRI  WHERE PRODRI.Product  = PRODUCT.Product
               AND PRODRI.OrderNo  = 1 NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODRI THEN DO:
     MESSAGE "You must Create U/w Limits First!" SKIP(1)
             "     Please do so, then retry."
        VIEW-AS ALERT-BOX INFORMATION.
     RETURN "ERROR".
  END.
  
FIND BRANCH WHERE BRANCH.Br_Code = PRODUCT.Br_Code NO-LOCK NO-ERROR.
  IF NOT AVAILABLE BRANCH THEN RETURN "ERROR".

RUN lib\GetCYDes.p(PRODUCT.Cur_Code, yes, OUTPUT LC_CurList).
  IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

ASSIGN LC_Cur       = ENTRY(2, LC_CurList)
       LI_1stRIPath = PRODRI.Class_Code
       LC_PRODUCT   = PRODUCT.Product
       LI_StrNo     = PRODSTR.Str_No
       LI_StrNo-1   = PRODSTR.Str_No
       LC_PRODUCT-1 = LC_PRODUCT
       LC_PRODUCT-2 = LC_PRODUCT
       LC_PRODUCT-3 = LC_PRODUCT
       LC_ProdDesc  = PRODUCT.Prod_Desc
       LC_ProdDes1  = PRODUCT.Prod_Desc
       LC_ProdDes2  = PRODUCT.Prod_Desc
       LC_ProdDes3  = PRODUCT.Prod_Desc
       LL_Used      = no
       LC_Journal   = BRANCH.Sub_Journal.
FIND LAST POLCOM WHERE POLCOM.Rec_Type = "1"
                   AND POLCOM.Product  = LC_Product NO-LOCK NO-ERROR.
IF AVAILABLE POLCOM THEN DO:
   LL_Used = (POLCOM.Str_No = PRODSTR.Str_No).
   IF NOT LL_Used THEN DO:
      FOR EACH POLCOM WHERE POLCOM.Rec_Type = "0"
                        AND POLCOM.Product  = LC_Product 
                        AND POLCOM.PIN <> 1 NO-LOCK:
          IF POLCOM.Str_No = PRODSTR.Str_No THEN DO:
             ASSIGN LL_Used = yes
                    LC_WatchOut = "Proposal(s) Exist(s) using Startegy".
             LEAVE.
          END.
      END.
   END.
   ELSE
      ASSIGN LC_WatchOut = "At least 1 Policy was Issued using Startegy".
END.
ASSIGN LL_CanDelete = (NOT LL_Used) OR GL_Develop.
RUN lib\Candoit.p ("PRODTMPL", "EditNotes", OUTPUT LL_CanEditNotes).

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
{incl\NoWindow.i}
&ELSE
{incl\UIB_NoW.i}
&ENDIF

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\ProdTmpl.msc}                /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Check_SAR MAIN-WIN 
PROCEDURE Check_SAR :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
   DEF VAR i AS INT NO-UNDO.
   DEF VAR j AS INT NO-UNDO.
   DEF VAR LI_ERRORS    AS INT  NO-UNDO.
   DEF VAR LC_ERRORS    AS CHAR NO-UNDO.
   DEF VAR LC_RIClass   AS CHAR NO-UNDO.
   DEF VAR LC_Clasimsme AS CHAR NO-UNDO.
   
   HIDE FRAME MAIN-FRAME.
   VIEW FRAME SAR-FRAME IN WINDOW MAIN-WIN.
   SAR-EDITOR = "WORKING ON IT, PLEASE BE PATIENT..., THANK YOU".
   DISPLAY LC_Product-2
           LC_ProdDes2
           SAR-EDITOR
      WITH FRAME SAR-FRAME.
   ASSIGN SAR-EDITOR = "".
   FOR EACH MAIN-BUFFER 
            WHERE MAIN-BUFFER.Product = LC_PRODUCT AND 
                  MAIN-BUFFER.Str_No  = LI_StrNo AND
                  MAIN-BUFFER.SAR_Formula = "0" NO-LOCK,
       EACH COVERAGE WHERE COVERAGE.Cover = MAIN-BUFFER.Cover NO-LOCK,
       EACH CLOFBUS  WHERE CLOFBUS.Class_Code = MAIN-BUFFER.Class_Code NO-LOCK
       BREAK BY MAIN-BUFFER.Class_Code:

       IF FIRST-OF(MAIN-BUFFER.Class_Code) THEN DO:
          ASSIGN i = i + 1     
                 SAR-EDITOR = SAR-EDITOR + CHR(13) + CHR(10) +
                              CHR(13) + CHR(10) +
                              STRING(i,">9") + "- " +
                              "SAR(" + MAIN-BUFFER.Class_Code + " - " + 
                                       CAPS(CLOFBUS.Class_Desc) + ") =" +
                                          CHR(13) + CHR(10) +
                              "         " + " SI (" + MAIN-BUFFER.Cover + "  -  " + COVERAGE.Eng_Desc + ")".
       END.
       ELSE
          ASSIGN SAR-EDITOR = SAR-EDITOR + CHR(13) + CHR(10) +
                              "       + " + "SI (" + MAIN-BUFFER.Cover + "  -  " + COVERAGE.Eng_Desc + ")".
   END.
   ASSIGN LC_ERRORS = ""
          LI_ERRORS = 0.
   FOR EACH MAIN-BUFFER 
            WHERE MAIN-BUFFER.Product = LC_PRODUCT NO-LOCK
       BREAK BY MAIN-BUFFER.Class_Code:

       FIND CLOFBUS WHERE CLOFBUS.Class_Code = MAIN-BUFFER.Class_Code 
                       NO-LOCK NO-ERROR.
       IF AVAILABLE CLOFBUS
          THEN LC_Clasimsme = CAPS(CLOFBUS.Class_Desc).
          ELSE LC_Clasimsme = "*** E R R O R *** CLASS OF BUSINESS NOT FOUND!".

       IF FIRST-OF(MAIN-BUFFER.Class_Code) THEN DO:
          ASSIGN j = 0
                 LC_RIClass = MAIN-BUFFER.Class_Code + " - " + LC_Clasimsme.
       END.
       IF MAIN-BUFFER.SAR_Formula = "0" THEN j = j + 1.
       IF LAST-OF(MAIN-BUFFER.Class_Code) THEN DO:
          IF j = 0 THEN DO:
             ASSIGN LI_ERRORS = LI_ERRORS + 1
                    LC_ERRORS = LC_ERRORS + STRING(LI_ERRORS, ">>9") + 
                                "- Class: " + LC_RIClass + CHR(13) + CHR(10).
          END.
       END.
   END.

   IF LI_ERRORS > 0 THEN
      LC_ERRORS = FILL("*", 120) + CHR(13) + CHR(10) +
                  FILL(" ", 35) +
                  "***** ATTENTION! THIS PRODUCT CONTAINS " +
                  STRING(LI_ERRORS, ">>9") + " ERROR(S) *****" + 
                  CHR(13) + CHR(10) +
                  FILL("*", 120) + CHR(13) + CHR(10) +
                  CHR(13) + CHR(10) + 
                  "THE FOLLOWING R/I CESSION(S) HAVE NO SUM AT RISK:" +
                  CHR(13) + CHR(10) + CHR(13) + CHR(10) +
                  LC_ERRORS + CHR(13) + CHR(10) +
                  FILL("*", 120) + CHR(13) + CHR(10).
   IF i > 0 THEN
   ASSIGN SAR-EDITOR = LC_ERRORS + 
                       (IF LI_ERRORS > 0
                           THEN "BUT AS IS, IT " ELSE "THIS PRODUCT ") +
                       (IF i = 1 THEN "WILL GENERATE ONLY ONE R/I CESSION" 
                                 ELSE "MAY GENERATE UP TO " + (STRING(i,">>9") + " R/I CESSIONS")) +
                       ", where SUM AT RISK is COMPUTED as:" + 
                       SAR-EDITOR.
   ELSE ASSIGN SAR-EDITOR = LC_ERRORS.
   DISPLAY SAR-EDITOR
      WITH FRAME SAR-FRAME IN WINDOW MAIN-WIN.
   ENABLE SAR-EDITOR
      WITH FRAME SAR-FRAME IN WINDOW MAIN-WIN.
   UPDATE Btn_SAR-OK
     WITH FRAME SAR-FRAME  IN WINDOW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyFrom MAIN-WIN 
PROCEDURE CopyFrom :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cList  AS CHAR NO-UNDO.
DEF VAR cFromProduct AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN cList = "".
   FOR EACH B-PRODUCT NO-LOCK:
       IF B-PRODUCT.Product = PRODUCT.Product THEN NEXT.
       IF NOT CAN-FIND(FIRST B-PRODTMPL WHERE B-PRODTMPL.Product = B-PRODUCT.Product NO-LOCK) THEN NEXT.
       cList = cList + "," + B-PRODUCT.Product + " - " + REPLACE(B-PRODUCT.Prod_Desc,",", " ").
   END.
   IF cList = "" THEN RETURN "ERROR".
   ASSIGN cList = SUBSTR(cList,2)
          cFromProduct = "" 
          LC_Work = "".
   RUN util\InpSel.w ("Product",
                     "Copy Covers from Product...",
                     cList,
                     "Please Select the Product which Covers are to be Copied to " + LC_ProdDes1,
                     INPUT-OUTPUT cFromProduct).
   IF cFromProduct = "" OR
      cFromProduct = ? THEN DO:
      MESSAGE "No Product was Selected!" SKIP
              "Operation wsa Aborted." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   IF CAN-FIND (FIRST B-PRODTMPL WHERE B-PRODTMPL.Product = LC_Product NO-LOCK) THEN DO:
      LC_Work = "Product Existing Covers will be DELETED!".
   END.
   LL_Work = no.
   MESSAGE "You've Selected to Copy Covers:" SKIP(1)
           " - From:" cFromProduct SKIP
           " - To:" LC_ProdDes1 SKIP
           LC_Work SKIP(1)
           "    Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   ASSIGN cFromProduct = SUBSTR(cFromProduct,1,3)
          LC_Work = "".

   CLOSE QUERY MAIN-BRW.
   FOR EACH B-PRODTMPL WHERE B-PRODTMPL.Product = LC_Product:
       DELETE B-PRODTMPL.
   END.

   FOR EACH B-PRODTMPL WHERE B-PRODTMPL.Product = cFromProduct NO-LOCK:
       CREATE PRODTMPL.
       BUFFER-COPY B-PRODTMPL
                TO   PRODTMPL
            ASSIGN   PRODTMPL.Product = LC_Product.
   END.
   RUN Open_Query.
   APPLY "ENTRY" TO MAIN-BRW.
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
  /* Hide all frames. */
  HIDE FRAME MAIN-FRAME.
  HIDE FRAME MAIN-UPDATE-FRAME.
  HIDE FRAME NOTES-FRAME.
  HIDE FRAME ORDER-FRAME.
  HIDE FRAME SAR-FRAME.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Edit_Notes MAIN-WIN 
PROCEDURE Edit_Notes :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
   DEF VAR i AS INT NO-UNDO.
   DEF VAR j AS INT NO-UNDO.
   
   HIDE FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
   VIEW FRAME NOTES-FRAME IN WINDOW MAIN-WIN.

   DISPLAY LC_Product-3
           LC_ProdDes3
           LC_Cover-1
           LC_CovrDes1
           PRODTMPL.NotesEng 
           PRODTMPL.NotesFrn
           PRODTMPL.NotesArb 
      WITH FRAME NOTES-FRAME IN WINDOW MAIN-WIN.

   LL_EditNotes = no.
   IF LC_Action <> "View" THEN DO:
      ENABLE PRODTMPL.NotesEng 
             PRODTMPL.NotesFrn
             PRODTMPL.NotesArb 
             Bn_NotesDone
      WITH FRAME NOTES-FRAME IN WINDOW MAIN-WIN.
   END.
   ELSE DO: 
      DISABLE PRODTMPL.NotesEng PRODTMPL.NotesFrn PRODTMPL.NotesArb 
         WITH FRAME NOTES-FRAME.
      ENABLE Bn_NotesDone 
             Bn_EditNotes WHEN LL_CanEditNotes
        WITH FRAME NOTES-FRAME IN WINDOW MAIN-WIN.
   END.

   WAIT-FOR "CHOOSE" OF Bn_NotesDone IN FRAME NOTES-FRAME.
   HIDE FRAME NOTES-FRAME.
   VIEW FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
      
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
  DISPLAY LC_Product-1 LC_ProdDes1 LI_StrNo LL_Notes1 LC_ClassDesc LL_Used 
          ORDER-FILL 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE PRODTMPL THEN 
    DISPLAY PRODTMPL.AsPerCode PRODTMPL.AsPerEng PRODTMPL.SI_Related 
          PRODTMPL.RatePer PRODTMPL.Prem_Type PRODTMPL.SAR_Formula 
          PRODTMPL.Path_Acc 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done B_Dupl 
         MAIN-BRW BN_MoveUp BN_AddMany BN_Reorder BN_MoveDown 
         PRODTMPL.AsPerCode PRODTMPL.AsPerEng LL_Notes1 PRODTMPL.SI_Related 
         PRODTMPL.RatePer PRODTMPL.Prem_Type PRODTMPL.SAR_Formula LL_Used 
         Bn_SAR 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_Product LC_ProdDesc LI_StrNo-1 LC_Type LC_Cover LC_COB LC_Cur 
          LC_SIList LL_Notes 
      WITH FRAME MAIN-UPDATE-FRAME.
  IF AVAILABLE PRODTMPL THEN 
    DISPLAY PRODTMPL.Cover PRODTMPL.Class_Code PRODTMPL.Order PRODTMPL.Path_Acc 
          PRODTMPL.Main_Cover PRODTMPL.First_Loss PRODTMPL.SAR_Formula 
          PRODTMPL.Prem_Type PRODTMPL.RatePer PRODTMPL.SI_Related 
          PRODTMPL.MinSI_Amt PRODTMPL.MaxSI_Amt PRODTMPL.MaxSI_Amt2 
          PRODTMPL.MinSI_Pct PRODTMPL.MaxSI_Pct PRODTMPL.MaxSI_Pct2 
          PRODTMPL.MinRate PRODTMPL.MaxRate PRODTMPL.MaxRate2 PRODTMPL.FlatPrem 
          PRODTMPL.FlatPremMax PRODTMPL.FlatPremMax2 
      WITH FRAME MAIN-UPDATE-FRAME.
  ENABLE PRODTMPL.Class_Code PRODTMPL.Path_Acc PRODTMPL.Main_Cover 
         PRODTMPL.First_Loss PRODTMPL.SAR_Formula PRODTMPL.Prem_Type 
         PRODTMPL.SI_Related LC_SIList PRODTMPL.MinSI_Amt PRODTMPL.MaxSI_Amt 
         PRODTMPL.MaxSI_Amt2 PRODTMPL.MinSI_Pct PRODTMPL.MaxSI_Pct 
         PRODTMPL.MaxSI_Pct2 PRODTMPL.MinRate PRODTMPL.MaxRate 
         PRODTMPL.MaxRate2 PRODTMPL.FlatPrem PRODTMPL.FlatPremMax 
         PRODTMPL.FlatPremMax2 B_OK_MAIN B_Cancel_MAIN BN_First_Main 
         BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN Bn_Notes 
      WITH FRAME MAIN-UPDATE-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY LC_Product-3 LC_ProdDes3 LC_Cover-1 LC_CovrDes1 
      WITH FRAME NOTES-FRAME.
  IF AVAILABLE PRODTMPL THEN 
    DISPLAY PRODTMPL.AsPerCode PRODTMPL.AsPerEng PRODTMPL.AsPerFrn 
          PRODTMPL.AsPerArb PRODTMPL.NotesEng PRODTMPL.NotesFrn 
          PRODTMPL.NotesArb 
      WITH FRAME NOTES-FRAME.
  ENABLE PRODTMPL.AsPerCode PRODTMPL.AsPerEng PRODTMPL.AsPerFrn 
         PRODTMPL.AsPerArb PRODTMPL.NotesEng PRODTMPL.NotesFrn 
         PRODTMPL.NotesArb Bn_NotesDone 
      WITH FRAME NOTES-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-NOTES-FRAME}
  FRAME NOTES-FRAME:SENSITIVE = NO.
  DISPLAY LC_Product-2 LC_ProdDes2 SAR-EDITOR 
      WITH FRAME SAR-FRAME.
  ENABLE Btn_SAR-OK 
      WITH FRAME SAR-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-SAR-FRAME}
  FRAME SAR-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME.
  ENABLE ORDER-RADIO USE_PRIMARY RECT-3 B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LockRecord MAIN-WIN 
PROCEDURE LockRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME NOTES-FRAME:
   FIND CURRENT PRODTMPL EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE PRODTMPL THEN DO:
      ASSIGN LL_EditNotes = yes
             Bn_EditNotes:SENSITIVE = no.
      ENABLE {&LIST-6}
             PRODTMPL.NotesEng 
             PRODTMPL.NotesFrn
             PRODTMPL.NotesArb 
             Bn_NotesDone
      WITH FRAME NOTES-FRAME IN WINDOW MAIN-WIN.
      APPLY "ENTRY" TO PRODTMPL.AsPerCode.
   END.
   ELSE DO:
      MESSAGE "Record Locked by Another User - Try Later" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SELECT-MANY MAIN-WIN 
PROCEDURE SELECT-MANY :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR i         AS INT              NO-UNDO.
DEF VAR LI_Order  AS INT              NO-UNDO.
DEF VAR LC_Cover  LIKE COVERAGE.Cover NO-UNDO.
DEF VAR LH_PARENT AS WIDGET-HANDLE    NO-UNDO.

ASSIGN LC_Work = "".
RUN help\CoverSel.w (False, INPUT-OUTPUT LC_WORK).
IF TRIM(LC_WORK) = "" THEN RETURN.

DO WITH FRAME MAIN-FRAME:
 DO TRANSACTION ON ERROR UNDO, RETURN:
   /* FIND LAST  MAIN-BUFFER WHERE MAIN-BUFFER.Product = LC_Product 
                           USE-INDEX PRODORDER NO-LOCK NO-ERROR.
   IF AVAILABLE MAIN-BUFFER THEN LI_Order = MAIN-BUFFER.Order. */
   
   DO i = 1 to NUM-ENTRIES(LC_WORK):
      LC_Cover = ENTRY(i, LC_WORK).
      FIND COVERAGE WHERE COVERAGE.Cover = LC_Cover NO-LOCK NO-ERROR.
      FIND PRODTMPL WHERE PRODTMPL.Product = LC_Product 
                      AND PRODTMPL.Str_No  = LI_StrNo
                      AND PRODTMPL.Cover = LC_Cover NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODTMPL AND
             AVAILABLE COVERAGE THEN DO:
         CREATE PRODTMPL.
         ASSIGN PRODTMPL.Product        = LC_Product
                PRODTMPL.Str_No         = LI_StrNo
                PRODTMPL.Cover          = LC_Cover
                LI_Order                = LI_Order + 1
                PRODTMPL.Order          = "Z" + STRING(LI_Order,"99")
                PRODTMPL.Class_Code     = LI_1stRIPath 
                PRODTMPL.Optional_Cover = yes
                PRODTMPL.Sub_Journal    = LC_Journal
                PRODTMPL.Acc_Dest       = PRODUCT.Acc_Dest
                PRODTMPL.Stamp_RegNo    = PRODSTR.Stamp_RegNo 
                PRODTMPL.Tax_RegNo      = PRODSTR.Tax_RegNo
                PRODTMPL.SAR_Formula    = "1".
      END.
   END.
   OPEN QUERY MAIN-BRW 
              FOR EACH {&MAIN-TABLE} 
                       {&MAIN-WHERE} NO-LOCK
                       {&MAIN-By-1}.
   GET LAST MAIN-BRW.
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      MAIN-REC = RECID({&MAIN-TABLE}).
      REPOSITION MAIN-BRW TO RECID(MAIN-REC).
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
 END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetPremType MAIN-WIN 
PROCEDURE SetPremType :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   CASE PRODTMPL.Prem_Type:
        WHEN "1" THEN DO:   /* Rate */
           ASSIGN PRODTMPL.MinRate:SENSITIVE         = yes 
                  PRODTMPL.MaxRate:SENSITIVE         = yes 
                  PRODTMPL.MaxRate2:SENSITIVE        = yes 
                  PRODTMPL.MinRate:SCREEN-VALUE      = STRING(PRODTMPL.MinRate,">>9.999")
                  PRODTMPL.MaxRate:SCREEN-VALUE      = STRING(PRODTMPL.MaxRate,">>9.999")
                  PRODTMPL.MaxRate2:SCREEN-VALUE     = STRING(PRODTMPL.MaxRate2,">>9.999")
                  PRODTMPL.FlatPrem:SENSITIVE        = no
                  PRODTMPL.FlatPrem:SCREEN-VALUE     = "0"
                  PRODTMPL.FlatPremMax:SENSITIVE     = no
                  PRODTMPL.FlatPremMax:SCREEN-VALUE  = "0"
                  PRODTMPL.FlatPremMax2:SENSITIVE    = no
                  PRODTMPL.FlatPremMax2:SCREEN-VALUE = "0".
           IF PRODUCT.WholePeriod THEN DO:
              ASSIGN PRODTMPL.RatePer:SENSITIVE    = yes
                     PRODTMPL.RatePer:SCREEN-VALUE = (IF PRODTMPL.RatePer = "" 
                                                         THEN "A" 
                                                         ELSE PRODTMPL.RatePer)
                     LL_WORK = PRODTMPL.RatePer:DISABLE("Not Applicable").
           END.
           ELSE DO:
              ASSIGN PRODTMPL.RatePer:SENSITIVE    = no
                     PRODTMPL.RatePer              = "A"
                     PRODTMPL.RatePer:SCREEN-VALUE = "A".
           END.
         END.
        WHEN "2" THEN DO:   /* Flat Premium */
           ASSIGN PRODTMPL.MinRate:SENSITIVE         = no
                  PRODTMPL.MaxRate:SENSITIVE         = no
                  PRODTMPL.MaxRate2:SENSITIVE        = no
                  PRODTMPL.MinRate:SCREEN-VALUE      = "0.000"
                  PRODTMPL.MaxRate:SCREEN-VALUE      = "0.000"
                  PRODTMPL.MaxRate2:SCREEN-VALUE     = "0.000"
                  PRODTMPL.FlatPrem:SENSITIVE        = yes
                  PRODTMPL.FlatPrem:SCREEN-VALUE     = STRING(PRODTMPL.FlatPrem,">,>>>,>>9")
                  PRODTMPL.FlatPremMax:SENSITIVE     = yes
                  PRODTMPL.FlatPremMax:SCREEN-VALUE  = STRING(PRODTMPL.FlatPremMax,">,>>>,>>9")
                  PRODTMPL.FlatPremMax2:SENSITIVE    = yes
                  PRODTMPL.FlatPremMax2:SCREEN-VALUE = STRING(PRODTMPL.FlatPremMax2,">,>>>,>>9")
                  PRODTMPL.RatePer:SENSITIVE         = no
                  PRODTMPL.RatePer:SCREEN-VALUE      = "".
         END.
        WHEN "3" THEN DO:   /* Rate Table */
           ASSIGN PRODTMPL.MinRate:SENSITIVE         = no
                  PRODTMPL.MaxRate:SENSITIVE         = no
                  PRODTMPL.MaxRate2:SENSITIVE        = no
                  PRODTMPL.MinRate:SCREEN-VALUE      = "0.000"
                  PRODTMPL.MaxRate:SCREEN-VALUE      = "0.000"
                  PRODTMPL.MaxRate2:SCREEN-VALUE     = "0.000"
                  PRODTMPL.FlatPrem:SENSITIVE        = no
                  PRODTMPL.FlatPrem:SCREEN-VALUE     = "0"
                  PRODTMPL.FlatPremMax:SENSITIVE     = no
                  PRODTMPL.FlatPremMax:SCREEN-VALUE  = "0"
                  PRODTMPL.FlatPremMax2:SENSITIVE    = no
                  PRODTMPL.FlatPremMax2:SCREEN-VALUE = "0".
           IF PRODUCT.WholePeriod THEN DO:
              ASSIGN PRODTMPL.RatePer:SENSITIVE    = yes
                     PRODTMPL.RatePer:SCREEN-VALUE = (IF PRODTMPL.RatePer = "" 
                                                         THEN "A" 
                                                         ELSE PRODTMPL.RatePer)
                     LL_WORK = PRODTMPL.RatePer:DISABLE("Not Applicable").
           END.
           ELSE DO:
              ASSIGN PRODTMPL.RatePer:SENSITIVE    = no
                     PRODTMPL.RatePer              = "A"
                     PRODTMPL.RatePer:SCREEN-VALUE = "A".
           END.
         END.
   END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW based on EACH BUTTON's PRIVATE-DATA which 
              holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
  IF AVAILABLE PRODTMPL THEN DO:
     ASSIGN B_Add:SENSITIVE    = (ENTRY(1,B_Add:PRIVATE-DATA) = "1") AND LL_CanDelete
            B_Edit:SENSITIVE   = (ENTRY(1,B_Edit:PRIVATE-DATA) = "1") AND LL_CanDelete
            B_Delete:SENSITIVE = (ENTRY(1,B_Delete:PRIVATE-DATA) = "1") AND LL_CanDelete
            B_Open:SENSITIVE   = (ENTRY(1,B_Open:PRIVATE-DATA) = "1").
  END.
  ELSE DO:
     ASSIGN B_Add:SENSITIVE    = (ENTRY(1,B_Add:PRIVATE-DATA) = "1") AND LL_CanDelete
            B_Edit:SENSITIVE   = no
            B_Delete:SENSITIVE = no
            B_Open:SENSITIVE   = no.
  END.
  ASSIGN BN_AddMany:SENSITIVE = no
         BN_MoveDown:SENSITIVE = no
         BN_MoveUp:SENSITIVE = no
         Bn_SAR:SENSITIVE = no.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


