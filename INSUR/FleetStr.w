&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------

         File: insur\FleetStr.w
  Description: Fleet Policy Strategy
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\GetProg.i}

/* Parameters Definitions ---                                           */
&SCOPED-DEFINE DIALOGBOX           yes

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF PARAMETER BUFFER POLCOM FOR POLCOM.
DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
DEF PARAMETER BUFFER PRODSTR FOR PRODSTR.
DEF INPUT PARAMETER PC_Action AS CHAR NO-UNDO.
&ELSE
DEF VAR PC_Action AS CHAR INIT "EDIT" NO-UNDO.
FIND FIRST POLCOM WHERE POLCOM.Rec_Type = "1" 
                    AND POLCOM.Product = "MFA" NO-LOCK.
FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product + "-" + TRIM(STRING(POLCOM.Pol_SerNo)) NO-LOCK NO-ERROR.
{incl\UIBisRun.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LL_Work AS LOG NO-UNDO.
DEF VAR LC_Work AS CHAR NO-UNDO.
DEF VAR LI_Work AS INT NO-UNDO.
DEF VAR LL_Add AS LOG NO-UNDO.
DEF VAR LL_Edit AS LOG NO-UNDO.
DEF VAR LL_Editing AS LOG NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR LR_RecID AS RECID NO-UNDO.
DEF VAR cProdStr AS CHAR NO-UNDO.
DEF VAR cProdKey AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS Bn_Close 
&Scoped-Define DISPLAYED-FIELDS PRODSTR.Charges_Pct PRODSTR.LC_Cost_NB ~
PRODSTR.LC_Cost_End PRODSTR.Allow_Discount PRODSTR.Check_Chg ~
PRODSTR.Check_Discount PRODSTR.Pyr_ID PRODSTR.Ovrd_Period PRODSTR.Ovrd_Mode ~
PRODSTR.Check_Com PRODSTR.Com1_Rate PRODSTR.Com2_Rate PRODSTR.Com2_Period ~
PRODSTR.Com3_Rate PRODSTR.Com3_Period PRODSTR.Stamp_RegNo PRODSTR.Tax_RegNo ~
PRODSTR.Frq_Strategy PRODSTR.MinPremium POLCOM.Rec_Type PRODUCT.Prod_Desc ~
POLCOM.Pol_SerNo POLCOM.Product POLCOM.Policy_No POLCOM.Policy_Seq ~
POLCOM.PolicyName POLCOM.Inception POLCOM.Expiry PRODSTR.Str_No ~
PRODSTR.Str_Date 
&Scoped-Define DISPLAYED-OBJECTS LC_Pyramid LC_StpReg LC_TaxReg LL_Yearly ~
LL_Halfyearly LL_Quarterly LL_Monthly LL_SInglePremium LC_FrqStr LC_CurStr ~
LC_LocalCY 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 PRODSTR.Charges_Pct PRODSTR.LC_Cost_NB ~
PRODSTR.LC_Cost_End PRODSTR.Allow_Discount PRODSTR.Check_Chg ~
PRODSTR.Check_Discount PRODSTR.Ovrd_Period PRODSTR.Ovrd_Mode ~
PRODSTR.Check_Com PRODSTR.Com1_Rate PRODSTR.Com2_Rate PRODSTR.Com2_Period ~
PRODSTR.Com3_Rate PRODSTR.Com3_Period PRODSTR.Stamp_RegNo PRODSTR.Tax_RegNo ~
LL_Yearly LL_Halfyearly LL_Quarterly LL_Monthly LL_SInglePremium ~
PRODSTR.Frq_Strategy PRODSTR.MinPremium 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Cancel 
     LABEL "Cancel" 
     SIZE 12 BY 1.14.

DEFINE BUTTON Bn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "OK" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "Edit" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_Save 
     LABEL "Save" 
     SIZE 12 BY 1.14.

DEFINE VARIABLE LC_CurStr AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN 
     SIZE 16.4 BY 1
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LC_FrqStr AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 62.6 BY 1
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_LocalCY AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 28 BY .62
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Pyramid AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 53.4 BY 1
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_StpReg AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 57.6 BY 1
     BGCOLOR 7 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_TaxReg AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 57.6 BY 1
     BGCOLOR 7 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-79
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 40 BY 1.81.

DEFINE RECTANGLE RECT-83
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 40 BY 13.95.

DEFINE RECTANGLE RECT-85
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 118.8 BY 16.76.

DEFINE RECTANGLE RECT-86
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31.6 BY 2.24.

DEFINE RECTANGLE RECT-87
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 87.6 BY 2.24.

DEFINE RECTANGLE RECT-96
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 118.8 BY 8.91.

DEFINE RECTANGLE RECT-97
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 118.8 BY 4.48.

DEFINE VARIABLE LL_Halfyearly AS LOGICAL INITIAL no 
     LABEL "Half-Yearly":L 
     VIEW-AS TOGGLE-BOX
     SIZE 14.2 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Monthly AS LOGICAL INITIAL no 
     LABEL "Monthly":L 
     VIEW-AS TOGGLE-BOX
     SIZE 12 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Quarterly AS LOGICAL INITIAL no 
     LABEL "Quarterly":L 
     VIEW-AS TOGGLE-BOX
     SIZE 13.2 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_SInglePremium AS LOGICAL INITIAL no 
     LABEL "Single Premium":L 
     VIEW-AS TOGGLE-BOX
     SIZE 19 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Yearly AS LOGICAL INITIAL no 
     LABEL "Yearly":L 
     VIEW-AS TOGGLE-BOX
     SIZE 10.4 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     PRODSTR.Charges_Pct AT ROW 4.48 COL 10 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     PRODSTR.LC_Cost_NB AT ROW 4.48 COL 50 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "For New Business" FORMAT ">>>,>>9.99<"
          VIEW-AS FILL-IN NATIVE 
          SIZE 16.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     PRODSTR.LC_Cost_End AT ROW 5.57 COL 50 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "For Endorsement" FORMAT ">>>,>>9.99<"
          VIEW-AS FILL-IN NATIVE 
          SIZE 16.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     PRODSTR.Allow_Discount AT ROW 5.95 COL 12
          VIEW-AS TOGGLE-BOX
          SIZE 20.8 BY .62
          FGCOLOR 1 FONT 4
     PRODSTR.Check_Chg AT ROW 6.71 COL 12
          VIEW-AS TOGGLE-BOX
          SIZE 18.4 BY .62
          FGCOLOR 1 FONT 4
     PRODSTR.Check_Discount AT ROW 7.48 COL 12
          VIEW-AS TOGGLE-BOX
          SIZE 19.4 BY .62
          FGCOLOR 1 FONT 4
     PRODSTR.Pyr_ID AT ROW 9.14 COL 12 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Pyramid"
          VIEW-AS FILL-IN NATIVE 
          SIZE 12 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     PRODSTR.Ovrd_Period AT ROW 10.24 COL 18.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Overriding for"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     PRODSTR.Ovrd_Mode AT ROW 10.62 COL 29.8
          LABEL "Constant"
          VIEW-AS TOGGLE-BOX
          SIZE 13.2 BY .62
          FGCOLOR 1 FONT 4
     PRODSTR.Check_Com AT ROW 10.62 COL 52
          VIEW-AS TOGGLE-BOX
          SIZE 17.4 BY .62
          FGCOLOR 1 FONT 4
     LC_Pyramid AT ROW 9.14 COL 24.6 COLON-ALIGNED NO-LABEL
     PRODSTR.Com1_Rate AT ROW 9.43 COL 88.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "1st Year" FORMAT ">9.99 %"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     PRODSTR.Com2_Rate AT ROW 10.52 COL 88.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Then" FORMAT ">9.99 %"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     PRODSTR.Com2_Period AT ROW 10.52 COL 105.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "for"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     PRODSTR.Com3_Rate AT ROW 11.62 COL 88.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Then" FORMAT ">9.99 %"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     PRODSTR.Com3_Period AT ROW 11.62 COL 105.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "for"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     PRODSTR.Stamp_RegNo AT ROW 13.38 COL 12 COLON-ALIGNED AUTO-RETURN 
          LABEL "Stamps"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LC_StpReg AT ROW 13.38 COL 20.4 COLON-ALIGNED NO-LABEL
     PRODSTR.Tax_RegNo AT ROW 14.48 COL 12 COLON-ALIGNED AUTO-RETURN 
          LABEL "Tax"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LC_TaxReg AT ROW 14.48 COL 20.4 COLON-ALIGNED NO-LABEL
     LL_Yearly AT ROW 13.48 COL 83.2 HELP
          "Check to Enable Yearly Frequency"
     LL_Halfyearly AT ROW 14.24 COL 83.2 HELP
          "Check to Enable Half-yearly Frequency"
     LL_Quarterly AT ROW 15 COL 83.2 HELP
          "Check to Enable Quarterly Frequency"
     LL_Monthly AT ROW 15.76 COL 83.2 HELP
          "Check to Enable Monthly Frequency"
     LL_SInglePremium AT ROW 16.57 COL 83.2 HELP
          "Check to Enable Single Premium Payment"
     PRODSTR.Frq_Strategy AT ROW 17.67 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Loading Strategy"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LC_FrqStr AT ROW 17.67 COL 28.4 COLON-ALIGNED NO-LABEL
     PRODSTR.MinPremium AT ROW 18.76 COL 20.4 COLON-ALIGNED AUTO-RETURN 
          LABEL "Min.Annual Prem."
          VIEW-AS FILL-IN NATIVE 
          SIZE 16 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     Bn_Save AT ROW 17.67 COL 108
     Bn_Cancel AT ROW 18.91 COL 108
     LC_CurStr AT ROW 18.76 COL 37 COLON-ALIGNED NO-LABEL
     POLCOM.Rec_Type AT ROW 3.91 COL 81.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U,
"Deleted", "3":U
          SIZE 12.8 BY 2.81
          FGCOLOR 4 
     Bn_Edit AT ROW 7.14 COL 81.8
     Bn_Close AT ROW 7.14 COL 113.8
     PRODUCT.Prod_Desc AT ROW 1.67 COL 41.8 COLON-ALIGNED
          LABEL "Product" FORMAT " X(60)"
           VIEW-AS TEXT 
          SIZE 54.8 BY .62
          BGCOLOR 14 FGCOLOR 1 
     POLCOM.Pol_SerNo AT ROW 1.67 COL 101.4 COLON-ALIGNED
          LABEL "s/n" FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 16.4 BY .62
          FGCOLOR 7 FONT 8
     POLCOM.Product AT ROW 2.1 COL 2.8 NO-LABEL FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 9.2 BY .81
          BGCOLOR 14 FGCOLOR 1 FONT 8
     POLCOM.Policy_No AT ROW 2.1 COL 10.4 COLON-ALIGNED NO-LABEL FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 13.2 BY .81
          BGCOLOR 14 FGCOLOR 1 FONT 8
     POLCOM.Policy_Seq AT ROW 2.1 COL 24.2 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.4 BY .81
          BGCOLOR 14 FGCOLOR 1 FONT 8
     POLCOM.PolicyName AT ROW 2.48 COL 41.8 COLON-ALIGNED
          LABEL "P/Holder" FORMAT " X(100)"
           VIEW-AS TEXT 
          SIZE 76.4 BY .62
          BGCOLOR 14 FGCOLOR 1 
     LC_LocalCY AT ROW 3.76 COL 49.8 COLON-ALIGNED NO-LABEL
     POLCOM.Inception AT ROW 3.86 COL 104 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 14 FGCOLOR 1 FONT 8
     POLCOM.Expiry AT ROW 4.52 COL 104 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 14 FGCOLOR 1 FONT 8
     PRODSTR.Str_No AT ROW 5.38 COL 104 COLON-ALIGNED
          LABEL "Str#" FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.4 BY .62
          BGCOLOR 14 FGCOLOR 1 FONT 8
     PRODSTR.Str_Date AT ROW 6.1 COL 104 COLON-ALIGNED
          LABEL "Effective"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 14 FGCOLOR 1 FONT 8
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     RECT-79 AT ROW 6.86 COL 80.8
     RECT-83 AT ROW 3.52 COL 80.8
     RECT-85 AT ROW 3.52 COL 2
     RECT-86 AT ROW 1.38 COL 2
     RECT-87 AT ROW 1.38 COL 33.2
     RECT-96 AT ROW 8.57 COL 2
     RECT-97 AT ROW 13 COL 2
     " Fleet Policy No" VIEW-AS TEXT
          SIZE 15.6 BY .62 AT ROW 1.05 COL 3
     " Status" VIEW-AS TEXT
          SIZE 7.6 BY .62 AT ROW 3.24 COL 81.8
     " Policy Period" VIEW-AS TEXT
          SIZE 13.6 BY .62 AT ROW 3.24 COL 96
     " Commission" VIEW-AS TEXT
          SIZE 12.6 BY .62 AT ROW 8.29 COL 3.2
     "Max.Com%" VIEW-AS TEXT
          SIZE 11 BY .62 AT ROW 8.76 COL 90.8
     "Years" VIEW-AS TEXT
          SIZE 6.2 BY .62 AT ROW 9.76 COL 107.2
     " Regulations for" VIEW-AS TEXT
          SIZE 15.8 BY .62 AT ROW 12.71 COL 3.2
     " Frequencies" VIEW-AS TEXT
          SIZE 12.8 BY .62 AT ROW 12.71 COL 81.8
     SPACE(26.99) SKIP(7.23)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Fleet Policy Issuing Strategy".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
   Custom                                                               */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR TOGGLE-BOX PRODSTR.Allow_Discount IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR BUTTON Bn_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Edit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Save:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN PRODSTR.Charges_Pct IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX PRODSTR.Check_Chg IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX PRODSTR.Check_Com IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX PRODSTR.Check_Discount IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN PRODSTR.Com1_Rate IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN PRODSTR.Com2_Period IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN PRODSTR.Com2_Rate IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN PRODSTR.Com3_Period IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN PRODSTR.Com3_Rate IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PRODSTR.Frq_Strategy IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
ASSIGN 
       PRODSTR.Frq_Strategy:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-TBL:FRQCHG".

/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PRODSTR.LC_Cost_End IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN PRODSTR.LC_Cost_NB IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN LC_CurStr IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FrqStr IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_LocalCY IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Pyramid IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_StpReg IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_TaxReg IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_Halfyearly IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Monthly IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Quarterly IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_SInglePremium IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Yearly IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN PRODSTR.MinPremium IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR TOGGLE-BOX PRODSTR.Ovrd_Mode IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN PRODSTR.Ovrd_Period IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Pol_SerNo IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L EXP-LABEL EXP-FORMAT                               */
/* SETTINGS FOR FILL-IN PRODUCT.Prod_Desc IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN PRODSTR.Pyr_ID IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
ASSIGN 
       PRODSTR.Pyr_ID:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-79 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-83 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-85 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-86 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-87 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-96 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-97 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PRODSTR.Stamp_RegNo IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
ASSIGN 
       PRODSTR.Stamp_RegNo:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN PRODSTR.Str_Date IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN PRODSTR.Str_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN PRODSTR.Tax_RegNo IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
ASSIGN 
       PRODSTR.Tax_RegNo:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Fleet Policy Issuing Strategy */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Cancel MAIN-FRAME
ON CHOOSE OF Bn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   DISABLE {&LIST-2} WITH FRAME MAIN-FRAME.
   FIND CURRENT PRODSTR NO-LOCK NO-ERROR.
   ENABLE Bn_Edit POLCOM.Rec_Type WITH FRAME MAIN-FRAME.
   HIDE Bn_Cancel Bn_Save IN FRAME MAIN-FRAME.
   LL_Editing = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Close
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Close MAIN-FRAME
ON CHOOSE OF Bn_Close IN FRAME MAIN-FRAME /* OK */
DO:
   IF LL_Editing THEN DO:
      MESSAGE "You're Editing a Record," SKIP(1)
              "Either Save of Cancel Changes," SKIP
              "Exit this Process if required!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Edit MAIN-FRAME
ON CHOOSE OF Bn_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   RUN EditRecord.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Save MAIN-FRAME
ON CHOOSE OF Bn_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN Validate.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODSTR.Frq_Strategy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Frq_Strategy MAIN-FRAME
ON HELP OF PRODSTR.Frq_Strategy IN FRAME MAIN-FRAME /* Loading Strategy */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_FrqStr
  &SCOPED-DEFINE TABLE-NAME      
  &SCOPED-DEFINE DISPLAY-MSG     yes
  LC_Work = {&SELF-NAME}:SCREEN-VALUE.
  RUN help\Codes.w ("FRQCHG", False, INPUT-OUTPUT LC_WORK).
  {&SELF-NAME}:SCREEN-VALUE = LC_Work.
  &UNDEFINE DESC-FIELD
  &UNDEFINE TABLE-NAME
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Frq_Strategy MAIN-FRAME
ON LEAVE OF PRODSTR.Frq_Strategy IN FRAME MAIN-FRAME /* Loading Strategy */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_FrqStr
  &SCOPED-DEFINE TABLE-NAME      "FRQCHG"
  &SCOPED-DEFINE DISPLAY-MSG     yes
  {incl\IFHelpGo.i}
  RUN lib\GetFull.p ({&TABLE-NAME}, STRING(INTEGER({&SELF-NAME}:SCREEN-VALUE),"999"), GC_Language,
                     {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
  {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
  IF RETURN-VALUE = "ERROR" THEN DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE TABLE-NAME
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODSTR.Pyr_ID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Pyr_ID MAIN-FRAME
ON HELP OF PRODSTR.Pyr_ID IN FRAME MAIN-FRAME /* Pyramid */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_Pyramid
  &SCOPED-DEFINE DISPLAY-MSG     yes
  &SCOPED-DEFINE NO-ASSIGN       yes
  {incl\FldHelp.i "help\Pyramid.w(True,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE NO-ASSIGN
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Pyr_ID MAIN-FRAME
ON LEAVE OF PRODSTR.Pyr_ID IN FRAME MAIN-FRAME /* Pyramid */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_Pyramid
  &SCOPED-DEFINE DISPLAY-MSG     yes
  {incl\IFHelpGo.i}
   RUN lib\GetPyrDs.p ({&SELF-NAME}:SCREEN-VALUE, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
   {&DESC-FIELD}:SCREEN-VALUE = ENTRY(1,{&DESC-FIELD}).
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Rec_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Rec_Type MAIN-FRAME
ON VALUE-CHANGED OF POLCOM.Rec_Type IN FRAME MAIN-FRAME /* Record Type */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODSTR.Stamp_RegNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Stamp_RegNo MAIN-FRAME
ON HELP OF PRODSTR.Stamp_RegNo IN FRAME MAIN-FRAME /* Stamps */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_StpReg
  &SCOPED-DEFINE DISPLAY-MSG   yes
  &SCOPED-DEFINE NO-ASSIGN     yes
  {incl\FldHelp.i "help\TaxRules.w('S', True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE NO-ASSIGN
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Stamp_RegNo MAIN-FRAME
ON LEAVE OF PRODSTR.Stamp_RegNo IN FRAME MAIN-FRAME /* Stamps */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_StpReg
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\IFHelpGo.i}
  RUN lib\GetTaxRl.p ("S", INTEGER({&SELF-NAME}:SCREEN-VALUE), {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
  {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
  IF RETURN-VALUE = "ERROR" THEN DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODSTR.Tax_RegNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Tax_RegNo MAIN-FRAME
ON HELP OF PRODSTR.Tax_RegNo IN FRAME MAIN-FRAME /* Tax */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_TaxReg
  &SCOPED-DEFINE DISPLAY-MSG   yes
  &SCOPED-DEFINE NO-ASSIGN     yes
  {incl\FldHelp.i "help\TaxRules.w('T', True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE NO-ASSIGN
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Tax_RegNo MAIN-FRAME
ON LEAVE OF PRODSTR.Tax_RegNo IN FRAME MAIN-FRAME /* Tax */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_TaxReg
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\IFHelpGo.i}
  RUN lib\GetTaxRl.p ("T", INTEGER({&SELF-NAME}:SCREEN-VALUE), {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
  {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
  IF RETURN-VALUE = "ERROR" THEN DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
RUN SetFrame.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Bn_Close.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditRecord MAIN-FRAME 
PROCEDURE EditRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   DISABLE Bn_Edit {&LIST-4} POLCOM.Rec_Type.
   LL_Editing = yes.
   ENABLE {&LIST-2}.
   DISPLAY Bn_Cancel Bn_Save.
   ENABLE Bn_Save Bn_Cancel.
   APPLY "ENTRY" TO PRODSTR.Charges_Pct.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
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
  DISPLAY LC_Pyramid LC_StpReg LC_TaxReg LL_Yearly LL_Halfyearly LL_Quarterly 
          LL_Monthly LL_SInglePremium LC_FrqStr LC_CurStr LC_LocalCY 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.Pol_SerNo POLCOM.Product POLCOM.Policy_No 
          POLCOM.Policy_Seq POLCOM.PolicyName POLCOM.Inception POLCOM.Expiry 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE PRODSTR THEN 
    DISPLAY PRODSTR.Charges_Pct PRODSTR.LC_Cost_NB PRODSTR.LC_Cost_End 
          PRODSTR.Allow_Discount PRODSTR.Check_Chg PRODSTR.Check_Discount 
          PRODSTR.Pyr_ID PRODSTR.Ovrd_Period PRODSTR.Ovrd_Mode PRODSTR.Check_Com 
          PRODSTR.Com1_Rate PRODSTR.Com2_Rate PRODSTR.Com2_Period 
          PRODSTR.Com3_Rate PRODSTR.Com3_Period PRODSTR.Stamp_RegNo 
          PRODSTR.Tax_RegNo PRODSTR.Frq_Strategy PRODSTR.MinPremium 
          PRODSTR.Str_No PRODSTR.Str_Date 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE PRODUCT THEN 
    DISPLAY PRODUCT.Prod_Desc 
      WITH FRAME MAIN-FRAME.
  ENABLE POLCOM.Rec_Type Bn_Close 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT PRODUCT.FleetPol THEN DO:
      MESSAGE "Product:" PRODUCT.Product "-" PRODUCT.Prod_Desc SKIP
              "is NOT a Fleet Policy Product!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF NOT AVAILABLE PRODSTR THEN DO:
      MESSAGE "Could Not Find Fleet Policy Issuing Strategy:" SKIP(1)
              "of Policy:" POLCOM.Product "/" POLCOM.Policy_No "s/n:" POLCOM.Pol_SerNo SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   RUN lib\candoit.p ("FLEETPOL", "Edit", OUTPUT LL_Edit).
   FIND CURRENCY WHERE CURRENCY.Cur_Code = "01" NO-LOCK NO-ERROR.
   IF AVAILABLE CURRENCY THEN LC_LocalCY = CURRENCY.Cur_Desc.
   FIND CURRENCY WHERE CURRENCY.Cur_Code = PRODUCT.Cur_Code NO-LOCK NO-ERROR.
   IF AVAILABLE CURRENCY THEN LC_CurStr = CURRENCY.Cur_Desc.
   
   ASSIGN LL_Yearly        = (INDEX(PRODSTR.Frq_List, "Y") > 0)
          LL_HalfYearly    = (INDEX(PRODSTR.Frq_List, "H") > 0)
          LL_Quarterly     = (INDEX(PRODSTR.Frq_List, "Q") > 0)
          LL_Monthly       = (INDEX(PRODSTR.Frq_List, "M") > 0)
          LL_SinglePremium = (INDEX(PRODSTR.Frq_List, "S") > 0)
          Bn_Edit:SENSITIVE = (PC_Action <> "View") AND LL_Edit.
   RUN lib\GetFull.p("FRQCHG", STRING(PRODSTR.Frq_Strategy, "999"),
                     GC_Language, no, OUTPUT LC_FrqStr).
   IF RETURN-VALUE = "ERROR" THEN LC_FrqStr = "*** Error ***".

   RUN lib\GetTaxRl.p ("S", PRODSTR.Stamp_RegNo, no, OUTPUT LC_StpReg).
   RUN lib\GetTaxRl.p ("T", PRODSTR.Tax_RegNo, no, OUTPUT LC_TaxReg).

   FIND PYRAMID WHERE PYRAMID.Pyr_ID = PRODSTR.Pyr_ID NO-LOCK NO-ERROR.
   IF AVAILABLE PYRAMID 
      THEN LC_Pyramid = PYRAMID.Pyr_Name.
      ELSE LC_Pyramid = "*** Error ***".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Validate MAIN-FRAME 
PROCEDURE Validate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND CURRENT PRODSTR EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE PRODSTR THEN DO:
      MESSAGE "Record is Locked by Another User!" SKIP(1)
              "Please try sometimes later" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   
   ASSIGN {&LIST-2}
          PRODSTR.Frq_List = ((IF LL_Yearly THEN ",Y" ELSE "") +
                              (IF LL_HalfYearly THEN ",H" ELSE "") +
                              (IF LL_Quarterly THEN ",Q" ELSE "") +
                              (IF LL_Monthly THEN ",M" ELSE "") +
                              (IF LL_SinglePremium THEN ",S" ELSE "") )
          PRODSTR.Frq_List = SUBSTR(PRODSTR.Frq_List,2).
   FIND CURRENT PRODSTR NO-LOCK NO-ERROR.
   DISABLE {&LIST-2}.
   ENABLE POLCOM.Rec_Type Bn_Edit WITH FRAME MAIN-FRAME.
   HIDE Bn_Cancel Bn_Save IN FRAME MAIN-FRAME.
   LL_Editing = no.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


