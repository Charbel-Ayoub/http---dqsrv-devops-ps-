&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
{incl\sysvar.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE           GLDOCHDR
&SCOPED-DEFINE PRE-RUN          InitializeWindow
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14
&SCOPED-DEFINE MAX-CHAR-SIZE    200
&SCOPED-DEFINE MAX-NBR-LINES    4
&SCOPED-DEFINE B-CANCEL         yes
&SCOPED-DEFINE RETURN-LIST      GLDOCDET.Third_Party

&SCOPED-DEFINE MAIN-TABLE       GLDOCDET
&SCOPED-DEFINE MAIN-LOG         GLDOCHDR.Fiscal_Year + "/" + string(GLDOCHDR.Station_No,"99") + "-" + string(GLDOCHDR.Doc_No,"9999999")
&SCOPED-DEFINE MAIN-DISPLAY     LC_Source1 GLDOCHDR.Station_No ~
 GLDOCHDR.Doc_No GLDOCHDR.Doc_Date GLDOCHDR.Doc_Source ~
 GLDOCHDR.LC_Credit GLDOCHDR.LC_Debit GLDOCHDR.Link_Type ~
 GLDOCHDR.Link_Refer GLDOCHDR.Nbr_Details GLDOCHDR.User_No ~
 GLDOCHDR.Balanced GLDOCHDR.Posted GLDOCHDR.Reversed GLDOCHDR.Doc_Source


/* PARAMETERS DEFINITIONS:                                              */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT PARAMETER PR_GLHDREC  AS RECID NO-UNDO.
 DEF INPUT PARAMETER PL_Navigate AS LOG   NO-UNDO.
&ELSE
 DEF VAR PR_GLHDREC  AS RECID NO-UNDO.
 DEF VAR PL_Navigate AS LOG   NO-UNDO.
 FIND FIRST  GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = "1998"
                       AND NOT GLDOCHDR.Posted /*
                       AND GLDOCHDR.Nbr_Details > 0 
                       AND GLDOCHDR.Doc_Source = "99" */ NO-ERROR.
 IF NOT AVAILABLE GLDOCHDR THEN RETURN "ERROR".
 ASSIGN PR_GLHDREC  = RECID(GLDOCHDR)
        PL_Navigate = yes.
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */
DEF VAR P_Action     AS CHAR  INIT "Edit" NO-UNDO.
DEF VAR MAIN-REC     AS RECID NO-UNDO.
DEF VAR LL_DETAILS   AS LOG   NO-UNDO. /* used to check whether to update Hdr */
DEF VAR LL_First     AS LOG   NO-UNDO.
DEF VAR LC_LocalCur  AS CHAR  NO-UNDO.
DEF VAR LC_OPCODE    AS CHAR  INIT "99" NO-UNDO.
DEF VAR LC_FCCode    AS CHAR  NO-UNDO.
DEF VAR LC_LCCode    AS CHAR  NO-UNDO.
DEF VAR LI_STFrom    AS INT   INIT  0 NO-UNDO.
DEF VAR LI_STTo      AS INT   INIT 99 NO-UNDO.
DEF VAR LD_CCRate    AS DEC   NO-UNDO.
DEF VAR LD_TOLERANCE AS DEC  INIT 1000 NO-UNDO.
DEF VAR LL_Duplicate AS LOG NO-UNDO.
DEF VAR LL_AutoPost  AS LOG NO-UNDO.
DEF VAR LL_UserRates AS LOG NO-UNDO.
DEF VAR LL_Reverse   AS LOG NO-UNDO.
DEF VAR LI_FLD_HELP  AS INT NO-UNDO.
DEF VAR LL_BackDated   AS LOG  NO-UNDO.
DEF VAR LI_RetainYrs   AS INT  NO-UNDO.
DEF VAR LD_OldEnding   AS DATE NO-UNDO.
DEF VAR LD_MinDate     AS DATE NO-UNDO.
       
DEF VAR LC_Action      AS CHAR     NO-UNDO.
DEF VAR PX_Action      AS CHAR     NO-UNDO.
DEF VAR LC_CurCodes    AS CHAR     EXTENT 99      NO-UNDO.
DEF VAR LI_RoundTo     AS INT      EXTENT 99      NO-UNDO.

DEF VAR HDR-RECID      AS RECID    NO-UNDO.
DEF VAR XL_Third_Party LIKE GLDOCDET.Third_Party  NO-UNDO.
DEF VAR XI_PIN         LIKE GLDOCDET.PIN          NO-UNDO.
DEF VAR XI_PIN_Seq     LIKE GLDOCDET.PIN_Seq      NO-UNDO.
DEF VAR XC_GL_NO       LIKE GLDOCDET.GL_No        NO-UNDO.
DEF VAR XC_Libelle     LIKE GLDOCDET.Doc_Libelle  NO-UNDO.
DEF VAR XC_OrgCur      LIKE GLDOCDET.Org_Cur      NO-UNDO.
DEF VAR XD_OC_Amount   LIKE GLDOCDET.OC_Amount    NO-UNDO.
DEF VAR XC_Cur_Code    LIKE GLDOCDET.Cur_Code     NO-UNDO.
DEF VAR XD_FC_Amount   LIKE GLDOCDET.FC_Amount    NO-UNDO.
DEF VAR XD_LC_Amount   LIKE GLDOCDET.LC_Amount    NO-UNDO.
DEF VAR XD_CC_Amount   LIKE GLDOCDET.CC_Amount    NO-UNDO.
DEF VAR XC_Formula_ID  LIKE GLDOCDET.Formula_ID   NO-UNDO.
DEF VAR LH_WidgetHandle  AS WIDGET-HANDLE         NO-UNDO.

DEF VAR LC_Work        AS CHAR                    NO-UNDO.
DEF VAR LI_Work        AS INT                     NO-UNDO.
DEF VAR LD_Date        AS DATE                    NO-UNDO.
DEF VAR LL_Work        AS LOG                     NO-UNDO.

{incl\GetCur.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-WIN
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GLDOCDET

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW GLDOCDET.Doc_Seq ~
(IF GLDOCDET.PIN > 0 THEN string(GLDOCDET.PIN,">>>>>>>9") + "-" + String(GLDOCDET.PIN_Seq, "99") ELSE "") ~
GLDOCDET.GL_No ~
((LC_CurCodes[INTEGER(GLDOCDET.Org_Cur)] + " " + Trim(String(GLDOCDET.OC_Amount,">>>,>>>,>>>,>>9.99<")))) ~
(LC_CurCodes[INTEGER(GLDOCDET.Cur_Code)]) ~
(IF GLDOCDET.FC_Amount < 0 THEN (trim(string( - GLDOCDET.FC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") ~
(IF GLDOCDET.FC_Amount > 0 THEN (trim(string(  GLDOCDET.FC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") ~
(IF GLDOCDET.LC_Amount < 0 THEN (trim(string( - GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") ~
(IF GLDOCDET.LC_Amount > 0 THEN (trim(string(  GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") ~
(IF (GLDOCDET.CC_Amount < 0) THEN (- GLDOCDET.CC_Amount) ELSE (GLDOCDET.CC_Amount)) ~
GLDOCDET.Doc_Libelle 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH GLDOCDET ~
      WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year ~
 AND GLDOCDET.Station_No = GLDOCHDR.Station_No ~
 AND GLDOCDET.Doc_No = GLDOCHDR.Doc_No NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW GLDOCDET
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW GLDOCDET


/* Definitions for DIALOG-BOX MAIN-WIN                                  */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS GLDOCHDR.Balanced GLDOCHDR.Posted ~
GLDOCHDR.Reversed GLDOCHDR.Doc_Desc 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES GLDOCHDR
&Scoped-define FIRST-ENABLED-TABLE GLDOCHDR
&Scoped-Define ENABLED-OBJECTS B_Reports B_HELP B_Done LL_Protected ~
LL_CurrentYear LL_PrevYear LL_PrvClosed MAIN-BRW 
&Scoped-Define DISPLAYED-FIELDS GLDOCHDR.Doc_Date GLDOCHDR.Balanced ~
GLDOCHDR.Posted GLDOCHDR.User_No GLDOCHDR.Reversed GLDOCHDR.Doc_Source ~
GLDOCHDR.Link_Type GLDOCHDR.Doc_Desc GLDOCHDR.Link_Refer ~
GLDOCDET.Third_Party GLDOCDET.GL_No GLDOCDET.Doc_Seq GLDOCDET.Doc_Libelle ~
GLDOCDET.Org_Cur GLDOCDET.OC_Amount 
&Scoped-Define DISPLAYED-OBJECTS LC_Fiscal LI_Station LI_Doc_No ~
LL_Protected LC_Source LL_CurrentYear LL_PrevYear LL_PrvClosed LD_LCDB ~
LD_LCCR LC_OCAmtHdr LC_OCRateHdr LC_DiffHdr 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 GLDOCHDR.Link_Type GLDOCHDR.Doc_Desc ~
GLDOCHDR.Link_Refer 
&Scoped-define List-3 GLDOCDET.Third_Party GLDOCDET.Doc_Libelle LL_Debit ~
GLDOCDET.Org_Cur GLDOCDET.OC_Amount 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_DevEdit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "..." 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON Bn_Next 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Next Document".

DEFINE BUTTON Bn_Previous 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Previous Document".

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Done".

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Help".

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Print":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Print Document".

DEFINE VARIABLE LC_ACName AS CHARACTER FORMAT "X(90)" 
     VIEW-AS FILL-IN 
     SIZE 96.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LC_DiffHdr AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1.05
     FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_FCDesc AS CHARACTER FORMAT "X(4)":U 
     VIEW-AS FILL-IN 
     SIZE 10.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Fiscal AS CHARACTER FORMAT "X(4)":U 
     LABEL "Document" 
     VIEW-AS FILL-IN 
     SIZE 7.6 BY 1.05
     BGCOLOR 9 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_GLName AS CHARACTER FORMAT "X(60)" 
     VIEW-AS FILL-IN 
     SIZE 96.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LC_LCDesc AS CHARACTER FORMAT "X(4)":U 
     LABEL "in" 
     VIEW-AS FILL-IN 
     SIZE 10.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_OCAmtHdr AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05 NO-UNDO.

DEFINE VARIABLE LC_OCDesc AS CHARACTER FORMAT "X(4)":U 
     VIEW-AS FILL-IN 
     SIZE 10.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_OCRateHdr AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 15.2 BY 1.05 NO-UNDO.

DEFINE VARIABLE LC_Source AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 62.2 BY 1.05
     BGCOLOR 9 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Diff AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99":U INITIAL 0 
     LABEL "DB" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 7 FGCOLOR 15 FONT 8.

DEFINE VARIABLE LD_FCCredit AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_FCDebit AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LD_LCCR AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 20.8 BY 1.05
     BGCOLOR 1 FGCOLOR 15 FONT 8.

DEFINE VARIABLE LD_LCCredit AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_LCDB AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Totals/LBP" 
     VIEW-AS FILL-IN 
     SIZE 20.8 BY 1.05
     BGCOLOR 12 FGCOLOR 15 FONT 8.

DEFINE VARIABLE LD_LCDebit AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LD_OCRate AS DECIMAL FORMAT ">>>,>>9.99<<" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 15.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 8.

DEFINE VARIABLE LD_OPRate AS DECIMAL FORMAT ">>>,>>9.99<<" INITIAL 0 
     LABEL "Opr" 
     VIEW-AS FILL-IN 
     SIZE 15.2 BY 1.05 TOOLTIP "Operation Rate"
     BGCOLOR 8 FGCOLOR 4 FONT 8.

DEFINE VARIABLE LD_Rate AS DECIMAL FORMAT ">>>,>>9.99<<" INITIAL 0 
     LABEL "CBR" 
     VIEW-AS FILL-IN 
     SIZE 15.2 BY 1.05 TOOLTIP "Central Bank Rate"
     BGCOLOR 4 FGCOLOR 14 FONT 8.

DEFINE VARIABLE LI_Doc_No AS INTEGER FORMAT ">>>>>>9" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_Station AS INTEGER FORMAT "99" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LL_Debit AS LOGICAL INITIAL yes 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "&D e b i t", yes,
"&C r e d i t", no
     SIZE 47.2 BY 1 TOOLTIP "Transaction Sign"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-18
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 148.6 BY 5.52.

DEFINE RECTANGLE RECT-22
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19.4 BY 1.62.

DEFINE RECTANGLE RECT-24
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 45.6 BY 1.67.

DEFINE RECTANGLE RECT-26
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 22.6 BY 2.48.

DEFINE RECTANGLE RECT-27
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 22.6 BY 1.67.

DEFINE VARIABLE LL_CurrentYear AS LOGICAL INITIAL no 
     LABEL "Current year":L 
     VIEW-AS TOGGLE-BOX
     SIZE 18.4 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PrevYear AS LOGICAL INITIAL no 
     LABEL "Previous year":L 
     VIEW-AS TOGGLE-BOX
     SIZE 18 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Protected AS LOGICAL INITIAL no 
     LABEL "Protected":L 
     VIEW-AS TOGGLE-BOX
     SIZE 17.2 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_PrvClosed AS LOGICAL INITIAL no 
     LABEL "Previous Closed":L 
     VIEW-AS TOGGLE-BOX
     SIZE 19.8 BY .86
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      GLDOCDET SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      GLDOCDET.Doc_Seq COLUMN-LABEL "No" FORMAT ">9"
      (IF GLDOCDET.PIN > 0 THEN string(GLDOCDET.PIN,">>>>>>>9") + "-" + String(GLDOCDET.PIN_Seq, "99") ELSE "") COLUMN-LABEL "3rd-Party a/c" FORMAT "x(11)"
      GLDOCDET.GL_No COLUMN-LABEL "G/Ledger #"
      ((LC_CurCodes[INTEGER(GLDOCDET.Org_Cur)] + " " + Trim(String(GLDOCDET.OC_Amount,">>>,>>>,>>>,>>9.99<")))) COLUMN-LABEL "Operation Amt." FORMAT "X(23)"
            COLUMN-FGCOLOR 3
      (LC_CurCodes[INTEGER(GLDOCDET.Cur_Code)]) COLUMN-LABEL "A/Cy" FORMAT "X(6)"
      (IF GLDOCDET.FC_Amount < 0 THEN (trim(string( - GLDOCDET.FC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") COLUMN-LABEL "Debit in A/Cy" FORMAT "X(19)"
      (IF GLDOCDET.FC_Amount > 0 THEN (trim(string(  GLDOCDET.FC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") COLUMN-LABEL "Credit in A/Cy" FORMAT "X(19)"
            COLUMN-FGCOLOR 9
      (IF GLDOCDET.LC_Amount < 0 THEN (trim(string( - GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") COLUMN-LABEL "Debit / LBP" FORMAT "X(20)"
            COLUMN-FGCOLOR 4
      (IF GLDOCDET.LC_Amount > 0 THEN (trim(string(  GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") COLUMN-LABEL "Credit / LBP" FORMAT "X(20)"
            COLUMN-FGCOLOR 9
      (IF (GLDOCDET.CC_Amount < 0) THEN (- GLDOCDET.CC_Amount) ELSE (GLDOCDET.CC_Amount)) COLUMN-LABEL "Amount /USD" FORMAT ">>>,>>>,>>>,>>9.99<"
      GLDOCDET.Doc_Libelle COLUMN-LABEL "Libelle" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 148.2 BY 7.81
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-WIN
     LC_Fiscal AT ROW 1.1 COL 13.2 COLON-ALIGNED
     LI_Station AT ROW 1.1 COL 21.4 COLON-ALIGNED HELP
          "Station no." NO-LABEL DEBLANK  AUTO-RETURN 
     LI_Doc_No AT ROW 1.1 COL 27.6 COLON-ALIGNED HELP
          "Document No (Folio)" NO-LABEL DEBLANK  AUTO-RETURN 
     GLDOCHDR.Doc_Date AT ROW 1.1 COL 51.2 COLON-ALIGNED
          LABEL "Dated"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 9 FGCOLOR 15 FONT 8
     GLDOCHDR.Balanced AT ROW 1.1 COL 69.4
          VIEW-AS TOGGLE-BOX
          SIZE 16.2 BY .95
          FGCOLOR 4 FONT 23
     GLDOCHDR.Posted AT ROW 1.1 COL 87.2
          VIEW-AS TOGGLE-BOX
          SIZE 14.2 BY .95
          FGCOLOR 4 FONT 23
     GLDOCHDR.User_No AT ROW 1.1 COL 116 COLON-ALIGNED
          LABEL "User"
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          BGCOLOR 9 FGCOLOR 15 
     B_Reports AT ROW 1.19 COL 131.8 HELP
          "Print Document"
     B_HELP AT ROW 1.19 COL 137.4 HELP
          "Help"
     B_Done AT ROW 1.19 COL 143 HELP
          "Exit"
     LL_Protected AT ROW 2.14 COL 87.2
     GLDOCHDR.Reversed AT ROW 2.14 COL 105.2
          VIEW-AS TOGGLE-BOX
          SIZE 17.4 BY .81
          FGCOLOR 4 FONT 23
     GLDOCHDR.Doc_Source AT ROW 2.19 COL 13.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Source"
          VIEW-AS FILL-IN 
          SIZE 7.6 BY 1.05
          BGCOLOR 9 FGCOLOR 15 
     LC_Source AT ROW 2.19 COL 21.4 COLON-ALIGNED NO-LABEL
     LL_CurrentYear AT ROW 2.81 COL 130.4
     GLDOCHDR.Link_Type AT ROW 3.1 COL 92.6 COLON-ALIGNED
          LABEL "Lin&k" FORMAT "X(4)"
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1.05
          BGCOLOR 8 FGCOLOR 1 
     GLDOCHDR.Doc_Desc AT ROW 3.29 COL 1.6 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 84 BY 3.05 TOOLTIP "Document Description"
          BGCOLOR 15 FGCOLOR 9 FONT 4
     LL_PrevYear AT ROW 3.57 COL 130.4
     GLDOCHDR.Link_Refer AT ROW 4.19 COL 92.6 COLON-ALIGNED
          LABEL "Re&fer" FORMAT "X(20)"
          VIEW-AS FILL-IN 
          SIZE 33.4 BY 1.05
          BGCOLOR 8 FGCOLOR 1 
     LL_PrvClosed AT ROW 4.29 COL 130.4
     LD_LCDB AT ROW 5.33 COL 102.4 COLON-ALIGNED HELP
          "Total Debit in local c/y"
     LD_LCCR AT ROW 5.33 COL 123.4 COLON-ALIGNED HELP
          "Total Credit in local c/y" NO-LABEL
     MAIN-BRW AT ROW 6.43 COL 1.6 HELP
          "Select Accounting Movement"
     GLDOCDET.Third_Party AT ROW 14.43 COL 7.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "&3rd Party", yes,
"&Ledger", no
          SIZE 15.2 BY 2.14 TOOLTIP "Account type"
          FGCOLOR 1 FONT 4
     GLDOCDET.PIN AT ROW 14.43 COL 31.4 COLON-ALIGNED
          LABEL "&PIN A/c" FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 8
     GLDOCDET.PIN_Seq AT ROW 14.43 COL 45 COLON-ALIGNED NO-LABEL FORMAT ">>"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LC_ACName AT ROW 14.43 COL 51.2 COLON-ALIGNED NO-LABEL
     GLDOCDET.GL_No AT ROW 15.52 COL 31.4 COLON-ALIGNED
          LABEL "&G/L No" FORMAT "X(11)"
          VIEW-AS FILL-IN 
          SIZE 19.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 8
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-WIN
     LC_GLName AT ROW 15.52 COL 51.2 COLON-ALIGNED NO-LABEL
     GLDOCDET.Doc_Seq AT ROW 16.62 COL 3.2
          LABEL "No" FORMAT ">>9"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          FGCOLOR 1 
     GLDOCHDR.Nbr_Details AT ROW 16.62 COL 14.8 COLON-ALIGNED
          LABEL "of"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          FGCOLOR 1 
     GLDOCDET.Doc_Libelle AT ROW 16.62 COL 31.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Li&belle" FORMAT "X(50)"
          VIEW-AS FILL-IN 
          SIZE 116.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LC_OCAmtHdr AT ROW 18 COL 27.8 COLON-ALIGNED NO-LABEL
     LC_OCRateHdr AT ROW 18 COL 50.8 COLON-ALIGNED NO-LABEL
     LL_Debit AT ROW 18 COL 79.4 HELP
          "Select DEBIT or CREDIT" NO-LABEL
     GLDOCDET.Org_Cur AT ROW 19.19 COL 12.2 NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_OCDesc AT ROW 19.19 COL 16.4 COLON-ALIGNED NO-LABEL
     GLDOCDET.OC_Amount AT ROW 19.19 COL 27.8 COLON-ALIGNED NO-LABEL AUTO-RETURN  FORMAT ">>>,>>>,>>>,>>9.99<"
          VIEW-AS FILL-IN 
          SIZE 22.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LD_OCRate AT ROW 19.19 COL 50.8 COLON-ALIGNED NO-LABEL
     LC_FCDesc AT ROW 19.19 COL 66.4 COLON-ALIGNED NO-LABEL
     LD_FCDebit AT ROW 19.19 COL 77.4 COLON-ALIGNED HELP
          "Enter Debit amount in Foreign c/y" NO-LABEL
     LD_FCCredit AT ROW 19.19 COL 100.4 COLON-ALIGNED HELP
          "Enter Credit amount in Foreign c/y" NO-LABEL
     LD_Rate AT ROW 19.19 COL 131.4 COLON-ALIGNED
     GLDOCDET.Formula_ID AT ROW 20.29 COL 10.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 34.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_LCDesc AT ROW 20.29 COL 66.4 COLON-ALIGNED
     LD_LCDebit AT ROW 20.29 COL 77.4 COLON-ALIGNED HELP
          "Credit in Local C/Y" NO-LABEL
     LD_LCCredit AT ROW 20.29 COL 100.4 COLON-ALIGNED HELP
          "Credit in Local C/Y" NO-LABEL
     LD_OPRate AT ROW 20.29 COL 131.4 COLON-ALIGNED
     GLDOCDET.Anl_Status AT ROW 20.38 COL 47.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "N/A", "0":U,
"To distribute", "1":U,
"Distributed", "2":U
          SIZE 16.6 BY 2.62
          FGCOLOR 4 FONT 4
     Bn_DevEdit AT ROW 21.81 COL 128.2 HELP
          "..."
     Bn_Previous AT ROW 21.81 COL 137
     Bn_Next AT ROW 21.81 COL 142.6 HELP
          "Next Document"
     LC_DiffHdr AT ROW 21.95 COL 2.4 NO-LABEL
     LD_Diff AT ROW 21.95 COL 22 COLON-ALIGNED
     RECT-22 AT ROW 1.05 COL 130.4
     RECT-18 AT ROW 17.81 COL 1.2
     "A/c C/Y" VIEW-AS TEXT
          SIZE 8.4 BY 1.05 AT ROW 18 COL 69
     "C/Y Rates" VIEW-AS TEXT
          SIZE 13.8 BY .95 AT ROW 18 COL 133.4
          FGCOLOR 0 
     "Operation C/Y" VIEW-AS TEXT
          SIZE 15.2 BY .91 AT ROW 18.1 COL 12.2
     RECT-26 AT ROW 19.05 COL 127.2
     RECT-24 AT ROW 21.67 COL 1.6
     RECT-27 AT ROW 21.67 COL 127.2
     SPACE(0.79) SKIP(0.75)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Accounting Document":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-WIN
                                                                        */
/* BROWSE-TAB MAIN-BRW LD_LCCR MAIN-WIN */
ASSIGN 
       FRAME MAIN-WIN:SCROLLABLE       = FALSE.

/* SETTINGS FOR RADIO-SET GLDOCDET.Anl_Status IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       GLDOCDET.Anl_Status:HIDDEN IN FRAME MAIN-WIN           = TRUE.

/* SETTINGS FOR BUTTON Bn_DevEdit IN FRAME MAIN-WIN
   NO-ENABLE                                                            */
ASSIGN 
       Bn_DevEdit:HIDDEN IN FRAME MAIN-WIN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Next IN FRAME MAIN-WIN
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Next:HIDDEN IN FRAME MAIN-WIN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Previous IN FRAME MAIN-WIN
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Previous:HIDDEN IN FRAME MAIN-WIN           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-WIN     = 
                "GLDOCHDR-FORM".

/* SETTINGS FOR FILL-IN GLDOCHDR.Doc_Date IN FRAME MAIN-WIN
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR EDITOR GLDOCHDR.Doc_Desc IN FRAME MAIN-WIN
   2                                                                    */
ASSIGN 
       GLDOCHDR.Doc_Desc:AUTO-INDENT IN FRAME MAIN-WIN      = TRUE.

/* SETTINGS FOR FILL-IN GLDOCDET.Doc_Libelle IN FRAME MAIN-WIN
   NO-ENABLE 3 EXP-LABEL EXP-FORMAT                                     */
ASSIGN 
       GLDOCDET.Doc_Libelle:PRIVATE-DATA IN FRAME MAIN-WIN     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN GLDOCDET.Doc_Seq IN FRAME MAIN-WIN
   NO-ENABLE ALIGN-L EXP-LABEL EXP-FORMAT                               */
/* SETTINGS FOR FILL-IN GLDOCHDR.Doc_Source IN FRAME MAIN-WIN
   NO-ENABLE EXP-LABEL                                                  */
ASSIGN 
       GLDOCHDR.Doc_Source:PRIVATE-DATA IN FRAME MAIN-WIN     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN GLDOCDET.Formula_ID IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       GLDOCDET.Formula_ID:HIDDEN IN FRAME MAIN-WIN           = TRUE
       GLDOCDET.Formula_ID:PRIVATE-DATA IN FRAME MAIN-WIN     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN GLDOCDET.GL_No IN FRAME MAIN-WIN
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
ASSIGN 
       GLDOCDET.GL_No:PRIVATE-DATA IN FRAME MAIN-WIN     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LC_ACName IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_ACName:HIDDEN IN FRAME MAIN-WIN           = TRUE.

/* SETTINGS FOR FILL-IN LC_DiffHdr IN FRAME MAIN-WIN
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_FCDesc IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LC_Fiscal IN FRAME MAIN-WIN
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_GLName IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LC_LCDesc IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LC_OCAmtHdr IN FRAME MAIN-WIN
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_OCDesc IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LC_OCRateHdr IN FRAME MAIN-WIN
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Source IN FRAME MAIN-WIN
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Diff IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_Diff:HIDDEN IN FRAME MAIN-WIN           = TRUE.

/* SETTINGS FOR FILL-IN LD_FCCredit IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_FCDebit IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_LCCR IN FRAME MAIN-WIN
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_LCCredit IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_LCDB IN FRAME MAIN-WIN
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_LCDebit IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_OCRate IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_OPRate IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_Rate IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN GLDOCHDR.Link_Refer IN FRAME MAIN-WIN
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN GLDOCHDR.Link_Type IN FRAME MAIN-WIN
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN LI_Doc_No IN FRAME MAIN-WIN
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Station IN FRAME MAIN-WIN
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LL_Debit IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE 3                                               */
/* SETTINGS FOR FILL-IN GLDOCHDR.Nbr_Details IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
/* SETTINGS FOR FILL-IN GLDOCDET.OC_Amount IN FRAME MAIN-WIN
   NO-ENABLE 3 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN GLDOCDET.Org_Cur IN FRAME MAIN-WIN
   NO-ENABLE ALIGN-L 3 EXP-LABEL                                        */
ASSIGN 
       GLDOCDET.Org_Cur:PRIVATE-DATA IN FRAME MAIN-WIN     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN GLDOCDET.PIN IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       GLDOCDET.PIN:HIDDEN IN FRAME MAIN-WIN           = TRUE
       GLDOCDET.PIN:PRIVATE-DATA IN FRAME MAIN-WIN     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN GLDOCDET.PIN_Seq IN FRAME MAIN-WIN
   NO-DISPLAY NO-ENABLE EXP-FORMAT                                      */
ASSIGN 
       GLDOCDET.PIN_Seq:HIDDEN IN FRAME MAIN-WIN           = TRUE
       GLDOCDET.PIN_Seq:PRIVATE-DATA IN FRAME MAIN-WIN     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-18 IN FRAME MAIN-WIN
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-22 IN FRAME MAIN-WIN
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-24 IN FRAME MAIN-WIN
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-26 IN FRAME MAIN-WIN
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-27 IN FRAME MAIN-WIN
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET GLDOCDET.Third_Party IN FRAME MAIN-WIN
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN GLDOCHDR.User_No IN FRAME MAIN-WIN
   NO-ENABLE EXP-LABEL                                                  */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.GLDOCDET"
     _Options          = "NO-LOCK"
     _Where[1]         = "GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
 AND GLDOCDET.Station_No = GLDOCHDR.Station_No
 AND GLDOCDET.Doc_No = GLDOCHDR.Doc_No"
     _FldNameList[1]   > ims.GLDOCDET.Doc_Seq
"GLDOCDET.Doc_Seq" "No" ">9" "integer" ? ? ? ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"(IF GLDOCDET.PIN > 0 THEN string(GLDOCDET.PIN,"">>>>>>>9"") + ""-"" + String(GLDOCDET.PIN_Seq, ""99"") ELSE """")" "3rd-Party a/c" "x(11)" ? ? ? ? ? ? ? no ?
     _FldNameList[3]   > ims.GLDOCDET.GL_No
"GLDOCDET.GL_No" "G/Ledger #" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"((LC_CurCodes[INTEGER(GLDOCDET.Org_Cur)] + "" "" + Trim(String(GLDOCDET.OC_Amount,"">>>,>>>,>>>,>>9.99<""))))" "Operation Amt." "X(23)" ? ? 3 ? ? ? ? no ?
     _FldNameList[5]   > "_<CALC>"
"(LC_CurCodes[INTEGER(GLDOCDET.Cur_Code)])" "A/Cy" "X(6)" ? ? ? ? ? ? ? no ?
     _FldNameList[6]   > "_<CALC>"
"(IF GLDOCDET.FC_Amount < 0 THEN (trim(string( - GLDOCDET.FC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE """")" "Debit in A/Cy" "X(19)" ? ? ? ? ? ? ? no ?
     _FldNameList[7]   > "_<CALC>"
"(IF GLDOCDET.FC_Amount > 0 THEN (trim(string(  GLDOCDET.FC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE """")" "Credit in A/Cy" "X(19)" ? ? 9 ? ? ? ? no ?
     _FldNameList[8]   > "_<CALC>"
"(IF GLDOCDET.LC_Amount < 0 THEN (trim(string( - GLDOCDET.LC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE """")" "Debit / LBP" "X(20)" ? ? 4 ? ? ? ? no ?
     _FldNameList[9]   > "_<CALC>"
"(IF GLDOCDET.LC_Amount > 0 THEN (trim(string(  GLDOCDET.LC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE """")" "Credit / LBP" "X(20)" ? ? 9 ? ? ? ? no ?
     _FldNameList[10]   > "_<CALC>"
"(IF (GLDOCDET.CC_Amount < 0) THEN (- GLDOCDET.CC_Amount) ELSE (GLDOCDET.CC_Amount))" "Amount /USD" ">>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ?
     _FldNameList[11]   > ims.GLDOCDET.Doc_Libelle
"GLDOCDET.Doc_Libelle" "Libelle" ? "character" ? ? 4 ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-WIN
/* Query rebuild information for DIALOG-BOX MAIN-WIN
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-WIN */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME GLDOCDET.Anl_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.Anl_Status MAIN-WIN
ON VALUE-CHANGED OF GLDOCDET.Anl_Status IN FRAME MAIN-WIN /* Analysis */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCHDR.Balanced
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCHDR.Balanced MAIN-WIN
ON VALUE-CHANGED OF GLDOCHDR.Balanced IN FRAME MAIN-WIN /* Balanced */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_DevEdit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_DevEdit MAIN-WIN
ON CHOOSE OF Bn_DevEdit IN FRAME MAIN-WIN /* ... */
DO:
   RUN acc\gl\DocDet-u.w (RECID(GLDOCDET)).
   MAIN-BRW:REFRESH().
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Next
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Next MAIN-WIN
ON CHOOSE OF Bn_Next IN FRAME MAIN-WIN /* Next */
DO:
   FIND NEXT GLDOCHDR USE-INDEX HDRBYDATE NO-LOCK NO-ERROR.
   IF NOT AVAILABLE GLDOCHDR THEN DO:
      MESSAGE "No Next Document Found"
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   ASSIGN LD_Date    = GLDOCHDR.Doc_Date
          LC_Fiscal  = GLDOCHDR.Fiscal_Year
          LI_Station = GLDOCHDR.Station_No
          LI_Doc_No  = GLDOCHDR.Doc_No.
   RUN enable_UI.
   RUN InitializeWindow.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Previous
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Previous MAIN-WIN
ON CHOOSE OF Bn_Previous IN FRAME MAIN-WIN /* Previous */
DO:
   FIND PREV GLDOCHDR USE-INDEX HDRBYDATE NO-LOCK NO-ERROR.
   IF NOT AVAILABLE GLDOCHDR THEN DO:
      MESSAGE "No Previous Document Found"
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   ASSIGN LD_Date    = GLDOCHDR.Doc_Date
          LC_Fiscal  = GLDOCHDR.Fiscal_Year
          LI_Station = GLDOCHDR.Station_No
          LI_Doc_No  = GLDOCHDR.Doc_No.
   RUN enable_UI.
   RUN InitializeWindow.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-WIN /* Done */
DO:
   APPLY "GO" TO FRAME MAIN-WIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-WIN /* Help */
DO:
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-WIN /* Print */
DO:
  IF GC_CoDir = "NISR" THEN 
     RUN Generate.
  ELSE DO:
     RUN acc\gl\R-AcDoc.p (RECID(GLDOCHDR), OUTPUT LC_WORK).
     RUN util\ViewFilD.w (LC_WORK).
  END.          
  APPLY "ENTRY" TO SELF.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Doc_No
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Doc_No MAIN-WIN
ON LEAVE OF LI_Doc_No IN FRAME MAIN-WIN
DO:
   ASSIGN LI_Doc_No.
   FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = LC_Fiscal
                        AND GLDOCHDR.Station_No  = LI_Station
                        AND GLDOCHDR.Doc_No      = LI_Doc_No NO-LOCK NO-ERROR. 
   IF NOT AVAILABLE GLDOCHDR THEN DO:
      MESSAGE "Document Not Found!"
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LI_Station.
   END.
   RUN enable_UI.
   RUN InitializeWindow.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Station
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Station MAIN-WIN
ON LEAVE OF LI_Station IN FRAME MAIN-WIN
DO:
   IF INTEGER({&SELF-NAME}:SCREEN-VALUE) = 0 THEN RETURN NO-APPLY.
   ASSIGN LI_Station.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_CurrentYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_CurrentYear MAIN-WIN
ON VALUE-CHANGED OF LL_CurrentYear IN FRAME MAIN-WIN /* Current year */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Debit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Debit MAIN-WIN
ON VALUE-CHANGED OF LL_Debit IN FRAME MAIN-WIN
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrevYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrevYear MAIN-WIN
ON VALUE-CHANGED OF LL_PrevYear IN FRAME MAIN-WIN /* Previous year */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Protected
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Protected MAIN-WIN
ON VALUE-CHANGED OF LL_Protected IN FRAME MAIN-WIN /* Protected */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrvClosed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrvClosed MAIN-WIN
ON VALUE-CHANGED OF LL_PrvClosed IN FRAME MAIN-WIN /* Previous Closed */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-WIN
DO:
   IF AVAILABLE GLDOCDET THEN DO WITH FRAME MAIN-WIN:
      ASSIGN MAIN-REC = RECID(GLDOCDET).
      RUN SetFrame.
      IF GL_Develop AND GLDOCHDR.Posted THEN DO:
         DISPLAY Bn_DevEdit WITH FRAME MAIN-WIN.
         ENABLE  Bn_DevEdit WITH FRAME MAIN-WIN.
      END.
      ELSE DO:
         HIDE Bn_DevEdit IN FRAME MAIN-WIN.
      END.
   END.
   ELSE DO WITH FRAME MAIN-WIN:
      HIDE   GLDOCDET.Doc_Seq     GLDOCHDR.Nbr_Details GLDOCDET.Third_Party  
             GLDOCDET.GL_No       LC_GlName            Bn_DevEdit
             GLDOCDET.PIN         GLDOCDET.PIN_Seq     LC_AcName
             GLDOCDET.Doc_Libelle 
             GLDOCDET.Formula_ID  GLDOCDET.Anl_Status 
             GLDOCDET.Org_Cur     GLDOCDET.OC_Amount
             LC_DiffHdr           LD_Diff
             LC_FCDesc            LC_LCDesc            LC_OCAmtHdr
             LC_OCDesc            LC_OCRateHdr         
             LD_FCCredit LD_FCDebit LD_LCCredit LD_LCDebit 
             LD_OCRate LD_OPRate LD_Rate LL_Debit.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCHDR.Posted
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCHDR.Posted MAIN-WIN
ON VALUE-CHANGED OF GLDOCHDR.Posted IN FRAME MAIN-WIN /* Posted */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCHDR.Reversed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCHDR.Reversed MAIN-WIN
ON VALUE-CHANGED OF GLDOCHDR.Reversed IN FRAME MAIN-WIN /* Reversed */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCDET.Third_Party
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.Third_Party MAIN-WIN
ON VALUE-CHANGED OF GLDOCDET.Third_Party IN FRAME MAIN-WIN /* 3rd Party */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
FIND GLDOCHDR WHERE RECID(GLDOCHDR) = PR_GLHDREC NO-LOCK NO-ERROR.
IF NOT AVAILABLE GLDOCHDR THEN RETURN "ERROR".
ASSIGN LC_LocalCur    = SYSENV.Base_Cur
       LL_PrvClosed   = SYSENV.Prev_Year_Closed
       LI_RetainYrs   = SYSENV.Retain_Years
       MAIN-BRW:NUM-LOCKED-COLUMNS = 7
       MAIN-REC       = ?
       LC_CurCodes    = ""
       LC_Work        = ""
       LD_Date    = GLDOCHDR.Doc_Date
       LC_Fiscal  = GLDOCHDR.Fiscal_Year
       LI_Station = GLDOCHDR.Station_No
       LI_Doc_No  = GLDOCHDR.Doc_No.

FOR EACH CURRENCY NO-LOCK:
    ASSIGN LI_Work = INTEGER(CURRENCY.Cur_Code)
           LI_RoundTo[LI_Work]   = CURRENCY.Nbr_Dec
           LC_CurCodes [LI_WORK] = CURRENCY.Cur_Short.
END.

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN LL_Work = MAIN-BRW:MOVE-AFTER-TAB(LI_Doc_No:handle).
   RUN enable_UI.
   RUN InitializeWindow.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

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
  /* Hide all frames. */
  HIDE FRAME MAIN-WIN.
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
  DISPLAY LC_Fiscal LI_Station LI_Doc_No LL_Protected LC_Source LL_CurrentYear 
          LL_PrevYear LL_PrvClosed LD_LCDB LD_LCCR LC_OCAmtHdr LC_OCRateHdr 
          LC_DiffHdr 
      WITH FRAME MAIN-WIN.
  IF AVAILABLE GLDOCDET THEN 
    DISPLAY GLDOCDET.Third_Party GLDOCDET.GL_No GLDOCDET.Doc_Seq 
          GLDOCDET.Doc_Libelle GLDOCDET.Org_Cur GLDOCDET.OC_Amount 
      WITH FRAME MAIN-WIN.
  IF AVAILABLE GLDOCHDR THEN 
    DISPLAY GLDOCHDR.Doc_Date GLDOCHDR.Balanced GLDOCHDR.Posted GLDOCHDR.User_No 
          GLDOCHDR.Reversed GLDOCHDR.Doc_Source GLDOCHDR.Link_Type 
          GLDOCHDR.Doc_Desc GLDOCHDR.Link_Refer 
      WITH FRAME MAIN-WIN.
  ENABLE GLDOCHDR.Balanced GLDOCHDR.Posted B_Reports B_HELP B_Done LL_Protected 
         GLDOCHDR.Reversed LL_CurrentYear GLDOCHDR.Doc_Desc LL_PrevYear 
         LL_PrvClosed MAIN-BRW 
      WITH FRAME MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-WIN}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate MAIN-WIN 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
&SCOPED-DEFINE REP_NAME     "documents"
&SCOPED-DEFINE REP_DESC     "Document details"
&SCOPED-DEFINE REP_TABLE    GLDOCDET
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "acc\reports\accrep.prl"

DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.

DO WITH FRAME MAIN-DLG:   
   
    ASSIGN
        LC_RepLib          = GetProgram({&REP_LIB}, GL_DEVELOP)
        LC_RepName         = {&REP_NAME}
        LC_Title           = {&Rep_Desc}
        LI_Copies = 0. /* Set to 0 to enable the user to choose */
       
    ASSIGN
        LC_FilterType = "O"     
        LC_Filter = 'GLDOCHDR.Fiscal_Year = "' + GLDOCHDR.Fiscal_Year + '"' +
                    ' AND GLDOCHDR.Station_No = ' + STRING(GLDOCHDR.Station_No,">>9") +
                    ' AND GLDOCHDR.Doc_No = ' +  STRING(GLDOCHDR.Doc_No,">>>>>>>>9").
                            
     /* Call the report engine routine: */
    IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
       MESSAGE "Printing From:" SKIP(1)
               " - Library:" LC_RepLib SKIP
               " - Report:"  LC_RepName SKIP
               " - Filter:"  LC_Filter. 
    END.
       
    RUN util\r-print.w (LC_RepLib, LC_RepName, LC_Title, 
                        LC_FilterType, LC_Filter, 
                        LC_OtherParameters, LI_Copies).
    
    END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetCurDesc MAIN-WIN 
PROCEDURE GetCurDesc :
DO WITH FRAME MAIN-WIN:
  ASSIGN LC_FCDesc = LC_CurCodes[INTEGER(LC_FCCode)].
  RUN lib\GetCYRat.p(GLDOCDET.Doc_Date, LC_FCCode, OUTPUT LD_Rate).
  IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

  ASSIGN LC_OCDesc = LC_CurCodes[INTEGER(GLDOCDET.Org_Cur)].
  RUN lib\GetCYRat.p(GLDOCDET.Doc_Date, GLDOCDET.Org_Cur, OUTPUT LD_OCRate).
  IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
  
  RUN lib\GetCYRat.p(GLDOCDET.Doc_Date, CY_CC_Code,       OUTPUT LD_CCRate).
  IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

  ASSIGN LC_LCDesc = CY_LC_Short.
  /*
  IF LC_FCCode = CY_LC_Code THEN
     HIDE LD_LCCredit LD_LCDebit LC_LCDesc 
          LD_OPRate LD_Rate.
  ELSE 
     VIEW LD_LCCredit LD_LCDebit LC_LCDesc 
          LD_OPRate LD_Rate.
  */
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetDocSource MAIN-WIN 
PROCEDURE GetDocSource :
DO WITH FRAME MAIN-WIN:
   FIND GLDOCSRC WHERE GLDOCSRC.Doc_Source =  GLDOCHDR.Doc_Source 
                    NO-LOCK NO-ERROR.
   IF AVAILABLE GLDOCSRC THEN DO:
      ASSIGN LC_Source = (IF GC_LANGUAGE = "0" 
                             THEN GLDOCSRC.Eng_Name
                             ELSE (IF GC_LANGUAGE = "1" 
                                      THEN GLDOCSRC.Frn_Name
                                      ELSE GLDOCSRC.Arb_Name) ).
   END.
   ELSE DO:
      LC_Source =  "G/L Document Type " + GLDOCHDR.Doc_Source + " Not Found!".
      RETURN "ERROR".
   END.
   ASSIGN LL_UserRates = GLDOCSRC.Change_Rates
          LL_Reverse   = GLDOCSRC.Reversable
          LL_Duplicate = GLDOCSRC.Duplicate
          LL_AutoPost  = GLDOCSRC.Auto_Post
          LL_Protected = GLDOCSRC.Protected.

   DISPLAY GLDOCHDR.Doc_Source
           LC_Source.
   DISPLAY {&LIST-2}.
   ASSIGN GLDOCHDR.Doc_Desc:READ-ONLY = yes
          GLDOCHDR.Doc_Desc:SENSITIVE = yes.
RETURN "".
END.    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeWindow MAIN-WIN 
PROCEDURE InitializeWindow :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-WIN:
   ASSIGN PX_Action      = P_Action
          LL_CurrentYear = (GLDOCHDR.Fiscal_Year = GC_Fiscal)
          LL_PrevYear    = (GLDOCHDR.Fiscal_Year = STRING(INTEGER(GC_Fiscal) - 1, "9999"))
          HDR-RECID      = RECID(GLDOCHDR)
          LD_LCDB        = GLDOCHDR.LC_Debit
          LD_LCCR        = GLDOCHDR.LC_Credit
          LD_LCDB:LABEL  = "Totals / " + LC_CurCodes[1].
   IF PL_Navigate THEN DO:
      DISPLAY Bn_Next Bn_Previous.
      ENABLE LI_Station LI_Doc_No Bn_Next Bn_Previous.
   END.
   ELSE
      ASSIGN LI_Station:BGCOLOR = 14
             LI_Station:FGCOLOR = 1
             LI_Doc_No:BGCOLOR  = 14
             LI_Doc_No:FGCOLOR  = 1.

   RUN GetDocSource.
   IF RETURN-VALUE = "ERROR" THEN DO:
      MESSAGE "G/L Document Type " + GLDOCHDR.Doc_Source + " Not Found!" SKIP
              "Check with System Admin."
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   DISPLAY LD_LCDB
           LD_LCCR
           LL_CurrentYear
           LL_PrevYear
           LL_PrvClosed
           LL_Protected.

   RUN OpenQuery.
END.    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-WIN 
PROCEDURE OpenQuery :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-WIN:
   OPEN QUERY MAIN-BRW 
          FOR EACH GLDOCDET WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                              AND GLDOCDET.Station_No = GLDOCHDR.Station_No
                              AND GLDOCDET.Doc_No = GLDOCHDR.Doc_No NO-LOCK.
   GET FIRST MAIN-BRW NO-LOCK.
   IF AVAILABLE GLDOCDET THEN DO:
      REPOSITION MAIN-BRW TO RECID RECID(GLDOCDET) NO-ERROR.
   END.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/* -----------------------------------------------------------
   Purpose: Set Frame objects depending on LC_Action
-------------------------------------------------------------*/
DO WITH FRAME MAIN-WIN:
   DISPLAY GLDOCDET.Doc_Seq 
           GLDOCDET.Third_Party
           GLDOCDET.GL_NO  FORMAT "99-999-99.9"
           GLDOCDET.Doc_Libelle.

   IF GLDOCDET.FC_Amount < 0 THEN
      ASSIGN LD_FCDebit  = - GLDOCDET.FC_Amount
             LD_FCCredit = 0
             LL_Debit    = yes.
   ELSE 
      ASSIGN LD_FCDebit  = 0
             LD_FCCredit = GLDOCDET.FC_Amount
             LL_Debit    = no.
   IF GLDOCDET.LC_Amount < 0 THEN
      ASSIGN LD_LCDebit  = - GLDOCDET.LC_Amount
             LD_LCCredit = 0.
   ELSE 
      ASSIGN LD_LCDebit  = 0
             LD_LCCredit = GLDOCDET.LC_Amount.

   ASSIGN LC_FCCode = GLDOCDET.Cur_Code
          LC_LCCode = CY_LC_Code
          LD_OpRate = Round(GLDOCDET.LC_Amount / GLDOCDET.FC_Amount, 4)
          LD_OpRate = IF LD_OpRate < 0 THEN - LD_OpRate ELSE LD_OpRate.

   RUN GetCurDesc.
   IF RETURN-VALUE = "ERROR" THEN DO:
      RETURN "CY-NOT-FOUND".
   END.
                
   ASSIGN LD_OCRate = Round(GLDOCDET.LC_Amount / GLDOCDET.OC_Amount, 4)
          LD_OCRate = (IF LD_OCRate < 0 THEN - LD_OCRate ELSE LD_OCRate).

   IF GLDOCDET.Third_Party THEN DO:
      RUN lib\GetAcNam.p (GLDOCDET.PIN, GLDOCDET.PIN_Seq, no, OUTPUT LC_AcName).
      IF RETURN-VALUE = "ERROR" THEN DO:
         RUN lib\GetPName.p (GLDOCDET.PIN, no, OUTPUT LC_AcName).
         IF RETURN-VALUE = "ERROR" THEN
            ASSIGN LC_AcName = "*** ERROR - PIN " + trim(string(GLDOCDET.PIN,">>>>>>>9")) +
                                " Not Found! ***".
         ELSE
            ASSIGN LC_AcName = "*** ERROR - " + LC_AcName + " A/c# " + trim(string(GLDOCDET.PIN_Seq,"99")) +
                                " Not Found! ***".
      END.
      DISPLAY GLDOCDET.PIN GLDOCDET.PIN_Seq LC_ACName.
   END.
   ELSE DO:
      HIDE GLDOCDET.PIN GLDOCDET.PIN_Seq LC_ACName.
   END.
   
   FIND CHART WHERE CHART.GL_NO = GLDOCDET.GL_NO NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CHART THEN
      LC_GLName = "*** ERROR - G/L No. " + string(GLDOCDET.GL_NO, "99-999-99.9") +
                       " Not Found! ***".
   ELSE DO:
      ASSIGN LC_GLName = CHART.GL_Desc.
      IF CHART.GL_Analysis THEN
         DISPLAY GLDOCDET.Formula_ID GLDOCDET.Anl_Status.
      ELSE 
         HIDE GLDOCDET.Formula_ID  GLDOCDET.Anl_Status.
   END.
   DO:
      ASSIGN LC_OCAmtHdr  = "Amt/" + LC_OCDesc
             LC_OCRateHdr = LC_OCDesc + "/" + CY_LC_Short.
      DISPLAY LC_GLName
              LL_Debit
              LC_FCDesc 
              GLDOCDET.Org_Cur
              LC_OCDesc
              LD_FCCredit WHEN LD_FCCredit > 0
              LD_FCDebit  WHEN LD_FCDebit  > 0
              LD_OCRate   
              LC_OCRateHdr
              LC_OCAmtHdr
              GLDOCDET.OC_Amount.

      IF LC_FCCode <> CY_LC_Code THEN         
         DISPLAY LC_LCDesc
                 LD_Rate
                 LD_LCCredit WHEN LD_LCCredit > 0
                 LD_LCDebit  WHEN LD_LCDebit  > 0
                 LD_OPRate.
      ELSE DO:
         HIDE LC_LCDesc LD_Rate LD_LCCredit LD_LCDebit LD_OPRate.
      END.
   END.
   ASSIGN LD_Diff            = LD_LCCR - LD_LCDB.
   IF LD_Diff = 0.00 THEN
      ASSIGN LC_DiffHdr         = "Balanced"
             LC_DiffHdr:FGCOLOR = 9
             LD_Diff:VISIBLE    = no.
   ELSE
      ASSIGN LD_Diff:BGCOLOR    = (IF LD_Diff < 0 THEN 4 ELSE 1)
             LD_Diff:LABEL      = (IF LD_Diff < 0 THEN "DR" ELSE "CR")
             LD_Diff            = (IF LD_Diff < 0 THEN - LD_Diff ELSE LD_Diff)
             LC_DiffHdr         = "Unbalanced"
             LC_DiffHdr:FGCOLOR = 12
             LD_Diff:VISIBLE    = yes.
  
   DISPLAY LD_Diff            WHEN LD_Diff <> 0
           LC_DiffHdr
           GLDOCHDR.Balanced
           GLDOCHDR.Nbr_Details.

   ASSIGN LD_FCDebit:VISIBLE  = (LD_FCDebit  > 0)
          LD_FCCredit:VISIBLE = (LD_FCCredit > 0)
          LD_LCDebit:VISIBLE  = (LD_LCDebit  > 0) AND (LC_FCCode <> CY_LC_Code)
          LD_LCCredit:VISIBLE = (LD_LCCredit > 0) AND (LC_FCCode <> CY_LC_Code)
          LD_Rate:VISIBLE     = (LC_FCCode <> CY_LC_Code) OR (GLDOCDET.Org_Cur <> CY_LC_Code)
          LD_OpRate:VISIBLE   = (LC_FCCode <> CY_LC_Code) OR (GLDOCDET.Org_Cur <> CY_LC_Code)
          LL_Debit:SENSITIVE  = yes
          GLDOCDET.Third_Party:SENSITIVE = yes.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


