&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\FeeStruct.w
  Description: Fees Structure
    Structure: Code | FlatAmt | FlatPct | MinFees | MaxFees | Lim:Pct,Lim:Pct,...
               FA = Flat Amount
               FP = Flat Pct
               SP = Sliding Pct
               CP = Ceiling Based Pct
------------------------------------------------------------------------*/
{incl\sysvar.i}
/* Parameters Definitions --- */
DEF INPUT        PARAMETER  P_Action   AS CHAR NO-UNDO.
DEF INPUT        PARAMETER  P_CUR      AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER  PStructure AS CHAR NO-UNDO.
/* FOR TESTING ONLY ****
DEF VAR  P_Action   AS CHAR INIT "VIEW" NO-UNDO.
DEF VAR  P_CUR      AS CHAR INIT "01"     NO-UNDO.
DEF VAR  PStructure AS CHAR INIT "SP|0|0|0|0|1000:5,10000:4,999999999:3|25|40|P|1.5|0|" NO-UNDO.
*/
/* Local Variable Definitions --- */

DEF VAR LL_Work     AS LOG   NO-UNDO.
DEF VAR LL_Cancel   AS LOG   NO-UNDO.
DEF VAR LI_Work     AS INT   NO-UNDO.
DEF VAR nNbr AS INT NO-UNDO.
DEF VAR i    AS INT NO-UNDO.
DEF VAR cEntry AS CHAR NO-UNDO.
DEF VAR LR_RecID AS RECID NO-UNDO.
DEF VAR cLimits  AS CHAR NO-UNDO.
DEF VAR cStructure AS CHAR NO-UNDO.

DEF VAR dAmount  AS DEC  NO-UNDO.
DEF VAR dDisct   AS DEC  NO-UNDO.
DEF VAR dFeesAmt AS DEC  NO-UNDO.
DEF VAR dFeesCom AS DEC  NO-UNDO.

DEF TEMP-TABLE T-PCT NO-UNDO
    FIELD Limit AS INT FORMAT ">>>,>>>,>>9"
    FIELD Pct   AS DEC FORMAT ">9.99"
    INDEX T-PAYMENT Limit.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-PCT

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-PCT.Limit T-PCT.Pct   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-PCT.Limit ~
T-PCT.Pct   
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW T-PCT
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-PCT
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-PCT NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-PCT NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-PCT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-PCT


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Test RB_Option B_Add B_Sort B_Del MAIN-BRW ~
dFlatAmt dFlatPct RB_MinOption dBankCom dMinFlatPct dMaxDisc dMinFlatAmt ~
Btn_OK 
&Scoped-Define DISPLAYED-OBJECTS RB_Option dFlatAmt dFlatPct dMinFee ~
dMaxFee RB_MinOption dBankCom dMinFlatPct dMaxDisc dMinFlatAmt 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-6 dFlatAmt dFlatPct dMinFee dMaxFee dBankCom ~
dMinFlatPct dMaxDisc dMinFlatAmt 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_OK 
     LABEL "Next >>" 
     SIZE 15 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Add a New Limit"
     BGCOLOR 8 .

DEFINE BUTTON B_Del 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Delete Limit"
     BGCOLOR 8 .

DEFINE BUTTON B_Sort 
     IMAGE-UP FILE "icons\sort_u":U
     IMAGE-DOWN FILE "icons\sort_d":U
     IMAGE-INSENSITIVE FILE "icons\sort_h":U
     LABEL "Sort":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Sort Limits"
     BGCOLOR 8 .

DEFINE BUTTON B_Test 
     LABEL "Test Structure..." 
     SIZE 20.6 BY 1.14
     FONT 4.

DEFINE VARIABLE dBankCom AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     LABEL "Bank Com" 
     VIEW-AS FILL-IN 
     SIZE 11.4 BY 1 TOOLTIP "Applicable on Fees"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE dFlatAmt AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Flat Amount" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE dFlatPct AS DECIMAL FORMAT ">9.99 %":U INITIAL 0 
     LABEL "Flat Pct" 
     VIEW-AS FILL-IN 
     SIZE 9.8 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE dMaxDisc AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     LABEL "Max. Discount" 
     VIEW-AS FILL-IN 
     SIZE 11.4 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE dMaxFee AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Maximum" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE dMinFee AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Minimum" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE dMinFlatAmt AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE dMinFlatPct AS DECIMAL FORMAT ">9.99 %":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 9.8 BY 1 TOOLTIP "Applicable on Total Amount"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_CUR AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/y" 
     VIEW-AS FILL-IN 
     SIZE 13.4 BY 1
     BGCOLOR 14 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE RB_MinOption AS CHARACTER INITIAL "P" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Pct", "P",
"Amount", "A"
     SIZE 13.8 BY 2.24
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE RB_Option AS CHARACTER INITIAL "FA" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Flat Amount", "FA",
"Flat Percentage", "FP",
"Amount based Sliding %", "SP",
"Ceiling based Aggregate %", "CP"
     SIZE 39.8 BY 4.19
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-138
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 63.4 BY 4.76.

DEFINE RECTANGLE RECT-139
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 21.6 BY 1.62.

DEFINE RECTANGLE RECT-140
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33.6 BY 3.1.

DEFINE RECTANGLE RECT-141
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33.6 BY 3.48.

DEFINE RECTANGLE RECT-142
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33.6 BY 3.

DEFINE RECTANGLE RECT-143
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 63.6 BY 3.52.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-PCT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _FREEFORM
  QUERY MAIN-BRW DISPLAY
      T-PCT.Limit COLUMN-LABEL " Upper   Limit" FORMAT ">>>,>>>,>>9" COLUMN-FONT 8
      T-PCT.Pct   COLUMN-LABEL "Percentage" FORMAT ">9.99 %" COLUMN-FONT 8 
      
  ENABLE
      T-PCT.Limit HELP "Enter Upper Limit"
      T-PCT.Pct   HELP "Enter Fee %"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 29.2 BY 6.62
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Test AT ROW 1.67 COL 44 HELP
          "Press here to test the Fees Structure you've Entered"
     RB_Option AT ROW 1.81 COL 3.4 HELP
          "Select Fee Type you wish to Apply" NO-LABEL
     LC_CUR AT ROW 3.48 COL 49.2 COLON-ALIGNED
     B_Add AT ROW 4.76 COL 44.6 HELP
          "New Limit"
     B_Sort AT ROW 4.76 COL 52 HELP
          "Sort Limits"
     B_Del AT ROW 4.76 COL 59.2 HELP
          "Delete Limit"
     MAIN-BRW AT ROW 6.57 COL 2 HELP
          "Brackets Upper Limits"
     dFlatAmt AT ROW 7.33 COL 45.6 COLON-ALIGNED HELP
          "Enter Flat Feet Amount" DEBLANK  AUTO-RETURN 
     dFlatPct AT ROW 8.38 COL 45.6 COLON-ALIGNED HELP
          "Enter Flat Fee %" DEBLANK  AUTO-RETURN 
     dMinFee AT ROW 10.71 COL 45.6 COLON-ALIGNED HELP
          "Minimum Flat Fee Amount (0 = None)" DEBLANK  AUTO-RETURN 
     dMaxFee AT ROW 11.76 COL 45.6 COLON-ALIGNED HELP
          "Maximum Flat Fee Amount (0 = None)" DEBLANK  AUTO-RETURN 
     RB_MinOption AT ROW 14.67 COL 33.2 HELP
          "Select Fee Type you wish to Apply" NO-LABEL
     dBankCom AT ROW 14.76 COL 17.6 COLON-ALIGNED HELP
          "Enter Flat Fee %" DEBLANK  AUTO-RETURN 
     dMinFlatPct AT ROW 14.76 COL 45.6 COLON-ALIGNED HELP
          "Enter Flat Fee %" NO-LABEL DEBLANK  AUTO-RETURN 
     dMaxDisc AT ROW 15.86 COL 17.6 COLON-ALIGNED HELP
          "Enter Flat Fee %" DEBLANK  AUTO-RETURN 
     dMinFlatAmt AT ROW 15.86 COL 45.4 COLON-ALIGNED HELP
          "Enter Flat Feet Amount" NO-LABEL DEBLANK  AUTO-RETURN 
     Btn_Cancel AT ROW 17.24 COL 32.4 HELP
          "Cancel your Changes and Exit"
     Btn_OK AT ROW 17.24 COL 50.6 HELP
          "Save and Exit"
     RECT-141 AT ROW 6.1 COL 32
     RECT-139 AT ROW 4.57 COL 44
     RECT-140 AT ROW 10.1 COL 32
     RECT-143 AT ROW 13.62 COL 2
     RECT-138 AT ROW 1.43 COL 2.2
     RECT-142 AT ROW 14.14 COL 32
     " Discount Control" VIEW-AS TEXT
          SIZE 17.4 BY .67 AT ROW 13.33 COL 3
          FONT 4
     " Minimum Company Fees" VIEW-AS TEXT
          SIZE 24.2 BY .67 AT ROW 13.86 COL 33
          FONT 4
     " Apply Fees as" VIEW-AS TEXT
          SIZE 15 BY .67 AT ROW 1.1 COL 3.6
          FONT 4
     " Apply Fees Boundary" VIEW-AS TEXT
          SIZE 21.4 BY .67 AT ROW 9.81 COL 33
          FONT 4
     SPACE(11.79) SKIP(7.94)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Fees Application Structure".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW B_Del MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN dBankCom IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN dFlatAmt IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN dFlatPct IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN dMaxDisc IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN dMaxFee IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN dMinFee IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN dMinFlatAmt IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN dMinFlatPct IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN LC_CUR IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_CUR:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-138 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-139 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-140 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-141 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-142 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-143 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-PCT NO-LOCK.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Fees Application Structure */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   ASSIGN LL_Cancel = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK MAIN-FRAME
ON CHOOSE OF Btn_OK IN FRAME MAIN-FRAME /* Next >> */
DO:
   IF P_Action <> "View" THEN DO:
      RUN SaveSchedule ("").
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-FRAME
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   IF P_Action = "View" THEN RETURN NO-APPLY.
   RUN AddPayment.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Del
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Del MAIN-FRAME
ON CHOOSE OF B_Del IN FRAME MAIN-FRAME /* Delete */
DO:
   IF P_Action = "View" THEN RETURN NO-APPLY.
   RUN DelPayment.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Sort
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Sort MAIN-FRAME
ON CHOOSE OF B_Sort IN FRAME MAIN-FRAME /* Sort */
DO:
   LR_RecID = RECID(T-PCT).
   OPEN QUERY MAIN-BRW FOR EACH T-PCT.
   REPOSITION MAIN-BRW TO RECID LR_RecID NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Test
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Test MAIN-FRAME
ON CHOOSE OF B_Test IN FRAME MAIN-FRAME /* Test Structure... */
DO:
   def var ld_comm as dec no-undo.
   RUN SaveSchedule ("TEST").
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN util\InpDec.w ("Amount", 
                      "Testing Fees Structure...",
                      "->>>,>>>,>>9.99",
                      "Enter the Amount for which you want to Compute the Fees, "
                         + "based on the Structure you've Entered." 
                         + (IF GL_Develop THEN (chr(10) + cStructure) ELSE ""),
                       INPUT-OUTPUT dAmount).
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN util\InpDec.w ("Discount", 
                      "Testing Fees Structure...",
                      ">>9.99 %",
                      "Enter the Discount (Derogation) Applied on the Structure you've Entered "
                         + (IF GL_Develop THEN (chr(10) + cStructure) ELSE ""),
                       INPUT-OUTPUT dDisct).
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN insur\ComputeDrgFees.p (dAmount, dDisct, cStructure, 2, OUTPUT dFeesAmt, OUTPUT dFeesCom).
   ld_comm = ROUND(dFeesAmt * dFeesCom / 100,2).
   MESSAGE "Entered Amount..:" TRIM(STRING(dAmount, "->>>,>>>,>>9.99")) skip
           "        Discount:" TRIM(STRING(dDisct, ">>9.99 %")) SKIP(1)
           " Computed Fees  :" TRIM(STRING(dFeesAmt, "->>>,>>>,>>9.99")) skip
           "          Comm%.:" TRIM(STRING(dFeesCom, ">>9.99 %")) skip(1)
           " Comm. :" TRIM(STRING(ld_comm , "->>>,>>>,>>9.99")) 
           "      Remaining :" TRIM(STRING(dFeesAmt - ld_comm , "->>>,>>>,>>9.99")) SKIP(1)
           "(Computed with 2 decimals Rounding)" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION
     TITLE "Testing Fees Structure...".
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Del:SENSITIVE THEN APPLY "CHOOSE" TO B_Del.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RUN OVC-MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE THEN APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RUN OVC-MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_MinOption
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_MinOption MAIN-FRAME
ON VALUE-CHANGED OF RB_MinOption IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_MinOption.
   CASE RB_MinOption:
        WHEN "A" THEN DO WITH FRAME MAIN-FRAME:
             DISPLAY dMinFlatAmt.
             HIDE dMinFlatPct.
             ENABLE dMinFlatAmt.
         END.
        WHEN "P" THEN DO WITH FRAME MAIN-FRAME:
             HIDE dMinFlatAmt.
             DISPLAY dMinFlatPct.
             ENABLE dMinFlatPct.
         END.
   END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Option
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Option MAIN-FRAME
ON VALUE-CHANGED OF RB_Option IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_Option.
   CASE RB_Option:
        WHEN "FA" THEN DO WITH FRAME MAIN-FRAME:
             CLOSE QUERY MAIN-BRW.
             DISPLAY dFlatAmt.
             HIDE dFlatPct.
             DISABLE B_Add B_Del B_Sort dMinFee dMaxFee MAIN-BRW.
             ASSIGN dMinFee:SCREEN-VALUE = ""
                    dMaxFee:SCREEN-VALUE = "".
             ENABLE dFlatAmt.
         END.
        WHEN "FP" THEN DO WITH FRAME MAIN-FRAME:
             CLOSE QUERY MAIN-BRW.
             HIDE dFlatAmt.
             DISPLAY dFlatPct dMinFee dMaxFee.
             DISABLE B_Add B_Del B_Sort MAIN-BRW.
             ENABLE dFlatPct.
             IF P_CUR <> "" THEN ENABLE dMinFee dMaxFee.
         END.
        WHEN "SP" OR
        WHEN "CP" THEN DO WITH FRAME MAIN-FRAME:
             ASSIGN MAIN-BRW:HELP = (IF RB_Option = "SP"
                                        THEN "Amounts Upper Limits Defining Sliding Fee%"
                                        ELSE "Brackets Upper Limits and Applicable Fee%").
             OPEN QUERY MAIN-BRW FOR EACH T-PCT.
             HIDE dFlatAmt dFlatPct.
             DISPLAY dMinFee dMaxFee.
             DISABLE B_Add B_Del B_Sort.
             ENABLE MAIN-BRW dMinFee dMaxFee.
             APPLY "ENTRY" TO MAIN-BRW.
         END.
   END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, RETURN "ERROR".
   RUN enable_UI.
   IF P_Action = "View" THEN DO:
      DISABLE B_Sort B_Add B_Del RB_Option RB_MinOption
              {&LIST-6}
         WITH FRAME MAIN-FRAME.
      ASSIGN T-PCT.Limit:READ-ONLY IN BROWSE MAIN-BRW = yes
             T-PCT.Pct:READ-ONLY IN BROWSE MAIN-BRW = yes.
   END.
   ELSE DO:
      DISPLAY Btn_Cancel WITH FRAME MAIN-FRAME.
      ENABLE Btn_Cancel RB_Option WITH FRAME MAIN-FRAME.
      ASSIGN T-PCT.Limit:READ-ONLY IN BROWSE MAIN-BRW = no
             T-PCT.Pct:READ-ONLY IN BROWSE MAIN-BRW = no.
      IF P_CUR = "" THEN DO:
         ASSIGN LL_WORK = RB_Option:DISABLE("Flat Amount")
                LL_WORK = RB_Option:DISABLE("Amount based Sliding %")
                LL_WORK = RB_Option:DISABLE("Ceiling based Aggregate %")
                LL_WORK = RB_MinOption:DISABLE("Amount").
      END.
      ELSE DO:
         DISPLAY LC_CUR WITH FRAME MAIN-FRAME.
      END.
      APPLY "VALUE-CHANGED" TO RB_Option.
      APPLY "VALUE-CHANGED" TO RB_MinOption.
   END.
   WAIT-FOR CHOOSE OF Btn_OK
         OR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.
/*
MESSAGE "Cancelled?" LL_Cancel SKIP(1)
        "Fees Structure:" PStructure.

*/
IF LL_Cancel THEN RETURN "ERROR".
RETURN "".

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddPayment MAIN-FRAME 
PROCEDURE AddPayment :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LI_Work = (IF NOT AVAILABLE T-PCT THEN 999999999 ELSE (T-PCT.Limit + 1)).
   CREATE T-PCT.
   ASSIGN T-PCT.Limit = LI_Work
          T-PCT.Pct = 0.
          LR_RecID = RECID(T-PCT).
   OPEN QUERY MAIN-BRW FOR EACH T-PCT.
   REPOSITION MAIN-BRW TO RECID LR_RecID NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DelPayment MAIN-FRAME 
PROCEDURE DelPayment :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND CURRENT T-PCT EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-PCT THEN DO:
      DELETE T-PCT.
   END.
   OPEN QUERY MAIN-BRW FOR EACH T-PCT.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME  _DEFAULT-DISABLE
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
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME  _DEFAULT-ENABLE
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
  DISPLAY RB_Option dFlatAmt dFlatPct dMinFee dMaxFee RB_MinOption dBankCom 
          dMinFlatPct dMaxDisc dMinFlatAmt 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Test RB_Option B_Add B_Sort B_Del MAIN-BRW dFlatAmt dFlatPct 
         RB_MinOption dBankCom dMinFlatPct dMaxDisc dMinFlatAmt Btn_OK 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-MAIN-BRW MAIN-FRAME 
PROCEDURE OVC-MAIN-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE T-PCT THEN DO:
       ENABLE B_Add  WHEN P_Action <> "View"
              B_Del  WHEN P_Action <> "View"
              B_Sort WHEN P_Action <> "View"
         WITH FRAME MAIN-FRAME.
    END.
    ELSE DO:
       DISABLE B_Del B_Sort WITH FRAME MAIN-FRAME.
       ENABLE B_Add WHEN P_Action <> "View"
         WITH FRAME MAIN-FRAME.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveSchedule MAIN-FRAME 
PROCEDURE SaveSchedule :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER pTest AS CHAR NO-UNDO.

DEF VAR iPrv AS INT NO-UNDO.
DEF VAR dPrv AS DEC NO-UNDO.
DEF VAR cError AS CHAR NO-UNDO.
DEF VAR iNbr AS INT NO-UNDO.
DEF VAR lNofees AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN dBankCom dMaxDisc RB_MinOption dMinFlatPct dMinFlatAmt.
   IF dBankCom > 100 THEN DO:
        MESSAGE "Maximum Bank Commission is 100%"
           VIEW-AS ALERT-BOX ERROR.
        RETURN "ERROR".
   END.
   IF dMaxDisc > 100 THEN DO:
        MESSAGE "Maximum Discount is 100%"
           VIEW-AS ALERT-BOX ERROR.
        RETURN "ERROR".
   END.
   
   assign lNofees = false.
   CASE RB_Option:
        WHEN "FA" THEN DO WITH FRAME MAIN-FRAME:
             ASSIGN dFlatAmt.
             IF dFlatAmt = 0 THEN DO:
                LL_Work = no.
                MESSAGE "ATTENTION!" SKIP(1)
                        "Fees Flat Amount is NIL." SKIP
                        "Therefore No FEES will be Applied!" SKIP(1)
                        "Would you like to Proceed?" SKIP(1)
                   VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                  TITLE "Fees Flat Amount is NIL!"
                 UPDATE LL_Work.
                IF NOT LL_Work THEN RETURN "ERROR".
                ELSE assign lNofees = true.
             END.
             IF RB_MinOption = "A" AND dFlatAmt <> 0 AND dFlatAmt < dMinFlatAmt THEN DO:
                MESSAGE "Fees Flat Amount is less then Min Fees Amount"
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             ASSIGN dFlatPct = 0
                    dMinFee = 0
                    dMaxFee = 0
                    cLimits = "".
         END.
        WHEN "FP" THEN DO WITH FRAME MAIN-FRAME:
             ASSIGN dFlatPct dMinFee dMaxFee.
             IF dFlatPct = 0 THEN DO:
                IF P_CUR <> "" THEN DO:
                    MESSAGE "Fees Flat Percentage is NIL!" SKIP
                            "If you want to WAIVE Fees, then" SKIP(1)
                            "Select Flat Amount and Enter 0." SKIP(1)
                       VIEW-AS ALERT-BOX ERROR.
                    RETURN "ERROR".
                END.
                ELSE DO:
                    LL_Work = no.
                    MESSAGE "ATTENTION!" SKIP(1)
                            "Fees Flat Percentage is NIL." SKIP
                            "Therefore No FEES will be Applied!" SKIP(1)
                            "Would you like to Proceed?" SKIP(1)
                       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                      TITLE "Fees Flat Percentage is NIL!"
                     UPDATE LL_Work.
                    IF NOT LL_Work THEN RETURN "ERROR".
                    ELSE assign lNofees = true.
                END.
             END.
             IF dMinFee > dMaxFee AND
                dMaxFee > 0 AND dFlatPct <> 0 THEN DO:
                MESSAGE "Invalid Fees Boundary!" SKIP(1)
                        "Minimum > Maximum Fees!" SKIP
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             IF RB_MinOption = "P" AND dFlatPct <> 0 AND dFlatPct < dMinFlatPct THEN DO:
                MESSAGE "Fees Flat Pct is less then Min Fees Pct"
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             IF RB_MinOption = "A" AND dFlatPct <> 0 AND dMinFee <> 0 AND dMinFee < dMinFlatAmt THEN DO:
                MESSAGE "Fees Flat Boundary is less then Min Fees Amount"
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             IF RB_MinOption = "A" AND dFlatPct <> 0 AND dMaxFee <> 0 AND dMaxFee < dMinFlatAmt THEN DO:
                MESSAGE "Fees Flat Boundary is less then Min Fees Amount"
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             ASSIGN dFlatAmt = 0
                    cLimits = "".
         END.
        WHEN "SP" OR
        WHEN "CP" THEN DO WITH FRAME MAIN-FRAME:
             ASSIGN dMinFee dMaxFee
                    iPrv = -1
                    dPrv = -1
                    iNbr = 0
                    cLimits = ""
                    cError  = "".
             FOR EACH T-PCT:
                 iNbr = iNbr + 1.
                 IF iPrv = T-PCT.Limit THEN DO:
                    cError = cError + chr(10) +
                             "Limit " + TRIM(STRING(T-PCT.Limit)) + 
                             " in Line# " + TRIM(STRING(iNbr)) + " IS DUPLICATE!".
                 END.
                 IF T-PCT.Pct = 0 THEN DO:
                    IF RB_Option = "CP" AND
                       iNbr > 1 THEN DO:
                       cError = cError + chr(10) +
                                "Ceiling % for Limit: " + TRIM(STRING(T-PCT.Limit)) +
                                " in Line# " + TRIM(STRING(iNbr)) + " IS NIL!".
                    END.
                 END.
                 IF RB_Option = "SP" THEN DO:  /* Sliding % */
                    IF RB_MinOption = "P" AND T-PCT.Pct < dMinFlatPct THEN DO:
                       cError = cError + chr(10) +
                                 "Sliding % for Limit: " + TRIM(STRING(T-PCT.Limit)) +
                                 " in Line# " + TRIM(STRING(iNbr)) + " IS < Min Fees Pct ".
                    END.
                 END.
/*                 IF RB_Option = "SP" THEN DO:  /* Sliding % */
 *                     IF dPrv > T-PCT.Pct THEN DO:
 *                        cError = cError + chr(10) +
 *                                 "Sliding % for Limit: " + TRIM(STRING(T-PCT.Limit)) +
 *                                 " in Line# " + TRIM(STRING(iNbr)) + " IS < PREVIOUS% " +
 *                                 TRIM(STRING(dPrv,">>9.99")) + " !".
 *                     END.
 *                  END.*/
                 ASSIGN iPrv = T-PCT.Limit
                        dPrv = T-PCT.Pct
                        cLimits = cLimits + "," +
                        TRIM(STRING(T-PCT.Limit)) + ":" +
                        TRIM(STRING(T-PCT.Pct)).
             END.
             IF iPrv <> 999999999 THEN DO:
                MESSAGE "Please Create the High Limit of: 999,999,999" SKIP(1)
                        "in Order to Set the Table Upper Boundary." SKIP
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             IF dMinFee > dMaxFee AND
                dMaxFee > 0 THEN DO:
                MESSAGE "Invalid Fees Boundary!" SKIP(1)
                        "Minimum > Maximum Fees!" SKIP
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             IF RB_MinOption = "A" AND dFlatPct <> 0 AND dMinFee <> 0 AND dMinFee < dMinFlatAmt THEN DO:
                MESSAGE "Fees Flat Boundary is less then Min Fees Amount"
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             IF RB_MinOption = "A" AND dFlatPct <> 0 AND dMaxFee <> 0 AND dMaxFee < dMinFlatAmt THEN DO:
                MESSAGE "Fees Flat Boundary is less then Min Fees Amount"
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             
             IF cError <> "" THEN DO:
                MESSAGE cError SKIP(1)
                        "Please Correct Error(s) and Retry." SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             IF cLimits = "" THEN DO:
                MESSAGE "No Limit was Found!" SKIP(1)
                        "Please Add Limits or Select a Flat Option." SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             ASSIGN cLimits = SUBSTR(cLimits,2)
                    dFlatAmt = 0
                    dFlatPct = 0.
         END.
   END CASE.
   cStructure = RB_Option + "|" +
                TRIM(STRING(dFlatAmt)) + "|" +
                TRIM(STRING(dFlatPct)) + "|" +
                TRIM(STRING(dMinFee))  + "|" +
                TRIM(STRING(dMaxFee))  + "|" +
                cLimits + "|" +
                TRIM(STRING(dBankCom))  + "|" +
                TRIM(STRING(dMaxDisc))  + "|" +
                RB_MinOption + "|" +
                TRIM(STRING(dMinFlatPct))  + "|" +
                TRIM(STRING(dMinFlatAmt))  + "|".
   /* MESSAGE "Saving:" cStructure. */
   IF lNofees THEN ASSIGN cStructure = "".
   IF pTest = "" THEN
      pStructure = cStructure.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i AS INT NO-UNDO.
DEF VAR nLimits AS INT NO-UNDO.
DEF VAR cEntry AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   /* MESSAGE "Input:" pStructure. */
   LL_Cancel = no.
   IF P_CUR <> "" THEN DO:
      RUN LIB\GETCYDES.P (P_CUR,NO, OUTPUT LC_CUR).
      IF RETURN-VALUE = "ERROR" THEN ASSIGN LC_CUR = P_CUR.
      ELSE ASSIGN LC_CUR = ENTRY(2,LC_CUR).
   END.
   IF PStructure = "" THEN DO:
      ASSIGN RB_Option = "FA"
             dFlatAmt = 0
             dFlatPct = 0
             dMinFee  = 0
             dMaxFee  = 0
             dBankCom = 0
             dMaxDisc = 0
             RB_MinOption = "P"
             dMinFlatPct = 0
             dMinFlatAmt = 0.
   END.
   ELSE DO:
      IF NUM-ENTRIES(PStructure, "|") < 11 THEN RETURN "ERROR".
      ASSIGN RB_Option = ENTRY(1, PStructure, "|")
             dFlatAmt  = DECIMAL(ENTRY(2, PStructure, "|"))
             dFlatPct  = DECIMAL(ENTRY(3, PStructure, "|"))
             dMinFee   = DECIMAL(ENTRY(4, PStructure, "|"))
             dMaxFee   = DECIMAL(ENTRY(5, PStructure, "|"))
             cLimits   = ENTRY(6, PStructure, "|")
             dBankCom  = DECIMAL(ENTRY(7, PStructure, "|"))
             dMaxDisc  = DECIMAL(ENTRY(8, PStructure, "|"))
             RB_MinOption = ENTRY(9, PStructure, "|")
             dMinFlatPct = DECIMAL(ENTRY(10, PStructure, "|"))
             dMinFlatAmt = DECIMAL(ENTRY(11, PStructure, "|")) NO-ERROR.
      IF ERROR-STATUS:ERROR THEN RETURN "ERROR".
      IF LOOKUP(RB_Option,"SP,CP") = 0 THEN RETURN "".
      
      /* Create TEMP-TABLE */
      nLimits = NUM-ENTRIES(cLimits).
      DO i = 1 TO nLimits:
         cEntry = ENTRY(i, cLimits).
         CREATE T-PCT.
         ASSIGN T-PCT.Limit = INTEGER(ENTRY(1,cEntry,":"))
                T-PCT.Pct   = DECIMAL(ENTRY(2,cEntry,":")).
      END.
   END.
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

