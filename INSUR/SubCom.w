&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\AgtBord.w
 Description: Agent Commissions Bordereaux
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           subcom
&SCOPED-DEFINE MAIN-TABLE       COMFILE

/* &SCOPED-DEFINE CAPS-LIST        */
/* &SCOPED-DEFINE RETURN-LIST      */
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE DQNO-HELP        yes


{incl\TM-InitX.i}

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF       PARAMETER  BUFFER SUBFYL FOR SUBFYL.
 DEF INPUT PARAMETER  WIN-HANDLE  AS WIDGET-HANDLE NO-UNDO.
&ELSE
 FIND LAST SUBFYL  NO-LOCK NO-ERROR.
&ENDIF

DEF VAR PC_AgtCode   AS CHAR INIT "B020" NO-UNDO.
DEF VAR P_Action     AS CHAR INIT "View"  NO-UNDO.
DEF VAR MAIN-REC     AS RECID             NO-UNDO.
DEF VAR LI_Month     AS INT               NO-UNDO.
DEF VAR LI_YearMonth AS INT               NO-UNDO.
DEF VAR LC_Months    AS CHAR              NO-UNDO.
DEF VAR LC_BordCur   AS CHAR              NO-UNDO.
DEF VAR LC_Work1     AS CHAR              NO-UNDO.
DEF VAR LC_FromCur   AS CHAR              NO-UNDO.
DEF VAR LC_ToCur     AS CHAR              NO-UNDO.
DEF VAR LC_FromType  AS CHAR              NO-UNDO.
DEF VAR LC_ToType    AS CHAR              NO-UNDO.
DEF VAR LC_Focus     AS CHAR              NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME COMFIL-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES COMFILE CURRENCY

/* Definitions for BROWSE COMFIL-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-COMFIL-BRW COMFILE.Agt_Code COMFILE.ComValue ~
entry(INDEX("0123456ABC",COMFILE.RecType),"Commission,Introd.Com,Override,Adjustment,Stamp/Tax,Adv/Com.,,Com.Cancel,Introd.Cancel,Override Cancel") ~
COMFILE.ComSerNo CURRENCY.Cur_Short (COMFILE.PolYear + 1) ~
(IF (COMFILE.Agt_Code = COMFILE.SrcAgt) THEN ("") ELSE (COMFILE.SrcAgt)) ~
(IF (COMFILE.ComRate + COMFILE.IntRate + COMFILE.OvrRate) = 0 THEN ("") ELSE (String(COMFILE.ComRate + COMFILE.IntRate + COMFILE.OvrRate,">>>9.99%"))) ~
(IF (COMFILE.AppliedRate = 0) THEN ("") ELSE (String(COMFILE.AppliedRate,">>>9.99%"))) ~
(COMFILE.FC_ComAmt + COMFILE.FC_Discount) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-COMFIL-BRW COMFILE.ComSerNo 
&Scoped-define ENABLED-TABLES-IN-QUERY-COMFIL-BRW COMFILE
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-COMFIL-BRW COMFILE
&Scoped-define QUERY-STRING-COMFIL-BRW FOR EACH COMFILE ~
      WHERE COMFILE.ComSerNo    = SUBFYL.Sub_SerNo NO-LOCK, ~
      EACH CURRENCY OF COMFILE NO-LOCK
&Scoped-define OPEN-QUERY-COMFIL-BRW OPEN QUERY COMFIL-BRW FOR EACH COMFILE ~
      WHERE COMFILE.ComSerNo    = SUBFYL.Sub_SerNo NO-LOCK, ~
      EACH CURRENCY OF COMFILE NO-LOCK.
&Scoped-define TABLES-IN-QUERY-COMFIL-BRW COMFILE CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-COMFIL-BRW COMFILE
&Scoped-define SECOND-TABLE-IN-QUERY-COMFIL-BRW CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-COMFIL-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Done COMFIL-BRW 
&Scoped-Define DISPLAYED-FIELDS COMFILE.FC_Discount COMFILE.PolDuration 
&Scoped-define DISPLAYED-TABLES COMFILE
&Scoped-define FIRST-DISPLAYED-TABLE COMFILE
&Scoped-Define DISPLAYED-OBJECTS LC_AgtCode LC_AgentName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-3 RECT-8 RECT-7 SUBFYL.Pay_Mode SUBFYL.Who_Pays ~
LC_Refer POLCOM.PIN LC_HolderName POLCOM.InsPIN LC_InsuredName LI_SerialNo ~
COMFILE.FC_Discount SUBFYL.Endors_No SUBFYL.Inception COMFILE.PolDuration ~
LC_CYDesc SUBFYL.Expiry SUBFYL.FC_Net SUBFYL.FC_Total LD_TotalDisc LC_Paid ~
LC_Paidby 
&Scoped-define List-6 COMADV.AdvDate LI_SerialNo COMADV.AdjDetails ~
LC_AgtCode LC_AgentName LC_AgtLevel COMFILE.FC_Discount LC_SrcAgt ~
LC_SrcName SUBFYL.Endors_No SUBFYL.Inception COMFILE.PolDuration LC_CYDesc ~
SUBFYL.Expiry SUBFYL.FC_Net LC_CYDesc1 SUBFYL.FC_Total LD_TotalDisc 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "&Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE VARIABLE LC_AgentName AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 54.4 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgtCode AS CHARACTER FORMAT " X(4)":U INITIAL "0" 
     LABEL "Agent" 
      VIEW-AS TEXT 
     SIZE 8.8 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_AgtLevel AS CHARACTER FORMAT " X(256)":U 
     LABEL "Level" 
      VIEW-AS TEXT 
     SIZE 20.6 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CYDesc AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 11 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_CYDesc1 AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 11 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_HolderName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 64 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 64 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Paid AS CHARACTER FORMAT " X(256)":U INITIAL "Paid" 
      VIEW-AS TEXT 
     SIZE 6.2 BY .76
     BGCOLOR 0 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Paidby AS CHARACTER FORMAT " X(256)":U INITIAL "By" 
      VIEW-AS TEXT 
     SIZE 5.2 BY .76
     BGCOLOR 0 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Refer AS CHARACTER FORMAT " X(256)":U 
     LABEL "Policy No" 
      VIEW-AS TEXT 
     SIZE 54 BY .62
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_SrcAgt AS CHARACTER FORMAT " X(256)":U 
     LABEL "Source" 
      VIEW-AS TEXT 
     SIZE 9.6 BY .62 TOOLTIP "Source Agent"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_SrcName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 64 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_TotalDisc AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Discount" 
      VIEW-AS TEXT 
     SIZE 21.8 BY .62
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LI_SerialNo AS INTEGER FORMAT " >>>,>>>,>>9" INITIAL 0 
     LABEL "Serial#" 
      VIEW-AS TEXT 
     SIZE 14.8 BY .62
     BGCOLOR 15 FGCOLOR 4 .

DEFINE RECTANGLE DETAILS-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 102.4 BY 10.76.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.8 BY 3.52.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15 BY 3.52.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY COMFIL-BRW FOR 
      COMFILE, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE COMFIL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS COMFIL-BRW MAIN-WIN _STRUCTURED
  QUERY COMFIL-BRW NO-LOCK DISPLAY
      COMFILE.Agt_Code FORMAT "ANNN":U
      COMFILE.ComValue FORMAT "999999":U
      entry(INDEX("0123456ABC",COMFILE.RecType),"Commission,Introd.Com,Override,Adjustment,Stamp/Tax,Adv/Com.,,Com.Cancel,Introd.Cancel,Override Cancel") COLUMN-LABEL "Record type" FORMAT "X(15)":U
            COLUMN-FGCOLOR 1 COLUMN-FONT 4
      COMFILE.ComSerNo COLUMN-LABEL "Reference#" FORMAT ">>>>>>>>9":U
      CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(6)":U
      (COMFILE.PolYear + 1) COLUMN-LABEL "Yr" FORMAT ">>":U
      (IF (COMFILE.Agt_Code = COMFILE.SrcAgt) THEN ("") ELSE (COMFILE.SrcAgt)) COLUMN-LABEL "Source" FORMAT "X(4)":U
      (IF (COMFILE.ComRate + COMFILE.IntRate + COMFILE.OvrRate) = 0 THEN ("") ELSE (String(COMFILE.ComRate + COMFILE.IntRate + COMFILE.OvrRate,">>>9.99%"))) COLUMN-LABEL "T/Com%" FORMAT "X(7)":U
      (IF (COMFILE.AppliedRate = 0) THEN ("") ELSE (String(COMFILE.AppliedRate,">>>9.99%"))) COLUMN-LABEL "Com. %" FORMAT "X(7)":U
            WIDTH 8.6
      (COMFILE.FC_ComAmt + COMFILE.FC_Discount) COLUMN-LABEL "Due Amount" FORMAT "->>>>>>,>>>,>>9.99<":U
            WIDTH 23
  ENABLE
      COMFILE.ComSerNo
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 102.4 BY 9.14
         BGCOLOR 15 FGCOLOR 4 FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Reports AT ROW 1.14 COL 93.2 HELP
          "Reports"
     B_Done AT ROW 1.14 COL 100 HELP
          "Done"
     COMFIL-BRW AT ROW 3.38 COL 2.6 HELP
          "Commission Bordereau Details"
     SUBFYL.Pay_Mode AT ROW 20.05 COL 4.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Cash/Check", "C":U,
"in Account", "A":U,
"Bank Order", "B":U,
"Credit Card", "K":U
          SIZE 16 BY 3.19 TOOLTIP "Payment Mode"
          FGCOLOR 4 FONT 4
     SUBFYL.Who_Pays AT ROW 20.19 COL 22.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Client", "C":U,
"Agent", "A":U,
"3rd Party", "3":U
          SIZE 12.6 BY 2.57 TOOLTIP "Payer"
          FGCOLOR 1 FONT 4
     LC_Refer AT ROW 1.1 COL 12 COLON-ALIGNED
     POLCOM.PIN AT ROW 1.86 COL 12 COLON-ALIGNED
          LABEL "P/Holder" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 15 FGCOLOR 1 
     LC_HolderName AT ROW 1.86 COL 26 COLON-ALIGNED NO-LABEL
     POLCOM.InsPIN AT ROW 2.62 COL 12 COLON-ALIGNED FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 15 FGCOLOR 1 
     LC_InsuredName AT ROW 2.62 COL 26 COLON-ALIGNED NO-LABEL
     COMADV.AdvDate AT ROW 13.14 COL 63.6 COLON-ALIGNED
          LABEL "Dated"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 15 FGCOLOR 4 
     LI_SerialNo AT ROW 13.14 COL 87 COLON-ALIGNED
     COMADV.AdjDetails AT ROW 13.81 COL 17.2 COLON-ALIGNED FORMAT " X(80)"
           VIEW-AS TEXT 
          SIZE 78 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LC_AgtCode AT ROW 14.52 COL 17.4 COLON-ALIGNED
     LC_AgentName AT ROW 14.52 COL 28.8 NO-LABEL
     LC_AgtLevel AT ROW 15.19 COL 39.6 COLON-ALIGNED
     COMFILE.FC_Discount AT ROW 15.19 COL 80 COLON-ALIGNED
          LABEL "Disc/Share" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 21.8 BY .62
          BGCOLOR 7 FGCOLOR 15 
     LC_SrcAgt AT ROW 15.86 COL 17.2 COLON-ALIGNED
     LC_SrcName AT ROW 15.86 COL 31.2 COLON-ALIGNED NO-LABEL
     SUBFYL.Endors_No AT ROW 16.52 COL 17.2 COLON-ALIGNED
          LABEL "End/Rcpt" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 15 FGCOLOR 1 
     SUBFYL.Inception AT ROW 16.52 COL 39.6 COLON-ALIGNED
          LABEL "From"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Inception"
          BGCOLOR 15 FGCOLOR 1 
     COMFILE.PolDuration AT ROW 16.52 COL 67.2 COLON-ALIGNED
          LABEL "#Yrs" FORMAT " >9"
           VIEW-AS TEXT 
          SIZE 5.6 BY .62 TOOLTIP "Period in years"
          BGCOLOR 15 FGCOLOR 1 
     LC_CYDesc AT ROW 16.52 COL 79.2 COLON-ALIGNED NO-LABEL
     SUBFYL.Expiry AT ROW 17.19 COL 39.6 COLON-ALIGNED
          LABEL "To"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Expiry"
          BGCOLOR 15 FGCOLOR 1 
     SUBFYL.FC_Net AT ROW 17.19 COL 79.2 COLON-ALIGNED
          LABEL "Net Premium" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 21.8 BY .62
          BGCOLOR 15 FGCOLOR 4 
     LC_CYDesc1 AT ROW 17.86 COL 79.2 COLON-ALIGNED NO-LABEL
     SUBFYL.FC_Total AT ROW 17.86 COL 79.2 COLON-ALIGNED
          LABEL "Total Premium" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 21.8 BY .62
          BGCOLOR 15 FGCOLOR 4 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 105.2 BY 22.86
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LD_TotalDisc AT ROW 18.52 COL 79.2 COLON-ALIGNED
     LC_Paid AT ROW 19.19 COL 1.4 COLON-ALIGNED NO-LABEL
     LC_Paidby AT ROW 19.19 COL 19.6 COLON-ALIGNED NO-LABEL
     RECT-8 AT ROW 19.91 COL 21.6
     RECT-7 AT ROW 19.91 COL 3.4
     DETAILS-RECT AT ROW 12.91 COL 2.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 105.2 BY 22.86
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
         TITLE              = "Subscription's Commission"
         COLUMN             = 59.6
         ROW                = 8.29
         HEIGHT             = 22.86
         WIDTH              = 105.8
         MAX-HEIGHT         = 33.29
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 33.29
         VIRTUAL-WIDTH      = 204.8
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
/* SETTINGS FOR FRAME MAIN-FRAME
   NOT-VISIBLE                                                          */
/* BROWSE-TAB COMFIL-BRW B_Done MAIN-FRAME */
/* SETTINGS FOR FILL-IN COMADV.AdjDetails IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6 EXP-FORMAT                                    */
/* SETTINGS FOR FILL-IN COMADV.AdvDate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6 EXP-LABEL                                     */
/* SETTINGS FOR BUTTON B_Reports IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE DETAILS-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SUBFYL.Endors_No IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 6 EXP-LABEL EXP-FORMAT                        */
/* SETTINGS FOR FILL-IN SUBFYL.Expiry IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 6 EXP-LABEL                                   */
/* SETTINGS FOR FILL-IN COMFILE.FC_Discount IN FRAME MAIN-FRAME
   NO-ENABLE 3 6 EXP-LABEL EXP-FORMAT                                   */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Net IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 6 EXP-LABEL EXP-FORMAT                        */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Total IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 6 EXP-LABEL EXP-FORMAT                        */
/* SETTINGS FOR FILL-IN SUBFYL.Inception IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 6 EXP-LABEL                                   */
/* SETTINGS FOR FILL-IN POLCOM.InsPIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 EXP-FORMAT                                    */
/* SETTINGS FOR FILL-IN LC_AgentName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 6                                                  */
/* SETTINGS FOR FILL-IN LC_AgtCode IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LC_AgtLevel IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
/* SETTINGS FOR FILL-IN LC_CYDesc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 6                                             */
/* SETTINGS FOR FILL-IN LC_CYDesc1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
/* SETTINGS FOR FILL-IN LC_HolderName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
/* SETTINGS FOR FILL-IN LC_Paid IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
/* SETTINGS FOR FILL-IN LC_Paidby IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
/* SETTINGS FOR FILL-IN LC_Refer IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
/* SETTINGS FOR FILL-IN LC_SrcAgt IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
/* SETTINGS FOR FILL-IN LC_SrcName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
/* SETTINGS FOR FILL-IN LD_TotalDisc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 6                                             */
/* SETTINGS FOR FILL-IN LI_SerialNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 6                                             */
/* SETTINGS FOR RADIO-SET SUBFYL.Pay_Mode IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
/* SETTINGS FOR FILL-IN POLCOM.PIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN COMFILE.PolDuration IN FRAME MAIN-FRAME
   NO-ENABLE 3 6 EXP-LABEL EXP-FORMAT                                   */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR RADIO-SET SUBFYL.Who_Pays IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE COMFIL-BRW
/* Query rebuild information for BROWSE COMFIL-BRW
     _TblList          = "ims.COMFILE,ims.CURRENCY OF ims.COMFILE"
     _Options          = "NO-LOCK"
     _Where[1]         = "COMFILE.ComSerNo    = SUBFYL.Sub_SerNo"
     _FldNameList[1]   = ims.COMFILE.Agt_Code
     _FldNameList[2]   = ims.COMFILE.ComValue
     _FldNameList[3]   > "_<CALC>"
"entry(INDEX(""0123456ABC"",COMFILE.RecType),""Commission,Introd.Com,Override,Adjustment,Stamp/Tax,Adv/Com.,,Com.Cancel,Introd.Cancel,Override Cancel"")" "Record type" "X(15)" ? ? 1 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.COMFILE.ComSerNo
"COMFILE.ComSerNo" "Reference#" ">>>>>>>>9" "integer" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/Y" "X(6)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"(COMFILE.PolYear + 1)" "Yr" ">>" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"(IF (COMFILE.Agt_Code = COMFILE.SrcAgt) THEN ("""") ELSE (COMFILE.SrcAgt))" "Source" "X(4)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > "_<CALC>"
"(IF (COMFILE.ComRate + COMFILE.IntRate + COMFILE.OvrRate) = 0 THEN ("""") ELSE (String(COMFILE.ComRate + COMFILE.IntRate + COMFILE.OvrRate,"">>>9.99%"")))" "T/Com%" "X(7)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > "_<CALC>"
"(IF (COMFILE.AppliedRate = 0) THEN ("""") ELSE (String(COMFILE.AppliedRate,"">>>9.99%"")))" "Com. %" "X(7)" ? ? ? ? ? ? ? no ? no no "8.6" yes no no "U" "" ""
     _FldNameList[10]   > "_<CALC>"
"(COMFILE.FC_ComAmt + COMFILE.FC_Discount)" "Due Amount" "->>>>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no "23" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE COMFIL-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON CTRL-C OF FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   IF LC_Focus = "C" THEN
      RUN PrintDetails.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COMFIL-BRW
&Scoped-define SELF-NAME COMFIL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COMFIL-BRW MAIN-WIN
ON ENTRY OF COMFIL-BRW IN FRAME MAIN-FRAME
DO:
   HIDE {&LIST-1}.
   ASSIGN LC_Focus = "C".
   RUN OVC-COMFIL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COMFIL-BRW MAIN-WIN
ON VALUE-CHANGED OF COMFIL-BRW IN FRAME MAIN-FRAME
DO:
    RUN OVC-COMFIL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
/* HOUSEKEEPING Code */
PC_AgtCode = subfyl.agt_code.
FIND AGENTS WHERE AGENTS.Agt_Code = PC_AgtCode NO-LOCK NO-ERROR.
IF NOT AVAILABLE AGENTS THEN RETURN "ERROR".
FIND PERSONS WHERE PERSONS.PIN = AGENTS.PIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".

ASSIGN MAIN-WIN:TITLE = "Subfyl's Commission"
       COMFILE.ComSerNo:READ-ONLY IN BROWSE COMFIL-BRW = yes
       LC_AgtCode     = PC_AgtCode
       LC_AgentName   = {incl\FullName.i}
       .
       
{incl\TM-MainX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  DISPLAY LC_AgtCode LC_AgentName 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE COMFILE THEN 
    DISPLAY COMFILE.FC_Discount COMFILE.PolDuration 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Done COMFIL-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-WIN 
PROCEDURE OpenQuery :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
/*    IF GC_CoDir = "MedGulf" AND LI_YearMonth = 200206 THEN DO: */
/*       OPEN QUERY BORD-BRW                                     */
/*            FOR EACH COMBRD                                    */
/*                     {&WHERE-CLAUSE1}.                         */
/*    END.    ELSE DO:                                           */
/*       OPEN QUERY BORD-BRW                                     */
/*            FOR EACH COMBRD                                    */
/*                     {&WHERE-CLAUSE}.                          */
/*    END.                                                       */
/*    IF AVAILABLE COMBRD THEN DO:                               */
/*       GET FIRST BORD-BRW.                                     */
/*       REPOSITION BORD-BRW TO RECID RECID(COMBRD) NO-ERROR.    */
/*    END.                                                       */
/*    APPLY "ENTRY" TO BORD-BRW.                                 */
END.
RETURN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-COMFIL-BRW MAIN-WIN 
PROCEDURE OVC-COMFIL-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE COMFILE THEN DO WITH FRAME MAIN-FRAME:
       CASE COMFILE.RecType:
            WHEN "3" OR WHEN "6" THEN DO:   /* Adjustment or Advance */
                 HIDE {&LIST-3} DETAILS-RECT {&ADV-RECORD}.
                 ASSIGN LC_Work1 = (IF COMFILE.RecType = "3" THEN "ADJ/" ELSE "ADV/").
                 FIND COMADV WHERE COMADV.AdvSerNo  = COMFILE.ComSerNo NO-LOCK NO-ERROR.
                 IF NOT AVAILABLE COMADV THEN DO:
                    MESSAGE "Could not find Ref: " + LC_Work1 +
                               Trim(String(COMFILE.ComSerNo,">>>>>>>>9")) SKIP(1)
                            "Please, Inform System Administrator" SKIP(1)
                       VIEW-AS ALERT-BOX ERROR.
                    HIDE DETAILS-RECT {&LIST-3} {&ADV-RECORD}.
                    RETURN.
                 END.
                 RUN lib\GetCYDes.p (COMADV.Cur_Code, no, OUTPUT LC_Work).
                 ASSIGN LC_CYDesc1   = ENTRY(2, LC_Work)
                        LC_Refer:LABEL = "Refer"
                        LC_Refer     = LC_Work1 +
                                       Trim(String(COMADV.AdvSerNo,">>>>>>>>9"))
                        LD_TotalDisc = COMADV.FC_Advance
                        LD_TotalDisc:LABEL = (IF COMFILE.RecType = "3" 
                                                 THEN "Adjustment" 
                                                 ELSE "Advance/Com").
                 DISPLAY  DETAILS-RECT.
             END.
            OTHERWISE DO:                   /* Policy Records */
                 
/*                  FIND SUBFYL WHERE SUBFYL.Sub_SerNo = COMFILE.ComSerNo NO-LOCK NO-ERROR.                    */
/*                  IF NOT AVAILABLE SUBFYL THEN DO:                                                           */
/*                     MESSAGE "Could not find Ref: SUB/" + Trim(String(COMFILE.ComSerNo,">>>>>>>>9")) SKIP(1) */
/*                             "Please, Inform System Admin."                                                  */
/*                        VIEW-AS ALERT-BOX ERROR.                                                             */
/*                     HIDE DETAILS-RECT {&LIST-3} {&ADV-RECORD}.                                              */
/*                     RETURN.                                                                                 */
/*                  END.                                                                                       */
                 FIND POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK NO-ERROR.
                 IF NOT AVAILABLE POLCOM THEN DO:
                    MESSAGE "Could not find Policy Serial# " + Trim(String(SUBFYL.Pol_SerNo,">>>>>>>>9")) SKIP(1)
                            "Please, Inform System Admin."
                       VIEW-AS ALERT-BOX ERROR.
                    HIDE DETAILS-RECT {&LIST-3}.
                    RETURN.
                 END.
                 RUN lib\GetPName.p (POLCOM.PIN,      no, OUTPUT LC_HolderName).
                 RUN lib\GetPName.p (POLCOM.InsPIN,   no, OUTPUT LC_InsuredName).
                 RUN lib\GetProd.p  (POLCOM.Product,  no, OUTPUT LC_Work1).
                 RUN lib\GetCYDes.p (SUBFYL.Cur_Code, no, OUTPUT LC_Work).
                 ASSIGN LC_CYDesc    = ENTRY(2, LC_Work)
                        LC_Refer:LABEL = "Policy No"
                        LC_Refer     = SUBFYL.Product + "/" +
                                       Trim(String(SUBFYL.Policy_No,">>>>>>>9")) +
                                       " (" + LC_Work1 + ")"
                        LI_SerialNo  = POLCOM.Pol_SerNo
                        LD_TotalDisc = SUBFYL.Discount + SUBFYL.AddDiscount
                        LD_TotalDisc:LABEL = "Discount".
                 DISPLAY DETAILS-RECT
                         {&LIST-3}.
                 IF COMFILE.Agt_Code = COMFILE.SrcAgt THEN DO:
                    HIDE LC_SrcAgt LC_SrcName.
                    ASSIGN LC_SrcAgt  = ""
                           LC_SrcName = "".
                 END.
                 ELSE DO:
                    ASSIGN LC_SrcAgt  = COMFILE.SrcAgt.
                    RUN lib\GetAName.p (LC_SrcAgt, no, OUTPUT LC_SrcName).
                           LC_SrcName = "".
                    DISPLAY LC_SrcAgt LC_SrcName.
                 END.
                 IF POLCOM.Agt_Type <> "M" THEN DO:
                    HIDE LC_AgtLevel.
                    ASSIGN LC_AgtLevel = "".
                 END.
                 ELSE DO:
                    ASSIGN LC_AgtLevel = ENTRY(INTEGER(POLCOM.Level),
                                               "Unit-Head,Consultant,Saleman,Trainee").
                    DISPLAY LC_Agtlevel.
                 END.
             END.
       END CASE.

    END.
    ELSE DO:
       HIDE DETAILS-RECT 
            {&LIST-3} {&LIST-6}.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintDetails MAIN-WIN 
PROCEDURE PrintDetails :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN MAIN-REC = RECID(COMFILE)
          COMFIL-BRW:PRIVATE-DATA = "Commission Records of Subfyl: " +
                                    LC_AgtCode + " - " + LC_AgentName
                                    .
   RUN util\BrwSend.w (COMFIL-BRW:Handle).
   REPOSITION COMFIL-BRW TO RECID MAIN-REC NO-ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN OpenQuery.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

