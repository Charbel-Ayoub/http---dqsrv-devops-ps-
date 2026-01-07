&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\DExpiry.w
  Description: Expired Policies Management

------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ENDIF
/* Local Variable Definitions ---                                       */
DEF VAR LC_Program    AS CHAR  NO-UNDO.
DEF VAR LL_Work       AS LOG   NO-UNDO.
DEF VAR MAIN-REC      AS RECID NO-UNDO.
DEF VAR LL_2UWMember  AS LOG   NO-UNDO.
DEF VAR LL_3UWMember  AS LOG   NO-UNDO.
DEF VAR LL_CanDoIt    AS LOG   NO-UNDO.
DEF VAR LL_Status     AS LOG   NO-UNDO.
DEF VAR LD_XDate         AS DATE NO-UNDO.
DEF VAR LI_Expired       AS INT  NO-UNDO.
DEF BUFFER B-POLCOM FOR POLCOM.

DEF TEMP-TABLE T-Unpaid NO-UNDO LIKE POLCOM .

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
&Scoped-define INTERNAL-TABLES POLCOM CURRENCY

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
POLCOM.Product +  "/"  +  Trim(String(POLCOM.Policy_No,">>>>>>>9")) ~
IF (POLCOM.Src_of_Bus =  "1" ) THEN ("A") ELSE ("") POLCOM.Issued ~
Integer(SUBSTR(STRING (POLCOM.Policy_Seq,"9999"),1,2)) + 1 POLCOM.Inception ~
POLCOM.Expiry TODAY - POLCOM.Expiry POLCOM.Net_Premium CURRENCY.Cur_Short ~
POLCOM.Total_Premium 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH POLCOM ~
      WHERE POLCOM.Product = LC_Product ~
 AND POLCOM.Rec_Type = "1" ~
 AND POLCOM.Status_Code = "I" ~
 AND POLCOM.Next_Premium <= LD_Date ~
 AND POLCOM.Expiry <= LD_Date NO-LOCK, ~
      EACH CURRENCY OF POLCOM NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH POLCOM ~
      WHERE POLCOM.Product = LC_Product ~
 AND POLCOM.Rec_Type = "1" ~
 AND POLCOM.Status_Code = "I" ~
 AND POLCOM.Next_Premium <= LD_Date ~
 AND POLCOM.Expiry <= LD_Date NO-LOCK, ~
      EACH CURRENCY OF POLCOM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW POLCOM CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW POLCOM
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.OldSystem 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS Btn_OK LC_Product LD_Date MAIN-BRW 
&Scoped-Define DISPLAYED-FIELDS POLCOM.OldSystem POLCOM.PolicyName ~
POLCOM.Agt_Code 
&Scoped-define DISPLAYED-TABLES POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS LC_Product LC_ProdDesc LD_Date LC_Insured ~
LC_Agent 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 POLCOM.OldSystem POLCOM.PolicyName LC_Insured ~
POLCOM.Agt_Code LC_Agent 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN_View 
     LABEL "View O/S" 
     SIZE 17.6 BY 1.14 TOOLTIP "View Expired Policies With O/S Premium".

DEFINE BUTTON Btn_Count 
     LABEL "Count Policies" 
     SIZE 17.6 BY 1.14.

DEFINE BUTTON Btn_ExpireAllPolicy 
     LABEL "Expire All Policies" 
     SIZE 28 BY 1.14
     FONT 23.

DEFINE BUTTON Btn_ExpirePolicy 
     LABEL "Expire Policy" 
     SIZE 17 BY 1.14.

DEFINE BUTTON Btn_OK 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "OK" 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON Btn_OpenPolicy 
     LABEL "Open Policy" 
     SIZE 17 BY 1.14.

DEFINE BUTTON Btn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE LC_Agent AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 77.8 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Insured AS CHARACTER FORMAT " X(256)":U 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 104.8 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_ProdDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 84 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(3)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN 
     SIZE 9 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "Expired on/Before" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_NbrPolicies AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     LABEL "#Listed Policies" 
     VIEW-AS FILL-IN 
     SIZE 10 BY 1.05
     BGCOLOR 12 FGCOLOR 15 FONT 8 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      POLCOM, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      POLCOM.Product +  "/"  +  Trim(String(POLCOM.Policy_No,">>>>>>>9")) COLUMN-LABEL "Policy No" FORMAT "X(15)":U
            COLUMN-FONT 4
      IF (POLCOM.Src_of_Bus =  "1" ) THEN ("A") ELSE ("") COLUMN-LABEL "S" FORMAT "X(1)":U
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
      POLCOM.Issued COLUMN-LABEL "I s s u e d  on" FORMAT "99/99/9999":U
      Integer(SUBSTR(STRING (POLCOM.Policy_Seq,"9999"),1,2)) + 1 COLUMN-LABEL "Yr" FORMAT ">9":U
            COLUMN-FONT 4
      POLCOM.Inception COLUMN-LABEL "Inception date" FORMAT "99/99/9999":U
      POLCOM.Expiry COLUMN-LABEL "  Expiry  date" FORMAT "99/99/9999":U
      TODAY - POLCOM.Expiry COLUMN-LABEL "#Days" FORMAT ">>>,>>9":U
            COLUMN-FGCOLOR 12 COLUMN-FONT 4
      POLCOM.Net_Premium FORMAT ">>,>>>,>>9.99<":U
      CURRENCY.Cur_Short COLUMN-LABEL " C/Y" FORMAT "X(6)":U COLUMN-FGCOLOR 4 COLUMN-FONT 4
      POLCOM.Total_Premium COLUMN-LABEL "Total Premium" FORMAT ">,>>>,>>>,>>9.99<":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 114.8 BY 11.52
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Btn_Print AT ROW 1 COL 105.8
     Btn_OK AT ROW 1 COL 111.4
     LC_Product AT ROW 1.14 COL 9.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_ProdDesc AT ROW 1.14 COL 18.8 COLON-ALIGNED NO-LABEL
     LD_Date AT ROW 2.29 COL 18.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_NbrPolicies AT ROW 2.33 COL 49.4 COLON-ALIGNED
     BN_View AT ROW 3.52 COL 2.2
     Btn_Count AT ROW 3.52 COL 24.2
     Btn_OpenPolicy AT ROW 3.52 COL 46
     Btn_ExpirePolicy AT ROW 3.52 COL 67.2
     Btn_ExpireAllPolicy AT ROW 3.52 COL 88.8
     MAIN-BRW AT ROW 4.81 COL 2
     POLCOM.OldSystem AT ROW 18.05 COL 102.6
          VIEW-AS TOGGLE-BOX
          SIZE 15 BY .62
          FGCOLOR 4 
     POLCOM.PolicyName AT ROW 16.52 COL 9.8 COLON-ALIGNED
          LABEL "P/Holder" FORMAT " X(80)"
           VIEW-AS TEXT 
          SIZE 104.8 BY .62 TOOLTIP "Policy Holder"
          BGCOLOR 15 FGCOLOR 1 
     LC_Insured AT ROW 17.29 COL 9.8 COLON-ALIGNED
     POLCOM.Agt_Code AT ROW 18.05 COL 9.8 COLON-ALIGNED
          LABEL "Agent" FORMAT " X(4)"
           VIEW-AS TEXT 
          SIZE 10.6 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LC_Agent AT ROW 18.05 COL 20.6 COLON-ALIGNED NO-LABEL
     SPACE(17.20) SKIP(0.00)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Expired Insurance Portfolio".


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
/* BROWSE-TAB MAIN-BRW Btn_ExpireAllPolicy MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Agt_Code IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR BUTTON BN_View IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_Count IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_ExpireAllPolicy IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_ExpirePolicy IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_OpenPolicy IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Agent IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Insured IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_ProdDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_NbrPolicies IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_NbrPolicies:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX POLCOM.OldSystem IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.POLCOM,ims.CURRENCY OF ims.POLCOM"
     _Options          = "NO-LOCK"
     _Where[1]         = "POLCOM.Product = LC_Product
 AND POLCOM.Rec_Type = ""1""
 AND POLCOM.Status_Code = ""I""
 AND POLCOM.Next_Premium <= LD_Date
 AND POLCOM.Expiry <= LD_Date"
     _FldNameList[1]   > "_<CALC>"
"POLCOM.Product +  ""/""  +  Trim(String(POLCOM.Policy_No,"">>>>>>>9""))" "Policy No" "X(15)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"IF (POLCOM.Src_of_Bus =  ""1"" ) THEN (""A"") ELSE ("""")" "S" "X(1)" ? ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.POLCOM.Issued
"POLCOM.Issued" "I s s u e d  on" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"Integer(SUBSTR(STRING (POLCOM.Policy_Seq,""9999""),1,2)) + 1" "Yr" ">9" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.POLCOM.Inception
"POLCOM.Inception" "Inception date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.POLCOM.Expiry
"POLCOM.Expiry" "  Expiry  date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"TODAY - POLCOM.Expiry" "#Days" ">>>,>>9" ? ? 12 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.POLCOM.Net_Premium
"POLCOM.Net_Premium" ? ">>,>>>,>>9.99<" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C/Y" "X(6)" "character" ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > ims.POLCOM.Total_Premium
"POLCOM.Total_Premium" "Total Premium" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Expired Insurance Portfolio */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Expired Insurance Portfolio */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_View
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_View MAIN-FRAME
ON CHOOSE OF BN_View IN FRAME MAIN-FRAME /* View O/S */
DO:
    RUN PrintunpaidList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Count
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Count MAIN-FRAME
ON CHOOSE OF Btn_Count IN FRAME MAIN-FRAME /* Count Policies */
DO:
   LI_NbrPolicies = 0.
   IF PRODUCT.Category <> "M" OR ims.PRODUCT.Open_Cover THEN DO:
      FOR EACH B-POLCOM WHERE B-POLCOM.Product = LC_Product
                        AND B-POLCOM.Rec_Type = "1"
                        AND B-POLCOM.Status_Code = "I"
                        AND B-POLCOM.Next_Premium <= LD_Date
                        AND B-POLCOM.Expiry <= LD_Date NO-LOCK:
          LI_NbrPolicies = LI_NbrPolicies + 1.
      END.
   END.
   ELSE DO:
      FOR EACH B-POLCOM WHERE B-POLCOM.Product = LC_Product
                        AND B-POLCOM.Rec_Type = "1"
                        AND B-POLCOM.Status_Code = "I" NO-LOCK:
          LI_NbrPolicies = LI_NbrPolicies + 1.
      END.
   END.
   DISPLAY LI_NbrPolicies WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_ExpireAllPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_ExpireAllPolicy MAIN-FRAME
ON CHOOSE OF Btn_ExpireAllPolicy IN FRAME MAIN-FRAME /* Expire All Policies */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN ExpireAllPolicies.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_ExpirePolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_ExpirePolicy MAIN-FRAME
ON CHOOSE OF Btn_ExpirePolicy IN FRAME MAIN-FRAME /* Expire Policy */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN FlagAsExpired.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OpenPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OpenPolicy MAIN-FRAME
ON CHOOSE OF Btn_OpenPolicy IN FRAME MAIN-FRAME /* Open Policy */
DO:
   IF NOT PRODUCT.Group_Pol OR
      (PRODUCT.Group_Pol AND
       POLCOM.OldSystem) THEN DO:
      ASSIGN LC_Program = GetProgram("insur\PolMain.w", GL_Develop)
             FRAME MAIN-FRAME:VISIBLE = no.
      RUN VALUE(LC_Program) (BUFFER POLCOM, "View", VOID-WIN).
   END.
   ELSE DO:
      ASSIGN FRAME MAIN-FRAME:VISIBLE = no
             LC_Program = GetProgram("insur\group\Groups.w", GL_Develop).
      RUN VALUE(LC_Program) (POLCOM.PIN).
   END.
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print MAIN-FRAME
ON CHOOSE OF Btn_Print IN FRAME MAIN-FRAME /* Print */
DO:
  RUN PrintList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product MAIN-FRAME
ON HELP OF LC_Product IN FRAME MAIN-FRAME /* Product */
DO:
  &SCOPED-DEFINE DISPLAY-MSG   no
  &SCOPED-DEFINE DISPLAY-FIELD LC_ProdDesc
  {incl\FldHelp.i "help\PRODUCT.w(False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE DISPLAY-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product MAIN-FRAME
ON LEAVE OF LC_Product IN FRAME MAIN-FRAME /* Product */
DO:
   ASSIGN LC_Product
          LC_Product:SCREEN-VALUE = CAPS(LC_Product).
   IF LC_Product = "" THEN RETURN.
   FIND PRODUCT WHERE PRODUCT.Product = LC_Product NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODUCT THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   RUN lib\CanDoIt.p  ("UWREQ-2ND-GROUP", PRODUCT.Product, OUTPUT LL_2UWMember).
   RUN lib\CanDoIt.p  ("UWREQ-3RD-GROUP", PRODUCT.Product, OUTPUT LL_3UWMember).
   ASSIGN LL_CanDoIt  = (LL_2UWMember OR LL_3UWMember OR GL_Develop)
          LC_ProdDesc = PRODUCT.Prod_Desc.
   DISPLAY LC_ProdDesc WITH FRAME MAIN-FRAME.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Date MAIN-FRAME
ON LEAVE OF LD_Date IN FRAME MAIN-FRAME /* Expired on/Before */
DO:
   ASSIGN LD_Date.
   IF LD_Date > (TODAY - 30) THEN DO:
      MESSAGE "Maximum Allowed Date is:" STRING(TODAY - 30, "99/99/9999") "!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
    DISABLE BN_View WITH FRAME MAIN-FRAME.
   IF AVAILABLE POLCOM THEN DO:
      ASSIGN MAIN-REC = RECID(POLCOM).
      RUN lib\GetPName.p (POLCOM.InsPIN,   no, OUTPUT LC_Insured).
      RUN lib\GetAName.p (POLCOM.Agt_Code, no, OUTPUT LC_Agent).
      DISPLAY {&LIST-1} WITH FRAME MAIN-FRAME.
      ENABLE Btn_ExpireAllPolicy WHEN LL_CanDoIt
             Btn_ExpirePolicy    WHEN LL_CanDoIt
             Btn_Print 
             Btn_Count
             Btn_OpenPolicy
        WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN MAIN-REC = ?.
      HIDE {&LIST-1} IN FRAME MAIN-FRAME.
      DISABLE Btn_ExpireAllPolicy Btn_ExpirePolicy Btn_Print Btn_Count Btn_OpenPolicy
         WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.OldSystem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.OldSystem MAIN-FRAME
ON VALUE-CHANGED OF POLCOM.OldSystem IN FRAME MAIN-FRAME /* Old System */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = VOID-WIN.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN LC_Product = ""
          LD_Date    = TODAY - 30.
   RUN enable_UI.
   APPLY "ENTRY" TO LC_Product.
   WAIT-FOR "CHOOSE" OF Btn_OK.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckO/SPremium MAIN-FRAME 
PROCEDURE CheckO/SPremium :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FIND FIRST T-Unpaid NO-LOCK NO-ERROR.
IF AVAILABLE T-Unpaid THEN DO:
    MESSAGE "At Least One Of The Expired Policy(s) Still Have O/S Premium" SKIP(1)
             "Are You Sure You Want To Expire It ?"
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
             TITLE "Please Confirm Action"
             UPDATE LL_Work.
    IF NOT LL_Work THEN  DO:   
        ENABLE BN_view WITH FRAME Main-Frame.
        MESSAGE "Only" LI_Expired "Policies Out of the" LI_NbrPolicies "LISTED POLICIES WERE EXPIRED!" SKIP(1)
           VIEW-AS ALERT-BOX WARNING.
        RETURN ERROR.
        END.
    ELSE DO:
       FOR EACH B-polcom WHERE B-POLCOM.Rec_Type = T-unpaid.Rec_Type
                       AND B-polcom.product = T-unpaid.product 
                       AND B-polcom.policy_no = T-unpaid.policy_no NO-LOCK
           ON ERROR UNDO, RETURN "ERROR"
              ON QUIT  UNDO, RETURN "ERROR"
              ON STOP  UNDO, RETURN "ERROR"
              WITH FRAME MAIN-FRAME:
              FIND POLCOM WHERE RECID(POLCOM) = RECID(B-POLCOM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
              IF NOT AVAILABLE POLCOM THEN DO:
                 MESSAGE "Policy is Currently Locked by another User" SKIP
                         "     Please Try Sometimes Later." SKIP(1)
                    VIEW-AS ALERT-BOX INFORMATION.
                 UNDO, NEXT.
              END.                  
              ASSIGN POLCOM.Status_Code = "X"
                        POLCOM.Status_Date = LD_XDate
                        LI_Expired = LI_Expired + 1.
         END.
       END.
     END.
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
  DISPLAY LC_Product LC_ProdDesc LD_Date LC_Insured LC_Agent 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.OldSystem POLCOM.PolicyName POLCOM.Agt_Code 
      WITH FRAME MAIN-FRAME.
  ENABLE Btn_OK LC_Product LD_Date MAIN-BRW POLCOM.OldSystem 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExpireAllPolicies MAIN-FRAME 
PROCEDURE ExpireAllPolicies :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
   APPLY "CHOOSE" TO Btn_Count.
   ASSIGN LL_Work  = no
       LI_Expired = 0
       LD_XDate = (IF POLCOM.Expiry = ? 
                      THEN MINIMUM(TODAY, POLCOM.Inception + 1)
                      ELSE POLCOM.Expiry).
   MESSAGE "Sure you want to EXPIRE ALL LISTED POLICIES?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm Action"
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN ERROR.
ASSIGN LL_Work  = no.

   
   IF PRODUCT.Category <> "M" OR PRODUCT.Open_Cover THEN DO:
      FOR EACH B-POLCOM WHERE B-POLCOM.Product       = LC_Product
                          AND B-POLCOM.Rec_Type      = "1"
                          AND B-POLCOM.Status_Code   = "I"
                          AND B-POLCOM.Next_Premium <= LD_Date
                          AND B-POLCOM.Expiry       <= LD_Date NO-LOCK
          ON ERROR UNDO, RETURN "ERROR"
          ON QUIT  UNDO, RETURN "ERROR"
          ON STOP  UNDO, RETURN "ERROR"
          WITH FRAME MAIN-FRAME:
          FIND POLCOM WHERE RECID(POLCOM) = RECID(B-POLCOM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE POLCOM THEN DO:
             MESSAGE "Policy is Currently Locked by another User" SKIP
                     "     Please Try Sometimes Later." SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
             UNDO, NEXT.
          END.                                                                                          
          FIND FIRST UNPAID WHERE UNPAID.Prm_Status = "U" 
                              AND unpaid.product = polcom.product 
                              AND unpaid.policy_no = polcom.policy_no NO-LOCK NO-ERROR.
          IF AVAILABLE UNPAID THEN DO:
              BUFFER-COPY B-POLCOM TO T-Unpaid.
                 NEXT.
                 END.
           ASSIGN POLCOM.Status_Code = "X"
                   POLCOM.Status_Date = LD_XDate
                   LI_Expired = LI_Expired + 1.
           FIND POLCOM WHERE RECID(POLCOM) = RECID(B-POLCOM) NO-LOCK NO-ERROR.
        END.
        RUN CheckO/SPremium.
   END.
   ELSE DO:
     /* FOR EACH B-POLCOM WHERE B-POLCOM.Product = LC_Product
                          AND B-POLCOM.Rec_Type = "1"
                          AND B-POLCOM.Status_Code = "I"
                          AND (B-POLCOM.Next_Premium <= LD_Date OR
                               B-POLCOM.Next_Premium = ?)
                          AND (B-POLCOM.Expiry <= LD_Date OR
                               B-POLCOM.Expiry = ?) NO-LOCK*/
       FOR EACH B-POLCOM WHERE B-POLCOM.Product = LC_Product
                          AND B-POLCOM.Rec_Type = "1"
                          AND B-POLCOM.Status_Code = "I" NO-LOCK
          ON ERROR UNDO, RETURN "ERROR"
          ON QUIT  UNDO, RETURN "ERROR"
          ON STOP  UNDO, RETURN "ERROR"
          WITH FRAME MAIN-FRAME:
          FIND POLCOM WHERE RECID(POLCOM) = RECID(B-POLCOM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE POLCOM THEN DO:
             MESSAGE "Policy is Currently Locked by another User" SKIP
                     "     Please Try Sometimes Later." SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
             UNDO, NEXT.
          END.
          FIND FIRST UNPAID WHERE UNPAID.Prm_Status = "U" 
                              AND unpaid.product = polcom.product 
                              AND unpaid.policy_no = polcom.policy_no NO-LOCK NO-ERROR.
          IF AVAILABLE UNPAID THEN DO:   
               BUFFER-COPY B-POLCOM TO T-Unpaid.
                 NEXT.
            END.
            ASSIGN POLCOM.Status_Code = "X"
                  POLCOM.Status_Date = LD_XDate
                  LI_Expired = LI_Expired + 1.
            FIND POLCOM WHERE RECID(POLCOM) = RECID(B-POLCOM) NO-LOCK NO-ERROR.
      END.
        RUN CheckO/SPremium.
   END.

   IF LI_Expired = LI_NbrPolicies THEN DO:
      MESSAGE "ALL LISTED POLICIES WERE EXPIRED." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   ELSE DO:
      MESSAGE "Only" LI_Expired "Policies Out of the" LI_NbrPolicies "LISTED POLICIES WERE EXPIRED!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FlagAsExpired MAIN-FRAME 
PROCEDURE FlagAsExpired :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_XDate         AS DATE NO-UNDO.
ASSIGN LL_Work  = no
       LD_XDate = (IF POLCOM.Expiry = ? 
                      THEN MINIMUM(TODAY, POLCOM.Inception + 1)
                      ELSE POLCOM.Expiry).
MESSAGE "Sure you want to Flag Policy:" POLCOM.Product "/" POLCOM.Policy_No SKIP
        "of:" POLCOM.PolicyName SKIP
        "as: EXPIRED on" STRING(LD_XDate,"99/99/9999") "?" SKIP(1)
   VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
  TITLE "Please Confirm Action"
 UPDATE LL_WORK.
IF NOT LL_WORK THEN RETURN ERROR.
 LL_Work = no.
IF CAN-FIND (UNPAID WHERE UNPAID.Prm_Status = "U" 
                                AND UNPAID.Product = POLCOM.Product 
                                AND UNPAID.Policy_No = POLCOM.Policy_No )THEN 
       
        MESSAGE "Attention Policy Still Have O/S Premium. Sure You Want To Set It As Expired ?"
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm Action"
        UPDATE LL_Work.
        IF NOT LL_Work THEN RETURN ERROR.
     
                       

DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR"
   ON QUIT  UNDO, RETURN "ERROR"
   ON STOP  UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   FIND POLCOM WHERE RECID(POLCOM) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE POLCOM THEN DO:
      MESSAGE "Policy is Currently Locked by another User" SKIP
              "     Please Try Sometimes Later." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO, RETURN "ERROR".
   END.
   ELSE DO:
   
         ASSIGN POLCOM.Status_Code = "X"
         POLCOM.Status_Date = LD_XDate.
         
         FIND POLCOM WHERE RECID(POLCOM) = RECID(B-POLCOM) NO-LOCK NO-ERROR.
      END.
           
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
   IF PRODUCT.Category <> "M" OR PRODUCT.Open_Cover = YES THEN DO:
      OPEN QUERY MAIN-BRW
             FOR EACH POLCOM WHERE POLCOM.Product = LC_Product
                               AND POLCOM.Rec_Type = "1"
                               AND POLCOM.Status_Code = "I"
                               AND POLCOM.Next_Premium <= LD_Date
                               AND POLCOM.Expiry <= LD_Date NO-LOCK,
                 EACH CURRENCY OF POLCOM NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY MAIN-BRW
             FOR EACH POLCOM WHERE POLCOM.Product = LC_Product
                               AND POLCOM.Rec_Type = "1"
                               AND POLCOM.Status_Code = "I" NO-LOCK,
                 EACH CURRENCY OF POLCOM NO-LOCK.
   END.
   HIDE LI_NbrPolicies IN FRAME MAIN-FRAME.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintList MAIN-FRAME 
PROCEDURE PrintList :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO.
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.
DEF VAR LC_Date         AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   APPLY "CHOOSE" TO Btn_Count.
   ASSIGN LC_Date    = STRING(LD_Date,"99/99/9999")
          LC_Date    = SUBSTR(LC_Date,4,3) + SUBSTR(LC_Date,1,3) + SUBSTR(LC_Date,7,4)
          LC_RepLib  = GetProgram("insur\reports\reports.prl", GL_Develop)
          LC_RepName = "ExpiredPolicies"
          LC_Title   = "Printing Expired Policies"
          LC_FilterType = "O"
          /* String separated with CHR(10) ex: "SubTitle = testing" + chr(10) + "username = elie" ... */
          LC_OtherParameters = "SubTitle = Product: " + LC_ProdDesc +
                  ", " + TRIM(STRING(LI_NbrPolicies,">>>,>>9")) + " Policies Exipred on/Before: " +
                  STRING(LD_Date,"99/99/9999")
          LI_Copies = 0. /* Set to 0 to enable the user to choose */
   IF PRODUCT.Category <> "M" OR PRODUCT.Open_Cover = YES THEN DO:
      ASSIGN LC_Filter = "POLCOM.Product = '" + LC_Product + 
                         "' AND POLCOM.Rec_Type = '1'" +
                          " AND POLCOM.Status_Code = 'I'" +
                          " AND POLCOM.Next_Premium <= " + LC_Date +
                          " AND POLCOM.Expiry <= " + LC_Date.
   
   END.
   ELSE DO:                                            
      /*ASSIGN LC_Filter = "POLCOM.Product = '" + LC_Product + 
                         "' AND POLCOM.Rec_Type = '1'" +
                          " AND POLCOM.Status_Code = 'I'" +
                          " AND (POLCOM.Next_Premium <= " + LC_Date + 
                             " OR POLCOM.Next_Premium = ?)" +
                          " AND (POLCOM.Expiry <= " + LC_Date +
                             " OR POLCOM.Expiry = ?)".  */
     ASSIGN LC_Filter = "POLCOM.Product = '" + LC_Product + 
                         "' AND POLCOM.Rec_Type = '1'" +
                          " AND POLCOM.Status_Code = 'I'".
 
      END.
   /* MESSAGE "Library:" LC_RepLib SKIP
           " Report:" LC_RepName SKIP
           " Filter:" LC_Filter SKIP(1). */
   /* Call the report engine routine */
   RUN util\R-Print.w (LC_RepLib, LC_RepName, LC_Title, 
                       LC_FilterType, LC_Filter, 
                       LC_OtherParameters, LI_Copies).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE printUnpaidList MAIN-FRAME 
PROCEDURE printUnpaidList :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO.
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.
DEF VAR LC_Date         AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   APPLY "CHOOSE" TO Btn_Count.
   ASSIGN LC_Date    = STRING(LD_Date,"99/99/9999")
          LC_Date    = SUBSTR(LC_Date,4,3) + SUBSTR(LC_Date,1,3) + SUBSTR(LC_Date,7,4)
          LC_RepLib  = GetProgram("insur\reports\reports.prl", GL_Develop)
          LC_RepName = "ExpiredPolicies"
          LC_Title   = "Printing Expired Policies with O/S premiums"
          LC_FilterType = "O"
          /* String separated with CHR(10) ex: "SubTitle = testing" + chr(10) + "username = elie" ... */
          LC_OtherParameters = "SubTitle = Product: " + LC_ProdDesc +
                  ", " + TRIM(STRING(LI_NbrPolicies,">>>,>>9")) + " Policies With O/S Premiums Exipred on/Before: " +
                  STRING(LD_Date,"99/99/9999")
          LI_Copies = 0. /* Set to 0 to enable the user to choose */
   IF PRODUCT.Category <> "M" OR PRODUCT.Open_Cover = YES THEN DO:
      ASSIGN LC_Filter = "POLCOM.Product = '" + LC_Product + 
                         "' AND POLCOM.Rec_Type = '1'" +
                          " AND POLCOM.Status_Code = 'I'" +
                          " AND POLCOM.Next_Premium <= " + LC_Date +
                          " AND POLCOM.Expiry <= " + LC_Date.
   END.
   ELSE DO:
    /*  ASSIGN LC_Filter = "POLCOM.Product = '" + LC_Product + 
                         "' AND POLCOM.Rec_Type = '1'" +
                          " AND POLCOM.Status_Code = 'I'" +
                          " AND (POLCOM.Next_Premium <= " + LC_Date + 
                             " OR POLCOM.Next_Premium = ?)" +
                          " AND (POLCOM.Expiry <= " + LC_Date +
                             " OR POLCOM.Expiry = ?)".*/
   ASSIGN LC_Filter = "POLCOM.Product = '" + LC_Product + 
                         "' AND POLCOM.Rec_Type = '1'" +
                          " AND POLCOM.Status_Code = 'I'".
       END.

   /* MESSAGE "Library:" LC_RepLib SKIP
           " Report:" LC_RepName SKIP
           " Filter:" LC_Filter SKIP(1). */
   /* Call the report engine routine */
   RUN util\R-Print.w (LC_RepLib, LC_RepName, LC_Title, 
                       LC_FilterType, LC_Filter, 
                       LC_OtherParameters, LI_Copies).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

