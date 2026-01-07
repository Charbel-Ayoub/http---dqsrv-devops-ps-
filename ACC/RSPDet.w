&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-UNPAID FOR UNPAID.
DEFINE BUFFER B-UNPDET FOR UNPDET.
DEFINE NEW SHARED TEMP-TABLE T-UNPAID NO-UNDO LIKE UNPAID.
DEFINE NEW SHARED TEMP-TABLE T-UNPDET NO-UNDO LIKE UNPDET
       FIELD NDays AS INT LABEL "#Days" FORMAT ">>>,>>9"
       FIELD Ratio AS DEC DECIMALS 9 LABEL "Ratio" FORMAT ">,>>9.999999999"
       FIELD DueDate LIKE UNPAID.DueDate.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: acc\cards\RSPDet.w
  Description: Reschedule Payment
         Note: PC_Action Values
               "New"    Reschedule the Passed Payment
               "View"   View Rescheduled Payment Details.
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT  PARAMETER PC_Action AS CHAR NO-UNDO.
 DEF INPUT  PARAMETER PC_ReferCode LIKE UNPAID.ReferCode NO-UNDO.
 DEF INPUT  PARAMETER PI_SerialNo  LIKE UNPAID.SerialNo  NO-UNDO.
 DEF OUTPUT PARAMETER PC_RetRefer  LIKE UNPAID.ReferCode NO-UNDO. 
 DEF OUTPUT PARAMETER PI_RetSerial LIKE UNPAID.SerialNo  NO-UNDO. 
&ELSE
 DEF VAR PC_Action AS CHAR INIT "New" NO-UNDO.
 DEF VAR PC_ReferCode LIKE UNPAID.ReferCode NO-UNDO.
 DEF VAR PI_SerialNo  LIKE UNPAID.SerialNo  NO-UNDO.
 DEF VAR PC_RetRefer  LIKE UNPAID.ReferCode NO-UNDO. 
 DEF VAR PI_RetSerial LIKE UNPAID.SerialNo  NO-UNDO. 

 ASSIGN PC_ReferCode = "POL#"
        PI_SerialNo = 401886.

 ASSIGN PC_ReferCode = ""
        PI_SerialNo = 1.


&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LI_Work AS INT NO-UNDO.
DEF VAR LC_Work AS CHAR NO-UNDO.
DEF VAR LL_Work AS LOG NO-UNDO.
DEF VAR LD_Work AS DEC NO-UNDO.
DEF VAR LD_Date AS DATE NO-UNDO.

DEF VAR LL_Edit AS LOG NO-UNDO.
DEF VAR LL_Negative AS LOG NO-UNDO.
DEF VAR cUnpCode AS CHAR NO-UNDO.
DEF VAR cTable   AS CHAR NO-UNDO.

DEF VAR cUnpRef AS CHAR NO-UNDO.

DEF VAR cAction AS CHAR NO-UNDO.
DEF VAR cCurCode AS CHAR NO-UNDO.
DEF VAR cFrequency AS CHAR NO-UNDO.
DEF VAR dCostLC LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR dMinStpLC LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR dMinStpFC LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR dDefIntRate AS DEC NO-UNDO.
DEF VAR dDefStpRate AS DEC NO-UNDO.
DEF VAR dDefCostFC AS DEC NO-UNDO.
DEF VAR iDefSafety AS INT NO-UNDO.
DEF VAR iDays AS INT NO-UNDO.
DEF VAR iYearDays AS INT NO-UNDO.
DEF VAR dStampsFC LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR dStamps LIKE UNPDET.TotalFC NO-UNDO.

DEF VAR dTotBoosters LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR dTotInterest LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR dTotStamps LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR dTotCharges LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR dTotPayments LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR dTotCapital LIKE UNPDET.TotalFC NO-UNDO.

DEF VAR dCYRate AS DEC DECIMALS 6 NO-UNDO.
DEF VAR cLCurCode AS CHAR NO-UNDO.
DEF VAR cCCurCode AS CHAR NO-UNDO.
DEF VAR nLCurDec AS INT NO-UNDO.
DEF VAR nFCurDec AS INT NO-UNDO.

DEF VAR iDaysYear AS INT NO-UNDO.
DEF VAR nMonths AS INT NO-UNDO.
DEF VAR dTotFinal  LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR dOrgAmount LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR dOrgPaymentAmt AS DEC NO-UNDO.
DEF VAR dInterest LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR iPayments AS INT NO-UNDO.
DEF VAR LI_RoundMaxFC AS INT NO-UNDO.
DEF VAR LR_RecID AS RECID NO-UNDO.
DEF VAR LL_Error AS LOG NO-UNDO.
DEF VAR iSeqNo AS INT NO-UNDO.
DEF VAR iRate AS DEC DECIMALS 9 NO-UNDO.
DEF VAR dFinalRatio AS DEC DECIMALS 9 NO-UNDO.

DEF VAR cLinkReferCode AS CHAR NO-UNDO.

DEF STREAM R-STREAM.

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
&Scoped-define INTERNAL-TABLES T-UNPDET T-UNPAID

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW /* T-UNPDET.DetSeq */ STRING(T-UNPDET.DetSeq,">>>>9") + "- " + T-UNPAID.ReferCode + " " + TRIM(STRING(T-UNPAID.SerialNo, ">>>>>>>>9")) T-UNPAID.DueDate T-UNPDET.OrgAmtFC T-UNPDET.InterestFC T-UNPDET.OpCostFC T-UNPDET.StampsFC T-UNPDET.TotalFC T-UNPDET.Balance T-UNPDET.BoosterFC T-UNPDET.nDays T-UNPDET.Ratio /* ENTRY(INDEX("UPWC",T-UNPAID.Prm_Status) + 1, ",Unpaid,Paid,Waiting,Cancelled") */   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-UNPAID.DueDate ~
T-UNPDET.TotalFC   
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW T-UNPAID T-UNPDET
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-UNPAID
&Scoped-define SECOND-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-UNPDET
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define QUERY-STRING-MAIN-BRW FOR       EACH T-UNPDET WHERE T-UNPDET.ReferCode = PC_ReferCode                       AND T-UNPDET.SerialNo = PI_SerialNo NO-LOCK, ~
             EACH T-UNPAID WHERE T-UNPAID.ReferCode = T-UNPDET.DetReferCode                       AND T-UNPAID.SerialNo = T-UNPDET.DetSerialNo NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME} FOR       EACH T-UNPDET WHERE T-UNPDET.ReferCode = PC_ReferCode                       AND T-UNPDET.SerialNo = PI_SerialNo NO-LOCK, ~
             EACH T-UNPAID WHERE T-UNPAID.ReferCode = T-UNPDET.DetReferCode                       AND T-UNPAID.SerialNo = T-UNPDET.DetSerialNo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-UNPDET T-UNPAID
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-UNPDET
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW T-UNPAID


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cDetails LL_ApplyInterest RB_IntMode ~
LL_ChgFirstOnly LL_Round Bn_Close MAIN-BRW 
&Scoped-Define DISPLAYED-OBJECTS cPayer cDetails dAmount dDueDate RB_From ~
LL_ApplyInterest RB_IntMode dIntRate iSafety LL_Stamps dStpRate dStpMin ~
LL_Charges LL_ChgFirstOnly dCostFC dMinPayPct LL_Round LL_SetFirst ~
dFirstPayment nPayments CB_Frequency dPayment LL_Manual cReferCode cUser ~
dDate cTime cCurrency iLate dIntDate 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 dIntRate iSafety dStpRate dStpMin dCostFC dMinPayPct 
&Scoped-define List-3 RB_From LL_ApplyInterest RB_IntMode LL_Stamps ~
LL_Charges LL_Round LL_SetFirst nPayments CB_Frequency dPayment 
&Scoped-define List-4 Bn_Schedule 
&Scoped-define List-5 dBooster iNbrBooster iBoosterMonth iBoosterFrq ~
RB_ResetBoosters Bn_Boosters Bn_ResetBoosters 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-cHelp 
       MENU-ITEM m_PrintHelp    LABEL "Print Schedule".

DEFINE MENU POPUP-MENU-MAIN-BRW 
       MENU-ITEM m_PrintBrowse  LABEL "Print Payments Schedule (Ctrl-P)"
       RULE
       MENU-ITEM m_AddBooster   LABEL "Add Booster to Selected Payment"
       MENU-ITEM m_BalanceBooster LABEL "Add Balance as Booster"
       MENU-ITEM m_SubtractBooster LABEL "Subtract Booster from Selected Payment"
       MENU-ITEM m_RemoveBooster LABEL "Remove Booster from Selected Payment"
       RULE
       MENU-ITEM m_InsertPayment LABEL "Insert Payment after Selected Payment (Ins)"
       MENU-ITEM m_DeletePayment LABEL "Delete Seleted Payment (Del)".


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Boosters 
     LABEL "Apply Boosters..." 
     SIZE 20.2 BY 1.14.

DEFINE BUTTON Bn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24 TOOLTIP "Send Schedule to Excel/Browser..."
     BGCOLOR 8 .

DEFINE BUTTON Bn_ResetBoosters 
     LABEL "Remove All Boosters..." 
     SIZE 25.2 BY 1.14.

DEFINE BUTTON Bn_Schedule 
     LABEL "Compute Payments Schedule" 
     SIZE 34.6 BY 1.14.

DEFINE BUTTON Bn_Seek 
     LABEL "Exit Seeking Selected Record" 
     SIZE 63.6 BY 1.14.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "Add" 
     SIZE 5.6 BY 1.24 TOOLTIP "Add a New Payment"
     BGCOLOR 8 .

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "Delete" 
     SIZE 5.6 BY 1.24 TOOLTIP "Delete Selected Payment"
     BGCOLOR 8 .

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons\view_u":U
     IMAGE-DOWN FILE "icons\view_d":U
     IMAGE-INSENSITIVE FILE "icons\view_h":U
     LABEL "Open" 
     SIZE 5.6 BY 1.24 TOOLTIP "Load Payments Schedule..."
     BGCOLOR 8 .

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save" 
     SIZE 5.6 BY 1.24 TOOLTIP "Save Payments Schedule"
     BGCOLOR 8 .

DEFINE VARIABLE CB_Currency AS CHARACTER FORMAT "X(256)":U INITIAL "LBP" 
     LABEL "Currency" 
     VIEW-AS COMBO-BOX INNER-LINES 19
     LIST-ITEMS "01 - LEBANEASE POUND" 
     DROP-DOWN-LIST
     SIZE 29.2 BY 1
     BGCOLOR 14 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE CB_Frequency AS CHARACTER FORMAT "X(256)":U INITIAL "Monthly" 
     LABEL "Frequency" 
     VIEW-AS COMBO-BOX INNER-LINES 8
     LIST-ITEMS "Weekly","Bi-Weekly","Monthly","Quarterly","Half-Yearly","Yearly" 
     DROP-DOWN-LIST
     SIZE 20 BY 1 TOOLTIP "Frequency of Payments"
     BGCOLOR 14 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE cDetails AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 83.6 BY 2.19
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cHelp AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 64.6 BY 7.24
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE cCurrency AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 10.2 BY .62
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE cMsg AS CHARACTER FORMAT " X(256)":U INITIAL "    Saving, Please wait..." 
      VIEW-AS TEXT 
     SIZE 25.8 BY .67
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE cPayer AS CHARACTER FORMAT " X(256)":U 
     LABEL "Payer" 
     VIEW-AS FILL-IN 
     SIZE 83.6 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cReferCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "Reference" 
      VIEW-AS TEXT 
     SIZE 29 BY .67
     BGCOLOR 1 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE cTime AS CHARACTER FORMAT " X(256)":U INITIAL "99:99:99" 
     LABEL "at" 
      VIEW-AS TEXT 
     SIZE 10 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE cUser AS CHARACTER FORMAT " X(256)":U 
     LABEL "Executed by" 
      VIEW-AS TEXT 
     SIZE 16.8 BY .62
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE dAmount AS DECIMAL FORMAT "->>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Org. Amount" 
     VIEW-AS FILL-IN 
     SIZE 20 BY 1 TOOLTIP "Original Debt (Capital)"
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dBooster AS DECIMAL FORMAT "->>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Amount" 
     VIEW-AS FILL-IN 
     SIZE 20.2 BY 1 TOOLTIP "Booster Amount"
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dCostFC AS DECIMAL FORMAT ">>>,>>9.99<":U INITIAL 0 
     LABEL "Charges/USD" 
     VIEW-AS FILL-IN 
     SIZE 11.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dDate AS DATE FORMAT "99/99/9999":U 
     LABEL "on" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE dDueDate AS DATE FORMAT "99/99/9999":U 
     LABEL "Due Date" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dFirstPayment AS DATE FORMAT "99/99/9999":U 
     LABEL "1st Payment" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dIntDate AS DATE FORMAT "99/99/9999":U 
     LABEL "Interest at" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE dIntRate AS DECIMAL FORMAT ">9.99 %":U INITIAL 0 
     LABEL "Annual Rate" 
     VIEW-AS FILL-IN 
     SIZE 10 BY 1 TOOLTIP "Annual Interest Rate"
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dMinPayPct AS DECIMAL FORMAT ">9 %":U INITIAL 0 
     LABEL "Payment" 
     VIEW-AS FILL-IN 
     SIZE 6.4 BY 1 TOOLTIP "Minimum Payment as % (Capital)"
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dPayment AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Payment" 
     VIEW-AS FILL-IN 
     SIZE 20 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dStpMin AS DECIMAL FORMAT ">,>>9.99<":U INITIAL 0 
     LABEL "Min." 
     VIEW-AS FILL-IN 
     SIZE 11.2 BY 1 TOOLTIP "Minimum Stamps"
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dStpRate AS DECIMAL FORMAT ">9.99%":U INITIAL 0 
     LABEL "Rate" 
     VIEW-AS FILL-IN 
     SIZE 8.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE iBoosterFrq AS INTEGER FORMAT ">9 months":U INITIAL 0 
     LABEL "Every" 
     VIEW-AS FILL-IN 
     SIZE 20.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE iBoosterMonth AS INTEGER FORMAT "99 of a year":U INITIAL 12 
     LABEL "Month" 
     VIEW-AS FILL-IN 
     SIZE 20.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE iLate AS INTEGER FORMAT " >,>>9 days":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 12.8 BY .62 TOOLTIP "Days Late"
     BGCOLOR 12 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE iNbrBooster AS INTEGER FORMAT ">,>>9":U INITIAL 0 
     LABEL "Maximum #Boosters" 
     VIEW-AS FILL-IN 
     SIZE 8.6 BY 1 TOOLTIP "... to Add"
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE iRound AS INTEGER FORMAT ">>,>>9":U INITIAL 0 
     LABEL "to" 
     VIEW-AS FILL-IN 
     SIZE 11.2 BY 1 TOOLTIP "Round Up to"
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE iSafety AS INTEGER FORMAT ">9 days":U INITIAL 0 
     LABEL "Safety" 
     VIEW-AS FILL-IN 
     SIZE 10 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE nPayments AS INTEGER FORMAT ">,>>9":U INITIAL 0 
     LABEL "#Payments" 
     VIEW-AS FILL-IN 
     SIZE 7.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE RB_Booster AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "None", "1",
"Manually", "2",
"Every #Months", "3",
"At Specific Month", "4"
     SIZE 21.2 BY 3.1 TOOLTIP "Check [  ] Edit Schedule to define Boosters"
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE RB_From AS CHARACTER INITIAL "D" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Due Date", "D",
"Today", "T"
     SIZE 14.4 BY 1.57 TOOLTIP "Compute Interest from..."
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE RB_IntMode AS CHARACTER INITIAL "D" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Daily", "D",
"Simple", "S"
     SIZE 11.2 BY 2.05
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE RB_ResetBoosters AS CHARACTER INITIAL "R" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Replacing Existing Boosters", "R",
"Adding to already Existing Boosters", "A"
     SIZE 37.4 BY 1.81
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-147
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 92.4 BY 4.

DEFINE RECTANGLE RECT-148
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 37.6 BY 8.81.

DEFINE RECTANGLE RECT-150
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 65.6 BY 4.

DEFINE RECTANGLE RECT-151
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.6 BY 2.86.

DEFINE RECTANGLE RECT-154
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 65.6 BY 5.14.

DEFINE RECTANGLE RECT-155
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 55.2 BY 2.48.

DEFINE RECTANGLE RECT-156
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 37.6 BY 3.29.

DEFINE RECTANGLE RECT-157
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 39 BY 2.86.

DEFINE RECTANGLE RECT-158
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 28 BY 2.86.

DEFINE RECTANGLE RECT-159
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 55.2 BY 6.86.

DEFINE RECTANGLE RECT-160
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 65.6 BY 1.71.

DEFINE VARIABLE LL_AddPayments AS LOGICAL INITIAL no 
     LABEL "Add Payments if Required" 
     VIEW-AS TOGGLE-BOX
     SIZE 28.8 BY .62
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LL_ApplyInterest AS LOGICAL INITIAL yes 
     LABEL "Apply Interest" 
     VIEW-AS TOGGLE-BOX
     SIZE 17.4 BY .67 NO-UNDO.

DEFINE VARIABLE LL_Charges AS LOGICAL INITIAL yes 
     LABEL "with Charges" 
     VIEW-AS TOGGLE-BOX
     SIZE 16.8 BY .67 TOOLTIP "Apply Charges?" NO-UNDO.

DEFINE VARIABLE LL_ChgFirstOnly AS LOGICAL INITIAL yes 
     LABEL "First Payment Only" 
     VIEW-AS TOGGLE-BOX
     SIZE 21.6 BY .67 NO-UNDO.

DEFINE VARIABLE LL_Manual AS LOGICAL INITIAL no 
     LABEL "Edit Schedule" 
     VIEW-AS TOGGLE-BOX
     SIZE 17.6 BY .62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LL_Round AS LOGICAL INITIAL no 
     LABEL "Round Payments Up  ..." 
     VIEW-AS TOGGLE-BOX
     SIZE 26.6 BY .95
     FONT 4 NO-UNDO.

DEFINE VARIABLE LL_RoundFinal AS LOGICAL INITIAL no 
     LABEL "including Final Payment (if Different)" 
     VIEW-AS TOGGLE-BOX
     SIZE 38 BY .67 NO-UNDO.

DEFINE VARIABLE LL_SetFirst AS LOGICAL INITIAL yes 
     LABEL "Find First Payment Date" 
     VIEW-AS TOGGLE-BOX
     SIZE 26.6 BY .67 NO-UNDO.

DEFINE VARIABLE LL_Stamps AS LOGICAL INITIAL yes 
     LABEL "with Stamps" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.8 BY .67 TOOLTIP "Apply Stamps?" NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-UNPDET, 
      T-UNPAID SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _FREEFORM
  QUERY MAIN-BRW NO-LOCK DISPLAY
      /* T-UNPDET.DetSeq COLUMN-LABEL " Seq#" */
      STRING(T-UNPDET.DetSeq,">>>>9") + "- " + T-UNPAID.ReferCode +  " "  + TRIM(STRING(T-UNPAID.SerialNo, ">>>>>>>>9")) 
            COLUMN-LABEL "  Reference" FORMAT "X(21)"
      T-UNPAID.DueDate COLUMN-LABEL " Due  date"
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      T-UNPDET.OrgAmtFC COLUMN-LABEL " Capital! Amount" FORMAT "->,>>>,>>>,>>9.99<"
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      T-UNPDET.InterestFC COLUMN-LABEL " Interest!Due" FORMAT "->,>>>,>>>,>>9.99<"
            LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      T-UNPDET.OpCostFC COLUMN-LABEL "!Charges" FORMAT ">>>,>>>,>>9.99<"
            LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
      T-UNPDET.StampsFC COLUMN-LABEL "!Stamps" FORMAT ">>>,>>>,>>9.99<" 
            LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
      T-UNPDET.TotalFC COLUMN-LABEL " Payment! Amount" FORMAT "->,>>>,>>>,>>9.99<"
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      T-UNPDET.Balance COLUMN-LABEL "Remaining!Balance" FORMAT "->,>>>,>>>,>>9.99<"
      T-UNPDET.BoosterFC COLUMN-LABEL " Booster! Amount" FORMAT "->,>>>,>>>,>>9.99<"
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 1
      T-UNPDET.nDays COLUMN-LABEL " #Days" FORMAT ">,>>>,>>9"
      T-UNPDET.Ratio COLUMN-LABEL " (R)" FORMAT ">>,>>9.999999999"
      /*
      ENTRY(INDEX("UPWC",T-UNPAID.Prm_Status) + 1, ",Unpaid,Paid,Waiting,Cancelled")
            COLUMN-LABEL " Status" FORMAT "X(13)"
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15 COLUMN-FONT 4
      */
ENABLE
      T-UNPAID.DueDate
      T-UNPDET.TotalFC
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 157.6 BY 10.24
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     cMsg AT ROW 15.81 COL 111.2 COLON-ALIGNED NO-LABEL
     cPayer AT ROW 1.24 COL 7.6 COLON-ALIGNED
     CB_Currency AT ROW 1.38 COL 105.8 COLON-ALIGNED
     cDetails AT ROW 2.29 COL 9.6 NO-LABEL
     dAmount AT ROW 5.48 COL 16.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     dDueDate AT ROW 6.62 COL 16.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     RB_From AT ROW 5.38 COL 40.2 NO-LABEL
     LL_ApplyInterest AT ROW 4.71 COL 56.2
     RB_IntMode AT ROW 5.57 COL 57.4 NO-LABEL
     dIntRate AT ROW 5.52 COL 81.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     iSafety AT ROW 6.62 COL 81.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LL_Stamps AT ROW 4.71 COL 94.8
     dStpRate AT ROW 5.52 COL 99.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     dStpMin AT ROW 6.62 COL 99.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LL_Charges AT ROW 4.71 COL 114.8
     LL_ChgFirstOnly AT ROW 5.52 COL 118.8
     dCostFC AT ROW 6.62 COL 127.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     dMinPayPct AT ROW 5.52 COL 149.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LL_Round AT ROW 7.95 COL 40.8
     iRound AT ROW 7.91 COL 65.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LL_RoundFinal AT ROW 9 COL 44.6
     LL_SetFirst AT ROW 8.57 COL 3
     dFirstPayment AT ROW 9.29 COL 16.4 COLON-ALIGNED
     nPayments AT ROW 10.38 COL 16.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     CB_Frequency AT ROW 11.48 COL 16.4 COLON-ALIGNED
     dPayment AT ROW 12.62 COL 16.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     RB_Booster AT ROW 10.57 COL 40.6 NO-LABEL
     dBooster AT ROW 10.29 COL 71 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     iNbrBooster AT ROW 11.33 COL 82.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     iBoosterMonth AT ROW 12.62 COL 71 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     iBoosterFrq AT ROW 12.62 COL 71 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     RB_ResetBoosters AT ROW 13.71 COL 43.8 NO-LABEL
     Bn_Boosters AT ROW 15.71 COL 73
     LL_Manual AT ROW 13.86 COL 3
     LL_AddPayments AT ROW 14.76 COL 7
     Bn_Schedule AT ROW 15.62 COL 3
     B_Add AT ROW 15.52 COL 100.2
     B_Open AT ROW 15.52 COL 94.2
     B_Delete AT ROW 15.52 COL 105.8
     B_Save AT ROW 15.52 COL 141
     Bn_Print AT ROW 15.52 COL 147
     Bn_Close AT ROW 15.52 COL 152.8
     Bn_ResetBoosters AT ROW 15.71 COL 40.8
     MAIN-BRW AT ROW 17.1 COL 1.6
     Bn_Seek AT ROW 1.38 COL 94.6
     cHelp AT ROW 7.95 COL 94.6 NO-LABEL
     cReferCode AT ROW 2.91 COL 105.8 COLON-ALIGNED
     cUser AT ROW 3.62 COL 105.8 COLON-ALIGNED
     dDate AT ROW 3.62 COL 127.2 COLON-ALIGNED
     cTime AT ROW 3.62 COL 146.2 COLON-ALIGNED
     cCurrency AT ROW 4.67 COL 16.4 COLON-ALIGNED NO-LABEL
     iLate AT ROW 7.05 COL 38.8 COLON-ALIGNED NO-LABEL
     dIntDate AT ROW 7.76 COL 16.4 COLON-ALIGNED
     RECT-147 AT ROW 1.1 COL 1.6
     RECT-148 AT ROW 5 COL 1.6
     RECT-150 AT ROW 1.1 COL 93.6
     RECT-151 AT ROW 5 COL 38.8
     RECT-154 AT ROW 2.71 COL 93.6
     RECT-155 AT ROW 7.76 COL 38.8
     RECT-156 AT ROW 13.71 COL 1.6
     RECT-157 AT ROW 5 COL 55
     RECT-158 AT ROW 5 COL 113.4
     RECT-159 AT ROW 10.14 COL 38.8
     RECT-160 AT ROW 15.29 COL 93.6
     " Booster" VIEW-AS TEXT
          SIZE 8.6 BY .62 AT ROW 9.86 COL 40.2
     " Interest from" VIEW-AS TEXT
          SIZE 13.6 BY .62 AT ROW 4.71 COL 40.2
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE .

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     " Minimum" VIEW-AS TEXT
          SIZE 9.6 BY .62 AT ROW 4.71 COL 141.8
     SPACE(8.39) SKIP(22.14)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Rescheduled Payment Details...".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-UNPAID B "?" ? ims UNPAID
      TABLE: B-UNPDET B "?" ? ims UNPDET
      TABLE: T-UNPAID T "NEW SHARED" NO-UNDO ims UNPAID
      TABLE: T-UNPDET T "NEW SHARED" NO-UNDO ims UNPDET
      ADDITIONAL-FIELDS:
          FIELD NDays AS INT LABEL "#Days" FORMAT ">>>,>>9"
          FIELD Ratio AS DEC DECIMALS 9 LABEL "Ratio" FORMAT ">,>>9.999999999"
          FIELD DueDate LIKE UNPAID.DueDate
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
   Custom                                                               */
/* BROWSE-TAB MAIN-BRW Bn_ResetBoosters MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Boosters IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
ASSIGN 
       Bn_Boosters:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_ResetBoosters IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
ASSIGN 
       Bn_ResetBoosters:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Schedule IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR BUTTON Bn_Seek IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR COMBO-BOX CB_Currency IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       CB_Currency:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR COMBO-BOX CB_Frequency IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN cCurrency IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       cDetails:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR EDITOR cHelp IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cHelp:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       cHelp:POPUP-MENU IN FRAME MAIN-FRAME       = MENU POPUP-MENU-cHelp:HANDLE
       cHelp:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cMsg IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cMsg:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cPayer IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cReferCode IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cTime IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cUser IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN dAmount IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN dBooster IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       dBooster:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN dCostFC IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN dDate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN dDueDate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN dFirstPayment IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN dIntDate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN dIntRate IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN dMinPayPct IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN dPayment IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN dStpMin IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN dStpRate IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN iBoosterFrq IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       iBoosterFrq:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN iBoosterMonth IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       iBoosterMonth:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN iLate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN iNbrBooster IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       iNbrBooster:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN iRound IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       iRound:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN iSafety IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_AddPayments IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_AddPayments:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_ApplyInterest IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Charges IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Manual IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_Round IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_RoundFinal IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_RoundFinal:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_SetFirst IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Stamps IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       MAIN-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-MAIN-BRW:HANDLE
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 6.

/* SETTINGS FOR FILL-IN nPayments IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR RADIO-SET RB_Booster IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR RADIO-SET RB_From IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR RADIO-SET RB_IntMode IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR RADIO-SET RB_ResetBoosters IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       RB_ResetBoosters:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-147 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-148 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-150 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-151 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-154 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-155 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-156 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-157 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-158 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-159 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-160 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR
      EACH T-UNPDET WHERE T-UNPDET.ReferCode = PC_ReferCode
                      AND T-UNPDET.SerialNo = PI_SerialNo NO-LOCK,
      EACH T-UNPAID WHERE T-UNPAID.ReferCode = T-UNPDET.DetReferCode
                      AND T-UNPAID.SerialNo = T-UNPDET.DetSerialNo NO-LOCK.
     _END_FREEFORM
     _Options          = "NO-LOCK"
     _Where[1]         = "UNPDET.ReferCode = PC_ReferCode
 AND UNPDET.SerialNo = PI_SerialNo"
     _JoinCode[2]      = "UNPAID.ReferCode = UNPDET.DetReferCode
  AND UNPAID.SerialNo = UNPDET.DetSerialNo"
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Rescheduled Payment Details... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Rescheduled Payment Details... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Boosters
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Boosters MAIN-FRAME
ON CHOOSE OF Bn_Boosters IN FRAME MAIN-FRAME /* Apply Boosters... */
DO:
   IF NOT AVAILABLE T-UNPDET THEN RETURN.
   IF LL_Manual THEN DO WITH FRAME MAIN-FRAME:
      IF dBooster = 0 AND
         RB_Booster > "2" THEN DO:
         RUN ErrMsg ("A Zero Booster will have no Effect whatsoever," + chr(10) + 
                     "Please define the Booster Payment First!").
         RETURN.
      END.
      RUN ApplyBoosters.
   END.
   ELSE DO:
      RUN ErrMsg ("This Option is Available when Editing the Schedule Only!").
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN PrintSchedule.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ResetBoosters
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ResetBoosters MAIN-FRAME
ON CHOOSE OF Bn_ResetBoosters IN FRAME MAIN-FRAME /* Remove All Boosters... */
DO:
   RUN ResetBoostersToZero.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Schedule
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Schedule MAIN-FRAME
ON CHOOSE OF Bn_Schedule IN FRAME MAIN-FRAME /* Compute Payments Schedule */
DO:
   RUN ValidateData.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN SchedulePayments.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.

   ASSIGN B_Save:SENSITIVE = NOT LL_Error
          Bn_Print:SENSITIVE = NOT LL_Error
          LL_Manual:SENSITIVE = (cAction <> "View").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Seek
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Seek MAIN-FRAME
ON CHOOSE OF Bn_Seek IN FRAME MAIN-FRAME /* Exit Seeking Selected Record */
DO:
   IF PC_Action = "View" THEN DO:
      ASSIGN PC_RetRefer  = T-UNPDET.DetReferCode
             PI_RetSerial = T-UNPDET.DetSerialNo.
   END.
   APPLY "CHOOSE" TO Bn_Close.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-FRAME
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   RUN AddPayment.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-FRAME
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   RUN DeletePayment.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open MAIN-FRAME
ON CHOOSE OF B_Open IN FRAME MAIN-FRAME /* Open */
DO:
   RUN LoadSchedule.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-FRAME
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN SaveSchedule.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Currency
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Currency MAIN-FRAME
ON VALUE-CHANGED OF CB_Currency IN FRAME MAIN-FRAME /* Currency */
DO:
   ASSIGN CB_Currency.
   ASSIGN cCurCode = SUBSTR(CB_Currency:SCREEN-VALUE,1,2).
   FIND CURRENCY WHERE CURRENCY.Cur_Code = cCurCode NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN RETURN NO-APPLY.
   ASSIGN cCurrency = CURRENCY.Cur_Short
          nFCurDec  = CURRENCY.Nbr_Dec
          dCostFC:LABEL = "/" + cCurrency
          T-UNPDET.TotalFC:READ-ONLY IN BROWSE MAIN-BRW = yes
          T-UNPAID.DueDate:READ-ONLY IN BROWSE MAIN-BRW = yes
          T-UNPDET.OrgAmtFC:LABEL IN BROWSE MAIN-BRW = " Capital!Amount /" + cCurrency
          T-UNPDET.TotalFC:LABEL IN BROWSE MAIN-BRW = " Payment!Amount /" + cCurrency
          T-UNPDET.BoosterFC:LABEL IN BROWSE MAIN-BRW = " Booster!Amount /" + cCurrency.
   RUN lib\GetCYRat.p (dDate, cCurCode, OUTPUT dCYRate).
    IF RETURN-VALUE <> "" THEN DO:
       RUN ErrMsg ("C/Y Rate (" + cCurrency + ")is not Updated!").
    END.
   RUN SetCYValues.
    IF RETURN-VALUE <> "" THEN DO:
       RUN ErrMsg ("C/Y " + cCurrency + " has no Interest Rate!").
    END.
   {insur\GetRound.i cCurCode LI_RoundMaxFC}
   DISPLAY cCurrency 
           dIntRate WHEN LL_ApplyInterest
           dStpMin  WHEN LL_Stamps
           dCostFC  WHEN LL_Charges
     WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dAmount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dAmount MAIN-FRAME
ON LEAVE OF dAmount IN FRAME MAIN-FRAME /* Org. Amount */
DO:
   ASSIGN dAmount
          LL_Negative = (dAmount < 0)
          iDaysYear = (IF LL_Negative THEN iYearDays ELSE 365).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dBooster
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dBooster MAIN-FRAME
ON LEAVE OF dBooster IN FRAME MAIN-FRAME /* Amount */
DO:
   ASSIGN dBooster.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dDueDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dDueDate MAIN-FRAME
ON LEAVE OF dDueDate IN FRAME MAIN-FRAME /* Due Date */
DO:
   ASSIGN dDueDate NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      RUN ErrMSg ("Invalid Date, Please Retry").
      RETURN NO-APPLY.
   END.
   dIntDate = dDueDate.
   DISPLAY dIntDate WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dFirstPayment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dFirstPayment MAIN-FRAME
ON LEAVE OF dFirstPayment IN FRAME MAIN-FRAME /* 1st Payment */
DO:
   ASSIGN dFirstPayment NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date:" dFirstPayment:SCREEN-VALUE SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      dFirstPayment = ?.
      RETURN NO-APPLY.
   END.
   IF dFirstPayment = ? OR
      dFirstPayment = TODAY THEN DO:
      ASSIGN LL_SetFirst = yes
             LL_SetFirst:SCREEN-VALUE = "yes"
             dFirstPayment:SENSITIVE = no
             dFirstPayment:SCREEN-VALUE = ?.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dPayment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dPayment MAIN-FRAME
ON LEAVE OF dPayment IN FRAME MAIN-FRAME /* Payment */
DO:
   ASSIGN dPayment.
   IF dPayment <> 0 THEN DO:
      ASSIGN nPayments = 0
             nPayments:SCREEN-VALUE = ""
             nPayments:SENSITIVE = no
             nPayments:BGCOLOR = 14.
      
IF dPayment < 0 THEN DO:
         LL_Round = no.
         APPLY "VALUE-CHANGED" TO LL_Round.
         LL_Round:SENSITIVE = no.
      END.
      ELSE DO:
         APPLY "VALUE-CHANGED" TO LL_Round.
      END.
   END.
   ELSE DO:
      ASSIGN nPayments:SENSITIVE = yes
             nPayments:BGCOLOR = 15
             LL_Round:SENSITIVE = yes.
      APPLY "VALUE-CHANGED" TO LL_Round.
      APPLY "ENTRY" TO nPayments.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iBoosterFrq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iBoosterFrq MAIN-FRAME
ON LEAVE OF iBoosterFrq IN FRAME MAIN-FRAME /* Every */
DO:
   ASSIGN iBoosterFrq.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iBoosterMonth
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iBoosterMonth MAIN-FRAME
ON LEAVE OF iBoosterMonth IN FRAME MAIN-FRAME /* Month */
DO:
   ASSIGN iBoosterMonth.
   IF iBoosterMonth < 1 OR
      iBoosterMonth > 12 THEN DO:
      RUN ErrMsg ("Invalid Month of Year!").
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iNbrBooster
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iNbrBooster MAIN-FRAME
ON LEAVE OF iNbrBooster IN FRAME MAIN-FRAME /* Maximum #Boosters */
DO:
   ASSIGN iNbrBooster.
   IF iNbrBooster = 1 THEN DO:
      RUN ErrMsg ("You may add a Booster Once, by Entering a Booster" + chr(10) +
                  "Amount on a Specific Payment." + chr(10) + chr(10) +
                  "This option is used for reccuring Boosters." + chr(10) + chr(10) +
                  "Enter 0 for As many Boosters till the end of the Period, or" + chr(10) +
                  "Enter the Maximum Nbr of Boosters to Add.").
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iRound
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iRound MAIN-FRAME
ON LEAVE OF iRound IN FRAME MAIN-FRAME /* to */
DO:
   ASSIGN iRound.
   IF iRound = 0 THEN DO:
      ASSIGN LL_Round = no
             LL_Round:SCREEN-VALUE = "no".
      APPLY "VALUE-CHANGED" TO LL_Round.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iSafety
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iSafety MAIN-FRAME
ON LEAVE OF iSafety IN FRAME MAIN-FRAME /* Safety */
DO:
   ASSIGN iSafety.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_AddPayments
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AddPayments MAIN-FRAME
ON VALUE-CHANGED OF LL_AddPayments IN FRAME MAIN-FRAME /* Add Payments if Required */
DO:
   ASSIGN LL_AddPayments.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ApplyInterest
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ApplyInterest MAIN-FRAME
ON VALUE-CHANGED OF LL_ApplyInterest IN FRAME MAIN-FRAME /* Apply Interest */
DO:
   ASSIGN LL_ApplyInterest.
   IF NOT LL_ApplyInterest THEN DO:
      ASSIGN dIntRate = 0
             dIntRate:SENSITIVE = no
             iSafety = 0
             iSafety:SENSITIVE = no
             RB_IntMode:VISIBLE = no.
      IF PC_ReferCode <> "" THEN DO:
         ASSIGN RB_From = (IF iLate = 0 THEN "D" ELSE "T")
                RB_From:SCREEN-VALUE = RB_From.
      END.
      APPLY "VALUE-CHANGED" TO RB_From.
      RB_From:SENSITIVE = no.
   END.
   ELSE DO:
      ASSIGN dIntRate = dDefIntRate
             dIntRate:SENSITIVE = LL_Edit
             iSafety = iDefSafety
             iSafety:SENSITIVE  = LL_Edit
             RB_From:SENSITIVE = yes
             RB_IntMode:VISIBLE = yes.
   END.
   DISPLAY RB_From dIntRate iSafety WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Charges
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Charges MAIN-FRAME
ON VALUE-CHANGED OF LL_Charges IN FRAME MAIN-FRAME /* with Charges */
DO:
   ASSIGN LL_Charges.
   IF LL_Charges THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN dCostFC = dDefCostFC.
      DISPLAY dCostFC LL_ChgFirstOnly.
      IF LL_Edit THEN
         ENABLE LL_ChgFirstOnly dCostFC.
      APPLY "VALUE-CHANGED" TO LL_ChgFirstOnly.
   END.
   ELSE DO:
      ASSIGN dCostFC = 0.
      DISPLAY dCostFC WITH FRAME MAIN-FRAME.
      DISABLE dCostFC LL_ChgFirstOnly WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ChgFirstOnly
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ChgFirstOnly MAIN-FRAME
ON VALUE-CHANGED OF LL_ChgFirstOnly IN FRAME MAIN-FRAME /* First Payment Only */
DO:
   ASSIGN LL_ChgFirstOnly.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Manual
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Manual MAIN-FRAME
ON VALUE-CHANGED OF LL_Manual IN FRAME MAIN-FRAME /* Edit Schedule */
DO:
   ASSIGN LL_Manual
          B_Save:SENSITIVE = no.
   IF LL_Manual THEN DO:
      ASSIGN T-UNPDET.TotalFC:READ-ONLY IN BROWSE MAIN-BRW = no
             T-UNPDET.TotalFC:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 0
             T-UNPDET.TotalFC:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 14
             T-UNPAID.DueDate:READ-ONLY IN BROWSE MAIN-BRW = no
             T-UNPAID.DueDate:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 0
             T-UNPAID.DueDate:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 14
             RB_Booster:TOOLTIP = "Select Booster Mode"
             RB_Booster:SENSITIVE = yes
             LL_AddPayments:VISIBLE = yes
             Bn_Schedule:LABEL = "Compute Payments Schedule"
             LL_Round = no
             LL_Round:SCREEN-VALUE = "no"
             iRound = 0.
      APPLY "VALUE-CHANGED" TO LL_Round.
      DISABLE dPayment dFirstPayment nPayments LL_SetFirst
              RB_From CB_Frequency LL_Round
         WITH FRAME MAIN-FRAME.             
      ENABLE B_Add 
             B_Delete WHEN AVAILABLE T-UNPDET
             LL_AddPayments
             WITH FRAME MAIN-FRAME.
      Bn_Schedule:SENSITIVE = (AVAILABLE T-UNPDET).
   END.
   ELSE DO:
      ASSIGN T-UNPDET.TotalFC:READ-ONLY IN BROWSE MAIN-BRW = yes
             T-UNPDET.TotalFC:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-UNPDET.TotalFC:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-UNPAID.DueDate:READ-ONLY IN BROWSE MAIN-BRW = yes
             T-UNPAID.DueDate:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-UNPAID.DueDate:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15
             RB_Booster:TOOLTIP = "Check [  ] Edit Schedule to define Boosters"
             Bn_Schedule:LABEL = "Create Payments Schedule"
             LL_AddPayments:VISIBLE = no
             RB_Booster = "1"
             RB_Booster:SCREEN-VALUE = "1".
      APPLY "VALUE-CHANGED" TO RB_Booster.
      ENABLE dPayment  WHEN nPayments:BGCOLOR = 14
             nPayments WHEN dPayment:BGCOLOR  = 14
             dFirstPayment WHEN NOT LL_SetFirst
             LL_SetFirst
             RB_From   WHEN LL_ApplyInterest
             LL_Round
             CB_Frequency 
             Bn_Schedule
         WITH FRAME MAIN-FRAME.
      DISABLE B_Add B_Delete RB_Booster WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Round
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Round MAIN-FRAME
ON VALUE-CHANGED OF LL_Round IN FRAME MAIN-FRAME /* Round Payments Up  ... */
DO:
   ASSIGN LL_Round.
   IF LL_Round THEN DO:
      iRound = 1.
      IF dPayment <> 0 THEN
         ASSIGN LL_RoundFinal:LABEL = "Final Payment Only"
                LL_RoundFinal = yes
                LL_RoundFinal:SENSITIVE = no.
      ELSE
         ASSIGN LL_RoundFinal:LABEL = "Including Final Payment (if Different)"
                LL_RoundFinal= NOT LL_Negative
                LL_RoundFinal:SENSITIVE = NOT LL_Negative.
      DISPLAY iRound LL_RoundFinal WITH FRAME MAIN-FRAME.
      ENABLE  iRound WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO iRound.
   END.
   ELSE DO:
      ASSIGN iRound = 0
             LL_RoundFinal = no.
      HIDE iRound LL_RoundFinal IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_RoundFinal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_RoundFinal MAIN-FRAME
ON VALUE-CHANGED OF LL_RoundFinal IN FRAME MAIN-FRAME /* including Final Payment (if Different) */
DO:
   ASSIGN LL_RoundFinal.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_SetFirst
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SetFirst MAIN-FRAME
ON VALUE-CHANGED OF LL_SetFirst IN FRAME MAIN-FRAME /* Find First Payment Date */
DO:
   ASSIGN LL_SetFirst.
   IF LL_SetFirst THEN DO:
      ASSIGN dFirstPayment = ?
             dFirstPayment:SCREEN-VALUE = ?
             dFirstPayment:SENSITIVE = no.
   END.
   ELSE DO:
      dFirstPayment:SENSITIVE = yes.
      APPLY "ENTRY" TO dFirstPayment.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Stamps
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Stamps MAIN-FRAME
ON VALUE-CHANGED OF LL_Stamps IN FRAME MAIN-FRAME /* with Stamps */
DO:
   ASSIGN LL_Stamps.
   IF LL_Stamps THEN DO:
      ASSIGN dStpMin = dMinStpFC
             dStpRate = dDefStpRate
             dStpMin:SENSITIVE = LL_Edit
             dStpRate:SENSITIVE = LL_Edit.
             
   END.
   ELSE DO:
      ASSIGN dStpMin = 0
             dStpRate = 0
             dStpMin:SENSITIVE = no
             dStpRate:SENSITIVE = no.
   END.
   DISPLAY dStpMin dStpRate WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE THEN APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  /* APPLY "VALUE-CHANGED" TO SELF.*/
  {\DQPROG\INCL\TM-FIXAVC.I}.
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
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF Bn_Seek:SENSITIVE THEN
      APPLY "CHOOSE" TO Bn_Seek.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-UNPDET THEN DO:
      ASSIGN Bn_Seek:SENSITIVE = (PC_Action = "View")
             Bn_Schedule:SENSITIVE = (PC_Action <> "View")
             B_Open:SENSITIVE = (PC_ReferCode = "")
             Bn_Print:SENSITIVE = yes
             LR_RecID = RECID(T-UNPDET)
             iSeqNo = T-UNPDET.DetSeq.
      IF LL_Manual THEN DO:
         ASSIGN LL_Work = (T-UNPDET.DetSeq = 1)
                T-UNPAID.DueDate:READ-ONLY IN BROWSE MAIN-BRW = LL_Work
                T-UNPDET.TotalFC:READ-ONLY IN BROWSE MAIN-BRW = LL_Work OR (T-UNPDET.BoosterFC <> 0)
                B_Add:SENSITIVE = NOT LL_Work
                B_Delete:SENSITIVE = NOT LL_Work.
      END.
      ELSE DO:
         ASSIGN B_Add:SENSITIVE = no
                B_Delete:SENSITIVE = no.
      END.
         
   END.
   ELSE DO:
      ASSIGN Bn_Seek:SENSITIVE = no
             B_Add:SENSITIVE = no
             B_Open:SENSITIVE = (PC_ReferCode = "")
             B_Delete:SENSITIVE = no
             Bn_Print:SENSITIVE = no
             Bn_Schedule:SENSITIVE = (cAction <> "View") AND NOT LL_Manual
             B_Save:SENSITIVE = no
             LR_RecID = ?
             iSeqNo = 0.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_AddBooster
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_AddBooster MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_AddBooster /* Add Booster to Selected Payment */
DO:
   IF cAction = "View" OR NOT AVAILABLE T-UNPDET THEN RETURN.
   IF LL_Manual THEN DO WITH FRAME MAIN-FRAME:
      IF dBooster = 0 THEN DO:
         RUN ErrMsg ("Well, Defining the Booster Amount would be extremely Helpful!").
         RETURN.
      END.
      IF (dBooster > 0 AND LL_Negative) OR
         (dBooster < 0 AND NOT LL_Negative) THEN DO:
         RUN ErrMsg ("Booster must have the Sign as the Capital!").
         APPLY "ENTRY" TO dBooster.
         RETURN "ERROR".
      END.
      FIND CURRENT T-UNPDET EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE T-UNPDET THEN DO:
           ASSIGN T-UNPDET.BoosterFC = T-UNPDET.BoosterFC + dBooster
                  T-UNPDET.TotalFC = T-UNPDET.TotalFC + dBooster.
           FIND CURRENT T-UNPDET NO-LOCK NO-ERROR.
      END.
      MAIN-BRW:REFRESH().
   END.
   ELSE DO:
      RUN ErrMsg ("This Option is Available when Editing the Schedule Only!").
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_BalanceBooster
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_BalanceBooster MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_BalanceBooster /* Add Balance as Booster */
DO:
   DEF VAR LR_Repos AS RECID NO-UNDO.
   
   IF cAction = "View" OR NOT AVAILABLE T-UNPDET THEN RETURN.
   IF LL_Manual THEN DO WITH FRAME MAIN-FRAME:
      IF T-UNPDET.Balance = 0 THEN DO:
         RUN ErrMsg ("Balance After Selected Payment is NIL!").
         RETURN.
      END.
      LL_Work = no.
      MESSAGE "This will Make the Selected Payment as the Final Payment of" SKIP
              "the Schedule, with a Booster Equal to the Displayed Balance." SKIP(1)
              "                Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Making Payment as Final..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
      FIND CURRENT T-UNPDET EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE T-UNPDET THEN DO:
         RUN ErrMSg("Could Not Find Payment Record!").
         RETURN NO-APPLY.
      END.
      ASSIGN T-UNPDET.BoosterFC = T-UNPDET.BoosterFC + T-UNPDET.Balance
             T-UNPDET.TotalFC = T-UNPDET.TotalFC + T-UNPDET.Balance
             LR_Repos = RECID(T-UNPDET).
      FIND CURRENT T-UNPDET NO-LOCK NO-ERROR.
      RUN SchedulePayments.
      IF RETURN-VALUE <> "" THEN RETURN "ERROR".
      ASSIGN B_Save:SENSITIVE = NOT LL_Error
             Bn_Print:SENSITIVE = NOT LL_Error
             LL_Manual:SENSITIVE = (cAction <> "View").
      REPOSITION MAIN-BRW TO RECID LR_Repos NO-ERROR.
      DISPLAY T-UNPDET.BoosterFC WITH BROWSE MAIN-BRW.
   END.
   ELSE DO:
      RUN ErrMsg ("This Option is Available when Editing the Schedule Only!").
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_DeletePayment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_DeletePayment MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_DeletePayment /* Delete Seleted Payment (Del) */
DO:
   IF B_Delete:SENSITIVE IN FRAME MAIN-FRAME THEN 
      APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_InsertPayment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_InsertPayment MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_InsertPayment /* Insert Payment after Selected Payment (Ins) */
DO:
   IF B_Add:SENSITIVE  IN FRAME MAIN-FRAME THEN 
      APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_PrintBrowse
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_PrintBrowse MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_PrintBrowse /* Print Payments Schedule (Ctrl-P) */
DO:
   RUN PrintHelp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_PrintHelp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_PrintHelp MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_PrintHelp /* Print Schedule */
DO:
   RUN PrintHelp.
   APPLY "LEAVE" TO cHelp IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_RemoveBooster
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_RemoveBooster MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_RemoveBooster /* Remove Booster from Selected Payment */
DO:
   IF cAction = "View" OR NOT AVAILABLE T-UNPDET THEN RETURN.
   IF LL_Manual THEN DO WITH FRAME MAIN-FRAME:
      IF T-UNPDET.BoosterFC = 0 THEN DO:
         RUN ErrMsg ("Selected Payment Booster have No Booster to Remove!").
         RETURN.
      END.
      FIND CURRENT T-UNPDET EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE T-UNPDET THEN DO:
         IF ABSOLUTE(T-UNPDET.TotalFC) >= ABSOLUTE(T-UNPDET.BoosterFC) THEN
            T-UNPDET.TotalFC = T-UNPDET.TotalFC - T-UNPDET.BoosterFC.
         ASSIGN T-UNPDET.BoosterFC = 0.
         FIND CURRENT T-UNPDET NO-LOCK NO-ERROR.
      END.
      MAIN-BRW:REFRESH().
   END.
   ELSE DO:
      RUN ErrMsg ("This Option is Available when Editing the Schedule Only!").
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_SubtractBooster
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_SubtractBooster MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_SubtractBooster /* Subtract Booster from Selected Payment */
DO:
   IF cAction = "View" OR NOT AVAILABLE T-UNPDET THEN RETURN.
   IF LL_Manual THEN DO WITH FRAME MAIN-FRAME:
      IF dBooster = 0 THEN DO:
         RUN ErrMsg ("Well, Defining the Booster Amount would be extremely Helpful!").
         RETURN.
      END.
      IF (dBooster > 0 AND LL_Negative) OR
         (dBooster < 0 AND NOT LL_Negative) THEN DO:
         RUN ErrMsg ("Booster must have the Sign as the Capital!").
         APPLY "ENTRY" TO dBooster.
         RETURN "ERROR".
      END.
      IF ABSOLUTE(T-UNPDET.BoosterFC) < ABSOLUTE(dBooster) THEN DO:
         RUN ErrMsg ("Selected Payment Booster is < Booster Amount!").
         RETURN.
      END.
      FIND CURRENT T-UNPDET EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE T-UNPDET THEN DO:
         ASSIGN T-UNPDET.BoosterFC = T-UNPDET.BoosterFC - dBooster
                T-UNPDET.TotalFC = T-UNPDET.TotalFC - dBooster.
         FIND CURRENT T-UNPDET NO-LOCK NO-ERROR.
      END.
      MAIN-BRW:REFRESH().
   END.
   ELSE DO:
      RUN ErrMsg ("This Option is Available when Editing the Schedule Only!").
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME nPayments
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL nPayments MAIN-FRAME
ON LEAVE OF nPayments IN FRAME MAIN-FRAME /* #Payments */
DO:
   ASSIGN nPayments.
   IF nPayments > 0 THEN DO:
      ASSIGN dPayment = 0
             dPayment:SCREEN-VALUE = ""
             dPayment:SENSITIVE = no
             dPayment:BGCOLOR = 14.
   END.
   ELSE DO:
      ASSIGN dPayment:SENSITIVE = yes
             dPayment:BGCOLOR = 15.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Booster
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Booster MAIN-FRAME
ON VALUE-CHANGED OF RB_Booster IN FRAME MAIN-FRAME
DO:
  ASSIGN RB_Booster.
  CASE RB_Booster:
       WHEN "1" THEN DO:
            HIDE {&LIST-5} IN FRAME MAIN-FRAME.
        END.
       WHEN "2" THEN DO:
            HIDE iBoosterFrq Bn_Boosters iBoosterMonth iNbrBooster RB_ResetBoosters
              IN FRAME MAIN-FRAME.
            DISPLAY dBooster Bn_ResetBoosters WITH FRAME MAIN-FRAME.
            ENABLE  dBooster Bn_ResetBoosters WITH FRAME MAIN-FRAME.
            APPLY "ENTRY" TO dBooster.
        END.
       WHEN "3" THEN DO:
            HIDE iBoosterMonth IN FRAME MAIN-FRAME.
            DISPLAY dBooster iNbrBooster iBoosterFrq Bn_Boosters RB_ResetBoosters Bn_ResetBoosters
               WITH FRAME MAIN-FRAME.
            ENABLE  dBooster iNbrBooster iBoosterFrq Bn_Boosters RB_ResetBoosters Bn_ResetBoosters
              WITH FRAME MAIN-FRAME.
            APPLY "ENTRY" TO dBooster.
        END.
       WHEN "4" THEN DO:
            HIDE iBoosterFrq IN FRAME MAIN-FRAME.
            DISPLAY dBooster iNbrBooster iBoosterMonth Bn_Boosters RB_ResetBoosters Bn_ResetBoosters
               WITH FRAME MAIN-FRAME.
            ENABLE  dBooster iNbrBooster iBoosterMonth Bn_Boosters RB_ResetBoosters Bn_ResetBoosters
              WITH FRAME MAIN-FRAME.
            APPLY "ENTRY" TO dBooster.
        END.
  END CASE.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_From
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_From MAIN-FRAME
ON VALUE-CHANGED OF RB_From IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_From.
   IF RB_From = "D" THEN DO:
      dIntDate = dDueDate.
   END.
   ELSE DO:
      ASSIGN dIntDate = dDate.
   END.
   DISPLAY dIntDate WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_ResetBoosters
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_ResetBoosters MAIN-FRAME
ON VALUE-CHANGED OF RB_ResetBoosters IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_ResetBoosters.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

ON ENTRY OF dPayment, nPayments, CB_Frequency, dFirstPayment, dIntRate, iRound, 
            dCostFC, LL_SetFirst, LL_Stamps, RB_From, LL_ApplyInterest, LL_Round, LL_RoundFinal, 
            CB_Currency, dDueDate, LL_Manual, RB_Booster, RB_ResetBoosters,
            RB_IntMode, iSafety, LL_Charges, dStpRate, dStpMin, dMinPayPct,
            Bn_Boosters, Bn_ResetBoosters, LL_AddPayments, dAmount DO:
   ASSIGN B_Save:SENSITIVE = no
          Bn_Print:SENSITIVE = no.
END.

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   RUN SetFrame.
   IF PC_ReferCode = "" THEN DO:
      ASSIGN FRAME MAIN-FRAME:TITLE = "Loan Payment Schedule..."
             cPayer:SENSITIVE = yes
             cDetails:READ-ONLY = no
             Bn_Seek:VISIBLE = no
             CB_Currency:VISIBLE = yes
             B_Open:SENSITIVE = yes
             CB_Currency:SENSITIVE = yes
             CB_Currency:SCREEN-VALUE = CB_Currency
             dDueDate:LABEL = "Loan Date"
             dDueDate:SENSITIVE = yes
             dAmount:SENSITIVE = yes.
   END.
   IF AVAILABLE T-UNPDET THEN
      APPLY "ENTRY" TO MAIN-BRW.
   
IF cAction = "View" THEN RUN SetHelp.
   WAIT-FOR CHOOSE OF Bn_Close.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddPayment MAIN-FRAME 
PROCEDURE AddPayment :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LR_Repos AS RECID NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN B_Save:SENSITIVE = no
          Bn_Print:SENSITIVE = no
          cFrequency = SUBSTR(CB_Frequency:SCREEN-VALUE,1,1)
          nMonths = INTEGER(ENTRY(INDEX("WBMQHY", cFrequency),"0,0,1,3,6,12"))
          LI_Work = T-UNPDET.DetSeq + 1
          LD_Date = T-UNPAID.DueDate
          LD_Work = T-UNPAID.TotalFC.
   REPEAT:
      FIND T-UNPDET WHERE T-UNPDET.ReferCode = PC_ReferCode
                      AND T-UNPDET.SerialNo  = PI_SerialNo 
                      AND T-UNPDET.DetSeq = LI_Work NO-LOCK NO-ERROR.
      IF NOT AVAILABLE T-UNPDET THEN LEAVE.
      IF LI_Work MODULO 10 = 9 THEN DO:
         MESSAGE "Sorry, but you Cannot Insert any more Payments here!" SKIP(1)
                 "(Only 9 Insertions are Possible)" SKIP(1)
            VIEW-AS ALERT-BOX WARNING.
         RETURN "ERROR".
      END.
      LI_Work = LI_Work + 1.
   END.
   RUN CreatePayment (LI_Work, LD_Date, LD_Work, OUTPUT LR_Repos).
   RUN OpenQuery.
   REPOSITION MAIN-BRW TO RECID LR_Repos NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ApplyBoosters MAIN-FRAME 
PROCEDURE ApplyBoosters :
/*------------------------------------------------------------------------------
  Purpose:
------------------------------------------------------------------------------*/
DEF VAR LR_Repos AS RECID NO-UNDO.
DEF VAR nAdded AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF RB_Booster > "2" THEN DO:
      IF (dBooster > 0 AND LL_Negative) OR
         (dBooster < 0 AND NOT LL_Negative) THEN DO:
         RUN ErrMsg ("Booster must have the Sign as the Capital!").
         APPLY "ENTRY" TO dBooster.
         RETURN "ERROR".
      END.
   END.
   IF RB_Booster = "3" AND
      iBoosterFrq = 0 THEN DO:
      RUN ErrMsg ("Please Define the Booster Frequency in Months").
      APPLY "ENTRY" TO iBoosterFrq.
      RETURN "ERROR".
   END.
   IF RB_Booster = "4" AND
      iBoosterMonth = 0 THEN DO:
      RUN ErrMsg ("Please Define the Booster Month of Year where to Add the Booster Amount").
      APPLY "ENTRY" TO iBoosterFrq.
      RETURN "ERROR".
   END.
   LC_Work = "This will ADD " +
             (IF iNbrBooster > 0
                 THEN ("UP TO " + TRIM(STRING(iNbrBooster,">,>>9")) + " Booster Amounts")
                 ELSE "the Booster Amount") + 
             " of " + TRIM(dBooster:SCREEN-VALUE) + " " + cCurrency +
             (IF iNbrBooster > 0
                 THEN " each"
                 ELSE "") +
             chr(10) + "Starting: " + STRING(LD_Date,"99/99/9999").
   IF RB_Booster = "3" THEN 
      LC_Work = LC_Work + ", and Recurring Every " + iBoosterFrq:SCREEN-VALUE.
   ELSE
      LC_Work = LC_Work + " to Every Payment in " +
                CAPS(ENTRY(iBoosterMonth,"January,February,March,April,May,June,July,August,September,October,November,December")) +
                " of a Year".             
   LC_Work = LC_Work + chr(10) + chr(10) + 
             "Note that Adding Boosters as described above will be done" + chr(10) +
             "      by ".
   CASE RB_ResetBoosters:
        WHEN "R" THEN LC_Work = LC_Work + "REPLACING Existing Booster Amounts.".
        WHEN "A" THEN LC_Work = LC_Work + "ADDING to Existing Booster Amounts.".
   END CASE.   
   ASSIGN LR_Repos = RECID(T-UNPDET)
          LD_Date = T-UNPAID.DueDate
          LL_Work = no.
   MESSAGE LC_Work SKIP(1)
           "                   Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Adding Booster Amount..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   ASSIGN nAdded = 0.
   DO WHILE AVAILABLE T-UNPDET:
      IF (RB_Booster = "3" AND
          T-UNPAID.DueDate = LD_Date) OR
         (RB_Booster = "4" AND
          MONTH(T-UNPAID.DueDate) = iBoosterMonth) THEN DO:
         FIND CURRENT T-UNPDET EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF AVAILABLE T-UNPDET THEN DO:
            ASSIGN T-UNPDET.TotalFC = T-UNPDET.TotalFC - T-UNPDET.BoosterFC
                   T-UNPDET.BoosterFC = (IF RB_ResetBoosters = "R"
                                            THEN 0
                                            ELSE T-UNPDET.BoosterFC) + dBooster
                   T-UNPDET.TotalFC = T-UNPDET.TotalFC + T-UNPDET.BoosterFC
                   nAdded = nAdded + 1.
            FIND CURRENT T-UNPDET NO-LOCK NO-ERROR.
            IF iNbrBooster > 0 AND
               nAdded = iNbrBooster THEN LEAVE.
            IF RB_Booster = "3" THEN DO:
               RUN lib\AddMth.p (INPUT-OUTPUT LD_Date, iBoosterFrq).
            END.
         END.
      END.
      GET NEXT MAIN-BRW.
   END.
   MAIN-BRW:REFRESH().
   REPOSITION MAIN-BRW TO RECID LR_Repos NO-ERROR.
   DISPLAY T-UNPDET.BoosterFC WITH BROWSE MAIN-BRW.
   
   APPLY "ENTRY" TO MAIN-BRW.
   IF nAdded > 0 THEN DO:
      RUN SchedulePayments.
      IF RETURN-VALUE <> "" THEN RETURN "ERROR".
      ASSIGN B_Save:SENSITIVE = NOT LL_Error
             Bn_Print:SENSITIVE = NOT LL_Error
             LL_Manual:SENSITIVE = (cAction <> "View").
      MESSAGE TRIM(STRING(nAdded,">>>,>>9")) "Boosters of " dBooster:SCREEN-VALUE cCurrency SKIP
              "were Added to the Payments Schedule, which" SKIP(1) 
              "was Recomputed Automatically." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   ELSE DO:
      MESSAGE "Based on your Settings, No Booster was Added!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanDB MAIN-FRAME 
PROCEDURE CleanDB :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-UNPDET:
       DELETE T-UNPDET.
   END.
   FOR EACH T-UNPAID:
       DELETE T-UNPAID.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeRatios MAIN-FRAME 
PROCEDURE ComputeRatios :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iNbr AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN dFinalRatio = 1
          iNbr = 0
          LD_Date = dIntDate.
   FOR EACH T-UNPDET WHERE T-UNPDET.DetSeq > 1:
       ASSIGN iNbr = iNbr + 1
              iDays = T-UNPDET.nDays + (iSafety * iNbr)
              dFinalRatio = dFinalRatio + (1 / EXP((1 + iRate), iDays))
              T-UNPDET.Ratio = dFinalRatio.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeStamps MAIN-FRAME 
PROCEDURE ComputeStamps :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER dPayment LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR dWork LIKE UNPDET.TotalFC NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF LL_Stamps THEN DO:
      ASSIGN dWork = ROUND(dPayment / (1 + (dStpRate / 100)), nFCurDec)
             dStamps = ABSOLUTE(dPayment) - ABSOLUTE(dWork)
             dStamps = MAXIMUM(dStamps, dStpMin).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreatePayment MAIN-FRAME 
PROCEDURE CreatePayment :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER iSeq AS INT NO-UNDO.
DEF INPUT  PARAMETER dDueDate AS DATE NO-UNDO.
DEF INPUT  PARAMETER dAmount AS DEC NO-UNDO.
DEF OUTPUT PARAMETER rRecID  AS RECID NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   CREATE T-UNPDET.
   ASSIGN T-UNPDET.ReferCode = PC_ReferCode
          T-UNPDET.SerialNo = PI_SerialNo
          T-UNPDET.DetSeq = iSeq
          T-UNPDET.DetReferCode = cLinkReferCode
          T-UNPDET.DetSerialNo = iSeq
          T-UNPDET.TotalFC = dAmount
          T-UNPDET.DueDate = dDueDate
          T-UNPDET.Ratio = 1.
   IF iSeq = 1 THEN DO:
      ASSIGN T-UNPDET.nDays = dDueDate - dIntDate.
   END.
   ELSE DO:
      ASSIGN T-UNPDET.nDays = dDueDate - dFirstPayment.
   END.

   CREATE T-UNPAID.
   ASSIGN T-UNPAID.ReferCode = T-UNPDET.DetReferCode
          T-UNPAID.SerialNo  = iSeq
          T-UNPAID.LinkReferCode = PC_ReferCode
          T-UNPAID.LinkSerialNo = PI_SerialNo
          T-UNPAID.DueDate = dDueDate
          T-UNPAID.TotalFC = dAmount
          T-UNPAID.Prm_Status = "".
   IF PC_ReferCode = "" THEN DO:
      ASSIGN T-UNPAID.PIN = 0
             T-UNPAID.Product = ""
             T-UNPAID.Policy_No = 0.
   END.
   ELSE DO:
      ASSIGN T-UNPAID.PIN = B-UNPAID.PIN
             T-UNPAID.Product = B-UNPAID.Product
             T-UNPAID.Policy_No = B-UNPAID.Policy_No.
   END.
   rRecID = RECID(T-UNPDET).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeletePayment MAIN-FRAME 
PROCEDURE DeletePayment :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LR_Repos AS RECID NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN B_Save:SENSITIVE = no
          Bn_Print:SENSITIVE = no.
   GET NEXT MAIN-BRW.
   IF AVAILABLE T-UNPDET THEN DO:
      LR_Repos = RECID(T-UNPDET).
   END.
   ELSE DO:
      GET LAST MAIN-BRW.
      GET PREV MAIN-BRW.
      IF AVAILABLE T-UNPDET THEN
         LR_Repos = RECID(T-UNPDET).
      ELSE
         LR_Repos = ?.
   END.
   CLOSE QUERY MAIN-BRW.
   
   FIND T-UNPDET WHERE RECID(T-UNPDET) = LR_RecID NO-ERROR.
   IF AVAILABLE T-UNPDET THEN DO:
      FIND T-UNPAID WHERE T-UNPAID.ReferCode = T-UNPDET.DetReferCode
                      AND T-UNPAID.SerialNo  = T-UNPDET.DetSerialNo NO-LOCK NO-ERROR.
      IF AVAILABLE T-UNPAID THEN DO:
         DELETE T-UNPAID.
      END.
      DELETE T-UNPDET.
   END.
   RUN OpenQuery.
   IF LR_Repos <> ? THEN DO:
      REPOSITION MAIN-BRW TO RECID LR_Repos NO-ERROR.
   END.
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
  DISPLAY cPayer cDetails dAmount dDueDate RB_From LL_ApplyInterest RB_IntMode 
          dIntRate iSafety LL_Stamps dStpRate dStpMin LL_Charges LL_ChgFirstOnly 
          dCostFC dMinPayPct LL_Round LL_SetFirst dFirstPayment nPayments 
          CB_Frequency dPayment LL_Manual cReferCode cUser dDate cTime cCurrency 
          iLate dIntDate 
      WITH FRAME MAIN-FRAME.
  ENABLE cDetails LL_ApplyInterest RB_IntMode LL_ChgFirstOnly LL_Round Bn_Close 
         MAIN-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrMsg MAIN-FRAME 
PROCEDURE ErrMsg :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER pMessage AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   MESSAGE pMessage SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadSchedule MAIN-FRAME 
PROCEDURE LoadSchedule :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cFileName  AS CHAR NO-UNDO.
DEF VAR cDefaults  AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN cFileName = ""
          LL_Work = no.
   SYSTEM-DIALOG GET-FILE cFileName
                 TITLE "Select Payments Schedule to Open..."
                 FILTERS "Loan Payments Schedule (*.ips)"  "*.ips"
                 INITIAL-FILTER 1
                 DEFAULT-EXTENSION "*.ips"
                 MUST-EXIST
                 UPDATE LL_Work
              IN WINDOW ACTIVE-WINDOW.
   IF cFileName = "" OR
      NOT LL_Work THEN RETURN NO-APPLY.
   IF ENTRY(2,cFileName,".") <> "ips" THEN DO:
      MESSAGE "Invalid File!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.

   RUN CleanDB.
   LI_Work = 0.
   INPUT STREAM R-STREAM FROM VALUE(cFileName) NO-ECHO. 
   REPEAT:
      CREATE T-UNPDET.
      IMPORT STREAM R-STREAM T-UNPDET NO-ERROR.
      LI_Work = LI_Work + 1.
   END.
   INPUT STREAM R-STREAM CLOSE.
   FOR EACH T-UNPDET WHERE T-UNPDET.DetSeq > 1 NO-LOCK:
       CREATE T-UNPAID.
       ASSIGN T-UNPAID.ReferCode = T-UNPDET.DetReferCode
              T-UNPAID.SerialNo  = T-UNPDET.DetSeq
              T-UNPAID.LinkReferCode = ""
              T-UNPAID.LinkSerialNo = T-UNPDET.SerialNo
              T-UNPAID.DueDate = T-UNPDET.DueDate
              T-UNPAID.TotalFC = T-UNPDET.TotalFC
              T-UNPAID.Prm_Status = ""
              T-UNPAID.PIN = 0
              T-UNPAID.Product = ""
              T-UNPAID.Policy_No = 0.
   END.
   FIND T-UNPDET WHERE T-UNPDET.ReferCode = ""
                   AND T-UNPDET.SerialNo = 1
                   AND T-UNPDET.DetSeq = 0.
   ASSIGN cDefaults = T-UNPDET.DetList
          cUser = ENTRY(1,cDefaults)
          dDate = DATE(ENTRY(2,cDefaults))
          cTime = ENTRY(3,cDefaults)
          dDueDate = DATE(ENTRY(4,cDefaults))
          cCurCode = ENTRY(5,cDefaults)
          nPayments = INTEGER(ENTRY(6,cDefaults))
          dFirstPayment = DATE(ENTRY(7,cDefaults))
          cFrequency = ENTRY(8,cDefaults)
            CB_Frequency = ENTRY(INDEX("WBMQHY", cFrequency),CB_Frequency:LIST-ITEMS)
          RB_From = ENTRY(9,cDefaults)
          LL_Manual = (ENTRY(10,cDefaults) = "yes")
          LC_Work = ENTRY(11,cDefaults)
            LL_Stamps = (ENTRY(1,LC_Work,"|") = "Y")
            dStpMin = DECIMAL(ENTRY(2,LC_Work,"|"))
          LC_Work = ENTRY(12,cDefaults)
            LL_Charges = (ENTRY(1,LC_Work,"|") = "Y")
            LL_ChgFirstOnly = (ENTRY(2,LC_Work,"|") = "Y")
            dCostFC = DECIMAL(ENTRY(3,LC_Work,"|"))
          dMinPayPct = DECIMAL(ENTRY(13,cDefaults))
          LC_Work = ENTRY(14,cDefaults)
            LL_Round = (ENTRY(1,LC_Work,"|") = "Y")
            iRound = INTEGER(ENTRY(2,LC_Work,"|"))
            LL_RoundFinal = (ENTRY(3,LC_Work,"|") = "Y").

   RUN enable_UI.

   FIND CURRENCY WHERE CURRENCY.Cur_Code = cCurCode NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN RETURN "ERROR".
   ASSIGN LC_Work = CURRENCY.Cur_Code + " - " + REPLACE(CURRENCY.Cur_Desc,","," ")
          LI_Work = LOOKUP(LC_Work, CB_Currency:LIST-ITEMS).
   IF LI_Work > 0 THEN 
      CB_Currency = ENTRY(LI_Work, CB_Currency:LIST-ITEMS).

   DISPLAY CB_Currency cUser dDate cTime dDueDate
      WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO CB_Currency.
   APPLY "VALUE-CHANGED" TO LL_ApplyInterest.
   APPLY "VALUE-CHANGED" TO LL_Stamps.
   APPLY "VALUE-CHANGED" TO LL_Charges.
   APPLY "VALUE-CHANGED" TO LL_Round.
   FIND T-UNPDET WHERE T-UNPDET.ReferCode = ""
                   AND T-UNPDET.SerialNo = 1
                   AND T-UNPDET.DetSeq = 0.
   ASSIGN dIntRate = T-UNPDET.IntRate 
          dStpRate = T-UNPDET.StampsRate
          dAmount = T-UNPDET.OrgAmtFC
          LL_ApplyInterest = (SUBSTR(T-UNPDET.InterestMode,1,1) = "Y")
             RB_IntMode = SUBSTR(T-UNPDET.InterestMode,2,1)
             iSafety = INTEGER(SUBSTR(T-UNPDET.InterestMode,3))
          dIntDate = (IF RB_From = "D" THEN dDueDate ELSE dDate)
          RB_From = ENTRY(9,cDefaults)
          LL_Manual = (ENTRY(10,cDefaults) = "yes")
          LC_Work = ENTRY(11,cDefaults)
            LL_Stamps = (ENTRY(1,LC_Work,"|") = "Y")
            dStpMin = DECIMAL(ENTRY(2,LC_Work,"|"))
          LC_Work = ENTRY(12,cDefaults)
            LL_Charges = (ENTRY(1,LC_Work,"|") = "Y")
            LL_ChgFirstOnly = (ENTRY(2,LC_Work,"|") = "Y")
            dCostFC = DECIMAL(ENTRY(3,LC_Work,"|"))
          dMinPayPct = DECIMAL(ENTRY(13,cDefaults))
          LC_Work = ENTRY(14,cDefaults)
            LL_Round = (ENTRY(1,LC_Work,"|") = "Y")
            iRound = INTEGER(ENTRY(2,LC_Work,"|"))
            LL_RoundFinal = (ENTRY(3,LC_Work,"|") = "Y")
            cPayer = TRIM(ENTRY(15, cDefaults))
            cDetails = TRIM(ENTRY(16, cDefaults)).
   DELETE T-UNPDET.

   DISPLAY RB_IntMode dIntDate 
           dIntRate iSafety dStpRate dStpMin dCostFC
           RB_From LL_Manual LL_ChgFirstOnly 
           iRound WHEN LL_Round
           LL_RoundFinal WHEN LL_Round
           dAmount cPayer cDetails
       WITH FRAME MAIN-FRAME.
   IF LL_Manual THEN DO:
      ENABLE LL_Manual.
      APPLY "VALUE-CHANGED" TO LL_Manual.
   END.
   RUN OpenQuery.
   DISPLAY MAIN-BRW WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY MAIN-BRW FOR
         EACH T-UNPDET WHERE T-UNPDET.ReferCode = PC_ReferCode
                         AND T-UNPDET.SerialNo = PI_SerialNo NO-LOCK,
         EACH T-UNPAID WHERE T-UNPAID.ReferCode = T-UNPDET.DetReferCode
                         AND T-UNPAID.SerialNo = T-UNPDET.DetSerialNo NO-LOCK.
   IF LL_Manual THEN 
      ASSIGN T-UNPDET.TotalFC:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 0
             T-UNPDET.TotalFC:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 14
             T-UNPAID.DueDate:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 0
             T-UNPAID.DueDate:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 14.
   ELSE 
      ASSIGN T-UNPDET.TotalFC:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-UNPDET.TotalFC:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15
             T-UNPAID.DueDate:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 1
             T-UNPAID.DueDate:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15.

   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintHelp MAIN-FRAME 
PROCEDURE PrintHelp :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cFileName AS CHAR NO-UNDO.
DEF VAR dTotDebt LIKE UNPDET.OrgAmtFC NO-UNDO.
DEF VAR dTotInterest LIKE UNPDET.InterestFC NO-UNDO.
DEF VAR dTotCharges LIKE UNPDET.OPCostFC NO-UNDO.
DEF VAR dTotStamps LIKE UNPDET.StampsFC NO-UNDO.
DEF VAR dTotPayments LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR dTotBoosters LIKE UNPDET.TotalFC NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF NOT AVAILABLE T-UNPDET THEN RETURN "".
   IF NOT Bn_Print:SENSITIVE THEN DO:
      IF LL_Error THEN DO:
         RUN ErrMsg ("Last Computation Resulted in an Error!" + chr(10) + 
                     "Cannot Print").
         RETURN "".
      END.
      MESSAGE "You've Changed something since the Last Computation" SKIP(1)
              "Please Re-Compute Payments Schedule then Retry." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
   END.
   ASSIGN cFileName = GC_Dir + "Schedule.Prn"
          LC_Work = cHelp:SCREEN-VALUE
          cHelp:SCREEN-VALUE = "    PAYMENTS SCHEDULE Reference: " + 
                               cReferCode:SCREEN-VALUE + "     " +
                                  cUser:LABEL + ": " + cUser:SCREEN-VALUE + "     " +
                                  dDate:LABEL + ": " + dDate:SCREEN-VALUE + chr(10) + chr(10) +
                               "    Payer: " + cPayer:SCREEN-VALUE + chr(10) + chr(10) +
                               "    " + cDetails:SCREEN-VALUE + 
                               chr(10) + chr(10) +
                               REPLACE(cHelp:SCREEN-VALUE, "-  ", "    - ") + chr(10) + chr(10) +
                               "    Schedule:" + chr(10) + chr(10)
          LL_Work= cHelp:SAVE-FILE(cFileName).
   OUTPUT STREAM R-STREAM TO VALUE(cFileName) APPEND PAGED PAGE-SIZE 66.
   ASSIGN dTotDebt = 0
          dTotInterest = 0
          dTotCharges = 0
          dTotStamps = 0
          dTotPayments = 0
          dTotBoosters = 0
          LI_Work = 0.
   FOR EACH T-UNPDET NO-LOCK,
       EACH T-UNPAID WHERE T-UNPAID.ReferCode = T-UNPDET.DetReferCode
                          AND T-UNPAID.SerialNo  = T-UNPDET.DetSerialNo
       WITH FRAME DET-FRAME:
       LI_Work = LI_Work + 1.
       DISPLAY STREAM R-STREAM
               LI_Work AT 5 COLUMN-LABEL "Seq #" FORMAT ">,>>9"
               (T-UNPDET.DetReferCode + " " +
                TRIM(STRING(T-UNPDET.DetSerialNo)))
                                     COLUMN-LABEL "Reference" FORMAT "X(15)"
               T-UNPAID.DueDate      COLUMN-LABEL "Due Date" FORMAT "99/99/9999"
               T-UNPDET.OrgAmtFC     COLUMN-LABEL "Capital" FORMAT "->>,>>>,>>>,>>9.99<"
               T-UNPDET.InterestFC   COLUMN-LABEL "Interest" FORMAT "->,>>>,>>9.99<" WHEN T-UNPDET.InterestFC <> 0
               T-UNPDET.OpCostFC     COLUMN-LABEL "Charges" FORMAT "->>>,>>9.99<" WHEN T-UNPDET.OpCostFC <> 0
               T-UNPDET.StampsFC     COLUMN-LABEL "Stamps" FORMAT ">>,>>9.99<" WHEN T-UNPDET.StampsFC <> 0
               T-UNPDET.TotalFC      COLUMN-LABEL "Payment" FORMAT "->>,>>>,>>>,>>9.99<"
               T-UNPDET.Balance      COLUMN-LABEL "Remaining!Balance" FORMAT "->>,>>>,>>>,>>9.99<"
               T-UNPDET.Booster      COLUMN-LABEL "Booster" FORMAT "->>,>>>,>>>,>>9.99<" WHEN T-UNPDET.Booster <> 0
          WITH FRAME DET-FRAME NO-BOX STREAM-IO WIDTH 240.
        ASSIGN dTotDebt = dTotDebt + T-UNPDET.OrgAmtFC
               dTotInterest = dTotInterest + T-UNPDET.InterestFC
               dTotCharges = dTotCharges + T-UNPDET.OPCostFC
               dTotStamps = dTotStamps + T-UNPDET.StampsFC
               dTotPayments = dTotPayments + T-UNPDET.TotalFC
               dTotBoosters = dTotBoosters + T-UNPDET.BoosterFC.
   END.
   DISPLAY STREAM R-STREAM
           "" SKIP
           dTotDebt AT 38 FORMAT "->>,>>>,>>>,>>9.99<"
           dTotInterest  FORMAT "->,>>>,>>9.99<"
           dTotCharges FORMAT "->>>,>>9.99<"
           dTotStamps  FORMAT ">>,>>9.99<"
           dTotPayments FORMAT "->>,>>>,>>>,>>9.99<"
           100 FORMAT "->>,>>>,>>>,>>9.99<" WHEN (1 = 2)
           dTotBoosters FORMAT "->>,>>>,>>>,>>9.99<"
      WITH FRAME TOT-FRAME NO-BOX NO-LABELS STREAM-IO WIDTH 240.

   OUTPUT STREAM R-STREAM CLOSE.
   RUN util\ViewFilD.w(cFileName).
   ASSIGN cHelp:SCREEN-VALUE = LC_Work
          LC_Work = "".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintSchedule MAIN-FRAME 
PROCEDURE PrintSchedule :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Work = REPLACE(cHelp:SCREEN-VALUE, chr(10) + chr(10), chr(10))
          LC_Work = REPLACE(LC_Work, "-  ", "  -  ").
   ASSIGN MAIN-BRW:PRIVATE-DATA = "  PAYMENTS SCHEDULE Reference: " + cReferCode:SCREEN-VALUE + "     " +
                                  cUser:LABEL + ": " + cUser:SCREEN-VALUE + "     " +
                                  dDate:LABEL + ": " + dDate:SCREEN-VALUE + chr(10) + chr(10) +
                                  "  Payer: " + cPayer:SCREEN-VALUE + chr(10) + 
                                  "  " + cDetails:SCREEN-VALUE + chr(10) +
                                  LC_Work.
   RUN util\BrwSend.w (MAIN-BRW:Handle).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ResetBoostersToZero MAIN-FRAME 
PROCEDURE ResetBoostersToZero :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LR_Repos AS RECID NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   MESSAGE "This will Reset ALL Booster Amounts to Zero" SKIP
           "Resetting the Payment Amounts by Subtracting" SKIP
           "Any Exisiting Booster." SKIP(1)
           "           Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Removing Booster Amounts..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   LI_Work = 0.
   FOR EACH T-UNPDET WHERE T-UNPDET.BoosterFC <> 0:
       LI_Work = LI_Work + 1.
       IF ABSOLUTE(T-UNPDET.TotalFC) >= ABSOLUTE(T-UNPDET.BoosterFC) THEN
          T-UNPDET.TotalFC = T-UNPDET.TotalFC - T-UNPDET.BoosterFC.
       T-UNPDET.BoosterFC = 0.
   END.
   MAIN-BRW:REFRESH().
   REPOSITION MAIN-BRW TO RECID LR_Repos NO-ERROR.
   DISPLAY T-UNPDET.BoosterFC WITH BROWSE MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
   IF LI_Work > 0 THEN DO:
      MESSAGE TRIM(STRING(LI_Work,">>>,>>9")) "Boosters were RESET to Zero." SKIP(1) 
              "Press the Compute Payments Button to Recompute Schedule" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   ELSE DO:
      MESSAGE "No Booster was Found in Payment Schedule!" SKIP(1) 
         VIEW-AS ALERT-BOX WARNING.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RoundTotal MAIN-FRAME 
PROCEDURE RoundTotal :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_Diff AS DEC NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   LD_Work = T-UNPDET.TotalFC.
   RUN lib\RoundUp.p (iRound, INPUT-OUTPUT LD_Work).
   ASSIGN T-UNPDET.OpCostFC = T-UNPDET.OpCostFC + (LD_Work - T-UNPDET.TotalFC)
          T-UNPDET.TotalFC  = LD_Work
          LD_Work = T-UNPDET.OrgAmtFC + T-UNPDET.InterestFC + T-UNPDET.OpCostFC
          LD_Work = ROUND(ABSOLUTE(LD_Work) * dStpRate / 100, nFCurDec).
   IF dStpMin > 0 THEN
      LD_Work = MINIMUM(dStpMin, LD_Work).
   IF LD_Work > T-UNPDET.StampsFC THEN DO:
      ASSIGN LD_Diff = LD_Work - T-UNPDET.StampsFC
             T-UNPDET.OpCostFC = T-UNPDET.OpCostFC - LD_Diff
             T-UNPDET.StampsFC = LD_Work.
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
DEF VAR cFileName AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no
          LC_Work = TRIM(STRING(LL_Negative,"Payment/Debt")).
   IF PC_ReferCode <> "" THEN DO:
      MESSAGE "This will Reschedule the Original" LC_Work "as per the" SKIP
              "Displayed Computed Schedule by:" SKIP(1)
              "1- Generating an Accounting Document for this effect," SKIP
              "2- Set the Original" LC_Work "as WAITING, and" SKIP
              "3- Create UNPAID Records for the Rescheduled Payments." SKIP(1)
              "Note that the Original" LC_Work "will remain WAITING until" SKIP
              "ALL Rescheduled Payments are Settled." SKIP(1)
              "                   Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Commit Payments Schedule?"
       UPDATE LL_Work.
   END.
   ELSE DO:
      MESSAGE "This will Save the Payment Schedule to a File" SKIP
              "which you will Name with an Extension of .IPS" SKIP
              "that you can Load Later using the View Button" SKIP(1)
              "          Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Save Payments Schedule?"
       UPDATE LL_Work.
   END.
   IF NOT LL_Work THEN RETURN "".
   IF PC_ReferCode = "" THEN DO:
      cFileName = "".
      SYSTEM-DIALOG GET-FILE cFileName
                    TITLE   "Save Payments Schedule as..."
                    FILTERS "Loan Payments Schedule"  "*.ips"
                    DEFAULT-EXTENSION "ips"
                    ASK-OVERWRITE
                    SAVE-AS
                    UPDATE LL_Work
                 IN WINDOW ACTIVE-WINDOW.
      IF cFileName = "" OR
         NOT LL_Work THEN DO:
         MESSAGE "Payments Schedule was NOT Saved!" SKIP(1)
            VIEW-AS ALERT-BOX WARNING.
         RETURN NO-APPLY.
      END.
      IF ENTRY(2,cFilename,".") <> "ips" THEN DO:
         MESSAGE "File Name must have the .ips Extension!" SKIP(1)
                 "Payments Schedule was NOT Saved." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
   FIND T-UNPDET WHERE T-UNPDET.ReferCode = PC_ReferCode
                   AND T-UNPDET.SerialNo = PI_SerialNo
                   AND T-UNPDET.DetSeq = 0 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE T-UNPDET THEN DO:
      CREATE T-UNPDET.
      ASSIGN T-UNPDET.ReferCode = PC_ReferCode
             T-UNPDET.SerialNo = PI_SerialNo
             T-UNPDET.DetSeq = 0.
   END.
   ASSIGN T-UNPDET.DetReferCode = cLinkReferCode
          T-UNPDET.DetSerialNo = 0
          T-UNPDET.DueDate = dDueDate
          T-UNPDET.InterestMode = STRING(LL_ApplyInterest,"Y/N") + RB_IntMode + STRING(iSafety,"99")
          T-UNPDET.IntRate = dIntRate
          T-UNPDET.OpCostFC = dTotCharges
          T-UNPDET.StampsRate = dStpRate 
          T-UNPDET.StampsFC = dTotStamps
          T-UNPDET.OrgAmtFC = dTotCapital
          T-UNPDET.InterestFC = dTotInterest
          T-UNPDET.TotalFC = dTotPayments   
          T-UNPDET.DetList = cUser + "," + STRING(dDate,"99/99/9999") + "," + cTime + "," +
                             STRING(dDueDate,"99/99/9999") + "," + cCurCode + "," +
                             REPLACE(nPayments:SCREEN-VALUE,",","") + "," + STRING(dFirstPayment,"99/99/9999") + "," +
                             cFrequency + "," + RB_From + "," + STRING(LL_Manual,"yes/no") + "," +
                             ( STRING(LL_Stamps,"Y/N") + "|" + TRIM(STRING(dStpMin)) ) + "," +
                             ( STRING(LL_Charges,"Y/N") + "|" + STRING(LL_ChgFirstOnly,"Y/N") + "|" + TRIM(STRING(dCostFC)) ) + "," +
                             TRIM(STRING(dMinPayPct)) + "," +
                             ( STRING(LL_Round,"Y/N") + "|" + TRIM(STRING(iRound)) + "|" + STRING(LL_RoundFinal,"Y/N") ) + "," +
                             (IF PC_ReferCode = ""
                                THEN (REPLACE(cPayer:SCREEN-VALUE,",", " ") + "," + REPLACE(cDetails:SCREEN-VALUE,",", " "))
                                ELSE "").
   IF PC_ReferCode = "" THEN DO:
      OUTPUT STREAM R-STREAM TO VALUE(cFileName).
      FOR EACH T-UNPDET NO-LOCK:
          EXPORT STREAM R-STREAM
                 T-UNPDET.
      END.
      OUTPUT STREAM R-STREAM CLOSE.
      MESSAGE "Payments Schedule was Saved to:" cFileName SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
   END.
   ELSE DO:
      DISPLAY cMsg.
      SESSION:SET-WAIT-STATE("GENERAL").
      RUN acc\RSPGen.p (PC_ReferCode, PI_SerialNo, cLinkReferCode).
      IF RETURN-VALUE <> "" THEN DO:
         SESSION:SET-WAIT-STATE("").
         MESSAGE "Error:" RETURN-VALUE "Occured while Saving!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         HIDE cMsg.
         RETURN "ERROR".
      END.
      SESSION:SET-WAIT-STATE("").
      HIDE cMsg.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SchedulePayments MAIN-FRAME 
PROCEDURE SchedulePayments :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR dFinalPayment LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR dWork LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR dLastPayment LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR dLastDueDate AS DATE NO-UNDO.
DEF VAR dTrnAmount LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR dNewAmount LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR dBalance LIKE UNPDET.TotalFC NO-UNDO.
DEF VAR iDays AS INT NO-UNDO.
DEF VAR iNbr AS INT NO-UNDO.
DEF VAR iWork AS INT NO-UNDO.
DEF VAR ii AS INT NO-UNDO.
DEF VAR cStatus AS CHAR NO-UNDO.
DEF VAR dPrvDate AS DATE NO-UNDO.
DEF VAR cFormat AS CHAR INIT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DEF VAR cCurDesc AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   CLOSE QUERY MAIN-BRW.
   IF NOT LL_Manual THEN 
      RUN CleanDB.
   ASSIGN dOrgAmount = dAmount
          cCurDesc = " " + cCurrency
          LL_Error = no
          dTotBoosters = 0  dTotPayments = 0
          dTotCapital = 0  dTotInterest = 0  dTotStamps = 0  dTotCharges = 0.

   cHelp = "-  Capital: " + TRIM(STRING(dAmount,cFormat)) + cCurDesc + ", Due on: " + STRING(dDueDate,"99/99/9999") + chr(10) +
           (IF NOT LL_ApplyInterest
               THEN "-  Without Interest Application (NS00)"
               ELSE ("-  Interest Application from: " + STRING(dIntDate,"99/99/9999") + chr(10) +
                     "-  Annual Interest Rate: " + TRIM(STRING(dIntRate,">>9.99%")) +
                     " (Y" + RB_IntMode + TRIM(STRING(iSafety,"99")) + ")"
                    )
           ) +
           chr(10) + "-  Operation Charges: " + 
                     (IF dCostFC = 0 
                         THEN "None" 
                         ELSE (TRIM(STRING(dCostFC,cFormat)) + cCurDesc) +
                               (IF LL_ChgFirstOnly
                                   THEN " the First Payment Only."
                                   ELSE " Every Payment.")) +
           chr(10) + "-  Stamps: " + (IF dStpRate = 0 THEN "None" ELSE TRIM(STRING(dStpRate,">9.99%"))) +
           (IF dStpMin > 0 
               THEN (" with a Minimum of: " + TRIM(STRING(dStpMin,cFormat)) + cCurDesc)
               ELSE "").
   
   IF NOT LL_Manual THEN DO:
      IF dPayment <> 0 THEN DO:
         ASSIGN iPayments = TRUNCATE(dOrgAmount / dPayment,0)
                LD_Work = dOrgAmount - (dPayment * iPayments).
         IF LD_Work <> 0 THEN
            iPayments = iPayments + 1.
         nPayments = iPayments * 3.
      END.

      DO ii = 1 TO nPayments:
         IF ii = 1 THEN DO:
            RUN CreatePayment(1, dFirstPayment, 0, OUTPUT LR_RecID).
            LD_Date = dFirstPayment.
         END.
         ELSE DO:
            LI_Work = INDEX("WB",cFrequency).
            IF LI_Work > 0 THEN DO:
               LD_Date = LD_Date + (7 * LI_Work).
            END.
            ELSE DO:
               RUN lib\AddMth.p (INPUT-OUTPUT LD_Date, nMonths).
            END.
            LI_Work = ii * 10.
            RUN CreatePayment(LI_Work, LD_Date, 0, OUTPUT LR_RecID).
         END.
      END.
      
      RUN ComputeRatios.
      IF dPayment = 0 THEN DO:
         ASSIGN LI_Work = dFirstPayment - dIntDate + iSafety
                dTrnAmount = ROUND(dOrgAmount * (EXP((1 + iRate), LI_Work)) / dFinalRatio, nFCurDec).
         IF LL_Round THEN DO:
            cHelp = cHelp + chr(10) + "-  Payment Amounts Rounded Up to: " + TRIM(STRING(iRound,">>>,>>9")) + cCurDesc + ", " +
                            STRING(LL_RoundFinal,"Including/Excluding") + " Final Payment" +
                            (IF LL_RoundFinal THEN " (if Different)." ELSE ".").
            RUN lib\RoundUp.p (iRound, INPUT-OUTPUT dTrnAmount).
         END.
         IF dMinPayPct > 0 THEN DO:
            LD_Work = ROUND(ABSOLUTE(dAmount) * dMinPayPct / 100, 0).
            IF ABSOLUTE(dTrnAmount) < LD_Work THEN DO:
               LD_Work = LD_Work * (IF LL_Negative THEN -1 ELSE 1).
               MESSAGE "The Resulting Payment Amount:" TRIM(STRING(dTrnAmount,"->>>,>>>,>>>,>>9.99<")) SKIP(1)
                       "is Less than the Minimum Payment Amount:" 
                        TRIM(STRING(LD_Work,"->>>,>>>,>>>,>>9.99<")) cCurrency SKIP(1)
                       "Please Adjust your Entries, and Retry." SKIP(1) 
                  VIEW-AS ALERT-BOX WARNING.
               RETURN "ERROR".
            END.
         END.
      END.
      ELSE DO:
         ASSIGN dTrnAmount = dPayment.
      END.
   END.
   ELSE DO:
      IF LL_AddPayments THEN DO:
         FIND FIRST T-UNPDET WHERE T-UNPDET.BoosterFC = 0 NO-LOCK NO-ERROR.
         IF AVAILABLE T-UNPDET THEN
            LD_Work = T-UNPDET.TotalFC.
         IF LD_Work <> 0 THEN DO:
            FIND LAST T-UNPDET NO-LOCK NO-ERROR.
            IF NOT AVAILABLE T-UNPDET THEN RETURN "ERROR".
            ASSIGN LD_Date = T-UNPDET.DueDate
                   iNbr = TRUNCATE(T-UNPDET.DetSeq / 10,0)
                   iWork = iNbr.
            DO ii = 1 TO iWork:
               LI_Work = INDEX("WB",cFrequency).
               IF LI_Work > 0 THEN DO:
                  LD_Date = LD_Date + (7 * LI_Work).
               END.
               ELSE DO:
                  RUN lib\AddMth.p (INPUT-OUTPUT LD_Date, nMonths).
               END.
               ASSIGN iNbr = iNbr + 1
                      LI_Work = iNbr * 10.
               RUN CreatePayment(LI_Work, LD_Date, 0, OUTPUT LR_RecID).
               ASSIGN T-UNPDET.TotalFC = LD_Work.
            END.
         END.
      END.
   END.
   ASSIGN dBalance = dOrgAmount
          dStamps = 0.

   /* MESSAGE "(NP)" dOrgAmount SKIP
           "(i) = " iRate SKIP
           "#Days = " LI_Work SKIP
           "(R) = " dFinalRatio SKIP
           "(P) = " dTrnAmount. */
   iNbr = 0.
   FOR EACH T-UNPDET,
       EACH T-UNPAID WHERE T-UNPAID.ReferCode = T-UNPDET.DetReferCode
                       AND T-UNPAID.SerialNo  = T-UNPDET.DetSerialNo:
       IF dBalance = 0 THEN DO:
          DELETE T-UNPAID.
          DELETE T-UNPDET.
          NEXT.
       END.
       ASSIGN T-UNPDET.DueDate = T-UNPAID.DueDate
              iNbr = iNbr + 1.

       IF NOT LL_Manual THEN
          ASSIGN T-UNPDET.TotalFC = dTrnAmount
                 T-UNPDET.BoosterFC = 0.

       IF T-UNPDET.DetSeq = 1 THEN DO:
          RUN ComputeStamps (T-UNPDET.TotalFC).
          ASSIGN iDays = T-UNPDET.nDays + iSafety.
          IF RB_IntMode = "D" THEN 
             T-UNPDET.InterestFC = ROUND((dOrgAmount * (EXP((1 + iRate), iDays))), nFCurDec) - dOrgAmount.
          ELSE
             T-UNPDET.InterestFC = ROUND((dOrgAmount * (dIntRate / 100) * (iDays / iDaysYear)), nFCurDec).
          ASSIGN T-UNPDET.OpCostFC = dCostFC
                 LD_Work = T-UNPDET.TotalFC - (T-UNPDET.InterestFC + T-UNPDET.OpCostFC + dStamps).
          IF (LD_Work < 0 AND NOT LL_Negative) OR
             (LD_Work > 0 AND     LL_Negative) THEN
             T-UNPDET.OrgAmtFC = 0.
          ELSE
             T-UNPDET.OrgAmtFC = LD_Work.
          ASSIGN T-UNPDET.Balance = dOrgAmount - T-UNPDET.OrgAmtFC
                 dBalance = T-UNPDET.Balance.
       END.
       ELSE DO:
          RUN ComputeStamps (T-UNPDET.TotalFC).
          ASSIGN LI_Work = T-UNPDET.DueDate - LD_Date + iSafety.
          IF RB_IntMode = "D" THEN
             T-UNPDET.InterestFC = ROUND((dBalance * (EXP((1 + iRate), LI_Work))), nFCurDec) - dBalance.
          ELSE
             T-UNPDET.InterestFC = ROUND((dBalance * (dIntRate / 100) * (LI_Work / iDaysYear)), nFCurDec).
          ASSIGN T-UNPDET.OpCostFC = (IF LL_ChgFirstOnly THEN 0 ELSE dCostFC)
                 LD_Work = T-UNPDET.TotalFC - (T-UNPDET.InterestFC + T-UNPDET.OpCostFC + dStamps).
          IF NOT LL_Manual THEN DO:
             IF ((dPayment = 0 AND iNbr < nPayments) OR
                 (dPayment <> 0)) AND 
                (ABSOLUTE(LD_Work) <= ABSOLUTE(dBalance)) THEN DO:
                ASSIGN T-UNPDET.OrgAmtFC = T-UNPDET.TotalFC - (T-UNPDET.InterestFC + T-UNPDET.OpCostFC + dStamps)
                       T-UNPDET.Balance  = dBalance - T-UNPDET.OrgAmtFC
                       dBalance = T-UNPDET.Balance.
             END.
             ELSE DO:
                ASSIGN T-UNPDET.OrgAmtFC = dBalance
                       LD_Work = ABSOLUTE(T-UNPDET.OrgAmtFC + (T-UNPDET.InterestFC + T-UNPDET.OpCostFC))
                       dStamps = ROUND(LD_Work * (1 + (dStpRate / 100)), nFCurDec) - LD_Work
                       dStamps = MAXIMUM(dStamps, dStpMin).
                       dFinalPayment = T-UNPDET.OrgAmtFC + (T-UNPDET.InterestFC + T-UNPDET.OpCostFC + dStamps).
                IF LL_RoundFinal THEN DO:
                   dWork = dFinalPayment.
                   RUN lib\RoundUp.p (iRound, INPUT-OUTPUT dFinalPayment).
                   T-UNPDET.OpCostFC = T-UNPDET.OpCostFC + (dFinalPayment - dWork).
                END.
                dWork = dStamps.
                RUN ComputeStamps (dFinalPayment).
                IF LL_RoundFinal AND
                   dWork <> dStamps AND
                   T-UNPDET.OpCostFC <> 0 THEN
                   T-UNPDET.OpCostFC = T-UNPDET.OpCostFC - (dStamps - dWork).
                ASSIGN T-UNPDET.TotalFC = T-UNPDET.OrgAmtFC + (T-UNPDET.InterestFC + T-UNPDET.OpCostFC + dStamps)
                       T-UNPDET.Balance = dBalance - T-UNPDET.OrgAmtFC
                       dBalance = T-UNPDET.Balance.
             END.
          END.
          ELSE DO:
             IF ABSOLUTE(LD_Work) <= ABSOLUTE(dBalance) THEN DO:
                ASSIGN T-UNPDET.OrgAmtFC = T-UNPDET.TotalFC - (T-UNPDET.InterestFC + T-UNPDET.OpCostFC + dStamps)
                       T-UNPDET.Balance  = dBalance - T-UNPDET.OrgAmtFC
                       dBalance = T-UNPDET.Balance.
             END.
             ELSE DO:
                ASSIGN T-UNPDET.OrgAmtFC = dBalance
                       LD_Work = ABSOLUTE(T-UNPDET.OrgAmtFC + (T-UNPDET.InterestFC + T-UNPDET.OpCostFC))
                       dStamps = ROUND(LD_Work * (1 + (dStpRate / 100)), nFCurDec) - LD_Work
                       dStamps = MAXIMUM(dStamps, dStpMin).
                       dFinalPayment = T-UNPDET.OrgAmtFC + (T-UNPDET.InterestFC + T-UNPDET.OpCostFC + dStamps).
                IF LL_RoundFinal THEN DO:
                   dWork = dFinalPayment.
                   RUN lib\RoundUp.p (iRound, INPUT-OUTPUT dFinalPayment).
                   T-UNPDET.OpCostFC = T-UNPDET.OpCostFC + (dFinalPayment - dWork).
                END.
                dWork = dStamps.
                RUN ComputeStamps (dFinalPayment).
                IF LL_RoundFinal AND
                   dWork <> dStamps AND
                   T-UNPDET.OpCostFC <> 0 THEN
                   T-UNPDET.OpCostFC = T-UNPDET.OpCostFC - (dStamps - dWork).                   
                ASSIGN T-UNPDET.TotalFC  = T-UNPDET.OrgAmtFC + (T-UNPDET.InterestFC + T-UNPDET.OpCostFC + dStamps)
                       T-UNPDET.Balance  = dBalance - T-UNPDET.OrgAmtFC
                       dBalance = T-UNPDET.Balance
                       T-UNPDET.BoosterFC = 0.
             END.
          END.
       END.
       ASSIGN T-UNPDET.StampsFC = dStamps
              T-UNPAID.TotalFC  = T-UNPDET.TotalFC
              dLastPayment = T-UNPDET.TotalFC
              dLastDueDate = T-UNPAID.DueDate
              LD_Date  = T-UNPDET.DueDate
              dTotBoosters = dTotBoosters + T-UNPDET.BoosterFC
              dTotInterest = dTotInterest + T-UNPDET.InterestFC
              dTotStamps = dTotStamps + T-UNPDET.StampsFC
              dTotCharges = dTotCharges + T-UNPDET.OpCostFC
              dTotPayments = dTotPayments + T-UNPDET.TotalFC
              dTotCapital = dTotCapital + T-UNPDET.OrgAmtFC.

       IF dPayment > 0 OR
          LL_Manual THEN DO:
          IF (T-UNPDET.OrgAmtFC <= 0 AND NOT LL_Negative) OR
             (T-UNPDET.OrgAmtFC  > 0 AND     LL_Negative) THEN DO:
             RUN ErrMsg ("Invalid Payment Amount!").
             LL_Error = yes.
             LEAVE.
          END.
       END.
   END.
   IF dPayment > 0 OR
      LL_Manual THEN DO:
      IF dBalance <> 0 THEN DO:
         IF NOT LL_Manual THEN DO:
            RUN ErrMsg ("You have to Increase the Payment Amount!").
         END.
         ELSE DO:
            RUN ErrMsg ("A Remaining Balance of: " +
                        TRIM(STRING(dBalance,"->>>,>>>,>>>,>>9.99<")) + cCurDesc +
                        chr(10) + "is Still Due After the FInal Payment!" + chr(10) + chr(10) +
                        "Please Adjust Payments.").
         END.
         LL_Error = yes.
      END.
   END.
   cHelp = cHelp + 
           chr(10) + "-  First Payment Date: " + dFirstPayment:SCREEN-VALUE.
   IF NOT LL_Manual THEN DO:
      IF dPayment <> 0 THEN
         ASSIGN nPayments:SCREEN-VALUE = TRIM(STRING(iNbr,">,>>9"))
                nPayments:BGCOLOR = 14
                dPayment:BGCOLOR = 15.
      ELSE
         ASSIGN dPayment:SCREEN-VALUE = TRIM(STRING(dTrnAmount,"->>>,>>>,>>>,>>9.99<"))
                dPayment:BGCOLOR = 14
                nPayments:BGCOLOR = 15.
      IF dTrnAmount <> dLastPayment THEN DO:
         cHelp = cHelp +
              chr(10) + "-  Paid in " + TRIM(STRING((iNbr - 1),">,>>9")) + " Equal " + CAPS(CB_Frequency:SCREEN-VALUE) + " Payments of " +
                        dPayment:SCREEN-VALUE + cCurDesc + 
                        " and a Last Payment of " + TRIM(STRING(dLastPayment, "->>>,>>>,>>>,>>9.99<")) + cCurDesc.
      END.
      ELSE DO:
         cHelp = cHelp +
              chr(10) + "-  Paid in: " + TRIM(STRING(iNbr,">,>>9")) + " Equal " + CAPS(CB_Frequency:SCREEN-VALUE) + " Payments of " +
                        dPayment:SCREEN-VALUE + cCurDesc.
      END.
      cHelp = cHelp + ", with the Last Payment Due on " + STRING(dLastDueDate,"99/99/9999").
      IF dPayment = 0 AND
         nPayments <> iNbr AND
         iRound > 0 THEN DO:
         MESSAGE "Attention!" SKIP(1)
                 "Rounding the Payments to:" TRIM(STRING(iRound,">>>,>>9")) cCurrency SKIP
                 "Resulted in less Nbr of Payments:" 
                    TRIM(STRING(iNbr,">>>,>>9")) "instead of" TRIM(STRING(nPayments,">>>,>>9"))
                    "payments." SKIP(1)
            VIEW-AS ALERT-BOX WARNING.
      END.
   END.
   ELSE DO:
      cHelp = cHelp +
              chr(10) + "-  Note: Schedule was Updated Manually" +
              chr(10) + "-  Paid in " + TRIM(STRING(iNbr,">,>>9")) +
              " Payments, with the Last Payment Due on " + STRING(dLastDueDate,"99/99/9999").
   END.
   cHelp = cHelp + chr(10) + 
           "-  Total Debt: " + TRIM(STRING(dTotCapital,"->>>,>>>,>>>,>>9.99<")) + cCurDesc + chr(10) +
           "-  Total Interest: " + TRIM(STRING(dTotInterest,"->>>,>>>,>>>,>>9.99<")) + cCurDesc + chr(10) +
           (IF dTotCharges <> 0 
               THEN ("-  Total Charges: " + TRIM(STRING(dTotCharges,"->>>,>>>,>>>,>>9.99<")) + cCurDesc + chr(10))
               ELSE "") +
           (IF dTotStamps <> 0 
               THEN ("-  Total Stamps: " + TRIM(STRING(dTotStamps,"->>>,>>>,>>>,>>9.99<")) + cCurDesc + chr(10))
               ELSE "") +
           "-  Total Payments: " + TRIM(STRING(dTotPayments,"->>>,>>>,>>>,>>9.99<")) + cCurDesc + 
           (IF dTotBoosters <> 0
               THEN (chr(10) + "-  Total Boosters Paid: " + TRIM(STRING(dTotBoosters,"->>>,>>>,>>>,>>9.99<")) + cCurDesc)
               ELSE "").
   DISPLAY cHelp.
   ENABLE cHelp.
   RUN OpenQuery.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetCYValues MAIN-FRAME 
PROCEDURE SetCYValues :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND CCOLFEES WHERE CCOLFEES.Cur_Code = cCurCode NO-LOCK NO-ERROR.
     IF NOT AVAILABLE CCOLFEES THEN RETURN "NO-INT-RATE".
   ASSIGN dDefIntRate = CCOLFEES.InterestRate
          dIntRate = dDefIntRate.
   IF cCurCode = cLCurCode THEN DO:
      ASSIGN dDefCostFC = dCostLC 
             dMinStpFC = dMinStpLC.
   END.
   ELSE DO:
      ASSIGN dDefCostFC   = ROUND(dCostLC / dCYRate, nLCurDec)
             dMinStpFC = ROUND(dMinStpLC / dCYRate, nLCurDec).
   END.
   ASSIGN dStpMin = dMinStpFC
          dCostFC = dDefCostFC.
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
DO WITH FRAME MAIN-FRAME:
   IF LL_Edit AND cAction <> "View" THEN
      ENABLE {&LIST-2} LL_ChgFirstOnly.
   ELSE
      DISABLE {&LIST-2} LL_ChgFirstOnly.
   IF cAction <> "View" THEN DO:
      ENABLE {&LIST-3} {&LIST-4}.
      ASSIGN cUser:Label = "User"
             dDate:LABEL = "Date".
   END.
   ELSE DO:
      DISABLE {&LIST-3} {&LIST-4}.
   END.
   IF LL_Negative THEN DO:
      ASSIGN dCostFC = 0
             LL_Charges = no
             LL_ChgFirstOnly = no
             LL_Stamps = no
             dStpRate = 0
             dDefStpRate = 0
             dMinStpFC = 0
             dStpMin = 0.
      
DISABLE LL_Stamps dStpRate dStpMin LL_Charges LL_ChgFirstOnly dCostFC.
      DISPLAY LL_Stamps dStpRate dStpMin LL_Charges LL_ChgFirstOnly dCostFC.
   END.
   IF iLate = 0 THEN
      HIDE iLate.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetHelp MAIN-FRAME 
PROCEDURE SetHelp :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cCurDesc AS CHAR NO-UNDO.
DEF VAR cFormat AS CHAR INIT "->>>,>>>,>>>,>>9.99<" NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN cCurDesc = " " + cCurrency.
   cHelp = "-  Capital: " + TRIM(STRING(dAmount,cFormat)) + cCurDesc + ", Due on: " + STRING(dDueDate,"99/99/9999") + chr(10) +
           (IF NOT LL_ApplyInterest
               THEN "-  Without Interest Application (NS00)"
               ELSE ("-  Interest Application from: " + STRING(dIntDate,"99/99/9999") + chr(10) +
                     "-  Annual Interest Rate: " + TRIM(STRING(dIntRate,">>9.99%")) +
                     " (Y" + RB_IntMode + TRIM(STRING(iSafety,"99")) + ")"
                    )
           ) +
           chr(10) + "-  Operation Charges: " + 
                     (IF dCostFC = 0 
                         THEN "None" 
                         ELSE (TRIM(STRING(dCostFC,cFormat)) + cCurDesc) +
                               (IF LL_ChgFirstOnly
                                   THEN " the First Payment Only."
                                   ELSE " Every Payment.")) +
           chr(10) + "-  Stamps: " + (IF dStpRate = 0 THEN "None" ELSE TRIM(STRING(dStpRate,">9.99%"))) +
           (IF dStpMin > 0 
               THEN (" with a Minimum of: " + TRIM(STRING(dStpMin,cFormat)) + cCurDesc)
               ELSE "").
   IF LL_Round THEN DO:
      cHelp = cHelp + chr(10) + "-  Payment Amounts Rounded Up to: " + TRIM(STRING(iRound,">>>,>>9")) + cCurDesc + ", " +
                      STRING(LL_RoundFinal,"Including/Excluding") + " Final Payment" +
                      (IF LL_RoundFinal THEN " (if Different)." ELSE ".").
   END.
   cHelp = cHelp + 
           chr(10) + "-  First Payment Date: " + dFirstPayment:SCREEN-VALUE.
   cHelp = cHelp + chr(10) + 
           "-  Total Debt: " + TRIM(STRING(dAmount,"->>>,>>>,>>>,>>9.99<")) + cCurDesc + chr(10) +
           "-  Total Interest: " + TRIM(STRING(dTotInterest,"->>>,>>>,>>>,>>9.99<")) + cCurDesc + chr(10) +
           (IF dTotCharges <> 0 
               THEN ("-  Total Charges: " + TRIM(STRING(dTotCharges,"->>>,>>>,>>>,>>9.99<")) + cCurDesc + chr(10))
               ELSE "") +
           (IF dTotStamps <> 0 
               THEN ("-  Total Stamps: " + TRIM(STRING(dTotStamps,"->>>,>>>,>>>,>>9.99<")) + cCurDesc + chr(10))
               ELSE "") +
           "-  Total Payments: " + TRIM(STRING(dTotPayments,"->>>,>>>,>>>,>>9.99<")) + cCurDesc + 
           (IF dTotBoosters <> 0
               THEN (chr(10) + "-  Total Boosters Paid: " + TRIM(STRING(dTotBoosters,"->>>,>>>,>>>,>>9.99<")) + cCurDesc)
               ELSE "").
   DISPLAY cHelp.
   ENABLE cHelp.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTables MAIN-FRAME 
PROCEDURE SetTables :
/*------------------------------------------------------------------------------
  Note: Record 0 UNPDET.DetList have the Following Structure
        CSL(User, Date, time, Original Due Date, Cur_Code, #Payments, 
            FirstPaymentDate, Frequency, FromCode, Manual?, 
            cStamps(YN|dMinStp), 
            cCharges(YN|FY,dCostFC), 
            MinPayment, 
            cRounding(YN|iRound|YN),
            etc...)
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-UNPDET:
       DELETE T-UNPDET.
   END.
   RUN lib\CanDoIt.p ("RSPDET", "VIEW", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "Sorry, but You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "NOT-ALLOWED".
   END.
   RUN lib\CanDoIt.p ("RSPDET", "RUN", OUTPUT LL_Work).
   ASSIGN cAction = (IF LL_Work OR PC_ReferCode = "" THEN PC_Action ELSE "View")
          LL_Edit = no.
   IF cAction <> "View" THEN DO:
      RUN lib\CanDoIt.p ("RSPDET", "MANUAL", OUTPUT LL_Edit).
   END.
   RUN lib\SysParam.p ("_SYSTEM.INI", "MIN-PAYMENT-PCT", OUTPUT dMinPayPct).
   IF RETURN-VALUE <> "" THEN dMinPayPct = 0.

   RUN lib\SysParam.p ("_SYSTEM.INI", "PAYMENT-SAFETY", OUTPUT iDefSafety).
   IF RETURN-VALUE <> "" THEN iDefSafety = 0.

   RUN lib\SysParam.p ("_SYSTEM.INI", "PAYMENT-DAYS-YEAR", OUTPUT iYearDays).
   IF RETURN-VALUE <> "" THEN iYearDays = 365.

   FIND FIRST SYSENV NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SYSENV THEN RETURN "NO-SYSENV".
   ASSIGN cLCurCode = SYSENV.Base_Cur 
          cCCurCode = SYSENV.Budget_Cur.
   FIND CURRENCY WHERE CURRENCY.Cur_Code = cLCurCode NO-LOCK NO-ERROR.
     IF NOT AVAILABLE CURRENCY THEN RETURN "NO-LCUR".
   ASSIGN nLCurDec = CURRENCY.Nbr_Dec.   
   
   MAIN-BRW:SET-REPOSITIONED-ROW(5,"CONDITIONAL").
   
   IF PC_Action = "New" THEN DO:
      ASSIGN cReferCode = "(New)"
             cLinkReferCode = "New#".
      IF PC_ReferCode = "" THEN DO:
         ASSIGN dDueDate = TODAY
                dAmount  = 0
                dAmount:LABEL = "Capital"
                LC_Work  = "".
         FOR EACH CURRENCY NO-LOCK:
             LC_Work = LC_Work + "," + CURRENCY.Cur_Code + " - " +
                                         REPLACE(CURRENCY.Cur_Desc,","," ").
         END.
         ASSIGN CB_Currency:LIST-ITEMS = SUBSTR(LC_Work,2)
                CB_Currency = ENTRY(1,CB_Currency:LIST-ITEMS)
                cCurCode = SUBSTR(CB_Currency,1,2)
                cAction = "New"
                LL_Edit = yes.
      END.
      ELSE DO:
         FIND CODES WHERE CODES.Tbl_Name = "_UNPAID-REFER-CODE"
                      AND CODES.Code = PC_ReferCode NO-LOCK NO-ERROR.
         IF NOT AVAILABLE CODES THEN DO:
            MESSAGE "Cannot Find Unpaid Reference:" PC_ReferCode SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
            RETURN "NO-UNPAID-HDR".
         END.
         IF CODES.Arb_Short = "" OR
            NUM-ENTRIES(CODES.Arb_Short) < 2 OR
            ENTRY(1,CODES.Arb_Short) <> "R" THEN DO:
            MESSAGE "Unpaid Reference:" PC_ReferCode "-" CODES.Eng_Full SKIP(1)
                    "Cannot be Rescheduled!" SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
            RETURN "INVALID-REFERENCE".
         END.
         cLinkReferCode = ENTRY(2,CODES.Arb_Short).
         FIND B-UNPAID WHERE B-UNPAID.ReferCode = PC_ReferCode
                         AND B-UNPAID.SerialNo = PI_SerialNo NO-LOCK NO-ERROR.
         IF NOT AVAILABLE B-UNPAID THEN DO:
            MESSAGE "Cannot Find Header Unpaid Record!" SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
            RETURN "NO-UNPAID-HDR".
         END.
         ASSIGN dDueDate = B-UNPAID.DueDate
                cCurCode = B-UNPAID.Cur_Code
                dAmount  = B-UNPAID.TotalFC - B-UNPAID.PaidFC - B-UNPAID.Discount.
      END.
      ASSIGN cUser = GC_UserID
             dDate = TODAY
             cTime = STRING(TIME,"HH:MM:SS")
             nPayments = 0
             dFirstPayment = ?
             cFrequency = "M"
             CB_Frequency = "Monthly"
             RB_From = "D"
             dIntDate = dDueDate
             LL_ApplyInterest = yes
             LL_Manual = no
             dTotInterest = 0
             dTotFinal = 0.

      RUN lib\SysParam.p ("_SYSTEM.INI", "COST-PER-PAYMENT", OUTPUT dCostLC).
       IF RETURN-VALUE <> "" THEN dCostLC = 0.
      RUN lib\SysParam.p ("_SYSTEM.INI", "STP-RATE-PAYMENT", OUTPUT dDefStpRate).
       IF RETURN-VALUE <> "" THEN dDefStpRate = 0.
       dStpRate = dDefStpRate.
      RUN lib\SysParam.p ("_SYSTEM.INI", "STP-MAX-PAYMENT", OUTPUT dMinStpLC).
       IF RETURN-VALUE <> "" THEN dMinStpLC = 0.
      RUN lib\GetCYRat.p (dDate, cCurCode, OUTPUT dCYRate).
       IF RETURN-VALUE <> "" THEN RETURN "NO-CY-RATE".
      RUN SetCYValues.
      IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
   END.
   ELSE DO:
      cReferCode = PC_ReferCode + " " + TRIM(STRING(PI_SerialNo,">>>,>>>,>>9")).
      FIND B-UNPDET WHERE B-UNPDET.ReferCode = PC_ReferCode
                      AND B-UNPDET.SerialNo  = PI_SerialNo 
                      AND B-UNPDET.DetSeq = 0 NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-UNPDET THEN DO:
         MESSAGE "Cannot Find Header Record!" SKIP(1)
                 "Ref:" PC_ReferCode "/" PI_SerialNo SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "NO-DET-HDR".
      END.
      ASSIGN dOrgAmount = B-UNPDET.OrgAmtFC
             dTotInterest = B-UNPDET.InterestFC
             dTotFinal = B-UNPDET.TotalFC.
      FIND B-UNPAID WHERE B-UNPAID.ReferCode = B-UNPDET.ReferCode
                      AND B-UNPAID.SerialNo  = B-UNPDET.SerialNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-UNPAID THEN DO:
         MESSAGE "Cannot Find Header Unpaid Record!" SKIP(1)
                 "Ref:" B-UNPDET.ReferCode "/" B-UNPDET.SerialNo SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "NO-UNP-HDR".
      END.                            
      ASSIGN cUser = ENTRY(1,B-UNPDET.DetList)
             dDate = DATE(ENTRY(2,B-UNPDET.DetList))
             cTime = ENTRY(3,B-UNPDET.DetList)
             dDueDate = DATE(ENTRY(4,B-UNPDET.DetList))
             cCurCode = ENTRY(5,B-UNPDET.DetList)
             nPayments = INTEGER(ENTRY(6,B-UNPDET.DetList))
             dFirstPayment = DATE(ENTRY(7,B-UNPDET.DetList))
             cFrequency = ENTRY(8,B-UNPDET.DetList)
               CB_Frequency = ENTRY(INDEX("WBMQHY", cFrequency),CB_Frequency:LIST-ITEMS)
             RB_From = ENTRY(9,B-UNPDET.DetList)
             LL_Manual = (ENTRY(10,B-UNPDET.DetList) = "yes")
             LC_Work = ENTRY(11,B-UNPDET.DetList)
               LL_Stamps = (ENTRY(1,LC_Work,"|") = "Y")
               dStpMin = DECIMAL(ENTRY(2,LC_Work,"|"))
             LC_Work = ENTRY(12,B-UNPDET.DetList)
               LL_Charges = (ENTRY(1,LC_Work,"|") = "Y")
               LL_ChgFirstOnly = (ENTRY(2,LC_Work,"|") = "Y")
               dCostFC = DECIMAL(ENTRY(3,LC_Work,"|"))
             dMinPayPct = DECIMAL(ENTRY(13,B-UNPDET.DetList))
             LC_Work = ENTRY(14,B-UNPDET.DetList)
               LL_Round = (ENTRY(1,LC_Work,"|") = "Y")
               iRound = INTEGER(ENTRY(2,LC_Work,"|"))
               LL_RoundFinal = (ENTRY(3,LC_Work,"|") = "Y")
             LL_ApplyInterest = (SUBSTR(B-UNPDET.InterestMode,1,1) = "Y")
                RB_IntMode = SUBSTR(B-UNPDET.InterestMode,2,1)
                iSafety = INTEGER(SUBSTR(B-UNPDET.InterestMode,3))
             dIntDate = (IF RB_From = "D" THEN dDueDate ELSE dDate)
             dIntRate = B-UNPDET.IntRate 
             dCostFC = B-UNPDET.OpCostFC 
             dStampsFC = B-UNPDET.StampsFC 
             dStpRate = B-UNPDET.StampsRate
             dAmount  = B-UNPDET.OrgAmtFC
             dTotInterest = B-UNPDET.InterestFC
             dTotFinal = B-UNPDET.TotalFC.
      
      FOR EACH UNPDET WHERE UNPDET.ReferCode = PC_ReferCode
                        AND UNPDET.SerialNo  = PI_SerialNo 
                        AND UNPDET.DetSeq > 0 NO-LOCK,
          EACH UNPAID WHERE UNPAID.ReferCode = UNPDET.DetReferCode
                        AND UNPAID.SerialNo  = UNPDET.DetSerialNo NO-LOCK:
          CREATE T-UNPAID.
          BUFFER-COPY   UNPAID
                   TO T-UNPAID.
          CREATE T-UNPDET.
          BUFFER-COPY   UNPDET
                   TO T-UNPDET.
      END.
      IF LL_Round THEN DO:
         DISPLAY iRound LL_RoundFinal WITH FRAME MAIN-FRAME.
      END.
      cAction = "View".
   END.
   
   FIND CURRENCY WHERE CURRENCY.Cur_Code = cCurCode NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN RETURN "ERROR".
   ASSIGN cCurrency = CURRENCY.Cur_Short
          nFCurDec  = CURRENCY.Nbr_Dec
          dCostFC:LABEL = "/" + cCurrency
          iLate = MAXIMUM(0, dDate - dDueDate)
          LL_Negative = (dAmount < 0)
          iDaysYear = (IF LL_Negative THEN iYearDays ELSE 365)
          T-UNPDET.TotalFC:READ-ONLY IN BROWSE MAIN-BRW = yes
          T-UNPAID.DueDate:READ-ONLY IN BROWSE MAIN-BRW = yes
          T-UNPDET.OrgAmtFC:LABEL IN BROWSE MAIN-BRW = " Capital!Amount /" + cCurrency
          T-UNPDET.TotalFC:LABEL IN BROWSE MAIN-BRW = " Payment!Amount /" + cCurrency
          T-UNPDET.BoosterFC:LABEL IN BROWSE MAIN-BRW = " Booster!Amount /" + cCurrency.

   {insur\GetRound.i cCurCode LI_RoundMaxFC}

   IF iLate = 0 THEN DO:
      ASSIGN LL_Work = RB_From:DISABLE("Today").
   END.
   IF PC_ReferCode = "" THEN RETURN "".

   RUN lib\GetPName.p (B-UNPAID.PIN, no, OUTPUT cPayer).
   RUN lib\GetURef.p (B-UNPAID.ReferCode, no, OUTPUT cUnpRef).
   IF RETURN-VALUE <> "" THEN RETURN "NO-UREF".
   ASSIGN cTable   = ENTRY(2, cUnpRef)
          cUnpCode = ENTRY(3, cUnpRef)
          cDetails = (IF B-UNPAID.Product <> ""
                         THEN ("Policy No: " + TRIM(B-UNPAID.Product) + "/" + TRIM(STRING(B-UNPAID.Policy_No)) + " ")
                         ELSE "") +
                     ENTRY(1, cUnpRef).

   IF INDEX("SP", cUnpCode) > 0 THEN DO:
      CASE cTable:
           WHEN "SUBFYL" THEN DO:
                FIND SUBFYL WHERE SUBFYL.Sub_SerNo = B-UNPAID.SerialNo NO-LOCK NO-ERROR.
                IF NOT AVAILABLE SUBFYL THEN RETURN "NO-SUBFYL".
                cDetails = cDetails + 
                           (IF SUBFYL.Endors_No > 0 
                               THEN ((IF SUBFYL.Sub_Type = "3"
                                         THEN " - Renewal# "
                                         ELSE " - Endorsement# ") + TRIM(STRING(SUBFYL.Endors_No)))
                               ELSE "").
            END.
           WHEN "CLAIMDET" THEN DO:
                FIND CLAIMDET WHERE CLAIMDET.ClaimSerial = B-UNPAID.SerialNo NO-LOCK NO-ERROR.
                IF NOT AVAILABLE CLAIMDET THEN RETURN "NO-CLAIMDET".
                FIND CLAIMS WHERE CLAIMS.ClaimSerNo = CLAIMDET.ClaimSerNo NO-LOCK NO-ERROR.
                IF NOT AVAILABLE CLAIMS THEN RETURN "NO-CLAIMS".
                cDetails = cDetails + " Claim:" +
                           STRING(CLAIMS.Sub_Journal,"XX/") + 
                           STRING(CLAIMS.ClaimYear,"9999") + "/" +
                           TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")).
            END.
      END CASE.
   END.
   ELSE DO:
      CASE cUnpCode:
           WHEN "A" THEN DO:
                cDetails = cDetails + " Ref: " + 
                           B-UNPAID.ReferCode + " " + TRIM(STRING(B-UNPAID.SerialNo)).
            END.
           WHEN "C" THEN DO:
                IF B-UNPAID.Col_Code <> "" THEN DO:
                   RUN lib\GetAName.p (SUBSTR(B-UNPAID.Col_Code,2), no, OUTPUT LC_Work).
                   cDetails = cDetails + ": " + B-UNPAID.Col_Code + "-" + LC_Work.
                END.
            END.
           WHEN "M" THEN DO:
                FIND INVOICES WHERE INVOICES.ReferCode = SUBSTR(B-UNPAID.Col_Code,2)
                                AND INVOICES.SerialNo  = B-UNPAID.SerialNo NO-LOCK NO-ERROR.
                IF NOT AVAILABLE INVOICES THEN RETURN "NO-INVOICE".
                cDetails = cDetails + ": " + B-UNPAID.Col_Code + 
                           TRIM(STRING(B-UNPAID.SerialNo,">>>>>>>>9")) +
                           " Reference: " + INVOICES.Reference.
            END.
      END CASE.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData MAIN-FRAME 
PROCEDURE ValidateData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF PC_ReferCode = "" AND
      dAmount = 0 THEN DO:
      RUN ErrMsg("Please Define Capital Amount!").
      APPLY "ENTRY" TO dAmount.
      RETURN "ERROR".
   END.
   IF dPayment:BGCOLOR = 14 THEN
      dPayment:SCREEN-VALUE = "0".
   IF nPayments:BGCOLOR = 14 THEN
      nPayments:SCREEN-VALUE = "0".
   ASSIGN {&LIST-2}
          {&LIST-3} iRound
          cHelp = ""
          iRate = (dIntRate / 100) / iDaysYear.
   ASSIGN cFrequency = SUBSTR(CB_Frequency,1,1).
   
   IF RB_From = "D" THEN
      dIntDate = dDueDate.
   ELSE
      dIntDate = dDate.
   IF NOT LL_Manual THEN DO:
      IF dPayment <> 0 THEN DO:
         IF (dPayment > 0 AND dAmount < 0) OR
            (dPayment < 0 AND dAmount > 0) THEN DO:
            RUN ErrMsg ("Payment Should have Same Sign as the Debt Amount!").
            APPLY "ENTRY" TO dPayment.
            RETURN "ERROR".
         END.
         IF ABSOLUTE(dPayment) >= ABSOLUTE(dAmount) THEN DO:
            RUN ErrMsg ("Are you Serious?" + chr(10) + chr(10) + 
                        "Payment Should be < than the " + dAmount:TOOLTIP + " Amount!").
            APPLY "ENTRY" TO dPayment.
            RETURN "ERROR".
         END.
         LD_Work = ROUND(ABSOLUTE(dAmount) * dMinPayPct / 100, 0).
         IF dMinPayPct > 0 AND
            ABSOLUTE(dPayment) < LD_Work THEN DO:
            LD_Work = LD_Work * (IF LL_Negative THEN -1 ELSE 1).
            RUN ErrMsg ("Payment Amount Should be Minimum: " + 
                        TRIM(STRING(LD_Work,"->>>,>>>,>>>,>>9.99<")) + " " + cCurrency).
            APPLY "ENTRY" TO dPayment.
            RETURN "ERROR".
         END.
         IF (dPayment > 0 AND LL_Negative) OR
             (dPayment < 0 AND NOT LL_Negative) THEN DO:
            RUN ErrMsg ("Invalid Payment Amount," + chr(10) +
                        "Discrepancy with Original Amount!").
            APPLY "ENTRY" TO dPayment.
            RETURN "ERROR".
         END.
         IF nPayments > 0 THEN DO:
            RUN ErrMsg ("Define Either the Payment or the Nbr of Payments. Not Both!").
            APPLY "ENTRY" TO dPayment.
            RETURN "ERROR".
         END.
      END.
      ELSE DO:
         IF nPayments = 0 THEN DO:
            RUN ErrMsg ("I need to have either the Payment or the Nbr of Payments!").
            APPLY "ENTRY" TO dPayment.
            RETURN "ERROR".
         END.
         IF RB_From = "T" AND
            nPayments < 2 THEN DO:
            RUN ErrMsg ("Well, Why bother?" + chr(10) + chr(10) + 
                        "Just " + STRING(LL_Negative,"Pay/Cash") + " the FD Amount!").
            APPLY "ENTRY" TO nPayments.
            RETURN "ERROR".
         END.
      END.
   END.
   IF LL_SetFirst THEN 
      dFirstPayment = ?.
   IF dFirstPayment <> ? THEN DO:
      IF dFirstPayment < dDueDate OR
         dFirstPayment < TODAY THEN DO:
         RUN ErrMsg ("Invalid First Payment Date," + chr(10) +
                     "Discrepancy with Due Date &/or Today's Date!").
         APPLY "ENTRY" TO dFirstPayment.
         RETURN "ERROR".
      END.
      nMonths = INTEGER(ENTRY(INDEX("WBMQHY", cFrequency),"0,0,1,3,6,12")).
   END.
   ELSE DO:
      ASSIGN dFirstPayment = MAXIMUM(dDate, dDueDate)
             LI_Work = INDEX("WB",cFrequency).
      IF LI_Work > 0 THEN DO:
         ASSIGN dFirstPayment = dFirstPayment + (7 * LI_Work).
      END.
      ELSE DO:
         nMonths = INTEGER(ENTRY(INDEX("MQHY", cFrequency),"1,3,6,12")).
         RUN lib\AddMth.p (INPUT-OUTPUT dFirstPayment, nMonths).
      END.
      DISPLAY dFirstPayment.
   END.
   IF LL_ApplyInterest AND
      dIntRate = 0 THEN DO:
      RUN ErrMsg ("Invalid Interest Rate," + chr(10) +
                  "Discrepancy with Interest Mode!").
      APPLY "ENTRY" TO dIntRate.
      RETURN "ERROR".
   END.
   /*
   IF LL_Round THEN DO:
      IF iRound > LI_RoundMaxFC THEN DO:
         RUN ErrMsg ("Invalid Rounding Value," + chr(10) + chr(10) +
                     "Maximum Rounding Up for " + cCurrency + " is: " + TRIM(STRING(LI_RoundMaxFC,">>>,>>9"))).
         APPLY "ENTRY" TO iRound.
         RETURN "ERROR".
      END.
   END.
   */
   ASSIGN LD_Work = 0
          LD_Date = TODAY - 1.
   IF LL_Manual THEN DO:
      FOR EACH T-UNPDET NO-LOCK,
          EACH T-UNPAID WHERE T-UNPAID.ReferCode = T-UNPDET.DetReferCode
                          AND T-UNPAID.SerialNo  = T-UNPDET.DetSerialNo:
          IF T-UNPDET.TotalFC = 0 THEN DO:
             RUN ErrMsg ("Payment# " + TRIM(STRING(T-UNPDET.DetSeq)) + 
                         " have a NIL Payment Amount!").
             REPOSITION MAIN-BRW TO RECID RECID(T-UNPDET) NO-ERROR.
             APPLY "ENTRY" TO MAIN-BRW.
             RETURN "ERROR".
          END.
          IF dMinPayPct > 0 THEN DO:
             LD_Work = ROUND(ABSOLUTE(T-UNPDET.TotalFC) * dMinPayPct / 100, 0).
            IF ABSOLUTE(T-UNPDET.TotalFC) < LD_Work THEN DO:
               LD_Work = LD_Work * (IF LL_Negative THEN -1 ELSE 1).
               RUN ErrMsg ("Payment# " + TRIM(STRING(T-UNPDET.DetSeq)) + 
                           " have a Payment Amount: " + TRIM(STRING(T-UNPDET.TotalFC,"->>>,>>>,>>>,>>9.99<")) +
                           " that is Less than the Minimum Payment Amount: " +
                              TRIM(STRING(LD_Work,"->>>,>>>,>>>,>>9.99<")) + " " + cCurrency). 
               APPLY "ENTRY" TO MAIN-BRW.
               RETURN "ERROR".
            END.
         END.

          IF (T-UNPDET.TotalFC > 0 AND LL_Negative) OR
             (T-UNPDET.TotalFC < 0 AND NOT LL_Negative) THEN DO:
             RUN ErrMsg ("Payment# " + TRIM(STRING(T-UNPDET.DetSeq)) + 
                         " have an INVALID Payment Amount: " + TRIM(STRING(T-UNPDET.TotalFC,"->>>,>>>,>>>,>>9.99<")) + chr(10) +
                         "Remember? You're supposed to be " +
                         STRING(LL_Negative,"Paying/Collecting") + ", so" + chr(10) + chr(10) +
                         "All Amounts must be " + STRING(LL_Negative,"Negative/Positive") + ", Right?").
             REPOSITION MAIN-BRW TO RECID RECID(T-UNPDET) NO-ERROR.
             APPLY "ENTRY" TO MAIN-BRW.
             RETURN "ERROR".
          END.
          IF T-UNPAID.DueDate = ? OR
             T-UNPAID.DueDate < dIntDate THEN DO:
             RUN ErrMsg ("Payment# " + TRIM(STRING(T-UNPDET.DetSeq)) + 
                         " have an Invalid Due Date!" + chr(10) + chr(10) +
                         "Must be > " + STRING(dIntDate,"99/99/9999")).
             REPOSITION MAIN-BRW TO RECID RECID(T-UNPDET) NO-ERROR.
             APPLY "ENTRY" TO MAIN-BRW.
             RETURN "ERROR".
          END.
          ELSE DO:
             IF T-UNPAID.DueDate < LD_Date THEN DO:
                RUN ErrMsg ("Payment# " + TRIM(STRING(T-UNPDET.DetSeq)) + 
                            " have an Invalid Due Date: " + STRING(T-UNPAID.DueDate,"99/99/9999") + chr(10) +
                            "that is Behind the Previous Payment's Due Date: " + STRING(LD_Date,"99/99/9999")).
                REPOSITION MAIN-BRW TO RECID RECID(T-UNPDET) NO-ERROR.
                APPLY "ENTRY" TO MAIN-BRW.
                RETURN "ERROR".
             END.
          END.
          ASSIGN LD_Date = T-UNPAID.DueDate
                 LD_Work = LD_Work + T-UNPDET.OrgAmtFC.
      END. 
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

