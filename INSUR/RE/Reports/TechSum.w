&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------

  File: 

  Description: 

  Input Parameters:
      <none>

  Output Parameters:
      <none>

  Author: 

  Created: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */
DEF STREAM R-STREAM.

DEF SHARED VAR GC_Dir AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES TECHSUM

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW TECHSUM.Product ~
TECHSUM.NetIssued[iCur] TECHSUM.Charges[iCur] + TECHSUM.PolicyCost[iCur] ~
TECHSUM.Stamps[iCur] + TECHSUM.FixedStps[iCur] TECHSUM.Tax[iCur] ~
TECHSUM.TotalPrem[iCur] TECHSUM.OSPrem[iCur] TECHSUM.ComPayable[iCur] ~
TECHSUM.DiscPayable[iCur] TECHSUM.NetCeded[iCur] TECHSUM.ComRecev[iCur] ~
TECHSUM.OSClaims[iCur] TECHSUM.OSClaimsPYr[iCur] ~
TECHSUM.OSClaims[iCur] - TECHSUM.OSClaimsPYr[iCur] ~
TECHSUM.OSClaimsRet[iCur] TECHSUM.OSClaimsRetPYr[iCur] ~
TECHSUM.OSClaimsRet[iCur] - TECHSUM.OSClaimsRetPYr[iCur] ~
TECHSUM.PaidClaims[iCur] TECHSUM.PaidClaimsPYr[iCur] ~
TECHSUM.PaidClaims[iCur] - TECHSUM.PaidClaimsPYr[iCur] ~
TECHSUM.PrmReserv[iCur] TECHSUM.MathReserv[iCur] TECHSUM.SpclReserv[iCur] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH TECHSUM ~
      WHERE TECHSUM.Fiscal_Year = cFiscal_Year ~
 AND TECHSUM.Sub_Month = iMonth ~
 AND TECHSUM.Src_of_Bus = RB_Source NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW TECHSUM
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW TECHSUM


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Bn_Print iMonth cFiscal_Year RB_Source iCur ~
MAIN-BRW Btn_OK 
&Scoped-Define DISPLAYED-OBJECTS iMonth cFiscal_Year RB_Source iCur 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Print 
     LABEL "Print Details" 
     SIZE 15 BY 1.14.

DEFINE BUTTON Btn_OK 
     LABEL "Done" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE cFiscal_Year AS CHARACTER FORMAT "X(4)" 
     VIEW-AS FILL-IN 
     SIZE 9 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE iMonth AS INTEGER FORMAT "99":U INITIAL 0 
     LABEL "Month" 
     VIEW-AS FILL-IN 
     SIZE 6.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE iCur AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Lebanese Pounds", 1,
"US Dollars", 2
     SIZE 21.2 BY 1.86
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE RB_Source AS CHARACTER INITIAL "3" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Direct", "1",
"Accepted", "2",
"Both", "3"
     SIZE 13.6 BY 2.29
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-21
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 66.8 BY 2.86.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      TECHSUM SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Dialog-Frame _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      TECHSUM.Product
      TECHSUM.NetIssued[iCur] COLUMN-LABEL "Net Issued!Premiums" FORMAT "->>>,>>>,>>>,>>9.99<"
      TECHSUM.Charges[iCur] + TECHSUM.PolicyCost[iCur] COLUMN-LABEL "Charges+!Policy Cost" FORMAT "->>>,>>>,>>>,>>9.99<"
      TECHSUM.Stamps[iCur] + TECHSUM.FixedStps[iCur] COLUMN-LABEL "Total!Stamps Due" FORMAT "->>>,>>>,>>>,>>9.99<"
      TECHSUM.Tax[iCur] COLUMN-LABEL "Municipal!Taxes" FORMAT "->>>,>>>,>>>,>>9.99<"
      TECHSUM.TotalPrem[iCur] COLUMN-LABEL "Total!Premiums" FORMAT "->>>,>>>,>>>,>>9.99<"
            LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      TECHSUM.OSPrem[iCur] COLUMN-LABEL "Outstanding!Premiums" FORMAT "->>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      TECHSUM.ComPayable[iCur] COLUMN-LABEL "Payable!Commissions" FORMAT "->>>,>>>,>>>,>>9.99<"
      TECHSUM.DiscPayable[iCur] COLUMN-LABEL "Payable!Discounts" FORMAT "->>>,>>>,>>>,>>9.99<"
      TECHSUM.NetCeded[iCur] COLUMN-LABEL "Ceded!Net Premiums" FORMAT "->>>,>>>,>>>,>>9.99<"
      TECHSUM.ComRecev[iCur] COLUMN-LABEL "Received!Commissions" FORMAT "->>>,>>>,>>>,>>9.99<"
      TECHSUM.OSClaims[iCur] COLUMN-LABEL "Outstanding!Claims" FORMAT "->>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 15 COLUMN-BGCOLOR 12 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      TECHSUM.OSClaimsPYr[iCur] COLUMN-LABEL "O/S Claims!Prv. Years" FORMAT "->>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      TECHSUM.OSClaims[iCur] - TECHSUM.OSClaimsPYr[iCur] COLUMN-LABEL "O/S Claims!this Year" FORMAT "->>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 4
      TECHSUM.OSClaimsRet[iCur] COLUMN-LABEL "O/R(Total!O/S Claims)" FORMAT "->>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 15 COLUMN-BGCOLOR 12 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      TECHSUM.OSClaimsRetPYr[iCur] COLUMN-LABEL "Retained(O/S!Claims.P/Years)" FORMAT "->>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      TECHSUM.OSClaimsRet[iCur] - TECHSUM.OSClaimsRetPYr[iCur] COLUMN-LABEL "Retained(O/S!Claims this Year)" FORMAT "->>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 4
      TECHSUM.PaidClaims[iCur] COLUMN-LABEL "Total !Paid Claims" FORMAT "->>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 15 COLUMN-BGCOLOR 12 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      TECHSUM.PaidClaimsPYr[iCur] COLUMN-LABEL "Paid Claims!Prv. Years" FORMAT "->>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      TECHSUM.PaidClaims[iCur] - TECHSUM.PaidClaimsPYr[iCur] COLUMN-LABEL "Paid Claims!this Year" FORMAT "->>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 4
      TECHSUM.PrmReserv[iCur] COLUMN-LABEL "Premium!Reserves" FORMAT "->>>,>>>,>>>,>>9.99<"
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      TECHSUM.MathReserv[iCur] COLUMN-LABEL "Mathematical!Reserves" FORMAT "->>>,>>>,>>>,>>9.99<"
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      TECHSUM.SpclReserv[iCur] COLUMN-LABEL "Special!Reserves" FORMAT "->>>,>>>,>>>,>>9.99<"
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 135 BY 17.14
         BGCOLOR 15 FGCOLOR 1 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     Bn_Print AT ROW 1.19 COL 133.2
     iMonth AT ROW 1.52 COL 8.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     cFiscal_Year AT ROW 1.52 COL 15 COLON-ALIGNED HELP
          "Fiscal Year" NO-LABEL DEBLANK  AUTO-RETURN 
     RB_Source AT ROW 1.71 COL 29.2 NO-LABEL
     iCur AT ROW 1.71 COL 47 NO-LABEL
     MAIN-BRW AT ROW 4.29 COL 2.2
     Btn_OK AT ROW 22.57 COL 133.4
     " Source" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 1 COL 28.4
     " Currency" VIEW-AS TEXT
          SIZE 9.6 BY .62 AT ROW 1 COL 46.4
     RECT-21 AT ROW 1.29 COL 2
     SPACE(80.99) SKIP(20.22)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "<insert dialog title>".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
/* BROWSE-TAB MAIN-BRW iCur Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME Dialog-Frame = 1.

/* SETTINGS FOR RECTANGLE RECT-21 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.TECHSUM"
     _Where[1]         = "TECHSUM.Fiscal_Year = cFiscal_Year
 AND TECHSUM.Sub_Month = iMonth
 AND TECHSUM.Src_of_Bus = RB_Source"
     _FldNameList[1]   = ims.TECHSUM.Product
     _FldNameList[2]   > "_<CALC>"
"TECHSUM.NetIssued[iCur]" "Net Issued!Premiums" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"TECHSUM.Charges[iCur] + TECHSUM.PolicyCost[iCur]" "Charges+!Policy Cost" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"TECHSUM.Stamps[iCur] + TECHSUM.FixedStps[iCur]" "Total!Stamps Due" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ?
     _FldNameList[5]   > "_<CALC>"
"TECHSUM.Tax[iCur]" "Municipal!Taxes" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ?
     _FldNameList[6]   > "_<CALC>"
"TECHSUM.TotalPrem[iCur]" "Total!Premiums" "->>>,>>>,>>>,>>9.99<" ? ? ? ? 15 4 ? no ?
     _FldNameList[7]   > "_<CALC>"
"TECHSUM.OSPrem[iCur]" "Outstanding!Premiums" "->>>,>>>,>>>,>>9.99<" ? 15 12 ? 12 15 ? no ?
     _FldNameList[8]   > "_<CALC>"
"TECHSUM.ComPayable[iCur]" "Payable!Commissions" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ?
     _FldNameList[9]   > "_<CALC>"
"TECHSUM.DiscPayable[iCur]" "Payable!Discounts" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ?
     _FldNameList[10]   > "_<CALC>"
"TECHSUM.NetCeded[iCur]" "Ceded!Net Premiums" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ?
     _FldNameList[11]   > "_<CALC>"
"TECHSUM.ComRecev[iCur]" "Received!Commissions" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ?
     _FldNameList[12]   > "_<CALC>"
"TECHSUM.OSClaims[iCur]" "Outstanding!Claims" "->>>,>>>,>>>,>>9.99<" ? 12 15 ? 15 12 ? no ?
     _FldNameList[13]   > "_<CALC>"
"TECHSUM.OSClaimsPYr[iCur]" "O/S Claims!Prv. Years" "->>>,>>>,>>>,>>9.99<" ? 15 12 ? 12 15 ? no ?
     _FldNameList[14]   > "_<CALC>"
"TECHSUM.OSClaims[iCur] - TECHSUM.OSClaimsPYr[iCur]" "O/S Claims!this Year" "->>>,>>>,>>>,>>9.99<" ? 15 4 ? 4 15 ? no ?
     _FldNameList[15]   > "_<CALC>"
"TECHSUM.OSClaimsRet[iCur]" "O/R(Total!O/S Claims)" "->>>,>>>,>>>,>>9.99<" ? 12 15 ? 15 12 ? no ?
     _FldNameList[16]   > "_<CALC>"
"TECHSUM.OSClaimsRetPYr[iCur]" "Retained(O/S!Claims.P/Years)" "->>>,>>>,>>>,>>9.99<" ? 15 12 ? 12 15 ? no ?
     _FldNameList[17]   > "_<CALC>"
"TECHSUM.OSClaimsRet[iCur] - TECHSUM.OSClaimsRetPYr[iCur]" "Retained(O/S!Claims this Year)" "->>>,>>>,>>>,>>9.99<" ? 15 4 ? 4 15 ? no ?
     _FldNameList[18]   > "_<CALC>"
"TECHSUM.PaidClaims[iCur]" "Total !Paid Claims" "->>>,>>>,>>>,>>9.99<" ? 12 15 ? 15 12 ? no ?
     _FldNameList[19]   > "_<CALC>"
"TECHSUM.PaidClaimsPYr[iCur]" "Paid Claims!Prv. Years" "->>>,>>>,>>>,>>9.99<" ? 15 12 ? 12 15 ? no ?
     _FldNameList[20]   > "_<CALC>"
"TECHSUM.PaidClaims[iCur] - TECHSUM.PaidClaimsPYr[iCur]" "Paid Claims!this Year" "->>>,>>>,>>>,>>9.99<" ? 15 4 ? 4 15 ? no ?
     _FldNameList[21]   > "_<CALC>"
"TECHSUM.PrmReserv[iCur]" "Premium!Reserves" "->>>,>>>,>>>,>>9.99<" ? ? ? ? 15 1 ? no ?
     _FldNameList[22]   > "_<CALC>"
"TECHSUM.MathReserv[iCur]" "Mathematical!Reserves" "->>>,>>>,>>>,>>9.99<" ? ? ? ? 15 1 ? no ?
     _FldNameList[23]   > "_<CALC>"
"TECHSUM.SpclReserv[iCur]" "Special!Reserves" "->>>,>>>,>>>,>>9.99<" ? ? ? ? 15 1 ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* <insert dialog title> */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print Dialog-Frame
ON CHOOSE OF Bn_Print IN FRAME Dialog-Frame /* Print Details */
DO:
   RUN PrintDetails.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cFiscal_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cFiscal_Year Dialog-Frame
ON LEAVE OF cFiscal_Year IN FRAME Dialog-Frame /* Fiscal */
DO:
   ASSIGN {&SELF-NAME}.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iCur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iCur Dialog-Frame
ON VALUE-CHANGED OF iCur IN FRAME Dialog-Frame
DO:
   ASSIGN {&SELF-NAME}.
   RUN OpenQuery.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iMonth
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iMonth Dialog-Frame
ON LEAVE OF iMonth IN FRAME Dialog-Frame /* Month */
DO:
   ASSIGN {&SELF-NAME}.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Source
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Source Dialog-Frame
ON VALUE-CHANGED OF RB_Source IN FRAME Dialog-Frame
DO:
   ASSIGN {&SELF-NAME}.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN cFiscal_Year = STRING(YEAR(TODAY),"9999")
          iMonth       = 01.
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_OK.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame _DEFAULT-DISABLE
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
  HIDE FRAME Dialog-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame _DEFAULT-ENABLE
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
  DISPLAY iMonth cFiscal_Year RB_Source iCur 
      WITH FRAME Dialog-Frame.
  ENABLE Bn_Print iMonth cFiscal_Year RB_Source iCur MAIN-BRW Btn_OK 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery Dialog-Frame 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   OPEN QUERY MAIN-BRW
          FOR EACH TECHSUM WHERE TECHSUM.Fiscal_Year = cFiscal_Year
                             AND TECHSUM.Sub_Month = iMonth 
                             AND TECHSUM.Src_of_Bus = RB_Source NO-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintDetails Dialog-Frame 
PROCEDURE PrintDetails :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cFileName AS CHAR NO-UNDO.
DO WITH FRAME Dialog-Frame:
   cFileName = GC_Dir + "TchSum.prn".
   OUTPUT STREAM R-STREAM TO VALUE(cFileName) PAGED PAGE-SIZE 70.
   DISPLAY STREAM R-STREAM
           TECHSUM
      WITH FRAME R-FRAME COLUMN 10 SIDE-LABELS 2 COLUMNS WIDTH 100 STREAM-IO.
   OUTPUT STREAM R-STREAM CLOSE.
   RUN util\ViewFilD.w (cFileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


