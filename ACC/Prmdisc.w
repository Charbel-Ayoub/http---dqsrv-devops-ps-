&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: acc\PrmDisc.w
Description: Premium Discount
 Parameters: Input  SUBFYL.Sub_SerNo
             Input  PC_Mode    (U)pdate (D)isplay
             Output PL_Cancel
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
--------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\GetProg.i}

/* Parameters Definitions ---                                           */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT  PARAMETER PI_SubSerNo AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_Mode     AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PL_Cancel   AS LOG  NO-UNDO.
&ELSE
{incl\UIBisRun.i}
DEF VAR PI_SubSerNo AS INT               NO-UNDO.
DEF VAR PC_Mode     AS CHAR INIT "U"     NO-UNDO.
DEF VAR PL_Cancel   AS LOG  INIT no      NO-UNDO.
FIND LAST SUBFYL NO-LOCK NO-ERROR.
ASSIGN PI_SubSerNo = SUBFYL.Sub_SerNo.
&ENDIF

RUN util\SesSetup.p.

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work   AS CHAR NO-UNDO.
DEF VAR LI_Work   AS INT  NO-UNDO.
DEF VAR LL_Work   AS LOG  NO-UNDO.
DEF VAR LD_Rate   AS DEC  NO-UNDO.
DEF VAR LD_Date   AS DATE NO-UNDO.
DEF VAR LL_Debug  AS LOG  NO-UNDO.
DEF VAR LI_CurDec AS INT  NO-UNDO.
DEF VAR dComBasisAmt AS DEC NO-UNDO.
DEF VAR LL_3UWMember AS LOG NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS SUBFYL.Is_Issued SUBFYL.Sub_Status 
&Scoped-define ENABLED-TABLES SUBFYL
&Scoped-define FIRST-ENABLED-TABLE SUBFYL
&Scoped-Define ENABLED-OBJECTS cDiscPayer Btn_Print Btn_Help Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS SUBFYL.Is_Issued SUBFYL.Sub_Status ~
SUBFYL.FC_Net SUBFYL.Com_Rate SUBFYL.FC_Charges SUBFYL.FC_Cost ~
SUBFYL.FC_Fixed SUBFYL.FC_Stamps SUBFYL.FC_Tax SUBFYL.FC_Total ~
SUBFYL.Discount UNPAID.PaidFC SUBFYL.Product SUBFYL.Policy_No ~
SUBFYL.Endors_No SUBFYL.Sub_Type SUBFYL.Sub_SerNo SUBFYL.PIN ~
SUBFYL.Agt_Code SUBFYL.Inception SUBFYL.Issued SUBFYL.Expiry 
&Scoped-define DISPLAYED-TABLES SUBFYL UNPAID
&Scoped-define FIRST-DISPLAYED-TABLE SUBFYL
&Scoped-define SECOND-DISPLAYED-TABLE UNPAID
&Scoped-Define DISPLAYED-OBJECTS LC_CYDesc-2 LC_CYDesc LD_ComAmt cDiscPayer ~
LD_MaxDiscount LC_PINName LC_AgtName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LD_ComAmt LD_MaxDiscount LD_Discount LD_TotalDiscount 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel":L 
     SIZE 14 BY 1.14 TOOLTIP "Cancel"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Help DEFAULT 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Get Help"
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK 
     LABEL "Save":L 
     SIZE 14 BY 1.14 TOOLTIP "Save"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "&Print":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Print Discount Form"
     BGCOLOR 8 .

DEFINE VARIABLE LC_AgtName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 68.6 BY .62
     BGCOLOR 7 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CYDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_CYDesc-2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 68.6 BY .62
     BGCOLOR 7 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_ComAmt AS DECIMAL FORMAT "->>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Commission" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LD_Discount AS DECIMAL FORMAT "->>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Apply Discount" 
     VIEW-AS FILL-IN 
     SIZE 21.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_MaxDiscount AS DECIMAL FORMAT "->>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Outstanding" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 4 .

DEFINE VARIABLE LD_TotalDiscount AS DECIMAL FORMAT "->>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Total Discount" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE cDiscPayer AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Agent", "",
"Company", "C"
     SIZE 18 BY 2.29
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 119.2 BY 4.43.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 119.2 BY 11.91.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 119.2 BY 1.76.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 25.6 BY 3.14.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     SUBFYL.Is_Issued AT ROW 3.62 COL 28.2
          VIEW-AS TOGGLE-BOX
          SIZE 11.8 BY .62
          FGCOLOR 0 
     LC_CYDesc-2 AT ROW 5.76 COL 42.8 COLON-ALIGNED NO-LABEL
     LC_CYDesc AT ROW 5.76 COL 93.6 COLON-ALIGNED NO-LABEL
     SUBFYL.Sub_Status AT ROW 5.95 COL 3.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Unpaid", "U":U,
"Waiting", "W":U,
"Paid", "P":U,
"Cancelled", "C":U,
"Born Dead", "D":U,
"Paid then Cancelled", "Q":U
          SIZE 23 BY 6.81 TOOLTIP "Premium Status"
          FGCOLOR 4 FONT 4
     SUBFYL.FC_Net AT ROW 6.86 COL 42.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.Com_Rate AT ROW 6.86 COL 93.6 COLON-ALIGNED
          LABEL "Commission Rate"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.FC_Charges AT ROW 7.95 COL 42.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LD_ComAmt AT ROW 7.95 COL 93.6 COLON-ALIGNED HELP
          "Advance Amount in Currency"
     SUBFYL.FC_Cost AT ROW 9.05 COL 42.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.FC_Fixed AT ROW 10.14 COL 42.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     cDiscPayer AT ROW 10.24 COL 97.2 NO-LABEL
     SUBFYL.FC_Stamps AT ROW 11.24 COL 42.8 COLON-ALIGNED
          LABEL "Prop.Stamps"
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.FC_Tax AT ROW 12.33 COL 42.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.FC_Total AT ROW 13.43 COL 42.8 COLON-ALIGNED
          LABEL "Total Premium"
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.Discount AT ROW 13.43 COL 93.6 COLON-ALIGNED
          LABEL "Premium Discount"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     UNPAID.PaidFC AT ROW 14.95 COL 42.8 COLON-ALIGNED
          LABEL "Total Paid"
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.4 BY 1.05
          BGCOLOR 15 FGCOLOR 9 
     SUBFYL.AddDiscount AT ROW 14.95 COL 93.6 COLON-ALIGNED
          LABEL "Settlement Discount"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LD_MaxDiscount AT ROW 16.05 COL 42.8 COLON-ALIGNED HELP
          "Advance Amount in Currency"
     LD_Discount AT ROW 16.05 COL 93.6 COLON-ALIGNED HELP
          "Advance Amount in Currency" AUTO-RETURN 
     LD_TotalDiscount AT ROW 16.05 COL 93.6 COLON-ALIGNED HELP
          "Advance Amount in Currency"
     Btn_Print AT ROW 17.57 COL 107 HELP
          "Print Discount Form"
     Btn_Help AT ROW 17.57 COL 113.4 HELP
          "Get Help about Process"
     Btn_OK AT ROW 17.67 COL 38.2 HELP
          "Save and Exit"
     Btn_Cancel AT ROW 17.67 COL 53.6 HELP
          "Cancel Changes and Exit"
     SUBFYL.Product AT ROW 1.43 COL 12.2 COLON-ALIGNED
          LABEL "Policy No" FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 8.2 BY .62
          BGCOLOR 7 FGCOLOR 14 
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Main-Dlg
     SUBFYL.Policy_No AT ROW 1.43 COL 20.8 COLON-ALIGNED NO-LABEL FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.Endors_No AT ROW 1.43 COL 62.4 COLON-ALIGNED
          LABEL "Endorsement/Receipt#" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 15 BY .62
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.Sub_Type AT ROW 1.43 COL 87.2 COLON-ALIGNED FORMAT " X(1)"
           VIEW-AS TEXT 
          SIZE 7 BY .62
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.Sub_SerNo AT ROW 1.43 COL 103.6 COLON-ALIGNED
          LABEL "Serial#" FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 15 BY .62
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.PIN AT ROW 2.14 COL 12.2 COLON-ALIGNED
          LABEL "P/Holder" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_PINName AT ROW 2.14 COL 25.6 COLON-ALIGNED NO-LABEL
     SUBFYL.Agt_Code AT ROW 2.86 COL 12.2 COLON-ALIGNED
          LABEL "Agent" FORMAT " X(4)"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_AgtName AT ROW 2.86 COL 25.6 COLON-ALIGNED NO-LABEL
     SUBFYL.Inception AT ROW 3.57 COL 12.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.Issued AT ROW 3.57 COL 42.4 COLON-ALIGNED
          LABEL "on"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.Expiry AT ROW 4.29 COL 12.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RECT-5 AT ROW 9.71 COL 95.4
     RECT-4 AT ROW 17.33 COL 1.8
     RECT-3 AT ROW 5.52 COL 1.8
     RECT-2 AT ROW 1.19 COL 1.8
     " Status" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 5.24 COL 3.2
          FONT 4
     " Discount Payable by" VIEW-AS TEXT
          SIZE 21.2 BY .67 AT ROW 9.43 COL 96.6
          FONT 4
     SPACE(3.99) SKIP(9.18)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Premium Discount":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN SUBFYL.AddDiscount IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       SUBFYL.AddDiscount:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN SUBFYL.Agt_Code IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
ASSIGN 
       Btn_Help:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "DISCOUNT-FORM".

/* SETTINGS FOR BUTTON Btn_OK IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       Btn_OK:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN SUBFYL.Com_Rate IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN SUBFYL.Discount IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN SUBFYL.Endors_No IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN SUBFYL.Expiry IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Charges IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Cost IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Fixed IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Net IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Stamps IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Tax IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Total IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN SUBFYL.Inception IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SUBFYL.Issued IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN LC_AgtName IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CYDesc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CYDesc-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_ComAmt IN FRAME Main-Dlg
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LD_Discount IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       LD_Discount:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_MaxDiscount IN FRAME Main-Dlg
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LD_TotalDiscount IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       LD_TotalDiscount:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN UNPAID.PaidFC IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN SUBFYL.PIN IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN SUBFYL.Policy_No IN FRAME Main-Dlg
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN SUBFYL.Product IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SUBFYL.Sub_SerNo IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN SUBFYL.Sub_Type IN FRAME Main-Dlg
   NO-ENABLE EXP-FORMAT                                                 */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Premium Discount */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
  ASSIGN PL_Cancel = yes.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PL_Cancel.
  &ENDIF
   RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Help Main-Dlg
ON CHOOSE OF Btn_Help IN FRAME Main-Dlg /* Help */
OR HELP OF FRAME {&FRAME-NAME}
DO:
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Dlg
ON CHOOSE OF Btn_OK IN FRAME Main-Dlg /* Save */
DO:
   DEF VAR LL_Work AS LOG INIT FALSE.
   RUN ValidateData.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN PL_Cancel = no.

   RUN UpdateRecord. 
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   MESSAGE "Do You want to print Discount Receipt?"  /*cel*/
       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Printing Receipt, Please Confirm..."
       UPDATE LL_Work.
   IF LL_Work THEN RUN PrintDiscount.

  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PL_Cancel.
  &ENDIF
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Print */
DO:
   IF PC_Mode = "U" THEN DO:
      RUN ValidateData.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
      RUN UpdateRecord.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
      ASSIGN Btn_Cancel:SENSITIVE = no.
   END.
   RUN acc\R-PDisc.p (RECID(SUBFYL), OUTPUT LC_WORK).
   RUN util\ViewFilD.w (LC_WORK).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cDiscPayer
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cDiscPayer Main-Dlg
ON VALUE-CHANGED OF cDiscPayer IN FRAME Main-Dlg
DO:
   ASSIGN cDiscPayer.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SUBFYL.Is_Issued
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUBFYL.Is_Issued Main-Dlg
ON VALUE-CHANGED OF SUBFYL.Is_Issued IN FRAME Main-Dlg /* Issued */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Discount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Discount Main-Dlg
ON LEAVE OF LD_Discount IN FRAME Main-Dlg /* Apply Discount */
DO:
   ASSIGN LD_Discount
          Btn_Print:SENSITIVE = (LD_Discount > 0).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SUBFYL.Sub_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUBFYL.Sub_Status Main-Dlg
ON VALUE-CHANGED OF SUBFYL.Sub_Status IN FRAME Main-Dlg /* Status */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */
FIND SUBFYL WHERE SUBFYL.Sub_SerNo = PI_SubSerNo NO-LOCK NO-ERROR.
 IF NOT AVAILABLE SUBFYL THEN RETURN "NO-SUBFYL".

FIND POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK NO-ERROR.
 IF NOT AVAILABLE POLCOM THEN RETURN "NO-POLCOM".

cDiscPayer = POLCOM.DiscPayer.
RUN lib\CanDoIt.p  ("UWREQ-3RD-GROUP", POLCOM.Product, OUTPUT LL_3UWMember).

FIND UNPAID WHERE UNPAID.ReferCode = "POL#"
              AND UNPAID.SerialNo  = PI_SubSerNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE UNPAID THEN DO:
   FIND UNPAID WHERE UNPAID.ReferCode = "REF#"
                 AND UNPAID.SerialNo  = PI_SubSerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE UNPAID THEN RETURN "NO-UNPAID".
END.
FIND PRODUCT WHERE PRODUCT.Product = SUBFYL.Product NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PRODUCT THEN RETURN "NO-PRODUCT".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   WITH FRAME {&FRAME-NAME}:
   RUN lib\GetPName.p (SUBFYL.PIN,      no, OUTPUT LC_PINName).
   RUN lib\GetAName.p (SUBFYL.Agt_Code, no, OUTPUT LC_AgtName).
   RUN lib\GetCYDes.p (SUBFYL.Cur_Code, no, OUTPUT LC_Work).
   FIND POLCOM  WHERE POLCOM.POL_SERNO = SUBFYL.POL_SERNO NO-LOCK NO-ERROR.
   FIND PRODSTR WHERE PRODSTR.PRODUCT  = POLCOM.PRODUCT AND PRODSTR.STR_NO = POLCOM.STR_NO NO-LOCK NO-ERROR.
   FIND AGENT   WHERE AGENT.AGT_CODE   = SUBFYL.AGT_CODE NO-LOCK NO-ERROR.
   IF NOT AVAIL POLCOM OR NOT AVAIL AGENT THEN RETURN "".
   
   CASE POLCOM.Com_Type:
       WHEN ""  THEN dComBasisAmt = SUBFYL.FC_Net.
       WHEN "1" THEN dComBasisAmt = SUBFYL.FC_Net + SUBFYL.FC_Charges.
       WHEN "2" THEN dComBasisAmt = SUBFYL.FC_Net + SUBFYL.FC_Charges + SUBFYL.FC_Cost.
       WHEN "3" THEN dComBasisAmt = SUBFYL.FC_Total.
   END CASE.

   ASSIGN LC_CYDesc   = ENTRY(2, LC_Work)
          LI_CurDec   = INTEGER(ENTRY(3, LC_Work))
          LC_CYDesc-2 = LC_CYDesc
          FRAME Main-Dlg:TITLE = "Premium Discount"
          LD_Discount      = SUBFYL.Discount
          LD_ComAmt        = ROUND(dComBasisAmt * SUBFYL.Com_Rate / 100, LI_CurDec)
          LD_TotalDiscount = SUBFYL.Discount + SUBFYL.AddDiscount.
          LD_MaxDiscount   = UNPAID.TotalFC - UNPAID.PaidFC.

   RUN enable_UI.
   
   ASSIGN Btn_Print:SENSITIVE = (LD_TotalDiscount > 0).
   cDiscPayer:REPLACE(CAPS(GC_CoDir),"","Company").
   
   DO WITH FRAME {&FRAME-NAME}: 
      IF PC_Mode = "U" AND
         UNPAID.Prm_Status = "U" /*AND
         SUBFYL.FC_Net >= 0*/ THEN DO:
         DISPLAY LD_Discount.
         ENABLE LD_Discount Btn_OK.
         ASSIGN Btn_Cancel:LABEL = "Cancel"
                LD_Discount:LABEL = (IF SUBFYL.Discount = 0 
                                        THEN "Apply &Discount"
                                        ELSE "Change &Discount to").
         IF /*SUBFYL.FC_Net < 0  OR */
            SUBFYL.Com_Rate = 0 THEN 
            DISABLE cDiscPayer.
         APPLY "ENTRY" TO LD_Discount.
      END.
      ELSE DO:
         HIDE Btn_OK.
         ASSIGN Btn_Cancel:LABEL = "Done".
         DISPLAY SUBFYL.AddDiscount LD_TotalDiscount.
         DISABLE cDiscPayer.
         APPLY "ENTRY" TO Btn_Cancel.
      END.
   END.
   WAIT-FOR CHOOSE OF Btn_Cancel 
         OR CHOOSE OF Btn_OK.
END.

RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg  _DEFAULT-DISABLE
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
  HIDE FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg  _DEFAULT-ENABLE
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
  DISPLAY LC_CYDesc-2 LC_CYDesc LD_ComAmt cDiscPayer LD_MaxDiscount LC_PINName 
          LC_AgtName 
      WITH FRAME Main-Dlg.
  IF AVAILABLE SUBFYL THEN 
    DISPLAY SUBFYL.Is_Issued SUBFYL.Sub_Status SUBFYL.FC_Net SUBFYL.Com_Rate 
          SUBFYL.FC_Charges SUBFYL.FC_Cost SUBFYL.FC_Fixed SUBFYL.FC_Stamps 
          SUBFYL.FC_Tax SUBFYL.FC_Total SUBFYL.Discount SUBFYL.Product 
          SUBFYL.Policy_No SUBFYL.Endors_No SUBFYL.Sub_Type SUBFYL.Sub_SerNo 
          SUBFYL.PIN SUBFYL.Agt_Code SUBFYL.Inception SUBFYL.Issued 
          SUBFYL.Expiry 
      WITH FRAME Main-Dlg.
  IF AVAILABLE UNPAID THEN 
    DISPLAY UNPAID.PaidFC 
      WITH FRAME Main-Dlg.
  ENABLE SUBFYL.Is_Issued SUBFYL.Sub_Status cDiscPayer Btn_Print Btn_Help 
         Btn_Cancel 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintDiscount Main-Dlg 
PROCEDURE PrintDiscount :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-DOCDET-ESCOMPTE  FOR DOCDET.

DEF VAR Li_Escompte    AS DEC  NO-UNDO.
DEF VAR LC_WORDING     AS CHAR NO-UNDO.
DEF VAR LC_PAYER       AS CHAR NO-UNDO.
DEF VAR LC_REPORT      AS CHAR NO-UNDO.
DEF VAR LC_FILTER      AS CHAR NO-UNDO.
DEF VAR LI_SubSerNo    AS INT  NO-UNDO.
DEF VAR LC_Program     AS CHAR NO-UNDO.

FOR EACH B-DOCDET-ESCOMPTE WHERE B-DOCDET-ESCOMPTE.DocType = "ESC".
       DELETE B-DOCDET-ESCOMPTE.
END.       

ASSIGN Li_Escompte = Subfyl.Discount.
IF LI_ESCOMPTE = 0  THEN DO:
    MESSAGE "There is no Discount on this Policy".
    RETURN "Error".
END.
/* Report is always in French */
FIND Currency WHERE Currency.Cur_Code = Subfyl.Cur_Code NO-LOCK NO-ERROR.
IF NOT AVAIL Currency  THEN RETURN "Error".

RUN lib\DecTFWrd.P(ABS (LI_ESCOMPTE), OUTPUT LC_WORDING).
ASSIGN LC_WORDING = (IF (LI_ESCOMPTE) < 0 THEN "Minus "  ELSE "") + CAPS(LC_WORDING) + " " + CAPS(CURRENCY.Cur_FDesc) + " Seulement "
       LC_Payer   = POLCOM.POLICYNAME.   

CREATE B-DOCDET-ESCOMPTE.
ASSIGN B-DOCDET-ESCOMPTE.DocType     = "ESC"       
       B-DOCDET-ESCOMPTE.Pol_SerNo   = POLCOM.POL_SERNO
       B-DOCDET-ESCOMPTE.Sub_SerNo   = LI_SubSerNo
       B-DOCDET-ESCOMPTE.Det_Section = "REC"
       B-DOCDET-ESCOMPTE.Det_Type    = "REC"
       B-DOCDET-ESCOMPTE.Det_Seq     = 1
       B-DOCDET-ESCOMPTE.Det_Fld1    = Currency.Cur_short + "  " + TRIM(STRING(LI_ESCOMPTE,"->>>,>>9"))
       B-DOCDET-ESCOMPTE.Det_Fld2    = LC_WORDING
       B-DOCDET-ESCOMPTE.Det_Fld3    = POLCOM.PRODUCT + "/" + TRIM(STRING(POLCOM.POLICY_NO,">>>>>>9")) + (IF SUBFYL.Endors_No <> 0 THEN  "/" + TRIM(STRING(SUBFYL.Endors_No,">>>>>>9")) ELSE ""  )
       B-DOCDET-ESCOMPTE.Det_Fld4    = TRIM(LC_Payer + "[" + STRING(POLCOM.PIN,">>>>>>9") + "]").
           
ASSIGN LC_Program = GetProgram("insur\reports\Reports" + POLCOM.Lang + ".prl", GL_Develop)
       LC_Report  = "RecuEscompte"
       LC_Filter  = "DOCDET.DocType = " + '"' + "ESC" + '"' +
                     " AND DOCDET.Pol_SerNo = " + TRIM(STRING(POLCOM.Pol_SerNo,">>>>>>>9")) +
                     " AND DOCDET.Sub_SerNo = " + TRIM(STRING(LI_SubSerNo,">>>>>>>9")).

IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
  MESSAGE "Library:" LC_Program SKIP
          "Report:"  LC_Report  SKIP
          "Filter:"  LC_Filter. 
END.

/* Call Report Engine Here */
IF GL_NetWork THEN DO: 
  RUN util\R-Print.w (LC_Program,    /* Library Name */
                      LC_Report,     /* Report Name */
                      "Fiche D'escompte MBI Policy ...",
                      "O",           /* Override Filter */
                      LC_Filter,     /* Filter */
                      "",            /* Parameters */
                      0).            /* #Copies */
END.

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateRecord Main-Dlg 
PROCEDURE UpdateRecord :
/* -----------------------------------------------------------
     Purpose:     
-------------------------------------------------------------*/
DEF VAR LC_ReferCode        AS CHAR     NO-UNDO.

IF LD_Discount = SUBFYL.Discount AND
   cDiscPayer = POLCOM.DiscPayer THEN RETURN "".
 ASSIGN LC_Work = " Pol#: " + TRIM(SUBFYL.Product) + "/" + TRIM(String(SUBFYL.Policy_No)) +
                 (IF SUBFYL.Endors_No > 0 
                     THEN "-" + TRIM(String(SUBFYL.Endors_No))
                     ELSE "").
SET-DISC:
DO TRANSACTION
   ON ERROR  UNDO SET-DISC, RETURN "ERROR"
   ON ENDKEY UNDO SET-DISC, RETURN "ERROR"
   ON STOP   UNDO SET-DISC, RETURN "ERROR"
   ON QUIT   UNDO SET-DISC, RETURN "ERROR"
   WITH FRAME Main-Dlg:
   IF LD_Discount <> SUBFYL.Discount THEN DO:
      FIND SUBFYL WHERE SUBFYL.Sub_SerNo = PI_SubSerNo 
                  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE SUBFYL THEN DO:
          MESSAGE "Someone else is Locking the Subscription Record!" SKIP(1)
                 "Please try sometimes later" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         UNDO SET-DISC, RETURN "NO-SUBFYL".
      END.
      FIND UNPAID WHERE UNPAID.ReferCode = "Pol#"
                    AND UNPAID.SerialNo  = PI_SubSerNo 
                  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE UNPAID THEN DO:
         FIND UNPAID WHERE UNPAID.ReferCode = "REF#"
                       AND UNPAID.SerialNo  = PI_SubSerNo 
                   EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF NOT AVAILABLE UNPAID THEN DO:
            MESSAGE "Someone else is Locking the Unpaid Record!" SKIP(1)
                    "Please try sometimes later" SKIP(1)
                   VIEW-AS ALERT-BOX INFORMATION.
             UNDO SET-DISC, RETURN "NO-UNPAID".
         END.
      END.
      ASSIGN LC_ReferCode = UNPAID.ReferCode .
      ASSIGN SUBFYL.Discount = LD_Discount
             UNPAID.Discount = LD_Discount
             LC_Work = LC_Work + " - Discount " + LC_CYDesc + " " + Trim(String(LD_Discount, "->>>>>>>>>>>9.99<")).
      FIND SUBFYL WHERE SUBFYL.Sub_SerNo = PI_SubSerNo NO-LOCK NO-ERROR.
      FIND UNPAID WHERE UNPAID.ReferCode = LC_ReferCode 
                    AND UNPAID.SerialNo  = PI_SubSerNo NO-LOCK NO-ERROR.
   
END.
   IF cDiscPayer <> POLCOM.DiscPayer THEN DO:
      FIND POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         MESSAGE "Someone else is Locking the Policy Record!" SKIP(1)
                 "Please try sometimes later" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         UNDO SET-DISC, RETURN "NO-POLCOM".
      END.
      ASSIGN POLCOM.DiscPayer = cDiscPayer.
      FIND POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK NO-ERROR.
      LC_Work = LC_Work + " - Payable by: " + 
                (IF cDiscPayer = "" THEN "Agent" ELSE CAPS(GC_CoDir)).
   END.
   RUN DBSysLog IN DQ-LIB1 ("U/w", "Discount",51, LC_Work).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData Main-Dlg 
PROCEDURE ValidateData :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LC_Errors     AS CHAR  NO-UNDO.
DEF VAR LD_Maximum    AS DEC   NO-UNDO.

DO WITH FRAME Main-Dlg:  
   ASSIGN LC_Errors = ""
          {&LIST-2}.
   
   /* Validate Entered Data */
   
   IF PRODUCT.Category = "L" THEN DO:
      ASSIGN LD_Maximum = SUBFYL.FC_Charges + SUBFYL.FC_Net.
   END.
   ELSE DO:
      IF SUBFYL.Com_Rate > 0 THEN
         ASSIGN LD_Maximum = MINIMUM(LD_MaxDiscount, LD_ComAmt).
      ELSE
         ASSIGN LD_Maximum = MINIMUM(LD_MaxDiscount, SUBFYL.FC_Charges).
   END.
   /*IF LD_Discount < 0 THEN DO:
      MESSAGE "Invalid Discount Amount." SKIP(1)
              "You Cannot Grant a Negative Discount!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.*/
   

   IF ABS(LD_Discount) > ABS(LD_Maximum) THEN DO:
      LC_Errors = "Maximum Allowed Discount = " +
                  Trim(String(LD_Maximum,"->>>,>>>,>>>,>>9.99<")).
      IF LL_3UWMember THEN DO:
         MESSAGE "ATTENTION" GC_UserID SKIP(1)
                 LC_Errors SKIP(1)
                 "This is Just a Warning!" SKIP(1)
            VIEW-AS ALERT-BOX WARNING.
      END.
      ELSE DO:
         MESSAGE "ATTENTION" GC_UserID SKIP(1)
                 LC_Errors SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

