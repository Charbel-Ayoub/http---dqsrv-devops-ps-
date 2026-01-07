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
DEF PARAMETER BUFFER POLCOM FOR POLCOM.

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
&Scoped-Define ENABLED-FIELDS POLCOM.Policy_Seq POLCOM.Und_Yr ~
POLCOM.FirstInception POLCOM.PolicyName POLCOM.Proposal POLCOM.Src_of_Bus ~
POLCOM.Str_No POLCOM.Issued POLCOM.Inception POLCOM.AB_Ref POLCOM.Rec_Type ~
POLCOM.Expiry POLCOM.Computation POLCOM.PremFormat POLCOM.EndInception ~
POLCOM.Nbr_Risks POLCOM.StpExempt POLCOM.Change_Date POLCOM.PIN ~
POLCOM.OldSystem POLCOM.Next_Premium POLCOM.InsPIN POLCOM.Who_Pays ~
POLCOM.Pay_Mode POLCOM.NextRIPrem POLCOM.Acc_PIN POLCOM.Acc_PIN_Seq ~
POLCOM.CC_Seq POLCOM.Status_Code POLCOM.Status_Date POLCOM.User_No ~
POLCOM.UWLevel POLCOM.NetFirst POLCOM.Col_Code POLCOM.Agt_Code ~
POLCOM.IntrodAgt POLCOM.Nbr_Covers POLCOM.Net_Frq POLCOM.Com1_Rate ~
POLCOM.IntrodCom[1] POLCOM.Spc_Com POLCOM.Net_Period POLCOM.AgencyNo ~
POLCOM.Com2_Rate POLCOM.IntrodCom[2] POLCOM.Net_Premium POLCOM.Com3_Rate ~
POLCOM.Disc_Type POLCOM.Com_Type POLCOM.ChargesPct POLCOM.Charges ~
POLCOM.Agt_Area POLCOM.Policy_Cost POLCOM.Agt_Type POLCOM.Nbr_Copies ~
POLCOM.Stamps POLCOM.Disc_Pct POLCOM.Tax POLCOM.DiscAmt POLCOM.RoundTo ~
POLCOM.Total_Premium POLCOM.DiscPayer POLCOM.Anl_Premium POLCOM.OtherData ~
POLCOM.Fac_Share 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS Btn_OK Btn_Cancel IMAGE-1 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Product POLCOM.Policy_Seq ~
POLCOM.Und_Yr POLCOM.FirstInception POLCOM.Pol_SerNo POLCOM.PolicyName ~
POLCOM.Proposal POLCOM.Src_of_Bus POLCOM.AB_Share POLCOM.Str_No ~
POLCOM.Issued POLCOM.Inception POLCOM.AB_Ref POLCOM.Rec_Type POLCOM.Expiry ~
POLCOM.Computation POLCOM.PremFormat POLCOM.EndInception POLCOM.Nbr_Risks ~
POLCOM.StpExempt POLCOM.Change_Date POLCOM.PIN POLCOM.OldSystem ~
POLCOM.Next_Premium POLCOM.InsPIN POLCOM.Who_Pays POLCOM.Pay_Mode ~
POLCOM.NextRIPrem POLCOM.Acc_PIN POLCOM.Acc_PIN_Seq POLCOM.CC_Seq ~
POLCOM.Status_Code POLCOM.Status_Date POLCOM.User_No POLCOM.UWLevel ~
POLCOM.NetFirst POLCOM.Col_Code POLCOM.Agt_Code POLCOM.IntrodAgt ~
POLCOM.Nbr_Covers POLCOM.Net_Frq POLCOM.Com1_Rate POLCOM.IntrodCom[1] ~
POLCOM.Spc_Com POLCOM.Net_Period POLCOM.AgencyNo POLCOM.Com2_Rate ~
POLCOM.IntrodCom[2] POLCOM.Net_Premium POLCOM.Com3_Rate POLCOM.Disc_Type ~
POLCOM.Com_Type POLCOM.ChargesPct POLCOM.Charges POLCOM.Agt_Area ~
POLCOM.Policy_Cost POLCOM.Agt_Type POLCOM.Nbr_Copies POLCOM.Stamps ~
POLCOM.Disc_Pct POLCOM.Tax POLCOM.DiscAmt POLCOM.RoundTo ~
POLCOM.Total_Premium POLCOM.DiscPayer POLCOM.Anl_Premium POLCOM.OtherData ~
POLCOM.Fac_Share 
&Scoped-define DISPLAYED-TABLES POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS LI_PolicyNo LL_PolicyNo 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 POLCOM.Policy_Seq POLCOM.Und_Yr POLCOM.FirstInception ~
POLCOM.PolicyName POLCOM.Proposal POLCOM.Src_of_Bus POLCOM.AB_Share ~
POLCOM.Str_No POLCOM.Issued POLCOM.Inception POLCOM.Rec_Type POLCOM.Expiry ~
POLCOM.Computation POLCOM.PremFormat POLCOM.EndInception POLCOM.Nbr_Risks ~
POLCOM.StpExempt POLCOM.Change_Date POLCOM.PIN POLCOM.OldSystem ~
POLCOM.Next_Premium POLCOM.InsPIN POLCOM.Who_Pays POLCOM.Pay_Mode ~
POLCOM.NextRIPrem POLCOM.Acc_PIN POLCOM.Acc_PIN_Seq POLCOM.CC_Seq ~
POLCOM.Status_Code POLCOM.Status_Date POLCOM.User_No POLCOM.UWLevel ~
POLCOM.NetFirst POLCOM.Col_Code POLCOM.Agt_Code POLCOM.IntrodAgt ~
POLCOM.Nbr_Covers POLCOM.Net_Frq POLCOM.Com1_Rate POLCOM.IntrodCom[1] ~
POLCOM.Spc_Com POLCOM.Net_Period POLCOM.Com2_Rate POLCOM.IntrodCom[2] ~
POLCOM.Net_Premium POLCOM.Com3_Rate POLCOM.Disc_Type POLCOM.Com_Type ~
POLCOM.ChargesPct POLCOM.Charges POLCOM.Agt_Area POLCOM.Policy_Cost ~
POLCOM.Agt_Type POLCOM.Nbr_Copies POLCOM.Stamps POLCOM.Disc_Pct POLCOM.Tax ~
POLCOM.DiscAmt POLCOM.Total_Premium POLCOM.DiscPayer POLCOM.Anl_Premium ~
POLCOM.OtherData POLCOM.Fac_Share 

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

DEFINE VARIABLE LI_PolicyNo AS INTEGER FORMAT "->,>>>,>>9" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1.

DEFINE IMAGE IMAGE-1
     FILENAME "gui\advisor":U
     SIZE 30 BY 6.67.

DEFINE VARIABLE LL_PolicyNo AS LOGICAL INITIAL no 
     LABEL "Policy#" 
     VIEW-AS TOGGLE-BOX
     SIZE 11.2 BY .81 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     POLCOM.Product AT ROW 1.24 COL 9.8 COLON-ALIGNED
          LABEL "Policy no"
          VIEW-AS FILL-IN 
          SIZE 8.8 BY 1
     LI_PolicyNo AT ROW 1.24 COL 19.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     POLCOM.Policy_Seq AT ROW 1.24 COL 34.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 7.8 BY 1
     POLCOM.Und_Yr AT ROW 1.24 COL 64.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.6 BY 1
     POLCOM.FirstInception AT ROW 1.24 COL 87.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
     POLCOM.Pol_SerNo AT ROW 1.24 COL 116.4 COLON-ALIGNED
          LABEL "Policy s/n"
          VIEW-AS FILL-IN 
          SIZE 24.8 BY 1
          FONT 23
     LL_PolicyNo AT ROW 1.38 COL 45
     POLCOM.PolicyName AT ROW 2.43 COL 9.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "P/Holder"
          VIEW-AS FILL-IN 
          SIZE 94.6 BY 1
     POLCOM.Proposal AT ROW 2.43 COL 122.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 18.8 BY 1
     POLCOM.Src_of_Bus AT ROW 3.57 COL 11.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 13.8 BY 2.24
     POLCOM.AB_Share AT ROW 3.67 COL 40.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "O/Share"
          VIEW-AS FILL-IN 
          SIZE 14.6 BY 1
     POLCOM.Str_No AT ROW 3.67 COL 64.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 8.6 BY 1
     POLCOM.Issued AT ROW 3.67 COL 87.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
     POLCOM.Inception AT ROW 3.67 COL 124.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 17 BY 1
     POLCOM.AB_Ref AT ROW 4.76 COL 40.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 32 BY 1
     POLCOM.Rec_Type AT ROW 4.81 COL 89.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U,
"Cancelled", "3":U
          SIZE 13.2 BY 2.76
     POLCOM.Expiry AT ROW 4.91 COL 124.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 17 BY 1
     POLCOM.Computation AT ROW 5.91 COL 42.6
          VIEW-AS TOGGLE-BOX
          SIZE 16.2 BY .81
     POLCOM.PremFormat AT ROW 6 COL 67.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Details", "1":U,
"Total Only", "2":U,
"As Agreed", "3":U
          SIZE 14.8 BY 2.43
     POLCOM.EndInception AT ROW 6 COL 124.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
     POLCOM.Nbr_Risks AT ROW 6.29 COL 9.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 15 BY 1
     POLCOM.StpExempt AT ROW 6.81 COL 42.6
          VIEW-AS TOGGLE-BOX
          SIZE 19.6 BY .81
     POLCOM.Change_Date AT ROW 7.38 COL 124.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
     POLCOM.PIN AT ROW 7.43 COL 9.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 15 BY 1
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE .

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Dialog-Frame
     POLCOM.OldSystem AT ROW 7.67 COL 42.6
          VIEW-AS TOGGLE-BOX
          SIZE 15.6 BY .81
     POLCOM.Next_Premium AT ROW 8.48 COL 124.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
     POLCOM.InsPIN AT ROW 8.52 COL 9.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 15 BY 1
     POLCOM.Who_Pays AT ROW 8.86 COL 61.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Client", "C":U,
"Agent", "A":U,
"3rd Party", "3":U
          SIZE 13.4 BY 2.71
     POLCOM.Pay_Mode AT ROW 8.86 COL 77.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Cash/Check", "C":U,
"in Account", "A":U,
"Bank Order", "B":U,
"Credit Card", "K":U
          SIZE 16.6 BY 3.19
     POLCOM.NextRIPrem AT ROW 9.57 COL 124.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
     POLCOM.Acc_PIN AT ROW 9.62 COL 9.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 15 BY 1
     POLCOM.Acc_PIN_Seq AT ROW 9.62 COL 25.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5 BY 1
     POLCOM.CC_Seq AT ROW 9.62 COL 37.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "C/C#" FORMAT "999"
          VIEW-AS FILL-IN 
          SIZE 7.2 BY 1
     POLCOM.Status_Code AT ROW 10.71 COL 114 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.4 BY 1
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Status_Date AT ROW 10.71 COL 124.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "at"
          VIEW-AS FILL-IN NATIVE 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.User_No AT ROW 10.76 COL 9.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 15 BY 1
     POLCOM.UWLevel AT ROW 10.76 COL 37.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5 BY 1
     POLCOM.NetFirst AT ROW 12 COL 114 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 27 BY 1
          FGCOLOR 9 
     POLCOM.Col_Code AT ROW 12.38 COL 9.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 15 BY 1
     POLCOM.Agt_Code AT ROW 12.38 COL 35.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Agent"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1
     POLCOM.IntrodAgt AT ROW 12.38 COL 59 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Introducr"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1
     POLCOM.Nbr_Covers AT ROW 12.38 COL 99 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 4.8 BY 1
     POLCOM.Net_Frq AT ROW 13 COL 114 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 27 BY 1
          FGCOLOR 9 
     POLCOM.Com1_Rate AT ROW 13.48 COL 38.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Com% (1)"
          VIEW-AS FILL-IN 
          SIZE 10 BY 1
     POLCOM.IntrodCom[1] AT ROW 13.48 COL 62 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "%Com[1)"
          VIEW-AS FILL-IN 
          SIZE 10 BY 1
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE .

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Dialog-Frame
     POLCOM.Spc_Com AT ROW 13.62 COL 19.8
          LABEL "Special"
          VIEW-AS TOGGLE-BOX
          SIZE 11.2 BY .81 TOOLTIP "Special Commission"
     POLCOM.Net_Period AT ROW 14 COL 114 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Period Net Premium"
          VIEW-AS FILL-IN 
          SIZE 27 BY 1
          FGCOLOR 9 
     POLCOM.AgencyNo AT ROW 14.57 COL 9.8 COLON-ALIGNED
          LABEL "Agency"
          VIEW-AS FILL-IN 
          SIZE 6.6 BY 1
     POLCOM.Com2_Rate AT ROW 14.57 COL 38.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "(2)"
          VIEW-AS FILL-IN 
          SIZE 10 BY 1
     POLCOM.IntrodCom[2] AT ROW 14.57 COL 62 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "% [2)"
          VIEW-AS FILL-IN 
          SIZE 10 BY 1
     POLCOM.Net_Premium AT ROW 15 COL 114 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Annual Net Premium"
          VIEW-AS FILL-IN 
          SIZE 27 BY 1
          FGCOLOR 1 
     POLCOM.Com3_Rate AT ROW 15.67 COL 38.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "(3)"
          VIEW-AS FILL-IN 
          SIZE 10 BY 1
     POLCOM.Disc_Type AT ROW 15.76 COL 54.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "None", "0":U,
"Discounted", "1":U,
"1st year on Payment", "2":U,
"Renewable on Payment", "3":U
          SIZE 26.8 BY 2.95
     POLCOM.Com_Type AT ROW 15.86 COL 10 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Net Premium", "",
"Net+Charges", "1":U,
"Net+Charges+Cost", "2":U,
"Gross Premium", "3":U
          SIZE 22.4 BY 2.86
     POLCOM.ChargesPct AT ROW 16.1 COL 88.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 15 BY 1
          FGCOLOR 1 
     POLCOM.Charges AT ROW 16.1 COL 114 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 27 BY 1
          FGCOLOR 1 
     POLCOM.Agt_Area AT ROW 16.81 COL 38.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Region"
          VIEW-AS FILL-IN 
          SIZE 10 BY 1
     POLCOM.Policy_Cost AT ROW 17.19 COL 114 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 27 BY 1
          FGCOLOR 1 
     POLCOM.Agt_Type AT ROW 17.86 COL 38.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 10 BY 1
     POLCOM.Nbr_Copies AT ROW 18.29 COL 99 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 4.8 BY 1
     POLCOM.Stamps AT ROW 18.29 COL 114 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 27 BY 1
          FGCOLOR 1 
     POLCOM.Disc_Pct AT ROW 18.76 COL 62 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 10 BY 1
     POLCOM.Tax AT ROW 19.38 COL 114 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 27 BY 1
          FGCOLOR 1 
     POLCOM.DiscAmt AT ROW 19.86 COL 62 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 18 BY 1
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE .

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Dialog-Frame
     POLCOM.RoundTo AT ROW 20.38 COL 94.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 9 BY 1
          FGCOLOR 1 
     POLCOM.Total_Premium AT ROW 20.38 COL 114 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 27 BY 1
          FGCOLOR 1 
     POLCOM.DiscPayer AT ROW 21 COL 64 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Agent", "",
"Company", "C":U
          SIZE 13.2 BY 1.95 TOOLTIP "Discount Payable by"
     POLCOM.Anl_Premium AT ROW 21.57 COL 41.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 18.4 BY 1
     POLCOM.OtherData AT ROW 21.71 COL 84 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 59.2 BY 3.05
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Fac_Share AT ROW 22.86 COL 62 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 13.2 BY 1
     Btn_OK AT ROW 24.19 COL 33
     Btn_Cancel AT ROW 24.19 COL 51.6
     IMAGE-1 AT ROW 18.67 COL 1.8
     SPACE(112.59) SKIP(0.08)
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
                                                                        */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.AB_Share IN FRAME Dialog-Frame
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Acc_PIN IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Acc_PIN_Seq IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.AgencyNo IN FRAME Dialog-Frame
   EXP-LABEL                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Agt_Area IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Agt_Code IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Agt_Type IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Anl_Premium IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.CC_Seq IN FRAME Dialog-Frame
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN POLCOM.Change_Date IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Charges IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.ChargesPct IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Col_Code IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Com1_Rate IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Com2_Rate IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Com3_Rate IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX POLCOM.Computation IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR RADIO-SET POLCOM.Com_Type IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.DiscAmt IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR RADIO-SET POLCOM.DiscPayer IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Disc_Pct IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR RADIO-SET POLCOM.Disc_Type IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Fac_Share IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.FirstInception IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.InsPIN IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.IntrodAgt IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN POLCOM.IntrodCom[1] IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN POLCOM.IntrodCom[2] IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Issued IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_PolicyNo IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_PolicyNo IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Nbr_Copies IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Nbr_Covers IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Nbr_Risks IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.NetFirst IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Net_Frq IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Net_Period IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Net_Premium IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN POLCOM.NextRIPrem IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Next_Premium IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX POLCOM.OldSystem IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR EDITOR POLCOM.OtherData IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR RADIO-SET POLCOM.Pay_Mode IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.PIN IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Cost IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Pol_SerNo IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR RADIO-SET POLCOM.PremFormat IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR RADIO-SET POLCOM.Rec_Type IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX POLCOM.Spc_Com IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR RADIO-SET POLCOM.Src_of_Bus IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Stamps IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Status_Code IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Status_Date IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX POLCOM.StpExempt IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Str_No IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Tax IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Total_Premium IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Und_Yr IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.User_No IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.UWLevel IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR RADIO-SET POLCOM.Who_Pays IN FRAME Dialog-Frame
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


&Scoped-define SELF-NAME LI_PolicyNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PolicyNo Dialog-Frame
ON LEAVE OF LI_PolicyNo IN FRAME Dialog-Frame
DO:
   ASSIGN LI_PolicyNo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PolicyNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PolicyNo Dialog-Frame
ON VALUE-CHANGED OF LL_PolicyNo IN FRAME Dialog-Frame /* Policy# */
DO:
   ASSIGN LL_PolicyNo
          LI_PolicyNo:SENSITIVE = LL_PolicyNo.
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
   LI_PolicyNo = POLCOM.Policy_No.
   RUN enable_UI.
   ASSIGN IMAGE-1:TOOLTIP = "Watch it " + GC_UserID + "! What you're doing is Extremely DANGEREOUS..."
          LL_PolicyNo:SENSITIVE = (GC_UserID = "Nabil").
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
  DISPLAY LI_PolicyNo LL_PolicyNo 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Product POLCOM.Policy_Seq POLCOM.Und_Yr POLCOM.FirstInception 
          POLCOM.Pol_SerNo POLCOM.PolicyName POLCOM.Proposal POLCOM.Src_of_Bus 
          POLCOM.AB_Share POLCOM.Str_No POLCOM.Issued POLCOM.Inception 
          POLCOM.AB_Ref POLCOM.Rec_Type POLCOM.Expiry POLCOM.Computation 
          POLCOM.PremFormat POLCOM.EndInception POLCOM.Nbr_Risks 
          POLCOM.StpExempt POLCOM.Change_Date POLCOM.PIN POLCOM.OldSystem 
          POLCOM.Next_Premium POLCOM.InsPIN POLCOM.Who_Pays POLCOM.Pay_Mode 
          POLCOM.NextRIPrem POLCOM.Acc_PIN POLCOM.Acc_PIN_Seq POLCOM.CC_Seq 
          POLCOM.Status_Code POLCOM.Status_Date POLCOM.User_No POLCOM.UWLevel 
          POLCOM.NetFirst POLCOM.Col_Code POLCOM.Agt_Code POLCOM.IntrodAgt 
          POLCOM.Nbr_Covers POLCOM.Net_Frq POLCOM.Com1_Rate POLCOM.IntrodCom[1] 
          POLCOM.Spc_Com POLCOM.Net_Period POLCOM.AgencyNo POLCOM.Com2_Rate 
          POLCOM.IntrodCom[2] POLCOM.Net_Premium POLCOM.Com3_Rate 
          POLCOM.Disc_Type POLCOM.Com_Type POLCOM.ChargesPct POLCOM.Charges 
          POLCOM.Agt_Area POLCOM.Policy_Cost POLCOM.Agt_Type POLCOM.Nbr_Copies 
          POLCOM.Stamps POLCOM.Disc_Pct POLCOM.Tax POLCOM.DiscAmt POLCOM.RoundTo 
          POLCOM.Total_Premium POLCOM.DiscPayer POLCOM.Anl_Premium 
          POLCOM.OtherData POLCOM.Fac_Share 
      WITH FRAME Dialog-Frame.
  ENABLE POLCOM.Policy_Seq POLCOM.Und_Yr POLCOM.FirstInception 
         POLCOM.PolicyName POLCOM.Proposal POLCOM.Src_of_Bus POLCOM.Str_No 
         POLCOM.Issued POLCOM.Inception POLCOM.AB_Ref POLCOM.Rec_Type 
         POLCOM.Expiry POLCOM.Computation POLCOM.PremFormat POLCOM.EndInception 
         POLCOM.Nbr_Risks POLCOM.StpExempt POLCOM.Change_Date POLCOM.PIN 
         POLCOM.OldSystem POLCOM.Next_Premium POLCOM.InsPIN POLCOM.Who_Pays 
         POLCOM.Pay_Mode POLCOM.NextRIPrem POLCOM.Acc_PIN POLCOM.Acc_PIN_Seq 
         POLCOM.CC_Seq POLCOM.Status_Code POLCOM.Status_Date POLCOM.User_No 
         POLCOM.UWLevel POLCOM.NetFirst POLCOM.Col_Code POLCOM.Agt_Code 
         POLCOM.IntrodAgt POLCOM.Nbr_Covers POLCOM.Net_Frq POLCOM.Com1_Rate 
         POLCOM.IntrodCom[1] POLCOM.Spc_Com POLCOM.Net_Period POLCOM.AgencyNo 
         POLCOM.Com2_Rate POLCOM.IntrodCom[2] POLCOM.Net_Premium 
         POLCOM.Com3_Rate POLCOM.Disc_Type POLCOM.Com_Type POLCOM.ChargesPct 
         POLCOM.Charges POLCOM.Agt_Area POLCOM.Policy_Cost POLCOM.Agt_Type 
         POLCOM.Nbr_Copies POLCOM.Stamps POLCOM.Disc_Pct POLCOM.Tax 
         POLCOM.DiscAmt POLCOM.RoundTo POLCOM.Total_Premium POLCOM.DiscPayer 
         POLCOM.Anl_Premium POLCOM.OtherData POLCOM.Fac_Share Btn_OK Btn_Cancel 
         IMAGE-1 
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
   FIND CURRENT POLCOM EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE POLCOM THEN DO:
      ASSIGN {&LIST-2}.
      IF POLCOM.Policy_No <> LI_PolicyNo THEN DO:
         IF LI_PolicyNo <= 0 THEN DO:
            MESSAGE "Policy No cannot be <= 0" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            UNDO, RETURN "ERROR".
         END.
         ASSIGN POLCOM.Policy_No = LI_PolicyNo NO-ERROR.
         IF ERROR-STATUS:ERROR THEN DO:
            MESSAGE "Invalid Policy No!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            UNDO, RETURN "ERROR".
         END.
      END.
      FIND CURRENT POLCOM NO-LOCK NO-ERROR.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

