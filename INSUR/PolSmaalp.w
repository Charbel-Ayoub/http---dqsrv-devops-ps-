&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: insur\PolPatch.p
  Description: Patch fields of POLCOM 

------------------------------------------------------------------------*/
/* ***************************  Definitions  ************************** */
{incl\sysvar.i}

/* Parameters Definitions ---                                           */
DEF PARAMETER BUFFER SMAALP FOR SMAALP.

/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS SMAALP.Pol_year SMAALP.BstFnd ~
SMAALP.Proposal_date SMAALP.Bst_var SMAALP.Bst_frqYearly SMAALP.Bst_Eachyr ~
SMAALP.Lstupd SMAALP.CvrA_amt SMAALP.Bst_Startyr SMAALP.Bst_nbr ~
SMAALP.SoPortDate SMAALP.CvrA_pct SMAALP.CvrA_Decreasing_amt SMAALP.PrmPct ~
SMAALP.SoPortFolio SMAALP.PayPrd SMAALP.CvrA_var SMAALP.PTD_pct_dth ~
SMAALP.VarRate SMAALP.CntrPrd SMAALP.Sales_SerNo SMAALP.CvrA_Decreasing ~
SMAALP.plamd SMAALP.GrpProduct SMAALP.DATA_LOC SMAALP.CvrB_amt ~
SMAALP.Bst_amt SMAALP.CvrB_pct SMAALP.CvrB_var SMAALP.CvrB_mth ~
SMAALP.GrpPolicy SMAALP.Income SMAALP.AgeCompMthod SMAALP.CvrC_amt ~
SMAALP.Annuity_year SMAALP.PolApl SMAALP.CvrC_pct SMAALP.CvrC_var ~
SMAALP.PREM_NO SMAALP.Retir_opt SMAALP.Ann_Year SMAALP.War_max ~
SMAALP.CvrE_amt SMAALP.PrmFnd SMAALP.FrqFees_amt SMAALP.CvrE_var ~
SMAALP.FrqRsk_Prm SMAALP.Acc_Rate SMAALP.Acc_var SMAALP.Amnd_Data ~
SMAALP.Acc_amt SMAALP.Acc_pct SMAALP.FrqAcq_Amt SMAALP.War_Rate ~
SMAALP.War_var SMAALP.War_amt SMAALP.War_pct SMAALP.FrqAloc_amt ~
SMAALP.AcqRates SMAALP.Aloc_amt SMAALP.AcqEntry SMAALP.Acq_Amt ~
SMAALP.BenfType SMAALP.Add_Fees SMAALP.PolTrac SMAALP.ClaimSerNo ~
SMAALP.benfcvbl SMAALP.Sop_Inv SMAALP.InvTotPrm SMAALP.PolDeroga ~
SMAALP.Unv_Cumul SMAALP.Rsk_Prm SMAALP.Fees_amt SMAALP.ComRates ~
SMAALP.Add_Feesyr SMAALP.ManagFees SMAALP.ComEntry SMAALP.Islamic_fund ~
SMAALP.Ann_Cumul SMAALP.POL_ACC_NO SMAALP.Prm_Cumul SMAALP.ISS_SIGN_REF ~
SMAALP.Wrn_Detail SMAALP.PRP_SIGN_REF SMAALP.Ret_reason 
&Scoped-define ENABLED-TABLES SMAALP
&Scoped-define FIRST-ENABLED-TABLE SMAALP
&Scoped-Define ENABLED-OBJECTS Btn_OK Btn_Cancel IMAGE-1 
&Scoped-Define DISPLAYED-FIELDS SMAALP.Pol_year SMAALP.BstFnd ~
SMAALP.Pol_SerNo SMAALP.Proposal_date SMAALP.Bst_var SMAALP.Bst_frqYearly ~
SMAALP.Bst_Eachyr SMAALP.Lstupd SMAALP.CvrA_amt SMAALP.Bst_Startyr ~
SMAALP.Bst_nbr SMAALP.SoPortDate SMAALP.CvrA_pct SMAALP.CvrA_Decreasing_amt ~
SMAALP.PrmPct SMAALP.SoPortFolio SMAALP.PayPrd SMAALP.CvrA_var ~
SMAALP.PTD_pct_dth SMAALP.VarRate SMAALP.CntrPrd SMAALP.Sales_SerNo ~
SMAALP.CvrA_Decreasing SMAALP.plamd SMAALP.GrpProduct SMAALP.DATA_LOC ~
SMAALP.CvrB_amt SMAALP.Bst_amt SMAALP.CvrB_pct SMAALP.CvrB_var ~
SMAALP.CvrB_mth SMAALP.GrpPolicy SMAALP.Income SMAALP.AgeCompMthod ~
SMAALP.CvrC_amt SMAALP.Annuity_year SMAALP.PolApl SMAALP.CvrC_pct ~
SMAALP.CvrC_var SMAALP.PREM_NO SMAALP.Retir_opt SMAALP.Ann_Year ~
SMAALP.War_max SMAALP.CvrE_amt SMAALP.PrmFnd SMAALP.FrqFees_amt ~
SMAALP.CvrE_var SMAALP.FrqRsk_Prm SMAALP.Acc_Rate SMAALP.Acc_var ~
SMAALP.Amnd_Data SMAALP.Acc_amt SMAALP.Acc_pct SMAALP.FrqAcq_Amt ~
SMAALP.War_Rate SMAALP.War_var SMAALP.War_amt SMAALP.War_pct ~
SMAALP.FrqAloc_amt SMAALP.AcqRates SMAALP.Aloc_amt SMAALP.AcqEntry ~
SMAALP.Acq_Amt SMAALP.BenfType SMAALP.Add_Fees SMAALP.PolTrac ~
SMAALP.ClaimSerNo SMAALP.benfcvbl SMAALP.Sop_Inv SMAALP.InvTotPrm ~
SMAALP.PolDeroga SMAALP.Unv_Cumul SMAALP.Rsk_Prm SMAALP.Fees_amt ~
SMAALP.ComRates SMAALP.Add_Feesyr SMAALP.ManagFees SMAALP.ComEntry ~
SMAALP.Islamic_fund SMAALP.Ann_Cumul SMAALP.POL_ACC_NO SMAALP.Prm_Cumul ~
SMAALP.ISS_SIGN_REF SMAALP.Wrn_Detail SMAALP.PRP_SIGN_REF SMAALP.Ret_reason 
&Scoped-define DISPLAYED-TABLES SMAALP
&Scoped-define FIRST-DISPLAYED-TABLE SMAALP


/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 SMAALP.Pol_year SMAALP.BstFnd SMAALP.Proposal_date ~
SMAALP.Bst_var SMAALP.Bst_frqYearly SMAALP.Bst_Eachyr SMAALP.Lstupd ~
SMAALP.CvrA_amt SMAALP.Bst_Startyr SMAALP.Bst_nbr SMAALP.SoPortDate ~
SMAALP.CvrA_pct SMAALP.CvrA_Decreasing_amt SMAALP.PrmPct SMAALP.SoPortFolio ~
SMAALP.PayPrd SMAALP.CvrA_var SMAALP.PTD_pct_dth SMAALP.VarRate ~
SMAALP.CntrPrd SMAALP.Sales_SerNo SMAALP.CvrA_Decreasing SMAALP.plamd ~
SMAALP.GrpProduct SMAALP.DATA_LOC SMAALP.CvrB_amt SMAALP.Bst_amt ~
SMAALP.CvrB_pct SMAALP.CvrB_var SMAALP.CvrB_mth SMAALP.GrpPolicy ~
SMAALP.Income SMAALP.AgeCompMthod SMAALP.CvrC_amt SMAALP.Annuity_year ~
SMAALP.PolApl SMAALP.CvrC_pct SMAALP.CvrC_var SMAALP.PREM_NO ~
SMAALP.Retir_opt SMAALP.Ann_Year SMAALP.War_max SMAALP.CvrE_amt ~
SMAALP.PrmFnd SMAALP.FrqFees_amt SMAALP.CvrE_var SMAALP.FrqRsk_Prm ~
SMAALP.Acc_Rate SMAALP.Acc_var SMAALP.Amnd_Data SMAALP.Acc_amt ~
SMAALP.Acc_pct SMAALP.FrqAcq_Amt SMAALP.War_Rate SMAALP.War_var ~
SMAALP.War_amt SMAALP.War_pct SMAALP.FrqAloc_amt SMAALP.AcqRates ~
SMAALP.Aloc_amt SMAALP.AcqEntry SMAALP.Acq_Amt SMAALP.BenfType ~
SMAALP.Add_Fees SMAALP.PolTrac SMAALP.ClaimSerNo SMAALP.benfcvbl ~
SMAALP.Sop_Inv SMAALP.InvTotPrm SMAALP.PolDeroga SMAALP.Unv_Cumul ~
SMAALP.Rsk_Prm SMAALP.Fees_amt SMAALP.ComRates SMAALP.Add_Feesyr ~
SMAALP.ManagFees SMAALP.ComEntry SMAALP.Islamic_fund SMAALP.Ann_Cumul ~
SMAALP.POL_ACC_NO SMAALP.Prm_Cumul SMAALP.ISS_SIGN_REF SMAALP.Wrn_Detail ~
SMAALP.PRP_SIGN_REF SMAALP.Ret_reason 
&Scoped-define List-5 SMAALP.Bst_var SMAALP.Bst_frqYearly SMAALP.Bst_Eachyr ~
SMAALP.Bst_Startyr SMAALP.Bst_nbr SMAALP.Bst_amt 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 11.4 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO 
     LABEL "Save" 
     SIZE 11.4 BY 1.14
     BGCOLOR 8 .

DEFINE IMAGE IMAGE-1
     FILENAME "gui\advisor":U
     SIZE 7.2 BY 1.57.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     SMAALP.Pol_year AT ROW 1.19 COL 37 COLON-ALIGNED
          LABEL "Year"
          VIEW-AS FILL-IN 
          SIZE 6.2 BY 1
     SMAALP.BstFnd AT ROW 1.19 COL 60.6 COLON-ALIGNED
          LABEL "BST Fund"
          VIEW-AS FILL-IN 
          SIZE 42 BY 1
     SMAALP.Pol_SerNo AT ROW 1.29 COL 12.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17.4 BY 1
     SMAALP.Proposal_date AT ROW 1.29 COL 118.8 COLON-ALIGNED
          LABEL "Prp Date"
          VIEW-AS FILL-IN 
          SIZE 16 BY 1
     SMAALP.Bst_var AT ROW 2.29 COL 74.8 COLON-ALIGNED
          LABEL "Bst Var"
          VIEW-AS FILL-IN 
          SIZE 8 BY 1
     SMAALP.Bst_frqYearly AT ROW 2.29 COL 96.6 COLON-ALIGNED
          LABEL "Bst Yearly"
          VIEW-AS FILL-IN 
          SIZE 5.8 BY 1
     SMAALP.Bst_Eachyr AT ROW 2.33 COL 60.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 4.8 BY 1
     SMAALP.Lstupd AT ROW 2.33 COL 118.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 16 BY 1
     SMAALP.CvrA_amt AT ROW 2.86 COL 11.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 24.4 BY 1
     SMAALP.Bst_Startyr AT ROW 3.33 COL 96.4 COLON-ALIGNED
          LABEL "BSTStart Year"
          VIEW-AS FILL-IN 
          SIZE 4.8 BY 1
     SMAALP.Bst_nbr AT ROW 3.43 COL 60.6 COLON-ALIGNED
          LABEL "BST# Pay"
          VIEW-AS FILL-IN 
          SIZE 4.8 BY 1
     SMAALP.SoPortDate AT ROW 3.43 COL 118.8 COLON-ALIGNED
          LABEL "SOP date"
          VIEW-AS FILL-IN 
          SIZE 16 BY 1
     SMAALP.CvrA_pct AT ROW 3.91 COL 11.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 7.6 BY 1
     SMAALP.CvrA_Decreasing_amt AT ROW 3.95 COL 25 COLON-ALIGNED
          LABEL "Amt"
          VIEW-AS FILL-IN 
          SIZE 16.8 BY 1
     SMAALP.PrmPct AT ROW 4.52 COL 88.6 COLON-ALIGNED
          LABEL "PrmPct"
          VIEW-AS FILL-IN 
          SIZE 7.4 BY 1
     SMAALP.SoPortFolio AT ROW 4.52 COL 118.8 COLON-ALIGNED
          LABEL "SOP"
          VIEW-AS FILL-IN 
          SIZE 24.4 BY 1
     SMAALP.PayPrd AT ROW 4.57 COL 74.2 COLON-ALIGNED
          LABEL "Pay Prd"
          VIEW-AS FILL-IN 
          SIZE 4.8 BY 1
     SMAALP.CvrA_var AT ROW 4.91 COL 11.8 COLON-ALIGNED
          LABEL "CvrA Var"
          VIEW-AS FILL-IN 
          SIZE 7.4 BY 1
     SMAALP.PTD_pct_dth AT ROW 5 COL 35.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 6.8 BY 1
     SMAALP.VarRate AT ROW 5.62 COL 88.6 COLON-ALIGNED
          LABEL "Var %"
          VIEW-AS FILL-IN 
          SIZE 7.8 BY 1
     SMAALP.CntrPrd AT ROW 5.67 COL 74 COLON-ALIGNED
          LABEL "Ctr Prd"
          VIEW-AS FILL-IN 
          SIZE 4.8 BY 1
     SMAALP.Sales_SerNo AT ROW 5.81 COL 118.2 COLON-ALIGNED
          LABEL "SalesSerNo"
          VIEW-AS FILL-IN 
          SIZE 17.4 BY 1
     SMAALP.CvrA_Decreasing AT ROW 5.91 COL 11.8 COLON-ALIGNED
          LABEL "Decrease"
          VIEW-AS FILL-IN 
          SIZE 9.2 BY 1
     SMAALP.plamd AT ROW 6.14 COL 35 COLON-ALIGNED
          LABEL "Amd"
          VIEW-AS FILL-IN 
          SIZE 7.2 BY 1
     SMAALP.GrpProduct AT ROW 6.95 COL 109 COLON-ALIGNED
          LABEL "Safir Product"
          VIEW-AS FILL-IN 
          SIZE 9.2 BY 1
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE .

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Dialog-Frame
     SMAALP.DATA_LOC AT ROW 6.95 COL 129 COLON-ALIGNED
          LABEL "KYNET?" FORMAT "X(40)"
          VIEW-AS FILL-IN 
          SIZE 18.8 BY 1
     SMAALP.CvrB_amt AT ROW 7.1 COL 11.6 COLON-ALIGNED
          LABEL "CvrB Amt"
          VIEW-AS FILL-IN 
          SIZE 17.6 BY 1
     SMAALP.Bst_amt AT ROW 7.1 COL 64.4 COLON-ALIGNED
          LABEL "Single Prm Amt"
          VIEW-AS FILL-IN 
          SIZE 19.2 BY 1
     SMAALP.CvrB_pct AT ROW 8.1 COL 11.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 8.2 BY 1
     SMAALP.CvrB_var AT ROW 8.1 COL 25 COLON-ALIGNED
          LABEL "Var"
          VIEW-AS FILL-IN 
          SIZE 8 BY 1
     SMAALP.CvrB_mth AT ROW 8.1 COL 38.8 COLON-ALIGNED
          LABEL "Mnth"
          VIEW-AS FILL-IN 
          SIZE 6.2 BY 1
     SMAALP.GrpPolicy AT ROW 8.1 COL 109 COLON-ALIGNED
          LABEL "Safir Policy"
          VIEW-AS FILL-IN 
          SIZE 19.4 BY 1
     SMAALP.Income AT ROW 8.29 COL 64.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 20 BY 1
     SMAALP.AgeCompMthod AT ROW 9.1 COL 48.4 COLON-ALIGNED
          LABEL "Age Method"
          VIEW-AS FILL-IN 
          SIZE 4.4 BY 1
     SMAALP.CvrC_amt AT ROW 9.19 COL 11.8 COLON-ALIGNED
          LABEL "CvrC Amt"
          VIEW-AS FILL-IN 
          SIZE 19.2 BY 1
     SMAALP.Annuity_year AT ROW 9.38 COL 81.4 COLON-ALIGNED
          LABEL "Ann years"
          VIEW-AS FILL-IN 
          SIZE 4.8 BY 1
     SMAALP.PolApl AT ROW 9.38 COL 103.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 5.2 BY 1
     SMAALP.CvrC_pct AT ROW 10.24 COL 12 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 7.4 BY 1
     SMAALP.CvrC_var AT ROW 10.24 COL 25 COLON-ALIGNED
          LABEL "Var"
          VIEW-AS FILL-IN 
          SIZE 7.4 BY 1
     SMAALP.PREM_NO AT ROW 10.33 COL 133.6 COLON-ALIGNED
          LABEL "Prm No"
          VIEW-AS FILL-IN 
          SIZE 4.8 BY 1
     SMAALP.Retir_opt AT ROW 10.38 COL 48.4 COLON-ALIGNED
          LABEL "Rtr Opt"
          VIEW-AS FILL-IN 
          SIZE 4.4 BY 1
     SMAALP.Ann_Year AT ROW 10.38 COL 68.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17.8 BY 1
     SMAALP.War_max AT ROW 10.52 COL 103.8 COLON-ALIGNED
          LABEL "War Max"
          VIEW-AS FILL-IN 
          SIZE 18 BY 1
     SMAALP.CvrE_amt AT ROW 11.33 COL 12 COLON-ALIGNED
          LABEL "CvrE Amt"
          VIEW-AS FILL-IN 
          SIZE 14.4 BY 1
     SMAALP.PrmFnd AT ROW 11.48 COL 38.4 COLON-ALIGNED
          LABEL "PrmFund"
          VIEW-AS FILL-IN 
          SIZE 47.6 BY 1
     SMAALP.FrqFees_amt AT ROW 11.71 COL 103.8 COLON-ALIGNED
          LABEL "Frq Fees Amt"
          VIEW-AS FILL-IN 
          SIZE 18 BY 1
     SMAALP.CvrE_var AT ROW 12.43 COL 12.2 COLON-ALIGNED
          LABEL "CvrE Var"
          VIEW-AS FILL-IN 
          SIZE 7.4 BY 1
     SMAALP.FrqRsk_Prm AT ROW 12.86 COL 103.8 COLON-ALIGNED
          LABEL "Frq. Risk Prm"
          VIEW-AS FILL-IN 
          SIZE 18 BY 1
     SMAALP.Acc_Rate AT ROW 13.43 COL 51.8 COLON-ALIGNED
          LABEL "Rate"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE .

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Dialog-Frame
     SMAALP.Acc_var AT ROW 13.43 COL 70 COLON-ALIGNED
          LABEL "Var"
          VIEW-AS FILL-IN 
          SIZE 7.4 BY 1
     SMAALP.Amnd_Data AT ROW 13.43 COL 126.2 NO-LABEL
          VIEW-AS EDITOR NO-WORD-WRAP SCROLLBAR-HORIZONTAL SCROLLBAR-VERTICAL
          SIZE 25.4 BY 6.33 TOOLTIP "Amend Data"
     SMAALP.Acc_amt AT ROW 13.52 COL 12 COLON-ALIGNED
          LABEL "Acc Amt"
          VIEW-AS FILL-IN 
          SIZE 18.8 BY 1
     SMAALP.Acc_pct AT ROW 13.52 COL 38.4 COLON-ALIGNED
          LABEL "Acc %"
          VIEW-AS FILL-IN 
          SIZE 6.8 BY 1
     SMAALP.FrqAcq_Amt AT ROW 14 COL 103.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 18 BY 1
     SMAALP.War_Rate AT ROW 14.52 COL 51.6 COLON-ALIGNED
          LABEL "Rate"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1
     SMAALP.War_var AT ROW 14.52 COL 69.6 COLON-ALIGNED
          LABEL "Var"
          VIEW-AS FILL-IN 
          SIZE 7.8 BY 1
     SMAALP.War_amt AT ROW 14.57 COL 11.8 COLON-ALIGNED
          LABEL "War Amt"
          VIEW-AS FILL-IN 
          SIZE 19 BY 1
     SMAALP.War_pct AT ROW 14.62 COL 38.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 6.8 BY 1
     SMAALP.FrqAloc_amt AT ROW 15.1 COL 103.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 18 BY 1
     SMAALP.AcqRates AT ROW 15.62 COL 11.8 COLON-ALIGNED
          LABEL "Acq Rates"
          VIEW-AS FILL-IN 
          SIZE 42 BY 1
     SMAALP.Aloc_amt AT ROW 16.14 COL 103.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 18 BY 1
     SMAALP.AcqEntry AT ROW 16.67 COL 12.2 COLON-ALIGNED
          LABEL "Acq Entry"
          VIEW-AS FILL-IN 
          SIZE 4.8 BY 1
     SMAALP.Acq_Amt AT ROW 16.81 COL 35.8 COLON-ALIGNED
          LABEL "Acq Amt"
          VIEW-AS FILL-IN 
          SIZE 24.2 BY 1
     SMAALP.BenfType AT ROW 16.95 COL 74.6 COLON-ALIGNED
          LABEL "Benef Type"
          VIEW-AS FILL-IN 
          SIZE 4.4 BY 1
     SMAALP.Add_Fees AT ROW 17.24 COL 103.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 18 BY 1
     SMAALP.PolTrac AT ROW 17.95 COL 35.8 COLON-ALIGNED
          LABEL "Trn Amt"
          VIEW-AS FILL-IN 
          SIZE 24.4 BY 1
     SMAALP.ClaimSerNo AT ROW 18.05 COL 12.4 COLON-ALIGNED
          LABEL "ClaimSerno"
          VIEW-AS FILL-IN 
          SIZE 12 BY 1
     SMAALP.benfcvbl AT ROW 18.1 COL 74.6 COLON-ALIGNED
          LABEL "Irv?"
          VIEW-AS FILL-IN 
          SIZE 4.8 BY 1 TOOLTIP "Irrivocable Benef?"
     SMAALP.Sop_Inv AT ROW 18.33 COL 103.8 COLON-ALIGNED
          LABEL "State of Inv"
          VIEW-AS FILL-IN 
          SIZE 18 BY 1
     SMAALP.InvTotPrm AT ROW 19.14 COL 35.8 COLON-ALIGNED
          LABEL "Inv Total Prm"
          VIEW-AS FILL-IN 
          SIZE 24.4 BY 1
     SMAALP.PolDeroga AT ROW 19.24 COL 74.6 COLON-ALIGNED
          LABEL "Derog"
          VIEW-AS FILL-IN 
          SIZE 10.2 BY 1
     SMAALP.Unv_Cumul AT ROW 19.48 COL 103.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 18 BY 1
     SMAALP.Rsk_Prm AT ROW 20.24 COL 35.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 24.4 BY 1
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE .

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Dialog-Frame
     SMAALP.Fees_amt AT ROW 20.52 COL 103.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 18 BY 1
     SMAALP.ComRates AT ROW 21.33 COL 35.6 COLON-ALIGNED
          LABEL "Com Rates"
          VIEW-AS FILL-IN 
          SIZE 42 BY 1
     SMAALP.Add_Feesyr AT ROW 21.52 COL 141.2 COLON-ALIGNED
          LABEL "Add Fees # Years"
          VIEW-AS FILL-IN 
          SIZE 4.4 BY 1.05
     SMAALP.ManagFees AT ROW 21.67 COL 103.8 COLON-ALIGNED
          LABEL "Manag Fess"
          VIEW-AS FILL-IN 
          SIZE 18 BY 1
     SMAALP.ComEntry AT ROW 22.38 COL 35.6 COLON-ALIGNED
          LABEL "ComEntry"
          VIEW-AS FILL-IN 
          SIZE 4.8 BY 1
     SMAALP.Islamic_fund AT ROW 22.43 COL 72.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 5.2 BY 1.05
     SMAALP.Ann_Cumul AT ROW 22.76 COL 103.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 18 BY 1
     SMAALP.POL_ACC_NO AT ROW 23.57 COL 45.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 44.2 BY 1
     SMAALP.Prm_Cumul AT ROW 23.81 COL 103.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 18 BY 1
     SMAALP.ISS_SIGN_REF AT ROW 23.95 COL 11.8 COLON-ALIGNED
          LABEL "Iss Sign"
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
     SMAALP.Wrn_Detail AT ROW 24.71 COL 45.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 44.4 BY 1
     Btn_OK AT ROW 24.81 COL 126.6
     Btn_Cancel AT ROW 24.81 COL 139.4
     SMAALP.PRP_SIGN_REF AT ROW 25.14 COL 12 COLON-ALIGNED
          LABEL "Prp Sign"
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
     SMAALP.Ret_reason AT ROW 25.81 COL 45.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 54.6 BY 1
     IMAGE-1 AT ROW 22.43 COL 2.4
     "Amend Data" VIEW-AS TEXT
          SIZE 15.6 BY .62 AT ROW 12.62 COL 126.6
          BGCOLOR 15 FGCOLOR 1 
     SPACE(10.19) SKIP(13.75)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Developer Policy Update"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
   EXP-POSITION                                                         */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:ROW              = 1
       FRAME Dialog-Frame:COLUMN           = 1
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN SMAALP.Acc_amt IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.Acc_pct IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.Acc_Rate IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.Acc_var IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.AcqEntry IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.AcqRates IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.Acq_Amt IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.Add_Fees IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.Add_Feesyr IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.AgeCompMthod IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.Aloc_amt IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR EDITOR SMAALP.Amnd_Data IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.Annuity_year IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.Ann_Cumul IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.Ann_Year IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.benfcvbl IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.BenfType IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.BstFnd IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.Bst_amt IN FRAME Dialog-Frame
   2 5 EXP-LABEL                                                        */
/* SETTINGS FOR FILL-IN SMAALP.Bst_Eachyr IN FRAME Dialog-Frame
   2 5                                                                  */
/* SETTINGS FOR FILL-IN SMAALP.Bst_frqYearly IN FRAME Dialog-Frame
   2 5 EXP-LABEL                                                        */
/* SETTINGS FOR FILL-IN SMAALP.Bst_nbr IN FRAME Dialog-Frame
   2 5 EXP-LABEL                                                        */
/* SETTINGS FOR FILL-IN SMAALP.Bst_Startyr IN FRAME Dialog-Frame
   2 5 EXP-LABEL                                                        */
/* SETTINGS FOR FILL-IN SMAALP.Bst_var IN FRAME Dialog-Frame
   2 5 EXP-LABEL                                                        */
/* SETTINGS FOR FILL-IN SMAALP.ClaimSerNo IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.CntrPrd IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.ComEntry IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.ComRates IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.CvrA_amt IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.CvrA_Decreasing IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.CvrA_Decreasing_amt IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.CvrA_pct IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.CvrA_var IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.CvrB_amt IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.CvrB_mth IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.CvrB_pct IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.CvrB_var IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.CvrC_amt IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.CvrC_pct IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.CvrC_var IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.CvrE_amt IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.CvrE_var IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.DATA_LOC IN FRAME Dialog-Frame
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN SMAALP.Fees_amt IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.FrqAcq_Amt IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.FrqAloc_amt IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.FrqFees_amt IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.FrqRsk_Prm IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.GrpPolicy IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.GrpProduct IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.Income IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.InvTotPrm IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.Islamic_fund IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.ISS_SIGN_REF IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.Lstupd IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.ManagFees IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.PayPrd IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.plamd IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.PolApl IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.PolDeroga IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.PolTrac IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.POL_ACC_NO IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.Pol_SerNo IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SMAALP.Pol_year IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.PREM_NO IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.PrmFnd IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.PrmPct IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.Prm_Cumul IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.Proposal_date IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.PRP_SIGN_REF IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.PTD_pct_dth IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.Retir_opt IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.Ret_reason IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.Rsk_Prm IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.Sales_SerNo IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.SoPortDate IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.SoPortFolio IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.Sop_Inv IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.Unv_Cumul IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.VarRate IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.War_amt IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.War_max IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.War_pct IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SMAALP.War_Rate IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.War_var IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SMAALP.Wrn_Detail IN FRAME Dialog-Frame
   2                                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Dialog-Frame
/* Query rebuild information for DIALOG-BOX Dialog-Frame
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Dialog-Frame */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Developer Policy Update */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* Save */
DO:
   RUN UpdatePolicy.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */
IF NOT GL_Develop THEN RETURN "".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   /*LI_PolicyNo = POLCOM.Policy_No.*/
   RUN enable_UI.
   ASSIGN IMAGE-1:TOOLTIP = "Watch it " + GC_UserID + "! What you're doing is Extremely DANGEREOUS...".
          /*LL_PolicyNo:SENSITIVE = (GC_UserID = "Nabil").*/
   WAIT-FOR CHOOSE OF Btn_Cancel 
         OR CHOOSE OF Btn_OK.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame  _DEFAULT-ENABLE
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
  IF AVAILABLE SMAALP THEN 
    DISPLAY SMAALP.Pol_year SMAALP.BstFnd SMAALP.Pol_SerNo SMAALP.Proposal_date 
          SMAALP.Bst_var SMAALP.Bst_frqYearly SMAALP.Bst_Eachyr SMAALP.Lstupd 
          SMAALP.CvrA_amt SMAALP.Bst_Startyr SMAALP.Bst_nbr SMAALP.SoPortDate 
          SMAALP.CvrA_pct SMAALP.CvrA_Decreasing_amt SMAALP.PrmPct 
          SMAALP.SoPortFolio SMAALP.PayPrd SMAALP.CvrA_var SMAALP.PTD_pct_dth 
          SMAALP.VarRate SMAALP.CntrPrd SMAALP.Sales_SerNo 
          SMAALP.CvrA_Decreasing SMAALP.plamd SMAALP.GrpProduct SMAALP.DATA_LOC 
          SMAALP.CvrB_amt SMAALP.Bst_amt SMAALP.CvrB_pct SMAALP.CvrB_var 
          SMAALP.CvrB_mth SMAALP.GrpPolicy SMAALP.Income SMAALP.AgeCompMthod 
          SMAALP.CvrC_amt SMAALP.Annuity_year SMAALP.PolApl SMAALP.CvrC_pct 
          SMAALP.CvrC_var SMAALP.PREM_NO SMAALP.Retir_opt SMAALP.Ann_Year 
          SMAALP.War_max SMAALP.CvrE_amt SMAALP.PrmFnd SMAALP.FrqFees_amt 
          SMAALP.CvrE_var SMAALP.FrqRsk_Prm SMAALP.Acc_Rate SMAALP.Acc_var 
          SMAALP.Amnd_Data SMAALP.Acc_amt SMAALP.Acc_pct SMAALP.FrqAcq_Amt 
          SMAALP.War_Rate SMAALP.War_var SMAALP.War_amt SMAALP.War_pct 
          SMAALP.FrqAloc_amt SMAALP.AcqRates SMAALP.Aloc_amt SMAALP.AcqEntry 
          SMAALP.Acq_Amt SMAALP.BenfType SMAALP.Add_Fees SMAALP.PolTrac 
          SMAALP.ClaimSerNo SMAALP.benfcvbl SMAALP.Sop_Inv SMAALP.InvTotPrm 
          SMAALP.PolDeroga SMAALP.Unv_Cumul SMAALP.Rsk_Prm SMAALP.Fees_amt 
          SMAALP.ComRates SMAALP.Add_Feesyr SMAALP.ManagFees SMAALP.ComEntry 
          SMAALP.Islamic_fund SMAALP.Ann_Cumul SMAALP.POL_ACC_NO 
          SMAALP.Prm_Cumul SMAALP.ISS_SIGN_REF SMAALP.Wrn_Detail 
          SMAALP.PRP_SIGN_REF SMAALP.Ret_reason 
      WITH FRAME Dialog-Frame.
  ENABLE SMAALP.Pol_year SMAALP.BstFnd SMAALP.Proposal_date SMAALP.Bst_var 
         SMAALP.Bst_frqYearly SMAALP.Bst_Eachyr SMAALP.Lstupd SMAALP.CvrA_amt 
         SMAALP.Bst_Startyr SMAALP.Bst_nbr SMAALP.SoPortDate SMAALP.CvrA_pct 
         SMAALP.CvrA_Decreasing_amt SMAALP.PrmPct SMAALP.SoPortFolio 
         SMAALP.PayPrd SMAALP.CvrA_var SMAALP.PTD_pct_dth SMAALP.VarRate 
         SMAALP.CntrPrd SMAALP.Sales_SerNo SMAALP.CvrA_Decreasing SMAALP.plamd 
         SMAALP.GrpProduct SMAALP.DATA_LOC SMAALP.CvrB_amt SMAALP.Bst_amt 
         SMAALP.CvrB_pct SMAALP.CvrB_var SMAALP.CvrB_mth SMAALP.GrpPolicy 
         SMAALP.Income SMAALP.AgeCompMthod SMAALP.CvrC_amt SMAALP.Annuity_year 
         SMAALP.PolApl SMAALP.CvrC_pct SMAALP.CvrC_var SMAALP.PREM_NO 
         SMAALP.Retir_opt SMAALP.Ann_Year SMAALP.War_max SMAALP.CvrE_amt 
         SMAALP.PrmFnd SMAALP.FrqFees_amt SMAALP.CvrE_var SMAALP.FrqRsk_Prm 
         SMAALP.Acc_Rate SMAALP.Acc_var SMAALP.Amnd_Data SMAALP.Acc_amt 
         SMAALP.Acc_pct SMAALP.FrqAcq_Amt SMAALP.War_Rate SMAALP.War_var 
         SMAALP.War_amt SMAALP.War_pct SMAALP.FrqAloc_amt SMAALP.AcqRates 
         SMAALP.Aloc_amt SMAALP.AcqEntry SMAALP.Acq_Amt SMAALP.BenfType 
         SMAALP.Add_Fees SMAALP.PolTrac SMAALP.ClaimSerNo SMAALP.benfcvbl 
         SMAALP.Sop_Inv SMAALP.InvTotPrm SMAALP.PolDeroga SMAALP.Unv_Cumul 
         SMAALP.Rsk_Prm SMAALP.Fees_amt SMAALP.ComRates SMAALP.Add_Feesyr 
         SMAALP.ManagFees SMAALP.ComEntry SMAALP.Islamic_fund SMAALP.Ann_Cumul 
         SMAALP.POL_ACC_NO SMAALP.Prm_Cumul SMAALP.ISS_SIGN_REF 
         SMAALP.Wrn_Detail Btn_OK Btn_Cancel SMAALP.PRP_SIGN_REF 
         SMAALP.Ret_reason IMAGE-1 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdatePolicy Dialog-Frame 
PROCEDURE UpdatePolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO TRANSACTION
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME Dialog-Frame:
   FIND CURRENT SMAALP EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE SMAALP THEN DO:
      ASSIGN {&LIST-2}.      
      FIND CURRENT SMAALP NO-LOCK NO-ERROR.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

