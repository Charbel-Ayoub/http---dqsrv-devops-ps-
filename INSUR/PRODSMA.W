&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\ProdSMA.w
      PURPOSE:  Product SMA Design
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  Oct. 7, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           PRODSMA
&SCOPED-DEFINE MAIN-TABLE       PRODSMA
&SCOPED-DEFINE MAIN-KEY         PRODSMA.FieldOrder
&SCOPED-DEFINE MAIN-KEY1        PRODSMA.FieldID
&SCOPED-DEFINE MAIN-LOG         PRODSMA.Product + "-" + STRING(PRODSMA.FieldID,"XXX-XXXX")
&SCOPED-DEFINE MAIN-WHERE       WHERE PRODSMA.Product = LC_Product AND PRODSMA.Str_No = LI_StrNo NO-LOCK, ~
 EACH SMAFIELD OF PRODSMA 
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     LC_ProdDesc LC_Product LC_EngLabel LC_FieldFormat LC_FieldType LC_Tbl_Name LI_FieldLength LL_GetSI LC_FieldAssist ~
    LI_StrNo1 SMAFIELD.FieldNo  CVRATES-BRW
&SCOPED-DEFINE MKL              {&MAIN-KEY} {&MAIN-KEY1}
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no {&MAIN-KEY1}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          PRODSMA.FieldLevel
&SCOPED-DEFINE BUTTONS-2        CVRATES-BRW
&SCOPED-DEFINE M-DEL-MSG       "Field: " + {&MAIN-LOG} SKIP(1) ~
                               "Proceed with DELETE"
&SCOPED-DEFINE MAIN-VALIDATE   insur\ProdSMA.vld
&SCOPED-DEFINE CAPS-LIST       PRODSMA.FieldID
&SCOPED-DEFINE RETURN-LIST     PRODSMA.IsMandatory, PRODSMA.ToPrint
&SCOPED-DEFINE MANDATORY-LIST  PRODSMA.FieldID

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER ENTITY-RECID AS RECID         NO-UNDO.
    DEF INPUT PARAMETER WIN-HANDLE   AS WIDGET-HANDLE NO-UNDO.
&ELSE
   DO:
      DEF VAR ENTITY-RECID AS RECID NO-UNDO.
      FIND PRODUCT WHERE PRODUCT.Product = "MFA" NO-LOCK NO-ERROR.
      FIND FIRST PRODSTR OF PRODUCT NO-LOCK NO-ERROR.
      IF AVAILABLE PRODSTR THEN ENTITY-RECID = RECID(PRODSTR).
                           ELSE ENTITY-RECID = ?.
   END.
&ENDIF


{incl\TM-Init.i}
{incl\GetProg.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

DEF NEW SHARED TEMP-TABLE SMARATES LIKE SMARATES.

DEF VAR LC_Journal LIKE JOURNAL.Sub_Journal NO-UNDO.
DEF VAR LL_CanDelete AS LOG   NO-UNDO.
DEF VAR LC_CurList   AS CHAR  NO-UNDO.
DEF VAR LC_Errors    AS CHAR  NO-UNDO.
DEF VAR LI_Errors    AS INT   NO-UNDO.
DEF VAR i            AS INT   NO-UNDO.
DEF VAR SMARATES-REC AS RECID NO-UNDO.
DEF VAR LL_CloseBrw  AS LOG   NO-UNDO.
DEF VAR LC_PolComHdr AS CHAR  NO-UNDO.
DEF VAR LC_Directory AS CHAR  NO-UNDO.
DEF VAR LI_Row       AS INT   NO-UNDO.

DEF BUFFER B-PRODSTR FOR PRODSTR.

DEF STREAM HdrStream.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CVRATES-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES SMARATES PRODSMA SMAFIELD

/* Definitions for BROWSE CVRATES-BRW                                   */
&Scoped-define FIELDS-IN-QUERY-CVRATES-BRW SMARATES.Cover SMARATES.CvrName ~
IF (SMARATES.Rate = 0)  then ("") else (IF (SMARATES.DefRate) then  (trim(string (SMARATES.Rate,">>>,>>>,>>9.99"))) else  (trim(string(SMARATES.Rate,">>9.999")))) ~
SMARATES.AddToSI SMARATES.Path_Seq SMARATES.SumIns ~
ENTRY ( INTEGER (SMARATES.Class_Code) + 1 , ",Any 1 Claim,Any 1 Event") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CVRATES-BRW 
&Scoped-define QUERY-STRING-CVRATES-BRW FOR EACH SMARATES ~
      WHERE SMARATES.FieldID = PRODSMA.FieldID NO-LOCK
&Scoped-define OPEN-QUERY-CVRATES-BRW OPEN QUERY CVRATES-BRW FOR EACH SMARATES ~
      WHERE SMARATES.FieldID = PRODSMA.FieldID NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CVRATES-BRW SMARATES
&Scoped-define FIRST-TABLE-IN-QUERY-CVRATES-BRW SMARATES


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PRODSMA.FieldOrder ~
(FILL ("-",PRODSMA.FieldLevel + 1) + " " + (STRING (PRODSMA.FieldID,"XXX-XXXX"))) ~
SMAFIELD.EngLabel ~
(STRING (PRODSMA.FieldLevel,"9")  +  IF (SMAFIELD.GetSI) THEN (" *") ELSE ("")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH PRODSMA ~
      WHERE PRODSMA.Product = LC_Product ~
 AND PRODSMA.Str_No = LI_StrNo NO-LOCK, ~
      EACH SMAFIELD OF PRODSMA NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PRODSMA ~
      WHERE PRODSMA.Product = LC_Product ~
 AND PRODSMA.Str_No = LI_StrNo NO-LOCK, ~
      EACH SMAFIELD OF PRODSMA NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PRODSMA SMAFIELD
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PRODSMA
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW SMAFIELD


/* Definitions for BROWSE RATES-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-RATES-BRW SMARATES.Cover SMARATES.CvrName ~
IF (SMARATES.Rate = 0)  then ("") else (IF (SMARATES.DefRate) then  (trim(string (SMARATES.Rate,">>>,>>>,>>9.99"))) else  (trim(string(SMARATES.Rate,">>9.999")))) ~
SMARATES.AddToSI 
&Scoped-define ENABLED-FIELDS-IN-QUERY-RATES-BRW 
&Scoped-define QUERY-STRING-RATES-BRW FOR EACH SMARATES ~
      WHERE SMARATES.FieldID = PRODSMA.FieldID NO-LOCK
&Scoped-define OPEN-QUERY-RATES-BRW OPEN QUERY RATES-BRW FOR EACH SMARATES ~
      WHERE SMARATES.FieldID = PRODSMA.FieldID NO-LOCK.
&Scoped-define TABLES-IN-QUERY-RATES-BRW SMARATES
&Scoped-define FIRST-TABLE-IN-QUERY-RATES-BRW SMARATES


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Definitions for FRAME MAIN-UPDATE-FRAME                              */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS SMAFIELD.FieldType SMAFIELD.GetSI ~
PRODSMA.IsMandatory PRODSMA.ToPrint PRODSMA.PrintWhen 
&Scoped-define ENABLED-TABLES SMAFIELD PRODSMA
&Scoped-define FIRST-ENABLED-TABLE SMAFIELD
&Scoped-define SECOND-ENABLED-TABLE PRODSMA
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_CopyFrom ~
B_ORDER B_Reports B_HELP Btn_Done LL_ShowSI LL_Used MAIN-BRW BN_MoveUp ~
BN_MoveDown BN_AddMany BN_DecLvl BN_IncLvl BN_Renumber LC_Help2 BN_SameAs ~
Bn_WordHdr RATES-BRW 
&Scoped-Define DISPLAYED-FIELDS SMAFIELD.FieldType SMAFIELD.FieldNo ~
SMAFIELD.GetSI PRODSMA.IsMandatory SMAFIELD.FieldFormat ~
SMAFIELD.FieldLength SMAFIELD.Tbl_Name PRODSMA.ToPrint PRODSMA.PrintWhen ~
PRODSMA.WordHeader 
&Scoped-define DISPLAYED-TABLES SMAFIELD PRODSMA
&Scoped-define FIRST-DISPLAYED-TABLE SMAFIELD
&Scoped-define SECOND-DISPLAYED-TABLE PRODSMA
&Scoped-Define DISPLAYED-OBJECTS LL_ShowSI LI_StrNo LL_Used LC_Product-1 ~
LC_ProdDes1 LC_Help2 LC_CurCode ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LI_StrNo LL_Used SMAFIELD.FieldType SMAFIELD.FieldNo ~
SMAFIELD.GetSI PRODSMA.IsMandatory SMAFIELD.FieldFormat ~
SMAFIELD.FieldLength SMAFIELD.Tbl_Name LC_Help2 PRODSMA.ToPrint ~
PRODSMA.PrintWhen PRODSMA.WordHeader 
&Scoped-define List-2 LC_FieldType PRODSMA.FieldLevel PRODSMA.IsMandatory ~
PRODSMA.ToPrint PRODSMA.PrintWhen LL_GetSI PRODSMA.WordHeader 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN_AddMany 
     LABEL "Add &Many":L 
     SIZE 14 BY 1.14
     FONT 4.

DEFINE BUTTON BN_DecLvl 
     LABEL "<< Level":L 
     SIZE 14 BY 1.14
     FONT 4.

DEFINE BUTTON BN_IncLvl 
     LABEL "Level >>":L 
     SIZE 14 BY 1.14
     FONT 4.

DEFINE BUTTON BN_MoveDown 
     IMAGE-UP FILE "icons/nextsmlu":U
     IMAGE-DOWN FILE "icons/nextsmld":U
     IMAGE-INSENSITIVE FILE "icons/nextsmlh":U
     LABEL "Move Down":L 
     SIZE 4.4 BY .67 TOOLTIP "Move Down".

DEFINE BUTTON BN_MoveUp 
     IMAGE-UP FILE "icons/prevsmlu":U
     IMAGE-DOWN FILE "icons/prevsmld":U
     IMAGE-INSENSITIVE FILE "icons/prevsmlh":U
     LABEL "Move Up":L 
     SIZE 4.4 BY .67 TOOLTIP "Move Up".

DEFINE BUTTON BN_Renumber 
     LABEL "&Renumber":L 
     SIZE 14 BY 1.14
     FONT 4.

DEFINE BUTTON BN_SameAs 
     LABEL "&Same as...":L 
     SIZE 14 BY 1.14 TOOLTIP "Copy Coverages from another Field"
     FONT 4.

DEFINE BUTTON Bn_WordHdr 
     LABEL "Create Microsoft &Word Header File" 
     SIZE 53.4 BY 1.14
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

DEFINE BUTTON B_CopyFrom 
     IMAGE-UP FILE "icons/copy_u":U
     IMAGE-DOWN FILE "icons/copy_d":U
     IMAGE-INSENSITIVE FILE "icons/copy_h":U
     LABEL "Copy From":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "&Delete":L 
     SIZE 5.6 BY 1.38.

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

DEFINE VARIABLE LC_Help2 AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 60 BY 3.38 TOOLTIP "User Directives when Editing field"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/y" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.1 TOOLTIP "Product Limits Currency"
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_ProdDes1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 73.2 BY 1.05
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product-1 AS CHARACTER FORMAT "X(5)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN 
     SIZE 8.4 BY 1.05
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LI_StrNo AS INTEGER FORMAT ">>>9":U INITIAL 0 
     LABEL "Str no" 
     VIEW-AS FILL-IN 
     SIZE 8.8 BY 1.05
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 4 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE RECT-67
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 14 BY 1.81.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 54.4 BY 1.33
     BGCOLOR 15 .

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 152.8 BY 1.86.

DEFINE VARIABLE LL_ShowSI AS LOGICAL INITIAL no 
     LABEL "&Show Sum Insured Fields Only":L 
     VIEW-AS TOGGLE-BOX
     SIZE 32.8 BY 1 TOOLTIP "Activate to show only S/I fields"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Used AS LOGICAL INITIAL no 
     LABEL "Design Used":L 
     VIEW-AS TOGGLE-BOX
     SIZE 21.2 BY 1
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

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons\cancel-u":U
     IMAGE-DOWN FILE "icons\cancel-d":U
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

DEFINE VARIABLE Cover-Help AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 40.2 BY 8.57 TOOLTIP "Read how to manipulate Coverages"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FieldAssist AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 65 BY 3.24 TOOLTIP "User Assistance"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurCode1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05 TOOLTIP "Product Limits Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_EngLabel AS CHARACTER FORMAT "X(50)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 74 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FieldFormat AS CHARACTER FORMAT "X(40)" 
     LABEL "Format" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 41 BY 1.05
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LC_Hdr AS CHARACTER FORMAT "X(256)":U INITIAL "Applicable Coverages" 
     VIEW-AS FILL-IN 
     SIZE 30.8 BY 1.14
     BGCOLOR 1 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_ProdDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 66.4 BY 1.05
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(4)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_Tbl_Name AS CHARACTER FORMAT "X(40)" 
     LABEL "Table" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 41 BY 1.05
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LI_FieldLength AS INTEGER FORMAT ">,>>>" INITIAL 0 
     LABEL "Length" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05 TOOLTIP "Maximum Length"
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LI_StrNo1 AS INTEGER FORMAT ">>>9":U INITIAL 0 
     LABEL "Stragegy No" 
     VIEW-AS FILL-IN 
     SIZE 8.8 BY 1.05
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_FieldType AS CHARACTER INITIAL "V" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Text", "T",
"Numeric", "N",
"Date", "D",
"Logical", "L",
"Code", "C",
"Long Text", "E",
"Header", "H",
"None", "V"
     SIZE 18.2 BY 7.38 TOOLTIP "Field type"
     FGCOLOR 4 FONT 23.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 92 BY 1.76.

DEFINE VARIABLE LL_GetSI AS LOGICAL INITIAL no 
     LABEL "Sum Insured":L 
     VIEW-AS TOGGLE-BOX
     SIZE 16.2 BY .95 TOOLTIP "Sum Insured Applicable?"
     FGCOLOR 4 FONT 4.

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
DEFINE QUERY CVRATES-BRW FOR 
      SMARATES SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      PRODSMA, 
      SMAFIELD SCROLLING.

DEFINE QUERY RATES-BRW FOR 
      SMARATES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CVRATES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CVRATES-BRW MAIN-WIN _STRUCTURED
  QUERY CVRATES-BRW NO-LOCK DISPLAY
      SMARATES.Cover FORMAT "X(10)":U COLUMN-FGCOLOR 4
      SMARATES.CvrName COLUMN-LABEL "Applicable Coverages" FORMAT "X(40)":U
            COLUMN-FONT 4
      IF (SMARATES.Rate = 0)  then ("") else
(IF (SMARATES.DefRate) then  (trim(string (SMARATES.Rate,">>>,>>>,>>9.99"))) else  (trim(string(SMARATES.Rate,">>9.999")))) COLUMN-LABEL "Rate/mil!or Premium" FORMAT "X(12)":U
      SMARATES.AddToSI COLUMN-LABEL "Ded?" FORMAT "yes/":U COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 COLUMN-FONT 4
      SMARATES.Path_Seq COLUMN-LABEL "%Claim" FORMAT "  >>":U COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      SMARATES.SumIns COLUMN-LABEL "Min.Deduct! in C/y" FORMAT ">>>,>>>,>>>":U
      ENTRY ( INTEGER (SMARATES.Class_Code) + 1 ,
",Any 1 Claim,Any 1 Event") COLUMN-LABEL "Deductible!Type" FORMAT "X(13)":U
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 112.4 BY 11.95
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      PRODSMA.FieldOrder COLUMN-LABEL "Ord" FORMAT ">>9":U
      (FILL ("-",PRODSMA.FieldLevel + 1) + " " + (STRING (PRODSMA.FieldID,"XXX-XXXX"))) COLUMN-LABEL "Field ID" FORMAT "X(17)":U
      SMAFIELD.EngLabel COLUMN-LABEL "English Label" FORMAT "X(45)":U
            COLUMN-FONT 4
      (STRING (PRODSMA.FieldLevel,"9")  +  IF (SMAFIELD.GetSI) THEN (" *") ELSE ("")) COLUMN-LABEL "Lvl" FORMAT "X(3)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 76.8 BY 19
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE RATES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS RATES-BRW MAIN-WIN _STRUCTURED
  QUERY RATES-BRW NO-LOCK DISPLAY
      SMARATES.Cover FORMAT "X(9)":U COLUMN-FGCOLOR 4
      SMARATES.CvrName COLUMN-LABEL "Cover Name" FORMAT "X(36)":U
            COLUMN-FONT 4
      IF (SMARATES.Rate = 0)  then ("") else
(IF (SMARATES.DefRate) then  (trim(string (SMARATES.Rate,">>>,>>>,>>9.99"))) else  (trim(string(SMARATES.Rate,">>9.999")))) COLUMN-LABEL "Rate/Premium" FORMAT "X(13)":U
      SMARATES.AddToSI COLUMN-LABEL "Ded?" FORMAT "yes/":U COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 74 BY 7
         BGCOLOR 15 FGCOLOR 9 FONT 8 TOOLTIP "Applicable Coverages".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     LC_Product AT ROW 1.14 COL 10 COLON-ALIGNED
     LC_ProdDesc AT ROW 1.14 COL 26.4 COLON-ALIGNED NO-LABEL
     LI_StrNo1 AT ROW 1.14 COL 108.2 COLON-ALIGNED
     LC_FieldType AT ROW 1.19 COL 120.2 HELP
          "Cannot be Changed from here" NO-LABEL
     PRODSMA.FieldOrder AT ROW 2.24 COL 10 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Order"
          VIEW-AS FILL-IN NATIVE 
          SIZE 6.8 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     PRODSMA.FieldID AT ROW 2.24 COL 26.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Field"
          VIEW-AS FILL-IN NATIVE 
          SIZE 15.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LC_EngLabel AT ROW 2.24 COL 43 COLON-ALIGNED HELP
          "English Field Label" NO-LABEL
     PRODSMA.FieldLevel AT ROW 3.38 COL 10 COLON-ALIGNED AUTO-RETURN 
          LABEL "Level"
          VIEW-AS FILL-IN NATIVE 
          SIZE 6.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PRODSMA.IsMandatory AT ROW 3.38 COL 28.4
          VIEW-AS TOGGLE-BOX
          SIZE 14.2 BY .95
          FGCOLOR 1 FONT 4
     LC_FieldAssist AT ROW 3.43 COL 54 HELP
          "User Assist Field" NO-LABEL
     LC_FieldFormat AT ROW 4.52 COL 10 COLON-ALIGNED
     LC_Tbl_Name AT ROW 5.62 COL 10 COLON-ALIGNED
     PRODSMA.ToPrint AT ROW 6.71 COL 33.8
          VIEW-AS TOGGLE-BOX
          SIZE 8.4 BY .81 TOOLTIP "Print Data Item?"
          FGCOLOR 1 FONT 4
     PRODSMA.PrintWhen AT ROW 6.71 COL 42.6 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "if not Empty", "1":U,
"Always", "2":U,
"n/a", "0":U
          SIZE 38.8 BY .81 TOOLTIP "When to Print"
          FGCOLOR 4 FONT 4
     LC_Hdr AT ROW 7.48 COL 2 NO-LABEL
     LL_GetSI AT ROW 7.52 COL 98.2 HELP
          "Cannot be Changed from here"
     PRODSMA.WordHeader AT ROW 7.57 COL 40.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Header"
          VIEW-AS FILL-IN NATIVE 
          SIZE 36 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LC_CurCode1 AT ROW 7.57 COL 82.4 COLON-ALIGNED
     CVRATES-BRW AT ROW 8.71 COL 2 HELP
          "Applicable Coverages and Rates"
     SMAFIELD.FieldNo AT ROW 8.71 COL 137.4 COLON-ALIGNED
          LABEL "Field s/n" FORMAT ">>>>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 15.6 BY 1.05
          BGCOLOR 8 FGCOLOR 4 
     LI_FieldLength AT ROW 9.86 COL 137.4 COLON-ALIGNED
     Cover-Help AT ROW 12.1 COL 114.8 NO-LABEL
     B_OK_MAIN AT ROW 21 COL 2.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 21 COL 18.4 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 21 COL 63.2
     BN_Prev_Main AT ROW 21 COL 68.8
     BN_Next_Main AT ROW 21 COL 74.4
     BN_Last_Main AT ROW 21 COL 80
     B_HELP_MAIN AT ROW 21 COL 87 HELP
          "Help"
     RECT-8 AT ROW 20.81 COL 1.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 155 BY 22.67
         FONT 8
         TITLE "Product Subject Matter Assured Field":L.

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
         AT COL 45.8 ROW 3.57
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.43 COL 3.4 HELP
          "View Selected Record"
     B_Add AT ROW 1.43 COL 9 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.43 COL 14.6 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.43 COL 20.2 HELP
          "Delete Selected Record"
     B_CopyFrom AT ROW 1.43 COL 26 HELP
          "Copy SMA Design from..."
     B_ORDER AT ROW 1.43 COL 131 HELP
          "Change Order"
     B_Reports AT ROW 1.43 COL 136.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.43 COL 142.2 HELP
          "Help"
     Btn_Done AT ROW 1.43 COL 147.8 HELP
          "Exit this Process"
     LL_ShowSI AT ROW 1.57 COL 95 HELP
          "Select what to list"
     LI_StrNo AT ROW 3.1 COL 119.6 COLON-ALIGNED
     LL_Used AT ROW 3.1 COL 133.6 HELP
          "Is Product Design Used?"
     SMAFIELD.FieldType AT ROW 3.14 COL 94.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Text", "T":U,
"Numeric", "N":U,
"Date", "D":U,
"Logical", "L":U,
"Code", "C":U,
"Long Text", "E":U,
"Header", "H":U,
"None", "V":U
          SIZE 18 BY 7.29 TOOLTIP "Selected Field type"
          FGCOLOR 9 FONT 23
     LC_Product-1 AT ROW 3.38 COL 9.8 COLON-ALIGNED
     LC_ProdDes1 AT ROW 3.38 COL 18.6 COLON-ALIGNED NO-LABEL
     SMAFIELD.FieldNo AT ROW 4.19 COL 119.6 COLON-ALIGNED
          LABEL "s/n" FORMAT ">>>,>>>,>>9"
          VIEW-AS FILL-IN 
          SIZE 18 BY 1.05 TOOLTIP "Filed Unique no."
          FGCOLOR 1 
     MAIN-BRW AT ROW 4.71 COL 2 HELP
          "Product Strategy Subject Matter Assured Design"
     BN_MoveUp AT ROW 5.05 COL 80.6 HELP
          "Move Field Up"
     SMAFIELD.GetSI AT ROW 5.29 COL 121.6
          VIEW-AS TOGGLE-BOX
          SIZE 26.6 BY .95 TOOLTIP "Selected Field Requires a Sum Insured?"
          FGCOLOR 9 FONT 23
     BN_MoveDown AT ROW 5.67 COL 80.6 HELP
          "Move Field Down"
     PRODSMA.IsMandatory AT ROW 6.33 COL 121.6
          VIEW-AS TOGGLE-BOX
          SIZE 18.6 BY .81 TOOLTIP "Selected Field is Mandatory?"
          FGCOLOR 9 FONT 23
     BN_AddMany AT ROW 6.67 COL 79.8 HELP
          "Add Many Data Elements to Product Design"
     SMAFIELD.FieldFormat AT ROW 7.24 COL 119.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 33.2 BY 1.05 TOOLTIP "Selected Field Format"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     BN_DecLvl AT ROW 7.91 COL 79.8 HELP
          "Decrease Level"
     SMAFIELD.FieldLength AT ROW 8.33 COL 119.6 COLON-ALIGNED FORMAT ">,>>>"
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05 TOOLTIP "Selected Field Maximum Length"
          BGCOLOR 15 FGCOLOR 1 
     BN_IncLvl AT ROW 9.14 COL 79.8 HELP
          "Increase Level"
     SMAFIELD.Tbl_Name AT ROW 9.43 COL 119.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 33.2 BY 1.05
          BGCOLOR 15 FGCOLOR 3 FONT 4
     BN_Renumber AT ROW 10.38 COL 79.8 HELP
          "Renumber Data Elements"
     LC_Help2 AT ROW 10.67 COL 94.6 NO-LABEL
     BN_SameAs AT ROW 11.71 COL 79.8 HELP
          "Copy Coverages Structure from another Field"
     PRODSMA.ToPrint AT ROW 13.19 COL 79.8
          VIEW-AS TOGGLE-BOX
          SIZE 11.2 BY .86 TOOLTIP "Print Data Item"
          FGCOLOR 4 FONT 23
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 155 BY 22.91
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     PRODSMA.PrintWhen AT ROW 14.19 COL 80.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "if not Empty", "1":U,
"Always", "2":U,
"n/a", "0":U
          SIZE 15.2 BY 2.38 TOOLTIP "Print Condition"
          FGCOLOR 4 FONT 4
     Bn_WordHdr AT ROW 14.24 COL 101.4 HELP
          "Create Winword Header File"
     PRODSMA.WordHeader AT ROW 15.48 COL 99.2 COLON-ALIGNED
          LABEL "Hdr"
          VIEW-AS FILL-IN 
          SIZE 35.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LC_CurCode AT ROW 15.48 COL 139.6 COLON-ALIGNED
     RATES-BRW AT ROW 16.71 COL 80.6 HELP
          "Applicable Coverages"
     ORDER-FILL AT ROW 4.52 COL 148.2 COLON-ALIGNED NO-LABEL
     RECT-9 AT ROW 1.38 COL 36.8
     TOOLBAR-RECT AT ROW 1.1 COL 2
     RECT-67 AT ROW 4.71 COL 79.8
     "Product Subject Matter Assured Design" VIEW-AS TEXT
          SIZE 53.2 BY 1 AT ROW 1.52 COL 37.6
          BGCOLOR 15 FGCOLOR 9 FONT 23
     "Change" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 5.05 COL 85.2
          FONT 4
     "Order" VIEW-AS TEXT
          SIZE 5.6 BY .67 AT ROW 5.67 COL 85.2
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 155 BY 22.91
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
         TITLE              = "Policy Subject Matter Assured Design"
         COLUMN             = 35.6
         ROW                = 8.95
         HEIGHT             = 22.91
         WIDTH              = 155.2
         MAX-HEIGHT         = 22.91
         MAX-WIDTH          = 155.2
         VIRTUAL-HEIGHT     = 22.91
         VIRTUAL-WIDTH      = 155.2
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
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW FieldNo MAIN-FRAME */
/* BROWSE-TAB RATES-BRW LC_CurCode MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PRODSMA-MAIN".

/* SETTINGS FOR FILL-IN SMAFIELD.FieldFormat IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN SMAFIELD.FieldLength IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN SMAFIELD.FieldNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RADIO-SET SMAFIELD.FieldType IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX SMAFIELD.GetSI IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX PRODSMA.IsMandatory IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR LC_Help2 IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LC_Help2:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_ProdDes1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_StrNo IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Used IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET PRODSMA.PrintWhen IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RECTANGLE RECT-67 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SMAFIELD.Tbl_Name IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX PRODSMA.ToPrint IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN PRODSMA.WordHeader IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
/* BROWSE-TAB CVRATES-BRW LC_CurCode1 MAIN-UPDATE-FRAME */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "PRODSMA-FORM".

/* SETTINGS FOR EDITOR Cover-Help IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       Cover-Help:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE
       Cover-Help:READ-ONLY IN FRAME MAIN-UPDATE-FRAME        = TRUE.

ASSIGN 
       CVRATES-BRW:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME           = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN PRODSMA.FieldID IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
ASSIGN 
       PRODSMA.FieldID:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN PRODSMA.FieldLevel IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAFIELD.FieldNo IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN PRODSMA.FieldOrder IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR TOGGLE-BOX PRODSMA.IsMandatory IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_CurCode1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_EngLabel IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR LC_FieldAssist IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_FieldAssist:READ-ONLY IN FRAME MAIN-UPDATE-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_FieldFormat IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LC_FieldType IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LC_Hdr IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_ProdDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Tbl_Name IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_FieldLength IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_StrNo1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_GetSI IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR RADIO-SET PRODSMA.PrintWhen IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX PRODSMA.ToPrint IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PRODSMA.WordHeader IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME ORDER-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CVRATES-BRW
/* Query rebuild information for BROWSE CVRATES-BRW
     _TblList          = "ims.SMARATES"
     _Options          = "NO-LOCK"
     _Where[1]         = "SMARATES.FieldID = PRODSMA.FieldID"
     _FldNameList[1]   > ims.SMARATES.Cover
"SMARATES.Cover" ? "X(10)" "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.SMARATES.CvrName
"SMARATES.CvrName" "Applicable Coverages" "X(40)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"IF (SMARATES.Rate = 0)  then ("""") else
(IF (SMARATES.DefRate) then  (trim(string (SMARATES.Rate,"">>>,>>>,>>9.99""))) else  (trim(string(SMARATES.Rate,"">>9.999""))))" "Rate/mil!or Premium" "X(12)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.SMARATES.AddToSI
"SMARATES.AddToSI" "Ded?" "yes/" "logical" 15 4 4 ? ? ? no "Any Deductible?" no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.SMARATES.Path_Seq
"SMARATES.Path_Seq" "%Claim" "  >>" "integer" 15 4 ? ? ? ? no "% of Claim" no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.SMARATES.SumIns
"SMARATES.SumIns" "Min.Deduct! in C/y" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"ENTRY ( INTEGER (SMARATES.Class_Code) + 1 ,
"",Any 1 Claim,Any 1 Event"")" "Deductible!Type" "X(13)" ? ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CVRATES-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.PRODSMA,ims.SMAFIELD OF ims.PRODSMA"
     _Options          = "NO-LOCK"
     _Where[1]         = "PRODSMA.Product = LC_Product
 AND PRODSMA.Str_No = LI_StrNo"
     _FldNameList[1]   > ims.PRODSMA.FieldOrder
"PRODSMA.FieldOrder" "Ord" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(FILL (""-"",PRODSMA.FieldLevel + 1) + "" "" + (STRING (PRODSMA.FieldID,""XXX-XXXX"")))" "Field ID" "X(17)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.SMAFIELD.EngLabel
"SMAFIELD.EngLabel" "English Label" "X(45)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(STRING (PRODSMA.FieldLevel,""9"")  +  IF (SMAFIELD.GetSI) THEN ("" *"") ELSE (""""))" "Lvl" "X(3)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE RATES-BRW
/* Query rebuild information for BROWSE RATES-BRW
     _TblList          = "ims.SMARATES"
     _Options          = "NO-LOCK"
     _Where[1]         = "SMARATES.FieldID = PRODSMA.FieldID"
     _FldNameList[1]   > ims.SMARATES.Cover
"SMARATES.Cover" ? "X(9)" "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.SMARATES.CvrName
"SMARATES.CvrName" "Cover Name" "X(36)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"IF (SMARATES.Rate = 0)  then ("""") else
(IF (SMARATES.DefRate) then  (trim(string (SMARATES.Rate,"">>>,>>>,>>9.99""))) else  (trim(string(SMARATES.Rate,"">>9.999""))))" "Rate/Premium" "X(13)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.SMARATES.AddToSI
"SMARATES.AddToSI" "Ded?" "yes/" "logical" ? ? 4 ? ? ? no "Deductible?" no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE RATES-BRW */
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Product Subject Matter Assured Field */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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


&Scoped-define SELF-NAME BN_DecLvl
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_DecLvl MAIN-WIN
ON CHOOSE OF BN_DecLvl IN FRAME MAIN-FRAME /* << Level */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   DO TRANSACTION ON ERROR UNDO, RETURN:
      FIND PRODSMA WHERE RECID(PRODSMA) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE MAIN-BUFFER AND
         AVAILABLE PRODSMA THEN DO:  
         ASSIGN PRODSMA.FieldLevel = PRODSMA.FieldLevel - 1.
      END.
      FIND PRODSMA WHERE RECID(PRODSMA) = MAIN-REC NO-LOCK NO-ERROR.
   END.
   LL_WORK = MAIN-BRW:REFRESH().
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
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
&Scoped-define SELF-NAME BN_IncLvl
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_IncLvl MAIN-WIN
ON CHOOSE OF BN_IncLvl IN FRAME MAIN-FRAME /* Level >> */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   DO TRANSACTION ON ERROR UNDO, RETURN:
      FIND PRODSMA WHERE RECID(PRODSMA) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE MAIN-BUFFER AND
         AVAILABLE PRODSMA THEN DO:  
         ASSIGN PRODSMA.FieldLevel = PRODSMA.FieldLevel + 1.
      END.
      FIND PRODSMA WHERE RECID(PRODSMA) = MAIN-REC NO-LOCK NO-ERROR.
   END.
   LL_WORK = MAIN-BRW:REFRESH().
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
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
&Scoped-define SELF-NAME BN_MoveDown
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_MoveDown MAIN-WIN
ON CHOOSE OF BN_MoveDown IN FRAME MAIN-FRAME /* Move Down */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   LI_Row = MAIN-BRW:GET-REPOSITIONED-ROW().
   DO TRANSACTION ON ERROR UNDO, RETURN:
      FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.Product = LC_Product 
                               AND MAIN-BUFFER.Str_No  = LI_StrNo
                               AND MAIN-BUFFER.FieldOrder > PRODSMA.FieldOrder
                                EXCLUSIVE NO-ERROR.
      FIND PRODSMA WHERE RECID(PRODSMA) = MAIN-REC EXCLUSIVE NO-ERROR.
      IF AVAILABLE MAIN-BUFFER AND
         AVAILABLE PRODSMA THEN DO:  
         Assign LI_Work                = MAIN-BUFFER.FieldOrder
                MAIN-BUFFER.FieldOrder = PRODSMA.FieldOrder
                PRODSMA.FieldOrder     = LI_Work.
      END.
      RELEASE MAIN-BUFFER.
      RELEASE PRODSMA.
   END.
   OPEN QUERY MAIN-BRW 
              FOR EACH {&MAIN-TABLE} 
                       {&MAIN-WHERE} NO-LOCK
                       {&MAIN-By-1}.
   MAIN-BRW:SET-REPOSITIONED-ROW(LI_Row,"CONDITIONAL").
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
   LI_Row = MAIN-BRW:GET-REPOSITIONED-ROW().
   DO TRANSACTION ON ERROR UNDO, RETURN:
      FIND LAST  MAIN-BUFFER WHERE MAIN-BUFFER.Product = LC_Product 
                               AND MAIN-BUFFER.Str_No  = LI_StrNo
                               AND MAIN-BUFFER.FieldOrder < PRODSMA.FieldOrder
                                EXCLUSIVE NO-ERROR.
      FIND PRODSMA WHERE RECID(PRODSMA) = MAIN-REC EXCLUSIVE NO-ERROR.
      IF AVAILABLE MAIN-BUFFER AND
         AVAILABLE PRODSMA THEN DO:  
         Assign LI_Work                = MAIN-BUFFER.FieldOrder
                MAIN-BUFFER.FieldOrder = PRODSMA.FieldOrder
                PRODSMA.FieldOrder     = LI_Work.
      END.
      RELEASE MAIN-BUFFER.
      RELEASE PRODTMPL.
   END.
   OPEN QUERY MAIN-BRW 
              FOR EACH {&MAIN-TABLE} 
                       {&MAIN-WHERE} NO-LOCK
                       {&MAIN-By-1}.
   MAIN-BRW:SET-REPOSITIONED-ROW(LI_Row,"CONDITIONAL").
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


&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME BN_Renumber
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Renumber MAIN-WIN
ON CHOOSE OF BN_Renumber IN FRAME MAIN-FRAME /* Renumber */
DO:
   DEF VAR CURRENT-REC AS RECID NO-UNDO.
   DEF VAR LI_Order    AS INT   NO-UNDO.
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   
   DO TRANSACTION ON ERROR UNDO, RETURN:
      ASSIGN CURRENT-REC = RECID(PRODSMA)
             LI_Order    = 0.
      FOR EACH MAIN-BUFFER WHERE MAIN-BUFFER.Product = LC_Product
                             AND MAIN-BUFFER.Str_No  = LI_StrNo NO-LOCK:
          ASSIGN MAIN-REC = RECID(MAIN-BUFFER).
          FIND PRODSMA WHERE RECID(PRODSMA) = MAIN-REC 
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE PRODSMA THEN DO:
             MESSAGE "Product Design is Currently Locked by" SKIP
                     "another User - Please Try Later."
                VIEW-AS ALERT-BOX INFORMATION.
             UNDO, RETURN.
          END.
          ASSIGN LI_Order           = LI_Order + 1.
                 PRODSMA.FieldOrder = LI_Order.
          FIND PRODSMA WHERE RECID(PRODSMA) = MAIN-REC NO-LOCK NO-ERROR.
      END.
   END.
   
   MAIN-REC = CURRENT-REC.
   RUN Open_Query.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_SameAs
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_SameAs MAIN-WIN
ON CHOOSE OF BN_SameAs IN FRAME MAIN-FRAME /* Same as... */
DO:
   DEF VAR LC_FromField     AS CHAR     NO-UNDO.
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN LC_FromField = "".
   RUN util\InpChar.w ("Copying Coverages Structure from Field...",
                       "Enter Field ID", "XXX-XXXX",
                       "Enter Field ID which Coverages Structure you wish to Copy",
                       INPUT-OUTPUT LC_FromField,
                       INPUT-OUTPUT LL_Work).
   IF LL_Work THEN RETURN NO-APPLY.
   IF LC_FromField = PRODSMA.FieldID THEN DO:
      MESSAGE "Invalid Field ID - Cannot Copy from Self!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   FIND MAIN-BUFFER WHERE MAIN-BUFFER.Product = PRODUCT.Product
                      AND MAIN-BUFFER.Str_No  = PRODSTR.Str_No
                      AND MAIN-BUFFER.FieldID = LC_FromField NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER THEN DO:
      MESSAGE "Could not Find Field:" STRING(LC_FromField,"XXX-XXXX") "in Product Design!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF MAIN-BUFFER.CoversList = "" THEN DO:
      MESSAGE "Field:" STRING(LC_FromField,"XXX-XXXX") "has No Coverages!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   DO TRANSACTION ON ERROR UNDO, RETURN:
      FIND PRODSMA WHERE RECID(PRODSMA) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE PRODSMA THEN DO:  
         MESSAGE "Field:" STRING(PRODSMA.FieldID,"XXX-XXXX") "is Locked by Another User!"
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN NO-APPLY.
      END.
      FOR EACH SMARATES WHERE SMARATES.FieldID = PRODSMA.FieldID:
          DELETE SMARATES.
      END.

      /*** Copy Coverages Structure from MAIN-BUFFER to PRODSMA ***/
      ASSIGN PRODSMA.CoversList = MAIN-BUFFER.CoversList
             PRODSMA.DedPctList = MAIN-BUFFER.DedPctList 
             PRODSMA.DedType    = MAIN-BUFFER.DedType
             PRODSMA.DeductList = MAIN-BUFFER.DeductList
             PRODSMA.MinDedList = MAIN-BUFFER.MinDedList
             PRODSMA.RatesList  = MAIN-BUFFER.RatesList
             LI_WORK = NUM-ENTRIES(PRODSMA.CoversList).
      DO i = 1 TO LI_WORK:
         LC_WORK = ENTRY(i, PRODSMA.CoversList).
         FIND COVERAGE WHERE COVERAGE.Cover = LC_WORK NO-LOCK NO-ERROR.
         IF NOT AVAILABLE COVERAGE THEN DO:
            MESSAGE "Cover: " + LC_Work + " Not found in COVERAGES table!" SKIP
                    "Call System Administrator"
               VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
         END.
         FIND PRODTMPL WHERE PRODTMPL.Product = LC_Product
                         AND PRODTMPL.Str_No  = LI_StrNo
                         AND PRODTMPL.Cover   = LC_Work NO-LOCK NO-ERROR.
         IF NOT AVAILABLE PRODTMPL THEN DO:
            MESSAGE "Cover: " + LC_Work + " Not found in Product Template!" SKIP
                    "            It will not be Copied."
               VIEW-AS ALERT-BOX ERROR.
            NEXT.
         END.
         CREATE SMARATES.
         ASSIGN SMARATES.FieldID    = PRODSMA.FieldID
                SMARATES.Cover      = LC_WORK
                SMARATES.CvrName    = COVERAGE.Eng_Desc
                SMARATES.Rate       = DECIMAL(ENTRY(i,PRODSMA.RatesList))
                SMARATES.AddToSI    = (ENTRY(i,PRODSMA.DeductList) = "1")
                SMARATES.Path_Seq   = INTEGER(ENTRY(i,PRODSMA.DedPctList))
                SMARATES.SumIns     = DECIMAL(ENTRY(i,PRODSMA.MinDedList))
                SMARATES.Class_Code = ENTRY(i,PRODSMA.DedType)
                SMARATES.DefRate    = (PRODTMPL.Prem_Type = "2")
                SMARATES.SMADesc    = PRODTMPL.Order.
      END.
      /**********/
      FIND PRODSMA WHERE RECID(PRODSMA) = MAIN-REC NO-LOCK NO-ERROR.
   END.
   LL_WORK = MAIN-BRW:REFRESH().
   APPLY "ENTRY" TO MAIN-BRW.
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_WordHdr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_WordHdr MAIN-WIN
ON CHOOSE OF Bn_WordHdr IN FRAME MAIN-FRAME /* Create Microsoft Word Header File */
DO:
   RUN BuildWordHeader. 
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


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   CLOSE QUERY RATES-BRW.
   {incl\TM-Add.i}
   CLOSE QUERY CVRATES-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KCLM.i}
  CLOSE QUERY CVRATES-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_CopyFrom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_CopyFrom MAIN-WIN
ON CHOOSE OF B_CopyFrom IN FRAME MAIN-FRAME /* Copy From */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN CopyDesign.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
   CLOSE QUERY CVRATES-BRW.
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
  CLOSE QUERY CVRATES-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON ENTRY OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
   IF LC_Action = "View" THEN DO:
      ASSIGN LC_Hdr:VISIBLE        = LL_GetSI
             CVRATES-BRW:SENSITIVE = LL_GetSI
             CVRATES-BRW:VISIBLE   = LL_GetSI.
   END.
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
   CLOSE QUERY RATES-BRW.
   OPEN QUERY CVRATES-BRW
          FOR EACH SMARATES WHERE SMARATES.FieldID = PRODSMA.FieldID NO-LOCK
                BY SMARATES.SMADesc.
    LL_CloseBrw = yes.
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
   RUN reports\R-PrdSMA.p (PRODUCT.Product, LI_StrNo).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CVRATES-BRW
&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME CVRATES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CVRATES-BRW MAIN-WIN
ON DELETE-CHARACTER OF CVRATES-BRW IN FRAME MAIN-UPDATE-FRAME
DO:
   IF LC_Action = "View" OR
      NOT AVAILABLE SMARATES THEN RETURN NO-APPLY.
   IF NOT GL_Develop AND
      NOT LL_CanDelete THEN DO:
      MESSAGE "Subject Matter Design is Already Used" SKIP
              "Deleting a Coverage is not Allowed!."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   FIND SMARATES WHERE RECID(SMARATES) = SMARATES-REC.
   DELETE SMARATES.
   GET NEXT CVRATES-BRW NO-LOCK.
   IF AVAILABLE SMARATES THEN LR_WORK = RECID(SMARATES).
   ELSE DO:
      GET PREV CVRATES-BRW NO-LOCK.
      IF AVAILABLE SMARATES THEN LR_WORK = RECID(SMARATES).
      ELSE LR_WORK = ?.
   END.
   CLOSE QUERY CVRATES-BRW.
   OPEN QUERY CVRATES-BRW
          FOR EACH SMARATES WHERE SMARATES.FieldID = PRODSMA.FieldID NO-LOCK.
   IF LR_WORK <> ? THEN DO:
      REPOSITION CVRATES-BRW TO RECID LR_WORK.
      ASSIGN SMARATES-REC = LR_WORK.
   END.
   APPLY "ENTRY" TO CVRATES-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CVRATES-BRW MAIN-WIN
ON ENTRY OF CVRATES-BRW IN FRAME MAIN-UPDATE-FRAME
DO:
   IF LC_Action = "View" THEN
      ASSIGN Cover-Help:VISIBLE = no.
   ELSE DO:
      ASSIGN Cover-Help:VISIBLE = yes.
      IF Cover-Help = "" THEN DO:
         ASSIGN LC_Work = "insur\ProdSma" + GC_Language + ".hlp".
         IF SEARCH(LC_Work) = ? THEN
            LC_Work = "insur\ProdSma0.hlp".
         ASSIGN LL_Work = Cover-Help:READ-FILE(LC_Work)
                Cover-Help = Cover-Help:SCREEN-VALUE.
      END.
   END.
   APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CVRATES-BRW MAIN-WIN
ON HELP OF CVRATES-BRW IN FRAME MAIN-UPDATE-FRAME
DO:
   DEF VAR LC_RETURN     AS CHAR          NO-UNDO.
   DEF VAR LC_OldList    AS CHAR          NO-UNDO.
   DEF VAR LH_PARENT     AS WIDGET-HANDLE NO-UNDO.
   IF LC_Action = "View" OR
      NOT SMAFIELD.GetSI THEN RETURN.
   ASSIGN LH_PARENT           = SELF:FRAME
          LC_RETURN           = ""
          LH_PARENT:SENSITIVE = no.
  FOR EACH SMARATES WHERE SMARATES.FieldID = PRODSMA.FieldID NO-LOCK:
      LC_RETURN = LC_RETURN + "," + SMARATES.Cover.
  END.
  ASSIGN LC_RETURN  = SUBSTR(LC_RETURN, 2)
         LC_OldList = LC_Return.

  RUN help\PTmplSel.w(False, LC_Product, LI_StrNo, INPUT-OUTPUT LC_RETURN).

  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         LH_PARENT:SENSITIVE = yes.
  IF LC_RETURN <> ? AND 
     NUM-ENTRIES(LC_Return) > 0 THEN DO:
     LI_WORK = NUM-ENTRIES(LC_RETURN).
     DO i = 1 TO LI_WORK:
        LC_WORK = ENTRY(i,LC_RETURN).
        FIND SMARATES WHERE SMARATES.FieldID = PRODSMA.FieldID 
                        AND SMARATES.Cover = LC_WORK NO-LOCK NO-ERROR.
        IF NOT AVAILABLE SMARATES THEN DO:
           FIND COVERAGE WHERE COVERAGE.Cover = LC_WORK NO-LOCK NO-ERROR.
           IF NOT AVAILABLE COVERAGE THEN DO:
              MESSAGE "Cover: " + LC_Work + " Not found in COVERAGE table!" SKIP
                      "Call System Administrator"
                 VIEW-AS ALERT-BOX ERROR.
              RETURN NO-APPLY.
           END.
           FIND PRODTMPL WHERE PRODTMPL.Product = LC_Product
                           AND PRODTMPL.Str_No  = LI_StrNo
                           AND PRODTMPL.Cover   = LC_Work NO-LOCK NO-ERROR.
           IF NOT AVAILABLE PRODTMPL THEN DO:
              MESSAGE "Cover: " + LC_Work + " Not found in Product Template!" SKIP
                      "Call System Administrator"
                 VIEW-AS ALERT-BOX ERROR.
              RETURN NO-APPLY.
           END.
           CREATE SMARATES.
           ASSIGN SMARATES.FieldID    = PRODSMA.FieldID
                  SMARATES.Cover      = LC_WORK
                  SMARATES.CvrName    = COVERAGE.Eng_Desc
                  SMARATES.Rate       = 0
                  SMARATES.AddToSI    = no
                  SMARATES.Path_Seq   = 0
                  SMARATES.SumIns     = 0
                  SMARATES.Class_Code = "0"
                  SMARATES.DefRate    = (PRODTMPL.Prem_Type = "2")
                  SMARATES.SMADesc    = PRODTMPL.Order.
        END.
     END.
     ASSIGN PRODSMA.CoversList = LC_Return
            PRODSMA.RatesList  = ""
            PRODSMA.DedPctList = ""
            PRODSMA.DedType    = ""
            PRODSMA.DeductList = ""
            PRODSMA.MinDedList = "".
     FOR EACH SMARATES WHERE SMARATES.FieldID = PRODSMA.FieldID:
         IF LOOKUP(SMARATES.Cover, LC_Return) = 0 THEN DO:
            IF LL_CanDelete OR GL_Develop THEN
               DELETE SMARATES.
            ELSE DO:
               MESSAGE "Attempt to Delete Cover:" SMARATES.Cover "Failed, since" SKIP(1)
                       "Subject Matter Assured Design is already used!"
                  VIEW-AS ALERT-BOX INFORMATION.
            END.
         END.
         ELSE DO:
            ASSIGN PRODSMA.RatesList = PRODSMA.RatesList + "," +
                        TRIM(STRING(SMARATES.Rate, ">>>>.<<<"))
                   PRODSMA.DedPctList = PRODSMA.DedPctList + "," +
                        TRIM(STRING(SMARATES.Path_Seq,">9"))
                   PRODSMA.DedType    = PRODSMA.DedType + "," +
                         SMARATES.Class_Code
                   PRODSMA.DeductList = PRODSMA.DeductList + "," +
                        (IF SMARATES.AddToSI THEN "1" ELSE "0")
                   PRODSMA.MinDedList = PRODSMA.MinDedList + "," +
                        TRIM(STRING(SMARATES.SumIns,">>>>>>>>9")).
         END.
     END.
     ASSIGN PRODSMA.RatesList  = SUBSTR(PRODSMA.RatesList,2)
            PRODSMA.DedPctList = SUBSTR(PRODSMA.DedPctList,2)
            PRODSMA.DedType    = SUBSTR(PRODSMA.DedType, 2)
            PRODSMA.DeductList = SUBSTR(PRODSMA.DeductList, 2)
            PRODSMA.MinDedList = SUBSTR(PRODSMA.MinDedList,2).
  END.
  ELSE DO:
     IF NUM-ENTRIES(LC_OldList) > 0 AND
        NOT LL_CanDelete AND 
        NOT GL_Develop   THEN DO:
        MESSAGE "Attempt to Delete All Covers Failed, since" SKIP(1)
                "Subject Matter Assured Design is already used!"
                VIEW-AS ALERT-BOX INFORMATION.
        RETURN NO-APPLY.
     END.
     FOR EACH SMARATES WHERE SMARATES.FieldID = PRODSMA.FieldID NO-LOCK:
         DELETE SMARATES.
     END.
     ASSIGN PRODSMA.CoversList = ""
            PRODSMA.RatesList  = "".
  END.
  OPEN QUERY CVRATES-BRW
         FOR EACH SMARATES WHERE SMARATES.FieldID = PRODSMA.FieldID NO-LOCK
               BY SMARATES.SMADesc.
  DISPLAY CVRATES-BRW
     WITH FRAME MAIN-UPDATE-FRAME.
  APPLY "ENTRY" TO CVRATES-BRW.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CVRATES-BRW MAIN-WIN
ON INSERT-MODE OF CVRATES-BRW IN FRAME MAIN-UPDATE-FRAME
DO:
   IF LC_Action <> "View" THEN
      APPLY "HELP" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CVRATES-BRW MAIN-WIN
ON LEAVE OF CVRATES-BRW IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN Cover-Help:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CVRATES-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF CVRATES-BRW IN FRAME MAIN-UPDATE-FRAME
DO:
   IF AVAILABLE SMARATES THEN 
      APPLY "ENTER" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CVRATES-BRW MAIN-WIN
ON RETURN OF CVRATES-BRW IN FRAME MAIN-UPDATE-FRAME
DO:
   IF LC_Action = "View" OR
      NOT SMAFIELD.GetSI THEN RETURN NO-APPLY.
   ASSIGN LL_Work = no.
   FIND SMARATES WHERE RECID(SMARATES) = SMARATES-REC EXCLUSIVE-LOCK
                    NO-WAIT NO-ERROR.
   RUN insur\InpCvrF.w (SMARATES.Cover, SMARATES.CvrName,
                        INPUT        LC_CurCode,                /* Product C/Y */
                        INPUT        SMARATES.DefRate,          /* True=Flat Prm */
                        INPUT-OUTPUT SMARATES.Rate,             /* Rate */
                        INPUT-OUTPUT SMARATES.AddToSI,          /* Deductible */
                        INPUT-OUTPUT SMARATES.Path_Seq,         /* % of Claim */
                        INPUT-OUTPUT SMARATES.SumIns,           /* Min.Deduct */
                        INPUT-OUTPUT SMARATES.Class_Code,       /* Deduct Type */
                        BUFFER PRODSTR, 
                        OUTPUT LL_Work).
   FIND SMARATES WHERE RECID(SMARATES) = SMARATES-REC NO-LOCK NO-ERROR.
   ASSIGN LL_Work = CVRATES-BRW:Refresh().
   APPLY "ENTRY" TO CVRATES-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CVRATES-BRW MAIN-WIN
ON VALUE-CHANGED OF CVRATES-BRW IN FRAME MAIN-UPDATE-FRAME
DO:
   IF AVAILABLE SMARATES THEN DO:
      ASSIGN SMARATES-REC = RECID(SMARATES).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODSMA.FieldID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSMA.FieldID MAIN-WIN
ON HELP OF PRODSMA.FieldID IN FRAME MAIN-UPDATE-FRAME /* Field */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_EngLabel
  &SCOPED-DEFINE DISPLAY-MSG   yes
  &SCOPED-DEFINE NO-ASSIGN     yes  
  {incl\FldHelp.i "help\SMAField.w(True,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE DESC-FIELD
  &UNDEFINE NO-ASSIGN
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSMA.FieldID MAIN-WIN
ON LEAVE OF PRODSMA.FieldID IN FRAME MAIN-UPDATE-FRAME /* Field */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_EngLabel
  &SCOPED-DEFINE DISPLAY-MSG   yes
  &SCOPED-DEFINE MAIN-UNIQUE   MAIN-BUFFER.FieldID = REPLACE({&SELF-NAME}:SCREEN-VALUE,"-","") AND ~
      MAIN-BUFFER.Product = LC_PRODUCT AND MAIN-BUFFER.Str_No = LI_StrNo
  {incl\TM-MUniq.i}
  Assign {&SELF-NAME}.
  {incl\IFHelpGo.i}
  FIND SMAFIELD WHERE SMAFIELD.FieldID = {&SELF-NAME} NO-LOCK NO-ERROR.
  IF AVAILABLE SMAFIELD THEN DO:
     ASSIGN LC_EngLabel = SMAFIELD.EngLabel
            LC_FieldFormat = SMAFIELD.FieldFormat
            LC_FieldType   = SMAFIELD.FieldType
            LC_Tbl_Name    = SMAFIELD.Tbl_Name
            LI_FieldLength = SMAFIELD.FieldLength
            LL_GetSI       = SMAFIELD.GetSI
            LC_FieldAssist = SMAFIELD.FieldAssist.
     
     DISPLAY LC_EngLabel
        WITH FRAME MAIN-UPDATE-FRAME.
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


&Scoped-define SELF-NAME PRODSMA.FieldLevel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSMA.FieldLevel MAIN-WIN
ON ENTRY OF PRODSMA.FieldLevel IN FRAME MAIN-UPDATE-FRAME /* Level */
DO:
   ASSIGN LC_Hdr:VISIBLE        = LL_GetSI
          CVRATES-BRW:SENSITIVE = LL_GetSI
          CVRATES-BRW:VISIBLE   = LL_GetSI
          Cover-Help:VISIBLE    = no.
   CLOSE QUERY RATES-BRW.
   OPEN QUERY CVRATES-BRW
        FOR EACH SMARATES WHERE SMARATES.FieldID = PRODSMA.FieldID NO-LOCK
              BY SMARATES.SMADesc.
   LL_CloseBrw = yes.
   DISPLAY CVRATES-BRW WITH FRAME MAIN-UPDATE-FRAME.
   APPLY "VALUE-CHANGED" TO PRODSMA.ToPrint.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODSMA.FieldOrder
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSMA.FieldOrder MAIN-WIN
ON ENTRY OF PRODSMA.FieldOrder IN FRAME MAIN-UPDATE-FRAME /* Order */
DO:
   IF LC_Action = "Edit" THEN DO:
      ASSIGN {&SELF-NAME}
             CVRATES-BRW:SENSITIVE  = (SMAFIELD.FieldType <> "H")
             PRODSMA.IsMandatory:SENSITIVE = (SMAFIELD.FieldType <> "H").
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSMA.FieldOrder MAIN-WIN
ON LEAVE OF PRODSMA.FieldOrder IN FRAME MAIN-UPDATE-FRAME /* Order */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE   MAIN-BUFFER.Product = LC_PRODUCT AND ~
      MAIN-BUFFER.Str_No  = LI_StrNo AND ~
      MAIN-BUFFER.FieldOrder = INTEGER({&SELF-NAME}:SCREEN-VALUE)
   {incl\TM-MUniq.i}
   APPLY "ENTRY" TO PRODSMA.FieldID.
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME SMAFIELD.FieldType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAFIELD.FieldType MAIN-WIN
ON VALUE-CHANGED OF SMAFIELD.FieldType IN FRAME MAIN-FRAME /* Type */
DO:
   IF NOT AVAILABLE PRODSMA THEN RETURN NO-APPLY.
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAFIELD.GetSI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAFIELD.GetSI MAIN-WIN
ON VALUE-CHANGED OF SMAFIELD.GetSI IN FRAME MAIN-FRAME /* Get Sum Insured */
DO:
   IF NOT AVAILABLE PRODSMA THEN RETURN NO-APPLY.
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODSMA.IsMandatory
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSMA.IsMandatory MAIN-WIN
ON VALUE-CHANGED OF PRODSMA.IsMandatory IN FRAME MAIN-FRAME /* Mandatory */
DO:
   IF NOT AVAILABLE PRODSMA THEN RETURN NO-APPLY.
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME LC_FieldAssist
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FieldAssist MAIN-WIN
ON RETURN OF LC_FieldAssist IN FRAME MAIN-UPDATE-FRAME
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_FieldType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FieldType MAIN-WIN
ON VALUE-CHANGED OF LC_FieldType IN FRAME MAIN-UPDATE-FRAME
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_GetSI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_GetSI MAIN-WIN
ON VALUE-CHANGED OF LL_GetSI IN FRAME MAIN-UPDATE-FRAME /* Sum Insured */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LL_ShowSI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ShowSI MAIN-WIN
ON VALUE-CHANGED OF LL_ShowSI IN FRAME MAIN-FRAME /* Show Sum Insured Fields Only */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO:
      OPEN QUERY MAIN-BRW
             FOR EACH PRODSMA  WHERE PRODSMA.Product = LC_Product
                                 AND PRODSMA.Str_No = LI_StrNo NO-LOCK,
                 EACH SMAFIELD WHERE SMAFIELD.FieldID = PRODSMA.FieldID 
                                 AND SMAFIELD.GetSI = yes NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY MAIN-BRW
             FOR EACH PRODSMA  WHERE PRODSMA.Product = LC_Product
                                 AND PRODSMA.Str_No = LI_StrNo NO-LOCK,
                 EACH SMAFIELD WHERE SMAFIELD.FieldID = PRODSMA.FieldID NO-LOCK.
   END.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      GET FIRST MAIN-BRW NO-LOCK.
      IF AVAILABLE PRODSMA THEN
         REPOSITION MAIN-BRW TO RECID RECID(PRODSMA) NO-ERROR.
   END.
   LI_Work = MAIN-BRW:GET-REPOSITIONED-ROW().
   MAIN-BRW:SET-REPOSITIONED-ROW(LI_Work,"CONDITIONAL").
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Used
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Used MAIN-WIN
ON VALUE-CHANGED OF LL_Used IN FRAME MAIN-FRAME /* Design Used */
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
      ASSIGN LL_Work = (ENTRY(1,B_Edit:PRIVATE-DATA) = "1") AND LL_CanDelete
             LC_Help2:SCREEN-VALUE = SMAFIELD.FieldAssist
             B_Delete:SENSITIVE = ((ENTRY(1,B_Delete:PRIVATE-DATA) = "1") AND
                                   LL_CANDelete)
             B_Add:SENSITIVE = ((ENTRY(1,B_Add:PRIVATE-DATA) = "1") AND
                                   LL_CANDelete)
             BN_DecLvl:SENSITIVE   = (PRODSMA.FieldLevel > 0) AND LL_Work
             BN_IncLvl:SENSITIVE   = (PRODSMA.FieldLevel < 9) AND LL_Work
             BN_SameAs:SENSITIVE   = SMAFIELD.GetSI AND (LL_Work OR GL_Develop)
             B_CopyFrom:SENSITIVE  = ((ENTRY(1,B_CopyFrom:PRIVATE-DATA) = "1") AND
                                       LL_CANDelete) OR GL_Develop.
      FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.Product = LC_Product 
                                NO-LOCK NO-ERROR.
      BN_MoveUp:SENSITIVE = (IF (MAIN-BUFFER.FieldID = {&MAIN-TABLE}.FieldID)
                                AND LL_Work THEN no ELSE yes).
      FIND LAST  MAIN-BUFFER WHERE MAIN-BUFFER.Product = LC_Product 
                                NO-LOCK NO-ERROR.
      BN_MoveDown:SENSITIVE = (IF (MAIN-BUFFER.FieldID = {&MAIN-TABLE}.FieldID)
                                  AND LL_Work THEN no ELSE yes).
      IF SMAFIELD.GetSI THEN DO:
         IF LL_CloseBrw THEN CLOSE QUERY CVRATES-BRW.
         LL_CloseBrw = no.
         OPEN QUERY RATES-BRW
                FOR EACH SMARATES WHERE SMARATES.FieldID = PRODSMA.FieldID NO-LOCK
                      BY SMARATES.SMADesc.
         DISPLAY RATES-BRW
            WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         ASSIGN RATES-BRW:VISIBLE = no.
      END.
   END.
   ELSE DO:
      ASSIGN BN_DecLvl:SENSITIVE   = no
             BN_IncLvl:SENSITIVE   = no
             BN_MoveUp:SENSITIVE   = no
             BN_MoveDown:SENSITIVE = no
             RATES-BRW:VISIBLE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODSMA.PrintWhen
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSMA.PrintWhen MAIN-WIN
ON VALUE-CHANGED OF PRODSMA.PrintWhen IN FRAME MAIN-FRAME /* When */
DO:
   IF NOT AVAILABLE PRODSMA THEN RETURN NO-APPLY.
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME RATES-BRW
&Scoped-define SELF-NAME RATES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW MAIN-WIN
ON ENTRY OF RATES-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE BN_AddMany BN_DecLvl BN_IncLvl BN_MoveDown BN_MoveUp BN_Renumber
           B_Add B_Delete B_Edit B_Open B_ORDER B_Reports
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODSMA.ToPrint
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSMA.ToPrint MAIN-WIN
ON VALUE-CHANGED OF PRODSMA.ToPrint IN FRAME MAIN-FRAME /* Print */
DO:
   IF NOT AVAILABLE PRODSMA THEN RETURN NO-APPLY.
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODSMA.ToPrint
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSMA.ToPrint MAIN-WIN
ON VALUE-CHANGED OF PRODSMA.ToPrint IN FRAME MAIN-UPDATE-FRAME /* Print */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN
      ASSIGN PRODSMA.WordHeader:SENSITIVE = yes
             LL_Work = PRODSMA.PrintWhen:ENABLE("if not Empty")
             LL_Work = PRODSMA.PrintWhen:ENABLE("Always")
             LL_Work = PRODSMA.PrintWhen:DISABLE("n/a")
             PRODSMA.PrintWhen = (IF PRODSMA.PrintWhen = "0" THEN "1" ELSE PRODSMA.PrintWhen).
   ELSE
      ASSIGN PRODSMA.WordHeader           = ""
             PRODSMA.WordHeader:SCREEN-VALUE = ""
             PRODSMA.WordHeader:SENSITIVE = no
             LL_Work = PRODSMA.PrintWhen:DISABLE("if not Empty")
             LL_Work = PRODSMA.PrintWhen:DISABLE("Always")
             LL_Work = PRODSMA.PrintWhen:ENABLE("n/a")
             PRODSMA.PrintWhen = "0".
   DISPLAY PRODSMA.PrintWhen WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODSMA.WordHeader
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSMA.WordHeader MAIN-WIN
ON LEAVE OF PRODSMA.WordHeader IN FRAME MAIN-UPDATE-FRAME /* Header */
DO:
   ASSIGN {&SELF-NAME}.
   IF LOOKUP({&SELF-NAME}, LC_PolComHdr) > 0 THEN DO:
      MESSAGE "Field Header:" {&SELF-NAME} "is Reserved." SKIP
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF LOOKUP(SUBSTR({&SELF-NAME},1,5), "ICSI_,ICDED,ICSMA") > 0 THEN DO:
      MESSAGE "Headers Starting with ICSI_ , ICDED or ICSMA are Reserved." SKIP
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CVRATES-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
RUN lib\GetParam.p ("_SYSTEM.INI", "_DOCUMENTS-DIR", OUTPUT LC_Directory).
LC_Directory = LC_Directory + "\Insur\" + GC_CoDir + "\WordDoc\".
FIND PRODSTR WHERE RECID(PRODSTR) = ENTITY-RECID NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODSTR THEN RETURN "ERROR".

FIND PRODUCT WHERE PRODUCT.Product = PRODSTR.Product NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
RUN lib\GetCYDes.p(PRODUCT.Cur_Code, yes, OUTPUT LC_Work).
  IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
ASSIGN LC_CurCode   = ENTRY(2, LC_Work)
       LC_CurCode1  = LC_CurCode
       LC_PRODUCT   = PRODUCT.Product
       LI_StrNo     = PRODSTR.Str_No
       LI_StrNo1    = PRODSTR.Str_No
       LC_PRODUCT-1 = LC_PRODUCT
       LC_ProdDesc  = PRODUCT.Prod_Desc
       LC_ProdDes1  = PRODUCT.Prod_Desc
       LL_CanDelete = yes
       LL_CloseBrw  = no
       LC_PolComHdr = TRIM("{insur\WordDoc\PolCom.hdr}").

RUN CheckIfUsed.

RUN BuildTempFile.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
ASSIGN WIN-HANDLE:VISIBLE = no.
&ENDIF

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\ProdSMA.msc}                 /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BuildTempFile MAIN-WIN 
PROCEDURE BuildTempFile :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
FOR EACH SMARATES:
    DELETE SMARATES.
END.

FOR EACH PRODSMA  WHERE PRODSMA.Product  = LC_Product 
                    AND PRODSMA.Str_No   = LI_StrNo NO-LOCK,
    EACH SMAFIELD WHERE SMAFIELD.FieldID = PRODSMA.FieldID 
                    AND SMAFIELD.GetSI   = yes NO-LOCK:
    LI_WORK = NUM-ENTRIES(PRODSMA.CoversList).
    DO i = 1 TO LI_WORK:
       LC_WORK = ENTRY(i, PRODSMA.CoversList).
       FIND COVERAGE WHERE COVERAGE.Cover = LC_WORK NO-LOCK NO-ERROR.
       IF NOT AVAILABLE COVERAGE THEN DO:
          MESSAGE "Cover: " + LC_Work + " Not found in COVERAGES table!" SKIP
                  "Call System Administrator"
             VIEW-AS ALERT-BOX ERROR.
          RETURN "ERROR".
       END.
       FIND PRODTMPL WHERE PRODTMPL.Product = LC_Product
                       AND PRODTMPL.Str_No  = LI_StrNo
                       AND PRODTMPL.Cover   = LC_Work NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PRODTMPL THEN DO:
          MESSAGE "Cover: " + LC_Work + " Not found in Product Template!" SKIP
                  "            It will not be Copied."
             VIEW-AS ALERT-BOX ERROR.
          NEXT.
       END.
       CREATE SMARATES.
       ASSIGN SMARATES.FieldID    = PRODSMA.FieldID
              SMARATES.Cover      = LC_WORK
              SMARATES.CvrName    = COVERAGE.Eng_Desc
              SMARATES.Rate       = DECIMAL(ENTRY(i,PRODSMA.RatesList))
              SMARATES.AddToSI    = (ENTRY(i,PRODSMA.DeductList) = "1")
              SMARATES.Path_Seq   = INTEGER(ENTRY(i,PRODSMA.DedPctList))
              SMARATES.SumIns     = DECIMAL(ENTRY(i,PRODSMA.MinDedList))
              SMARATES.Class_Code = ENTRY(i,PRODSMA.DedType)
              SMARATES.DefRate    = (PRODTMPL.Prem_Type = "2")
              SMARATES.SMADesc    = PRODTMPL.Order.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BuildWordHeader MAIN-WIN 
PROCEDURE BuildWordHeader :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_WordHeader       AS CHAR NO-UNDO.
DEF VAR LC_HdrString        AS CHAR NO-UNDO.
DEF VAR LC_DestFile         AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Work       = PRODUCT.Product + STRING(PRODSTR.Str_No,"9999") + ".hdr"
          LC_WordHeader = GC_Dir + LC_Work
          LC_DestFile   = LC_Directory + LC_Work
          LC_HdrString  = "".
   FOR EACH PRODSMA WHERE PRODSMA.Product = PRODUCT.Product
                      AND PRODSMA.Str_no  = PRODSTR.Str_No
                      AND PRODSMA.ToPrint = yes NO-LOCK:
       ASSIGN LC_HdrString = LC_HdrString + "," + PRODSMA.WordHeader.
       IF PRODSMA.CoversList <> "" THEN
          ASSIGN LC_HdrString = LC_HdrString + "," + PRODSMA.WordHeader + "SI".

   END.
   FOR EACH PRODTMPL WHERE PRODTMPL.Product = PRODUCT.Product
                       AND PRODTMPL.Str_No  = PRODSTR.Str_No NO-LOCK:
       ASSIGN LC_Work      = REPLACE(PRODTMPL.Cover,"-","_")
              LC_HdrString = LC_HdrString      + "," + 
                             "ICSI"  + LC_Work + "," + 
                             "ICDED" + LC_Work + "," + 
                             "ICSMA" + LC_Work.
   END.
   IF LC_HdrString <> "" THEN DO:
      ASSIGN LC_HdrString = LC_PolComHdr + LC_HdrString.
      OUTPUT STREAM HdrStream TO VALUE(LC_WordHeader).
      PUT STREAM HdrStream UNFORMATTED LC_HdrString SKIP.
      OUTPUT STREAM HdrStream CLOSE.
   END.
   OS-COPY VALUE(LC_WordHeader) VALUE(LC_DestFile).
   RUN util\_OSErr.p (OUTPUT LC_Work).
   IF LC_Work <> "" THEN DO:
      MESSAGE "Error" LC_Work "Occured while Copying"  SKIP
              LC_WordHeader "To" LC_DestFile SKIP(1)
              "Please perform Copy Manually" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   END.
   ELSE DO:
      OS-DELETE VALUE(LC_WordHeader).
      MESSAGE "Miscrosoft Word Header File Successfully Created." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckIfUsed MAIN-WIN 
PROCEDURE CheckIfUsed :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND LAST POLCOM WHERE POLCOM.Rec_Type = "1"
                      AND POLCOM.Product  = PRODUCT.Product NO-LOCK NO-ERROR.
   IF AVAILABLE POLCOM THEN DO:
      LL_Used = (POLCOM.Str_No = PRODSTR.Str_No).
      IF NOT LL_Used THEN DO:
         FOR EACH POLCOM WHERE POLCOM.Rec_Type = "0"
                           AND POLCOM.Product  = PRODUCT.Product 
                           AND POLCOM.PIN <> 1 NO-LOCK:
             IF POLCOM.Str_No = PRODSTR.Str_No THEN DO:
                ASSIGN LL_Used = yes.
                LEAVE.
             END.
         END.
      END.
   END.
   ASSIGN LL_CanDelete = (NOT LL_Used) OR GL_Develop.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyDesign MAIN-WIN 
PROCEDURE CopyDesign :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   DEF VAR LC_RETURN   AS CHAR   NO-UNDO.
   DEF VAR LC_FromProd AS CHAR   NO-UNDO.
   
   RUN help\Product.w (no, INPUT-OUTPUT LC_RETURN).
   IF NUM-ENTRIES(LC_RETURN) <> 2 THEN RETURN NO-APPLY.
   
   ASSIGN LC_FromProd = ENTRY(1, LC_RETURN)
          LC_Work     = ENTRY(2, LC_RETURN).
   FIND FIRST B-PRODSTR WHERE B-PRODSTR.Product = LC_FromProd NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-PRODSTR THEN DO:
      MESSAGE "Product:" LC_FromProd "-" LC_Work SKIP(1)
              "Has No Defined Strategy Record!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.Product = LC_FromProd
                            AND MAIN-BUFFER.Str_No  = B-PRODSTR.Str_No 
                             NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER THEN DO:
      MESSAGE "No Subject Matter Assured Design was Found for:" SKIP(1)
              "Product:" LC_FromProd "-" LC_Work SKIP
              "Strategy#" B-PRODSTR.Str_No 
              "Dated:" STRING(B-PRODSTR.Str_Date,"99/99/9999") SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
     
   MESSAGE "Sure you want to Copy Design from the" SKIP
           "most Recent Strategy of Product:" LC_FromProd SKIP
           "Named:" LC_Work SKIP
           "Strategy#" B-PRODSTR.Str_No 
             "Dated:" STRING(B-PRODSTR.Str_Date,"99/99/9999") SKIP(1)
           "WARNING: ALL Currently Defined Fields will be Deleted" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "".
   
   FOR EACH PRODSMA WHERE PRODSMA.Product = LC_Product
                      AND PRODSMA.Str_No  = LI_StrNo:
       DELETE PRODSMA.
   END.
   
   FOR EACH MAIN-BUFFER WHERE MAIN-BUFFER.Product = LC_FromProd
                          AND MAIN-BUFFER.Str_No  = B-PRODSTR.Str_No NO-LOCK:
       CREATE PRODSMA.
       BUFFER-COPY MAIN-BUFFER
                TO PRODSMA
            ASSIGN PRODSMA.Product = LC_Product
                   PRODSMA.Str_No  = LI_StrNo.
   END.
   RUN BuildTempFile.
   
   ASSIGN LL_ShowSI = no.
   DISPLAY LL_ShowSI
      WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO LL_ShowSI.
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
  DISPLAY LL_ShowSI LI_StrNo LL_Used LC_Product-1 LC_ProdDes1 LC_Help2 
          LC_CurCode ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE PRODSMA THEN 
    DISPLAY PRODSMA.IsMandatory PRODSMA.ToPrint PRODSMA.PrintWhen 
          PRODSMA.WordHeader 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE SMAFIELD THEN 
    DISPLAY SMAFIELD.FieldType SMAFIELD.FieldNo SMAFIELD.GetSI 
          SMAFIELD.FieldFormat SMAFIELD.FieldLength SMAFIELD.Tbl_Name 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_CopyFrom B_ORDER B_Reports B_HELP 
         Btn_Done LL_ShowSI LL_Used SMAFIELD.FieldType MAIN-BRW BN_MoveUp 
         SMAFIELD.GetSI BN_MoveDown PRODSMA.IsMandatory BN_AddMany BN_DecLvl 
         BN_IncLvl BN_Renumber LC_Help2 BN_SameAs PRODSMA.ToPrint 
         PRODSMA.PrintWhen Bn_WordHdr RATES-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_Product LC_ProdDesc LI_StrNo1 LC_FieldType LC_EngLabel 
          LC_FieldAssist LC_FieldFormat LC_Tbl_Name LC_Hdr LL_GetSI LC_CurCode1 
          LI_FieldLength 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE PRODSMA THEN 
    DISPLAY PRODSMA.FieldOrder PRODSMA.FieldID PRODSMA.FieldLevel 
          PRODSMA.IsMandatory PRODSMA.ToPrint PRODSMA.PrintWhen 
          PRODSMA.WordHeader 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE SMAFIELD THEN 
    DISPLAY SMAFIELD.FieldNo 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE PRODSMA.FieldLevel PRODSMA.IsMandatory PRODSMA.ToPrint 
         PRODSMA.PrintWhen PRODSMA.WordHeader CVRATES-BRW B_OK_MAIN 
         B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main 
         B_HELP_MAIN 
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
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DEF VAR i         AS INT                NO-UNDO.
DEF VAR LI_Order  AS INT                NO-UNDO.
DEF VAR LI_Level  AS INT                NO-UNDO.
DEF VAR LC_Field  LIKE SMAFIELD.FieldID NO-UNDO.
DEF VAR LH_PARENT AS WIDGET-HANDLE      NO-UNDO.

ASSIGN FRAME MAIN-FRAME:SENSITIVE = no
       LC_Work = "".
RUN help\SMASel.w (False, INPUT-OUTPUT LC_WORK).
ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
IF TRIM(LC_WORK) = "" THEN RETURN.

DO WITH FRAME MAIN-FRAME:
 DO TRANSACTION ON ERROR UNDO, RETURN:
   FIND LAST  MAIN-BUFFER WHERE MAIN-BUFFER.Product = LC_Product 
                             NO-LOCK NO-ERROR.
   IF AVAILABLE MAIN-BUFFER THEN 
      ASSIGN LI_Order = MAIN-BUFFER.FieldOrder
             LI_Level = MAIN-BUFFER.FieldLevel.
   ELSE
      ASSIGN LI_Order = 0
             LI_Level = 1.
   
   DO i = 1 to NUM-ENTRIES(LC_WORK):
      LC_Field = ENTRY(i, LC_WORK).
      FIND SMAFIELD WHERE SMAFIELD.FieldID = LC_Field NO-LOCK NO-ERROR.
      FIND PRODSMA  WHERE PRODSMA.Product = LC_Product 
                      AND PRODSMA.Str_No  = LI_StrNo
                      AND PRODSMA.FieldID = LC_Field NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODSMA AND
             AVAILABLE SMAFIELD THEN DO:
         CREATE PRODSMA.
         ASSIGN PRODSMA.Product     = LC_Product
                PRODSMA.Str_No      = LI_StrNo
                PRODSMA.FieldID     = LC_Field
                LI_Order            = LI_Order + 1
                PRODSMA.FieldOrder  = LI_Order
                PRODSMA.FieldLevel  = LI_Level
                PRODSMA.IsMandatory = no
                PRODSMA.CoversList  = ""
                PRODSMA.RatesList   = ""
                PRODSMA.DedPctList  = ""
                PRODSMA.DedType     = ""
                PRODSMA.DeductList  = ""
                PRODSMA.MinDedList  = "".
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW based on EACH BUTTON's PRIVATE-DATA which 
              holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}
  
  IF MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0 THEN
     ASSIGN BN_DecLvl:SENSITIVE = (ENTRY(1,B_Edit:PRIVATE-DATA) = "1")
            BN_IncLvl:SENSITIVE = (ENTRY(1,B_Edit:PRIVATE-DATA) = "1")
            BN_MoveDown:SENSITIVE = (ENTRY(1,B_Edit:PRIVATE-DATA) = "1")
            BN_MoveUp:SENSITIVE = (ENTRY(1,B_Edit:PRIVATE-DATA) = "1")
            B_Reports:SENSITIVE = (ENTRY(1,B_Reports:PRIVATE-DATA) = "1")
            BN_Renumber:SENSITIVE = (ENTRY(1,B_Edit:PRIVATE-DATA) = "1").
  ELSE
     ASSIGN BN_DecLvl:SENSITIVE   = no
            BN_IncLvl:SENSITIVE   = no
            BN_MoveDown:SENSITIVE = no
            BN_MoveUp:SENSITIVE   = no
            B_Reports:SENSITIVE   = no
            BN_Renumber:SENSITIVE = no.

  ASSIGN BN_AddMany:SENSITIVE = (ENTRY(1,B_Add:PRIVATE-DATA) = "1")
         B_CopyFrom:SENSITIVE = (ENTRY(1,B_Edit:PRIVATE-DATA) = "1").

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

