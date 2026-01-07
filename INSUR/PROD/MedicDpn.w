&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE SHARED TEMP-TABLE T-MSMADEP LIKE MSMADEP.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Frame 
/*------------------------------------------------------------------------
       File: Insur\Prod\MedicDpn.W
Description: Individual Medical Insurance Dependant Data Entry
 Parameters: BUFFER POLCOM
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

{incl\sysvar.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT  PARAMETER  P_Action      AS CHAR  NO-UNDO.
DEF PARAMETER BUFFER  POLCOM        FOR POLCOM.
DEF PARAMETER BUFFER  PRODUCT       FOR PRODUCT.
DEF PARAMETER BUFFER  PRODSTR       FOR PRODSTR.
DEF INPUT  PARAMETER  PR_RecNo      AS RECID NO-UNDO.
DEF OUTPUT PARAMETER  PL_Cancel     AS LOG   NO-UNDO.
&ELSE
DEF VAR P_Action    AS CHAR   INIT "Edit"  NO-UNDO.
DEF VAR PL_Cancel   AS LOG                 NO-UNDO.
DEF VAR PI_DepNo    AS INT    INIT 1       NO-UNDO.
FIND FIRST POLCOM WHERE POLCOM.Product = "MDI" NO-LOCK NO-ERROR.
FIND FIRST MSMADEP WHERE MSMADEP.Product   = POLCOM.Product
                     AND MSMADEP.Policy_No = POLCOM.Pol_SerNo
                     NO-LOCK NO-ERROR.
ASSIGN PR_RecNo = RECID(MSMADEP).
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work       AS CHAR  NO-UNDO.
DEF VAR LI_Work       AS INT   NO-UNDO.
DEF VAR LL_Work       AS LOG   NO-UNDO.
DEF VAR MSMADEP-REC   AS RECID NO-UNDO.
DEF VAR LC_OutPatient AS CHAR NO-UNDO.

DEF VAR LC_Benefits   AS CHAR NO-UNDO.
DEF VAR LC_Optional   AS CHAR NO-UNDO.
DEF VAR i             AS INT  NO-UNDO.
DEF VAR LD_Date       AS DATE NO-UNDO.
DEF VAR LI_PINAge     AS INT  NO-UNDO.
DEF VAR LI_Age        AS INT  NO-UNDO.
DEF VAR LL_CanEdit    AS LOG  NO-UNDO.
DEF VAR LL_Self       AS LOG  NO-UNDO.
DEF VAR LI_CertNo     AS INT  NO-UNDO.
DEF VAR LI_Dependant  AS INT  NO-UNDO.
DEF VAR LI_DepNo      AS INT  NO-UNDO.

DEF VAR LL_Renewal    AS LOG  NO-UNDO.
DEF VAR LL_Proposal   AS LOG  NO-UNDO.
DEF VAR LL_Amendment  AS LOG  NO-UNDO.

DEF VAR LC_Required   AS CHAR     NO-UNDO.
DEF VAR LC_Received   AS CHAR     NO-UNDO.
DEF VAR LC_UWGrill    AS CHAR     NO-UNDO.
DEF VAR LI_ReqPos     AS INT      NO-UNDO.

DEF VAR LC_MainIPClass  AS CHAR     NO-UNDO.
DEF VAR LL_MainIPCNSS   AS LOG      NO-UNDO.
DEF VAR LC_MainOPCover  AS CHAR     NO-UNDO.
DEF VAR LC_MainOPCode   AS CHAR     NO-UNDO.
DEF VAR LI_MainAge      AS INT      NO-UNDO.

DEF SHARED VAR LC_AgeBrackets   AS CHAR  NO-UNDO.
DEF SHARED VAR LC_SSDiscounts   AS CHAR  NO-UNDO.
DEF SHARED VAR LL_Parents       AS LOG   NO-UNDO.
DEF SHARED VAR LL_Others        AS LOG   NO-UNDO.
DEF SHARED VAR LD_TOPolRate     AS DEC   NO-UNDO.
DEF SHARED VAR LC_DescIPPlan    AS CHAR  NO-UNDO.
DEF SHARED VAR LC_DescOPPlan    AS CHAR  NO-UNDO.
DEF SHARED VAR LD_IPSumIns      AS DEC   NO-UNDO.

{incl\OfferPIN.i}

/* DEF SHARED TEMP-TABLE T-MSMADEP NO-UNDO LIKE MSMADEP. */

DEF BUFFER MAIN-BUFFER FOR T-MSMADEP.
DEF BUFFER B-POLCOM    FOR POLCOM.

ASSIGN LC_OutPatient = "_MED-CASE-2".

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS T-MSMADEP.DepRelation T-MSMADEP.PIN ~
T-MSMADEP.Gender T-MSMADEP.DOB_Day T-MSMADEP.DOB_Month T-MSMADEP.DOB_Year ~
T-MSMADEP.IP_CNSS T-MSMADEP.InsNotes T-MSMADEP.SubstandardPct ~
T-MSMADEP.ID_Printed 
&Scoped-define ENABLED-TABLES T-MSMADEP
&Scoped-define FIRST-ENABLED-TABLE T-MSMADEP
&Scoped-Define ENABLED-OBJECTS SEL-Exclusions LC_Exclusion SEL-UWReq Btn_OK ~
Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS POLCOM.PolicyName POLCOM.Pol_SerNo ~
POLCOM.InsPIN T-MSMADEP.Dep_no T-MSMADEP.DepRelation T-MSMADEP.PIN ~
T-MSMADEP.Gender T-MSMADEP.EntryDate T-MSMADEP.DOB_Day T-MSMADEP.DOB_Month ~
T-MSMADEP.DOB_Year T-MSMADEP.Age T-MSMADEP.IP_Class T-MSMADEP.OPCode ~
T-MSMADEP.IP_CNSS T-MSMADEP.InsNotes T-MSMADEP.NoClaimBonus ~
T-MSMADEP.SubstandardPct T-MSMADEP.NetPremium T-MSMADEP.ID_Printed 
&Scoped-define DISPLAYED-TABLES POLCOM T-MSMADEP
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-define SECOND-DISPLAYED-TABLE T-MSMADEP
&Scoped-Define DISPLAYED-OBJECTS LC_PolCur LC_MGender LC_MFirstName ~
LC_MFather LC_MFamily LC_MMaiden LC_FirstName LC_Father LC_Family LC_Maiden ~
LC_IPPlanDesc SEL-Exclusions LC_Exclusion LC_OPPlanDesc SEL-UWReq LC_UWDesc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 T-MSMADEP.DepRelation T-MSMADEP.PIN T-MSMADEP.Gender ~
LC_FirstName LC_Father LC_Family LC_Maiden T-MSMADEP.DOB_Day ~
T-MSMADEP.DOB_Month T-MSMADEP.DOB_Year SEL-Exclusions T-MSMADEP.IP_CNSS ~
SEL-UWReq T-MSMADEP.InsNotes T-MSMADEP.SubstandardPct 
&Scoped-define List-3 Btn_OK Btn_Cancel 
&Scoped-define List-6 SEL-Exclusions SEL-UWReq T-MSMADEP.SubstandardPct 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-SEL-Exclusions 
       MENU-ITEM m_Exclusions   LABEL "Update Exlusions".

DEFINE MENU POPUP-MENU-SEL-Exclusions-2 
       MENU-ITEM m_Exclusions-2 LABEL "Update Exlusions".


/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel":L 
     SIZE 14.8 BY 1.14 TOOLTIP "Cancel"
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK 
     LABEL "Save":L 
     SIZE 14.8 BY 1.14 TOOLTIP "Save"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Exclusion AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 34.8 BY 1.14 TOOLTIP "Selected Exclusion Description"
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Family AS CHARACTER FORMAT "X(20)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 24 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Father AS CHARACTER FORMAT "X(20)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 24 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FirstName AS CHARACTER FORMAT "X(20)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 24.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_IPPlanDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 54.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Maiden AS CHARACTER FORMAT "X(20)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 24 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_MFamily AS CHARACTER FORMAT "X(20)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 24 BY 1.1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_MFather AS CHARACTER FORMAT "X(20)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 24 BY 1.1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_MFirstName AS CHARACTER FORMAT "X(20)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 24.2 BY 1.1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_MMaiden AS CHARACTER FORMAT "X(20)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 24 BY 1.1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_OPPlanDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 54.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PolCur AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 23.4 BY 1.05 TOOLTIP "Plan Currency"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UWDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 43.8 BY 1.1 TOOLTIP "Selected U/w Document"
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_MGender AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Male", "M",
"Female", "F"
     SIZE 11.2 BY 1.67 TOOLTIP "Main Insured's Gender"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE SEL-Exclusions AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 13 BY 5.76 TOOLTIP "Exculsions (Double-Click or Press F1)"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE SEL-UWReq AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 11.6 BY 3.81 TOOLTIP "Underwriting Requirements"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Frame
     POLCOM.PolicyName AT ROW 1.19 COL 15.6 COLON-ALIGNED
          LABEL "Policy Holder"
          VIEW-AS FILL-IN NATIVE 
          SIZE 64 BY 1.05 TOOLTIP "Policy Holder"
          BGCOLOR 7 FGCOLOR 14 FONT 4
     LC_PolCur AT ROW 1.19 COL 85.8 COLON-ALIGNED
     POLCOM.Pol_SerNo AT ROW 1.19 COL 119.2 COLON-ALIGNED
          LABEL "Pol.s/n" FORMAT ">>>,>>>,>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.1
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.InsPIN AT ROW 3.19 COL 4.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.1
          BGCOLOR 7 FGCOLOR 14 
     LC_MGender AT ROW 3.19 COL 22.2 NO-LABEL
     LC_MFirstName AT ROW 3.19 COL 33 COLON-ALIGNED HELP
          "First Name" NO-LABEL
     LC_MFather AT ROW 3.19 COL 58 COLON-ALIGNED HELP
          "Enter Father Name" NO-LABEL
     LC_MFamily AT ROW 3.19 COL 82.8 COLON-ALIGNED HELP
          "Family Name" NO-LABEL
     LC_MMaiden AT ROW 3.19 COL 107.6 COLON-ALIGNED HELP
          "Family Name" NO-LABEL
     T-MSMADEP.Dep_no AT ROW 5.05 COL 111.6
          LABEL "Dependant no"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.1
          BGCOLOR 7 FGCOLOR 14 
     T-MSMADEP.DepRelation AT ROW 5.1 COL 22.2 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "Self", "0":U,
"Spouse", "1":U,
"Child", "2":U,
"Parent", "3":U,
"Other", "4":U
          SIZE 81.2 BY 1.1
          FGCOLOR 1 FONT 23
     T-MSMADEP.PIN AT ROW 7.24 COL 6.4 NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     T-MSMADEP.Gender AT ROW 7.24 COL 22.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Male", "M":U,
"Female", "F":U
          SIZE 10.6 BY 1.67
          FGCOLOR 1 FONT 4
     LC_FirstName AT ROW 7.24 COL 33 COLON-ALIGNED HELP
          "First Name" NO-LABEL DEBLANK  AUTO-RETURN 
     LC_Father AT ROW 7.24 COL 58 COLON-ALIGNED HELP
          "Enter Father Name" NO-LABEL DEBLANK  AUTO-RETURN 
     LC_Family AT ROW 7.24 COL 82.8 COLON-ALIGNED HELP
          "Family Name" NO-LABEL DEBLANK  AUTO-RETURN 
     LC_Maiden AT ROW 7.24 COL 107.6 COLON-ALIGNED HELP
          "Family Name" NO-LABEL DEBLANK  AUTO-RETURN 
     T-MSMADEP.EntryDate AT ROW 9.24 COL 20.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     T-MSMADEP.DOB_Day AT ROW 9.24 COL 55.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     T-MSMADEP.DOB_Month AT ROW 9.24 COL 62 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     T-MSMADEP.DOB_Year AT ROW 9.24 COL 68.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     T-MSMADEP.Age AT ROW 9.24 COL 76.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 7 FGCOLOR 11 
     T-MSMADEP.IP_Class AT ROW 10.33 COL 20.2 COLON-ALIGNED
          LABEL "In-Patient Plan" FORMAT "X(2)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Main-Frame
     LC_IPPlanDesc AT ROW 10.33 COL 27.8 COLON-ALIGNED NO-LABEL
     SEL-Exclusions AT ROW 10.76 COL 85.2 NO-LABEL
     LC_Exclusion AT ROW 10.76 COL 98.8 NO-LABEL
     T-MSMADEP.OPCode AT ROW 11.43 COL 20.2 COLON-ALIGNED
          LABEL "Out-Patient Plan" FORMAT "X(2)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_OPPlanDesc AT ROW 11.43 COL 27.8 COLON-ALIGNED NO-LABEL
     T-MSMADEP.IP_CNSS AT ROW 12.57 COL 51
          LABEL "with Social Security"
          VIEW-AS TOGGLE-BOX
          SIZE 29.4 BY .86 TOOLTIP "with Social Security?"
          FGCOLOR 1 FONT 23
     SEL-UWReq AT ROW 12.71 COL 22 HELP
          "Underwriting Requirements" NO-LABEL
     T-MSMADEP.InsNotes AT ROW 12.91 COL 98.8 NO-LABEL
          VIEW-AS EDITOR MAX-CHARS 200
          SIZE 34.8 BY 3.62 TOOLTIP "Insured Special Notes"
          BGCOLOR 15 FGCOLOR 12 FONT 4
     T-MSMADEP.NoClaimBonus AT ROW 13.71 COL 67.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 12 BY 1.1
          BGCOLOR 15 FGCOLOR 1 
     T-MSMADEP.SubstandardPct AT ROW 14.95 COL 67.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 12 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     T-MSMADEP.NetPremium AT ROW 16.14 COL 67.6 COLON-ALIGNED
          LABEL "Annual Net Premium" FORMAT ">>>,>>>,>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_UWDesc AT ROW 16.67 COL 2 NO-LABEL
     T-MSMADEP.Cancelled AT ROW 16.71 COL 98.8
          VIEW-AS TOGGLE-BOX
          SIZE 17.4 BY .76 TOOLTIP "Insured is Cancelled?"
          FGCOLOR 4 FONT 23
     Btn_OK AT ROW 17.38 COL 53
     Btn_Cancel AT ROW 17.38 COL 69.6 HELP
          "Cancel Update"
     T-MSMADEP.StatusDate AT ROW 17.62 COL 95.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Effective"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     T-MSMADEP.ID_Printed AT ROW 17.81 COL 113.4
          VIEW-AS TOGGLE-BOX
          SIZE 19.4 BY .71
          FGCOLOR 4 FONT 4
     "Main Insured" VIEW-AS TEXT
          SIZE 14.6 BY .67 AT ROW 2.38 COL 6.4
          FGCOLOR 4 
     " First Name" VIEW-AS TEXT
          SIZE 12.8 BY .67 AT ROW 6.48 COL 35
     " Father" VIEW-AS TEXT
          SIZE 7.6 BY .67 AT ROW 6.48 COL 60
     " Family" VIEW-AS TEXT
          SIZE 8.4 BY .67 AT ROW 6.48 COL 84.8
     " Maiden Name" VIEW-AS TEXT
          SIZE 16 BY .67 AT ROW 6.48 COL 109.6
     " Day" VIEW-AS TEXT
          SIZE 5.8 BY .67 AT ROW 8.52 COL 57.8
     " Mth" VIEW-AS TEXT
          SIZE 5.4 BY .67 AT ROW 8.52 COL 64
     " Year" VIEW-AS TEXT
          SIZE 5.8 BY .67 AT ROW 8.52 COL 70
     " Age" VIEW-AS TEXT
          SIZE 5.8 BY .67 AT ROW 8.52 COL 78.6
     "E  x  c  l  u  s  i  o  n  s" VIEW-AS TEXT
          SIZE 30 BY 1 AT ROW 9.48 COL 85
          FGCOLOR 4 FONT 23
     "Insured Notes" VIEW-AS TEXT
          SIZE 16 BY .67 AT ROW 12.14 COL 99
     " Gender" VIEW-AS TEXT
          SIZE 9.2 BY .67 AT ROW 2.38 COL 22.2
          FGCOLOR 4 
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Main-Frame
     "U/w Requirement:" VIEW-AS TEXT
          SIZE 19.4 BY .91 AT ROW 12.71 COL 2
     " First Name" VIEW-AS TEXT
          SIZE 12.8 BY .67 AT ROW 2.38 COL 35
          FGCOLOR 4 
     " Father" VIEW-AS TEXT
          SIZE 7.6 BY .67 AT ROW 2.38 COL 60
          FGCOLOR 4 
     " Family" VIEW-AS TEXT
          SIZE 8.4 BY .67 AT ROW 2.38 COL 84.8
          FGCOLOR 4 
     " Maiden Name" VIEW-AS TEXT
          SIZE 16 BY .67 AT ROW 2.38 COL 109.6
          FGCOLOR 4 
     "Relation:" VIEW-AS TEXT
          SIZE 9.4 BY 1 AT ROW 5.1 COL 12.2
     " PIN" VIEW-AS TEXT
          SIZE 5 BY .67 AT ROW 6.48 COL 6.4
     " Gender" VIEW-AS TEXT
          SIZE 9.2 BY .67 AT ROW 6.48 COL 22.2
     SPACE(103.99) SKIP(11.57)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Medical Insured Card":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: T-MSMADEP T "SHARED" ? ims MSMADEP
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Frame
                                                                        */
ASSIGN 
       FRAME Main-Frame:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN T-MSMADEP.Age IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_Cancel IN FRAME Main-Frame
   3                                                                    */
/* SETTINGS FOR BUTTON Btn_OK IN FRAME Main-Frame
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX T-MSMADEP.Cancelled IN FRAME Main-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       T-MSMADEP.Cancelled:HIDDEN IN FRAME Main-Frame           = TRUE.

/* SETTINGS FOR RADIO-SET T-MSMADEP.DepRelation IN FRAME Main-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN T-MSMADEP.Dep_no IN FRAME Main-Frame
   NO-ENABLE ALIGN-L EXP-LABEL                                          */
/* SETTINGS FOR FILL-IN T-MSMADEP.DOB_Day IN FRAME Main-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN T-MSMADEP.DOB_Month IN FRAME Main-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN T-MSMADEP.DOB_Year IN FRAME Main-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN T-MSMADEP.EntryDate IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET T-MSMADEP.Gender IN FRAME Main-Frame
   2                                                                    */
/* SETTINGS FOR EDITOR T-MSMADEP.InsNotes IN FRAME Main-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.InsPIN IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN T-MSMADEP.IP_Class IN FRAME Main-Frame
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR TOGGLE-BOX T-MSMADEP.IP_CNSS IN FRAME Main-Frame
   2 EXP-LABEL                                                          */
ASSIGN 
       LC_Exclusion:READ-ONLY IN FRAME Main-Frame        = TRUE.

/* SETTINGS FOR FILL-IN LC_Family IN FRAME Main-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LC_Father IN FRAME Main-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LC_FirstName IN FRAME Main-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LC_IPPlanDesc IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Maiden IN FRAME Main-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LC_MFamily IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_MFather IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_MFirstName IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LC_MGender IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_MMaiden IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_OPPlanDesc IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_PolCur IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_UWDesc IN FRAME Main-Frame
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN T-MSMADEP.NetPremium IN FRAME Main-Frame
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN T-MSMADEP.NoClaimBonus IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN T-MSMADEP.OPCode IN FRAME Main-Frame
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN T-MSMADEP.PIN IN FRAME Main-Frame
   ALIGN-L 2                                                            */
ASSIGN 
       T-MSMADEP.PIN:PRIVATE-DATA IN FRAME Main-Frame     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME Main-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Pol_SerNo IN FRAME Main-Frame
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR SELECTION-LIST SEL-Exclusions IN FRAME Main-Frame
   2 6                                                                  */
ASSIGN 
       SEL-Exclusions:POPUP-MENU IN FRAME Main-Frame       = MENU POPUP-MENU-SEL-Exclusions:HANDLE.

/* SETTINGS FOR SELECTION-LIST SEL-UWReq IN FRAME Main-Frame
   2 6                                                                  */
ASSIGN 
       SEL-UWReq:POPUP-MENU IN FRAME Main-Frame       = MENU POPUP-MENU-SEL-Exclusions-2:HANDLE.

/* SETTINGS FOR FILL-IN T-MSMADEP.StatusDate IN FRAME Main-Frame
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       T-MSMADEP.StatusDate:HIDDEN IN FRAME Main-Frame           = TRUE.

/* SETTINGS FOR FILL-IN T-MSMADEP.SubstandardPct IN FRAME Main-Frame
   2 6                                                                  */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Frame
/* Query rebuild information for DIALOG-BOX Main-Frame
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Frame */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame Main-Frame
ON END-ERROR OF FRAME Main-Frame /* Medical Insured Card */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame Main-Frame
ON GO OF FRAME Main-Frame /* Medical Insured Card */
DO:
   IF LL_CanEdit AND
      NOT PL_Cancel THEN DO WITH FRAME MAIN-FRAME:
      RUN ValidateFrame.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
      RUN UpdateDB.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Frame
ON CHOOSE OF Btn_Cancel IN FRAME Main-Frame /* Cancel */
DO:
   PL_Cancel = yes.
   APPLY "GO" TO FRAME Main-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Frame
ON CHOOSE OF Btn_OK IN FRAME Main-Frame /* Save */
DO:
   RUN ValidateFrame.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   RUN ComputePremium.
   DISPLAY T-MSMADEP.NetPremium
      WITH FRAME MAIN-FRAME.

   APPLY "GO" TO FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-MSMADEP.Cancelled
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-MSMADEP.Cancelled Main-Frame
ON VALUE-CHANGED OF T-MSMADEP.Cancelled IN FRAME Main-Frame /* Cancelled */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-MSMADEP.DepRelation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-MSMADEP.DepRelation Main-Frame
ON VALUE-CHANGED OF T-MSMADEP.DepRelation IN FRAME Main-Frame
DO:
   ASSIGN {&SELF-NAME}
          LI_Dependant = INTEGER({&SELF-NAME}) + 1.
   IF T-MSMADEP.Gender:SENSITIVE THEN
      APPLY "VALUE-CHANGED" TO T-MSMADEP.Gender.
   RUN SetName.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-MSMADEP.DOB_Day
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-MSMADEP.DOB_Day Main-Frame
ON LEAVE OF T-MSMADEP.DOB_Day IN FRAME Main-Frame /* Day */
DO:
   Assign {&SELF-NAME}.
   IF {&SELF-NAME} > 31 THEN
      {incl\MsgRNA.i "GN9401"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-MSMADEP.DOB_Month
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-MSMADEP.DOB_Month Main-Frame
ON LEAVE OF T-MSMADEP.DOB_Month IN FRAME Main-Frame /* DOB_Month */
DO:
   Assign {&SELF-NAME}
          LI_WORK = IF T-MSMADEP.DOB_Day > 0 THEN 1 ELSE 0.
   IF {&SELF-NAME} < LI_WORK OR {&SELF-NAME} > 12 THEN 
      {incl\MsgRNA.i "GN9402"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-MSMADEP.DOB_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-MSMADEP.DOB_Year Main-Frame
ON LEAVE OF T-MSMADEP.DOB_Year IN FRAME Main-Frame /* DOB_Year */
DO:
   Assign {&SELF-NAME}.
   IF {&SELF-NAME} > 0 THEN DO:
      IF {&SELF-NAME} < 100 THEN DO:
         {&SELF-NAME} = {&SELF-NAME} + 1900.
         DISPLAY {&SELF-NAME} 
            WITH FRAME MAIN-FRAME.
      END.
   END.
   ELSE DO:
      MESSAGE "Year of Birth is Required!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF T-MSMADEP.DOB_Month > 0 THEN DO:
      IF T-MSMADEP.DOB_Day > 28 THEN DO:
         IF T-MSMADEP.DOB_Month = 2 THEN DO:
            IF T-MSMADEP.DOB_Day > 29 THEN DO:
               MESSAGE "Invalid Date!"
                  VIEW-AS ALERT-BOX ERROR.
               APPLY "ENTRY" TO T-MSMADEP.DOB_Day.
               RETURN NO-APPLY.
            END.
            ELSE DO:
               RUN lib\LeapYear.p (T-MSMADEP.DOB_Year, OUTPUT LL_Work).
               IF NOT LL_Work THEN DO:
                  MESSAGE "Invalid Date!"
                     VIEW-AS ALERT-BOX ERROR.
                  APPLY "ENTRY" TO T-MSMADEP.DOB_Day.
                  RETURN NO-APPLY.
               END.
            END.
         END.
         ELSE DO:
            IF INTEGER(ENTRY(T-MSMADEP.DOB_Month, 
                             "31,29,31,30,31,30,31,31,30,31,30,31")) < T-MSMADEP.DOB_Day THEN DO:
               MESSAGE "Invalid Date!"
                  VIEW-AS ALERT-BOX ERROR.
               APPLY "ENTRY" TO T-MSMADEP.DOB_Day.
               RETURN NO-APPLY.
            END.
         END.
      END.
   END.
   Run ComputeAge.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-MSMADEP.Gender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-MSMADEP.Gender Main-Frame
ON ENTRY OF T-MSMADEP.Gender IN FRAME Main-Frame
DO:
  APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-MSMADEP.Gender Main-Frame
ON VALUE-CHANGED OF T-MSMADEP.Gender IN FRAME Main-Frame
DO:
   ASSIGN {&SELF-NAME}.
   IF T-MSMADEP.DepRelation = "1" AND
      {&SELF-NAME} = LC_MGender THEN DO:
      /* MESSAGE "Spouse is Supposed to have a Different Gender!" SKIP
         VIEW-AS ALERT-BOX ERROR. */
      ASSIGN {&SELF-NAME} = (IF {&SELF-NAME} = "M" THEN "F" ELSE "M").
      DISPLAY {&SELF-NAME}
         WITH FRAME {&FRAME-NAME}.
   END.
   
   IF {&SELF-NAME} = "M" THEN
      ASSIGN LC_Maiden = ""
             LC_Maiden:SCREEN-VALUE = ""
             LC_Maiden:SENSITIVE = no.
   ELSE
      ASSIGN LC_Maiden:SENSITIVE = (LI_Dependant <> 3) AND NOT LL_Offer.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-MSMADEP.ID_Printed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-MSMADEP.ID_Printed Main-Frame
ON VALUE-CHANGED OF T-MSMADEP.ID_Printed IN FRAME Main-Frame /* ID Card Printed */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-MSMADEP.IP_CNSS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-MSMADEP.IP_CNSS Main-Frame
ON VALUE-CHANGED OF T-MSMADEP.IP_CNSS IN FRAME Main-Frame /* with Social Security */
DO:
   ASSIGN {&SELF-NAME}.
   RUN ComputePremium.
   DISPLAY T-MSMADEP.NetPremium
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-MSMADEP.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-MSMADEP.PIN Main-Frame
ON HELP OF T-MSMADEP.PIN IN FRAME Main-Frame /* PIN */
DO:
  &SCOPED-DEFINE DISPLAY-MSG    no
  {incl\PINHelpD.i}
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-MSMADEP.PIN Main-Frame
ON LEAVE OF T-MSMADEP.PIN IN FRAME Main-Frame /* PIN */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE  
   ASSIGN T-MSMADEP.PIN.
   IF T-MSMADEP.PIN > 0 THEN DO:
      ASSIGN LC_Work = "".
      FOR EACH MAIN-BUFFER WHERE MAIN-BUFFER.PIN = T-MSMADEP.PIN NO-LOCK:
          IF RECID(MAIN-BUFFER) <> RECID(T-MSMADEP) THEN DO:
             MESSAGE "PIN" T-MSMADEP.PIN " Already exists as Dep#" MAIN-BUFFER.Dep_no
                VIEW-AS ALERT-BOX ERROR.
             RETURN NO-APPLY.
          END.
      END.
      FOR EACH MSMADEP WHERE MSMADEP.PIN = T-MSMADEP.PIN
                         AND MSMADEP.Policy_No <> POLCOM.Pol_SerNo NO-LOCK:
          IF NOT MSMADEP.Cancelled THEN DO:
             FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = MSMADEP.Policy_No
                                 NO-LOCK NO-ERROR.
             IF AVAILABLE B-POLCOM THEN DO:
                IF B-POLCOM.Rec_Type = "1" AND
                   (B-POLCOM.Product <> POLCOM.Product OR
                    B-POLCOM.Policy_No <> POLCOM.Policy_No) THEN
                   ASSIGN LC_Work = LC_Work + "," + B-POLCOM.Product + "/" + TRIM(STRING(B-POLCOM.Policy_No)).
             END.
             ELSE
                ASSIGN LC_Work = LC_Work + "," + "Policy s/n " + TRIM(STRING(MSMADEP.CertNo, ">>>>>>>>9")).
          END.
      END.
      IF LC_Work <> "" THEN DO:
         MESSAGE "PIN" T-MSMADEP.PIN " is Currently Insured under the following(s):" SKIP(1)
                 LC_Work
            VIEW-AS ALERT-BOX WARNING.
      END.

      FIND PERSONS WHERE PERSONS.PIN = T-MSMADEP.PIN NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PERSONS THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      IF INDEX("MF",PERSONS.Gender) = 0 THEN DO:
         MESSAGE "Person Must be a Physical Person" SKIP
                 "ie. Male or Female Gender"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      IF PERSONS.Status_Code <> "0" THEN DO:
         MESSAGE "PIN Status Must Be NORMAL."
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      RUN GetName.
      IF T-MSMADEP.DepRelation = "1" AND
         PERSONS.Gender = LC_MGender THEN DO:
         MESSAGE "Spouse is Supposed to have a Different Gender!" SKIP
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.        
      END.
   END.
   ELSE DO:
      RUN SetName.
      ENABLE T-MSMADEP.Gender 
             LC_FirstName LC_Father LC_Family LC_Maiden
        WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO T-MSMADEP.Gender.
   END.
   &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-Exclusions
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Exclusions Main-Frame
ON DELETE-CHARACTER OF SEL-Exclusions IN FRAME Main-Frame
DO:
   RUN SetExclusions.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Exclusions Main-Frame
ON HELP OF SEL-Exclusions IN FRAME Main-Frame
DO:
   RUN SetExclusions.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Exclusions Main-Frame
ON INSERT-MODE OF SEL-Exclusions IN FRAME Main-Frame
DO:
   RUN SetExclusions.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Exclusions Main-Frame
ON LEFT-MOUSE-DBLCLICK OF SEL-Exclusions IN FRAME Main-Frame
DO:
   RUN SetExclusions.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Exclusions Main-Frame
ON VALUE-CHANGED OF SEL-Exclusions IN FRAME Main-Frame
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <> "" THEN DO:
      RUN GetExclusion.
   END.
   ELSE ASSIGN LC_Exclusion = "".
   DISPLAY LC_Exclusion
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-UWReq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-UWReq Main-Frame
ON LEFT-MOUSE-DBLCLICK OF SEL-UWReq IN FRAME Main-Frame
DO:
   DEF VAR LC_Code      AS CHAR     NO-UNDO.
   DEF VAR LL_Status    AS LOG      NO-UNDO.
   IF P_Action = "View" THEN RETURN NO-APPLY.
   ASSIGN LC_Code   = SUBSTR(SEL-UWReq:SCREEN-VALUE,1,1)
          LI_Work   = INDEX(LC_Required, LC_Code)
          LL_Status = (SUBSTR(LC_Received,LI_Work,1) = "Y")
          SUBSTR(LC_Received,LI_Work,1) = (IF LL_Status THEN "N" ELSE "Y")
          T-MSMADEP.UWReq = LC_Required + "," + LC_Received.
   RUN SetUWReq.
   SEL-UWReq:SCROLL-TO-ITEM(LI_ReqPos).
   SEL-UWReq:SCREEN-VALUE = SEL-UWReq:ENTRY(LI_ReqPos).
   APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-UWReq Main-Frame
ON VALUE-CHANGED OF SEL-UWReq IN FRAME Main-Frame
DO:
   ASSIGN {&SELF-NAME}
          LI_ReqPos = SEL-UWReq:LOOKUP(SEL-UWReq:SCREEN-VALUE).
   IF {&SELF-NAME} <> "" THEN DO:
      RUN GetUWReq.
   END.
   ELSE ASSIGN LC_UWDesc = "None".
   DISPLAY LC_UWDesc 
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-MSMADEP.StatusDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-MSMADEP.StatusDate Main-Frame
ON LEAVE OF T-MSMADEP.StatusDate IN FRAME Main-Frame /* Effective */
DO:
  ASSIGN {&SELF-NAME}.
  IF {&SELF-NAME} = ? OR
     {&SELF-NAME} < T-MSMADEP.EntryDate OR
     {&SELF-NAME} > POLCOM.Expiry THEN DO:
     MESSAGE "Invalid Entry Date - Valid Dates:" SKIP(1)
             "From " + STRING(T-MSMADEP.EntryDate, "99/99/9999") SKIP
             "To "   + STRING(POLCOM.Expiry, "99/99/9999")
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-MSMADEP.SubstandardPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-MSMADEP.SubstandardPct Main-Frame
ON LEAVE OF T-MSMADEP.SubstandardPct IN FRAME Main-Frame /* Substandard */
DO:
   ASSIGN {&SELF-NAME}.
   RUN ComputePremium.
   DISPLAY T-MSMADEP.NetPremium
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Frame 


/* ***************************  Main Block  *************************** */
RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_WORK).
    IF RETURN-VALUE = "ERROR" THEN RETURN "".
ASSIGN LC_PolCur        = ENTRY(1, LC_WORK)
       LI_Work          = (POLCOM.Policy_Seq MODULO 100)
       LL_Renewal       = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0)
       LL_Proposal      = (POLCOM.Rec_Type = "0")
       LL_Amendment     = (POLCOM.Rec_Type <> "1") AND (LI_Work > 0)
       LL_Offer         = (POLCOM.InsPIN = LI_OfferPIN).

FIND PRODRI WHERE PRODRI.Product = POLCOM.Product
              AND PRODRI.OrderNo = 1 NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODRI THEN DO:
     MESSAGE "Failed to Retreive U/w Grill!"
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
  LC_UWGrill = PRODRI.UWGrill.

FIND PERSONS WHERE PERSONS.PIN = POLCOM.InsPIN NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
ASSIGN LC_MFirstName = PERSONS.FirstName
       LC_MFather    = PERSONS.Father
       LC_MFamily    = PERSONS.Family
       LC_MMaiden    = PERSONS.Maiden
       LC_MGender    = PERSONS.Gender.

FIND T-MSMADEP WHERE T-MSMADEP.Product   = POLCOM.Product
                 AND T-MSMADEP.Policy_No = POLCOM.Pol_SerNo
                 AND T-MSMADEP.CertNo    = 0
                 AND T-MSMADEP.Dep_No    = 0
                 AND T-MSMADEP.RecType   = "1" NO-LOCK NO-ERROR.
ASSIGN LC_MainIPClass = T-MSMADEP.IP_Class 
       LL_MainIPCNSS  = T-MSMADEP.IP_CNSS 
       LC_MainOPCover = T-MSMADEP.OP_Cover
       LC_MainOPCode  = T-MSMADEP.OPCode
       LI_MainAge     = T-MSMADEP.Age.

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN PL_Cancel   = no.
   CASE P_Action:
        WHEN "View" THEN DO:
             FIND T-MSMADEP WHERE RECID(T-MSMADEP) = PR_RecNo NO-LOCK NO-ERROR.
             IF NOT AVAILABLE T-MSMADEP THEN RETURN "ERROR".
             ASSIGN LI_Dependant = INTEGER(T-MSMADEP.DepRelation) + 1
                    MSMADEP-REC  = RECID(T-MSMADEP).
             RUN enable_UI.
             RUN SetFrame.     
             WAIT-FOR GO OF FRAME {&FRAME-NAME}.
         END.
        WHEN "Add"  THEN DO TRANSACTION 
                            ON ERROR  UNDO, RETURN "ERROR"
                            ON ENDKEY UNDO, RETURN "ERROR"
                            ON STOP   UNDO, RETURN "ERROR"
                            ON QUIT   UNDO, RETURN "ERROR":
             /* FIND LAST T-MSMADEP USE-INDEX MSMADEP NO-LOCK NO-ERROR. */
             FIND LAST T-MSMADEP WHERE T-MSMADEP.Product   = POLCOM.Product
                                   AND T-MSMADEP.Policy_No = POLCOM.Pol_SerNo
                                   USE-INDEX MSMADEP NO-LOCK NO-ERROR.

             IF NOT AVAILABLE T-MSMADEP THEN
                ASSIGN LI_DepNo = 1. /*
                       LC_MainIPClass = "11"
                       LL_MainIPCNSS  = no
                       LC_MainOPCover = "2"
                       LC_MainOPCode  = "11". */
             ELSE DO:
                ASSIGN LI_DepNo = T-MSMADEP.Dep_no + 1.
             END.

             CREATE T-MSMADEP.
             ASSIGN LI_Dependant        = 3           /* Child */
                    T-MSMADEP.Product     = POLCOM.Product
                    T-MSMADEP.Policy_No   = POLCOM.Pol_SerNo
                    T-MSMADEP.Dep_no      = LI_DepNo
                    T-MSMADEP.CertNo      = LI_DepNo
                    T-MSMADEP.PIN         = 0
                    T-MSMADEP.RecType     = "1"         /* New as Constant */
                    T-MSMADEP.DepName     = "||||"
                    T-MSMADEP.Age         = 0
                    T-MSMADEP.DepRelation = "2"
                    T-MSMADEP.Gender      = "M"
                    T-MSMADEP.DOB_Day     = 0
                    T-MSMADEP.DOB_Month   = 0
                    T-MSMADEP.DOB_Year    = 0
                    T-MSMADEP.EntryDate   = (IF NOT LL_Amendment 
                                                THEN POLCOM.Inception
                                                ELSE POLCOM.EndInception)
                    T-MSMADEP.StatusDate  = T-MSMADEP.EntryDate
                    T-MSMADEP.Exclusions  = ""
                    T-MSMADEP.ID_Printed  = no
                    T-MSMADEP.IP_Class    = LC_MainIPClass
                    T-MSMADEP.IP_CNSS     = LL_MainIPCNSS
                    T-MSMADEP.OP_Cover    = LC_MainOPCover
                    T-MSMADEP.OPCode      = LC_MainOPCode
                    T-MSMADEP.OPPremium   = 0
                    T-MSMADEP.CoIns       = 0
                    T-MSMADEP.UWReq       = ","
                    T-MSMADEP.Cancelled   = no
                    T-MSMADEP.Last_Modified = ?
                    MSMADEP-REC         = RECID(T-MSMADEP).

             RUN enable_UI.
             RUN SetFrame.     
             WAIT-FOR GO OF FRAME {&FRAME-NAME}.
             IF PL_Cancel THEN UNDO, LEAVE.
         END.
        WHEN "Edit" THEN DO TRANSACTION 
                            ON ERROR  UNDO, RETURN "ERROR"
                            ON ENDKEY UNDO, RETURN "ERROR"
                            ON STOP   UNDO, RETURN "ERROR"
                            ON QUIT   UNDO, RETURN "ERROR":

             FIND T-MSMADEP WHERE RECID(T-MSMADEP) = PR_RecNo
                                EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
             IF NOT AVAILABLE T-MSMADEP THEN RETURN "ERROR".
             ASSIGN LI_DepNo     = T-MSMADEP.Dep_no
                    LI_Dependant = INTEGER(T-MSMADEP.DepRelation) + 1
                    MSMADEP-REC  = RECID(T-MSMADEP).
             RUN enable_UI.
             RUN SetFrame.
             WAIT-FOR GO OF FRAME {&FRAME-NAME}.
             IF PL_Cancel THEN UNDO, LEAVE.
         END.
   END CASE.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeAge Main-Frame 
PROCEDURE ComputeAge :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF T-MSMADEP.DOB_Month > 0 THEN DO:
      IF T-MSMADEP.DOB_Day > 0 THEN
         ASSIGN LD_DATE = DATE(T-MSMADEP.DOB_Month, T-MSMADEP.DOB_Day, T-MSMADEP.DOB_Year).
      ELSE
         ASSIGN LD_DATE = DATE(T-MSMADEP.DOB_Month, 1, T-MSMADEP.DOB_Year).
      RUN lib\Get-Age.p (LD_Date, T-MSMADEP.EntryDate, PRODUCT.AgeMode,
                         OUTPUT LI_Work).
      ASSIGN LI_Age = LI_Work.
   END.
   ELSE DO:
      ASSIGN LI_Age = YEAR(T-MSMADEP.EntryDate) - T-MSMADEP.DOB_Year.
   END.
   ASSIGN T-MSMADEP.Age = LI_Age.
   DISPLAY T-MSMADEP.Age.
   RUN ComputePremium.
   DISPLAY T-MSMADEP.NetPremium
      WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputePremium Main-Frame 
PROCEDURE ComputePremium :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_AnnPrem  AS DEC          NO-UNDO.
DEF VAR LI_Age      AS INT          NO-UNDO.
DEF VAR i           AS INT          NO-UNDO.
DEF VAR LI_AgeIndex AS INT          NO-UNDO.
DEF VAR LC_IPClass  AS CHAR         NO-UNDO.
DEF VAR LD_DiscRate AS DEC          NO-UNDO.
DEF VAR LD_SSDisc   AS DEC          NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_AgeIndex = 0
          LD_AnnPrem  = 0.
   DO i = 1 TO NUM-ENTRIES(LC_AgeBrackets):
      LI_Age = INTEGER(ENTRY(i,LC_AgeBrackets)).
      IF T-MSMADEP.Age <= LI_Age THEN DO:
         LI_AgeIndex = LI_Age.
         LEAVE.
      END.
   END.
   IF LI_AgeIndex = 0 THEN DO:
      T-MSMADEP.NetPremium = 0.
      MESSAGE "Invalid Insured Age!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LC_IPClass  = SUBSTR(T-MSMADEP.IP_Class,1,1)
          LC_Work     = "I" + LC_IPClass
          i           = INTEGER(SUBSTR(T-MSMADEP.IP_Class,2,1))
          LD_DiscRate = DECIMAL(ENTRY(i,LC_SSDiscounts)).

   FIND PRODTRF WHERE PRODTRF.Product = PRODSTR.Product
                  AND PRODTRF.Str_No  = PRODSTR.Str_No
                  AND PRODTRF.ZValue  = LC_Work
                  AND PRODTRF.YValue  = STRING(LI_AgeIndex,"99") NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODTRF THEN DO:
      T-MSMADEP.NetPremium = 0.
      MESSAGE "In-Patient Premium Not Found for:" SKIP(1)
              "Product:" PRODSTR.Product + "-" + STRING(PRODSTR.Str_No,"9999") SKIP
              "Plan:" LC_Work   "  -  Age:" LI_AgeIndex
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LD_SSDisc  = (IF T-MSMADEP.IP_CNSS THEN LD_DiscRate ELSE 0)
          LD_AnnPrem = PRODTRF.XValue[i] * LD_TOPolRate
          LD_AnnPrem = LD_AnnPrem * ((100 - (LD_SSDisc +
                                             T-MSMADEP.NoClaimBonus -
                                             T-MSMADEP.SubstandardPct)) / 100)
          LD_AnnPrem = ROUND(LD_AnnPrem, 0)
          T-MSMADEP.OPPremium  = 0
          T-MSMADEP.NetPremium = LD_AnnPrem.

   IF T-MSMADEP.OP_Cover <> "2" THEN DO:
      ASSIGN LC_Work = "O" + SUBSTR(T-MSMADEP.OPCode,1,1)
             i       = INTEGER(SUBSTR(T-MSMADEP.OPCode,2,1)).
      FIND PRODTRF WHERE PRODTRF.Product = PRODSTR.Product
                     AND PRODTRF.Str_No  = PRODSTR.Str_No
                     AND PRODTRF.ZValue  = LC_Work
                     AND PRODTRF.YValue  = STRING(LI_AgeIndex,"99") NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODTRF THEN DO:
         T-MSMADEP.NetPremium = 0.
         MESSAGE "Out-Patient Premium Not Found for:" SKIP(1)
                 "Product:" PRODSTR.Product + "-" + STRING(PRODSTR.Str_No,"9999") SKIP
                 "Plan:" LC_Work   "  -  Age:" LI_AgeIndex
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      ASSIGN /* LD_SSDisc = (IF T-MSMADEP.IP_CNSS THEN LD_DiscRate ELSE 0) */
             LD_SSDisc  = 0
             LD_AnnPrem = PRODTRF.XValue[i] * LD_TOPolRate
             LD_AnnPrem = LD_AnnPrem * ((100 - (LD_SSDisc +
                                                T-MSMADEP.NoClaimBonus -
                                                T-MSMADEP.SubstandardPct)) / 100)
             LD_AnnPrem = ROUND(LD_AnnPrem, 0)
             T-MSMADEP.OPPremium  = LD_AnnPrem
             T-MSMADEP.NetPremium = T-MSMADEP.NetPremium + LD_AnnPrem.
   END.
   RUN GetUWRequirements.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Disable_UI Main-Frame  _DEFAULT-DISABLE
PROCEDURE Disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Hide all frames. */
  HIDE FRAME Main-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Frame  _DEFAULT-ENABLE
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
  DISPLAY LC_PolCur LC_MGender LC_MFirstName LC_MFather LC_MFamily LC_MMaiden 
          LC_FirstName LC_Father LC_Family LC_Maiden LC_IPPlanDesc 
          SEL-Exclusions LC_Exclusion LC_OPPlanDesc SEL-UWReq LC_UWDesc 
      WITH FRAME Main-Frame.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.PolicyName POLCOM.Pol_SerNo POLCOM.InsPIN 
      WITH FRAME Main-Frame.
  IF AVAILABLE T-MSMADEP THEN 
    DISPLAY T-MSMADEP.Dep_no T-MSMADEP.DepRelation T-MSMADEP.PIN T-MSMADEP.Gender 
          T-MSMADEP.EntryDate T-MSMADEP.DOB_Day T-MSMADEP.DOB_Month 
          T-MSMADEP.DOB_Year T-MSMADEP.Age T-MSMADEP.IP_Class T-MSMADEP.OPCode 
          T-MSMADEP.IP_CNSS T-MSMADEP.InsNotes T-MSMADEP.NoClaimBonus 
          T-MSMADEP.SubstandardPct T-MSMADEP.NetPremium T-MSMADEP.ID_Printed 
      WITH FRAME Main-Frame.
  ENABLE T-MSMADEP.DepRelation T-MSMADEP.PIN T-MSMADEP.Gender T-MSMADEP.DOB_Day 
         T-MSMADEP.DOB_Month T-MSMADEP.DOB_Year SEL-Exclusions LC_Exclusion 
         T-MSMADEP.IP_CNSS SEL-UWReq T-MSMADEP.InsNotes 
         T-MSMADEP.SubstandardPct Btn_OK Btn_Cancel T-MSMADEP.ID_Printed 
      WITH FRAME Main-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Main-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetExclusion Main-Frame 
PROCEDURE GetExclusion :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
   IF SEL-Exclusions = "" OR
      SEL-Exclusions = ?  THEN DO:
      LC_Exclusion = "None".
      RETURN "".
   END.
   FIND CODES WHERE CODES.Tbl_Name = "_MED-EXCLUSIONS"
                AND CODES.Code     = SEL-Exclusions NO-LOCK NO-ERROR.
   IF AVAILABLE CODES 
      THEN LC_Exclusion = CODES.Eng_Full.
      ELSE LC_Exclusion = "*** ERRROR *** Exclusion Not Found!".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetName Main-Frame 
PROCEDURE GetName :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_FirstName = PERSONS.FirstName
          LC_Father    = PERSONS.Father
          LC_Family    = PERSONS.Family
          LC_Maiden    = PERSONS.Maiden
          T-MSMADEP.Gender    = PERSONS.Gender.
   IF P_Action = "Add" THEN
      ASSIGN T-MSMADEP.DOB_Year  = PERSONS.DOB_Year
             T-MSMADEP.DOB_Month = PERSONS.DOB_Month
             T-MSMADEP.DOB_Day   = PERSONS.DOB_Day.
   DISPLAY LC_FirstName LC_Father LC_Family LC_Maiden
           T-MSMADEP.Gender 
           T-MSMADEP.DOB_Year
           T-MSMADEP.DOB_Month
           T-MSMADEP.DOB_Day.
   DISABLE LC_FirstName LC_Father LC_Family LC_Maiden
           T-MSMADEP.Gender.
   IF P_Action = "Add" AND
      T-MSMADEP.DOB_Year <> 0 THEN DO:
      RUN ComputeAge.
      ASSIGN LI_PINAge = LI_Age.
   END.
   ELSE DO:
      RUN ComputeAge.
      ASSIGN LI_PINAge = LI_Age.
   END.
   IF T-MSMADEP.DOB_Year:SENSITIVE AND 
      T-MSMADEP.DOB_Year <> 0 THEN DO:
      ASSIGN T-MSMADEP.Age = LI_Age.
   END.
   DISPLAY T-MSMADEP.Age.
END.          
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetUWReq Main-Frame 
PROCEDURE GetUWReq :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
   IF SEL-UWReq = "" OR
      SEL-UWReq = ?  THEN DO:
      LC_UWDesc = "None".
   END.
   FIND UWREQ WHERE UWREQ.UR_Code = SUBSTR(SEL-UWReq,1,1) NO-LOCK NO-ERROR.
   IF AVAILABLE UWREQ 
      THEN LC_UWDesc = UWREQ.UR_Desc.
      ELSE LC_UWDesc = "*** ERROR - Not Found ***".
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetUWRequirements Main-Frame 
PROCEDURE GetUWRequirements :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_PolRate         AS DEC  NO-UNDO.
DEF VAR LD_USDRate         AS DEC  NO-UNDO.
DEF VAR LD_SI              AS DEC  NO-UNDO.
DEF VAR LC_UWReq           AS CHAR NO-UNDO.
DEF VAR LL_UWReqOK         AS LOG  NO-UNDO.
DEF VAR LC_UWReqReceived   AS CHAR NO-UNDO.
DEF VAR LC_PolReq          AS CHAR NO-UNDO.
DEF VAR LC_PolReceived     AS CHAR NO-UNDO.
DEF VAR k                  AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF POLCOM.Cur_Code <> "02" THEN DO:
      RUN lib\GetCYRat.p (TODAY, POLCOM.Cur_Code, OUTPUT LD_PolRate).
      RUN lib\GetCYRat.p (TODAY, "02", OUTPUT LD_USDRate).
      ASSIGN LD_SI = ROUND(LD_IPSumIns * LD_PolRate / LD_USDRate, 0).
   END.
   ELSE 
      ASSIGN LD_SI = LD_IPSumIns. 

   FIND FIRST UWRGRILL WHERE UWRGRILL.UW_Grill = LC_UWGrill
                         AND UWRGRILL.UW_SI >= INTEGER(LD_SI) NO-LOCK NO-ERROR.
   IF NOT AVAILABLE UWRGRILL THEN DO:
      MESSAGE "U/w Grill:" LC_UWGrill "Holds No Entry" SKIP(1)
              "for Sum Insured: USD" TRIM(STRING(LD_SI,">>>,>>>,>>>,>>9")) SKIP(1)
              "Please, Check with Product Administrator."
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   FIND CODES WHERE CODES.Tbl_Name = "_UWREQ-GRILLS"
                AND CODES.Code     = LC_UWGrill NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "U/w Grill:" LC_UWGrill "Header Record is Missing." SKIP(1)
              "Please, Check with Product Administrator."
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   DO i = 1 TO NUM-ENTRIES(CODES.Frn_Full):
      LI_Work = INTEGER(ENTRY(i,CODES.Frn_Full)).
      IF LI_Work > T-MSMADEP.Age THEN DO:
         LC_UWReq = UWRGRILL.UW_ReqList[i].
         LEAVE.
      END.
   END.
   IF LC_UWReq <> "" THEN DO:
      LC_UWReqReceived = FILL("N", LENGTH(LC_UWReq)).
      IF T-MSMADEP.UWReq <> "," THEN DO:     /* Check if Received */
         ASSIGN LC_PolReq      = ENTRY(1,T-MSMADEP.UWReq)
                LC_PolReceived = ENTRY(2,T-MSMADEP.UWReq).
         DO i = 1 TO LENGTH(LC_UWReq):
            ASSIGN LC_WORK = SUBSTR(LC_UWReq,i,1)
                   k       = INDEX(LC_PolReq, LC_Work).
            IF k > 0 AND
               SUBSTR(LC_PolReceived,k,1) = "Y" THEN
               SUBSTR(LC_UWReqReceived,i,1) = "Y".
         END.
      END.
      ASSIGN LL_UWReqOK = (LC_UWReqReceived = FILL("Y",LENGTH(LC_UWReq)))
             LC_UWReq = LC_UWReq + "," + LC_UWReqReceived
             T-MSMADEP.UWReq = LC_UWReq.
   END.
   ELSE
     ASSIGN T-MSMADEP.UWReq = ",". 
   ASSIGN LC_Required = ENTRY(1,T-MSMADEP.UWReq)
          LC_Received = ENTRY(2,T-MSMADEP.UWReq).
   RUN SetUWReq.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetExclusions Main-Frame 
PROCEDURE SetExclusions :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_RETURN AS CHAR          NO-UNDO.
DO WITH FRAME Main-Frame:
   IF P_Action = "View" THEN RETURN "".
   ASSIGN LC_RETURN = SEL-Exclusions:LIST-ITEMS.
   RUN help\MedExcl.w(False, INPUT-OUTPUT LC_RETURN).
   IF LC_RETURN <> ? AND
      LC_RETURN <> "" THEN DO:
      ASSIGN SEL-Exclusions:LIST-ITEMS = LC_RETURN
             SEL-Exclusions = ENTRY(1, LC_RETURN).
      RUN GetExclusion.
   END.
   ELSE
      ASSIGN SEL-Exclusions:LIST-ITEMS = ""
             SEL-Exclusions = ?
             LC_Exclusion   = "None".
   DISPLAY SEL-Exclusions
           LC_Exclusion.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Main-Frame 
PROCEDURE SetFrame :
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_CanEdit = (P_Action <> "View")
          LL_Self    = (T-MSMADEP.DepRelation = "0")
          SEL-Exclusions:LIST-ITEMS = T-MSMADEP.Exclusions
          SEL-Exclusions = ENTRY(1,T-MSMADEP.Exclusions)
          SEL-Exclusions:TOOLTIP = ""
          LC_Required   = ENTRY(1, T-MSMADEP.UWReq)
          LC_Received   = ENTRY(2, T-MSMADEP.UWReq)
          SEL-UWReq:TOOLTIP = ""
          LC_IPPlanDesc = LC_DescIPPlan
          LC_OPPlanDesc = LC_DescOPPlan.
   RUN SetUWReq.
   RUN GetExclusion.
   IF NOT LL_CanEdit THEN 
      DISABLE {&LIST-2}.
   ELSE DO:
      ASSIGN SEL-Exclusions:TOOLTIP = "Double-Click to Edit"
             SEL-UWReq:TOOLTIP = "Double-Click to Change Status".
      IF LL_Self AND 
         NOT LL_Offer THEN DO:
         LI_Age = T-MSMADEP.Age.
         RUN ComputePremium.
         DISPLAY T-MSMADEP.NetPremium
            WITH FRAME MAIN-FRAME.
         DISABLE {&LIST-2}.
         ENABLE {&LIST-6}.
      END.
      ENABLE T-MSMADEP.InsNotes.
   END.
   DISPLAY {&LIST-2} T-MSMADEP.Dep_no
           LC_Exclusion
           LC_IPPlanDesc
           LC_OPPlanDesc.
   ENABLE SEL-Exclusions SEL-UWReq.
   
   IF T-MSMADEP.PIN > 0 AND NOT LL_Offer THEN DO:
      FIND PERSONS WHERE PERSONS.PIN = T-MSMADEP.PIN NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PERSONS THEN DO:
         ASSIGN LC_FirstName = "*** Not Found ***"
                LC_Father    = ""
                LC_Family    = ""
                LC_Maiden    = "".
      END.
      ELSE DO:
         ASSIGN LC_FirstName = PERSONS.FirstName
                LC_Father    = PERSONS.Father
                LC_Family    = PERSONS.Family
                LC_Maiden    = PERSONS.Maiden.
      END.
   END.
   ELSE DO:
      IF T-MSMADEP.DepName <> "" THEN DO:
         IF LL_Offer AND T-MSMADEP.Dep_no = 0 THEN
            ASSIGN LC_FirstName = POLCOM.PolicyName
                   LC_Father    = ""
                   LC_Family    = ""
                   LC_Maiden    = "".
         ELSE
            ASSIGN LC_FirstName = ENTRY(1, T-MSMADEP.DepName, "|")
                   LC_Father    = ENTRY(2, T-MSMADEP.DepName, "|")
                   LC_Family    = ENTRY(3, T-MSMADEP.DepName, "|")
                   LC_Maiden    = ENTRY(4, T-MSMADEP.DepName, "|").
      END.
   END.
   DISPLAY LC_FirstName LC_Father LC_Family LC_Maiden.
   
   ASSIGN LC_FirstName:SENSITIVE   = LL_Offer AND T-MSMADEP.Dep_no > 0
          LC_Father:SENSITIVE      = LL_Offer AND T-MSMADEP.Dep_no > 0
          LC_Family:SENSITIVE      = LL_Offer AND T-MSMADEP.Dep_no > 0
          LC_Maiden:SENSITIVE      = LL_Offer AND T-MSMADEP.Dep_no > 0
          T-MSMADEP.Gender:SENSITIVE = LL_Offer
          LI_PINAge = 0
          T-MSMADEP.Cancelled:SENSITIVE = LL_CanEdit
          SEL-Exclusions:SENSITIVE    = yes.
   IF LL_CanEdit THEN DO:
      ASSIGN Btn_Cancel:LABEL = "Cancel"
             Btn_OK:VISIBLE   = yes.
      IF NOT LL_Self THEN DO:
         ASSIGN LL_Work = T-MSMADEP.DepRelation:DISABLE("Self").
         IF NOT LL_Parents THEN 
            ASSIGN LL_Work = T-MSMADEP.DepRelation:DISABLE("Parent").
         IF NOT LL_Others  THEN 
            ASSIGN LL_Work = T-MSMADEP.DepRelation:DISABLE("Other").
      END.
      ELSE DO:
         ASSIGN T-MSMADEP.DOB_Day:SENSITIVE   = LL_Offer
                T-MSMADEP.DOB_Month:SENSITIVE = LL_Offer
                T-MSMADEP.DOB_Year:SENSITIVE  = LL_Offer
                T-MSMADEP.Age:SENSITIVE       = LL_Offer.
         IF LL_Self AND LL_Offer THEN 
            ASSIGN LL_Work = T-MSMADEP.DepRelation:DISABLE("Spouse")
                   LL_Work = T-MSMADEP.DepRelation:DISABLE("Child")
                   LL_Work = T-MSMADEP.DepRelation:DISABLE("Parent")
                   LL_Work = T-MSMADEP.DepRelation:DISABLE("Other")
                   LL_Work = T-MSMADEP.DepRelation:ENABLE("Self").
      END.
   END.
   ELSE DO:
      ASSIGN Btn_Cancel:LABEL = "Done"
             Btn_OK:VISIBLE   = no.
   END.

   DISABLE T-MSMADEP.IP_Class T-MSMADEP.OPCode.

   RUN SetMedical.   

   IF P_Action = "View" THEN
      APPLY "ENTRY" TO Btn_Cancel.
   ELSE DO:
      IF P_Action = "Add" THEN
         APPLY "ENTRY" TO T-MSMADEP.PIN.
      ELSE DO:
         DISABLE T-MSMADEP.PIN.
         IF T-MSMADEP.RecType = "2" OR
            LL_Amendment OR
            LL_Renewal THEN DO:       /* Amendment */
            APPLY "ENTRY" TO T-MSMADEP.StatusDate.
         END.
         ELSE DO:
            IF LL_Self THEN 
               APPLY "ENTRY" TO T-MSMADEP.SubstandardPct.
            ELSE DO:
               IF T-MSMADEP.PIN > 0 THEN
                  APPLY "ENTRY" TO T-MSMADEP.PIN.
               ELSE DO:
                  ENABLE T-MSMADEP.Gender 
                         LC_FirstName LC_Father LC_Family.
                  IF T-MSMADEP.DepRelation <> "2" AND
                     T-MSMADEP.Gender = "F" THEN
                     ENABLE LC_Maiden.
                  APPLY "ENTRY" TO LC_FirstName.
               END.
            END.
         END.
      END.
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetMedical Main-Frame 
PROCEDURE SetMedical :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   DISPLAY T-MSMADEP.IP_Class LC_IPPlanDesc
           T-MSMADEP.IP_CNSS 
           T-MSMADEP.OPCode   LC_OPPlanDesc.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetName Main-Frame 
PROCEDURE SetName :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF P_Action <> "Add" OR 
      LC_FirstName <> "" OR
      T-MSMADEP.PIN > 0 THEN RETURN "".

   ASSIGN LC_FirstName = ""
          LC_Father    = ""
          LC_Family    = ""
          LC_Maiden    = "".
   IF LC_MGender = "M" THEN DO:
      CASE T-MSMADEP.DepRelation:
           WHEN "1" THEN DO:   /* Spouse */
                ASSIGN LC_Family = LC_MFamily.
            END.
           WHEN "2" THEN DO:   /* Child */
                ASSIGN LC_Family = LC_MFamily
                       LC_Father = LC_MFirstName.
            END.
           WHEN "3" THEN DO:   /* Parent */
                ASSIGN LC_Family = LC_MFamily.
            END.
           WHEN "4" THEN DO:   /* Other */
            END.
      END CASE.
   END.
   DISPLAY LC_FirstName LC_Father LC_Family LC_Maiden.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetUWReq Main-Frame 
PROCEDURE SetUWReq :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
   IF LC_Required = "" THEN DO:
      ASSIGN SEL-UWReq:LIST-ITEMS = ""
             SEL-UWReq = "".
      RETURN "".
   END.
   LC_Work = "".
   DO i = 1 TO LENGTH(LC_Required):
      ASSIGN LC_Work = LC_Work + "," +
                       SUBSTR(LC_Required, i, 1) + "  " +
                       (IF SUBSTR(LC_Received, i, 1) = "Y" THEN "OK" ELSE "  ").
   END.
   ASSIGN LC_Work = SUBSTR(LC_Work,2)
          SEL-UWReq:LIST-ITEMS = LC_Work
          SEL-UWReq = ENTRY(1, LC_Work).
   DISPLAY SEL-UWReq
      WITH FRAME MAIN-FRAME.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateDB Main-Frame 
PROCEDURE UpdateDB :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF T-MSMADEP.PIN > 0 THEN
      ASSIGN T-MSMADEP.DepName = "".
   ELSE
      ASSIGN T-MSMADEP.DepName = LC_FirstName + "|" + LC_Father + "|" + 
                                 LC_Family    + "|" + LC_Maiden + "|".
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateFrame Main-Frame 
PROCEDURE ValidateFrame :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN {&LIST-2}
          T-MSMADEP.Exclusions = SEL-Exclusions:LIST-ITEMS.
   IF T-MSMADEP.Exclusions = ? THEN
      T-MSMADEP.Exclusions = "".

   IF NOT LL_Proposal THEN DO:
      IF T-MSMADEP.PIN = 0 AND
         (LC_FirstName = "" AND
          LC_Family = "") THEN DO:
         MESSAGE "Missing Name!"
            VIEW-AS ALERT-BOX ERROR.
         IF LC_FirstName = "" THEN
            APPLY "ENTRY" TO LC_FirstName.
         ELSE
            APPLY "ENTRY" TO LC_Family.
         RETURN "ERROR".
      END.
   END.

   IF (T-MSMADEP.DOB_Day   > 0 AND
       T-MSMADEP.DOB_Month = 0) OR 
      T-MSMADEP.DOB_Year  = 0 THEN DO:
      MESSAGE "Missing Date of Birth!"
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO T-MSMADEP.DOB_Day.
      RETURN "ERROR".
   END.
   IF T-MSMADEP.DepRelation = "2" AND   /* Child */
      ((LI_MainAge - T-MSMADEP.Age) < 12) THEN DO:
      MESSAGE "Invalid Child Age - Compared to Parent!"
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO T-MSMADEP.DOB_Day.
      RETURN "ERROR".
   END. 
   IF T-MSMADEP.DepRelation = "3" AND   /* Parent */
      ((T-MSMADEP.Age - LI_MainAge) < 12) THEN DO:
      MESSAGE "Invalid Parent Age - Compared to Main Insured!"
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO T-MSMADEP.DOB_Day.
      RETURN "ERROR".
   END. 

END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

