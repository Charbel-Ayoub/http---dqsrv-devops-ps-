&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER C-PRODUCT FOR PRODUCT.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  insur\product.w
  Description:  Insurance Products - Strategies
   Parameters:  Input        <none>
                Output       <none>
       Author:  Nabil J. Salloum
      Created:  Oct. 6, 1996
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE MODULE           PRODUCT
&SCOPED-DEFINE SUB-MODULE       PRODSTR
&SCOPED-DEFINE MAIN-TABLE       PRODUCT
&SCOPED-DEFINE MAIN-KEY         PRODUCT.Product
&SCOPED-DEFINE MAIN-LOG         PRODUCT.Product
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-BY-2        BY PRODUCT.Issue_Unit
&SCOPED-DEFINE MAIN-BY-3        BY PRODUCT.Acc_Dest
&SCOPED-DEFINE MAIN-BY-4        BY PRODUCT.Br_Code
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE M-DESC           PRODUCT.Prod_Desc
/* &SCOPED-DEFINE BUTTONS-2         */
&SCOPED-DEFINE MAIN-DISPLAY     LC_AcDest LC_Branch LC_Claim LC_Issued PRODUCT.Prod_Str ~
LC_Generator LC_CurDes
&SCOPED-DEFINE MKL              PRODUCT.Product
&SCOPED-DEFINE MKOFF            PRODUCT.Product:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          PRODUCT.Prod_Desc
&SCOPED-DEFINE M-DEL-MSG        "Product: " + {&MAIN-KEY} SKIP(1) ~
      "Note: All of its Related Records will be Deleted too!" SKIP(1)~
      "Proceed with DELETE"
&SCOPED-DEFINE MAIN-VALIDATE    insur\Product.vld
&SCOPED-DEFINE CHILD-TABLE      PRODSTR
&IF DEFINED(CHILD-TABLE) > 0 &THEN
&SCOPED-DEFINE CHILD-RELKEY     PRODSTR.Product
&SCOPED-DEFINE ACK              PRODSTR.Product = PRODUCT.Product
&SCOPED-DEFINE CHILD-KEY        PRODSTR.Str_No
&SCOPED-DEFINE CHILD-LOG        PRODSTR.Product + "-" + STRING(PRODSTR.Str_No,"999")
&SCOPED-DEFINE CHILD-WHERE      WHERE PRODSTR.Product = PRODUCT.Product
&SCOPED-DEFINE CHILD-By-1       
&SCOPED-DEFINE CHILD-By-2       
&SCOPED-DEFINE CHILD-ADD-ONE    True
/* &SCOPED-DEFINE BUTTONS-3        */
&SCOPED-DEFINE CHILD-DISPLAY    PRODSTR.Str_No LC_LocalCY LC_Pyramid PRODUCT.Prod_Desc LC_Current LC_FrqStr LC_CurStr LC_StpReg LC_TaxReg
&SCOPED-DEFINE CKL              PRODSTR.Str_Date
&SCOPED-DEFINE CKOFF            PRODSTR.Str_Date:SENSITIVE = no  
&SCOPED-DEFINE C-NXT-P          PRODSTR.Charges_Pct
&SCOPED-DEFINE C-DEL-MSG        "Strategy: " + {&MAIN-KEY} + "-" + string({&CHILD-KEY},"999") SKIP(1)~
                                   "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      False
&ENDIF

&SCOPED-DEFINE CAPS-LIST        PRODUCT.Product
&SCOPED-DEFINE CALENDAR-LIST    PRODSTR.Str_Date
&SCOPED-DEFINE MANDATORY-LIST   Pyr_ID Frq_Strategy Acc_Dest Br_Code Claim_Unit Issue_Unit ~
PolGenerator Cur_Code
&SCOPED-DEFINE RETURN-LIST      PRODSTR.Allow_Discount, PRODSTR.Check_Chg, ~
PRODSTR.Check_Com, PRODSTR.Check_Discount, LL_Halfyearly, LL_Monthly, ~
LL_Quarterly, LL_SinglePremium, LL_Yearly, PRODSTR.Ovrd_Mode, PRODUCT.Category, ~
PRODUCT.Group_Pol, PRODUCT.Ins_Person, PRODUCT.Mass_Product, PRODUCT.Long_Term, ~
PRODUCT.Medical_Data, PRODUCT.Mutliple_Risks, PRODUCT.Prod_Scod, PRODUCT.Open_Cover, ~
PRODUCT.AgeMode, CB_Evaluation, PRODUCT.Beneficiary, PRODUCT.WholePeriod, PRODUCT.FleetPolicy, ~
PRODUCT.SMAAdr, PRODUCT.Package, PRODUCT.AllowSpcFac

/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}                /* Define and Initialize Template Variables */
{incl\GetProg.i}
{incl\dq-lookup.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 4                       /* Disabled            */
       LC_ORDLST_MAIN        = "Product,1,Issuing Unit,2,A/c Dest.,3,Branch,4"
       LI_ORD_CHILD          = 0                       /* Disabled            */
       LC_ORDLST_CHILD       = "Strategy no,1".

/* APPLICATION LOCAL VARIABLES:                                               */

DEF VAR LI_ERRORS AS INT  NO-UNDO.
DEF VAR LC_ERRORS AS CHAR NO-UNDO.
DEF VAR LC_Program AS CHAR NO-UNDO.

DEF VAR Lic_Fleet AS LOG INIT NO NO-UNDO.
DEF VAR Lic_Package AS LOG INIT NO NO-UNDO.
DEF VAR Lic_PaySchedule AS LOG INIT NO NO-UNDO.
DEF VAR Lic_BAS AS LOG INIT NO NO-UNDO.
DEF VAR Lic_ALP AS LOG INIT NO NO-UNDO.
DEF VAR Lic_ULP AS LOG INIT NO NO-UNDO.
DEF VAR cBASProduct AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODSTR PRODCOND PRODUCT PRODTMPL COVERAGE

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW PRODSTR.Str_No PRODSTR.Str_Date 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define QUERY-STRING-CHILD-BRW FOR EACH PRODSTR ~
      WHERE PRODSTR.Product = PRODUCT.Product NO-LOCK
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH PRODSTR ~
      WHERE PRODSTR.Product = PRODUCT.Product NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW PRODSTR
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW PRODSTR


/* Definitions for BROWSE GENCOND-BRW                                   */
&Scoped-define FIELDS-IN-QUERY-GENCOND-BRW PRODCOND.EffectDate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-GENCOND-BRW 
&Scoped-define QUERY-STRING-GENCOND-BRW FOR EACH PRODCOND ~
      WHERE PRODCOND.Product = LC_Product NO-LOCK
&Scoped-define OPEN-QUERY-GENCOND-BRW OPEN QUERY GENCOND-BRW FOR EACH PRODCOND ~
      WHERE PRODCOND.Product = LC_Product NO-LOCK.
&Scoped-define TABLES-IN-QUERY-GENCOND-BRW PRODCOND
&Scoped-define FIRST-TABLE-IN-QUERY-GENCOND-BRW PRODCOND


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PRODUCT.Product PRODUCT.Prod_Desc ~
PRODUCT.Issue_Unit PRODUCT.Acc_Dest PRODUCT.Br_Code 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH PRODUCT NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PRODUCT NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PRODUCT


/* Definitions for BROWSE TEMPLATE-BRW                                  */
&Scoped-define FIELDS-IN-QUERY-TEMPLATE-BRW PRODTMPL.Order ~
COVERAGE.Eng_Desc PRODTMPL.Cover PRODTMPL.Main_Cover ~
(PRODTMPL.Class_Code +  "-"  +  STRING (PRODTMPL.Path_Acc, "9" )) ~
(IF (PRODTMPL.Prem_Type =  "1" ) THEN ( IF (PRODTMPL.RatePer = "A") THEN ("Rate/Annum") ELSE ("Rate/Period")) ELSE ("Flat Premium")) ~
(IF (PRODTMPL.SAR_Formula =  "0" ) THEN ("+SAR") ELSE ("")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-TEMPLATE-BRW 
&Scoped-define QUERY-STRING-TEMPLATE-BRW FOR EACH PRODTMPL ~
      WHERE PRODTMPL.Product = PRODSTR.Product ~
 AND PRODTMPL.Str_No = PRODSTR.Str_No NO-LOCK, ~
      EACH COVERAGE OF PRODTMPL NO-LOCK
&Scoped-define OPEN-QUERY-TEMPLATE-BRW OPEN QUERY TEMPLATE-BRW FOR EACH PRODTMPL ~
      WHERE PRODTMPL.Product = PRODSTR.Product ~
 AND PRODTMPL.Str_No = PRODSTR.Str_No NO-LOCK, ~
      EACH COVERAGE OF PRODTMPL NO-LOCK.
&Scoped-define TABLES-IN-QUERY-TEMPLATE-BRW PRODTMPL COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-TEMPLATE-BRW PRODTMPL
&Scoped-define SECOND-TABLE-IN-QUERY-TEMPLATE-BRW COVERAGE


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS PRODSTR.Charges_Pct PRODSTR.Allow_Discount ~
PRODSTR.Check_Chg PRODSTR.Check_Discount PRODSTR.LC_Cost_NB ~
PRODSTR.LC_Cost_End PRODSTR.Pyr_ID PRODSTR.Ovrd_Period PRODSTR.Ovrd_Mode ~
PRODSTR.Check_Com PRODSTR.Com_Type PRODSTR.Com1_Rate PRODSTR.FCom1_Rate ~
PRODSTR.Com2_Rate PRODSTR.Com2_Period PRODSTR.FCom2_Rate PRODSTR.Com3_Rate ~
PRODSTR.Com3_Period PRODSTR.FCom3_Rate PRODSTR.Frq_Strategy ~
PRODSTR.MinPremium 
&Scoped-define ENABLED-TABLES PRODSTR
&Scoped-define FIRST-ENABLED-TABLE PRODSTR
&Scoped-Define ENABLED-OBJECTS LL_Yearly LL_Halfyearly LL_Quarterly ~
LL_Monthly LL_SInglePremium B_OK_CHILD B_Cancel_CHILD BN_First_Child ~
BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
&Scoped-Define DISPLAYED-FIELDS PRODSTR.Str_No PRODSTR.Str_Date ~
PRODSTR.Charges_Pct PRODSTR.Allow_Discount PRODSTR.Check_Chg ~
PRODSTR.Check_Discount PRODSTR.LC_Cost_NB PRODSTR.LC_Cost_End ~
PRODSTR.Pyr_ID PRODSTR.Ovrd_Period PRODSTR.Ovrd_Mode PRODSTR.Check_Com ~
PRODSTR.Com_Type PRODSTR.Com1_Rate PRODSTR.FCom1_Rate PRODSTR.Com2_Rate ~
PRODSTR.Com2_Period PRODSTR.FCom2_Rate PRODSTR.Com3_Rate ~
PRODSTR.Com3_Period PRODSTR.FCom3_Rate PRODSTR.Stamp_RegNo ~
PRODSTR.Tax_RegNo PRODSTR.Frq_Strategy PRODSTR.MinPremium PRODUCT.Product ~
PRODUCT.Prod_Desc 
&Scoped-define DISPLAYED-TABLES PRODSTR PRODUCT
&Scoped-define FIRST-DISPLAYED-TABLE PRODSTR
&Scoped-define SECOND-DISPLAYED-TABLE PRODUCT
&Scoped-Define DISPLAYED-OBJECTS LC_StpReg LC_TaxReg LC_FrqStr LC_CurStr ~
LL_Yearly LL_Halfyearly LL_Quarterly LL_Monthly LL_SInglePremium LC_Current ~
LC_LocalCY LC_Pyramid cComTypeHdr 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 PRODUCT.Category PRODUCT.Prod_Scod PRODUCT.Prod_Str ~
ORDER-FILL 
&Scoped-define List-2 PRODUCT.Prod_Desc PRODUCT.Frn_Desc PRODUCT.Arab_Desc ~
PRODUCT.Prod_Scod PRODUCT.Category PRODUCT.TimeOfDay PRODUCT.Br_Code ~
PRODUCT.Issue_Unit PRODUCT.Acc_Dest PRODUCT.Claim_Unit PRODUCT.Cur_Code ~
CB_Evaluation PRODUCT.PolGenerator PRODUCT.Ins_Person PRODUCT.Long_Term ~
PRODUCT.WholePeriod PRODUCT.Mass_Product PRODUCT.Open_Cover ~
PRODUCT.Group_Pol PRODUCT.Mutliple_Risks PRODUCT.AgeMode ~
PRODUCT.MinEntryAge PRODUCT.MaxEntryAge PRODUCT.MaxCoverAge ~
PRODUCT.Beneficiary PRODUCT.Medical_Data PRODUCT.SMAAdr PRODUCT.ShortPeriod ~
PRODUCT.Prod_Str 
&Scoped-define List-3 PRODSTR.Charges_Pct PRODSTR.Allow_Discount ~
PRODSTR.Check_Chg PRODSTR.Check_Discount PRODSTR.LC_Cost_NB ~
PRODSTR.LC_Cost_End PRODSTR.Pyr_ID PRODSTR.Ovrd_Period PRODSTR.Ovrd_Mode ~
PRODSTR.Check_Com PRODSTR.Com_Type PRODSTR.Com1_Rate PRODSTR.FCom1_Rate ~
PRODSTR.Com2_Rate PRODSTR.Com2_Period PRODSTR.FCom2_Rate PRODSTR.Com3_Rate ~
PRODSTR.Com3_Period PRODSTR.FCom3_Rate PRODSTR.Stamp_RegNo ~
PRODSTR.Tax_RegNo PRODSTR.Frq_Strategy PRODSTR.MinPremium LL_Yearly ~
LL_Halfyearly LL_Quarterly LL_Monthly LL_SInglePremium 
&Scoped-define List-6 PRODUCT.ALProduct PRODUCT.ULProduct ~
PRODUCT.TemplateCode PRODUCT.ProductScope PRODUCT.Tech_Program ~
PRODUCT.Print_Program PRODUCT.SAR_Code 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN_First_Child 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Last_Child 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Next_Child 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Prev_Child 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Cancel_CHILD AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24.

DEFINE BUTTON B_HELP_CHILD 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_OK_CHILD AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE cComTypeHdr AS CHARACTER FORMAT " X(256)":U INITIAL " Not Applicable" 
      VIEW-AS TEXT 
     SIZE 19.4 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Current AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 28 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_CurStr AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN 
     SIZE 16.4 BY 1
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LC_FrqStr AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 60 BY 1
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_LocalCY AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 28 BY 1
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LC_Pyramid AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 57.4 BY 1.05
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_StpReg AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 60 BY 1
     BGCOLOR 7 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_TaxReg AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 60 BY 1
     BGCOLOR 7 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 102.6 BY .19
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-100
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 63.4 BY 4.48.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 123.4 BY .19
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-12
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 123.4 BY .19
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 67 BY 1.76.

DEFINE RECTANGLE RECT-98
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20.6 BY 4.48.

DEFINE RECTANGLE RECT-99
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 26 BY 8.62.

DEFINE VARIABLE LL_Halfyearly AS LOGICAL INITIAL no 
     LABEL "Half-Yearly":L 
     VIEW-AS TOGGLE-BOX
     SIZE 14.2 BY .67
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Monthly AS LOGICAL INITIAL no 
     LABEL "Monthly":L 
     VIEW-AS TOGGLE-BOX
     SIZE 12 BY .67
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Quarterly AS LOGICAL INITIAL no 
     LABEL "Quarterly":L 
     VIEW-AS TOGGLE-BOX
     SIZE 13.2 BY .67
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_SInglePremium AS LOGICAL INITIAL no 
     LABEL "Single Premium":L 
     VIEW-AS TOGGLE-BOX
     SIZE 18.4 BY .67
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Yearly AS LOGICAL INITIAL no 
     LABEL "Yearly":L 
     VIEW-AS TOGGLE-BOX
     SIZE 10.4 BY .67
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE BUTTON Bn_CheckProduct 
     LABEL "Check &Product":L 
     SIZE 17.6 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Components 
     LABEL "C&omponents...":L 
     SIZE 17.6 BY 1.14
     FONT 4.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Design 
     LABEL "SMA &Design":L 
     SIZE 18.2 BY 1.14
     FONT 4.

DEFINE BUTTON B_Duplicate 
     IMAGE-UP FILE "icons/copy_u.bmp":U
     IMAGE-DOWN FILE "icons/copy_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/copy_h.bmp":U
     LABEL "Duplicate Product":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_GenCond 
     LABEL "&General Conditions":L 
     SIZE 20.4 BY 1.14
     FONT 4.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "Order":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_PaySchedule 
     LABEL "Payment Sch...":L 
     SIZE 18.2 BY 1.14 TOOLTIP "Payment Schedule"
     FONT 4.

DEFINE BUTTON B_Reinsur 
     LABEL "&U/w Limits":L 
     SIZE 18.2 BY 1.14
     FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_ShortPeriod 
     LABEL "Short Period...":L 
     SIZE 18.2 BY 1.14
     FONT 4.

DEFINE BUTTON B_Template 
     LABEL "&Template":L 
     SIZE 18.2 BY 1.14
     FONT 4.

DEFINE VARIABLE LC_GenCond AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 57.4 BY 10.57 TOOLTIP "General Condition Notes"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     LABEL "Order" 
      VIEW-AS TEXT 
     SIZE 16.8 BY .62
     FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE RECT-14
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 31 BY 1.48
     BGCOLOR 15 .

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 64.6 BY 3.86.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 123.2 BY 1.86
     BGCOLOR 8 .

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE CB_Evaluation AS CHARACTER FORMAT "X(256)":U INITIAL "Acceptable" 
     LABEL "Evaluation limit" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Very Bad","Bad","Acceptable","Good","Very Good" 
     DROP-DOWN-LIST
     SIZE 17.2 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_AcDest AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Branch AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Claim AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurDes AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Generator AS CHARACTER FORMAT "X(45)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 49.6 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Issued AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 80.8 BY 1.81.

DEFINE RECTANGLE RECT-13
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 41.2 BY 16.43.

DEFINE RECTANGLE RECT-15
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 41.2 BY 3.71.

DEFINE RECTANGLE RECT-16
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 14.6 BY 3.76.

DEFINE RECTANGLE RECT-17
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 13.8 BY 2.95.

DEFINE RECTANGLE RECT-18
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27 BY 2.1.

DEFINE RECTANGLE RECT-97
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27 BY 2.52.

DEFINE VARIABLE SEL-PackList AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 12.6 BY 2.91
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE BUTTON B_Cancel_ORDER AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Help_ORDER DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_OK_ORDER AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE ORDER-RADIO AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Order 1", "1",
"Order 2", "2",
"Order 3", "3"
     SIZE 56.2 BY 4.05
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 9 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CHILD-BRW FOR 
      PRODSTR SCROLLING.

DEFINE QUERY GENCOND-BRW FOR 
      PRODCOND SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      PRODUCT SCROLLING.

DEFINE QUERY TEMPLATE-BRW FOR 
      PRODTMPL, 
      COVERAGE SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      PRODSTR.Str_No FORMAT ">>>9":U COLUMN-FGCOLOR 4
      PRODSTR.Str_Date COLUMN-LABEL "    Effective" FORMAT "99/99/9999":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 22 BY 6.14
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE GENCOND-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS GENCOND-BRW MAIN-WIN _STRUCTURED
  QUERY GENCOND-BRW NO-LOCK DISPLAY
      PRODCOND.EffectDate COLUMN-LABEL "  Effective" FORMAT "99/99/9999":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 15.2 BY 6.14
         BGCOLOR 15 FGCOLOR 4 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      PRODUCT.Product FORMAT "X(3)":U WIDTH 6.2 COLUMN-FGCOLOR 4
      PRODUCT.Prod_Desc FORMAT "X(40)":U COLUMN-FONT 4
      PRODUCT.Issue_Unit COLUMN-LABEL "Unit" FORMAT "99":U
      PRODUCT.Acc_Dest COLUMN-LABEL "A/D" FORMAT "99":U
      PRODUCT.Br_Code COLUMN-LABEL "Br" FORMAT "X":U WIDTH 2.6
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 64.6 BY 16.48
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE TEMPLATE-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS TEMPLATE-BRW MAIN-WIN _STRUCTURED
  QUERY TEMPLATE-BRW NO-LOCK DISPLAY
      PRODTMPL.Order COLUMN-LABEL " Order" FORMAT "X(3)":U COLUMN-FGCOLOR 1
            LABEL-FGCOLOR 1 LABEL-FONT 4
      COVERAGE.Eng_Desc COLUMN-LABEL " Description" FORMAT "X(44)":U
            COLUMN-FGCOLOR 1 COLUMN-FONT 4 LABEL-FGCOLOR 1 LABEL-FONT 4
      PRODTMPL.Cover COLUMN-LABEL " C o v e r" FORMAT "X(9)":U
            COLUMN-FGCOLOR 3 LABEL-FGCOLOR 15 LABEL-BGCOLOR 3 LABEL-FONT 4
      PRODTMPL.Main_Cover COLUMN-LABEL " Main?" FORMAT "yes/no":U
            COLUMN-FGCOLOR 3 LABEL-FGCOLOR 14 LABEL-BGCOLOR 3 LABEL-FONT 4
      (PRODTMPL.Class_Code +  "-"  +  STRING (PRODTMPL.Path_Acc, "9" )) COLUMN-LABEL " R/I Path" FORMAT "X(5)":U
            COLUMN-FGCOLOR 2 LABEL-FGCOLOR 15 LABEL-BGCOLOR 2 LABEL-FONT 4
      (IF (PRODTMPL.Prem_Type =  "1" ) THEN ( IF (PRODTMPL.RatePer = "A") THEN ("Rate/Annum") ELSE ("Rate/Period")) ELSE ("Flat Premium")) COLUMN-LABEL " R a t i n g" FORMAT "X(14)":U
            COLUMN-FGCOLOR 9 COLUMN-FONT 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9 LABEL-FONT 4
      (IF (PRODTMPL.SAR_Formula =  "0" ) THEN ("+SAR") ELSE ("")) COLUMN-LABEL " SAR ?" FORMAT "X(4)":U
            COLUMN-FGCOLOR 12 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 LABEL-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 56.6 BY 12
         BGCOLOR 15 FGCOLOR 4 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME CHILD-UPDATE-FRAME
     PRODSTR.Str_No AT ROW 2.19 COL 21.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Strategy no"
          VIEW-AS FILL-IN NATIVE 
          SIZE 8 BY 1
          BGCOLOR 15 FGCOLOR 4 
     PRODSTR.Str_Date AT ROW 2.19 COL 50.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Effective"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 4 
     PRODSTR.Charges_Pct AT ROW 3.24 COL 21.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODSTR.Allow_Discount AT ROW 4.38 COL 23.6
          VIEW-AS TOGGLE-BOX
          SIZE 20.8 BY .81
          FGCOLOR 1 FONT 4
     PRODSTR.Check_Chg AT ROW 3.43 COL 52.2
          VIEW-AS TOGGLE-BOX
          SIZE 18.4 BY .81
          FGCOLOR 1 FONT 4
     PRODSTR.Check_Discount AT ROW 4.38 COL 52.2
          VIEW-AS TOGGLE-BOX
          SIZE 20.2 BY .81
          FGCOLOR 1 FONT 4
     PRODSTR.LC_Cost_NB AT ROW 3.24 COL 92.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "For New Business" FORMAT ">>>,>>9.99<"
          VIEW-AS FILL-IN NATIVE 
          SIZE 16.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODSTR.LC_Cost_End AT ROW 4.29 COL 92.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "For Endorsement" FORMAT ">>>,>>9.99<"
          VIEW-AS FILL-IN NATIVE 
          SIZE 16.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODSTR.Pyr_ID AT ROW 5.67 COL 21.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Commis. Pyramid"
          VIEW-AS FILL-IN NATIVE 
          SIZE 12 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODSTR.Ovrd_Period AT ROW 7.1 COL 21.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Overriding for"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODSTR.Ovrd_Mode AT ROW 8.19 COL 23.6
          LABEL "Constant"
          VIEW-AS TOGGLE-BOX
          SIZE 12.8 BY .81
          FGCOLOR 1 FONT 4
     PRODSTR.Check_Com AT ROW 9.05 COL 23.6
          VIEW-AS TOGGLE-BOX
          SIZE 18.4 BY .81
          FGCOLOR 1 FONT 4
     PRODSTR.Com_Type AT ROW 6.29 COL 101.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Net Premium Only", "",
"Net+Charges", "1":U,
"Net+Charges+Cost", "2":U,
"Gross Premium", "3":U
          SIZE 22 BY 3.48
          FGCOLOR 1 FONT 4
     PRODSTR.Com1_Rate AT ROW 11.19 COL 73.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "1st Year" FORMAT ">9.99 %"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODSTR.FCom1_Rate AT ROW 11.19 COL 98.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN  FORMAT ">9.99 %"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODSTR.Com2_Rate AT ROW 12.29 COL 73.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Then" FORMAT ">9.99 %"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODSTR.Com2_Period AT ROW 12.29 COL 89.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "for"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125 BY 22.95
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME CHILD-UPDATE-FRAME
     PRODSTR.FCom2_Rate AT ROW 12.29 COL 98.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN  FORMAT ">9.99 %"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODSTR.Com3_Rate AT ROW 13.38 COL 73.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Then" FORMAT ">9.99 %"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODSTR.Com3_Period AT ROW 13.38 COL 89.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "for"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODSTR.FCom3_Rate AT ROW 13.38 COL 98.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN  FORMAT ">9.99 %"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODSTR.Stamp_RegNo AT ROW 14.86 COL 21.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Stamps Regulation"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_StpReg AT ROW 14.86 COL 30.2 COLON-ALIGNED NO-LABEL
     PRODSTR.Tax_RegNo AT ROW 15.91 COL 21.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Tax Regulation"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_TaxReg AT ROW 15.91 COL 30.2 COLON-ALIGNED NO-LABEL
     PRODSTR.Frq_Strategy AT ROW 17.29 COL 21.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Loading Strategy"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_FrqStr AT ROW 17.29 COL 30.2 COLON-ALIGNED NO-LABEL
     PRODSTR.MinPremium AT ROW 18.33 COL 21.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Min.Annual Prem."
          VIEW-AS FILL-IN NATIVE 
          SIZE 16 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_CurStr AT ROW 18.33 COL 38.2 COLON-ALIGNED NO-LABEL
     PRODSTR.MedExclRef AT ROW 19.43 COL 21.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Exclusions Ref"
          VIEW-AS FILL-IN NATIVE 
          SIZE 33 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LL_Yearly AT ROW 17.57 COL 105.4 HELP
          "Check to Enable Yearly Frequency"
     LL_Halfyearly AT ROW 18.38 COL 105.4 HELP
          "Check to Enable Half-yearly Frequency"
     LL_Quarterly AT ROW 19.19 COL 105.4 HELP
          "Check to Enable Quarterly Frequency"
     LL_Monthly AT ROW 19.95 COL 105.4 HELP
          "Check to Enable Monthly Frequency"
     LL_SInglePremium AT ROW 20.71 COL 105.4 HELP
          "Check to Enable Single Premium Payment"
     B_OK_CHILD AT ROW 21.38 COL 2.6 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 21.38 COL 18.6 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 21.38 COL 39
     BN_Prev_Child AT ROW 21.38 COL 44.6
     BN_Next_Child AT ROW 21.38 COL 50.2
     BN_Last_Child AT ROW 21.38 COL 55.8
     B_HELP_CHILD AT ROW 21.38 COL 61.8 HELP
          "Help"
     PRODUCT.Product AT ROW 1.14 COL 8.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 12 BY 1
          BGCOLOR 7 FGCOLOR 14 
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125 BY 22.95
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME CHILD-UPDATE-FRAME
     PRODUCT.Prod_Desc AT ROW 1.14 COL 21.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 70 BY 1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     LC_Current AT ROW 1.14 COL 92.8 COLON-ALIGNED NO-LABEL
     LC_LocalCY AT ROW 2.19 COL 92.8 COLON-ALIGNED NO-LABEL
     LC_Pyramid AT ROW 5.67 COL 34.2 COLON-ALIGNED NO-LABEL
     cComTypeHdr AT ROW 9.76 COL 97.6 COLON-ALIGNED NO-LABEL
     RECT-10 AT ROW 17 COL 1.2
     RECT-100 AT ROW 10.1 COL 61.2
     RECT-11 AT ROW 14.62 COL 1.6
     RECT-12 AT ROW 5.38 COL 1.6
     RECT-2 AT ROW 21.14 COL 1.6
     RECT-98 AT ROW 17.14 COL 104
     RECT-99 AT ROW 5.95 COL 98.6
     "Max.Com%" VIEW-AS TEXT
          SIZE 12.4 BY .62 AT ROW 10.48 COL 75.4
     " Commision Basis" VIEW-AS TEXT
          SIZE 16.8 BY .62 AT ROW 5.62 COL 99.6
          FONT 4
     " Net Premium Only" VIEW-AS TEXT
          SIZE 18 BY .62 AT ROW 9.76 COL 62.4
          FONT 4
     "Max.Com%" VIEW-AS TEXT
          SIZE 12.4 BY .62 AT ROW 10.48 COL 100.2
     "years" VIEW-AS TEXT
          SIZE 7.6 BY .62 AT ROW 7.24 COL 30.2
     " Frequencies" VIEW-AS TEXT
          SIZE 12.8 BY .62 AT ROW 16.81 COL 105
          FONT 4
     "Years" VIEW-AS TEXT
          SIZE 6.8 BY .62 AT ROW 11.57 COL 91.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125 BY 22.95
         FONT 8
         TITLE "Product Strategy":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     PRODUCT.Product AT ROW 1.14 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Product Code"
          VIEW-AS FILL-IN NATIVE 
          SIZE 10.8 BY 1
          BGCOLOR 15 FGCOLOR 4 
     PRODUCT.ALProduct AT ROW 12.86 COL 20.2
          LABEL "Advanced Life Product"
          VIEW-AS TOGGLE-BOX
          SIZE 26 BY .71
          FGCOLOR 1 FONT 4
     PRODUCT.ULProduct AT ROW 13.62 COL 23.8
          LABEL "Unit-Linked"
          VIEW-AS TOGGLE-BOX
          SIZE 15.2 BY .71
          FGCOLOR 1 FONT 4
     PRODUCT.Prod_Desc AT ROW 1.14 COL 37.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Name" FORMAT "X(60)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 63 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PRODUCT.Frn_Desc AT ROW 2.19 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Name in French" FORMAT "X(60)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 63 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PRODUCT.Arab_Desc AT ROW 3.24 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "in Arabic" FORMAT "X(60)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 63 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PRODUCT.Prod_Scod AT ROW 1.81 COL 111.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Normal", "N":U,
"Stopped", "S":U,
"External", "X":U
          SIZE 12.4 BY 2.33
          FGCOLOR 1 FONT 4
     PRODUCT.Category AT ROW 3.1 COL 85 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Life", "L":U,
"Health", "H":U,
"Non-Life", "N":U,
"Marine", "M":U
          SIZE 12.4 BY 3.14
          FGCOLOR 1 FONT 4
     PRODUCT.TimeOfDay AT ROW 4.62 COL 99.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Noon to Noon", "1":U,
"Midnignt to Midnight", "2":U
          SIZE 24 BY 1.62 TOOLTIP "Time of Day"
          FGCOLOR 1 FONT 4
     PRODUCT.Br_Code AT ROW 4.29 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "&Branch"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODUCT.Issue_Unit AT ROW 5.33 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Issuing &Unit"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODUCT.Acc_Dest AT ROW 6.38 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "A/c &Destination"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODUCT.Claim_Unit AT ROW 7.43 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Claim &Unit"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODUCT.Cur_Code AT ROW 8.48 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "&Limits C/Y"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CB_Evaluation AT ROW 9.52 COL 18 COLON-ALIGNED HELP
          "Evaluation level below which Risk will be sent to 2nd U/W."
     PRODUCT.PolGenerator AT ROW 10.62 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 12.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125 BY 22.95
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     PRODUCT.TemplateCode AT ROW 11.67 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 12.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODUCT.Ins_Person AT ROW 6.52 COL 85
          LABEL "Personal Insurance?"
          VIEW-AS TOGGLE-BOX
          SIZE 23.6 BY .86
          FGCOLOR 1 FONT 4
     PRODUCT.Long_Term AT ROW 7.33 COL 85
          LABEL "Long Term"
          VIEW-AS TOGGLE-BOX
          SIZE 14.2 BY .86
          FGCOLOR 1 FONT 4
     PRODUCT.WholePeriod AT ROW 7.33 COL 107.2
          LABEL "Whole Period"
          VIEW-AS TOGGLE-BOX
          SIZE 17 BY .86
          FGCOLOR 1 FONT 4
     PRODUCT.Mass_Product AT ROW 8.14 COL 85
          LABEL "Mass Product?"
          VIEW-AS TOGGLE-BOX
          SIZE 18.4 BY .86
          FGCOLOR 1 FONT 4
     PRODUCT.Open_Cover AT ROW 8.14 COL 107.2
          LABEL "Open Cover"
          VIEW-AS TOGGLE-BOX
          SIZE 15.6 BY .86
          FGCOLOR 1 FONT 4
     PRODUCT.Group_Pol AT ROW 9 COL 85
          LABEL "Group Policy"
          VIEW-AS TOGGLE-BOX
          SIZE 16.6 BY .86
          FGCOLOR 1 FONT 4
     PRODUCT.Mutliple_Risks AT ROW 9 COL 107.2
          LABEL "Multiple Risks"
          VIEW-AS TOGGLE-BOX
          SIZE 17 BY .86
          FGCOLOR 1 FONT 4
     PRODUCT.AgeMode AT ROW 10.67 COL 85 HELP
          "How is Age Computed based on Birthday" NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Nearest Birthday", "0":U,
"Previous Birthday", "1":U,
"Next Birthday", "2":U
          SIZE 20.4 BY 2.48 TOOLTIP "...Birthday"
          FGCOLOR 1 FONT 4
     PRODUCT.MinEntryAge AT ROW 10.67 COL 116.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Min.Entry"
          VIEW-AS FILL-IN 
          SIZE 5 BY 1 TOOLTIP "Minimum Entry Age"
          BGCOLOR 15 FGCOLOR 1 
     PRODUCT.MaxEntryAge AT ROW 11.71 COL 116.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Max.Entry"
          VIEW-AS FILL-IN 
          SIZE 5 BY 1 TOOLTIP "Maximum Entry Age"
          BGCOLOR 15 FGCOLOR 1 
     PRODUCT.MaxCoverAge AT ROW 12.71 COL 116.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Max.Cover" FORMAT ">9"
          VIEW-AS FILL-IN 
          SIZE 5 BY 1 TOOLTIP "Maximum Cover Age"
          BGCOLOR 15 FGCOLOR 1 
     PRODUCT.FleetPolicy AT ROW 14.14 COL 85
          VIEW-AS TOGGLE-BOX
          SIZE 15.2 BY .62
          FGCOLOR 1 FONT 4
     PRODUCT.Beneficiary AT ROW 14.91 COL 85
          VIEW-AS TOGGLE-BOX
          SIZE 15.4 BY .62
          FGCOLOR 1 FONT 4
     PRODUCT.Medical_Data AT ROW 15.62 COL 85
          LABEL "Needs Medical Data"
          VIEW-AS TOGGLE-BOX
          SIZE 23.4 BY .62
          FGCOLOR 1 FONT 4
     PRODUCT.SMAAdr AT ROW 16.33 COL 85
          VIEW-AS TOGGLE-BOX
          SIZE 16 BY .62 TOOLTIP "Get Subject Matter Assured Address"
          FGCOLOR 1 FONT 4
     PRODUCT.AllowSpcFac AT ROW 17.1 COL 85
          LABEL "Allow Special Facult."
          VIEW-AS TOGGLE-BOX
          SIZE 23.2 BY .62 TOOLTIP "Allow Special Facultative?"
          FGCOLOR 1 FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125 BY 22.95
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     PRODUCT.ShortPeriod AT ROW 18.67 COL 85 HELP
          "How do you Compute a Short Period Policy Premium" NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proportional /#Days", "D":U,
"%Annual Premium", "P":U
          SIZE 23.2 BY 1.81
          FGCOLOR 1 FONT 4
     PRODUCT.TestProduct AT ROW 20.86 COL 85
          VIEW-AS TOGGLE-BOX
          SIZE 16.2 BY .62
          FGCOLOR 1 FONT 4
     PRODUCT.Package AT ROW 14.14 COL 106
          LABEL "Package"
          VIEW-AS TOGGLE-BOX
          SIZE 13 BY .62 TOOLTIP "Package Product?"
          FGCOLOR 1 FONT 4
     PRODUCT.PackageCompulsory AT ROW 14.91 COL 109
          VIEW-AS TOGGLE-BOX
          SIZE 14.6 BY .62
          FGCOLOR 1 FONT 4
     SEL-PackList AT ROW 15.71 COL 111.2 HELP
          "Package List" NO-LABEL
     PRODUCT.ProductScope AT ROW 16.76 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(100)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 63 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODUCT.Tech_Program AT ROW 17.81 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Tech.Module"
          VIEW-AS FILL-IN NATIVE 
          SIZE 63 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODUCT.Print_Program AT ROW 18.86 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "SMA Print"
          VIEW-AS FILL-IN NATIVE 
          SIZE 63 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODUCT.SAR_Code AT ROW 19.91 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "PRL Vector"
          VIEW-AS FILL-IN NATIVE 
          SIZE 63 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PRODUCT.Prod_Str AT ROW 21.57 COL 113 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Active Strategy"
          VIEW-AS FILL-IN NATIVE 
          SIZE 9 BY 1
          BGCOLOR 15 FGCOLOR 1 
     B_OK_MAIN AT ROW 21.29 COL 3.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 21.29 COL 19.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 21.29 COL 52.2
     BN_Prev_Main AT ROW 21.29 COL 57.8
     BN_Next_Main AT ROW 21.29 COL 63.4
     BN_Last_Main AT ROW 21.29 COL 69
     B_HELP_MAIN AT ROW 21.29 COL 76 HELP
          "Help"
     LC_Branch AT ROW 4.29 COL 24.2 COLON-ALIGNED NO-LABEL
     LC_Issued AT ROW 5.33 COL 24.2 COLON-ALIGNED NO-LABEL
     LC_AcDest AT ROW 6.38 COL 24.2 COLON-ALIGNED NO-LABEL
     LC_Claim AT ROW 7.43 COL 24.2 COLON-ALIGNED NO-LABEL
     LC_CurDes AT ROW 8.48 COL 24.2 COLON-ALIGNED NO-LABEL
     LC_Generator AT ROW 10.62 COL 31.4 COLON-ALIGNED NO-LABEL
     RECT-1 AT ROW 21 COL 2.2
     RECT-15 AT ROW 10.33 COL 83.8
     RECT-16 AT ROW 2.67 COL 83.8
     RECT-17 AT ROW 1.48 COL 111.2
     RECT-18 AT ROW 4.33 COL 98
     RECT-97 AT ROW 18.19 COL 83.8
     RECT-13 AT ROW 6.33 COL 83.8
     " Time (Day)" VIEW-AS TEXT
          SIZE 11.6 BY .67 AT ROW 4 COL 99
          FONT 4
     " Age is" VIEW-AS TEXT
          SIZE 7.8 BY .62 AT ROW 9.95 COL 85.2
          FONT 4
     " Age" VIEW-AS TEXT
          SIZE 5 BY .62 AT ROW 9.95 COL 118.6
          FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125 BY 22.95
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     " Status" VIEW-AS TEXT
          SIZE 8.2 BY .62 AT ROW 1.14 COL 112.2
          FONT 4
     " Category" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 2.38 COL 85.2
          FONT 4
     " Short Period Premiums" VIEW-AS TEXT
          SIZE 22.6 BY .67 AT ROW 17.86 COL 85
          FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125 BY 22.95
         FONT 8
         TITLE "Insurance Product":L.

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.24 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 5.43 COL 6.4 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 7.05 COL 5 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 7.05 COL 21.4 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 7.05 COL 56.2 HELP
          "Help"
     RECT-3 AT ROW 6.76 COL 3.6
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 32.6 ROW 3.07
         SIZE 65.41 BY 9.45
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.48 COL 2.6 HELP
          "View Selected Record"
     B_Add AT ROW 1.48 COL 8.2 HELP
          "Add a New Record"
     B_Edit AT ROW 1.48 COL 13.8 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.48 COL 19.4 HELP
          "Delete Selected Record"
     B_Duplicate AT ROW 1.48 COL 30.8 HELP
          "Duplicate Product"
     B_ORDER AT ROW 1.48 COL 101.2 HELP
          "Set Display Order"
     B_Reports AT ROW 1.48 COL 106.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.48 COL 112.4 HELP
          "Help"
     Btn_Done AT ROW 1.48 COL 118 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 3.29 COL 1.8 HELP
          "Select Product"
     CHILD-BRW AT ROW 4.05 COL 67.6 HELP
          "Select Strategy"
     GENCOND-BRW AT ROW 4.05 COL 90.6 HELP
          "Gen.Conditions - Press Button to Update"
     B_Template AT ROW 4.1 COL 106.8 HELP
          "Update Product Template"
     B_Design AT ROW 5.33 COL 106.8 HELP
          "Subject Matter Assured Design"
     B_Reinsur AT ROW 6.52 COL 106.8 HELP
          "Define Product U/w Limits"
     B_PaySchedule AT ROW 7.76 COL 106.8 HELP
          "Define Product Payment Schedule"
     B_ShortPeriod AT ROW 9.05 COL 106.8 HELP
          "Short Period Premiums"
     LC_GenCond AT ROW 10.43 COL 67.6 HELP
          "General Conditions Notes" NO-LABEL
     TEMPLATE-BRW AT ROW 10.43 COL 67.6 HELP
          "Coverages by Strategy - Press Template to Update"
     PRODUCT.Category AT ROW 20.05 COL 3 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Life", "L":U,
"Health", "H":U,
"Non-Life", "N":U,
"Marine", "M":U
          SIZE 12.6 BY 3.52
          FGCOLOR 9 FONT 4
     PRODUCT.Prod_Scod AT ROW 20.05 COL 53 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Normal", "N":U,
"Stopped", "S":U,
"External", "X":U
          SIZE 12.8 BY 2.48
          FGCOLOR 4 FONT 4
     Bn_CheckProduct AT ROW 22.62 COL 68 HELP
          "Check Product Status"
     B_GenCond AT ROW 22.62 COL 86.2 HELP
          "Update Product Special Clauses"
     B_Components AT ROW 22.62 COL 107.2 HELP
          "Update Product Policy Components"
     PRODUCT.Prod_Str AT ROW 22.24 COL 32.6 COLON-ALIGNED
          LABEL "Current Str#" FORMAT " >>>9"
           VIEW-AS TEXT 
          SIZE 8.4 BY .62
          FGCOLOR 1 
     ORDER-FILL AT ROW 22.91 COL 32.6 COLON-ALIGNED
     RECT-9 AT ROW 19.91 COL 1.8
     TOOLBAR-RECT AT ROW 1.19 COL 1.8
     RECT-14 AT ROW 1.38 COL 45.6
     "Strategy" VIEW-AS TEXT
          SIZE 8.6 BY .76 AT ROW 3.24 COL 68.4
          FONT 4
     "Insurance Products" VIEW-AS TEXT
          SIZE 25.8 BY .95 AT ROW 1.62 COL 48.2
          BGCOLOR 15 FGCOLOR 9 FONT 23
     "G/Conditions" VIEW-AS TEXT
          SIZE 13.4 BY .71 AT ROW 3.24 COL 90.6
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125.2 BY 23
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: C-PRODUCT B "?" ? ims PRODUCT
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Insurance Products"
         COLUMN             = 53.4
         ROW                = 12.05
         HEIGHT             = 23
         WIDTH              = 125.2
         MAX-HEIGHT         = 23
         MAX-WIDTH          = 125.2
         VIRTUAL-HEIGHT     = 23
         VIRTUAL-WIDTH      = 125.2
         RESIZE             = yes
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
/* SETTINGS FOR FRAME CHILD-UPDATE-FRAME
   NOT-VISIBLE Custom                                                   */
ASSIGN 
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR TOGGLE-BOX PRODSTR.Allow_Discount IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "PRODSTR-FORM".

/* SETTINGS FOR FILL-IN cComTypeHdr IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PRODSTR.Charges_Pct IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX PRODSTR.Check_Chg IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX PRODSTR.Check_Com IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX PRODSTR.Check_Discount IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN PRODSTR.Com1_Rate IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN PRODSTR.Com2_Period IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PRODSTR.Com2_Rate IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN PRODSTR.Com3_Period IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PRODSTR.Com3_Rate IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR RADIO-SET PRODSTR.Com_Type IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN PRODSTR.FCom1_Rate IN FRAME CHILD-UPDATE-FRAME
   3 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN PRODSTR.FCom2_Rate IN FRAME CHILD-UPDATE-FRAME
   3 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN PRODSTR.FCom3_Rate IN FRAME CHILD-UPDATE-FRAME
   3 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN PRODSTR.Frq_Strategy IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
ASSIGN 
       PRODSTR.Frq_Strategy:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-TBL:FRQCHG".

/* SETTINGS FOR FILL-IN PRODSTR.LC_Cost_End IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN PRODSTR.LC_Cost_NB IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN LC_Current IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CurStr IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FrqStr IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_LocalCY IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Pyramid IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_StpReg IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_TaxReg IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_Halfyearly IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Monthly IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Quarterly IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_SInglePremium IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Yearly IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN PRODSTR.MedExclRef IN FRAME CHILD-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       PRODSTR.MedExclRef:HIDDEN IN FRAME CHILD-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN PRODSTR.MinPremium IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX PRODSTR.Ovrd_Mode IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PRODSTR.Ovrd_Period IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PRODUCT.Product IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PRODUCT.Prod_Desc IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PRODSTR.Pyr_ID IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
ASSIGN 
       PRODSTR.Pyr_ID:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-10 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-100 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-11 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-12 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-98 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-99 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PRODSTR.Stamp_RegNo IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE 3 EXP-LABEL                                                */
ASSIGN 
       PRODSTR.Stamp_RegNo:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN PRODSTR.Str_Date IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN PRODSTR.Str_No IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN PRODSTR.Tax_RegNo IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE 3 EXP-LABEL                                                */
ASSIGN 
       PRODSTR.Tax_RegNo:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Btn_Done MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW MAIN-BRW MAIN-FRAME */
/* BROWSE-TAB GENCOND-BRW CHILD-BRW MAIN-FRAME */
/* BROWSE-TAB TEMPLATE-BRW LC_GenCond MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_CheckProduct IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_CheckProduct:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PRODUCT-MAIN".

/* SETTINGS FOR BUTTON B_PaySchedule IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_PaySchedule:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET PRODUCT.Category IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR EDITOR LC_GenCond IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_GenCond:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LC_GenCond:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET PRODUCT.Prod_Scod IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN PRODUCT.Prod_Str IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE RECT-14 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE Custom                                                   */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN PRODUCT.Acc_Dest IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       PRODUCT.Acc_Dest:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RADIO-SET PRODUCT.AgeMode IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-HELP                                                 */
/* SETTINGS FOR TOGGLE-BOX PRODUCT.AllowSpcFac IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       PRODUCT.AllowSpcFac:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX PRODUCT.ALProduct IN FRAME MAIN-UPDATE-FRAME
   6 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PRODUCT.Arab_Desc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR TOGGLE-BOX PRODUCT.Beneficiary IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PRODUCT.Br_Code IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       PRODUCT.Br_Code:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "PRODUCT-FORM".

/* SETTINGS FOR RADIO-SET PRODUCT.Category IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR COMBO-BOX CB_Evaluation IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN PRODUCT.Claim_Unit IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       PRODUCT.Claim_Unit:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN PRODUCT.Cur_Code IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       PRODUCT.Cur_Code:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR TOGGLE-BOX PRODUCT.FleetPolicy IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       PRODUCT.FleetPolicy:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN PRODUCT.Frn_Desc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR TOGGLE-BOX PRODUCT.Group_Pol IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX PRODUCT.Ins_Person IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PRODUCT.Issue_Unit IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       PRODUCT.Issue_Unit:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LC_AcDest IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Branch IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Claim IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CurDes IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Generator IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Issued IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX PRODUCT.Long_Term IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX PRODUCT.Mass_Product IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PRODUCT.MaxCoverAge IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN PRODUCT.MaxEntryAge IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX PRODUCT.Medical_Data IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PRODUCT.MinEntryAge IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR TOGGLE-BOX PRODUCT.Mutliple_Risks IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX PRODUCT.Open_Cover IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX PRODUCT.Package IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       PRODUCT.Package:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX PRODUCT.PackageCompulsory IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       PRODUCT.PackageCompulsory:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN PRODUCT.PolGenerator IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       PRODUCT.PolGenerator:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN PRODUCT.Print_Program IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE 6 EXP-LABEL                                     */
/* SETTINGS FOR FILL-IN PRODUCT.Product IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL                                                            */
/* SETTINGS FOR FILL-IN PRODUCT.ProductScope IN FRAME MAIN-UPDATE-FRAME
   6 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN PRODUCT.Prod_Desc IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR RADIO-SET PRODUCT.Prod_Scod IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PRODUCT.Prod_Str IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-15 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-16 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-17 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-18 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-97 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PRODUCT.SAR_Code IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE 6 EXP-LABEL                                     */
/* SETTINGS FOR SELECTION-LIST SEL-PackList IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       SEL-PackList:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET PRODUCT.ShortPeriod IN FRAME MAIN-UPDATE-FRAME
   2 EXP-HELP                                                           */
/* SETTINGS FOR TOGGLE-BOX PRODUCT.SMAAdr IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PRODUCT.Tech_Program IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE 6 EXP-LABEL                                     */
/* SETTINGS FOR FILL-IN PRODUCT.TemplateCode IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       PRODUCT.TemplateCode:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR TOGGLE-BOX PRODUCT.TestProduct IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       PRODUCT.TestProduct:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET PRODUCT.TimeOfDay IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX PRODUCT.ULProduct IN FRAME MAIN-UPDATE-FRAME
   6 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX PRODUCT.WholePeriod IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "ims.PRODSTR"
     _Options          = "NO-LOCK"
     _Where[1]         = "PRODSTR.Product = PRODUCT.Product"
     _FldNameList[1]   > ims.PRODSTR.Str_No
"PRODSTR.Str_No" ? ? "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.PRODSTR.Str_Date
"PRODSTR.Str_Date" "    Effective" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME CHILD-UPDATE-FRAME
/* Query rebuild information for FRAME CHILD-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME CHILD-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE GENCOND-BRW
/* Query rebuild information for BROWSE GENCOND-BRW
     _TblList          = "ims.PRODCOND"
     _Options          = "NO-LOCK"
     _Where[1]         = "PRODCOND.Product = LC_Product"
     _FldNameList[1]   > ims.PRODCOND.EffectDate
"PRODCOND.EffectDate" "  Effective" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE GENCOND-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.PRODUCT"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.PRODUCT.Product
"PRODUCT.Product" ? ? "character" ? 4 ? ? ? ? no ? no no "6.2" yes no no "U" "" ""
     _FldNameList[2]   > ims.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" ? "X(40)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.PRODUCT.Issue_Unit
"PRODUCT.Issue_Unit" "Unit" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.PRODUCT.Acc_Dest
"PRODUCT.Acc_Dest" "A/D" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.PRODUCT.Br_Code
"PRODUCT.Br_Code" "Br" ? "character" ? ? ? ? ? ? no ? no no "2.6" yes no no "U" "" ""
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE TEMPLATE-BRW
/* Query rebuild information for BROWSE TEMPLATE-BRW
     _TblList          = "ims.PRODTMPL,ims.COVERAGE OF ims.PRODTMPL"
     _Options          = "NO-LOCK"
     _Where[1]         = "PRODTMPL.Product = PRODSTR.Product
 AND PRODTMPL.Str_No = PRODSTR.Str_No"
     _FldNameList[1]   > ims.PRODTMPL.Order
"PRODTMPL.Order" " Order" ? "character" ? 1 ? ? 1 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.COVERAGE.Eng_Desc
"COVERAGE.Eng_Desc" " Description" "X(44)" "character" ? 1 4 ? 1 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.PRODTMPL.Cover
"PRODTMPL.Cover" " C o v e r" "X(9)" "character" ? 3 ? 3 15 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.PRODTMPL.Main_Cover
"PRODTMPL.Main_Cover" " Main?" ? "logical" ? 3 ? 3 14 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"(PRODTMPL.Class_Code +  ""-""  +  STRING (PRODTMPL.Path_Acc, ""9"" ))" " R/I Path" "X(5)" ? ? 2 ? 2 15 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"(IF (PRODTMPL.Prem_Type =  ""1"" ) THEN ( IF (PRODTMPL.RatePer = ""A"") THEN (""Rate/Annum"") ELSE (""Rate/Period"")) ELSE (""Flat Premium""))" " R a t i n g" "X(14)" ? ? 9 4 9 15 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"(IF (PRODTMPL.SAR_Formula =  ""0"" ) THEN (""+SAR"") ELSE (""""))" " SAR ?" "X(4)" ? ? 12 ? 12 15 4 no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE TEMPLATE-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Insurance Products */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CHILD-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON ENTRY OF FRAME CHILD-UPDATE-FRAME /* Product Strategy */
DO:
  ASSIGN PRODSTR.Str_Date:SENSITIVE = GL_DEVELOP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME CHILD-UPDATE-FRAME /* Product Strategy */
DO:
  APPLY "CHOOSE" TO B_HELP_CHILD.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON END-ERROR OF FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Insurance Product */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODUCT.Acc_Dest
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Acc_Dest MAIN-WIN
ON HELP OF PRODUCT.Acc_Dest IN FRAME MAIN-UPDATE-FRAME /* A/c Destination */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_AcDest
  &SCOPED-DEFINE DISPLAY-MSG     yes
  {incl\FldHelp.i "help\AccDest.w(True,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Acc_Dest MAIN-WIN
ON LEAVE OF PRODUCT.Acc_Dest IN FRAME MAIN-UPDATE-FRAME /* A/c Destination */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_AcDest
  &SCOPED-DEFINE DISPLAY-MSG     yes
   Assign {&SELF-NAME}.
   {incl\IfHelpGo.i}
   RUN lib\GetADest.p ({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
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


&Scoped-define SELF-NAME PRODUCT.AllowSpcFac
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.AllowSpcFac MAIN-WIN
ON VALUE-CHANGED OF PRODUCT.AllowSpcFac IN FRAME MAIN-UPDATE-FRAME /* Allow Special Facult. */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.ALProduct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.ALProduct MAIN-WIN
ON VALUE-CHANGED OF PRODUCT.ALProduct IN FRAME MAIN-UPDATE-FRAME /* Advanced Life Product */
DO:
   RUN OVCALProduct.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_CheckProduct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_CheckProduct MAIN-WIN
ON CHOOSE OF Bn_CheckProduct IN FRAME MAIN-FRAME /* Check Product */
DO:
  IF AVAILABLE {&CHILD-TABLE} THEN DO:
     RUN CheckProduct.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_First_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Child MAIN-WIN
ON CHOOSE OF BN_First_Child IN FRAME CHILD-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_First_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Main MAIN-WIN
ON CHOOSE OF BN_First_Main IN FRAME MAIN-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
   RUN SetMainFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Last_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Child MAIN-WIN
ON CHOOSE OF BN_Last_Child IN FRAME CHILD-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
   RUN SetMainFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Next_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Child MAIN-WIN
ON CHOOSE OF BN_Next_Child IN FRAME CHILD-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
   RUN SetMainFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Prev_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Child MAIN-WIN
ON CHOOSE OF BN_Prev_Child IN FRAME CHILD-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
   RUN SetMainFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.Br_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Br_Code MAIN-WIN
ON HELP OF PRODUCT.Br_Code IN FRAME MAIN-UPDATE-FRAME /* Branch */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_Branch
  &SCOPED-DEFINE DISPLAY-MSG     yes
  {incl\FldHelp.i "help\Br_code.w(True,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Br_Code MAIN-WIN
ON LEAVE OF PRODUCT.Br_Code IN FRAME MAIN-UPDATE-FRAME /* Branch */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_Branch
  &SCOPED-DEFINE DISPLAY-MSG     yes
   Assign {&SELF-NAME}.
   {incl\IfHelpGo.i}
   RUN lib\GetBrnch.p ({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Done */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   {incl\TM-ADD.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_CHILD MAIN-WIN
ON CHOOSE OF B_Cancel_CHILD IN FRAME CHILD-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KCLC.i}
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
&Scoped-define SELF-NAME B_Components
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Components MAIN-WIN
ON CHOOSE OF B_Components IN FRAME MAIN-FRAME /* Components... */
DO:
  IF AVAILABLE {&MAIN-TABLE} THEN DO:
     RUN ProductComponents.
  END.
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


&Scoped-define SELF-NAME B_Design
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Design MAIN-WIN
ON CHOOSE OF B_Design IN FRAME MAIN-FRAME /* SMA Design */
DO:
   RUN SMA-Design.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Duplicate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Duplicate MAIN-WIN
ON CHOOSE OF B_Duplicate IN FRAME MAIN-FRAME /* Duplicate Product */
DO:
   IF NOT AVAILABLE PRODUCT THEN RETURN "".
   IF PRODUCT.Group_Pol OR 
      LOOKUP(PRODUCT.Product, "GRA,GRH,GRL") > 0 THEN DO:
      MESSAGE "You Cannot Duplicate a Group Product!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   LC_Work = "".
   RUN insur\product_dupl.p(product.product, OUTPUT LC_Work).
   IF RETURN-VALUE <> "" THEN DO: 
      MESSAGE "Replicating the Product:" PRODUCT.Product SKIP(1)
              "FAILED with ERROR:" RETURN-VALUE SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
   ELSE DO:
       MESSAGE "A New Product:" LC_Work "Was Created as" SKIP(1)
               "a REPLICATE of Product:" PRODUCT.Product SKIP(1)
          VIEW-AS ALERT-BOX INFORMATION.
   END.
   {&open-query-main-brw}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   {incl\TM-EDIT.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_GenCond
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_GenCond MAIN-WIN
ON CHOOSE OF B_GenCond IN FRAME MAIN-FRAME /* General Conditions */
DO:
  IF AVAILABLE {&MAIN-TABLE} THEN DO:
     RUN Gen-Conditions.
  END.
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_HELP_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_CHILD MAIN-WIN
ON CHOOSE OF B_HELP_CHILD IN FRAME CHILD-UPDATE-FRAME /* Help */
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_CHILD MAIN-WIN
ON CHOOSE OF B_OK_CHILD IN FRAME CHILD-UPDATE-FRAME /* OK */
DO:
   {incl\TM-OKC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_CHILD MAIN-WIN
ON ENTRY OF B_OK_CHILD IN FRAME CHILD-UPDATE-FRAME /* OK */
DO:
    RUN OEBChildOK.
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
   RUN SetMainFrame.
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


&Scoped-define SELF-NAME B_PaySchedule
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_PaySchedule MAIN-WIN
ON CHOOSE OF B_PaySchedule IN FRAME MAIN-FRAME /* Payment Sch... */
DO:
  IF AVAILABLE {&MAIN-TABLE} THEN DO:
     RUN insur\ProdPSch.w (BUFFER PRODUCT).
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reinsur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reinsur MAIN-WIN
ON CHOOSE OF B_Reinsur IN FRAME MAIN-FRAME /* U/w Limits */
DO:
  IF AVAILABLE {&MAIN-TABLE} THEN DO:
     RUN UWLimits.
  END.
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


&Scoped-define SELF-NAME B_ShortPeriod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ShortPeriod MAIN-WIN
ON CHOOSE OF B_ShortPeriod IN FRAME MAIN-FRAME /* Short Period... */
DO:
  IF AVAILABLE {&MAIN-TABLE} THEN DO:
     RUN insur\PShortPer.w (BUFFER PRODUCT).
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Template
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Template MAIN-WIN
ON CHOOSE OF B_Template IN FRAME MAIN-FRAME /* Template */
DO:
   RUN ProductTemplate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.Category
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Category MAIN-WIN
ON VALUE-CHANGED OF PRODUCT.Category IN FRAME MAIN-FRAME /* Category */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODUCT.Category
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Category MAIN-WIN
ON VALUE-CHANGED OF PRODUCT.Category IN FRAME MAIN-UPDATE-FRAME /* Category */
DO:
   RUN OVCCategory.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Evaluation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Evaluation MAIN-WIN
ON VALUE-CHANGED OF CB_Evaluation IN FRAME MAIN-UPDATE-FRAME /* Evaluation limit */
DO:
   ASSIGN PRODUCT.Eval_Limit = CB_Evaluation:LOOKUP(CB_Evaluation:SCREEN-VALUE).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME PRODSTR.Charges_Pct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Charges_Pct MAIN-WIN
ON ENTRY OF PRODSTR.Charges_Pct IN FRAME CHILD-UPDATE-FRAME /* Charges */
DO:
   RUN SetMedExcl.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON CTRL-J OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     RUN EDIT_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON DELETE-CHARACTER OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     RUN DELETE_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON ENTRY OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-CHEnt.i}
   RUN ChildBrwEntry.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON INSERT-MODE OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Add:SENSITIVE = yes THEN DO:
     RUN ADD_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     RUN EDIT_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RETURN OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     RUN VIEW_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     RUN VIEW_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON VALUE-CHANGED OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-CHVCh.i}
   RUN ChildBrwChanged.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODUCT.Claim_Unit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Claim_Unit MAIN-WIN
ON HELP OF PRODUCT.Claim_Unit IN FRAME MAIN-UPDATE-FRAME /* Claim Unit */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_Claim
  &SCOPED-DEFINE DISPLAY-MSG     no
  {incl\FldHelp.i "help\Unit_Id.w('D', True,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Claim_Unit MAIN-WIN
ON LEAVE OF PRODUCT.Claim_Unit IN FRAME MAIN-UPDATE-FRAME /* Claim Unit */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_Claim
  &SCOPED-DEFINE DISPLAY-MSG     yes
   Assign {&SELF-NAME}.
   {incl\IfHelpGo.i}
   RUN lib\GetUnit.p ({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME PRODSTR.Com_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Com_Type MAIN-WIN
ON VALUE-CHANGED OF PRODSTR.Com_Type IN FRAME CHILD-UPDATE-FRAME /* Commission Type */
DO:
   RUN OVCComType.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODUCT.Cur_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Cur_Code MAIN-WIN
ON HELP OF PRODUCT.Cur_Code IN FRAME MAIN-UPDATE-FRAME /* Limits C/Y */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_CurDes
  &SCOPED-DEFINE DISPLAY-MSG     no
  {incl\FldHelp.i "help\Cur_Code.w(False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Cur_Code MAIN-WIN
ON LEAVE OF PRODUCT.Cur_Code IN FRAME MAIN-UPDATE-FRAME /* Limits C/Y */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_CurDes
  &SCOPED-DEFINE DISPLAY-MSG     no
   Assign {&SELF-NAME}.
   {incl\IfHelpGo.i}
   RUN lib\GetCYDes.p({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT LC_WORK).
   ASSIGN {&DESC-FIELD}:SCREEN-VALUE = ENTRY(1, LC_WORK).
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.FleetPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.FleetPolicy MAIN-WIN
ON VALUE-CHANGED OF PRODUCT.FleetPolicy IN FRAME MAIN-UPDATE-FRAME /* Fleet Policy */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME PRODSTR.Frq_Strategy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Frq_Strategy MAIN-WIN
ON HELP OF PRODSTR.Frq_Strategy IN FRAME CHILD-UPDATE-FRAME /* Loading Strategy */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_FrqStr
  &SCOPED-DEFINE TABLE-NAME      "FRQCHG"
  &SCOPED-DEFINE DISPLAY-MSG     yes
   {incl\CodeHelp.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE TABLE-NAME
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Frq_Strategy MAIN-WIN
ON LEAVE OF PRODSTR.Frq_Strategy IN FRAME CHILD-UPDATE-FRAME /* Loading Strategy */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_FrqStr
  &SCOPED-DEFINE TABLE-NAME      "FRQCHG"
  &SCOPED-DEFINE DISPLAY-MSG     yes
  ASSIGN {&SELF-NAME}.
  {incl\IFHelpGo.i}
  RUN lib\GetFull.p ({&TABLE-NAME}, string({&SELF-NAME},"999"), GC_Language,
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


&Scoped-define BROWSE-NAME GENCOND-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME GENCOND-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GENCOND-BRW MAIN-WIN
ON ENTRY OF GENCOND-BRW IN FRAME MAIN-FRAME
DO:
   RUN GenCondBrwEntry.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GENCOND-BRW MAIN-WIN
ON VALUE-CHANGED OF GENCOND-BRW IN FRAME MAIN-FRAME
DO:
  LC_GenCond = PRODCOND.GCondNotes.
  DISPLAY LC_GenCond
     WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODUCT.Ins_Person
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Ins_Person MAIN-WIN
ON VALUE-CHANGED OF PRODUCT.Ins_Person IN FRAME MAIN-UPDATE-FRAME /* Personal Insurance? */
DO:
   RUN OVCInsPerson.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.Issue_Unit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Issue_Unit MAIN-WIN
ON HELP OF PRODUCT.Issue_Unit IN FRAME MAIN-UPDATE-FRAME /* Issuing Unit */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_Issued
  &SCOPED-DEFINE DISPLAY-MSG     yes
  {incl\FldHelp.i "help\Unit_Id.w('D', True,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Issue_Unit MAIN-WIN
ON LEAVE OF PRODUCT.Issue_Unit IN FRAME MAIN-UPDATE-FRAME /* Issuing Unit */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_Issued
  &SCOPED-DEFINE DISPLAY-MSG     yes
   Assign {&SELF-NAME}.
   {incl\IfHelpGo.i}
   RUN lib\GetUnit.p ({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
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


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     RUN EDIT_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     RUN DELETE_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
   RUN MainBrwEntry.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Add:SENSITIVE = yes THEN DO:
     RUN ADD_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     RUN EDIT_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     RUN VIEW_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     RUN VIEW_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
  RUN MainBrwChanged.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME PRODSTR.MedExclRef
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.MedExclRef MAIN-WIN
ON HELP OF PRODSTR.MedExclRef IN FRAME CHILD-UPDATE-FRAME /* Exclusions Ref */
DO:
   RUN OHMedExcl.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.MedExclRef MAIN-WIN
ON LEAVE OF PRODSTR.MedExclRef IN FRAME CHILD-UPDATE-FRAME /* Exclusions Ref */
DO:
   RUN OLMedExcl.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODUCT.Package
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Package MAIN-WIN
ON VALUE-CHANGED OF PRODUCT.Package IN FRAME MAIN-UPDATE-FRAME /* Package */
DO:
   RUN OVCPackage.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.PackageCompulsory
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.PackageCompulsory MAIN-WIN
ON VALUE-CHANGED OF PRODUCT.PackageCompulsory IN FRAME MAIN-UPDATE-FRAME /* Compulsory */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.PolGenerator
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.PolGenerator MAIN-WIN
ON HELP OF PRODUCT.PolGenerator IN FRAME MAIN-UPDATE-FRAME /* Generator */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_Generator
  &SCOPED-DEFINE DISPLAY-MSG     no
  {incl\FldHelp.i "help\PolGen.w(False,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.PolGenerator MAIN-WIN
ON LEAVE OF PRODUCT.PolGenerator IN FRAME MAIN-UPDATE-FRAME /* Generator */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_Generator
  &SCOPED-DEFINE DISPLAY-MSG     no
   Assign {&SELF-NAME}.
   {incl\IfHelpGo.i}
   RUN lib\GetPolGn.p ({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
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


&Scoped-define SELF-NAME PRODUCT.Print_Program
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Print_Program MAIN-WIN
ON LEAVE OF PRODUCT.Print_Program IN FRAME MAIN-UPDATE-FRAME /* SMA Print */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Product MAIN-WIN
ON ENTRY OF PRODUCT.Product IN FRAME MAIN-UPDATE-FRAME /* Product Code */
DO:
   ASSIGN CB_Evaluation:INNER-LINES = 5.
   RUN SetMainFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Product MAIN-WIN
ON LEAVE OF PRODUCT.Product IN FRAME MAIN-UPDATE-FRAME /* Product Code */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE  MAIN-BUFFER.Product = {&SELF-NAME}:SCREEN-VALUE
   {incl\TM-MUniq.i}
   ASSIGN PRODUCT.Product = CAPS(PRODUCT.Product:SCREEN-VALUE)
          PRODUCT.Product:SCREEN-VALUE = PRODUCT.Product.
   &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.ProductScope
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.ProductScope MAIN-WIN
ON LEAVE OF PRODUCT.ProductScope IN FRAME MAIN-UPDATE-FRAME /* Scope */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.Prod_Desc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Prod_Desc MAIN-WIN
ON ENTRY OF PRODUCT.Prod_Desc IN FRAME MAIN-UPDATE-FRAME /* Name */
DO:
   APPLY "VALUE-CHANGED" TO PRODUCT.Category.
   IF PRODUCT.WholePeriod:SENSITIVE THEN
      APPLY "VALUE-CHANGED" TO PRODUCT.WholePeriod.
   ASSIGN CB_Evaluation:INNER-LINES = 5
          PRODUCT.SMAAdr:SENSITIVE  = (PRODUCT.TemplateCode = "").
   RUN SetMainFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME PRODUCT.Prod_Scod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Prod_Scod MAIN-WIN
ON VALUE-CHANGED OF PRODUCT.Prod_Scod IN FRAME MAIN-FRAME /* Status */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODUCT.Prod_Str
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Prod_Str MAIN-WIN
ON LEAVE OF PRODUCT.Prod_Str IN FRAME MAIN-UPDATE-FRAME /* Active Strategy */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} > 0 THEN DO:
      FIND CHILD-BUFFER WHERE CHILD-BUFFER.Product = PRODUCT.Product
                          AND CHILD-BUFFER.Str_No  = {&SELF-NAME} NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CHILD-BUFFER THEN
         {incl\MsgRNA.i "IN0104"}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME PRODSTR.Pyr_ID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Pyr_ID MAIN-WIN
ON HELP OF PRODSTR.Pyr_ID IN FRAME CHILD-UPDATE-FRAME /* Commis. Pyramid */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_Pyramid
  &SCOPED-DEFINE DISPLAY-MSG     yes
  {incl\FldHelp.i "help\Pyramid.w(True,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Pyr_ID MAIN-WIN
ON LEAVE OF PRODSTR.Pyr_ID IN FRAME CHILD-UPDATE-FRAME /* Commis. Pyramid */
DO:
  &SCOPED-DEFINE DESC-FIELD      LC_Pyramid
  &SCOPED-DEFINE DISPLAY-MSG     yes
   Assign {&SELF-NAME}.
   {incl\IfHelpGo.i}
   RUN lib\GetPyrDs.p ({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODUCT.SAR_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.SAR_Code MAIN-WIN
ON LEAVE OF PRODUCT.SAR_Code IN FRAME MAIN-UPDATE-FRAME /* PRL Vector */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-PackList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-PackList MAIN-WIN
ON HELP OF SEL-PackList IN FRAME MAIN-UPDATE-FRAME
DO:
   RUN OnHelpPackList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-PackList MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF SEL-PackList IN FRAME MAIN-UPDATE-FRAME
DO:
   IF LC_Action = "View" THEN RETURN NO-APPLY.
   APPLY "HELP" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME PRODSTR.Stamp_RegNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Stamp_RegNo MAIN-WIN
ON HELP OF PRODSTR.Stamp_RegNo IN FRAME CHILD-UPDATE-FRAME /* Stamps Regulation */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_StpReg
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\FldHelp.i "help\TaxRules.w('S', True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Stamp_RegNo MAIN-WIN
ON LEAVE OF PRODSTR.Stamp_RegNo IN FRAME CHILD-UPDATE-FRAME /* Stamps Regulation */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_StpReg
  &SCOPED-DEFINE DISPLAY-MSG   yes
  Assign {&SELF-NAME}.
  {incl\IFHelpGo.i}
  RUN lib\GetTaxRl.p ("S", {&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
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


&Scoped-define SELF-NAME PRODSTR.Str_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Str_Date MAIN-WIN
ON LEAVE OF PRODSTR.Str_Date IN FRAME CHILD-UPDATE-FRAME /* Effective */
DO:
  ASSIGN {&SELF-NAME}.
  FIND FIRST CHILD-BUFFER WHERE CHILD-BUFFER.Product = PRODUCT.Product
                            AND CHILD-BUFFER.Str_No  < PRODSTR.Str_No
                            NO-LOCK NO-ERROR.
  IF AVAILABLE CHILD-BUFFER AND
     CHILD-BUFFER.Str_Date >= {&SELF-NAME} THEN
     {incl\MsgRNA.i "IN0107"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODSTR.Tax_RegNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Tax_RegNo MAIN-WIN
ON HELP OF PRODSTR.Tax_RegNo IN FRAME CHILD-UPDATE-FRAME /* Tax Regulation */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_TaxReg
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\FldHelp.i "help\TaxRules.w('T', True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODSTR.Tax_RegNo MAIN-WIN
ON LEAVE OF PRODSTR.Tax_RegNo IN FRAME CHILD-UPDATE-FRAME /* Tax Regulation */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_TaxReg
  &SCOPED-DEFINE DISPLAY-MSG   yes
  Assign {&SELF-NAME}.
  {incl\IFHelpGo.i}
  RUN lib\GetTaxRl.p ("T", {&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODUCT.Tech_Program
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.Tech_Program MAIN-WIN
ON LEAVE OF PRODUCT.Tech_Program IN FRAME MAIN-UPDATE-FRAME /* Tech.Module */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME TEMPLATE-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME TEMPLATE-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TEMPLATE-BRW MAIN-WIN
ON ENTRY OF TEMPLATE-BRW IN FRAME MAIN-FRAME
DO:
   RUN TemplateBrwEntry.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODUCT.TemplateCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.TemplateCode MAIN-WIN
ON HELP OF PRODUCT.TemplateCode IN FRAME MAIN-UPDATE-FRAME /* Template */
DO:
  {incl\FldHelp.i "help\TmplStr.w(True,INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.TemplateCode MAIN-WIN
ON LEAVE OF PRODUCT.TemplateCode IN FRAME MAIN-UPDATE-FRAME /* Template */
DO:
   ASSIGN {&SELF-NAME}.
   {incl\IfHelpGo.i}
   
RUN OLTemplate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.TestProduct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.TestProduct MAIN-WIN
ON VALUE-CHANGED OF PRODUCT.TestProduct IN FRAME MAIN-UPDATE-FRAME /* Test Mode */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.ULProduct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.ULProduct MAIN-WIN
ON VALUE-CHANGED OF PRODUCT.ULProduct IN FRAME MAIN-UPDATE-FRAME /* Unit-Linked */
DO:
   RUN OVC-ULProduct.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODUCT.WholePeriod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODUCT.WholePeriod MAIN-WIN
ON VALUE-CHANGED OF PRODUCT.WholePeriod IN FRAME MAIN-UPDATE-FRAME /* Whole Period */
DO:
   RUN OVCWholePeriod.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

{insur\Product.msc}                 /* MAIN  Table SPECIAL Code - Void file */
&IF DEFINED(CHILD-TABLE) > 0 &THEN
{insur\ProdStr.csc}                 /* CHILD Table SPECIAL Code - Void file */
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckProduct MAIN-WIN 
PROCEDURE CheckProduct :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   MESSAGE "Yet to be Done!".
   APPLY "ENTRY" TO SELF.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ChildBrwChanged MAIN-WIN 
PROCEDURE ChildBrwChanged :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF AVAILABLE PRODSTR THEN DO:
      ASSIGN TEMPLATE-BRW:NUM-LOCKED-COLUMNS = 1
             LL_Work = (PRODSTR.Str_No >= 1 AND 
                        PRODSTR.Str_No >= PRODUCT.Prod_Str) OR GL_Develop
             B_Delete:SENSITIVE   = LL_Work
             B_Edit:SENSITIVE     = LL_Work
             B_Design:SENSITIVE   = ((ENTRY(1,B_Design:PRIVATE-DATA) = "1") AND
                                     /* LL_Work AND */
                                     NOT PRODUCT.Group_Pol AND
                                     PRODUCT.Prod_Scod <> "X") OR GL_Develop.
      OPEN QUERY TEMPLATE-BRW
       FOR EACH PRODTMPL
                   WHERE PRODTMPL.Product = PRODSTR.Product AND
                         PRODTMPL.Str_No  = PRODSTR.Str_No 
                     USE-INDEX PRODORDER NO-LOCK,
           EACH COVERAGE OF PRODTMPL NO-LOCK.
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ChildBrwEntry MAIN-WIN 
PROCEDURE ChildBrwEntry :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN Bn_CheckProduct:SENSITIVE = no
          B_GenCond:SENSITIVE = no
          B_Reinsur:SENSITIVE = no
          B_Components:SENSITIVE = no
          B_PaySchedule:SENSITIVE = no
          B_ShortPeriod:SENSITIVE = no.
   IF AVAILABLE PRODSTR THEN
      ASSIGN B_Template:SENSITIVE = (ENTRY(1,B_Template:PRIVATE-DATA) = "1")
             B_Design:SENSITIVE   = (ENTRY(1,B_Design:PRIVATE-DATA) = "1").
   ELSE 
      ASSIGN B_Template:SENSITIVE = no
             B_Design:SENSITIVE   = no.
      
   DO WITH FRAME MAIN-FRAME:
      HIDE LC_GenCond.
      VIEW TEMPLATE-BRW.
   END.
END.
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
  DISPLAY LC_StpReg LC_TaxReg LC_FrqStr LC_CurStr LL_Yearly LL_Halfyearly 
          LL_Quarterly LL_Monthly LL_SInglePremium LC_Current LC_LocalCY 
          LC_Pyramid cComTypeHdr 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE PRODSTR THEN 
    DISPLAY PRODSTR.Str_No PRODSTR.Str_Date PRODSTR.Charges_Pct 
          PRODSTR.Allow_Discount PRODSTR.Check_Chg PRODSTR.Check_Discount 
          PRODSTR.LC_Cost_NB PRODSTR.LC_Cost_End PRODSTR.Pyr_ID 
          PRODSTR.Ovrd_Period PRODSTR.Ovrd_Mode PRODSTR.Check_Com 
          PRODSTR.Com_Type PRODSTR.Com1_Rate PRODSTR.FCom1_Rate 
          PRODSTR.Com2_Rate PRODSTR.Com2_Period PRODSTR.FCom2_Rate 
          PRODSTR.Com3_Rate PRODSTR.Com3_Period PRODSTR.FCom3_Rate 
          PRODSTR.Stamp_RegNo PRODSTR.Tax_RegNo PRODSTR.Frq_Strategy 
          PRODSTR.MinPremium 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE PRODUCT THEN 
    DISPLAY PRODUCT.Product PRODUCT.Prod_Desc 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE PRODSTR.Charges_Pct PRODSTR.Allow_Discount PRODSTR.Check_Chg 
         PRODSTR.Check_Discount PRODSTR.LC_Cost_NB PRODSTR.LC_Cost_End 
         PRODSTR.Pyr_ID PRODSTR.Ovrd_Period PRODSTR.Ovrd_Mode PRODSTR.Check_Com 
         PRODSTR.Com_Type PRODSTR.Com1_Rate PRODSTR.FCom1_Rate 
         PRODSTR.Com2_Rate PRODSTR.Com2_Period PRODSTR.FCom2_Rate 
         PRODSTR.Com3_Rate PRODSTR.Com3_Period PRODSTR.FCom3_Rate 
         PRODSTR.Frq_Strategy PRODSTR.MinPremium LL_Yearly LL_Halfyearly 
         LL_Quarterly LL_Monthly LL_SInglePremium B_OK_CHILD B_Cancel_CHILD 
         BN_First_Child BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  DISPLAY LC_GenCond ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE PRODUCT THEN 
    DISPLAY PRODUCT.Category PRODUCT.Prod_Scod PRODUCT.Prod_Str 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_Duplicate B_ORDER B_Reports B_HELP 
         Btn_Done MAIN-BRW CHILD-BRW GENCOND-BRW B_Template B_Design B_Reinsur 
         B_ShortPeriod TEMPLATE-BRW PRODUCT.Category PRODUCT.Prod_Scod 
         B_GenCond B_Components 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY CB_Evaluation LC_Branch LC_Issued LC_AcDest LC_Claim LC_CurDes 
          LC_Generator 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE PRODUCT THEN 
    DISPLAY PRODUCT.Product PRODUCT.ALProduct PRODUCT.ULProduct PRODUCT.Prod_Desc 
          PRODUCT.Frn_Desc PRODUCT.Arab_Desc PRODUCT.Prod_Scod PRODUCT.Category 
          PRODUCT.TimeOfDay PRODUCT.Br_Code PRODUCT.Issue_Unit PRODUCT.Acc_Dest 
          PRODUCT.Claim_Unit PRODUCT.Cur_Code PRODUCT.PolGenerator 
          PRODUCT.Ins_Person PRODUCT.Long_Term PRODUCT.WholePeriod 
          PRODUCT.Mass_Product PRODUCT.Open_Cover PRODUCT.Group_Pol 
          PRODUCT.Mutliple_Risks PRODUCT.AgeMode PRODUCT.MinEntryAge 
          PRODUCT.MaxEntryAge PRODUCT.MaxCoverAge PRODUCT.Beneficiary 
          PRODUCT.Medical_Data PRODUCT.SMAAdr PRODUCT.ShortPeriod 
          PRODUCT.ProductScope PRODUCT.Prod_Str 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE PRODUCT.Product PRODUCT.ALProduct PRODUCT.ULProduct PRODUCT.Prod_Desc 
         PRODUCT.Prod_Scod PRODUCT.TimeOfDay PRODUCT.Br_Code PRODUCT.Issue_Unit 
         PRODUCT.Acc_Dest PRODUCT.Claim_Unit PRODUCT.Cur_Code 
         PRODUCT.PolGenerator PRODUCT.Ins_Person PRODUCT.Long_Term 
         PRODUCT.WholePeriod PRODUCT.Mass_Product PRODUCT.Open_Cover 
         PRODUCT.Group_Pol PRODUCT.Mutliple_Risks PRODUCT.MaxEntryAge 
         PRODUCT.MaxCoverAge PRODUCT.Beneficiary PRODUCT.Medical_Data 
         PRODUCT.SMAAdr PRODUCT.ShortPeriod PRODUCT.ProductScope 
         PRODUCT.Prod_Str B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
         BN_Next_Main BN_Last_Main B_HELP_MAIN RECT-13 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER RECT-3 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Gen-Conditions MAIN-WIN 
PROCEDURE Gen-Conditions :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN Hide_Frames.
   RUN insur\ProdCond.w (MAIN-REC, MAIN-WIN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   RUN Show_MAIN_FRAME.
   OPEN QUERY GENCOND-BRW
        FOR EACH PRODCOND
                 WHERE PRODCOND.Product = PRODUCT.Product NO-LOCK.
   APPLY "ENTRY" TO SELF.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenCondBrwEntry MAIN-WIN 
PROCEDURE GenCondBrwEntry :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN B_Add:SENSITIVE    = no
          B_Delete:SENSITIVE = no
          B_Edit:SENSITIVE   = no
          B_Open:SENSITIVE   = no
          B_ORDER:SENSITIVE  = no
          Bn_CheckProduct:SENSITIVE = no
          B_GenCond:SENSITIVE  = no
          B_Reinsur:SENSITIVE  = no
          B_Template:SENSITIVE = no
          B_Design:SENSITIVE   = no
          B_Components:SENSITIVE = no
          B_PaySchedule:SENSITIVE = no
          B_ShortPeriod:SENSITIVE = no.
  IF AVAILABLE PRODCOND THEN DO WITH FRAME MAIN-FRAME:
     HIDE TEMPLATE-BRW.
     VIEW LC_GenCond.
     ENABLE LC_GenCond.
  END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MainBrwChanged MAIN-WIN 
PROCEDURE MainBrwChanged :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF AVAILABLE PRODUCT THEN DO:
       ASSIGN B_Duplicate:VISIBLE = (Entry(1,B_Duplicate:PRIVATE-DATA) = "1") /*GL_Develop*/.
       OPEN QUERY GENCOND-BRW
           FOR EACH PRODCOND
                    WHERE PRODCOND.Product = PRODUCT.Product NO-LOCK.
       IF AVAILABLE PRODSTR THEN DO:
           ASSIGN TEMPLATE-BRW:NUM-LOCKED-COLUMNS = 1.
           OPEN QUERY TEMPLATE-BRW
           FOR EACH PRODTMPL WHERE PRODTMPL.Product = PRODSTR.Product 
                               AND PRODTMPL.Str_No  = PRODSTR.Str_No 
               USE-INDEX PRODORDER NO-LOCK,
               EACH COVERAGE OF PRODTMPL NO-LOCK.
       END.
       ELSE DO:
           OPEN QUERY TEMPLATE-BRW
               FOR EACH PRODTMPL WHERE PRODTMPL.Product = ?  
                                   AND PRODTMPL.Str_No  = ? NO-LOCK,
                   EACH COVERAGE OF PRODTMPL NO-LOCK.
       END.
   END.
   ELSE DO:
       ASSIGN B_Duplicate:VISIBLE =  NO.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MainBrwEntry MAIN-WIN 
PROCEDURE MainBrwEntry :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF AVAILABLE PRODUCT 
      THEN ASSIGN Bn_CheckProduct:SENSITIVE = (Entry(1,Bn_CheckProduct:PRIVATE-DATA) = "1")
                  B_Duplicate:SENSITIVE = (Entry(1,B_Duplicate:PRIVATE-DATA) = "1")
                  B_GenCond:SENSITIVE = (Entry(1,B_GenCond:PRIVATE-DATA) = "1")
                  B_Reinsur:SENSITIVE = (Entry(1,B_Reinsur:PRIVATE-DATA) = "1")
                  B_Components:SENSITIVE = (Entry(1,B_Components:PRIVATE-DATA) = "1")
                  B_ShortPeriod:SENSITIVE = (Entry(1,B_ShortPeriod:PRIVATE-DATA) = "1")
                  B_PaySchedule:SENSITIVE = (Entry(1,B_PaySchedule:PRIVATE-DATA) = "1").
      ELSE ASSIGN Bn_CheckProduct:SENSITIVE = no
                  B_Duplicate:SENSITIVE = NO
                  B_GenCond:SENSITIVE = no
                  B_Reinsur:SENSITIVE = no
                  B_Components:SENSITIVE = no
                  B_ShortPeriod:SENSITIVE = no
                  B_PaySchedule:SENSITIVE = no.
   ASSIGN B_Template:SENSITIVE = no
          B_Design:SENSITIVE   = no.
   DO WITH FRAME MAIN-FRAME:
      HIDE LC_GenCond.
      VIEW TEMPLATE-BRW.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OEBChildOK MAIN-WIN 
PROCEDURE OEBChildOK :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME CHILD-UPDATE-FRAME:
    IF PRODUCT.Category = "H" THEN
       DISPLAY PRODSTR.MedExclRef WITH FRAME CHILD-UPDATE-FRAME.
    ELSE
       HIDE PRODSTR.MedExclRef IN FRAME CHILD-UPDATE-FRAME.
    IF PRODSTR.Com_Type = "" THEN DO:
       cComTypeHdr:SCREEN-VALUE = " Not Applicable".
    END.
    ELSE DO:
       cComTypeHdr:SCREEN-VALUE = ENTRY(INTEGER(PRODSTR.Com_Type),"Net+Charges,Net+Charges+Cost,Gross Premium").
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OHMedExcl MAIN-WIN 
PROCEDURE OHMedExcl :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME CHILD-UPDATE-FRAME:
   LC_Work = "".
   IF GC_CoDir = "SNA" THEN DO:
                           RUN help\MedGnXl.w(no, INPUT-OUTPUT LC_Work).
   END.
   ELSE DO:
      RUN help\GenExcl.w(no, INPUT-OUTPUT LC_Work).
   END.
   IF LC_Work = "" THEN RETURN "".
   ASSIGN PRODSTR.MedExclRef:SCREEN-VALUE = ENTRY(1,LC_Work).
   APPLY "ENTRY" TO PRODSTR.MedExclRef.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OLMedExcl MAIN-WIN 
PROCEDURE OLMedExcl :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME CHILD-UPDATE-FRAME:
   ASSIGN PRODSTR.MedExclRef.
   IF PRODSTR.MedExclRef <> "" THEN DO:
      IF GC_CoDir = "SNA" THEN DO:
                              FIND MEDGNXL WHERE MEDGNXL.ExclRef = PRODSTR.MedExclRef NO-LOCK NO-ERROR.
                              IF NOT AVAILABLE MEDGNXL THEN DO:
                                 MESSAGE "Invalid Medical General Exclusions Reference!" SKIP(1)
                                    VIEW-AS ALERT-BOX ERROR.
                                 APPLY "HELP" TO PRODSTR.MedExclRef.
                              END.
      END.
      ELSE DO:
                              FIND CODES WHERE CODES.Tbl_Name = "_MED-PROD-EXCL"
                                           AND CODES.CODE = PRODSTR.MedExclRef NO-LOCK NO-ERROR.
                              IF NOT AVAILABLE CODES THEN DO:
                                 MESSAGE "Invalid Medical General Exclusions Reference!" SKIP(1)
                                    VIEW-AS ALERT-BOX ERROR.
                                 APPLY "HELP" TO PRODSTR.MedExclRef.
                              END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OLTemplate MAIN-WIN 
PROCEDURE OLTemplate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-UPDATE-FRAME:
   IF PRODUCT.TemplateCode <> "" THEN DO:
      FIND TABLES WHERE TABLES.Tbl_Name = "_$" + PRODUCT.TemplateCode NO-LOCK NO-ERROR.
      IF NOT AVAILABLE TABLES THEN DO:
         APPLY "HELP" TO PRODUCT.TemplateCode.
         RETURN "".
      END.
      ASSIGN PRODUCT.SMAAdr = no
             PRODUCT.SMAAdr:SENSITIVE = no
             PRODUCT.SMAAdr:SCREEN-VALUE = "no".
   END.
   ELSE DO:
      ASSIGN PRODUCT.SMAAdr:SENSITIVE = yes.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OnHelpPackList MAIN-WIN 
PROCEDURE OnHelpPackList :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   IF LC_Action = "View" THEN RETURN "".
   LC_Work = (IF SEL-PackList:LIST-ITEMS = ? THEN "" ELSE SEL-PackList:LIST-ITEMS).
   RUN help\SelProd.w (no, PRODUCT.Product, INPUT-OUTPUT LC_Work).
   IF LC_Work = "" THEN DO:
      MESSAGE "You need to Select the Other Product(s)" SKIP
              "which constitute the Package Product you are" SKIP
              "Defining. At least one other Product is required!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
   ELSE DO:
      ASSIGN SEL-PackList:LIST-ITEMS = LC_Work
             SEL-PackList = ENTRY(1,LC_Work)
             PRODUCT.PackageList = SEL-PackList:LIST-ITEMS.
      DISPLAY SEL-PackList WITH FRAME MAIN-UPDATE-FRAME.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
/* -----------------------------------------------------------
  Purpose:    Open Query and Set Index using the BY clause
  Parameters:  <none>
  Notes:      IF No B_ORDER Button is needed adjust this code.
-------------------------------------------------------------*/

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    insur\product.oqr
 &SCOPED-DEFINE CHILD-OTHER-INDEXES   incl\void.i
DO:
  {incl\TM-IPOQr.i}
END.

 &UNDEFINE MAIN-OTHER-INDEXES
 &UNDEFINE CHILD-OTHER-INDEXES
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-ULProduct MAIN-WIN 
PROCEDURE OVC-ULProduct :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   IF NOT Lic_ALP OR
      NOT Lic_ULP THEN DO:
      ASSIGN PRODUCT.ULProduct:SCREEN-VALUE = "no"
             PRODUCT.ULProduct = no.
      /* MESSAGE "You are Not Licensed for Unit-Link Products!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION. */
      RETURN "".
   END.
   ASSIGN PRODUCT.ULProduct.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVCALProduct MAIN-WIN 
PROCEDURE OVCALProduct :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   IF NOT Lic_ALP THEN DO:
      ASSIGN PRODUCT.ALProduct:SCREEN-VALUE = "no"
             PRODUCT.ALProduct = no
             PRODUCT.ULProduct = no.
      /* MESSAGE "You are Not Licensed for Advanced Life Products!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION. */
      RETURN "".
   END.
   ASSIGN PRODUCT.ALProduct.
   IF PRODUCT.ALProduct THEN DO:
      ENABLE PRODUCT.ULProduct.
   END.
   ELSE DO:
      ASSIGN PRODUCT.ULProduct = no
             PRODUCT.ULProduct:SCREEN-VALUE = "no".
      DISABLE PRODUCT.ULProduct.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVCCategory MAIN-WIN 
PROCEDURE OVCCategory :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   ASSIGN PRODUCT.Category.
   IF PRODUCT.Category = "M" THEN DO:
      ASSIGN PRODUCT.Ins_Person               = no
             PRODUCT.Ins_Person:SCREEN-VALUE  = "no"
             PRODUCT.Ins_Person:SENSITIVE     = yes.
      APPLY "VALUE-CHANGED" TO PRODUCT.Ins_Person.
      ASSIGN PRODUCT.Long_Term                = no
             PRODUCT.Long_Term:SCREEN-VALUE   = "no"
             PRODUCT.Long_Term:SENSITIVE      = no
             PRODUCT.Group_Pol                = no
             PRODUCT.Group_Pol:SCREEN-VALUE   = "no"
             PRODUCT.Group_Pol:SENSITIVE      = no
             PRODUCT.Ins_Person:SENSITIVE     = no
             PRODUCT.Open_Cover:SENSITIVE     = yes
             PRODUCT.WholePeriod              = yes
             PRODUCT.WholePeriod:SCREEN-VALUE = "yes"
             PRODUCT.WholePeriod:SENSITIVE    = no
             PRODUCT.ALProduct                = no
             PRODUCT.ALProduct:SCREEN-VALUE   = "no"
             PRODUCT.ALProduct:SENSITIVE      = no
             PRODUCT.ULProduct                = no
             PRODUCT.ULProduct:SCREEN-VALUE   = "no"
             PRODUCT.ULProduct:SENSITIVE      = no.
   END.
   ELSE DO:
      ASSIGN PRODUCT.Ins_Person:SCREEN-VALUE = STRING(PRODUCT.Ins_Person,"yes/no")
             PRODUCT.Ins_Person:SENSITIVE    = yes
             PRODUCT.Long_Term:SENSITIVE     = yes
             PRODUCT.Group_Pol:SENSITIVE     = yes
             PRODUCT.Open_Cover              = no
             PRODUCT.Open_Cover:SCREEN-VALUE = "no"
             PRODUCT.Open_Cover:SENSITIVE    = no
             PRODUCT.WholePeriod:SENSITIVE   = yes.

      IF PRODUCT.Category = "L" THEN DO:
         ASSIGN PRODUCT.ALProduct:SENSITIVE     = yes
                PRODUCT.ULProduct:SENSITIVE     = yes.
      END.
      ELSE DO:
         ASSIGN PRODUCT.ALProduct              = no
                PRODUCT.ALProduct:SCREEN-VALUE = "no"
                PRODUCT.ALProduct:SENSITIVE    = no
                PRODUCT.ULProduct              = no
                PRODUCT.ULProduct:SCREEN-VALUE = "no"
                PRODUCT.ULProduct:SENSITIVE    = no.
      END.
      APPLY "VALUE-CHANGED" TO PRODUCT.Ins_Person.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVCComType MAIN-WIN 
PROCEDURE OVCComType :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME CHILD-UPDATE-FRAME:
   ASSIGN PRODSTR.Com_Type.
   IF PRODSTR.Com_Type = "" THEN DO:
      ASSIGN PRODSTR.FCom1_Rate:SCREEN-VALUE = "0.00 %"
             PRODSTR.FCom2_Rate:SCREEN-VALUE = "0.00 %"
             PRODSTR.FCom3_Rate:SCREEN-VALUE = "0.00 %"
             cComTypeHdr = " Not Applicable"
             cComTypeHdr:SCREEN-VALUE = cComTypeHdr.
      DISABLE PRODSTR.FCom1_Rate PRODSTR.FCom2_Rate PRODSTR.FCom3_Rate
         WITH FRAME CHILD-UPDATE-FRAME.
   END.
   ELSE DO:
       cComTypeHdr = ENTRY(INTEGER(PRODSTR.Com_Type),"Net+Charges,Net+Charges+Cost,Gross Premium").
       DISPLAY cComTypeHdr PRODSTR.FCom1_Rate PRODSTR.FCom2_Rate PRODSTR.FCom3_Rate
          WITH FRAME CHILD-UPDATE-FRAME.
       ENABLE PRODSTR.FCom1_Rate PRODSTR.FCom2_Rate PRODSTR.FCom3_Rate
         WITH FRAME CHILD-UPDATE-FRAME.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVCInsPerson MAIN-WIN 
PROCEDURE OVCInsPerson :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   ASSIGN PRODUCT.Ins_Person
          PRODUCT.Mutliple_Risks:SENSITIVE  = yes
          PRODUCT.Group_Pol:SENSITIVE       = yes
          PRODUCT.Long_Term:SENSITIVE       = yes.

   IF PRODUCT.Ins_Person THEN DO:
      ASSIGN PRODUCT.AgeMode:SENSITIVE        = yes
             PRODUCT.MaxEntryAge:SENSITIVE    = yes
             PRODUCT.MinEntryAge:SENSITIVE    = yes
             PRODUCT.MaxCoverAge:SENSITIVE    = yes
             PRODUCT.Beneficiary:SENSITIVE    = yes
             PRODUCT.Medical_Data:SENSITIVE   = yes
             /*PRODUCT.WholePeriod              = yes*/
           PRODUCT.WholePeriod:SCREEN-VALUE = "no".
      APPLY "VALUE-CHANGE" TO PRODUCT.WholePeriod.
      ASSIGN PRODUCT.WholePeriod:SENSITIVE    = NO.
   END.
   ELSE DO:
      ASSIGN PRODUCT.WholePeriod:SENSITIVE     = YES
             PRODUCT.AgeMode:SENSITIVE      = no
             PRODUCT.MaxEntryAge:SENSITIVE  = no
             PRODUCT.MinEntryAge:SENSITIVE  = no
             PRODUCT.MaxCoverAge:SENSITIVE  = no
          /* PRODUCT.Beneficiary:SENSITIVE  = no */
             PRODUCT.Medical_Data:SENSITIVE = no
             PRODUCT.AgeMode = "0"
             PRODUCT.MaxEntryAge  = 0
             PRODUCT.MaxCoverAge  = 0
             PRODUCT.MinEntryAge  = 0
          /* PRODUCT.Beneficiary  = no */
             PRODUCT.Medical_Data = no
             PRODUCT.AgeMode:SCREEN-VALUE      = "0"
             PRODUCT.MinEntryAge:SCREEN-VALUE  = ""
             PRODUCT.MaxEntryAge:SCREEN-VALUE  = ""
             PRODUCT.MaxCoverAge:SCREEN-VALUE  = ""
          /* PRODUCT.Beneficiary:SCREEN-VALUE  = "no" */
             PRODUCT.Medical_Data:SCREEN-VALUE = "no".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVCPackage MAIN-WIN 
PROCEDURE OVCPackage :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   ASSIGN PRODUCT.Package.
   IF PRODUCT.Package THEN DO:
      IF PRODUCT.PackageList = "" THEN
         ASSIGN SEL-PackList:LIST-ITEMS = ?
                SEL-PackList = ?.
      ELSE 
         ASSIGN 
SEL-PackList:LIST-ITEMS = PRODUCT.PackageList
                SEL-PackList = ENTRY(1, PRODUCT,PackageList).
      DISPLAY SEL-PackList PRODUCT.PackageCompulsory.
      ENABLE SEL-PackList PRODUCT.PackageCompulsory.
   END.
   ELSE DO:
      ASSIGN PRODUCT.PackageCompulsory = no
             PRODUCT.PackageList = "".
      HIDE SEL-PackList PRODUCT.PackageCompulsory IN FRAME MAIN-UPDATE-FRAME.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVCWholePeriod MAIN-WIN 
PROCEDURE OVCWholePeriod :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   ASSIGN PRODUCT.WholePeriod.
   IF PRODUCT.WholePeriod THEN
      ASSIGN /* PRODUCT.Mutliple_Risks:SENSITIVE    = no
             PRODUCT.Mutliple_Risks              = no
             PRODUCT.Mutliple_Risks:SCREEN-VALUE = "no" */
             PRODUCT.Long_Term:SENSITIVE         = no
             PRODUCT.Long_Term                   = no
             PRODUCT.Long_Term:SCREEN-VALUE      = "no"
             PRODUCT.Group_Pol:SENSITIVE         = no
             PRODUCT.Group_Pol                   = no
             PRODUCT.Group_Pol:SCREEN-VALUE      = "no".
   ELSE
      ASSIGN /* PRODUCT.Mutliple_Risks:SENSITIVE    = yes */
             PRODUCT.Long_Term:SENSITIVE         = yes
             PRODUCT.Group_Pol:SENSITIVE         = yes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProductComponents MAIN-WIN 
PROCEDURE ProductComponents :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN Hide_Frames.
   RUN insur\ProdSpcl.w (MAIN-REC, MAIN-WIN).
   RUN Show_MAIN_FRAME.
   APPLY "ENTRY" TO SELF.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProductTemplate MAIN-WIN 
PROCEDURE ProductTemplate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF AVAILABLE PRODSTR THEN DO:
      RUN Hide_Frames.
/*      RUN insur\ProdTmpl.w (CHILD-REC, MAIN-WIN).*/
      ASSIGN LC_Program = GetProgram("insur\ProdTmpl.w", GL_Develop).
      RUN VALUE(LC_Program) (CHILD-REC, MAIN-WIN).
      RUN Show_MAIN_FRAME.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
      APPLY "ENTRY" TO CHILD-BRW.
   END.    
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetMainFrame MAIN-WIN 
PROCEDURE SetMainFrame :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DEF VAR LL_UsedProduct AS LOG NO-UNDO.
DO WITH FRAME MAIN-UPDATE-FRAME:
   ASSIGN LL_UsedProduct = CAN-FIND (FIRST POLCOM WHERE POLCOM.Rec_Type = "1"
                                              AND POLCOM.Product = PRODUCT.Product NO-LOCK).
   IF NOT GL_Develop THEN
      HIDE {&LIST-6}.
   ELSE DO:
      DISPLAY {&LIST-6}.
      IF LC_Action <> "View" THEN DO:
         ENABLE {&LIST-6}.
         RUN OVCCategory.
         RUN OVCALProduct.
      END.
   END.
   IF LL_UsedProduct THEN
      HIDE PRODUCT.TestProduct.
   ELSE
      DISPLAY PRODUCT.TestProduct.

   DISPLAY PRODUCT.FleetPolicy WHEN Lic_Fleet
           PRODUCT.Package WHEN Lic_Package.
   ASSIGN SEL-PackList:VISIBLE = PRODUCT.Package
          PRODUCT.PackageCompulsory:VISIBLE = PRODUCT.Package.
   IF LC_Action <> "View" THEN DO: 
      ENABLE PRODUCT.FleetPolicy WHEN Lic_Fleet
             PRODUCT.Package WHEN Lic_Package
             PRODUCT.PackageCompulsory WHEN PRODUCT.Package

             SEL-PackList WHEN PRODUCT.Package
             PRODUCT.TestProduct WHEN NOT LL_UsedProduct.
   END.
   ELSE DO:
      IF PRODUCT.Package THEN
         ENABLE SEL-PackList.
      ELSE
         HIDE SEL-PackList.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetMedExcl MAIN-WIN 
PROCEDURE SetMedExcl :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME CHILD-UPDATE-FRAME:
   IF PRODUCT.Category = "H" THEN DO:
      DISPLAY PRODSTR.MedExclRef.
      ENABLE PRODSTR.MedExclRef.
   END.
   ELSE DO:
      HIDE PRODSTR.MedExclRef.
   END.
   RUN OVCComType.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTables MAIN-WIN 
PROCEDURE SetTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN RETURN "NO-SYSENV".
   ASSIGN Lic_Fleet = (LOOKUP("FLT", SYSENV.CRCField, "-") > 0)
          Lic_Package = (LOOKUP("PAK", SYSENV.CRCField, "-") > 0)
          Lic_BAS = (LOOKUP("BAS", SYSENV.CRCField, "-") > 0)
          Lic_ALP = (LOOKUP("ALP", SYSENV.CRCField, "-") > 0)
          Lic_ULP = (LOOKUP("ULP", SYSENV.CRCField, "-") > 0)
          Lic_PaySchedule = (LOOKUP("PPS", SYSENV.CRCField, "-") > 0).
   RUN lib\GetCYDes.p ("01", no, OUTPUT LC_WORK).
   ASSIGN LC_LocalCY = "Policy Cost in " + ENTRY(2, LC_WORK)
          MAIN-BRW:NUM-LOCKED-COLUMNS = 2.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SMA-Design MAIN-WIN 
PROCEDURE SMA-Design :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
 DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE {&CHILD-TABLE} THEN DO:
       IF PRODUCT.TemplateCode = "" THEN DO:
          IF PRODUCT.Tech_Program = "" AND
             NOT PRODUCT.ALProduct THEN DO:
             ASSIGN MAIN-WIN:VISIBLE = no.
             RUN insur\ProdSMA.w (CHILD-REC,MAIN-WIN).
             ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
                    MAIN-WIN:VISIBLE = yes.
          END.
          ELSE DO:
             IF PRODUCT.ALProduct THEN DO:
                ASSIGN LC_Program = GetProgram("insur\Prod\ALPStr.w", GL_Develop)
                       MAIN-WIN:VISIBLE = no.
                RUN VALUE(LC_Program) (PRODSTR.Product, PRODSTR.Str_No).
                ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
                       MAIN-WIN:VISIBLE = yes.
             END.
             ELSE DO:
                LC_Program = GetProgram(PRODUCT.Tech_Program, GL_Develop).
                IF SEARCH(LC_Program) = ? THEN DO:
                   LC_Work = (IF GL_Develop THEN PRODUCT.Tech_Program ELSE "").
                   MESSAGE "Subject Matter Assured Program Not Found!" SKIP
                           LC_Work
                      VIEW-AS ALERT-BOX ERROR.
                   RETURN "ERROR".
                END.
                ASSIGN MAIN-WIN:VISIBLE = no.
                RUN VALUE(LC_Program) (PRODUCT.Product, 0).
                ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
                       MAIN-WIN:VISIBLE = yes.
             END.
          END.
       END.
       ELSE DO:
          ASSIGN LC_Work = "_$" + PRODUCT.TemplateCode.
          RUN insur\tech\PrdStr.w (CHILD-REC, LC_Work, MAIN-WIN).
       END.
    END.
    APPLY "ENTRY" TO B_Design.
 END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE TemplateBrwEntry MAIN-WIN 
PROCEDURE TemplateBrwEntry :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN B_Add:SENSITIVE = no
          B_Delete:SENSITIVE = no
          B_Edit:SENSITIVE = no
          B_Open:SENSITIVE = no
          B_ORDER:SENSITIVE = no
          Bn_CheckProduct:SENSITIVE = no
          B_GenCond:SENSITIVE  = no
          B_Reinsur:SENSITIVE  = no
          B_Template:SENSITIVE = no
          B_Design:SENSITIVE   = no
          B_Components:SENSITIVE = no
          B_PaySchedule:SENSITIVE = no
          B_ShortPeriod:SENSITIVE = no.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
   -----------------------------------------------------------------*/
DO:
  {incl\TM-IPUBt.i}
END.
B_DUPLICATE:SENSITIVE = B_DUPLICATE:SENSITIVE AND GL_DEVELOP.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UWLimits MAIN-WIN 
PROCEDURE UWLimits :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN Hide_Frames.
   RUN insur\ProdRi.w (MAIN-REC, MAIN-WIN).
   RUN Show_MAIN_FRAME.
   APPLY "ENTRY" TO SELF.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

