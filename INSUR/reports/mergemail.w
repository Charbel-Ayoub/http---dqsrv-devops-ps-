&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: Dev\marie\mergemail.w
  Description: System Users List
       AuthOR:marie
        XLS PASswORd: SysAdmin
------------------------------------------------------------------------*/
{incl\sysVAR.i}
{incl\GetProg.i}
{INCL\VOIDWIN.I}

&SCOPED-DEFINE MENU_RUN     YES

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ELSE
&IF "{&MENU_RUN}" = "yes" &THEN
{incl\process.i}
&ENDIF
&ENDIF

      
DEF NEW SHARED TEMP-TABLE JOIN-TEMP NO-UNDO LIKE PRDREP.
DEF NEW SHARED TEMP-TABLE EXCL-TEMP NO-UNDO LIKE PRDREP.
DEF VAR LC_Program          AS CHAR         NO-UNDO.
&SCOPED-DEFINE PATH_NAME    "insur\reports\"

DEF BUFFER B-PRODUCT FOR PRDREP.
DEF BUFFER B-PRDREP  FOR PRDREP.
DEF BUFFER B-Persons FOR Persons. 
DEF BUFFER B-Claims  FOR Claims.    

DEF VAR LL_Halted            AS LOG    NO-UNDO.
DEF VAR PB_NRecORds          AS INT    NO-UNDO.
DEF VAR PB_Total             AS INT    NO-UNDO.
DEF VAR LC_Work              AS CHAR   NO-UNDO.
DEF VAR LI_Work              AS INT    NO-UNDO.
DEF VAR LL_Work              AS LOG    NO-UNDO.
DEF VAR LC_List              AS CHAR   NO-UNDO.  
DEF VAR LC_Name              AS CHAR   NO-UNDO.  
DEF VAR LC_From              AS DATE   NO-UNDO.  
DEF VAR LC_To                AS DATE   NO-UNDO.  
DEF VAR LC_ClaimFrom         AS DATE   NO-UNDO.  
DEF VAR LC_ClaimTo           AS DATE   NO-UNDO.  
DEF VAR LC_Day1              AS CHAR   NO-UNDO.  
DEF VAR LC_Day2              AS CHAR   NO-UNDO.  
DEF VAR LC_Month1            AS CHAR   NO-UNDO.  
DEF VAR LC_Month2            AS CHAR   NO-UNDO.  
DEF VAR LD_DOBFROM           AS DATE   NO-UNDO.
DEF VAR LL_LASTYEAR          AS LOG    NO-UNDO INIT FALSE.
DEF VAR LD_DOBTO             AS DATE   NO-UNDO.
DEF VAR LC_RequestedProducts AS CHAR   NO-UNDO.  
DEF VAR LL_GetAge            AS LOG    NO-UNDO.
DEF VAR LD_DOb               AS DATE   NO-UNDO.
DEF VAR LI_Age               AS INT    NO-UNDO.
DEF VAR LL_CHECKUNIQUEPROD   AS LOG    NO-UNDO.
DEF VAR LC_RETURN            AS CHAR   NO-UNDO.
DEF VAR LC_SINGLE            AS CHAR   NO-UNDO.
DEF VAR LC_MARRIED           AS CHAR   NO-UNDO.
DEF VAR LC_SEPARATED         AS CHAR   NO-UNDO.
DEF VAR LC_MARITAL           AS CHAR   NO-UNDO.
DEF VAR LL_AgtStatus         AS LOG    NO-UNDO.
DEF VAR LL_woDOb             AS LOG    NO-UNDO.
DEF VAR LI_months            AS INT    NO-UNDO.
DEF VAR LD_Cyrate02          AS DEC    NO-UNDO.
DEF VAR LD_CYRate            AS DEC    NO-UNDO.
DEF VAR LL_Manypolicies      AS LOG    NO-UNDO INIT FALSE. /*cel*/
DEF VAR LI_NbPolicies        AS INT    NO-UNDO.
DEF VAR LD_TotalPrem         AS DEC    NO-UNDO.
DEF VAR LD_Cur               AS DEC    NO-UNDO EXTENT 3. /*CELINE 24-04-06*/
                            
DEF VAR rsfOR              AS INT    NO-UNDO INIT 1.
DEF VAR rsfOR-2            AS INT    NO-UNDO INIT 1.      
DEF VAR rs-Policy          AS CHAR   NO-UNDO INIT "I".      

DEF VAR pv_hFrame          AS HANDLE NO-UNDO.

DEF TEMP-TABLE T-Persons
    FIELD T-Title             AS CHAR
    FIELD T-First             AS CHAR
    FIELD T-Family            AS CHAR
    FIELD T-Father            AS CHAR
    FIELD T-CapName           AS CHAR 
    FIELD T-Address           AS CHAR
    FIELD T-Adr1              AS CHAR 
    FIELD T-Adr2              AS CHAR 
    FIELD T-Adr3              AS CHAR 
    FIELD T-CpnyName          AS CHAR
    FIELD T-Location          AS CHAR
    FIELD T-MailFax           AS CHAR 
    FIELD T-Phone             AS CHAR 
    FIELD T-Mobile            AS CHAR 
    FIELD T-PoBox             AS CHAR 
    FIELD T-Fax               AS CHAR
    FIELD T-Attention         AS CHAR 
    FIELD T-Pin               AS INT  
    FIELD T-Product           AS CHAR
    FIELD T-PolNo             AS INT
    FIELD T-AgtTitle          AS CHAR 
    FIELD T-AGENT             AS CHAR
    FIELD T-AgtFirst          AS CHAR
    FIELD T-AgtFather         AS CHAR
    FIELD T-AgtLast           AS CHAR
    FIELD T-AgtCode           AS CHAR 
    FIELD T-AgtType           AS CHAR
    FIELD T-AgtArea           AS CHAR 
    FIELD T-AgtMobile         AS CHAR 
    FIELD T-Seq               AS INT 
    FIELD T-NbrPolicies       AS INT
    FIELD T-TotalPrem         AS DEC

INDEX I-INDEX        
      T-Pin ASCENDING

INDEX T-Index      /*celine*/
      T-Pin 
      T-Seq ASCENDING.  

DEF  TEMP-TABLE T-Profession
    FIELD Prof_Pin AS INT.

DEF  TEMP-TABLE T-Location
    FIELD Loc_Pin  AS INT.

DEF BUFFER D-Persons FOR T-Persons. /*cel*/
DEF BUFFER G-Persons FOR Persons.  /*cel*/

/*{s:\progdev\sna\dqprog\incl\wORdDEF3.i}*/
{incl\wORdDEF3.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Bn_Product Bn_Agent Bn_Policy Bn_Persons ~
browse_file-2 browse_file subject send_by Btn_Cancel Btn_Print RECT-13 ~
RECT-154 RECT-79 RECT-80 
&Scoped-Define DISPLAYED-OBJECTS subject wORd_merge txtfile send_by ~
LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-6 Main-Dlg rsAgt claim_from rsfOR2-a AgtCode claim_to ~
first_claim LC_AgtCode Bt_Customize2 rsProduct rsfOR-a settled_claim ~
Product LC_Product Bt_Customize RS-persons month1 day1 subject day2 ~
wORd_merge month2 send_by Btn_Print lc_location F_location 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD DTOS Main-Dlg 
FUNCTION DTOS RETURNS CHARACTER
  ( /* parameter-DEFinitions */
    input dDate AS date)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD month-of-year Main-Dlg 
FUNCTION month-of-year RETURNS CHARACTER
  ( input lc_month AS char /* parameter-DEFinitions */ )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD SubMonth Main-Dlg 
FUNCTION SubMonth RETURNS DATE
  ( INPUT In_Date   AS DATE, INPUT nMonth AS INTEGER, INPUT lLASt AS LOGICAL  /* parameter-DEFinitions */ )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Agent 
     LABEL "Agent" 
     SIZE 10.2 BY 1.05.

DEFINE BUTTON Bn_Persons 
     LABEL "Persons" 
     SIZE 10.2 BY 1.05.

DEFINE BUTTON Bn_Policy 
     LABEL "Policy" 
     SIZE 10.2 BY 1.05.

DEFINE BUTTON Bn_Product 
     LABEL "Product" 
     SIZE 10.2 BY 1.05.

DEFINE BUTTON browse_file 
     LABEL "..." 
     SIZE 3 BY .71.

DEFINE BUTTON browse_file-2 
     LABEL "..." 
     SIZE 3 BY .71.

DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     LABEL "Proceed >>>" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE send_by AS CHARACTER FORMAT "X(256)":U INITIAL "Mail" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "Mail","Only Mail","e-Mail","Fax","SMS","All" 
     DROP-DOWN-LIST
     SIZE 26.4 BY 1 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Proceed Button to Start." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 73.4 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE subject AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 38.8 BY 1 NO-UNDO.

DEFINE VARIABLE txtfile AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 29.2 BY 1
     BGCOLOR 15  NO-UNDO.

DEFINE VARIABLE wORd_merge AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 37 BY 1
     BGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE RECT-13
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 39.4 BY 3.29.

DEFINE RECTANGLE RECT-154
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 114 BY 1.43.

DEFINE RECTANGLE RECT-79
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30.8 BY 3.29.

DEFINE RECTANGLE RECT-80
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 39.4 BY 2.05.

DEFINE BUTTON Bt_Customize2 
     LABEL ">>" 
     SIZE 5 BY .91.

DEFINE VARIABLE rsfOR2-a AS CHARACTER FORMAT "X(256)":U INITIAL "Agent" 
     VIEW-AS COMBO-BOX INNER-LINES 3
     LIST-ITEMS "Agent","Agent Type","Agent Area" 
     DROP-DOWN-LIST
     SIZE 21 BY 1 NO-UNDO.

DEFINE VARIABLE AgtCode AS CHARACTER FORMAT "X(4)":U 
     VIEW-AS FILL-IN 
     SIZE 9 BY 1 NO-UNDO.

DEFINE VARIABLE LC_AgtCode AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 53 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE rs-stopped AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Agents", 1,
"Non Stopped Agents", 2
     SIZE 30 BY 1.48 NO-UNDO.

DEFINE VARIABLE rsAgt AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Details", 1,
"Customize", 2
     SIZE 15.4 BY 1.43
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 113.6 BY 4.43.

DEFINE VARIABLE cb_months AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "3 months","6 months","9 months","12 months","18 months","2 years","3 years" 
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE claim_from AS DATE FORMAT "99/99/9999":U 
     LABEL "Declared Between" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1
     BGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE claim_to AS DATE FORMAT "99/99/9999":U 
     LABEL "And" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1
     BGCOLOR 15 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-77
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 113.6 BY 4.81.

DEFINE RECTANGLE RECT-81
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 113.6 BY 2.38.

DEFINE VARIABLE first_claim AS LOGICAL INITIAL no 
     LABEL "First Claim of Policy" 
     VIEW-AS TOGGLE-BOX
     SIZE 25 BY .81
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE first_claim-Prod AS LOGICAL INITIAL no 
     LABEL "First Claim of Product" 
     VIEW-AS TOGGLE-BOX
     SIZE 25 BY .81
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE first_claim-Sys AS LOGICAL INITIAL no 
     LABEL "First Claim" 
     VIEW-AS TOGGLE-BOX
     SIZE 25 BY .81
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE no_claims AS LOGICAL INITIAL no 
     LABEL "Clients with  no claims declared since" 
     VIEW-AS TOGGLE-BOX
     SIZE 40.2 BY .81 NO-UNDO.

DEFINE VARIABLE settled_claim AS LOGICAL INITIAL no 
     LABEL "Settled Claim" 
     VIEW-AS TOGGLE-BOX
     SIZE 25 BY .81
     FGCOLOR 1  NO-UNDO.

DEFINE BUTTON browse-loc 
     LABEL "Choose Locations file" 
     SIZE 24.2 BY 1 TOOLTIP "Choose file fOR Locations".

DEFINE BUTTON browse-prof 
     LABEL "Choose Professions file" 
     SIZE 24.2 BY 1 TOOLTIP "Choose file fOR Locations and Professions".

DEFINE VARIABLE day1 AS CHARACTER FORMAT "X(256)":U INITIAL ? 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 10 BY 1 NO-UNDO.

DEFINE VARIABLE day2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 10 BY 1 NO-UNDO.

DEFINE VARIABLE month1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 21 BY 1 NO-UNDO.

DEFINE VARIABLE month2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 21 BY 1 NO-UNDO.

DEFINE VARIABLE age1 AS INTEGER FORMAT ">9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 8.2 BY 1 NO-UNDO.

DEFINE VARIABLE age2 AS INTEGER FORMAT ">9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 8.2 BY 1 NO-UNDO.

DEFINE VARIABLE F_location AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1 NO-UNDO.

DEFINE VARIABLE F_profession AS CHARACTER FORMAT "X(6)":U 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1 NO-UNDO.

DEFINE VARIABLE lc_location AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE lc_profession AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE location_pinfile AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 49 BY 1
     BGCOLOR 15  NO-UNDO.

DEFINE VARIABLE profession_pinfile AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 49 BY 1
     BGCOLOR 15  NO-UNDO.

DEFINE VARIABLE RS-persons AS CHARACTER INITIAL "mf" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Physical Persons", "MF",
"Companies", "O",
"Joint", "J",
"All", "*"
     SIZE 24 BY 2.52
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30.6 BY 2.95.

DEFINE RECTANGLE RECT-12
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 82.4 BY 1.91.

DEFINE RECTANGLE RECT-14
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30.6 BY 5.57.

DEFINE RECTANGLE RECT-15
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 82.4 BY 1.52.

DEFINE RECTANGLE RECT-16
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 82.4 BY 1.91.

DEFINE RECTANGLE RECT-78
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 82.4 BY 2.48.

DEFINE VARIABLE rs-female AS LOGICAL INITIAL no 
     LABEL "Female" 
     VIEW-AS TOGGLE-BOX
     SIZE 11.8 BY .81 NO-UNDO.

DEFINE VARIABLE rs-male AS LOGICAL INITIAL no 
     LABEL "Male" 
     VIEW-AS TOGGLE-BOX
     SIZE 11.6 BY .81 NO-UNDO.

DEFINE VARIABLE rs-married AS LOGICAL INITIAL no 
     LABEL "Married" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.4 BY .81 NO-UNDO.

DEFINE VARIABLE rs-Separated AS LOGICAL INITIAL no 
     LABEL "Separated" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.4 BY .81 NO-UNDO.

DEFINE VARIABLE rs-single AS LOGICAL INITIAL no 
     LABEL "Single" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.4 BY .81 NO-UNDO.

DEFINE VARIABLE WO_DOb AS LOGICAL INITIAL no 
     LABEL "Include Persons w/o DOB?" 
     VIEW-AS TOGGLE-BOX
     SIZE 32.4 BY .81 NO-UNDO.

DEFINE BUTTON Bt_Customize 
     LABEL ">>" 
     SIZE 5 BY .91.

DEFINE VARIABLE rs-policy-a AS CHARACTER FORMAT "X(256)":U INITIAL "In FORce" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "New","In Force","Cancelled","Expired","Not Renewed","All" 
     DROP-DOWN-LIST
     SIZE 19 BY 1 NO-UNDO.

DEFINE VARIABLE rsfOR-a AS CHARACTER FORMAT "X(256)":U INITIAL "Product" 
     VIEW-AS COMBO-BOX INNER-LINES 3
     LIST-ITEMS "Product","Branch","Acc.Destination" 
     DROP-DOWN-LIST
     SIZE 21 BY 1 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 53 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Li_Prm AS INTEGER FORMAT ">>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 10.8 BY 1
     FONT 0 NO-UNDO.

DEFINE VARIABLE pol_from AS DATE FORMAT "99/99/9999":U 
     LABEL "Issued Between" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1
     FONT 8 NO-UNDO.

DEFINE VARIABLE pol_to AS DATE FORMAT "99/99/9999":U 
     LABEL "and" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1
     FONT 8 NO-UNDO.

DEFINE VARIABLE Product AS CHARACTER FORMAT "X(3)":U 
     VIEW-AS FILL-IN 
     SIZE 9 BY 1 NO-UNDO.

DEFINE VARIABLE rsProduct AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Details", 1,
"Customize", 2
     SIZE 15.4 BY 1.43
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 113.6 BY 2.14.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 113.6 BY 4.43
     BGCOLOR 1 FGCOLOR 1 .

DEFINE VARIABLE first_pol AS LOGICAL INITIAL no 
     LABEL "If First Policy" 
     VIEW-AS TOGGLE-BOX
     SIZE 18 BY .81
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE last_pol AS LOGICAL INITIAL no 
     LABEL "If Last Policy" 
     VIEW-AS TOGGLE-BOX
     SIZE 18 BY .81
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE remain_pol AS LOGICAL INITIAL no 
     LABEL "Remaining one Policy" 
     VIEW-AS TOGGLE-BOX
     SIZE 25 BY .81
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE rs-manypolicies AS LOGICAL INITIAL no 
     LABEL "Count number of In Force Policies for each Policy Holder" 
     VIEW-AS TOGGLE-BOX
     SIZE 58.2 BY .81 NO-UNDO.

DEFINE VARIABLE rs-uniqueprod AS LOGICAL INITIAL no 
     LABEL "Extract Policy Holders Who do not  have other Products" 
     VIEW-AS TOGGLE-BOX
     SIZE 78.8 BY .81 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Bn_Product AT ROW 1.48 COL 5.2
     Bn_Agent AT ROW 1.48 COL 15.8
     Bn_Policy AT ROW 1.48 COL 26.2
     Bn_Persons AT ROW 1.48 COL 36.8
     browse_file-2 AT ROW 12.71 COL 20.6
     browse_file AT ROW 12.76 COL 67
     subject AT ROW 13 COL 78.8 COLON-ALIGNED NO-LABEL
     wORd_merge AT ROW 14 COL 36.4 COLON-ALIGNED NO-LABEL
     txtfile AT ROW 14.05 COL 4 NO-LABEL
     send_by AT ROW 14.81 COL 87.8 COLON-ALIGNED NO-LABEL
     LC_Status AT ROW 16.91 COL 2.8 NO-LABEL
     Btn_Cancel AT ROW 16.91 COL 84.2
     Btn_Print AT ROW 16.91 COL 104 HELP
          "Generate RepORt"
     RECT-13 AT ROW 13.1 COL 37.2
     RECT-154 AT ROW 1.33 COL 3.4
     RECT-79 AT ROW 13 COL 3.4
     RECT-80 AT ROW 14.38 COL 80.2
     "Subject" VIEW-AS TEXT
          SIZE 10.2 BY .62 AT ROW 12.19 COL 80.4
          FGCOLOR 1 FONT 6
     "Word  Merge Document" VIEW-AS TEXT
          SIZE 27 BY .62 AT ROW 12.86 COL 39.2
          FGCOLOR 1 FONT 6
     "Send by" VIEW-AS TEXT
          SIZE 8 BY .57 AT ROW 14.14 COL 81.4
          FGCOLOR 1 
     "Save file to" VIEW-AS TEXT
          SIZE 13 BY .62 AT ROW 12.71 COL 4.8
          FGCOLOR 1 FONT 6
     SPACE(103.59) SKIP(5.04)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Merge Mail".

DEFINE FRAME F-Product
     rsProduct AT ROW 2.33 COL 90.6 NO-LABEL
     rsfOR-a AT ROW 2.57 COL 3.6 NO-LABEL
     Product AT ROW 2.57 COL 23.6 COLON-ALIGNED NO-LABEL
     LC_Product AT ROW 2.57 COL 35.6 NO-LABEL
     Bt_Customize AT ROW 2.91 COL 107
     rs-uniqueprod AT ROW 3.86 COL 3.4
     rs-manypolicies AT ROW 4.76 COL 3.4
     last_pol AT ROW 7.52 COL 77.2
     rs-policy-a AT ROW 7.86 COL 3 NO-LABEL
     pol_from AT ROW 7.86 COL 42.6 COLON-ALIGNED
     pol_to AT ROW 7.86 COL 61 COLON-ALIGNED
     first_pol AT ROW 7.95 COL 77.8
     Li_Prm AT ROW 8.05 COL 100.2 COLON-ALIGNED NO-LABEL
     remain_pol AT ROW 8.29 COL 77.2
     RECT-10 AT ROW 7.19 COL 1.8
     RECT-3 AT ROW 1.86 COL 1.6
     " Product" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 1.48 COL 3
          FGCOLOR 1 FONT 6
     "Policy" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 6.76 COL 4.8
          FGCOLOR 1 FONT 6
     "Premium>=" VIEW-AS TEXT
          SIZE 12 BY .62 AT ROW 7.38 COL 102
     "$" VIEW-AS TEXT
          SIZE 1.8 BY .62 AT ROW 8.24 COL 113
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 3 ROW 3.05
         SIZE 117.4 BY 8.95.

DEFINE FRAME F-Agent
     rsAgt AT ROW 2.33 COL 90.6 NO-LABEL
     rsfOR2-a AT ROW 2.57 COL 3.6 NO-LABEL
     AgtCode AT ROW 2.57 COL 25.6 NO-LABEL
     LC_AgtCode AT ROW 2.57 COL 35.6 NO-LABEL
     Bt_Customize2 AT ROW 2.91 COL 107
     rs-stopped AT ROW 4.24 COL 7.4 NO-LABEL
     RECT-6 AT ROW 1.91 COL 1.6
     " Producer" VIEW-AS TEXT
          SIZE 11 BY .62 AT ROW 1.48 COL 3
          FGCOLOR 1 FONT 6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS THREE-D 
         AT COL 3 ROW 3.05
         SIZE 117.4 BY 8.95.

DEFINE FRAME F-Persons
     RS-persons AT ROW 1.52 COL 3.4 NO-LABEL
     month1 AT ROW 1.62 COL 72.2 COLON-ALIGNED NO-LABEL
     day1 AT ROW 1.67 COL 54 COLON-ALIGNED NO-LABEL
     day2 AT ROW 2.76 COL 54 COLON-ALIGNED NO-LABEL
     month2 AT ROW 2.76 COL 72 COLON-ALIGNED NO-LABEL
     rs-single AT ROW 4.86 COL 3.4
     rs-male AT ROW 4.86 COL 18.2
     location_pinfile AT ROW 5 COL 58.8 COLON-ALIGNED NO-LABEL
     browse-loc AT ROW 5.05 COL 35
     rs-married AT ROW 5.86 COL 3.4
     rs-female AT ROW 5.86 COL 18.2
     rs-Separated AT ROW 6.86 COL 3.4
     profession_pinfile AT ROW 7 COL 61.2 NO-LABEL
     browse-prof AT ROW 7.1 COL 35
     lc_profession AT ROW 7.57 COL 13.8 COLON-ALIGNED NO-LABEL
     lc_location AT ROW 7.76 COL 10.2 NO-LABEL
     F_location AT ROW 8.19 COL 1.4 COLON-ALIGNED NO-LABEL
     F_profession AT ROW 8.24 COL 6.8 COLON-ALIGNED NO-LABEL
     age2 AT ROW 8.81 COL 63.4 COLON-ALIGNED NO-LABEL
     age1 AT ROW 8.86 COL 48.8 COLON-ALIGNED NO-LABEL
     WO_DOb AT ROW 9 COL 78
     RECT-11 AT ROW 1.29 COL 1.6
     RECT-12 AT ROW 4.38 COL 33.2
     RECT-14 AT ROW 4.33 COL 1.8
     RECT-15 AT ROW 8.48 COL 33.2
     RECT-16 AT ROW 6.52 COL 33.2
     RECT-78 AT ROW 1.52 COL 33.2
     "and" VIEW-AS TEXT
          SIZE 4.8 BY .62 AT ROW 8.86 COL 60.4
          FGCOLOR 1 
     "Profession" VIEW-AS TEXT
          SIZE 13.6 BY .62 AT ROW 6.29 COL 35
          FGCOLOR 1 FONT 6
     "Date of Birth" VIEW-AS TEXT
          SIZE 16 BY .62 AT ROW 1.24 COL 34.2
          FGCOLOR 1 FONT 6
     "Location" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 4.14 COL 36
          FGCOLOR 1 FONT 6
     "From" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 1.95 COL 36.6
          FGCOLOR 1 
     "To" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 2.91 COL 37.2
          FGCOLOR 1 
     "Month" VIEW-AS TEXT
          SIZE 7 BY .62 AT ROW 2.86 COL 67.2
          FGCOLOR 1 
     "Day" VIEW-AS TEXT
          SIZE 5 BY .62 AT ROW 2 COL 50
          FGCOLOR 1 
     "Month" VIEW-AS TEXT
          SIZE 7 BY .62 AT ROW 1.86 COL 67
          FGCOLOR 1 
     "Day" VIEW-AS TEXT
          SIZE 5 BY .62 AT ROW 2.86 COL 50
          FGCOLOR 1 
     "Age between" VIEW-AS TEXT
          SIZE 14.4 BY .62 AT ROW 8.95 COL 34.8
          FGCOLOR 1 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 3 ROW 2.76
         SIZE 117.4 BY 9.24.

DEFINE FRAME F-Policy
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 3 ROW 3.19
         SIZE 117.4 BY 8.81.

DEFINE FRAME F-Claims
     claim_from AT ROW 2.52 COL 26.2 COLON-ALIGNED
     claim_to AT ROW 2.57 COL 59.8 COLON-ALIGNED
     first_claim AT ROW 4.19 COL 29
     first_claim-Prod AT ROW 4.19 COL 59
     settled_claim AT ROW 5.19 COL 29
     first_claim-Sys AT ROW 5.19 COL 59
     cb_months AT ROW 7.76 COL 59.6 COLON-ALIGNED NO-LABEL
     no_claims AT ROW 7.86 COL 11.2
     RECT-81 AT ROW 7.1 COL 1.8
     RECT-77 AT ROW 1.86 COL 1.6
     "Claims" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 1.57 COL 3.6
          FGCOLOR 1 FONT 6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 3 ROW 3
         SIZE 117.4 BY 9.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: BASic,Browse,DB-Fields,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* REPARENT FRAME */
ASSIGN FRAME F-Agent:FRAME = FRAME Main-Dlg:HANDLE
       FRAME F-Claims:FRAME = FRAME Main-Dlg:HANDLE
       FRAME F-Persons:FRAME = FRAME Main-Dlg:HANDLE
       FRAME F-Policy:FRAME = FRAME Main-Dlg:HANDLE
       FRAME F-Product:FRAME = FRAME Main-Dlg:HANDLE.

/* SETTINGS FOR FRAME F-Agent
   NOT-VISIBLE UNDERLINE                                                */
ASSIGN 
       FRAME F-Agent:HIDDEN           = TRUE
       FRAME F-Agent:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN AgtCode IN FRAME F-Agent
   ALIGN-L 6                                                            */
/* SETTINGS FOR BUTTON Bt_Customize2 IN FRAME F-Agent
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LC_AgtCode IN FRAME F-Agent
   NO-DISPLAY NO-ENABLE ALIGN-L 6                                       */
/* SETTINGS FOR RADIO-SET rsAgt IN FRAME F-Agent
   6                                                                    */
/* SETTINGS FOR COMBO-BOX rsfOR2-a IN FRAME F-Agent
   ALIGN-L 6                                                            */
/* SETTINGS FOR FRAME F-Claims
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME F-Claims:HIDDEN           = TRUE
       FRAME F-Claims:SENSITIVE        = FALSE.

/* SETTINGS FOR COMBO-BOX cb_months IN FRAME F-Claims
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN claim_from IN FRAME F-Claims
   6                                                                    */
/* SETTINGS FOR FILL-IN claim_to IN FRAME F-Claims
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX first_claim IN FRAME F-Claims
   6                                                                    */
/* SETTINGS FOR RECTANGLE RECT-81 IN FRAME F-Claims
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX settled_claim IN FRAME F-Claims
   6                                                                    */
/* SETTINGS FOR FRAME F-Persons
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME F-Persons:HIDDEN           = TRUE
       FRAME F-Persons:SENSITIVE        = FALSE.

/* SETTINGS FOR COMBO-BOX day1 IN FRAME F-Persons
   6                                                                    */
/* SETTINGS FOR COMBO-BOX day2 IN FRAME F-Persons
   6                                                                    */
/* SETTINGS FOR FILL-IN F_location IN FRAME F-Persons
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       F_location:HIDDEN IN FRAME F-Persons           = TRUE.

/* SETTINGS FOR FILL-IN F_profession IN FRAME F-Persons
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       F_profession:HIDDEN IN FRAME F-Persons           = TRUE.

/* SETTINGS FOR FILL-IN lc_location IN FRAME F-Persons
   NO-DISPLAY NO-ENABLE ALIGN-L 6                                       */
ASSIGN 
       lc_location:HIDDEN IN FRAME F-Persons           = TRUE.

/* SETTINGS FOR FILL-IN lc_profession IN FRAME F-Persons
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       lc_profession:HIDDEN IN FRAME F-Persons           = TRUE.

/* SETTINGS FOR FILL-IN location_pinfile IN FRAME F-Persons
   NO-ENABLE                                                            */
/* SETTINGS FOR COMBO-BOX month1 IN FRAME F-Persons
   6                                                                    */
/* SETTINGS FOR COMBO-BOX month2 IN FRAME F-Persons
   6                                                                    */
/* SETTINGS FOR FILL-IN profession_pinfile IN FRAME F-Persons
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RADIO-SET RS-persons IN FRAME F-Persons
   6                                                                    */
/* SETTINGS FOR FRAME F-Policy
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME F-Policy:HIDDEN           = TRUE
       FRAME F-Policy:SENSITIVE        = FALSE.

/* SETTINGS FOR FRAME F-Product
                                                                        */
/* SETTINGS FOR BUTTON Bt_Customize IN FRAME F-Product
   NO-ENABLE 6                                                          */
/* SETTINGS FOR TOGGLE-BOX first_pol IN FRAME F-Product
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       first_pol:HIDDEN IN FRAME F-Product           = TRUE.

/* SETTINGS FOR TOGGLE-BOX last_pol IN FRAME F-Product
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       last_pol:HIDDEN IN FRAME F-Product           = TRUE.

/* SETTINGS FOR FILL-IN LC_Product IN FRAME F-Product
   NO-DISPLAY NO-ENABLE ALIGN-L 6                                       */
/* SETTINGS FOR FILL-IN pol_from IN FRAME F-Product
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       pol_from:HIDDEN IN FRAME F-Product           = TRUE.

/* SETTINGS FOR FILL-IN pol_to IN FRAME F-Product
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       pol_to:HIDDEN IN FRAME F-Product           = TRUE.

/* SETTINGS FOR FILL-IN Product IN FRAME F-Product
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX remain_pol IN FRAME F-Product
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       remain_pol:HIDDEN IN FRAME F-Product           = TRUE.

/* SETTINGS FOR COMBO-BOX rs-policy-a IN FRAME F-Product
   ALIGN-L                                                              */
/* SETTINGS FOR COMBO-BOX rsfOR-a IN FRAME F-Product
   ALIGN-L 6                                                            */
/* SETTINGS FOR RADIO-SET rsProduct IN FRAME F-Product
   6                                                                    */
/* SETTINGS FOR DIALOG-BOX Main-Dlg
   NOT-VISIBLE 6                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Btn_Print IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR COMBO-BOX send_by IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR FILL-IN subject IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR FILL-IN txtfile IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN wORd_merge IN FRAME Main-Dlg
   NO-ENABLE 6                                                          */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Merge Mail */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Merge Mail */
DO: 
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Merge Mail */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F-Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F-Product Main-Dlg
ON GO OF FRAME F-Product
DO:
  ASSIGN First_Pol:SENSITIVE  = NO 
         Last_Pol:SENSITIVE   = NO
         Remain_Pol:SENSITIVE = NO 
         Pol_From:SENSITIVE   = NO
         Pol_To:SENSITIVE     = NO.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Persons
&Scoped-define SELF-NAME age1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL age1 Main-Dlg
ON LEAVE OF age1 IN FRAME F-Persons
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME age2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL age2 Main-Dlg
ON LEAVE OF age2 IN FRAME F-Persons
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Agent
&Scoped-define SELF-NAME AgtCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AgtCode Main-Dlg
ON ANY-KEY OF AgtCode IN FRAME F-Agent
DO:
   ASSIGN {&self-name}.  
   IF TRIM(AgtCode) <> "" THEN Run EnableRsAgt.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AgtCode Main-Dlg
ON HELP OF AgtCode IN FRAME F-Agent
DO:
&SCOPED-DEFINE DESC-FIELD        LC_AgtCode
DEF VAR LC_RETURN AS CHAR       NO-UNDO.
LC_RETURN = SELF:SCREEN-VALUE.
CASE rsfOR-2 :
    WHEN  1 THEN RUN help\Agents.w(True, INPUT-OUTPUT LC_RETURN).
    WHEN  2 THEN RUN help\codes.w ("Agent Type",false,input-output lc_return).
    WHEN  3 THEN RUN help\codes.w ("Agent Area",false,input-output lc_return).
END CASE.    
IF LC_RETURN <> "" THEN DO:
  IF "{&DESC-FIELD}" <> "" AND
      NUM-ENTRIES(LC_RETURN) > 1 THEN
         ASSIGN SELF:SCREEN-VALUE         = ENTRY(1, LC_RETURN)
               {&DESC-FIELD}:SCREEN-VALUE = ENTRY(2, LC_RETURN).
  ELSE
         ASSIGN SELF:SCREEN-VALUE = LC_RETURN.
  RUN EnableRsagt.
END.
APPLY "ENTRY" TO SELF.
&UNDEFINE DESC-FIELD

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AgtCode Main-Dlg
ON LEAVE OF AgtCode IN FRAME F-Agent
DO:
    ASSIGN {&Self-Name}.

    IF TRIM(AgtCode) <> "" THEN DO:
        CASE rsfOR-2:
            WHEN 1 THEN RUN lib\getagent.p(agtcode,FALSE,OUTPUT LC_Work).
            WHEN 2 THEN RUN lib\getfull.p ("Agent Type",AgtCode,GC_Language,FALSE,OUTPUT LC_Work).
            WHEN 3 THEN RUN lib\getfull.p ("Agent Area",AgtCode,GC_Language,FALSE,OUTPUT LC_Work).
        END CASE.    

        IF ERROR-STATUS:ERROR THEN DO:
            APPLY "help" TO SELF.
            RETURN NO-APPLY.                  
        END.
        ELSE
            ASSIGN LC_AgtCode:SCREEN-VALUE = LC_Work.
    
        RUN EnableRsagt.
    END.
    ELSE DO:
        ASSIGN LC_AgtCode:SCREEN-VALUE = "All".
        RUN EnableRsagt.
    END.

    RUN EnableRsagt.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define SELF-NAME Bn_Agent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Agent Main-Dlg
ON CHOOSE OF Bn_Agent IN FRAME Main-Dlg /* Agent */
DO:
    ASSIGN FRAME F-Agent:HIDDEN    = FALSE
           FRAME F-Claims:HIDDEN   = TRUE
           FRAME F-Persons:HIDDEN  = TRUE
           FRAME F-Product:HIDDEN  = TRUE
           FRAME F-Agent:SENSITIVE = TRUE .

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Persons
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Persons Main-Dlg
ON CHOOSE OF Bn_Persons IN FRAME Main-Dlg /* Persons */
DO:
  
    ASSIGN FRAME F-Agent:HIDDEN      = TRUE
           FRAME F-Claims:HIDDEN     = TRUE
           FRAME F-Persons:HIDDEN    = FALSE
           FRAME F-Product:HIDDEN    = TRUE
           FRAME F-Persons:SENSITIVE = TRUE .

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Policy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Policy Main-Dlg
ON CHOOSE OF Bn_Policy IN FRAME Main-Dlg /* Policy */
DO:
  
    ASSIGN FRAME F-Agent:HIDDEN     = TRUE
           FRAME F-Claims:HIDDEN    = FALSE
           FRAME F-Persons:HIDDEN   = TRUE
           FRAME F-Product:HIDDEN   = TRUE
           FRAME F-Claims:SENSITIVE = TRUE .

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Product Main-Dlg
ON CHOOSE OF Bn_Product IN FRAME Main-Dlg /* Product */
DO:
  ASSIGN FRAME F-Agent:HIDDEN      = TRUE
         FRAME F-Claims:HIDDEN     = TRUE
         FRAME F-Persons:HIDDEN    = TRUE
         FRAME F-Product:HIDDEN    = FALSE
         FRAME F-Product:SENSITIVE = TRUE.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Persons
&Scoped-define SELF-NAME browse-loc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL browse-loc Main-Dlg
ON CHOOSE OF browse-loc IN FRAME F-Persons /* Choose Locations file */
DO : 

 DEF VAR sourcefilename AS CHAR NO-UNDO. 
 DEF VAR LI_I           AS INT  NO-UNDO INIT 1.
 DEF VAR OKpressed      AS LOG INIT TRUE. 

 SYSTEM-DIALOG GET-FILE sourcefilename 
                  TITLE  "Choose File containing Pins fOR chosen locations ." 
                  FILTERS "Persons Files"  "*.pin" 
                  initial-filter li_i
                  MUST-EXIST 
                  USE-FILENAME 
                  UPDATE OKpressed. 
 
  IF OKpressed = FALSE THEN   .
  ELSE ASSIGN location_pinfile              = sourcefilename 
              location_pinfile:SCREEN-VALUE = sourcefilename .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME browse-prof
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL browse-prof Main-Dlg
ON CHOOSE OF browse-prof IN FRAME F-Persons /* Choose Professions file */
DO : 
 DEF VAR sourcefilename AS CHAR NO-UNDO. 
 DEF VAR LI_i           AS INT  NO-UNDO INIT 1 .
 DEF VAR OKpressed      AS LOG  INIT TRUE. 

 SYSTEM-DIALOG GET-FILE sourcefilename 
                  TITLE  "Choose File containing Pins fOR chosend locations and professions" 
                  FILTERS "Persons Files"  "*.pin" 
                  initial-filter li_i
                  MUST-EXIST 
                  USE-FILENAME 
                  UPDATE OKpressed. 
 
  IF OKpressed = FALSE THEN   .
  ELSE ASSIGN Profession_pinfile              = sourcefilename 
              Profession_pinfile:SCREEN-VALUE = sourcefilename .
         
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define SELF-NAME browse_file
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL browse_file Main-Dlg
ON CHOOSE OF browse_file IN FRAME Main-Dlg /* ... */
DO: 

 DEF VAR sourcefilename AS CHAR NO-UNDO. 
 DEF VAR LI_i           AS INT  NO-UNDO  INIT 1.
 DEF VAR OKpressed      AS LOG  INIT TRUE. 

  SYSTEM-DIALOG GET-FILE sourcefilename 
          TITLE  "Choose WORd DOcument to Merge" 
          FILTERS "WORld Files"  "*.DOc" , "All Files (*.*)" "*.*"
        initial-filter li_i
          MUST-EXIST 
          USE-FILENAME 
          UPDATE OKpressed. 

  IF OKpressed = FALSE THEN   .
  ELSE ASSIGN WORD_MERGE              = sourcefilename 
              WORD_MERGE:SCREEN-VALUE = sourcefilename .
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME browse_file-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL browse_file-2 Main-Dlg
ON CHOOSE OF browse_file-2 IN FRAME Main-Dlg /* ... */
DO: 
 DEF VAR sourcefilename AS CHAR NO-UNDO. 
 DEF VAR LI_i           AS INT  NO-UNDO INIT 1.
 DEF VAR OKpressed      AS LOG INIT TRUE. 

  SYSTEM-DIALOG GET-FILE sourcefilename 
          TITLE  "Choose WORd DOcument to send infORmation to" 
          FILTERS "Text Files"  "*.txt" , "All Files (*.*)" "*.*"
        initial-filter li_i
          
          USE-FILENAME 
          UPDATE OKpressed. 

  IF OKpressed = FALSE THEN   .
  ELSE ASSIGN txtfile              = sourcefilename 
              txtfile:SCREEN-VALUE = sourcefilename .
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
  DEF VAR ll_wORk AS log NO-UNDO.
  
   IF SELF:LABEL = "Stop" THEN DO:
    /*    ASSIGN LL_WORk = no.
        MESSAGE "RepORt is being Generated" SKIP(1)
                "You wish to Stop Printing?" SKIP(1)
           VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          UPDATE LL_WORk.
        IF NOT LL_WORK THEN RETURN NO-APPLY.
        ASSIGN LL_Stopped = yes.
        RETURN NO-APPLY.*/
      LL_Halted = yes.      
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Proceed >>> */
DO :
    
DEF VAR LC_DOcName      AS  CHAR  NO-UNDO.
DEF VAR LC_DataFIleName AS  CHAR  NO-UNDO.
DEF VAR LC_WORdCaption  AS  CHAR  NO-UNDO.
DEF VAR LC_SUBJECT      AS  CHAR  NO-UNDO.

IF Word_Merge = "" THEN DO:
    MESSAGE "Please specify the word Document ".
    APPLY "Entry" TO Word_Merge.
    RETURN NO-APPLY.
END.
IF txtfile = "" THEN DO:
    MESSAGE "Please specify the text file to send the information to".
    APPLY "Entry" TO txtfile.
    RETURN NO-APPLY.
END. 
FOR EACH T-PERSONS :
    DELETE T-PERSONS .
END.  
FOR EACH JOIN-TEMP WHERE JOIN-TEMP.Station_No = integer(GC_Station) :
    DELETE join-temp .
END.  
FOR EACH EXCL-TEMP WHERE EXCL-TEMP.Station_No = integer(GC_Station) :
    DELETE EXCL-temp.
END. 
ASSIGN Btn_Cancel:LABEL = "Stop"
       LC_Status:SCREEN-VALUE = "Proceeding........."
       LL_Halted = no.

RUN SetProgressBar (0).         /* Reset Progress Bar */   

RUN Generate.


RUN SETALLCLEAR.

RUN Initialisation.

ASSIGN chWord = ? .
FIND FIRST T-Persons NO-LOCK NO-ERROR.
IF NOT AVAIL T-Persons  THEN DO:
    MESSAGE "Your Query didn't return any values."
        VIEW-AS ALERT-BOX INFORMATION.
END.
ELSE DO:
    ASSIGN  LC_DocName      = Word_Merge
            LC_DataFileName = TxtFile
            LC_WordCaption  = "Merge Mail"
            LC_Subject      = SUBJECT
            cDocument       = LC_DocName
            cOrgDocument   =  LC_DocName
            cDataFile      =  LC_DataFileName 
            cMailMergeFile =  /*lc_Docname  /* "c:\myDOcuments\mergemail1.DOc"*/*/ "C:\IMS\Mail@" + REPLACE(STRING(TODAY),"/","") + ".doc"
            cHeaderFile    = /*"s:\progdev\sna\ims28\insur\repORts\mail.DOc"*/ "insur\repORts\mail.DOc"
            cHeaderFields  = "Title,FirstName,lAStname,fathername,Name,address,Location,fax\mail,Companyname,Attention,Pin,Product,Policy_no,Agent"
            CMAILSUBJECT   = (IF send_by = "Mail" OR send_by = "Only Mail" THEN " " else  LC_SUBJECT)
            cMailDestination = 0 . /*(IF send_by = "Mail" OR send_by = "Only Mail" THEN 0 else  2).*/

    RUN MSWORd(cDOcument, /* Main DOcument */
               cHeaderFile,       /* File to use fOR Header DOcument */
               cHeaderFields,     /* Fields In this Header DOcument */
               cDataFile,         /* File that holds all the data */
               cMailMergeFile,    /* File to hold new mail merge DOcument */
               LC_WORdCaption,
               cmailsubject,
               cMailDestination).


    IF LL_Halted THEN
        ASSIGN LC_Status:SCREEN-VALUE = "Cancelled on your Request!"
               LC_WORk = "** Started and Cancelled  " .
    ELSE
        ASSIGN LC_Status:SCREEN-VALUE = " File Successfully Generated ."
               LC_WORk = "".
END.

ASSIGN Btn_Cancel:LABEL = "Close"
       /*Btn_Print:SENSITIVE  = NO*/ .
RUN SysLog IN DQ-LIB1 (LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Product
&Scoped-define SELF-NAME Bt_Customize
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bt_Customize Main-Dlg
ON CHOOSE OF Bt_Customize IN FRAME F-Product /* >> */
DO:
  DEF VAR LC_Input AS CHAR NO-UNDO.
  
  ASSIGN LC_Input = ENTRY(rsfOR, "PR,BR,AC", ",")
         LC_Program = GetProgram({&PATH_NAME} + "R-JoinExcl.w", GL_Develop).
  
  RUN VALUE(LC_Program) (INPUT LC_Input).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Agent
&Scoped-define SELF-NAME Bt_Customize2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bt_Customize2 Main-Dlg
ON CHOOSE OF Bt_Customize2 IN FRAME F-Agent /* >> */
DO:
    DEF VAR LC_Input AS CHAR NO-UNDO.
    
    RUN CreateAgentBloc.
    ASSIGN LC_Input = ENTRY(rsfOR-2,"AG,AT,AA",",")
           LC_Program = GetProgram({&PATH_NAME} + "R-JoinExcl.w", GL_Develop).

    RUN VALUE(LC_Program) (INPUT LC_Input).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Claims
&Scoped-define SELF-NAME cb_months
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cb_months Main-Dlg
ON VALUE-CHANGED OF cb_months IN FRAME F-Claims
DO:
  ASSIGN {&Self-Name}.
  CASE Cb_Months:
      WHEN "3 months"  THEN li_months = 3.
      WHEN "6 months"  THEN li_months = 6.
      WHEN "9 months"  THEN li_months = 9.
      WHEN "12 months" THEN li_months = 12.
      WHEN "18 months" THEN li_months = 18.
      WHEN "2 years"   THEN li_months = 24.
      WHEN "3 years"   THEN li_months = 36.
END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME claim_from
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL claim_from Main-Dlg
ON LEAVE OF claim_from IN FRAME F-Claims /* Declared Between */
DO:
    ASSIGN {&SELF-NAME}.

    IF Claim_From = ?   THEN DO:
        ASSIGN Claim_From:SCREEN-VALUE = "".
        RETURN "".
    END.

    IF Claim_FROM > TODAY /*OR claim_FROM < TODAY - 3600*/ THEN DO:
        MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL claim_from Main-Dlg
ON RETURN OF claim_from IN FRAME F-Claims /* Declared Between */
DO:
  
  IF claim_FROM > TODAY OR claim_FROM < TODAY - 3600 THEN DO:
     MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME claim_to
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL claim_to Main-Dlg
ON LEAVE OF claim_to IN FRAME F-Claims /* And */
DO:
  ASSIGN {&SELF-NAME}.
   
  IF Claim_To = ?   THEN DO:
      ASSIGN Claim_To:SCREEN-VALUE = "".
      RETURN "".
  END.

  IF /*claim_TO > TODAY OR*/ Claim_To < Claim_From THEN DO:
      MESSAGE "Please enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL claim_to Main-Dlg
ON RETURN OF claim_to IN FRAME F-Claims /* And */
DO:
    
  IF claim_TO > TODAY OR claim_TO < claim_FROM THEN DO:
     MESSAGE "Please enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Persons
&Scoped-define SELF-NAME day1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL day1 Main-Dlg
ON ENTRY OF day1 IN FRAME F-Persons
DO:
   DEF VAR i AS integer NO-UNDO.
   DEF VAR j AS char NO-UNDO.
   DEF VAR Lc_jour AS char    NO-UNDO INIT "".
   
   DO i = 1 to 31 :
     lc_jour = lc_jour + string(i) + ",". 
   end. 
   ASsign   day1:list-items   = SUBSTR(Lc_jour,1)
            Day1:screen-value = Day1:Entry (1).
             
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL day1 Main-Dlg
ON VALUE-CHANGED OF day1 IN FRAME F-Persons
DO:
    ASSIGN {&Self-Name}.
    RUN PeriodCalculate.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME day2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL day2 Main-Dlg
ON ENTRY OF day2 IN FRAME F-Persons
DO:
   DEF VAR i AS integer NO-UNDO.
   DEF VAR j AS char NO-UNDO.
   DEF VAR Lc_jour AS char    NO-UNDO INIT "".

 /*  IF integer(CmbYear1:screen-value) = year(today) AND month(today) > 1 THEN DO:

      DO li_mois = 1 to month(today) - 1:
         lc_mois = lc_mois + "," + entry(li_mois, 
                   "January,February,March,April,May,June,July,August,September,October,November,December",
                   ",").
      end.
   end.   
   else  */ 
   DO i = 1 to 31 :
     lc_jour = lc_jour + string(i) + ",". 
   end. 
    ASsign   Day2:list-items   = SUBSTR(Lc_jour,1)
             Day2:screen-value = Day2:Entry (1).
             
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL day2 Main-Dlg
ON VALUE-CHANGED OF day2 IN FRAME F-Persons
DO:
    ASSIGN {&Self-Name}.
    RUN PeriodCalculate.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Claims
&Scoped-define SELF-NAME first_claim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL first_claim Main-Dlg
ON VALUE-CHANGED OF first_claim IN FRAME F-Claims /* First Claim of Policy */
DO:
  IF First_Claim:CHECKED THEN
      HIDE  FIRST_Claim-prod FIRST_claim-sys.
  ELSE
      ASSIGN FIRST_claim-prod:VISIBLE = TRUE
             FIRST_claim-sys:VISIBLE  = TRUE .   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME first_claim-Prod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL first_claim-Prod Main-Dlg
ON VALUE-CHANGED OF first_claim-Prod IN FRAME F-Claims /* First Claim of Product */
DO:
  IF first_claim-Prod:CHECKED THEN
      HIDE  first_Claim first_claim-sys.
  ELSE
      ASSIGN FIRST_Claim:VISIBLE     = TRUE
             First_claim-sys:VISIBLE = TRUE.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME first_claim-Sys
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL first_claim-Sys Main-Dlg
ON VALUE-CHANGED OF first_claim-Sys IN FRAME F-Claims /* First Claim */
DO:
IF first_claim-sys:checked THEN
    HIDE  FIRST_Claim First_claim-Prod.
ELSE
    ASSIGN First_claim:VISIBLE      =  TRUE
           First_claim-Prod:VISIBLE =  TRUE.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Persons
&Scoped-define SELF-NAME F_location
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_location Main-Dlg
ON HELP OF F_location IN FRAME F-Persons
DO:
        
  DEF VAR LC_RETURN AS CHAR       NO-UNDO.
  ASSIGN LC_RETURN = SELF:SCREEN-VALUE.
    run help\LOCation.w (TRUE," ",input-output lc_return).
    
  IF LC_RETURN <> "" THEN 
      ASSIGN SELF:SCREEN-VALUE            = entry(1,LC_RETURN)
                 LC_LOCATION:SCREEN-VALUE = entry(2,LC_RETURN).
                 
  ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.
     

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_location Main-Dlg
ON LEAVE OF F_location IN FRAME F-Persons
DO:
   ASSIGN {&SELF-NAME}.
   RUN lib\GetLoc.p ({&SELF-NAME}, YES, OUTPUT LC_WORK).
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO {&SELF-NAME}.
      RETURN NO-APPLY.
   END.
   FIND LOCATION WHERE LOCATION.Loc_Code = F_location NO-LOCK NO-ERROR.
   IF NOT AVAILABLE LOCATION THEN DO:
      APPLY "HELP" TO {&SELF-NAME}.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_Location = LC_WORK.
         
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_profession
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_profession Main-Dlg
ON HELP OF F_profession IN FRAME F-Persons
DO:
        
  DEF VAR LC_RETURN AS CHAR       NO-UNDO.
  ASSIGN LC_RETURN = SELF:SCREEN-VALUE.
    run help\profess.w (TRUE,INPUT-OUTPUT lc_return).
    
  IF LC_RETURN <> "" THEN 
      ASSIGN SELF:SCREEN-VALUE            = entry(1,LC_RETURN)
                 LC_profession:SCREEN-VALUE = entry(2,LC_RETURN).
                 
  ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.
     

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_profession Main-Dlg
ON LEAVE OF F_profession IN FRAME F-Persons
DO:
   ASSIGN {&SELF-NAME}.
   RUN lib\GetProf.p ({&SELF-NAME}, no, OUTPUT LC_WORK).
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO {&SELF-NAME}.
      RETURN NO-APPLY.
   END.
   FIND Profession WHERE Profession.Prof_Code = INT(F_Profession)  NO-LOCK NO-ERROR.
   IF NOT AVAIL Profession THEN DO:
       APPLY "HELP" TO {&SELF-NAME}.
       RETURN NO-APPLY.
   END.
   ASSIGN LC_Profession:SCREEN-VALUE = ENTRY(1,LC_WORK).
         
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Product
&Scoped-define SELF-NAME last_pol
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL last_pol Main-Dlg
ON VALUE-CHANGED OF last_pol IN FRAME F-Product /* If Last Policy */
DO:
  IF Last_Pol:CHECKED = YES THEN 
      HIDE remain_pol.
  ELSE
      Remain_pol:VISIBLE = YES.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_Prm
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_Prm Main-Dlg
ON LEAVE OF Li_Prm IN FRAME F-Product
DO:
  ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Persons
&Scoped-define SELF-NAME month1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL month1 Main-Dlg
ON ENTRY OF month1 IN FRAME F-Persons
DO:
   DEF VAR li_mois AS integer NO-UNDO.
   DEF VAR Lc_mois AS char    NO-UNDO INIT "".

   /*IF integer(CmbYear1:screen-value) = year(today) AND month(today) > 1 THEN DO:

      DO li_mois = 1 to month(today) - 1:
         lc_mois = lc_mois + "," + entry(li_mois, 
                   "January,February,March,April,May,June,July,August,September,October,November,December",
                   ",").
      end.
   end.   
   else */  
      lc_mois = " January,February,March,April,May,June,July,August,September,October,November,December".
    
    ASsign   Month1:list-items   = SUBSTR(Lc_Mois,2)
             Month1:screen-value = Month1:Entry (1).
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL month1 Main-Dlg
ON VALUE-CHANGED OF month1 IN FRAME F-Persons
DO:
    ASSIGN {&Self-Name}.
    RUN PeriodCalculate.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME month2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL month2 Main-Dlg
ON ENTRY OF month2 IN FRAME F-Persons
DO:
   DEF VAR li_mois AS integer NO-UNDO.
   DEF VAR Lc_mois AS char    NO-UNDO INIT "".

   /*IF integer(CmbYear1:screen-value) = year(today) AND month(today) > 1 THEN DO:

      DO li_mois = 1 to month(today) - 1:
         lc_mois = lc_mois + "," + entry(li_mois, 
                   "January,February,March,April,May,June,July,August,September,October,November,December",
                   ",").
      end.
   end.   
   else */  
      lc_mois = " January,February,March,April,May,June,July,August,September,October,November,December".
    
    ASsign   Month2:list-items   = SUBSTR(Lc_Mois,2)
             Month2:screen-value = Month2:Entry (1).
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL month2 Main-Dlg
ON VALUE-CHANGED OF month2 IN FRAME F-Persons
DO:
    ASSIGN {&Self-Name}.
    RUN PeriodCalculate.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Claims
&Scoped-define SELF-NAME no_claims
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL no_claims Main-Dlg
ON VALUE-CHANGED OF no_claims IN FRAME F-Claims /* Clients with  no claims declared since */
DO:
  IF NO_claims:CHECKED  THEN 
      ASSIGN CB_Months:SENSITIVE        = TRUE
             FIRST_Claim:SENSITIVE      = FALSE
             FIRST_claim-prod:SENSITIVE = FALSE
             FIRST_claim-sys:SENSITIVE  = FALSE
             settled_claim:SENSITIVE    = FALSE
             claim_from:SENSITIVE       = FALSE
             claim_to:SENSITIVE         = FALSE
             FIRST_claim:CHECKED        = FALSE
             FIRST_Claim-prod:CHECKED   = FALSE
             FIRST_claim-sys:CHECKED    = FALSE
             settled_Claim:CHECKED      = FALSE
             claim_from                 = ?
             claim_to                   = ?
             claim_from:SCREEN-VALUE    = ""
             claim_to:SCREEN-VALUE      = "".
  
  ELSE ASSIGN cb_months:SENSITIVE        = FALSE
              FIRST_Claim:SENSITIVE      = TRUE
              FIRST_claim-prod:SENSITIVE = TRUE
              FIRST_claim-sys:SENSITIVE  = TRUE
              settled_claim:SENSITIVE    = TRUE
              claim_from:SENSITIVE       = TRUE
              claim_to:SENSITIVE         = TRUE
              li_months                  = 0.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Product
&Scoped-define SELF-NAME pol_from
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL pol_from Main-Dlg
ON LEAVE OF pol_from IN FRAME F-Product /* Issued Between */
DO:
  ASSIGN {&SELF-NAME}.
  
  IF Pol_From = ?   THEN DO:
      ASSIGN Pol_From:SCREEN-VALUE = "".
      RETURN "".
  END.
  IF POL_FROM > TODAY /*OR pol_FROM < TODAY - 3600*/ THEN DO:
     MESSAGE "PleASe enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL pol_from Main-Dlg
ON RETURN OF pol_from IN FRAME F-Product /* Issued Between */
DO:
  IF pol_FROM > TODAY OR pol_FROM < TODAY - 3600 THEN DO:
     MESSAGE "PleASe enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME pol_to
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL pol_to Main-Dlg
ON LEAVE OF pol_to IN FRAME F-Product /* and */
DO:
ASSIGN {&SELF-NAME}.
   
  IF Pol_To = ?   THEN DO:
      ASSIGN Pol_To:SCREEN-VALUE = "".
      RETURN "".
  END.

  IF  pol_TO < pol_FROM THEN DO:
     MESSAGE "PleASe enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

  IF (rs-policy = "R" OR rs-policy = "X") AND Pol_To > TODAY THEN DO:
      MESSAGE "The End Date is greater than today!" VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
  END.

 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL pol_to Main-Dlg
ON RETURN OF pol_to IN FRAME F-Product /* and */
DO:
  ASSIGN {&SELF-NAME}.
   
  IF pol_TO > TODAY OR pol_TO < pol_FROM THEN DO:
     MESSAGE "PleASe enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Product Main-Dlg
ON ANY-KEY OF Product IN FRAME F-Product
DO:
ASsign {&self-name}.    
IF trim(product:screen-value) <> "" THEN run EnableRsProduct.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Product Main-Dlg
ON HELP OF Product IN FRAME F-Product
DO:
&SCOPED-DEFINE DESC-FIELD        LC_Product
DEF VAR LC_RETURN AS CHAR       NO-UNDO.
LC_RETURN = SELF:SCREEN-VALUE.
cASe rsfOR:
    when 1 THEN RUN help\Product.w(True, INPUT-OUTPUT LC_RETURN).
    when 2 THEN RUN help\Br_code.w(True, INPUT-OUTPUT LC_RETURN).
    when 3 THEN RUN help\Accdest.w(True, INPUT-OUTPUT LC_RETURN).
end.
    
IF  "{&DESC-FIELD}" <> "" and LC_RETURN <> "" THEN DO:
    IF NUM-ENTRIES(LC_RETURN) > 1 THEN
        ASSIGN SELF:SCREEN-VALUE = ENTRY(1, LC_RETURN)
              {&Desc-Field}:SCREEN-VALUE = ENTRY(2, LC_RETURN).
    ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.
    RUN ENableRsProduct.
END.
APPLY "ENTRY" TO SELF.
&UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Product Main-Dlg
ON LEAVE OF Product IN FRAME F-Product
DO:
ASSIGN {&Self-Name}.

IF TRIM(Product) <> "" THEN DO:

    /*IF rsfor = 1 THEN
        ASSIGN rs-ManyPolicies:SENSITIVE = TRUE    /*celine*/
              rs-uniqueprod:SENSITIVE   = TRUE /*Dory*/ */

    CASE rsFor:
        WHEN 1 THEN RUN lib\GetProd.p(Product,FALSE,OUTPUT LC_Work).
        WHEN 2 THEN RUN lib\GetBrnch.p(Product,FALSE,OUTPUT LC_Work).
        WHEN 3 THEN RUN lib\GetAdest.p(Product,FALSE,OUTPUT LC_Work).
    END CASE.

    IF ERROR-STATUS:ERROR THEN DO:
        APPLY "help" TO SELF.
        RETURN NO-APPLY.
    END.
    ELSE DO: 
        ASSIGN LC_Product:SCREEN-VALUE = LC_Work.
        RUN EnableRSProduct.
    END.   
END.
ELSE DO: 
    ASSIGN LC_Product:SCREEN-VALUE = "All".
    /* ASSIGN rs-ManyPolicies:SENSITIVE = FALSE  /*celine*/
             rs-uniqueprod:SENSITIVE   = FALSE . /*Dory*/ */
    RUN EnableRSProduct.  
END.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME remain_pol
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL remain_pol Main-Dlg
ON VALUE-CHANGED OF remain_pol IN FRAME F-Product /* Remaining one Policy */
DO  :
  IF remain_pol:checked = yes THEN 
    lASt_pol:visible = false.
  else
     lASt_pol:visible = true.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Persons
&Scoped-define SELF-NAME rs-female
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rs-female Main-Dlg
ON VALUE-CHANGED OF rs-female IN FRAME F-Persons /* Female */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rs-male
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rs-male Main-Dlg
ON VALUE-CHANGED OF rs-male IN FRAME F-Persons /* Male */
DO :
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Product
&Scoped-define SELF-NAME rs-manypolicies
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rs-manypolicies Main-Dlg
ON VALUE-CHANGED OF rs-manypolicies IN FRAME F-Product /* Count number of In Force Policies for each Policy Holder */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Persons
&Scoped-define SELF-NAME rs-married
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rs-married Main-Dlg
ON VALUE-CHANGED OF rs-married IN FRAME F-Persons /* Married */
DO:
  ASSIGN {&SELF-NAME}.
  IF RS-MARRIED:CHECKED THEN LC_MARRIED = "2".
  ELSE LC_MARRIED = "".

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RS-persons
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RS-persons Main-Dlg
ON VALUE-CHANGED OF RS-persons IN FRAME F-Persons
DO:
  ASSIGN {&SELF-NAME}.
  run updatepersons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Product
&Scoped-define SELF-NAME rs-policy-a
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rs-policy-a Main-Dlg
ON VALUE-CHANGED OF rs-policy-a IN FRAME F-Product
DO :
    ASSIGN {&Self-Name}. 
    CASE rs-policy-a:
        WHEN "New"         THEN rs-policy = "N".
        WHEN "In Force"    THEN rs-policy = "I".
        WHEN "Cancelled"   THEN rs-policy = "C".
        WHEN "Expired"     THEN rs-policy = "X". /*celine*/
        WHEN "Not Renewed" THEN rs-policy = "R". /*celine*/
        WHEN "All"         THEN rs-policy = "*".
    END CASE.
    RUN updatepolicy.
    ASSIGN Pol_From = ?
           Pol_To   = ? 
           Pol_From:SCREEN-VALUE = ""
           Pol_To:SCREEN-VALUE   = "" .
    IF (RS-POLICY = "C" OR RS-POLICY = "X" OR RS-POLICY = "R") THEN DO WITH FRAME F-CLAIMS. 
         ASSIGN CLAIM_FROM:SENSITIVE        = NO 
                CLAIM_TO:SENSITIVE          = NO
                SETTLED_CLAIM:SENSITIVE     = NO
                FIRST_CLAIM:SENSITIVE       = NO 
                FIRST_CLAIM-prod:SENSITIVE  = NO 
                FIRST_CLAIM-sys:SENSITIVE   = NO .
    END.
    ELSE DO WITH FRAME F-CLAIMS.  
        ASSIGN CLAIM_FROM:SENSITIVE        = yes 
               CLAIM_TO:SENSITIVE          = yes
               SETTLED_CLAIM:SENSITIVE     = yes
               FIRST_CLAIM:SENSITIVE       = YES
               FIRST_CLAIM-Prod:SENSITIVE  = YES
               FIRST_CLAIM-Sys:SENSITIVE   = YES.
    END.
    DO WITH FRAME F-Product:
        IF rs-policy = "I" OR rs-policy = "*" THEN DO:
            HIDE pol_from pol_to first_pol lASt_pol remain_pol.
        END.
        ELSE IF rs-policy = "N" THEN DO:
                 hide lASt_pol remain_pol.
                 ASSIGN  first_pol:hidden = false
                         pol_from:sensitive = true
                         pol_to:SENSITIVE   = true
                         pol_from:LABEL     = "Issued Between".
                         ENABLE pol_from pol_to    .
            END.
            ELSE IF rs-policy = "X" THEN DO:
                HIDE lASt_pol remain_pol FIRST_pol.
                ASSIGN Pol_From:SENSITIVE = TRUE
                       Pol_To:SENSITIVE   = TRUE
                       Pol_From:LABEL     = "Expired Between".
                       ENABLE Pol_From Pol_To .
            END.
            ELSE IF rs-policy = "R" THEN DO:
                HIDE Last_Pol Remain_Pol First_Pol.
                ASSIGN Pol_From:SENSITIVE = TRUE
                       Pol_To:SENSITIVE   = TRUE
                       Pol_From:LABEL     = "Between".
                       ENABLE Pol_From Pol_To .
            END.
            ELSE DO:
                 HIDE first_pol.
                 ASSIGN lASt_pol:hidden    = FALSE
                        remain_pol:hidden  = false
                        pol_from:sensitive = true
                        pol_to:SENSITIVE   = true
                        pol_from:LABEL     = "Cancelled Between".
                        ENABLE pol_from pol_to    .

            END.
    END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Persons
&Scoped-define SELF-NAME rs-Separated
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rs-Separated Main-Dlg
ON VALUE-CHANGED OF rs-Separated IN FRAME F-Persons /* Separated */
DO:
  ASSIGN {&SELF-NAME}.
  IF RS-SEPARATED:CHECKED THEN LC_SEPARATED = "5".
  ELSE LC_SEPARATED = "".

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rs-single
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rs-single Main-Dlg
ON VALUE-CHANGED OF rs-single IN FRAME F-Persons /* Single */
DO:
    ASSIGN {&SELF-NAME}.
    IF RS-SINGLE:CHECKED THEN LC_SINGLE = "1".
    ELSE LC_SINGLE = "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Agent
&Scoped-define SELF-NAME rs-stopped
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rs-stopped Main-Dlg
ON VALUE-CHANGED OF rs-stopped IN FRAME F-Agent
DO:
  ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Product
&Scoped-define SELF-NAME rs-uniqueprod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rs-uniqueprod Main-Dlg
ON VALUE-CHANGED OF rs-uniqueprod IN FRAME F-Product /* Extract Policy Holders Who do not  have other Products */
DO:
  ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Agent
&Scoped-define SELF-NAME rsAgt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsAgt Main-Dlg
ON VALUE-CHANGED OF rsAgt IN FRAME F-Agent
DO:
  ASSIGN {&self-name}.
  bt_Customize2:sensitive = (integer(rsagt) = 2).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Product
&Scoped-define SELF-NAME rsfOR-a
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsfOR-a Main-Dlg
ON VALUE-CHANGED OF rsfOR-a IN FRAME F-Product
DO:
ASSIGN {&Self-Name} .

/* rs-manypolicies:SENSITIVE = FALSE*/ /*celine*/
/*rs-uniqueprod:SENSITIVE   = FALSE*/ /*Dory*/

CASE rsfOR-a:
    WHEN  "Product"         THEN rsfOR = 1.
    WHEN  "Branch"          THEN rsfOR = 2.
    WHEN  "Acc.Destination" THEN rsfOR = 3.
END CASE.

ASSIGN LC_Product                  = "All"
       Product                     = ""
       LC_Product:SCREEN-VALUE     = "All"
       Product:SCREEN-VALUE        = "".
RUN enablersproduct.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Agent
&Scoped-define SELF-NAME rsfOR2-a
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsfOR2-a Main-Dlg
ON VALUE-CHANGED OF rsfOR2-a IN FRAME F-Agent
DO:
ASsign {&self-name}. 
cASe rsfOR2-a :
    when "Agent"       THEN rsfOR-2 = 1.
    when "Agent Type"  THEN rsfOR-2 = 2.
    when "Agent Area " THEN rsfOR-2 = 3.
end cASe.
ASsign lc_agtcode               = "All"
       agtcode                  = ""
       lc_agtcode:screen-value  = "All"
       agtcode:screen-value     = "".
run EnableRsAgt.            

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Product
&Scoped-define SELF-NAME rsProduct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsProduct Main-Dlg
ON VALUE-CHANGED OF rsProduct IN FRAME F-Product
DO:
  ASSIGN {&SELF-NAME}
         Bt_Customize:SENSITIVE = (RsPRODUCT = 2).
  RUN Customize.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Claims
&Scoped-define SELF-NAME settled_claim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL settled_claim Main-Dlg
ON VALUE-CHANGED OF settled_claim IN FRAME F-Claims /* Settled Claim */
DO:
  /* IF settled_claim:checked THEN
    hide first_claim FIRST_claim-Prod FIRST_claim-sys.
  else 
     ASSIGN first_claim:visible      =  true
            first_claim-Prod:visible =  true
            First_claim-Sys:visible  =  true.   
*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define SELF-NAME subject
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL subject Main-Dlg
ON LEAVE OF subject IN FRAME Main-Dlg
DO:
    ASsign {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME wORd_merge
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL wORd_merge Main-Dlg
ON LEAVE OF wORd_merge IN FRAME Main-Dlg
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Persons
&Scoped-define SELF-NAME WO_DOb
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL WO_DOb Main-Dlg
ON VALUE-CHANGED OF WO_DOb IN FRAME F-Persons /* Include Persons w/o DOB? */
DO:
  ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME Main-Dlg
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
/*ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI.*/
ON CLOSE OF THIS-PROCEDURE DO:
    /*
    RUN disable_UI.
    &IF DEFINED(UIB_is_Running) EQ 0 &THEN
        RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
        IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
        ELSE RETURN.
    &ENDIF
    */
END.


/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */



MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
      
   DELETE FROM PRDREP where PRDREP.Station_No = integer(GC_Station).
   
   FOR EACH JOIN-TEMP WHERE JOIN-TEMP.Station_No = integer(GC_Station) :
     DELETE join-temp .
   END.  

   FOR EACH EXCL-TEMP WHERE EXCL-TEMP.Station_No = integer(GC_Station) :
     DELETE EXCL-temp.
   END. 
         
   Run initialisation.
   
    ASsign lc_product:screen-value = "All"
           LC_AgtCode:screen-value = "All".
           
     
   RUN enable_UI.
   /*CtrlFrame:MOVE-TO-BOTTOM().
   ASSIGN pv_hFrame = FRAME F-Product:HANDLE.*/
   /*WAIT-FOR GO OF FRAME {&FRAME-NAME}.*/
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
   /*
   IF NOT THIS-PROCEDURE:PERSISTENT THEN
     WAIT-FOR CLOSE OF THIS-PROCEDURE.
     */
END.
RUN disable_UI.
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
    IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
    ELSE RETURN.
&ENDIF

{incl\WORdmail2.i}
/*RUN disable_UI.*/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE agtall_pol Main-Dlg 
PROCEDURE agtall_pol :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
    FOR EACH PRDREP  WHERE PRDREP.Station_No = INT(GC_STATION)
                       AND PRDREP.Type       = "PR"  
                       AND PRDREP.Code2      = "XXX"   NO-LOCK,  
        EACH POLCOM  WHERE POLCOM.PRODUCT    = PRDREP.CODE1 
                       AND POLCOM.REC_TYPE   = "1" 
                       AND POLCOM.Issued    >= LC_From
                       AND POLCOM.Issued    <= LC_To  NO-LOCK,   
        EACH AGENTS  WHERE AGENTS.AGT_CODE  = POLCOM.AGT_CODE
                       AND (LL_AGTSTATUS = FALSE OR AGENTS.AGT_STATUS = NO) NO-LOCK,
        EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN 
                       AND LOOKUP(Persons.Gender ,LC_List ) > 0 NO-LOCK:
              
          /* removed on the 26th of April 2004
          EACH ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN 
                         and ADDRESS.Adr_Seq     = PERSONS.Col_Adr no-lock,
          each location where location.loc_code = address.loc_code and
                            (f_location = "" OR f_location = ADDRESS.Loc_Code) no-lock: */
         
         IF LI_Prm <> 0  THEN DO:
             RUN CHECK_Prm(Polcom.Issued,Polcom.Cur_Code,Polcom.Total_Premium).
             IF INT(RETURN-VALUE) < LI_Prm  THEN NEXT.
         END.
            
         RUN CHECK_PERSONS(BUFFER PERSONS).
         IF RETURN-VALUE <> "" THEN NEXT.
            
         IF LL_CHECKUNIQUEPROD THEN DO:   /*CHECK BOX TO BE ADDED*/
             RUN CheckUniqueProd(INPUT PERSONS.PIN,INPUT POLCOM.PRODUCT,INPUT POLCOM.POL_SERNO).
             IF LC_RETURN = "Y" THEN NEXT.
         END.
    
         IF POLCOM.STATUS_CODE <> "C" THEN          
             RUN AV_AGT_CLAIM.
         ELSE
             RUN Personss(POLCOM.PIN,POLCOM.PRODUCT,POLCOM.POLICY_NO,POLCOM.AGT_CODE).   
            
        RUN SETPROGRESSBAR(1).                                    
    END. /*FOR EACH*/
END. /*DO*/    
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE agtnew_pol Main-Dlg 
PROCEDURE agtnew_pol :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-POLCOM FOR POLCOM.
DO WITH FRAME F-Product:
    FOR EACH PRDREP  WHERE PRDREP.Station_No = INTEGER(GC_STATION)
                       AND PRDREP.Type = "PR" 
                       AND PRDREP.Code2 = "XXX"  NO-LOCK,
        EACH POLCOM  WHERE POLCOM.PRODUCT     = PRDREP.CODE1 
                       AND POLCOM.REC_TYPE    = "1" 
                       AND POLCOM.Status_Code = "I"
                       AND POLCOM.Issued     >= LC_From
                       AND POLCOM.Issued     <= LC_To 
                       AND SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2) = "00" NO-LOCK,    
        EACH AGENTS  WHERE AGENTS.AGT_CODE = POLCOM.AGT_CODE
                       AND (LL_AGTSTATUS   = FALSE OR AGENTS.AGT_STATUS = NO) NO-LOCK,
        EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN 
                       AND LOOKUP(Persons.Gender ,LC_List ) > 0 NO-LOCK: 

        /*EACH ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN 
                       and ADDRESS.Adr_Seq = PERSONS.Col_Adr no-lock,
        each location where location.loc_code = address.loc_code
                        AND (f_location = "" OR f_location = ADDRESS.Loc_Code)  no-lock:   */

        IF LI_Prm <> 0  THEN DO:
            RUN CHECK_Prm(Polcom.Issued,Polcom.Cur_Code,Polcom.Total_Premium).
            IF INT(RETURN-VALUE) < LI_Prm  THEN NEXT.
        END.

        IF First_Pol:CHECKED = YES THEN DO:
            FIND FIRST B-POLCOM WHERE  B-POLCOM.PIN       =  POLCOM.PIN 
                                  AND  B-POLCOM.REC_TYPE  =  POLCOM.REC_TYPE 
                                  AND  B-Polcom.Pol_Serno <> Polcom.Pol_Serno NO-LOCK NO-ERROR.
            IF AVAILABLE B-POLCOM THEN NEXT.                      
        END.

        RUN CHECK_PERSONS(BUFFER PERSONS).
        IF RETURN-VALUE <> "" THEN NEXT.

        IF LL_CHECKUNIQUEPROD THEN DO:   /*CHECK BOX TO BE ADDED*/
            RUN CheckUniqueProd(INPUT PERSONS.PIN,INPUT POLCOM.PRODUCT,INPUT POLCOM.POL_SERNO).
            IF LC_RETURN = "Y" THEN NEXT.
        END.

        RUN AV_AGT_CLAIM.        
        
        RUN SETPROGRESSBAR(1).                                          
    END. /*FOR EACH*/
END. /*DO*/    
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AgtPersonss Main-Dlg 
PROCEDURE AgtPersonss :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*Test if All Product or not*/
/*
IF rsfOR = 1 AND LC_Product:SCREEN-VALUE IN FRAME F-Product = "All" THEN
    LL_All = TRUE.
ELSE LL_All = FALSE.
/**/

FOR EACH T-Persons,
    EACH Polcom WHERE Polcom.Pin = T-Persons.T-Pin
                  AND Polcom.Rec_Type = "1"     
                  AND Polcom.STATUS_Code = "I" NO-LOCK:
    
    IF LL_All = FALSE AND LOOKUP(Polcom.Product,LC_String) = 0 THEN NEXT.
    
    FIND D-Persons WHERE D-Persons.T-Pin     = Polcom.Pin   
                     AND D-Persons.T-AgtCode = Polcom.Agt_Code NO-LOCK NO-ERROR.
    IF AVAIL D-Persons THEN NEXT. /*If Agent already exists then skip*/

    FIND LAST L-Persons WHERE L-Persons.T-Pin = Polcom.Pin USE-INDEX T-Index NO-LOCK NO-ERROR .
    IF NOT AVAIL L-Persons THEN DO:
        MESSAGE "Error".
        RETURN "Error".
    END.
    MESSAGE "Polcom.Agt_Code" Polcom.Agt_Code.
    FIND Agents WHERE Agents.Agt_Code = Polcom.Agt_Code NO-LOCK NO-ERROR.
    IF NOT AVAIL Agents THEN DO:
        MESSAGE "Error in Agents".
        RETURN "Error".
    END.
    MESSAGE "Agents.Pin" Agents.Pin.
    FIND G-Persons WHERE G-Persons.Pin = Agents.Pin NO-LOCK NO-ERROR.
    IF NOT AVAIL G-Persons THEN DO:
        MESSAGE "Error".
        RETURN "Error".
    END.
    MESSAGE "G-Persons.Pin" G-Persons.Pin.
    ASSIGN T-Persons.T-AgtCode = Polcom.Agt_Code
           T-Persons.T-Seq     = L-Persons.T-Seq + 1.
           T-Persons.T-Agent   = G-PERSONS.FirstName + " " + G-PERSONS.Father +  " " + G-PERSONS.Family + "(" + Polcom.Agt_Code + ")".

END.

RETURN "".
  */
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE agtpol-inc Main-Dlg 
PROCEDURE agtpol-inc :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
    FOR EACH PRDREP  WHERE PRDREP.Station_No = INTEGER(GC_STATION)
                       AND PRDREP.Type       = "PR"  
                       AND PRDREP.Code2      = "XXX" NO-LOCK,
        EACH POLCOM  WHERE POLCOM.PRODUCT     = PRDREP.CODE1 
                       AND POLCOM.REC_TYPE    = "1" 
                       AND polcom.Status_code = "I" 
                       AND POLCOM.Issued     >= LC_From
                       AND POLCOM.Issued     <= LC_To NO-LOCK,   
        EACH AGENTS  WHERE AGENTS.AGT_CODE = POLCOM.AGT_CODE
                       AND (LL_AGTSTATUS   = FALSE OR AGENTS.AGT_STATUS = NO) NO-LOCK,
        EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN  
                       AND LOOKUP(Persons.Gender ,LC_List ) > 0 NO-LOCK:
        /* EACH ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN 
                  and ADDRESS.Adr_Seq = PERSONS.Col_Adr no-lock,
        each location where location.loc_code = address.loc_code and
                   (f_location = "" OR f_location = ADDRESS.Loc_Code) no-lock:*/
        
        IF LI_Prm <> 0  THEN DO:
            RUN CHECK_Prm(Polcom.Issued,Polcom.Cur_Code,Polcom.Total_Premium).
            IF INT(RETURN-VALUE) < li_prm  THEN NEXT.
        END.
        
        RUN CHECK_PERSONS(BUFFER PERSONS).
        IF RETURN-VALUE <> "" THEN NEXT.

        IF LL_CHECKUNIQUEPROD THEN DO:   /*CHECK BOX TO BE ADDED*/
            RUN CheckUniqueProd(INPUT PERSONS.PIN,INPUT POLCOM.PRODUCT,INPUT POLCOM.POL_SERNO).
            IF LC_RETURN = "Y" THEN NEXT.
        END.

        RUN AV_AGT_CLAIM.
        RUN SETPROGRESSBAR(1).      
    END. /*FOR EACH*/
END. /*DO*/           
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE agtpol_canc Main-Dlg 
PROCEDURE agtpol_canc :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR I AS INT NO-UNDO.

DEF BUFFER B-POLCOM FOR POLCOM.

DO WITH FRAME F-Product:
    FOR EACH PRDREP  WHERE PRDREP.Station_No = INTEGER(GC_STATION)
                       AND PRDREP.Type       = "PR"  
                       AND PRDREP.Code2      = "XXX" NO-LOCK,
        EACH POLCOM  WHERE POLCOM.PRODUCT     = PRDREP.CODE1 
                       AND POLCOM.REC_TYPE    = "1" 
                       AND Polcom.Status_code = "C" 
                       AND POLCOM.Status_Date >= LC_From
                       AND POLCOM.Status_Date <= LC_To  NO-LOCK,    
        EACH AGENTS  WHERE AGENTS.AGT_CODE = POLCOM.AGT_CODE
                       AND (LL_AGTSTATUS = FALSE OR AGENTS.AGT_STATUS = NO) NO-LOCK,
        EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN 
                       AND LOOKUP(Persons.Gender ,LC_List ) > 0   NO-LOCK:
         /* EACH ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN 
                   and ADDRESS.Adr_Seq = PERSONS.Col_Adr no-lock,
         each location where location.loc_code = address.loc_code and
                      (f_location = "" OR f_location = ADDRESS.Loc_Code) no-lock:
                                                                           */
        IF LI_Prm <> 0  THEN DO:
            RUN CHECK_Prm(Polcom.Issued,Polcom.Cur_Code,Polcom.Total_Premium).
            IF INT(RETURN-VALUE) < li_prm  THEN NEXT.
        END.

        IF Last_Pol:CHECKED = YES THEN DO:
            FIND FIRST B-Polcom WHERE B-POLCOM.PIN         = PERSONS.PIN 
                                  AND B-POLCOM.REC_TYPE    = "1"
                                  AND B-Polcom.Status_Code =  "I"   
                                  AND B-POLCOM.POL_SERNO   <> POLCOM.POL_SERNO NO-LOCK NO-ERROR.
            IF AVAIL B-POLCOM THEN NEXT.
        END.  
        
        IF REMAIN_POL:CHECKED = YES THEN DO:
            FOR EACH B-Polcom WHERE B-POLCOM.PIN         = PERSONS.PIN 
                                AND B-POLCOM.REC_TYPE    = "1"
                                AND B-Polcom.Status_Code =  "I"   
                                AND B-POLCOM.POL_SERNO   <> POLCOM.POL_SERNO NO-LOCK:
                ASSIGN i = i + 1 .
            END.   
            IF I <> 1 THEN NEXT.
        END.

        RUN CHECK_PERSONS(BUFFER PERSONS).
        IF RETURN-VALUE <> "" THEN NEXT.

        IF LL_CHECKUNIQUEPROD THEN DO:   /*CHECK BOX TO BE ADDED*/
            RUN CheckUniqueProd(INPUT PERSONS.PIN,INPUT POLCOM.PRODUCT,INPUT POLCOM.POL_SERNO).
            IF LC_RETURN = "Y" THEN NEXT.
        END.
    
        RUN Personss(POLCOM.PIN,POLCOM.PRODUCT,POLCOM.POLICY_NO,POLCOM.AGT_CODE).   
        RUN SETPROGRESSBAR(1).     
    END. /*FOR EACH*/
END. /*DO*/    
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AgtPol_Exp Main-Dlg 
PROCEDURE AgtPol_Exp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR I AS INT NO-UNDO.

DEF BUFFER B-POLCOM FOR POLCOM.

DO WITH FRAME F-Product:
    FOR EACH PRDREP  WHERE PRDREP.Station_No = INTEGER(GC_STATION)
                       AND PRDREP.Type = "PR"  
                       AND PRDREP.Code2 = "XXX" NO-LOCK,
        EACH POLCOM  WHERE POLCOM.PRODUCT     = PRDREP.CODE1 
                       AND POLCOM.REC_TYPE    = "1" 
                       AND Polcom.Status_Code = "X"
                       AND POLCOM.Expiry     >= LC_From /*celine*/
                       AND POLCOM.Expiry     <= LC_To NO-LOCK,   /*celine*/
        EACH AGENTS  WHERE AGENTS.AGT_CODE = POLCOM.AGT_CODE
                       AND (LL_AGTSTATUS   = FALSE OR AGENTS.AGT_STATUS = NO) NO-LOCK,
        EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN 
                       AND LOOKUP(Persons.Gender ,LC_List ) > 0 NO-LOCK: 

        IF LI_Prm <> 0  THEN DO:
            RUN CHECK_Prm(Polcom.Issued,Polcom.Cur_Code,Polcom.Total_Premium).
            IF INT(RETURN-VALUE) < li_prm  THEN NEXT.
        END.

        IF Last_Pol:CHECKED = YES THEN DO:
            FIND FIRST B-Polcom WHERE B-POLCOM.PIN         = PERSONS.PIN 
                                  AND B-POLCOM.REC_TYPE    = "1"
                                  AND B-Polcom.Status_Code =  "I"   
                                  AND B-POLCOM.POL_SERNO   <> POLCOM.POL_SERNO NO-LOCK NO-ERROR.
            IF AVAILABLE B-POLCOM THEN NEXT.
        END.

        IF REMAIN_POL:CHECKED = YES THEN DO:
            FOR EACH B-Polcom WHERE B-POLCOM.PIN         = PERSONS.PIN 
                                AND B-POLCOM.REC_TYPE    = "1"
                                AND B-Polcom.Status_Code =  "I"   
                                AND B-POLCOM.POL_SERNO   <> POLCOM.POL_SERNO NO-LOCK:
                ASSIGN i = i + 1 .
            END.   
            IF I <> 1 THEN NEXT.
        END.

        RUN CHECK_PERSONS(BUFFER PERSONS).
        IF RETURN-VALUE <> "" THEN NEXT.

        IF LL_CHECKUNIQUEPROD THEN DO:   /*CHECK BOX TO BE ADDED*/
            RUN CheckUniqueProd(INPUT PERSONS.PIN,INPUT POLCOM.PRODUCT,INPUT POLCOM.POL_SERNO).
            IF LC_RETURN = "Y" THEN NEXT.
        END.
    
        RUN Personss(POLCOM.PIN,POLCOM.PRODUCT,POLCOM.POLICY_NO,POLCOM.AGT_CODE).   
        RUN SETPROGRESSBAR(1).     
    END. /*FOR EACH*/
END. /*DO*/    
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AgtPol_Ren Main-Dlg 
PROCEDURE AgtPol_Ren :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME F-Product:

    DEF VAR I AS INT NO-UNDO.
    DEF BUFFER B-POLCOM FOR POLCOM.
   
    FOR EACH PRDREP WHERE PRDREP.Station_No = INTEGER(GC_STATION)
                      AND PRDREP.Type = "PR"  
                      AND PRDREP.Code2 = "XXX" NO-LOCK,
        EACH POLCOM WHERE POLCOM.PRODUCT       = PRDREP.CODE1 
                      AND POLCOM.REC_TYPE      = "1" 
                      AND Polcom.Status_Code   = "I"                        
                      AND Polcom.NEXT_Premium >= LC_From   
                      AND POLCOM.NEXT_Premium <= LC_To     
                      AND POLCOM.Expiry       <= LC_To 
                      AND Polcom.Next_Premium = Polcom.Expiry NO-LOCK, 
        EACH AGENTS WHERE AGENTS.AGT_CODE = POLCOM.AGT_CODE
                      AND (LL_AGTSTATUS   = FALSE OR AGENTS.AGT_STATUS = NO) NO-LOCK,
        EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN 
                       AND LOOKUP(Persons.Gender ,LC_List ) > 0   NO-LOCK:
         /* EACH ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN 
                   and ADDRESS.Adr_Seq = PERSONS.Col_Adr no-lock,
        each location where location.loc_code = address.loc_code and
                      (f_location = "" OR f_location = ADDRESS.Loc_Code) no-lock:
                                                                           */
        IF LI_Prm <> 0  THEN DO:
            RUN CHECK_Prm(Polcom.Issued,Polcom.Cur_Code,Polcom.Total_Premium).
            IF INT(RETURN-VALUE) < li_prm  THEN NEXT.
        END.

        IF Last_Pol:CHECKED = YES THEN DO:
            FIND FIRST B-Polcom WHERE B-POLCOM.PIN         = PERSONS.PIN 
                                  AND B-POLCOM.REC_TYPE    = "1"
                                  AND B-polcom.status_code =  "I"   
                                  AND B-POLCOM.POL_SERNO   <> POLCOM.POL_SERNO NO-LOCK NO-ERROR.
            IF AVAILABLE B-POLCOM THEN NEXT.
        END.

        IF REMAIN_POL:CHECKED = YES THEN DO:
            FOR EACH B-Polcom WHERE B-POLCOM.PIN         = PERSONS.PIN 
                                AND B-POLCOM.REC_TYPE    = "1"
                                AND B-Polcom.Status_Code =  "I"   
                                AND B-POLCOM.POL_SERNO   <> POLCOM.POL_SERNO NO-LOCK:
                ASSIGN i = i + 1 .
            END.   
            IF I <> 1 THEN NEXT.
        END.

        RUN CHECK_PERSONS(BUFFER PERSONS).
        IF RETURN-VALUE <> "" THEN NEXT.

        IF LL_CHECKUNIQUEPROD THEN DO:   /*CHECK BOX TO BE ADDED*/
            RUN CheckUniqueProd(INPUT PERSONS.PIN,INPUT POLCOM.PRODUCT,INPUT POLCOM.POL_SERNO).
            IF LC_RETURN = "Y" THEN NEXT.
        END.
    
        RUN Personss(POLCOM.PIN,POLCOM.PRODUCT,POLCOM.POLICY_NO,POLCOM.AGT_CODE).   
        
        RUN SETPROGRESSBAR(1).     
    END. /*FOR EACH*/
END. /*DO*/    
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE all_agents Main-Dlg 
PROCEDURE all_agents :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR i AS INT NO-UNDO.

DO WITH FRAME F-Product:
    ASSIGN Pol_From Pol_To. 
    CASE RS-POLICY:
        WHEN "*" THEN RUN agtall_pol.
        WHEN "I" THEN RUN agtpol-inc.
        WHEN "N" THEN RUN agtnew_pol.
        WHEN "C" THEN RUN agtpol_canc.
        WHEN "X" THEN RUN AgtPol_Exp. /*celine*/
        WHEN "R" THEN RUN AgtPol_Ren. /*celine*/
    END CASE. 
END. /*DO*/    
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE all_new_pol Main-Dlg 
PROCEDURE all_new_pol :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-POLCOM FOR POLCOM.
    
DO WITH FRAME F-Product:
    FOR EACH Product NO-LOCK,
        EACH POLCOM  WHERE Polcom.Product     = Product.Product  
                       AND POLCOM.REC_TYPE    = "1"
                       AND Polcom.Status_Code =  "I" 
                       AND POLCOM.Issued     >= LC_From
                       AND POLCOM.Issued     <= LC_To
                       AND SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2) = "00"  NO-LOCK,
        EACH AGENTS  WHERE AGENTS.AGT_CODE = POLCOM.AGT_CODE
                       AND (LL_AGTSTATUS = FALSE OR AGENTS.AGT_STATUS = NO) NO-LOCK,
        EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN 
                       AND LOOKUP(Persons.Gender ,LC_List ) > 0 NO-LOCK:
        /* EACH ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN 
                   and ADDRESS.Adr_Seq = PERSONS.Col_Adr no-lock,
        each location where location.loc_code = address.loc_code 
                    and (f_location = "" OR f_location = ADDRESS.Loc_Code) no-lock: */ 

        IF LI_Prm <> 0  THEN DO:
            RUN CHECK_Prm(Polcom.Issued,Polcom.Cur_Code,Polcom.Total_Premium).
            IF INT(RETURN-VALUE) < LI_Prm  THEN NEXT.
        END.

        IF First_Pol:CHECKED = YES THEN DO:
            FIND FIRST B-POLCOM WHERE B-POLCOM.PIN        = POLCOM.PIN 
                                 AND  B-POLCOM.REC_TYPE   = POLCOM.REC_TYPE 
                                 AND  B-Polcom.Pol_Serno <> Polcom.Pol_Serno NO-LOCK NO-ERROR.
            IF AVAILABLE B-POLCOM THEN NEXT.                      
        END.

        RUN CHECK_PERSONS(BUFFER PERSONS).
        IF RETURN-VALUE <> "" THEN NEXT.

        IF LL_CHECKUNIQUEPROD THEN DO:   /*CHECK BOX TO BE ADDED*/
            RUN CheckUniqueProd(INPUT PERSONS.PIN,INPUT POLCOM.PRODUCT,INPUT POLCOM.POL_SERNO).
            IF LC_RETURN = "Y" THEN NEXT.
        END.

        RUN AV_AGT_CLAIM.         
        RUN SETPROGRESSBAR(1).
    END. /*FOR EACH*/
END. /*DO*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE all_pol Main-Dlg 
PROCEDURE all_pol :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   
    FOR EACH PRDREP WHERE PRDREP.Station_No = INTEGER(GC_STATION)
                      AND PRDREP.Type       = "AG"  
                      AND PRDREP.Code2      = "XXX" NO-LOCK,
        EACH POLCOM WHERE POLCOM.Agt_Code  = PRDREP.CODE1 
                      AND POLCOM.REC_TYPE  = "1" 
                      AND POLCOM.Issued   >= LC_From
                      AND POLCOM.Issued   <= LC_To NO-LOCK,   
        EACH AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 
                      AND (LL_AGTSTATUS   = FALSE OR AGENTS.AGT_STATUS = NO) NO-LOCK,
        EACH B-PRODUCT WHERE B-PRODUCT.Station_No   = INTEGER(GC_STATION) 
                         AND B-PRODUCT.Type         = "PR"  
                         AND B-PRODUCT.CODE1        = POLCOM.PRODUCT
                         AND B-PRODUCT.Code2        = "XXX"  NO-LOCK ,         
        EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN 
                       AND LOOKUP(Persons.Gender ,LC_List ) > 0 NO-LOCK:
         
        /* EACH ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN 
                   and ADDRESS.Adr_Seq = PERSONS.Col_Adr no-lock,
        each location where location.loc_code = address.loc_code and 
                       (f_location = "" OR f_location = ADDRESS.Loc_Code) no-lock: */ 

        IF LI_Prm <> 0  THEN DO:
            RUN CHECK_Prm(Polcom.Issued,Polcom.Cur_Code,Polcom.Total_Premium).
            IF INT(RETURN-VALUE) < LI_Prm  THEN NEXT.
        END.

        RUN CHECK_PERSONS(BUFFER PERSONS).
        IF RETURN-VALUE <> "" THEN NEXT.

        IF LL_CHECKUNIQUEPROD THEN DO:   /*CHECK BOX TO BE ADDED*/
            RUN CheckUniqueProd(INPUT PERSONS.PIN,INPUT POLCOM.PRODUCT,INPUT POLCOM.POL_SERNO).
            IF LC_RETURN = "Y" THEN NEXT.
        END.

        IF POLCOM.STATUS_CODE <> "C" THEN         
            RUN AV_AGT_CLAIM. 
        ELSE
            RUN Personss(POLCOM.PIN,POLCOM.PRODUCT,POLCOM.POLICY_NO,POLCOM.AGT_CODE).   
        
        RUN SETPROGRESSBAR(1).  
    END. /*FOR EACH*/
END. /*DO*/            
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE all_pol-inc Main-Dlg 
PROCEDURE all_pol-inc :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
 
    FOR EACH PRODUCT NO-LOCK,
        EACH POLCOM WHERE Polcom.Product     = Product.Product
                      AND POLCOM.REC_TYPE    = "1"
                      AND Polcom.Status_Code = "I"
                      AND POLCOM.Issued     >= LC_From
                      AND POLCOM.Issued     <= LC_To NO-LOCK,   
        EACH AGENTS WHERE AGENTS.AGT_CODE = POLCOM.AGT_CODE
                      AND (LL_AGTSTATUS = FALSE OR AGENTS.AGT_STATUS = NO) NO-LOCK,
        EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN 
                       AND LOOKUP(Persons.Gender ,LC_List ) > 0 NO-LOCK :

        /* EACH ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN 
                   and ADDRESS.Adr_Seq = PERSONS.Col_Adr no-lock,
        each location where location.loc_code = address.loc_code and
                      (f_location = "" OR f_location = ADDRESS.Loc_Code) no-lock: */ 
        IF LI_Prm <> 0  THEN DO:
            RUN CHECK_Prm(polcom.issued,polcom.cur_code,polcom.total_premium).
            IF INT(RETURN-VALUE) < li_prm  THEN NEXT.
        END.
        
        RUN CHECK_PERSONS(BUFFER PERSONS).
        IF RETURN-VALUE <> "" THEN NEXT.

        IF LL_CHECKUNIQUEPROD THEN DO:   /*CHECK BOX TO BE ADDED*/
            RUN CheckUniqueProd(INPUT PERSONS.PIN,INPUT POLCOM.PRODUCT,INPUT POLCOM.POL_SERNO).
            IF LC_RETURN = "Y" THEN NEXT.
        END.

        RUN AV_AGT_CLAIM.       
        RUN SETPROGRESSBAR(1).   
    END. /*FOR EACH*/
END. /*DO*/           
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE all_pol_canc Main-Dlg 
PROCEDURE all_pol_canc :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR I AS INT NO-UNDO.

DEF BUFFER B-POLCOM FOR POLCOM.

DO WITH FRAME F-Product :
   
    FOR EACH Product NO-LOCK, 
        EACH POLCOM WHERE Polcom.Product     = Product.Product
                      AND POLCOM.REC_TYPE    = "1"
                      AND Polcom.Status_Code = "C"
                      AND POLCOM.Status_Date >= LC_From
                      AND POLCOM.Status_Date <= LC_To NO-LOCK,   
        EACH AGENTS WHERE AGENTS.AGT_CODE = POLCOM.AGT_CODE 
                      AND (LL_AGTSTATUS = FALSE OR AGENTS.AGT_STATUS = NO) NO-LOCK,
        EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN 
                       AND LOOKUP(Persons.Gender ,LC_List ) > 0 NO-LOCK:
         
        /* EACH ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN 
                   and ADDRESS.Adr_Seq = PERSONS.Col_Adr no-lock,
        each location where location.loc_code = address.loc_code and
                     (f_location = "" OR f_location = ADDRESS.Loc_Code) no-lock: */ 

       IF LI_Prm <> 0  THEN DO:
           RUN CHECK_Prm(Polcom.Issued,Polcom.Cur_Code,Polcom.Total_Premium).
           IF INT(RETURN-VALUE) < LI_Prm  THEN NEXT.
       END.

       IF Last_Pol:CHECKED = YES THEN DO:
           FIND FIRST B-Polcom WHERE B-POLCOM.PIN         = PERSONS.PIN 
                                 AND B-POLCOM.REC_TYPE    = "1"
                                 AND B-Polcom.Status_Code =  "I"  
                                 AND B-POLCOM.POL_SERNO   = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
           IF AVAILABLE B-POLCOM THEN NEXT. 
       END.  
        
       IF REMAIN_POL:CHECKED = YES THEN DO:
           FOR EACH B-Polcom WHERE B-POLCOM.PIN         = PERSONS.PIN 
                               AND B-POLCOM.REC_TYPE    = "1"
                               AND B-Polcom.Status_Code =  "I"  
                               AND B-POLCOM.POL_SERNO  <> POLCOM.POL_SERNO NO-LOCK:
               ASSIGN i = i + 1 .
           END.   
           IF I <> 1 THEN NEXT.
       END.
       
       RUN CHECK_PERSONS(BUFFER PERSONS).
       IF RETURN-VALUE <> "" THEN NEXT.

       IF LL_CHECKUNIQUEPROD THEN DO:   /*CHECK BOX TO BE ADDED*/
           RUN CheckUniqueProd(INPUT PERSONS.PIN,INPUT POLCOM.PRODUCT,INPUT POLCOM.POL_SERNO).
           IF LC_RETURN = "Y" THEN NEXT.
       END.
       RUN Personss(POLCOM.PIN,POLCOM.PRODUCT,POLCOM.POLICY_NO,POLCOM.AGT_CODE).   
       RUN SETPROGRESSBAR(1).
    END. /*FOR EACH*/
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE All_Pol_Exp Main-Dlg 
PROCEDURE All_Pol_Exp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-POLCOM FOR POLCOM.

DEF VAR I AS INT NO-UNDO.

DO WITH FRAME F-Product :
    FOR EACH Product NO-LOCK , 
        EACH POLCOM  WHERE Polcom.Product     = Product.Product
                       AND POLCOM.REC_TYPE    = "1"
                       AND Polcom.Status_code = "X"
                       AND POLCOM.Expiry     >= LC_From
                       AND POLCOM.Expiry      <= LC_To  NO-LOCK,   
        EACH AGENTS  WHERE AGENTS.AGT_CODE = POLCOM.AGT_CODE 
                       AND (LL_AGTSTATUS = FALSE OR AGENTS.AGT_STATUS = NO) NO-LOCK,
        EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN 
                       AND LOOKUP(Persons.Gender ,LC_List ) > 0 NO-LOCK:
         
        /* EACH ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN 
                   and ADDRESS.Adr_Seq = PERSONS.Col_Adr no-lock,
        each location where location.loc_code = address.loc_code and
                     (f_location = "" OR f_location = ADDRESS.Loc_Code) no-lock: */ 

        IF LI_Prm <> 0  THEN DO:
            RUN CHECK_Prm(Polcom.Issued,Polcom.Cur_Code,Polcom.Total_Premium).
            IF INT(RETURN-VALUE) < LI_Prm  THEN NEXT.
        END.

        IF Last_Pol:CHECKED = YES THEN DO:
            FIND FIRST B-Polcom WHERE B-POLCOM.PIN         = PERSONS.PIN 
                                  AND B-POLCOM.REC_TYPE    = "1"
                                  AND B-Polcom.Status_Code =  "I"  
                                  AND B-POLCOM.POL_SERNO   = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
            IF AVAILABLE B-POLCOM THEN NEXT. 
        END.  

        IF REMAIN_POL:CHECKED = YES THEN DO:
            FOR EACH B-Polcom WHERE B-POLCOM.PIN         = PERSONS.PIN 
                                AND B-POLCOM.REC_TYPE    = "1"
                                AND B-Polcom.Status_Code =  "I"  
                                AND B-POLCOM.POL_SERNO   <> POLCOM.POL_sERNO NO-LOCK:
                ASSIGN i = i + 1 .
            END.   
            IF I <> 1 THEN NEXT.
        END.
       
        RUN CHECK_PERSONS(BUFFER PERSONS).
        IF RETURN-VALUE <> "" THEN NEXT.

        IF LL_CHECKUNIQUEPROD THEN DO:   /*CHECK BOX TO BE ADDED*/
            RUN CheckUniqueProd(INPUT PERSONS.PIN,INPUT POLCOM.PRODUCT,INPUT POLCOM.POL_SERNO).
            IF LC_RETURN = "Y" THEN NEXT.
        END.
        RUN Personss(POLCOM.PIN,POLCOM.PRODUCT,POLCOM.POLICY_NO,POLCOM.AGT_CODE).   
        RUN SETPROGRESSBAR(1).
    END. /*FOR EACH*/
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE All_Pol_Ren Main-Dlg 
PROCEDURE All_Pol_Ren :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-POLCOM FOR POLCOM.

DEF VAR I AS INT NO-UNDO.

DO WITH FRAME F-Product :
    FOR EACH Product NO-LOCK , 
        EACH POLCOM  WHERE Polcom.Product       = Product.Product
                       AND POLCOM.REC_TYPE      = "1"
                       AND Polcom.Status_code   = "I"
                       AND Polcom.NEXT_Premium >= LC_From 
                       AND POLCOM.NEXT_Premium <= LC_To
                       AND POLCOM.Expiry       <= LC_To 
                       AND Polcom.Next_Premium = Polcom.Expiry NO-LOCK,
        EACH AGENTS  WHERE AGENTS.AGT_CODE = POLCOM.AGT_CODE 
                       AND (LL_AGTSTATUS = FALSE OR AGENTS.AGT_STATUS = NO) NO-LOCK,
        EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN 
                       AND LOOKUP(Persons.Gender ,LC_List ) > 0 NO-LOCK: 
        
        /* EACH ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN 
                   and ADDRESS.Adr_Seq = PERSONS.Col_Adr no-lock,
        each location where location.loc_code = address.loc_code and
                     (f_location = "" OR f_location = ADDRESS.Loc_Code) no-lock: */ 

        IF LI_Prm <> 0  THEN DO:
            RUN CHECK_Prm(Polcom.Issued,Polcom.Cur_Code,Polcom.Total_Premium).
            IF INT(RETURN-VALUE) < LI_Prm  THEN NEXT.
        END.

        IF Last_Pol:CHECKED = YES THEN DO:
            FIND FIRST B-Polcom WHERE B-POLCOM.PIN         = PERSONS.PIN 
                                  AND B-POLCOM.REC_TYPE    = "1"
                                  AND B-Polcom.Status_Code =  "I"  
                                  AND B-POLCOM.POL_SERNO   = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
            IF AVAILABLE B-POLCOM THEN NEXT. 
        END.  

        IF REMAIN_POL:CHECKED = YES THEN DO:
            FOR EACH B-Polcom WHERE B-POLCOM.PIN         = PERSONS.PIN 
                                AND B-POLCOM.REC_TYPE    = "1"
                                AND B-Polcom.Status_Code =  "I"  
                                AND B-POLCOM.POL_SERNO  <> POLCOM.POL_SERNO NO-LOCK:
                ASSIGN i = i + 1 .
            END.   
            IF I <> 1 THEN NEXT.
        END.
       
        RUN CHECK_PERSONS(BUFFER PERSONS).
        IF RETURN-VALUE <> "" THEN NEXT.

        IF LL_CHECKUNIQUEPROD THEN DO:   /*CHECK BOX TO BE ADDED*/
            RUN CheckUniqueProd(INPUT PERSONS.PIN,INPUT POLCOM.PRODUCT,INPUT POLCOM.POL_SERNO).
            IF LC_RETURN = "Y" THEN NEXT.
        END.
        RUN Personss(POLCOM.PIN,POLCOM.PRODUCT,POLCOM.POLICY_NO,POLCOM.AGT_CODE).   
        RUN SETPROGRESSBAR(1).
    END. /*FOR EACH*/
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE all_prodagt Main-Dlg 
PROCEDURE all_prodagt :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR i AS INT NO-UNDO.

DO WITH FRAME F-Product:
    ASSIGN Pol_From Pol_To. 

    CASE RS-POLICY:
        WHEN "*" THEN RUN pol_prod.
        WHEN "I" THEN RUN all_pol-inc. 
        WHEN "N" THEN RUN all_new_pol.
        WHEN "C" THEN RUN all_pol_canc.
        WHEN "X" THEN RUN All_Pol_Exp. /*celine*/       
        WHEN "R" THEN RUN All_Pol_Ren. /*celine*/       
    END CASE. 
END. /*DO*/    
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE available_agents Main-Dlg 
PROCEDURE available_agents :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR i AS INT NO-UNDO.

DO WITH FRAME F-Product:
    ASSIGN Pol_From Pol_To.

    CASE RS-POLICY:
        WHEN "*" THEN RUN all_pol.
        WHEN "I" THEN RUN pol-inc.           
        WHEN "N" THEN RUN new_pol.
        WHEN "C" THEN RUN POL_CANC.
        WHEN "X" THEN RUN Pol_Exp. /*celine*/       
        WHEN "R" THEN RUN Pol_Ren. /*celine*/       
    END CASE. 
END. /*DO*/    
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AV_AGT_CLAIM Main-Dlg 
PROCEDURE AV_AGT_CLAIM :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LL_Skip         AS LOG  NO-UNDO.
DEF VAR LL_Claim        AS LOG  NO-UNDO.
DEF VAR LI_Claim        AS INT  NO-UNDO.
DEF VAR LC_UnpaidKey    AS CHAR NO-UNDO.
DEF VAR LI_UnpaidSerial AS INT  NO-UNDO.
DEF VAR NO_claimfrom    AS DATE NO-UNDO.
    
DEF BUFFER B-Polcom FOR Polcom.

DO WITH FRAME F-CLAIMS:
    ASSIGN LL_Skip  = NO  
           LL_Claim = NO.

    IF FIRST_CLAIM:CHECKED = YES 
        OR SETTLED_CLAIM:CHECKED    = YES 
        OR FIRST_claim-prod:CHECKED = YES 
        OR FIRST_Claim-sys:CHECKED  = YES 
        OR CLAIM_FROM <> ? OR CLAIM_TO <> ? THEN DO:

        LL_Claim = YES .
        IF NOT(FIRST_Claim:CHECKED OR FIRST_Claim-Prod:CHECKED
           OR FIRST_Claim-Sys:CHECKED OR Settled_Claim:CHECKED) THEN DO:

            FIND FIRST Claims WHERE Claims.Product       = Polcom.Product
                                AND Claims.Policy_No     = Polcom.Policy_No
                                AND CLAIMS.DateDeclared >= LC_ClaimFrom
                                AND CLAIMS.DateDeclared <= LC_ClaimTo NO-LOCK NO-ERROR.
            IF NOT AVAILABLE Claims  THEN RETURN "".
        END.

        IF First_Claim:CHECKED THEN DO:
            FIND  Claims WHERE  Claims.product       = Polcom.product
                           AND  Claims.Policy_No     = Polcom.policy_no 
                           AND  CLAIMS.DateDeclared >= LC_ClaimFrom
                           AND  CLAIMS.DateDeclared <= LC_ClaimTo  NO-LOCK  NO-ERROR .
            IF NOT AVAILABLE Claims THEN RETURN "". 
        END.

        IF FIRST_Claim-Prod:CHECKED THEN DO:
            
            FOR EACH B-Polcom WHERE B-Polcom.Pin      = Polcom.Pin
                                AND B-Polcom.Rec_type = "1"
                                AND B-Polcom.Product  = Polcom.Product NO-LOCK,
                EACH Claims WHERE Claims.Product      = B-Polcom.Product
                              AND Claims.Policy_No    = B-Polcom.Policy_No
                              AND CLAIMS.DateDeclared >= LC_ClaimFrom
                              AND CLAIMS.DateDeclared <= LC_ClaimTo NO-LOCK :
                ASSIGN LI_Claim = LI_Claim + 1.
            END.
            IF LI_Claim <> 1 THEN RETURN "".
        END.
        
        IF FIRST_Claim-Sys:CHECKED THEN DO:
            
            FOR EACH B-Polcom WHERE B-Polcom.Pin      = Polcom.Pin
                                AND B-Polcom.Rec_Type = "1" NO-LOCK,
                EACH Claims WHERE Claims.Product      = B-Polcom.Product
                              AND Claims.Policy_No    = B-Polcom.Policy_No
                              AND CLAIMS.DateDeclared >= LC_ClaimFrom
                              AND CLAIMS.DateDeclared <= LC_ClaimTo NO-LOCK :
                ASSIGN LI_Claim = LI_Claim + 1.
            END.
            IF LI_Claim <> 1 THEN RETURN "".
        END.
        
        IF Settled_Claim:CHECKED = YES THEN DO:
            FIND FIRST Claims WHERE Claims.Product       = Polcom.Product
                                AND Claims.Policy_No     = Polcom.Policy_No
                                AND CLAIMS.DateDeclared >= LC_ClaimFrom
                                AND CLAIMS.DateDeclared <= LC_ClaimTo NO-LOCK NO-ERROR.
            IF NOT AVAILABLE Claims  THEN RETURN "".
            
            FOR EACH Claims WHERE Claims.Product       = Polcom.Product
                              AND Claims.Policy_No     = Polcom.Policy_No
                              AND CLAIMS.DateDeclared >= LC_ClaimFrom
                              AND CLAIMS.DateDeclared <= LC_ClaimTo NO-LOCK ,
                EACH CLAIMDET WHERE CLAIMDET.CLaimSerNo = CLAIMS.ClaimSerNo
                                AND CLAIMDET.RecType    = "4" NO-LOCK:

                LC_UnpaidKey = (IF POLCOM.Src_of_Bus = "0" THEN "CPD#" ELSE "CPA#").
                
                IF CLAIMDET.CancelSerial = 0 THEN
                    ASSIGN LI_UnpaidSerial = CLAIMDET.ClaimSerial.
                ELSE
                    ASSIGN LI_UnpaidSerial = (IF CLAIMDET.Cancelled  
                                             THEN CLAIMDET.ClaimSerial
                                             ELSE CLAIMDET.CancelSerial).
               FIND UNPAID WHERE UNPAID.ReferCode = LC_UnpaidKey
                             AND UNPAID.SerialNo  = /*CLAIMDET.CancelSerial */ LI_UnpaidSerial NO-LOCK NO-ERROR.
               IF NOT AVAILABLE UNPAID THEN RETURN "ERROR".
                
               IF UNPAID.Prm_Status = "U" OR
                  UNPAID.Prm_Status = "W" THEN RETURN "ERROR".
            END.
        END.
        LL_Skip = YES . 
    END. 
    ELSE DO:
        IF NO_Claims:CHECKED THEN DO:
            NO_ClaimFrom = TODAY.
            RUN LIB\submth.p(INPUT-OUTPUT NO_ClaimFrom ,LI_Months).
            FOR EACH B-Polcom WHERE B-Polcom.Pin      = Polcom.Pin
                                AND B-Polcom.Rec_Type = "1" NO-LOCK:
                FIND FIRST Claims WHERE Claims.Product       = B-Polcom.Product
                                    AND Claims.Policy_No     = B-Polcom.Policy_No
                                    AND CLAIMS.DateDeclared >= NO_ClaimFrom NO-LOCK  NO-ERROR.
                IF AVAIL claims THEN  RETURN "".
            END.
        END.
        LL_Skip = YES.
    END.
    
    IF LL_Skip OR NOT LL_Claim THEN RUN Personss(POLCOM.PIN,POLCOM.PRODUCT,POLCOM.POLICY_NO,POLCOM.AGT_CODE).   
END. /*DO with frame*/
RETURN "".
END PROCEDURE .

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckIfManyPolicies Main-Dlg 
PROCEDURE CheckIfManyPolicies :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT  PARAM PI_Holder      AS INT  NO-UNDO.
DEF OUTPUT PARAM PI_NbrPol      AS INT  NO-UNDO.
DEF OUTPUT PARAM PD_TotalPrem   AS DEC  NO-UNDO.

DEF VAR LD_Rate   AS DEC NO-UNDO.
DEF VAR LD_Rate02 AS DEC NO-UNDO.
DEF VAR K         AS INT NO-UNDO.

DEF BUFFER BPolcom FOR Polcom.

ASSIGN LD_Rate02    = LD_Cur[2] 
       PI_NbrPol    = 0
       PD_TotalPrem = 0.

DO K = 1 TO NUM-ENTRIES (LC_RequestedProducts) : 
    FOR EACH BPolcom WHERE BPolcom.Pin         = PI_Holder
                       AND BPolcom.Rec_Type    = "1"
                       AND BPolcom.Product     = ENTRY(K,LC_RequestedProducts)
                       AND BPolcom.STATUS_Code = "I" NO-LOCK:
        IF LOOKUP(BPolcom.Cur_Code,"01,02,03") = 0  THEN /*CELINE 24-04-06*/
            RUN Lib\GetCyRat.p(TODAY, BPolcom.Cur_Code, OUTPUT LD_Rate).
        ELSE
            ASSIGN LD_Rate = LD_Cur[INT(BPolcom.Cur_Code)].  

        ASSIGN PI_NbrPol    = PI_NbrPol + 1
               PD_TotalPrem = PD_TotalPrem + ROUND(BPolcom.Total_Premium * LD_Rate / LD_Rate02,2).
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckIfOnlyPersons Main-Dlg 
PROCEDURE CheckIfOnlyPersons :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR ll_NothingChosen AS LOG NO-UNDO INIT FALSE.
DEF VAR ll_Continue      AS LOG NO-UNDO INIT FALSE.

FIND FIRST B-PRDREP WHERE B-PRDREP.Station_No = INTEGER(GC_STATION)
                      AND B-PRDREP.Type       = "AG"  
                      AND B-PRDREP.Code2      <> "XXX" NO-LOCK NO-ERROR. /*cel*/
IF NOT AVAIL B-PrdRep THEN DO:
    FIND FIRST B-PRDREP WHERE B-PRDREP.Station_No = INTEGER(GC_STATION)
                          AND B-PRDREP.Type = "PR"  
                          AND B-PRDREP.Code2 <> "XXX" NO-LOCK NO-ERROR.    /*cel*/
    IF NOT AVAIL B-PrdRep THEN DO:
        ASSIGN LL_NothingChosen = TRUE. 
    END.
END.

IF LL_NothingChosen THEN DO:
    DO WITH FRAME F-Product:
        IF Pol_From  = ? AND Pol_To = ? AND Last_pol:CHECKED = NO
                         AND First_Pol:CHECKED = NO AND Remain_Pol:CHECKED = NO
                         AND li_prm = 0 AND Rs-UniqueProd:CHECKED = NO /*AND Rs-Policy = "*"*/  THEN
            LL_Continue = TRUE .
    END.
    IF NOT LL_Continue THEN RETURN "Error".

    DO WITH FRAME F-Agent:
        IF rs-Stopped = 2 THEN
            LL_Continue = FALSE.
    END.
    IF NOT LL_Continue THEN RETURN "Error".

    DO WITH FRAME F-Claims:
        IF Claim_From = ? AND Claim_To = ?  AND FIRST_Claim:CHECKED = NO 
                          AND Settled_Claim:CHECKED = NO AND FIRST_Claim-Prod:CHECKED = NO 
                          AND FIRST_Claim-Sys:CHECKED =NO THEN
            LL_Continue = TRUE.
        ELSE LL_Continue = FALSE.
    END.
    IF NOT LL_Continue THEN RETURN "Error".
END.
ELSE RETURN "Error".
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckUniqueProd Main-Dlg 
PROCEDURE CheckUniqueProd :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAM LI_Pin      LIKE Persons.Pin.
DEF INPUT PARAM LC_Prod     LIKE Polcom.Product.
DEF INPUT PARAM LI_POLSERNO LIKE POLCOM.POL_SERNO.

DEF BUFFER C-Polcom FOR Polcom .

FIND FIRST C-POLCOM WHERE C-POLCOM.PIN      = LI_PIN
                      AND C-POLCOM.REC_TYPE = "1"
                      AND LOOKUP (C-POLCOM.PRODUCT, LC_RequestedProducts) = 0
                      AND C-POLCOM.Status_Code = "I" NO-LOCK NO-ERROR.
IF AVAILABLE C-POLCOM  THEN
    LC_RETURN = "Y" .
ELSE LC_RETURN = "N".
RETURN LC_RETURN.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CHECK_PERSONS Main-Dlg 
PROCEDURE CHECK_PERSONS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF PARAM BUFFER PERSONS FOR PERSONS.

IF INDEX("MF",Persons.Gender) > 0 THEN DO: /*NEW*/
    IF PERSONS.DOB_DAY = 0    AND (Day1 <> ""  OR DAY2 <> "") THEN RETURN "ERROR".
    IF PERSONS.DOB_MONTH = 0  AND ( MONTH1 <> "" OR MONTH2 <> "")  THEN RETURN "ERROR".
   
   ASSIGN LD_DOB = DATE((IF Persons.DOb_month = 0 THEN 1 ELSE Persons.DOb_Month),(IF persons.DOb_day = 0 THEN 1 ELSE persons.DOb_day),YEAR(TODAY)) NO-ERROR.
   IF ERROR-STATUS:ERROR THEN RETURN "ERROR".

   IF LL_LASTYEAR  AND PERSONS.DOB_MONTH > INT(LC_MONTH2)  THEN LD_DOB = DATE((IF persons.DOb_month = 0 THEN 1 ELSE persons.DOb_month),(IF persons.DOb_day = 0 THEN 1 ELSE persons.DOb_day),YEAR(TODAY) - 1).
   IF (NOT(LD_DOB >= LD_DOBFROM AND LD_DOB <= LD_DOBTO)  OR (LOOKUP(PERSONS.MARITAL,LC_MARITAL) = 0 )) THEN RETURN "ERROR".
   IF ll_getage  THEN DO:
       IF NOT ll_woDOb AND  PERSONS.DOB_YEAR = 0 THEN RETURN "ERROR".
       ELSE IF ll_woDOb AND persons.DOb_year = 0 THEN 
             li_age = age2.
       ELSE DO:
           ASSIGN ld_DOb = DATE((IF persons.DOb_month = 0 THEN 1 ELSE persons.DOb_month),(IF persons.DOb_day = 0 THEN 1 ELSE persons.DOb_day),persons.DOb_year).
           RUN lib\Get-Age.p (ld_DOb, POLCOM.Inception,"0" /*nearest birthday*/,
                 OUTPUT LI_Age).
       END.
       IF NOT(li_age >= age1 AND li_age <= age2) THEN RETURN "ERROR".
   END.
END. /*IF persons.gender*/ 
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Check_Prm Main-Dlg 
PROCEDURE Check_Prm :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAM Pd_Issued   LIKE polcom.issued.
DEF INPUT PARAM Pc_Curcode  LIKE polcom.cur_code.
DEF INPUT PARAM Pd_TotalPrm LIKE polcom.TOTAL_premium.

DEF VAR  LD_Prm AS DEC NO-UNDO.

IF LOOKUP(Polcom.Cur_Code,"01,02,03") = 0  THEN /*CELINE 24-04-06*/
    RUN Lib\GetCyRat.p(TODAY, Polcom.Cur_Code, OUTPUT LD_CYRate).
ELSE
    ASSIGN LD_CyRate = LD_Cur[INT(Polcom.Cur_Code)].

ASSIGN Ld_CYRate02 = Ld_CUR[2].

/*RUN lib\GetCYRat.p(Polcom.Issued,Polcom.Cur_Code,OUTPUT LD_CYRate).
RUN lib\GetCYRat.p(Polcom.Issued,"02",OUTPUT ld_CYRate02).*/

ASSIGN LD_Prm = ROUND(Pd_TotalPrm * LD_Cyrate / LD_Cyrate02 ,2).

RETURN STRING(LD_Prm).
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ConfirmStop Main-Dlg 
PROCEDURE ConfirmStop :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
    ASSIGN LL_Halted = NO.
    MESSAGE "Would you like to Stop Generating RepORt:" SKIP(1)
           {&REP_DESC}
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "PleaSe Confirm..."
    UPDATE LL_Halted.
    IF LL_Halted THEN DO:
        RUN SETPROGRESSBAR(0). 
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateAgentBloc Main-Dlg 
PROCEDURE CreateAgentBloc :
/*------------------------------------------------------------------------------
  Purpose: This Procedure Create the Agent's RecORds in PRDREP OR The Agent type's
           RecORds OR the Agent Area's RecORds
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME F-AGENT:

    FIND FIRST PRDREP WHERE PRDREP.Station_No = INT(GC_Station)
                        AND PRDREP.TYPE       = "AG" NO-LOCK NO-ERROR.
    IF NOT AVAIL Prdrep THEN DO:
        FOR EACH AGENTS NO-LOCK,
            EACH PERSONS OF AGENTS NO-LOCK:
            CREATE PRDREP.        
            ASSIGN PRDREP.Station_No    = INTEGER(GC_Station)
                   PRDREP.Type          = "AG"
                   PRDREP.Code1         = AGENTS.Agt_Code
                   PRDREP.Code2         = AGENTS.Agt_Code
                   PRDREP.Description   = PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family. 
            END.
    END.
    
    IF rsfOR-2 = 2 THEN DO:
        FIND FIRST PRDREP WHERE PRDREP.Station_No = INT(GC_Station)
                            AND PRDREP.TYPE       = "AT" NO-LOCK NO-ERROR.
        IF NOT AVAILABLE Prdrep THEN DO:
            FOR EACH CODES WHERE CODES.Tbl_Name = "Agent Type" NO-LOCK :
                RUN CREATEPRoDREP(INPUT "AT", INPUT CODES.CODE,INPUT CODES.CODE , INPUT CODES.Eng_Full).
            END.
        END.
    END.
    ELSE
        IF rsfOR-2 = 3 THEN DO:
            FIND FIRST PRDREP WHERE PRDREP.Station_No = INT(GC_Station)
                                AND PRDREP.TYPE       = "AA" NO-LOCK NO-ERROR.
            IF NOT AVAIL Prdrep THEN DO:
                FOR EACH CODES WHERE CODES.Tbl_Name = "Agent Area" NO-LOCK :
                    RUN CREATEPRoDREP(INPUT "AA", INPUT CODES.CODE,INPUT CODES.CODE ,INPUT CODES.Eng_Full).
                END.
            END.
        END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateProdRep Main-Dlg 
PROCEDURE CreateProdRep :
/*------------------------------------------------------------------------------
  Purpose: Create ProdRep
  Parameters:  <none>
  Notes: Input parameters Type, Code1, Code2, Description                           
------------------------------------------------------------------------------*/
DEF INPUT PARAM IType           AS  CHAR NO-UNDO.
DEF INPUT PARAM ICode1          AS  CHAR NO-UNDO.
DEF INPUT PARAM ICode2          AS  CHAR NO-UNDO.
DEF INPUT PARAM IDescription    AS  CHAR NO-UNDO.

CREATE PRDREP.
ASSIGN PRDREP.Station_No    = INTEGER(Gc_Station)
       PRDREP.Type          = IType
       PRDREP.Code1         = ICode1
       PRDREP.Code2         = ICode2
       PRDREP.Description   = IDescription.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE customize Main-Dlg 
PROCEDURE customize :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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
  HIDE FRAME F-Agent.
  HIDE FRAME F-Claims.
  HIDE FRAME F-Persons.
  HIDE FRAME F-Policy.
  HIDE FRAME F-Product.
  HIDE FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EnableRSAgt Main-Dlg 
PROCEDURE EnableRSAgt :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME F-AGENT:

    ASSIGN AGTCODE.
    
    IF rsfor-2 = 1 AND TRIM(AgtCode) = "" THEN DO:
        rsagt:ENABLE ("Details").
        rsagt:ENABLE ("Customize"). 
        bt_customize2:SENSITIVE = YES.
    END.
    
    IF rsfOR-2 = 1 AND TRIM(AgtCode) <> "" THEN DO:
        rsagt:DISABLE ("Customize"). 
        rsagt = 1.
        rsagt:SCREEN-VALUE = "1".
        rsagt:ENABLE ("Details").
        bt_customize2:SENSITIVE = NO.
    END.
    
    IF (rsfOR-2 = 2 OR rsfOR-2 = 3) AND TRIM(AgtCode) = "" THEN DO:
        rsagt:DISABLE ("Details").
        rsagt = 2.
        rsagt:SCREEN-VALUE = "2".
        rsagt:ENABLE ("Customize"). 
        bt_customize2:SENSITIVE = YES.
    END.

    IF (rsfOR-2 = 2 OR rsfOR-2 = 3) AND TRIM(AgtCode) <> "" THEN DO:
        rsagt:DISABLE("Customize").
        rsagt = 1.
        rsagt:SCREEN-VALUE = "1".
        rsagt:ENABLE ("Details").
        bt_customize2:SENSITIVE = NO.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EnableRSProduct Main-Dlg 
PROCEDURE EnableRSProduct :
/*------------------------------------------------------------------------------
  Purpose:Enable the RASio Set buttons     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME F-PRODUCT:
    
    ASSIGN  PRODUCT.

    IF rsfor = 1 AND TRIM(Product)= "" THEN DO:
        rsProduct:ENABLE ("Details").
        rsProduct:ENABLE ("Customize"). 
        bt_customize:SENSITIVE = YES.
    END. 
    
    IF rsfOR = 1 AND TRIM(Product) <> "" THEN DO:
        rsProduct:DISABLE ("Customize"). 
        rsProduct = 1.
        rsProduct:SCREEN-VALUE = "1".
        rsProduct:ENABLE ("Details").
        bt_customize:SENSITIVE = NO.
    END.
                
    IF (rsfOR = 2 OR rsfOR = 3) AND TRIM(product) = "" THEN DO:
        rsProduct:DISABLE ("Details").
        rsProduct = 2.
        rsProduct:SCREEN-VALUE = "2".
        rsProduct:ENABLE ("Customize"). 
        bt_customize:SENSITIVE = YES.
    END.        
        
    IF (rsfOR = 2 OR rsfOR = 3) AND TRIM(product) <> "" THEN DO:
        rsProduct:DISABLE ("Customize"). 
        rsProduct = 1.
        rsProduct:SCREEN-VALUE = "1".
        rsProduct:ENABLE ("Details").
        bt_customize:SENSITIVE = NO.
    END.

END.
RETURN "".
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
  DISPLAY subject wORd_merge txtfile send_by LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE Bn_Product Bn_Agent Bn_Policy Bn_Persons browse_file-2 browse_file 
         subject send_by Btn_Cancel Btn_Print RECT-13 RECT-154 RECT-79 RECT-80 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
  DISPLAY RS-persons month1 day1 day2 month2 rs-single rs-male location_pinfile 
          rs-married rs-female rs-Separated profession_pinfile age2 age1 WO_DOb 
      WITH FRAME F-Persons.
  ENABLE RS-persons month1 day1 day2 month2 rs-single rs-male browse-loc 
         rs-married rs-female rs-Separated browse-prof age2 age1 WO_DOb RECT-11 
         RECT-12 RECT-14 RECT-15 RECT-16 RECT-78 
      WITH FRAME F-Persons.
  {&OPEN-BROWSERS-IN-QUERY-F-Persons}
  FRAME F-Persons:SENSITIVE = NO.
  DISPLAY claim_from claim_to first_claim first_claim-Prod settled_claim 
          first_claim-Sys no_claims 
      WITH FRAME F-Claims.
  ENABLE claim_from claim_to first_claim first_claim-Prod settled_claim 
         first_claim-Sys no_claims RECT-77 
      WITH FRAME F-Claims.
  {&OPEN-BROWSERS-IN-QUERY-F-Claims}
  FRAME F-Claims:SENSITIVE = NO.
  DISPLAY rsAgt rsfOR2-a AgtCode rs-stopped 
      WITH FRAME F-Agent.
  ENABLE rsAgt rsfOR2-a AgtCode rs-stopped RECT-6 
      WITH FRAME F-Agent.
  {&OPEN-BROWSERS-IN-QUERY-F-Agent}
  FRAME F-Agent:SENSITIVE = NO.
  DISPLAY rsProduct rsfOR-a Product rs-uniqueprod rs-manypolicies rs-policy-a 
          Li_Prm 
      WITH FRAME F-Product.
  ENABLE rsProduct rsfOR-a Product rs-uniqueprod rs-manypolicies rs-policy-a 
         Li_Prm RECT-10 RECT-3 
      WITH FRAME F-Product.
  {&OPEN-BROWSERS-IN-QUERY-F-Product}
  {&OPEN-BROWSERS-IN-QUERY-F-Policy}
  FRAME F-Policy:SENSITIVE = NO.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate Main-Dlg 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
ASSIGN ll_checkUniqueProd = FALSE
       LL_Manypolicies    = FALSE.
RUN UpdateProduct.
ASSIGN LC_RequestedProducts = "".

FOR EACH Prdrep WHERE Prdrep.Station_No = INTEGER(GC_STATION) 
                  AND Prdrep.Type       = "PR"  
                  AND Prdrep.Code2      = "XXX"  NO-LOCK :
    ASSIGN LC_RequestedProducts = Prdrep.Code1 + "," + LC_RequestedProducts.
END.

RUN CreateAgentBloc.
RUN UpdateAgt.

DO WITH FRAME F-PERSONS:

    ASSIGN rs-Persons.
    
    CASE rs-Persons:
        WHEN "MF" THEN DO:
            IF RS-Male:CHECKED AND RS-Female:CHECKED THEN
                LC_List = "M,F".
            ELSE
                IF RS-Female:CHECKED THEN
                    LC_List = "F".
                ELSE
                    IF RS-Male:CHECKED THEN
                        LC_List = "M".
                    ELSE LC_List = "M,F".       /*celine*/
        END.
        WHEN "O" THEN LC_List = "B,I,O".
        WHEN "J" THEN LC_List = "J". /*celine*/
        WHEN "*" THEN LC_List = "M,F,B,J,I,O".
    END CASE.

    ASSIGN F_LOCATION  Day1 Day2 Month1 Month2.

    IF Day1 = "" THEN
        ASSIGN LC_Day1 = "1".
    ELSE
        ASSIGN LC_day1 = Day1.  

    IF Day2 = "" THEN
        ASSIGN LC_Day2 = "31".
    ELSE
        ASSIGN LC_Day2 = Day2.

    IF Month1 = "" THEN
        ASSIGN LC_Month1 = "1".
    ELSE
        ASSIGN LC_Month1 = month-of-year(month1).

    IF Month2 = "" THEN
        ASSIGN LC_Month2 = "12".
    ELSE
        ASSIGN LC_Month2 = month-of-year(month2).
    
    ASSIGN LD_DOBFROM    = DATE(INT(LC_MONTH1),INT(LC_DAY1),YEAR(TODAY))
           LD_DOBTO      = DATE(INT(LC_MONTH2),INT(LC_DAY2),YEAR(TODAY)).
    
    IF LD_DOBFROM > LD_DOBTO  THEN ASSIGN LD_DOBFROM = DATE(INT(LC_MONTH1),INT(LC_DAY1),YEAR(TODAY) - 1)
                                          LL_LASTYEAR = TRUE.

    IF Age1 = 0 AND Age2 = 0 THEN
        LL_GetAge = FALSE.
    ELSE DO:
        LL_GetAge = TRUE.
        IF Age2 = 0 THEN
            Age2 = 100.
    END.
    IF LC_SINGLE = "" AND LC_MARRIED = "" AND LC_SEPARATED = "" THEN
        LC_MARITAL =  "1,2,3,4,5,9".
    ELSE LC_MARITAL = LC_SINGLE + "," + LC_MARRIED + "," + LC_SEPARATED.
    
    IF Wo_DOb:CHECKED = TRUE THEN
        LL_woDOb = TRUE.
    ELSE LL_woDOb = FALSE.
END.

DO WITH FRAME F-Product:
    ASSIGN Pol_From Pol_To 
           LC_From = (IF Pol_From = ? THEN DATE(01,01,1950) ELSE Pol_From)
           LC_To   = (IF Pol_To   = ? THEN DATE(01,01,2050) ELSE Pol_To).

    IF rs-uniqueprod:CHECKED    /*AND NUM-ENTRIES(LC_RequestedProducts) = 2 *//*one prod chosen*/ THEN ll_checkUniqueProd  = TRUE.
    IF rs-ManyPolicies:CHECKED /* AND NUM-ENTRIES(LC_RequestedProducts) = 2 */ /*one prod chosen*/ THEN LL_Manypolicies     = TRUE.
END.

DO WITH FRAME F-CLAIMS :
    ASSIGN First_Claim Settled_Claim Claim_From Claim_To First_Claim-Prod First_Claim-Sys
           LC_ClaimFrom = (IF Claim_From = ? THEN  LC_From ELSE Claim_From)
           LC_ClaimTo   = (IF Claim_To   = ? THEN  LC_To   ELSE Claim_To).
    IF NO_claims:CHECKED THEN ASSIGN Cb_Months.
END.

DO WITH FRAME F-Agent:
    IF rs-Stopped = 1 THEN
        LL_agtstatus = FALSE.
    ELSE ll_agtstatus = TRUE.
END.

DO WITH FRAME MAIN-DLG:
    ASSIGN SEND_BY WORD_MERGE .
END.

RUN LOOP.       
RUN SETPROGRESSBAR(0).

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetDescription Main-Dlg 
PROCEDURE GetDescription :
/*------------------------------------------------------------------------------
  Purpose:Get the description of the Period
  Parameters:  <none>
  Notes: INPUT P_Period AS Integer, Output P_Desc
------------------------------------------------------------------------------*/
DEF INPUT  PARAM P_Period    AS  INT.
DEF INPUT  PARAM P_Date      AS  DATE.
DEF OUTPUT PARAM P_Desc      AS  CHAR.

DEF VAR VEntiere AS INT.

CASE P_Period:
    WHEN -12 THEN
        ASSIGN P_DESC = "Year " + STRING(YEAR(P_Date),"9999").
    WHEN -6 THEN    
        ASSIGN P_DESC = STRING(YEAR(P_Date),"9999") + ", " + 
                       (IF MONTH(P_DATE) > 7 THEN "2nd" ELSE "1st") + " Half Year".
    WHEN -3 THEN    
        IF MONTH(P_DATE) > 7 THEN
            ASSIGN P_DESC = STRING(YEAR(P_Date),"9999") + ", " + 
                           (IF MONTH(P_DATE) > 9 THEN "4th" ELSE "3rd") + " Quarter".
        ELSE
            ASSIGN P_DESC = STRING(YEAR(P_Date),"9999") + ", " + 
                           (IF MONTH(P_DATE) > 3 THEN "2nd" ELSE "1st") + " Quarter".
    WHEN -1 THEN
        ASSIGN P_DESC = STRING(YEAR(P_Date),"9999") + "/" + STRING(MONTH(P_Date),"99")
                        + ", " + ENTRY(MONTH(P_DATE), 
                        "January,February,March,April,May,June,July,August,September,October,November,December",
                        ",").
END CASE.
RETURN "".   
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Initialisation Main-Dlg 
PROCEDURE Initialisation :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH PRODUCT NO-LOCK:
    CREATE PRDREP .
    ASSIGN PRDREP.Station_No    = INT(GC_Station)
           PRDREP.Type          = "PR"
           PRDREP.Code1         = PRODUCT.Product
           PRDREP.Code2         = PRODUCT.Product
           PRDREP.Description   = PRODUCT.Prod_Desc.
END. 
RELEASE Prdrep.

FOR EACH BRANCH NO-LOCK:
    CREATE PRDREP .
    ASSIGN PRDREP.Station_No    = INT(GC_Station)
           PRDREP.Type          = "BR"
           PRDREP.Code1         = BRANCH.Br_Code
           PRDREP.Code2         = BRANCH.Br_Code
           PRDREP.Description   = BRANCH.Eng_Desc.
END. 
RELEASE Prdrep.

FOR EACH ACCDEST NO-LOCK:
    CREATE PRDREP .
    ASSIGN PRDREP.Station_No    = INT(GC_Station)
           PRDREP.Type          = "AC"
           PRDREP.Code1         = ACCDEST.Acc_Dest
           PRDREP.Code2         = ACCDEST.Acc_Dest
           PRDREP.Description   = ACCDEST.Dest_Name.
END. 
RELEASE prdrep.

RUN Lib\GetCyRat.p(TODAY, "01", OUTPUT LD_Cur[1]).  /*CELINE 24-04-06*/
RUN Lib\GetCyRat.p(TODAY, "02", OUTPUT LD_Cur[2]).
RUN Lib\GetCyRat.p(TODAY, "03", OUTPUT LD_Cur[3]).

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LastChanges Main-Dlg 
PROCEDURE LastChanges :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*
1- Add Case : if policy not renewed and if policy expired.
   Changes in : - ValueChanged of rs-policy-a
                - All_Agents
                - All_ProdAgt
                - Available_Agents
   New Procedures : - AgtPol_Exp
                    - AgtPol_Ren
                    - All_Pol_Exp
                    - All_Pol_Ren
                    - Pol_Exp
                    - Pol_Ren
                    
2- Add gender "J" : - Procedure Generate 
                    - Procedue Loop
                    
3- Add All Agents and AgentName, AgtCode, AgentName + Code, AgentSeq : 
            - Procedure Personss
            - Mail.Doc
            - Procedure Loop
            
4- Fix Names : first letter in capital and the others not:
            - Procedure Personss
            
5- Add Phone No, Mobile and PoBox :
            - Procedure Personss
            - Procedure Loop
            - Mail.doc            
            
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Loop Main-Dlg 
PROCEDURE Loop :
/*------------------------------------------------------------------------------
  Purpose: this Procedure prepare the  csv(coma separated values)  text file    
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
 ASSIGN TxtFile.
END .

DEF BUFFER B-Location   FOR T-Location.
DEF BUFFER B-Profession FOR T-Profession.

DEF VAR LC_ExcProd  AS CHAR NO-UNDO. /*Products to be excluded*/
DEF VAR LC_ExcAgt   AS CHAR NO-UNDO. /*Agents to be excluded*/
DEF VAR i           AS INT  NO-UNDO.

RUN CheckIfOnlyPersons.

IF RETURN-VALUE = "" THEN DO:
    RUN OnlyPersons.
END.
ELSE DO:
    FIND FIRST B-PRDREP WHERE B-PRDREP.Station_No = INTEGER(GC_STATION)
                          AND B-PRDREP.Type = "AG" 
                          AND B-PRDREP.Code2 <> "XXX" NO-LOCK NO-ERROR. 
    IF AVAIL B-Prdrep THEN DO:  /* \ "not all agents".*/
        RUN  available_agents.
    END.
    ELSE DO:
        FIND FIRST B-PRDREP WHERE B-PRDREP.Station_No = INTEGER(GC_STATION)
                              AND B-PRDREP.Type = "PR"  
                              AND B-PRDREP.Code2 <> "XXX" NO-LOCK  NO-ERROR .
        IF NOT AVAIL B-prdrep THEN DO:
            RUN All_ProdAgt.
        END.
        ELSE DO:
            RUN all_agents.
        END.      
    END.
END.

IF Location_PINFILE <> ""  THEN DO:
    INPUT FROM VALUE(location_pinfile).
    REPEAT:
        CREATE T-Location.
        IMPORT T-Location.
    END.
    INPUT CLOSE.
    
    FOR EACH T-PERSONS:
        RUN SetProgressBar(1).
        FIND T-Location WHERE T-Location.Loc_Pin = T-PERSONS.T-PIN NO-ERROR.
        IF NOT AVAIL T-location  THEN DELETE T-PERSONS.
    END.       
END.

IF Profession_PINFILE <> ""  THEN DO:
    INPUT FROM VALUE(Profession_pinfile).
    REPEAT:
        CREATE T-Profession.
        IMPORT T-Profession.
    END.
    INPUT CLOSE.
    
    FOR EACH T-PERSONS:
        RUN SetProgressBar(1).
        FIND T-Profession WHERE T-Profession.Prof_pin = T-PERSONS.T-PIN NO-ERROR.
        IF NOT AVAIL T-Profession THEN DELETE T-PERSONS.
    END.       
END.

/*Exclusive cases*/
FOR EACH Prdrep WHERE Prdrep.Station_No = INT(GC_Station)
                  AND Prdrep.TYPE       = "PR"
                  AND Prdrep.Code2      = "YYY"  NO-LOCK :
    RUN SetProgressBar(1).
    ASSIGN LC_ExcProd = LC_ExcProd + "," + Prdrep.Code1.
END.
ASSIGN LC_ExcProd = SUBSTR(LC_ExcProd,2).

DO i = 1 TO NUM-ENTRIES(LC_ExcProd):
    FOR EACH T-Persons:
        RUN SetProgressBar(1).
        FIND FIRST Polcom WHERE Polcom.Pin         = T-Persons.T-Pin
                            AND POLCOM.Rec_Type    = "1"
                            AND Polcom.Product     = ENTRY(i,LC_ExcProd)
                            AND POLCOM.Status_Code = "I" USE-INDEX Holder NO-LOCK NO-ERROR.
        IF AVAIL Polcom  THEN DELETE T-PERSONS.
    END.
END.

FOR EACH Prdrep WHERE Prdrep.Station_No = INT(GC_Station)
                  AND Prdrep.TYPE       = "AG"
                  AND Prdrep.Code2      = "YYY"  NO-LOCK :
    RUN SetProgressBar(1).
    ASSIGN LC_ExcAgt= LC_ExcAgt + "," + Prdrep.Code1.
END.
ASSIGN LC_ExcAgt = SUBSTR(LC_ExcAgt,2).

DO i = 1 TO NUM-ENTRIES(LC_ExcAgt):
    FOR EACH T-Persons:
        RUN SetProgressBar(1).
        FIND FIRST Polcom WHERE Polcom.Pin     = T-Persons.T-Pin
                            AND Polcom.Agt_Code = ENTRY(i,LC_ExcAgt) USE-INDEX Holder NO-LOCK NO-ERROR.
        IF AVAIL Polcom  THEN DELETE T-PERSONS.
    END.
END.

OUTPUT TO VALUE(txtfile).
EXPORT DELIMITER "," "Title"  "FirstName"  "LastName"  "FatherName"  "NAME"  "Contact Address"  "Field1"  "Field2"  "Field3"  "CompanyName"  "Location"   "Mail or Fax"  "Phone"   "Mobile"   "PoBox"   "Fax\Mail"    "Attention"     "Pin"   "Product"   "Policy No"    "Agt Title"   "AGENT NAME"   "Agt FirstName"   "Agt Father"    "Agt Family"  "Agent Code"   "Agent Type"  "Agent Area"  "Agt Mobile"   "AgentSeq"   "Nbr of Policies"  "Total Premium in USD".

FOR EACH T-persons:
    EXPORT   DELIMITER ","  T-Title  T-First   T-Family   T-Father   T-CapName   T-Address   T-Adr1  T-Adr2  T-Adr3  T-CpnyName  T-Location   T-MailFax  T-Phone    T-Mobile    T-PoBox    T-Fax   T-Attention   T-Pin   T-Product  T-PolNo  T-AgtTitle  T-Agent  T-AgtFirst  T-AgtFather  T-AgtLast   T-AgtCode  T-AgtType  T-AgtArea  T-AgtMobile  T-Seq   T-NbrPolicies  T-TotalPrem.
END. /*fOR each*/
OUTPUT CLOSE.
RETURN  "" .
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE new_pol Main-Dlg 
PROCEDURE new_pol :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-POLCOM FOR POLCOM.

DO WITH FRAME F-Product:
    FOR EACH PRDREP WHERE PRDREP.Station_No = INT(GC_STATION)
                      AND PRDREP.Type = "AG"  
                      AND PRDREP.Code2 = "XXX" NO-LOCK,
        EACH POLCOM WHERE POLCOM.Agt_Code    = PRDREP.CODE1 
                      AND POLCOM.REC_TYPE    = "1"
                      AND polcom.status_code = "I" 
                      AND POLCOM.Issued     >= LC_From
                      AND POLCOM.Issued     <= LC_To
                      AND SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2) = "00" NO-LOCK,
        EACH AGENTS WHERE AGENTS.AGT_CODE = POLCOM.AGT_CODE
                      AND (LL_AGTSTATUS = FALSE OR AGENTS.AGT_STATUS = NO) NO-LOCK,
        EACH B-PRODUCT WHERE B-PRODUCT.Station_No = INTEGER(GC_STATION) 
                         AND B-PRODUCT.Type = "PR"  
                         AND B-PRODUCT.CODE1 = POLCOM.PRODUCT 
                         AND B-PRODUCT.Code2 = "XXX"  NO-LOCK ,           
        EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN 
                       AND LOOKUP(Persons.Gender ,LC_List ) > 0 NO-LOCK:
        
        /* EACH ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN 
                   and ADDRESS.Adr_Seq = PERSONS.Col_Adr no-lock,
        each location where location.loc_code = address.loc_code 
                    and (f_location = "" OR f_location = ADDRESS.Loc_Code) no-lock: */ 
        
        IF li_prm <> 0  THEN DO:
            RUN CHECK_Prm(Polcom.Issued,Polcom.Cur_Code,Polcom.Total_Premium).
            IF INT(RETURN-VALUE) < LI_Prm  THEN NEXT.
        END.

        IF First_Pol:CHECKED = YES THEN DO:
            FIND FIRST B-POLCOM WHERE B-POLCOM.PIN        = POLCOM.PIN 
                                 AND  B-POLCOM.REC_TYPE   = POLCOM.REC_TYPE 
                                 AND  B-Polcom.Pol_Serno <> Polcom.Pol_Serno NO-LOCK NO-ERROR.
            IF AVAIL B-POLCOM THEN NEXT.                      
        END.                            
        
        RUN CHECK_PERSONS(BUFFER PERSONS).
        IF RETURN-VALUE <> "" THEN NEXT.

        IF LL_CHECKUNIQUEPROD THEN DO:   /*CHECK BOX TO BE ADDED*/
            RUN CheckUniqueProd(INPUT PERSONS.PIN,INPUT POLCOM.PRODUCT,INPUT POLCOM.POL_SERNO).
            IF LC_RETURN = "Y" THEN NEXT.
        END.
        
        RUN AV_AGT_CLAIM. 
        RUN SETPROGRESSBAR(1).           
    END. /*FOR EACH*/
END. /*DO*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OnlyPersons Main-Dlg 
PROCEDURE OnlyPersons :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH Polcom WHERE Polcom.Rec_Type    = "1"
                  AND Polcom.STATUS_Code = "I" NO-LOCK ,
    EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN 
                   AND LOOKUP (Persons.Gender ,LC_List ) > 0 NO-LOCK : 
    RUN CHECK_PERSONS(BUFFER PERSONS).
    IF RETURN-VALUE <> "" THEN NEXT.
    
    RUN Personss(POLCOM.PIN,POLCOM.PRODUCT,POLCOM.POLICY_NO,POLCOM.AGT_CODE).        
    RUN SETPROGRESSBAR(1).   
END. /*FOR EACH*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PeriodCalculate Main-Dlg 
PROCEDURE PeriodCalculate :
/*------------------------------------------------------------------------------
  Purpose:  To Calcul the period    
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE personss Main-Dlg 
PROCEDURE personss :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE BUFFER C-PERSONS FOR PERSONS.

DEF INPUT PARAM PI_PIN   AS INT  NO-UNDO.
DEF INPUT PARAM PC_PROD  AS CHAR NO-UNDO.
DEF INPUT PARAM PI_POLNO AS INT  NO-UNDO.
DEF INPUT PARAM PC_AGT   AS CHAR NO-UNDO.

DEF VAR How-To-Send          AS CHAR NO-UNDO.
DEF VAR LC_Address           AS CHAR NO-UNDO.
DEF VAR AGENT_NAME           AS CHAR NO-UNDO.
DEF VAR LC_Loc               AS CHAR NO-UNDO.
DEF VAR LC_First             AS CHAR NO-UNDO. /*celine*/
DEF VAR LC_Father            AS CHAR NO-UNDO.
DEF VAR LC_Last              AS CHAR NO-UNDO.
DEF VAR LC_Title             AS CHAR NO-UNDO.
DEF VAR Agent_Seq            AS INT  NO-UNDO.
DEF VAR LC_AgtFirst          AS CHAR NO-UNDO.
DEF VAR LC_AgtFather         AS CHAR NO-UNDO.
DEF VAR LC_AgtLast           AS CHAR NO-UNDO.
DEF VAR AgtType              AS CHAR NO-UNDO.
DEF VAR AgtArea              AS CHAR NO-UNDO.
DEF VAR LC_CapName           AS CHAR NO-UNDO.  /*celine*/
DEF VAR LC_Adr1              AS CHAR NO-UNDO.
DEF VAR LC_Adr2              AS CHAR NO-UNDO.
DEF VAR LC_Adr3              AS CHAR NO-UNDO.
DEF VAR LC_AgtTitle          AS CHAR NO-UNDO. 
DEF VAR LC_Mobile            AS CHAR NO-UNDO.
DEF VAR LC_MailFax           AS CHAR NO-UNDO. /**/

ASSIGN LC_Name      = ""
       LC_Title     = ""
       LC_First     = ""
       LC_Father    = ""
       LC_Last      = ""
       Agent_Seq    = 0
       LC_CapName   = ""
       LC_AgtFirst  = ""
       LC_AgtFather = ""
       LC_AgtLast   = ""
       LC_MailFax   = "".

FIND AGENTS WHERE AGENTS.AGT_CODE = PC_Agt NO-LOCK NO-ERROR.
ASSIGN AgtType = Agents.Agt_Type  /*celine*/
       AgtArea = Agents.Agt_Area.
FIND G-PERSONS WHERE G-PERSONS.PIN = AGENTS.PIN NO-LOCK NO-ERROR.   /*celine*/
ASSIGN AGENT_NAME   = CAPS(G-PERSONS.FirstName) + " " + CAPS(G-PERSONS.Family) 
       LC_AgtFirst  = G-PERSONS.FirstName 
       LC_AgtFather = G-PERSONS.Father 
       LC_AgtLast   = G-PERSONS.Family
       LC_AgtTitle  = G-Persons.Per_Title
       LC_Mobile    = G-Persons.Mobile.  /*celine*/

IF Persons.Col_Adr <> 0  THEN
    FIND Address WHERE ADDRESS.PIN     = PERSONS.PIN 
                   AND ADDRESS.Adr_Seq = PERSONS.Col_Adr NO-LOCK NO-ERROR.
ELSE 
    FIND LAST Address WHERE ADDRESS.PIN = PERSONS.PIN  NO-LOCK NO-ERROR.

IF Persons.Email <> "" THEN ASSIGN LC_MailFax = Persons.Email.

IF NOT AVAIL Address AND SEND_by <> "e-Mail" THEN RETURN "Address not found".
IF AVAIL Address THEN DO: 
    ASSIGN LC_Address  = ADDRESS.Adr_Line1 + " " + ADDRESS.Adr_Line2 + " " + ADDRESS.Adr_Line3
           LC_Adr1     = ADDRESS.Adr_Line1
           LC_Adr2     = ADDRESS.Adr_Line2
           LC_Adr3     = ADDRESS.Adr_Line3
           LC_MailFax  = (IF LC_MailFax <> "" THEN LC_MailFax ELSE Address.Adr_Fax[1]).
    FIND Location WHERE Location.Loc_Code = Address.Loc_Code NO-LOCK NO-ERROR.
    IF AVAIL Location  THEN LC_Loc = LOCATION.Latin_Name  . 
END.

CASE SEND_BY:
    WHEN  "e-Mail"      THEN  how-to-send = (IF PERSONS.Email <> "" THEN PERSONS.Email ELSE "").  
    WHEN  "SMS"         THEN  how-to-send = (IF PERSONS.Mobile <> "" THEN PERSONS.Mobile ELSE "").
    WHEN  "Mail"        THEN  how-to-send = (IF Persons.email <> "" THEN persons.email ELSE (IF ADDRESS.Adr_Fax[1] <> "" THEN ADDRESS.Adr_Fax[1]  ELSE "")).
    WHEN  "Fax"         THEN  how-to-send = (IF ADDRESS.Adr_Fax[1] <> "" THEN ADDRESS.Adr_Fax[1] ELSE "") .
    WHEN  "Only Mail"   THEN  how-to-send = (IF lc_address = "" THEN "" ELSE lc_address).
    WHEN  "All"         THEN  how-to-send = (IF Persons.email <> "" THEN persons.email ELSE (IF ADDRESS.Adr_Fax[1] <> "" THEN ADDRESS.Adr_Fax[1]  ELSE (IF LC_address <> "" THEN LC_address ELSE ""))).
END CASE.

IF LL_Manypolicies = TRUE THEN RUN CheckIfManyPolicies(PI_Pin,OUTPUT LI_NbPolicies,OUTPUT LD_TotalPrem).

IF PERSONS.GENDER = "M" OR PERSONS.GENDER = "F"  OR PERSONS.GENDER = "J" THEN DO:                              
    FIND T-PERSONS WHERE T-PERSONS.T-PIN     = PERSONS.PIN 
                     AND T-Persons.T-AgtCode = PC_Agt NO-LOCK NO-ERROR.
    IF NOT AVAILABLE T-PERSONS /*AND how-to-send <> ""*/ /*Ghada's request*/ THEN DO:  
          /*celine*/
          ASSIGN LC_Name     = {INCL\FULLNAME.I}  /*PERSONS.FirstName + " " + PERSONS.Father +  " " + PERSONS.Family.*/
                 LC_Title    = Persons.Per_Title
                 LC_First    = PERSONS.FirstName
                 LC_Father   = PERSONS.Father
                 LC_Last     = PERSONS.Family
                 LC_CapName  = CAPS(Persons.FirstName) + " " + CAPS(PERSONS.Family). /*cel*/
          RUN ProperName(INPUT-OUTPUT LC_Title).
          RUN ProperName(INPUT-OUTPUT LC_First).
          RUN ProperName(INPUT-OUTPUT LC_Father).
          RUN ProperName(INPUT-OUTPUT LC_Last).
          RUN ProperName(INPUT-OUTPUT LC_Name).
          RUN ProperName(INPUT-OUTPUT LC_AgtFirst).
          RUN ProperName(INPUT-OUTPUT LC_AgtFather).
          RUN ProperName(INPUT-OUTPUT LC_AgtLast).
          /**/
          
          FIND LAST D-Persons WHERE D-Persons.T-PIN = PERSONS.PIN USE-INDEX T-Index NO-LOCK NO-ERROR.
          
          IF NOT AVAIL D-Persons THEN
              ASSIGN Agent_Seq = 1.
          ELSE ASSIGN Agent_Seq = D-Persons.T-Seq + 1.
         
          CREATE T-persons.
          ASSIGN   T-persons.T-Title       = LC_Title /*persons.per_title*/                                                                                                                  
                   T-persons.T-First       = LC_First /*PERSONS.FirstName*/                                                                                                                                                         
                   T-persons.T-Family      = LC_Last /*PERSONS.Family*/     
                   T-persons.T-Father      = LC_Father /*PERSONS.Father */
                   T-Persons.T-CapName     = LC_CapName /*cel*/
                   T-persons.T-Address     = LC_Address /*ADDRESS.Adr_Line1 + " " + ADDRESS.Adr_Line2 + " " + ADDRESS.Adr_Line3*/ 
                   T-Persons.T-Adr1        = LC_Adr1 /*cel*/
                   T-Persons.T-Adr2        = LC_Adr2 /*cel*/
                   T-Persons.T-Adr3        = LC_Adr3 /*cel*/
                   T-persons.T-cpnyname    = (IF AVAIL Address THEN ADDRESS.CoName ELSE "")
                   T-persons.T-Location    = Lc_Loc /*LOCATION.Latin_Name   */ 
                   T-Persons.T-MailFax     = LC_MailFax
                   T-persons.T-Phone       = Address.Adr_Phone[1] /*celine*/
                   T-persons.T-Mobile      = Persons.Mobile       /*celine*/
                   T-persons.T-PoBox       = Address.Adr_Pobox    /*celine*/
                   T-persons.T-Fax         = how-to-send   /*  "m.barakat@dq.com.lb"*/
                   T-persons.T-ATTENTION   = ""
                   T-persons.T-Pin         = Persons.Pin 
                   T-persons.T-PRODUCT     = PC_PROD
                   T-persons.T-POLNO       = PI_POLNO
                   T-Persons.T-AgtTitle    = LC_AgtTitle
                   T-persons.T-Agent       = Agent_Name /*celine*/
                   T-Persons.T-AgtFirst    = LC_AgtFirst
                   T-Persons.T-AgtFather   = LC_AgtFather
                   T-Persons.T-AgtLast     = LC_AgtLast
                   T-persons.T-AgtCode     = PC_Agt
                   T-Persons.T-AgtType     = AgtType
                   T-Persons.T-AgtArea     = AgtArea
                   T-Persons.T-AgtMobile   = LC_Mobile
                   T-persons.T-Seq         = Agent_Seq
                   T-Persons.T-NbrPolicies = LI_NbPolicies 
                   T-Persons.T-TotalPrem   = LD_TotalPrem.      /**/        
    END. /*IF not available*/
END.   
ELSE DO: 
    FIND FIRST Relations WHERE Relations.Pin =  Persons.Pin AND Relations.Relation = "C" NO-LOCK NO-ERROR.
    IF AVAILABLE Relations THEN DO:
        FOR EACH RELATIONS WHERE RELATIONS.PIN = PERSONS.PIN AND RELATIONS.RELATION = "C"  NO-LOCK:
             FIND C-PERSONS WHERE C-PERSONS.PIN = RELATIONS.TO_PIN NO-LOCK NO-ERROR.
             /*celine*/
             ASSIGN LC_Name     = C-PERSONS.FirstName + " " + C-PERSONS.Father +  " " + C-PERSONS.Family
                    LC_Title    = C-Persons.Per_Title
                    LC_First    = C-PERSONS.FirstName
                    LC_Father   = C-PERSONS.Father
                    LC_Last     = C-PERSONS.Family
                    LC_CapName  = CAPS(Persons.FirstName) + " " + CAPS(Persons.Family). /*celine*/
             RUN ProperName(INPUT-OUTPUT LC_Title).
             RUN ProperName(INPUT-OUTPUT LC_First).
             RUN ProperName(INPUT-OUTPUT LC_Father).
             RUN ProperName(INPUT-OUTPUT LC_Last).
             RUN ProperName(INPUT-OUTPUT LC_Name).
             RUN ProperName(INPUT-OUTPUT LC_AgtFirst).
             RUN ProperName(INPUT-OUTPUT LC_AgtFather).
             RUN ProperName(INPUT-OUTPUT LC_AgtLast).
             /**/
             FIND T-PERSONS WHERE T-PERSONS.T-PIN       = PERSONS.PIN 
                              AND T-Persons.T-AgtCode   = PC_Agt
                              AND T-PERSONS.T-ATTENTION = LC_NAME  NO-LOCK NO-ERROR.
             
             IF NOT AVAILABLE T-PERSONS /*AND how-to-send <> ""*/ /*Ghada's request*/ THEN DO:
                 FIND LAST D-Persons WHERE D-Persons.T-PIN = PERSONS.PIN USE-INDEX T-Index NO-LOCK NO-ERROR.
                 IF NOT AVAIL D-Persons THEN
                     ASSIGN Agent_Seq = 1.
                 ELSE ASSIGN Agent_Seq = D-Persons.T-Seq + 1 .
                 
                 CREATE T-Persons.
                 ASSIGN  T-persons.T-title       = LC_Title  /*PERSONS.Per_Title*/                                                                                                                  
                         T-persons.T-first       = LC_First  /*PERSONS.FirstName*/                                                                                                                                                         
                         T-persons.T-family      = LC_Last   /*PERSONS.Family*/
                         T-persons.T-father      = LC_Father /*PERSONS.Father*/ 
                         T-Persons.T-CapName     = LC_CapName /*cel*/
                         T-persons.T-address     = Lc_Address /*ADDRESS.Adr_Line1 + " " + ADDRESS.Adr_Line2 + " " + ADDRESS.Adr_Line3*/
                         T-Persons.T-Adr1        = LC_Adr1 /*cel*/
                         T-Persons.T-Adr2        = LC_Adr2 /*cel*/
                         T-Persons.T-Adr3        = LC_Adr3 /*cel*/
                         T-persons.T-cpnyname    = (IF AVAIL Address THEN ADDRESS.CoName ELSE "")
                         T-persons.T-location    = Lc_Loc /*LOCATION.Latin_Name */ 
                         T-Persons.T-MailFax     = LC_MailFax
                         T-persons.T-Phone       = Address.Adr_Phone[1] /*celine*/     
                         T-persons.T-Mobile      = Persons.Mobile       /*celine*/
                         T-persons.T-PoBox       = Address.Adr_Pobox    /*celine*/
                         T-persons.T-fax         = how-to-send  /*  "m.barakat@dq.com.lb"   */
                         T-persons.T-ATTENTION   = LC_NAME  
                         T-persons.T-Pin         = Persons.Pin 
                         T-persons.T-PRODUCT     = PC_PROD
                         T-persons.T-POLNO       = PI_POLNO
                         T-Persons.T-AgtTitle    = LC_AgtTitle
                         T-persons.T-Agent       = Agent_Name
                         T-Persons.T-AgtFirst    = LC_AgtFirst
                         T-Persons.T-AgtFather   = LC_AgtFather
                         T-Persons.T-AgtLast     = LC_AgtLast
                         T-persons.T-AgtCode     = PC_Agt
                         T-Persons.T-AgtType     = AgtType 
                         T-Persons.T-AgtArea     = AgtArea 
                         T-Persons.T-AgtMobile   = LC_Mobile
                         T-persons.T-Seq         = Agent_Seq 
                         T-Persons.T-NbrPolicies = LI_NbPolicies
                         T-Persons.T-TotalPrem   = LD_TotalPrem. /**/
             END. /*IF not available*/
        END. /*for each relations*/
    END. /*IF available relations*/
    ELSE DO:
          FIND T-PERSONS WHERE T-PERSONS.T-PIN = PERSONS.PIN
                           AND T-Persons.T-AgtCode = PC_Agt NO-LOCK NO-ERROR.
          IF NOT AVAILABLE T-PERSONS /*AND how-to-send <> ""*/ /*Ghada's request*/ THEN DO:  
              /*celine*/
              ASSIGN LC_Name    = {INCL\FULLNAME.I}  /* PERSONS.FirstName + " " + PERSONS.Father +  " " + PERSONS.Family.*/
                     LC_Title   = Persons.Per_Title
                     LC_First   = PERSONS.FirstName
                     LC_Father  = PERSONS.Father
                     LC_Last    = PERSONS.Family
                     LC_CapName = CAPS(Persons.FirstName) + " " + CAPS(Persons.Family).
              RUN ProperName(INPUT-OUTPUT LC_Title).
              RUN ProperName(INPUT-OUTPUT LC_First).
              RUN ProperName(INPUT-OUTPUT LC_Father).
              RUN ProperName(INPUT-OUTPUT LC_Last).
              RUN ProperName(INPUT-OUTPUT LC_Name).
              RUN ProperName(INPUT-OUTPUT LC_AgtFirst).
              RUN ProperName(INPUT-OUTPUT LC_AgtFather).
              RUN ProperName(INPUT-OUTPUT LC_AgtLast).
              /**/
             FIND LAST D-Persons WHERE D-Persons.T-PIN = PERSONS.PIN USE-INDEX T-Index NO-LOCK NO-ERROR.
             IF NOT AVAIL D-Persons THEN
                 ASSIGN Agent_Seq = 1.
             ELSE ASSIGN Agent_Seq = D-Persons.T-Seq + 1. 
             
             CREATE T-Persons.
             ASSIGN T-persons.T-Title       = LC_Title /*persons.per_title*/                                                                                                                 
                    T-persons.T-First       = LC_First /*PERSONS.FirstName*/                                                                                                                                                         
                    T-persons.T-Father      = LC_Father /*PERSONS.Father*/ 
                    T-persons.T-Family      = LC_Last /*PERSONS.Family */
                    T-Persons.T-CapName     = LC_CapName
                    T-persons.T-Address     = Lc_Address /*ADDRESS.Adr_Line1 + " " + ADDRESS.Adr_Line2 + " " + ADDRESS.Adr_Line3*/
                    T-Persons.T-Adr1        = LC_Adr1 /*cel*/
                    T-Persons.T-Adr2        = LC_Adr2 /*cel*/
                    T-Persons.T-Adr3        = LC_Adr3 /*cel*/
                    T-persons.T-cpnyname    = (IF AVAIL Address THEN ADDRESS.CoName ELSE "")
                    T-persons.T-Location    = Lc_Loc /* LOCATION.Latin_Name  */
                    T-Persons.T-MailFax     = LC_MailFax
                    T-persons.T-fax         = how-to-send /*  "m.barakat@dq.com.lb"*/
                    T-persons.T-ATTENTION   = ""
                    T-persons.T-Pin         = Persons.Pin 
                    T-persons.T-PRODUCT     = PC_PROD
                    T-persons.T-POLNO       = PI_POLNO
                    T-Persons.T-AgtTitle    = LC_AgtTitle
                    T-persons.T-Agent       = Agent_Name
                    T-Persons.T-AgtFirst    = LC_AgtFirst
                    T-Persons.T-AgtFather   = LC_AgtFather
                    T-Persons.T-AgtLast     = LC_AgtLast
                    T-persons.T-AgtCode     = PC_Agt
                    T-Persons.T-AgtType     = AgtType 
                    T-Persons.T-AgtArea     = AgtArea
                    T-Persons.T-AgtMobile   = LC_Mobile
                    T-persons.T-Seq         = Agent_Seq 
                    T-Persons.T-NbrPolicies = LI_NbPolicies 
                    T-Persons.T-TotalPrem   = LD_TotalPrem. /**/
                    /*T-AGENT     = agent_name.*/
          END. /*IF not available*/
    END. /*else DO*/
END.     /*IF gender*/ 

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pol-INC Main-Dlg 
PROCEDURE pol-INC :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   
    FOR EACH PRDREP WHERE PRDREP.Station_No = INTEGER(GC_STATION)
                      AND PRDREP.Type       = "AG"  
                      AND PRDREP.Code2      = "XXX" NO-LOCK,
        EACH AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 
                      AND (LL_AGTSTATUS   = FALSE OR AGENTS.AGT_STATUS = NO) NO-LOCK, /*NEW*/
        EACH POLCOM WHERE POLCOM.Agt_Code    = PRDREP.CODE1 
                      AND POLCOM.REC_TYPE    = "1"
                      AND polcom.status_code = "I"
                      AND POLCOM.Issued     >= LC_From
                      AND POLCOM.Issued     <= LC_To NO-LOCK,   
        EACH B-PRODUCT WHERE B-PRODUCT.Station_No = INT(GC_STATION) 
                         AND B-PRODUCT.TYPE       = "PR"  
                         AND B-PRODUCT.CODE1      = POLCOM.PRODUCT
                         AND B-PRODUCT.Code2      = "XXX"  NO-LOCK ,  
        EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN 
                       AND LOOKUP(Persons.Gender ,LC_List ) > 0 NO-LOCK : 
        
        /* EACH ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN 
                       and ADDRESS.Adr_Seq = PERSONS.Col_Adr no-lock,
        each location where location.loc_code = address.loc_code and
                          (f_location = "" OR f_location = ADDRESS.Loc_Code) no-lock:  */ 

        IF LI_Prm <> 0  THEN DO:
            RUN CHECK_Prm(Polcom.Issued,Polcom.Cur_Code,Polcom.Total_Premium).
            IF INT(RETURN-VALUE) < LI_Prm  THEN NEXT.
        END.

        RUN CHECK_PERSONS(BUFFER PERSONS).
        IF RETURN-VALUE <> "" THEN NEXT.

        IF LL_CHECKUNIQUEPROD THEN DO:   /*CHECK BOX TO BE ADDED*/
            RUN CheckUniqueProd(INPUT PERSONS.PIN,INPUT POLCOM.PRODUCT,INPUT POLCOM.POL_SERNO).
            IF LC_RETURN = "Y" THEN NEXT.
        END.
    /* END OF NEW */
        RUN AV_AGT_CLAIM.                                                                                                        
        RUN SETPROGRESSBAR(1).        
    END. /*FOR EACH*/
END. /*DO*/          
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pol_canc Main-Dlg 
PROCEDURE pol_canc :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME F-Product:

    DEF VAR I AS INT NO-UNDO.
    DEF BUFFER B-POLCOM FOR POLCOM.

    FOR EACH PRDREP WHERE PRDREP.Station_No = INTEGER(GC_STATION)
                      AND PRDREP.Type       = "AG"  
                      AND PRDREP.Code2      = "XXX" NO-LOCK,
        EACH POLCOM WHERE POLCOM.Agt_Code    = PRDREP.CODE1 
                      AND POLCOM.REC_TYPE    = "1"
                      and polcom.status_code = "C"
                      and POLCOM.Status_Date >= LC_From
                      and POLCOM.Status_Date <= LC_To  NO-LOCK,   
        EACH AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 
                      AND (LL_AGTSTATUS   = FALSE OR AGENTS.AGT_STATUS = NO) NO-LOCK,
        EACH B-PRODUCT WHERE B-PRODUCT.Station_No = INTEGER(GC_STATION) 
                         AND B-PRODUCT.Type  = "PR"  
                         AND B-PRODUCT.CODE1 = POLCOM.PRODUCT
                         AND B-PRODUCT.Code2 = "XXX"   NO-LOCK ,                    
        EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN 
                       AND LOOKUP(Persons.Gender ,LC_List ) > 0 NO-LOCK: 
        
        /* EACH ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN 
                       and ADDRESS.Adr_Seq = PERSONS.Col_Adr no-lock,
        each location where location.loc_code = address.loc_code and
                         (f_location = "" OR f_location = ADDRESS.Loc_Code) no-lock: */ 
        IF LI_Prm <> 0  THEN DO:
            RUN CHECK_Prm(Polcom.Issued,Polcom.Cur_Code,Polcom.Total_Premium).
            IF INT(RETURN-VALUE) < LI_Prm  THEN NEXT.
        END.

        IF Last_Pol:CHECKED = YES THEN DO:
            FIND FIRST B-Polcom WHERE B-POLCOM.PIN         = PERSONS.PIN 
                                  AND B-POLCOM.REC_TYPE    = "1"
                                  AND B-Polcom.Status_Code =  "I"  
                                  AND B-POLCOM.POL_SERNO   <> POLCOM.POL_SERNO NO-LOCK NO-ERROR.
            IF AVAILABLE B-POLCOM THEN NEXT.
        END.  

        IF REMAIN_POL:CHECKED = YES THEN DO:
            FOR EACH B-Polcom WHERE B-POLCOM.PIN         = PERSONS.PIN 
                                AND B-POLCOM.REC_TYPE    = "1"
                                AND B-Polcom.Status_Code =  "I"  
                                AND B-POLCOM.POL_SERNO   <> POLCOM.POL_SERNO NO-LOCK:
                ASSIGN i = i + 1 .
            END.   
            IF I <> 1 THEN NEXT.
        END.

        RUN CHECK_PERSONS(BUFFER PERSONS).
        IF RETURN-VALUE <> "" THEN NEXT.

        IF LL_CHECKUNIQUEPROD THEN DO:   /*CHECK BOX TO BE ADDED*/
            RUN CheckUniqueProd(INPUT PERSONS.PIN,INPUT POLCOM.PRODUCT,INPUT POLCOM.POL_SERNO).
            IF LC_RETURN = "Y" THEN NEXT.
        END.
        
        RUN Personss(POLCOM.PIN,POLCOM.PRODUCT,POLCOM.POLICY_NO,POLCOM.AGT_CODE).   
        RUN SETPROGRESSBAR(1).       
    END. /*FOR EACH*/
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Pol_Exp Main-Dlg 
PROCEDURE Pol_Exp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME F-Product:

    DEF VAR I AS INT NO-UNDO.
    DEF BUFFER B-POLCOM FOR POLCOM.

    FOR EACH PRDREP WHERE PRDREP.Station_No = INTEGER(GC_STATION)
                      AND PRDREP.Type       = "AG"  
                      AND PRDREP.Code2      = "XXX" NO-LOCK,
        EACH POLCOM WHERE POLCOM.Agt_Code    = PRDREP.CODE1 
                      AND POLCOM.REC_TYPE    = "1"
                      AND polcom.Status_Code = "X"
                      AND POLCOM.Expiry     >= LC_From /*celine*/
                      AND POLCOM.Expiry     <= LC_To NO-LOCK,   /*celine*/
        EACH AGENTS WHERE AGENTS.AGT_CODE    = PRDREP.CODE1 
                      AND (LL_AGTSTATUS = FALSE OR AGENTS.AGT_STATUS = NO) NO-LOCK,
        EACH B-PRODUCT WHERE B-PRODUCT.Station_No = INTEGER(GC_STATION) 
                         AND B-PRODUCT.Type = "PR"  
                         AND B-PRODUCT.CODE1 = POLCOM.PRODUCT
                         AND B-PRODUCT.Code2 = "XXX"   NO-LOCK ,                    
        EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN 
                       AND LOOKUP(Persons.Gender,LC_List ) > 0 NO-LOCK: 
        
        /* EACH ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN 
                   and ADDRESS.Adr_Seq = PERSONS.Col_Adr no-lock,
        each location where location.loc_code = address.loc_code and
                     (f_location = "" OR f_location = ADDRESS.Loc_Code) no-lock: */ 

        IF LI_Prm <> 0  THEN DO:
            RUN CHECK_Prm(Polcom.Issued,Polcom.Cur_Code,Polcom.Total_Premium).
            IF INT(RETURN-VALUE) < LI_Prm  THEN NEXT.
        END.

        IF Last_Pol:CHECKED = YES THEN DO:
            FIND FIRST B-Polcom WHERE B-POLCOM.PIN         = PERSONS.PIN 
                                  AND B-POLCOM.REC_TYPE    = "1"
                                  AND B-Polcom.Status_Code =  "I"  
                                  AND B-POLCOM.POL_sERNO   <> POLCOM.POL_SERNO NO-LOCK NO-ERROR.
            IF AVAILABLE B-POLCOM THEN NEXT.
        END.

        IF REMAIN_POL:CHECKED = YES THEN DO:
            FOR EACH B-Polcom WHERE B-POLCOM.PIN         = PERSONS.PIN 
                                AND B-POLCOM.REC_TYPE    = "1"
                                AND B-Polcom.Status_Code =  "I"  
                                AND B-POLCOM.POL_SERNO   <> POLCOM.POL_SERNO NO-LOCK:
                ASSIGN i = i + 1 .
            END.   
            IF I <> 1 THEN NEXT.
        END.

        RUN CHECK_PERSONS(BUFFER PERSONS).
        IF RETURN-VALUE <> "" THEN NEXT.
        
        IF LL_CHECKUNIQUEPROD THEN DO:   /*CHECK BOX TO BE ADDED*/
            RUN CheckUniqueProd(INPUT PERSONS.PIN,INPUT POLCOM.PRODUCT,INPUT POLCOM.POL_SERNO).
            IF LC_RETURN = "Y" THEN NEXT.
        END.
        
        RUN Personss(POLCOM.PIN,POLCOM.PRODUCT,POLCOM.POLICY_NO,POLCOM.AGT_CODE).   
        RUN SETPROGRESSBAR(1).       
    END. /*FOR EACH*/
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pol_prod Main-Dlg 
PROCEDURE pol_prod :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:

    FOR EACH PRODUCT NO-LOCK,
        EACH POLCOM WHERE Polcom.Product   = Product.Product
                      AND POLCOM.REC_TYPE  = "1" 
                      AND POLCOM.Issued   >= LC_From
                      AND POLCOM.Issued   <= LC_To NO-LOCK,   
        EACH AGENTS WHERE AGENTS.AGT_CODE = POLCOM.AGT_CODE
                      AND (LL_AGTSTATUS = FALSE OR AGENTS.AGT_STATUS = NO) NO-LOCK,
        EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN 
                      AND LOOKUP(Persons.Gender ,LC_List ) > 0 NO-LOCK: 
        
        /* EACH ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN 
                   and ADDRESS.Adr_Seq = PERSONS.Col_Adr no-lock,
        each location where location.loc_code = address.loc_code and 
                        (f_location = "" OR f_location = ADDRESS.Loc_Code) no-lock: */ 
        
        IF LI_Prm <> 0  THEN DO:
            RUN CHECK_Prm(Polcom.Issued,Polcom.Cur_Code,Polcom.Total_Premium).
            IF INT(RETURN-VALUE) < li_prm  THEN NEXT.
        END.

        RUN CHECK_PERSONS(BUFFER PERSONS).
        IF RETURN-VALUE <> "" THEN NEXT.

        IF LL_CHECKUNIQUEPROD THEN DO:   /*CHECK BOX TO BE ADDED*/
            RUN CheckUniqueProd(INPUT PERSONS.PIN,INPUT POLCOM.PRODUCT,INPUT POLCOM.POL_SERNO).
            IF LC_RETURN = "Y" THEN NEXT.
        END.
        IF POLCOM.STATUS_CODE <> "C" THEN 
            RUN AV_AGT_CLAIM.
        ELSE
            RUN Personss(POLCOM.PIN,POLCOM.PRODUCT,POLCOM.POLICY_NO,POLCOM.AGT_CODE).   
      
        RUN SETPROGRESSBAR(1).       
    END. /*FOR EACH*/
END. /*DO*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Pol_Ren Main-Dlg 
PROCEDURE Pol_Ren :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME F-Product:

    DEF VAR I AS INT NO-UNDO.
    DEF BUFFER B-POLCOM FOR POLCOM.

    FOR EACH PRDREP WHERE PRDREP.Station_No = INTEGER(GC_STATION)
                      AND PRDREP.Type       = "AG" 
                      AND PRDREP.Code2      = "XXX" NO-LOCK,
        EACH POLCOM WHERE POLCOM.Agt_Code       = PRDREP.CODE1 
                      AND POLCOM.REC_TYPE       = "1"
                      AND Polcom.Status_Code    = "I"                        
                      AND Polcom.NEXT_Premium  >= LC_From   
                      AND POLCOM.NEXT_Premium  <= LC_To     
                      AND POLCOM.Expiry        <= LC_To
                      AND Polcom.Next_Premium   = Polcom.Expiry NO-LOCK, 
        EACH AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 
                      AND (LL_AGTSTATUS = FALSE OR AGENTS.AGT_STATUS = NO) NO-LOCK,
        EACH B-PRODUCT WHERE B-PRODUCT.Station_No = INTEGER(GC_STATION) 
                        AND B-PRODUCT.TYPE  = "PR"  
                        AND B-PRODUCT.CODE1 = POLCOM.PRODUCT
                        AND B-PRODUCT.Code2 = "XXX"   NO-LOCK ,                    
        EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN 
                       AND LOOKUP(Persons.Gender ,LC_List ) > 0 NO-LOCK: 
        
        /* EACH ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN 
                   and ADDRESS.Adr_Seq = PERSONS.Col_Adr no-lock,
        each location where location.loc_code = address.loc_code and
                     (f_location = "" OR f_location = ADDRESS.Loc_Code) no-lock: */ 

        IF LI_Prm <> 0  THEN DO:
            RUN CHECK_Prm(Polcom.Issued,Polcom.Cur_Code,Polcom.Total_Premium).
            IF INT(RETURN-VALUE) < li_prm  THEN NEXT.
        END.

        IF Last_Pol:CHECKED = YES THEN DO:
            FIND FIRST B-Polcom WHERE B-POLCOM.PIN         = PERSONS.PIN 
                                  AND B-POLCOM.REC_TYPE    = "1"
                                  AND B-Polcom.Status_Code =  "I"  
                                  AND B-POLCOM.POL_sERNO   <> POLCOM.POL_SERNO NO-LOCK NO-ERROR.
            IF AVAILABLE B-POLCOM THEN NEXT.
        END. 

        IF REMAIN_POL:CHECKED = YES THEN DO:
            FOR EACH B-Polcom WHERE B-POLCOM.PIN         = PERSONS.PIN 
                                AND B-POLCOM.REC_TYPE    = "1"
                                AND B-Polcom.Status_Code =  "I"  
                                AND B-POLCOM.POL_SERNO   <> POLCOM.POL_sERNO NO-LOCK:
                ASSIGN i = i + 1 .
            END.   
            IF I <> 1 THEN NEXT.
        END.

        RUN CHECK_PERSONS(BUFFER PERSONS).
        IF RETURN-VALUE <> "" THEN NEXT.
        
        IF LL_CHECKUNIQUEPROD THEN DO:   /*CHECK BOX TO BE ADDED*/
            RUN CheckUniqueProd(INPUT PERSONS.PIN,INPUT POLCOM.PRODUCT,INPUT POLCOM.POL_SERNO).
            IF LC_RETURN = "Y" THEN NEXT.
        END.
        
        RUN Personss(POLCOM.PIN,POLCOM.PRODUCT,POLCOM.POLICY_NO,POLCOM.AGT_CODE).   
        RUN SETPROGRESSBAR(1).       
    END. /*FOR EACH*/
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProperName Main-Dlg 
PROCEDURE ProperName :
/* Convert the first character of a name into caps and the others into small characters */

DEF INPUT-OUTPUT PARAM P_String AS CHAR NO-UNDO.

DEF VAR i          AS INT  NO-UNDO.
DEF VAR LC_Token   AS CHAR NO-UNDO.
DEF VAR LC_String  AS CHAR NO-UNDO.

IF TRIM(P_String) <> "" THEN DO:
   ASSIGN LC_String = "".
   DO i = 1 TO NUM-ENTRIES (P_String , " "):
      IF ENTRY(i, P_String, " ") <> " " 
         THEN ASSIGN LC_Token   = ENTRY(i, P_String, " ")
                     LC_String = LC_String + 
                                 CAPS(SUBSTR(LC_Token, 1, 1)) +
                                 LC(SUBSTR(LC_Token, 2)) + " ".
   END.
   P_String = TRIM(LC_String).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetAllClear Main-Dlg 
PROCEDURE SetAllClear :
/*------------------------------------------------------------------------------
  Purpose: To clear the prdrep,                             
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "DT".
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "PR".
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "BR".
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "AG".
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "AC".
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "AT".
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "AA".
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Main-Dlg 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Note: IF iIncrementValue = 0 THEN Reser P-Bar to 0.
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.
DO WITH FRAME Main-Dlg:
   IF iIncrementValue = 0 THEN
      ASSIGN LC_STATUS   = "Wait..."
             pb_nrecORds = 0.
   ELSE
      ASSIGN PB_NRecORds = PB_NRecORds + iIncrementValue.
      
   IF PB_NRecORds MODULO 5 = 0 THEN DO:
      LC_STATUS = LC_STATUS + ">".
      DISPLAY LC_STATUS.
      IF LENGTH(LC_STATUS) > 65 THEN 
         LC_STATUS = "".
   END.
      
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTitle Main-Dlg 
PROCEDURE SetTitle :
/*------------------------------------------------------------------------------
  Purpose: sets the Title of the Xls file           
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateAgt Main-Dlg 
PROCEDURE UpdateAgt :
/*------------------------------------------------------------------------------
  Purpose: Update PRDREP File fOR Type "AG"
  Parameters:  <none>
  Notes: 
------------------------------------------------------------------------------*/
DEF BUFFER B-PRDREP FOR PRDREP.

DO WITH FRAME F-AGENT:
    ASSIGN AgtCode rsAgt LC_AGTCODE.

    /******************************************* IF AGENT ******************************************************/
    IF rsFOR-2 = 1 AND TRIM(AGTCODE:SCREEN-VALUE) = "" AND INTEGER(RSAGT) = 1 THEN DO:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK :
             ASSIGN PRDREP.CODE2       = "XXX"
                    PRDREP.DESCRIPTION = "All Agents". 
        END.  
    END.
    
    IF rsFOR-2 = 1 AND TRIM(AGTCODE:SCREEN-VALUE) <> "" AND INTEGER(RSAGT) = 1 THEN DO:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK :
            IF PrdRep.Code2 = TRIM(AgtCode:SCREEN-VALUE) THEN
                ASSIGN PRDREP.CODE2       = "XXX"
                       PRDREP.DESCRIPTION = TRIM(AgtCode:SCREEN-VALUE) /*"All Agents"*/ .
             ELSE 
                ASSIGN PRDREP.CODE2 = "".  
        END.
    END.

    /*cel*/  /*to Exclude yyy*/
    IF rsFOR-2 = 1 AND TRIM(AgtCode:SCREEN-VALUE) = "" 
                   AND INTEGER(RSAGt) = 2 THEN DO:
        
        FIND FIRST PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station)
                            AND PRDREP.TYPE = "AG" 
                            AND (PRDREP.Code2 = "XXX" OR PRDREP.Code2 = "YYY") NO-LOCK NO-ERROR.
        IF NOT AVAIL PRDREP THEN DO:
            FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station)
                            AND PRDREP.TYPE = "AG" :
                ASSIGN PRDREP.Code2 = "XXX".
            END.
        END.
        ELSE DO:
            FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station)
                              AND PRDREP.TYPE = "AG" 
                              AND PRDREP.Code2 = "" SHARE-LOCK :
                ASSIGN PRDREP.CODE2       = "YYY".
            END.
        END.
    END.
    /**/

    /***************************************** IF AGT TYPE *****************************************************/
    IF rsFOR-2 = 2 AND TRIM(AGTCODE:SCREEN-VALUE) <> "" AND INTEGER(RSAGT) = 1 THEN DO:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
            FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
            IF AVAILABLE AGENTS AND AGENTS.AGT_TYPE = TRIM(AGTCODE:SCREEN-VALUE) THEN 
                ASSIGN PRDREP.CODE2 = "XXX" 
                       PRDREP.DESCRIPTION = TRIM(LC_AGTCODE:SCREEN-VALUE).
            ELSE  PRDREP.CODE2 = "".    
        END.
    END.
      
    IF rsFOR-2 = 2 AND TRIM(AGTCODE:SCREEN-VALUE) = "" AND INTEGER(RSAGT) = 2 THEN DO:
        
        FIND FIRST PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station)
                            AND PRDREP.TYPE = "AG" 
                            AND (PRDREP.Code2 = "XXX" OR PRDREP.Code2 = "YYY") NO-LOCK NO-ERROR.
        IF NOT AVAIL PRDREP THEN DO:
            FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station)
                            AND PRDREP.TYPE = "AG" :
                ASSIGN PRDREP.Code2 = "XXX".
            END.
        END.
        ELSE DO:
            FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
                FIND AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAIL Agents THEN DO:
                    FIND FIRST B-Prdrep WHERE B-PRDREP.STATION_NO = INTEGER(GC_Station)
                                          AND B-PRDREP.TYPE = "AT"
                                          AND B-PRDREP.CODE1 = AGENTS.AGT_TYPE NO-LOCK NO-ERROR.
                    IF AVAIL B-PRDREP THEN DO:
                        IF B-PRDREP.CODE2 = "" THEN
                            ASSIGN PRDREP.CODE2       = "YYY" /*Not to select*/
                                   PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
                        ELSE
                            ASSIGN PRDREP.CODE2       = B-PRDREP.CODE2    /*if XXX to select else leave*/
                                   PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
                    END.
                    ELSE
                        ASSIGN PRDREP.CODE2 = ""
                               PRDREP.CODE1 = "".                
                END.
            END.
        END.
    END.

    /************************************************ IF AGT AREA **********************************************/
    
    IF rsFOR-2 = 3 and Trim(AGTCODE) <> "" and integer(RSAGT) = 1 THEN DO:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
            FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
            IF AVAILABLE AGENTS AND AGENTS.AGT_AREA = TRIM(AGTCODE) THEN 
                ASSIGN PRDREP.CODE2 = "XXX" 
                       PRDREP.DESCRIPTION = TRIM(LC_AGTCODE).
            ELSE ASSIGN PRDREP.CODE2 = "".    
        END.
    END.
       
    IF rsFOR-2 = 3 and Trim(AGTCODE) = "" and integer(RSAGT) = 2 THEN DO:
        
        FIND FIRST PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station)
                            AND PRDREP.TYPE = "AG" 
                            AND (PRDREP.Code2 = "XXX" OR PRDREP.Code2 = "YYY") NO-LOCK NO-ERROR.
        IF NOT AVAIL PRDREP THEN DO:
            FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station)
                            AND PRDREP.TYPE = "AG" :
                ASSIGN PRDREP.Code2 = "XXX".
            END.
        END.
        ELSE DO:
            FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
                FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAIL Agents THEN DO:
                    FIND FIRST B-Prdrep WHERE B-PRDREP.STATION_NO = INTEGER(GC_Station)
                                          AND B-PRDREP.TYPE = "AA"
                                          AND B-PRDREP.CODE1 = AGENTS.AGT_AREA NO-LOCK NO-ERROR.
                    IF AVAIL B-PRDREP THEN DO:
                        IF B-PRDREP.CODE2 = "" THEN
                            ASSIGN PRDREP.CODE2       = "YYY" /*Not to select*/
                                   PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
                        ELSE
                            ASSIGN PRDREP.CODE2       = B-PRDREP.CODE2    /*if XXX to select else leave*/
                                   PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
                    END.
                    ELSE
                        ASSIGN PRDREP.CODE2 = ""
                               PRDREP.CODE1 = "".                
                END.   
            END.
        END.
    END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateAgtOld Main-Dlg 
PROCEDURE UpdateAgtOld :
/*------------------------------------------------------------------------------
  Purpose: Update PRDREP File fOR Type "AG"
  Parameters:  <none>
  Notes: 
------------------------------------------------------------------------------*/
DEF BUFFER B-PRDREP FOR PRDREP.

DO WITH FRAME F-AGENT:
ASSIGN agtcode rsagt LC_AGTCODE.

/******************************************* IF AGENT ******************************************************/
IF rsFOR-2 = 1 and Trim(AGTCODE) = "" and integer(RSAGT) = 1 THEN DO:
    UPDATE PRDREP SET PRDREP.CODE2 = "XXX", PRDREP.DESCRIPTION = "All Agents" 
          WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG". 
End.

IF rsFOR-2 = 1 and Trim(AGTCODE) <> "" THEN DO:
    FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK :
        IF PRDREP.CODE1 <> Trim(AGTCODE) THEN                
            PRDREP.CODE2 = "".
        ELSE     
            PRDREP.CODE2 = "XXX"  .
    END.
END.

IF rsFOR-2 = 1 and Trim(AGTCODE) = "" and integer(RSAGT) = 2 THEN DO:
    FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK :
        IF PRDREP.CODE2 <> "XXX" THEN                
            PRDREP.CODE2 = "".
    END.
END.

/***************************************** IF AGT TYPE *****************************************************/

IF rsFOR-2 = 2 and Trim(AGTCODE) <> "" and integer(RSAGT) = 1 THEN DO:
    FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
        FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
        IF AVAILABLE AGENTS AND AGENTS.AGT_TYPE = TRIM(AGTCODE:SCREEN-VALUE) THEN 
            ASSIGN PRDREP.CODE2 = "XXX" /*TRIM(AGTCODE:SCREEN-VALUE)*/
                   PRDREP.DESCRIPTION = TRIM(LC_AGTCODE:SCREEN-VALUE).
        ELSE  PRDREP.CODE2 = "".    
    END.
END.
  
IF rsFOR-2 = 2 and Trim(AGTCODE) = "" and integer(RSAGT) = 2 THEN DO:
    FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
        FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
        IF AVAILABLE AGENTS THEN DO:
            FOR EACH b-PRDREP WHERE b-PRDREP.STATION_NO = INTEGER(GC_Station)
                                AND B-PRDREP.TYPE = "AT" 
                                and b-prdrep.code2 = "XXX" no-lock:
                IF AGENTS.AGT_TYPE = b-prdrep.code1 THEN DO:
                    ASSIGN PRDREP.CODE2       = "XXX" 
                           PRDREP.DESCRIPTION = TRIM(LC_AGTCODE:SCREEN-VALUE).
                END.
                ELSE ASSIGN PRDREP.CODE2 = "".
            END.
        END.   
    END.
END.
   
/************************************************ IF AGT AREA **********************************************/

IF rsFOR-2 = 3 and Trim(AGTCODE) <> "" and integer(RSAGT) = 1 THEN DO:
    FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
        FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
        IF AVAILABLE AGENTS AND AGENTS.AGT_AREA = TRIM(AGTCODE) THEN 
            ASSIGN PRDREP.CODE2 = "XXX" /*TRIM(AGTCODE)*/
                   PRDREP.DESCRIPTION = TRIM(LC_AGTCODE).
        ELSE ASSIGN PRDREP.CODE2 = "".    
    END.
END.
   
IF rsFOR-2 = 3 and Trim(AGTCODE) = "" and integer(RSAGT) = 2 THEN DO:
    FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
        FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
        IF AVAILABLE AGENTS THEN DO:
            FOR EACH b-PRDREP WHERE b-PRDREP.STATION_NO = INTEGER(GC_Station)
                                AND B-PRDREP.TYPE = "AA" 
                                and b-prdrep.code2 = "XXX" no-lock:
                IF AGENTS.AGT_AREA = b-prdrep.code1 THEN DO:
                    ASSIGN PRDREP.CODE2       = "XXX" 
                           PRDREP.DESCRIPTION = TRIM(LC_AGTCODE:SCREEN-VALUE).
                END.
                ELSE ASSIGN PRDREP.CODE2 = "". 
            END.
        END.   
    END.
END.
/**** Update the XXX codes *****/
/*
UPDATE PRDREP SET PRDREP.DESCRIPTION = "Others" 
       WHERE PRDREP.STATION_NO = INTEGER(GC_STATION) AND PRDREP.TYPE = "AG" AND PRDREP.CODE2 = "XXX".

UPDATE PRDREP SET PRDREP.DESCRIPTION = "Others" 
       WHERE PRDREP.STATION_NO = INTEGER(GC_STATION) AND PRDREP.TYPE = "PR" AND PRDREP.CODE2 = "XXX".
  */
   
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE updatepersons Main-Dlg 
PROCEDURE updatepersons :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME F-PERSONS:

    CASE  rs-persons:        
    WHEN  "MF"  THEN 
         ASSIGN  Day1:SENSITIVE          = YES
                 Day2:SENSITIVE          = YES
                 Month1:SENSITIVE        = YES
                 Month2:SENSITIVE        = YES
                 RS-Male:SENSITIVE       = YES
                 RS-Female:SENSITIVE     = YES
                 RS-SINGLE:SENSITIVE     = YES
                 RS-married:SENSITIVE    = YES
                 RS-SEPARATED:SENSITIVE  = YES
                 Age1:SENSITIVE          = YES
                 Age2:SENSITIVE          = YES
                 F_profession:SENSITIVE  = YES
                 WO_DOb:SENSITIVE        = YES. 
    OTHERWISE
        ASSIGN Day1:SENSITIVE            = NO
               Day2:SENSITIVE            = NO
               Month1:SENSITIVE          = NO
               Month2:SENSITIVE          = NO
               RS-Male:SENSITIVE         = NO
               RS-Female:SENSITIVE       = NO
               rs-Male:CHECKED           = NO
               rs-Female:CHECKED         = NO
               RS-SINGLE:SENSITIVE       = NO
               RS-married:SENSITIVE      = NO
               RS-SEPARATED:SENSITIVE    = NO
               RS-SINGLE:CHECKED         = NO
               RS-married:CHECKED        = NO
               RS-SEPARATED:CHECKED      = NO
               LC_SINGLE                 = ""
               LC_MARRIED                = ""
               LC_SEPARATED              = ""
               Age1:SENSITIVE            = NO
               Age2:SENSITIVE            = NO
               Age1                      = 0
               Age2                      = 0
               Age1:SCREEN-VALUE         = "0"
               Age2:SCREEN-VALUE         = "0"
               Day1                      = ""
               Day2                      = ""
               Month1                    = ""
               Month2                    = ""
               F_profession:SENSITIVE   = NO
               F_PROFESSION              = ""
               F_PROFESSION:SCREEN-VALUE = ""
               WO_DOb:SENSITIVE          = NO
               WO_DOb:CHECKED            = NO.
    END CASE.             
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE updatepolicy Main-Dlg 
PROCEDURE updatepolicy :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME F-Product:

    CASE rs-policy:      
        WHEN "N"  THEN 
             ASSIGN First_Pol:SENSITIVE   = YES
                    Last_Pol:SENSITIVE    = NO 
                    Last_Pol:CHECKED      = NO
                    Remain_Pol:SENSITIVE  = NO 
                    Remain_Pol:CHECKED    = NO.
        WHEN "C"  THEN 
             ASSIGN First_Pol:SENSITIVE   = NO
                    First_Pol:CHECKED     = NO  
                    Last_Pol:SENSITIVE    = YES
                    Remain_Pol:SENSITIVE  = YES.

        WHEN "X"  THEN 
             ASSIGN First_Pol:SENSITIVE   = NO
                    Last_Pol:SENSITIVE    = NO
                    Remain_Pol:SENSITIVE  = NO
                    First_Pol:CHECKED     = NO
                    Last_Pol:CHECKED      = NO
                    Remain_Pol:CHECKED    = NO.

         WHEN "R"  THEN
             ASSIGN First_Pol:SENSITIVE   = NO
                    Last_Pol:SENSITIVE    = NO
                    Remain_Pol:SENSITIVE  = NO
                    First_Pol:CHECKED     = NO
                    Last_Pol:CHECKED      = NO
                    Remain_Pol:CHECKED    = NO.
         
         WHEN  "I" OR  WHEN "*"  THEN
             ASSIGN First_Pol:SENSITIVE   = NO
                    Last_Pol:SENSITIVE    = NO
                    Remain_Pol:SENSITIVE  = NO
                    First_Pol:CHECKED     = NO
                    Last_Pol:CHECKED      = NO
                    Remain_Pol:CHECKED    = NO.
    END CASE. 
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateProduct Main-Dlg 
PROCEDURE UpdateProduct :
/*------------------------------------------------------------------------------
  Purpose: Update PRDREP File fOR Type "PR"
  Parameters:  <none>
  Notes: 
------------------------------------------------------------------------------*/
DEF BUFFER B-PRDREP FOR PRDREP.

DO WITH FRAME F-PRODUCT:
    ASSIGN  Product rsProduct.  

    /*************************************** IF PRODUCT *********************************************************/
    IF rsFOR = 1 AND TRIM(Product:SCREEN-VALUE) = "" 
                 AND INTEGER(RSProduct:SCREEN-VALUE) = 1 THEN DO:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK :
            ASSIGN PRDREP.CODE2       = "XXX"
                   PRDREP.DESCRIPTION = "All Products". 
        END.                                           
    END.
    IF rsFOR = 1 AND TRIM(Product:SCREEN-VALUE) <> "" 
                 AND INTEGER(RSProduct:SCREEN-VALUE) = 1 THEN DO:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK :
             IF Prdrep.Code2 = TRIM(product:SCREEN-VALUE) THEN
                 ASSIGN PRDREP.CODE2       = "XXX"
                        PRDREP.DESCRIPTION = "All Products".
             ELSE 
                 ASSIGN PRDREP.CODE2 = "".       
        END.                                           
    END.
    /*cel*/  /*to Exclude yyy*/
    IF rsFOR = 1 AND TRIM(Product:SCREEN-VALUE) = "" 
                 AND INTEGER(RSProduct:SCREEN-VALUE) = 2 THEN DO:
        FIND FIRST PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station)
                            AND PRDREP.TYPE = "PR" 
                            AND (PRDREP.Code2 = "XXX" OR PRDREP.Code2 = "YYY") NO-LOCK NO-ERROR.
        IF NOT AVAIL PRDREP THEN DO:
            FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station)
                            AND PRDREP.TYPE = "PR" :
                ASSIGN PRDREP.Code2 = "XXX".
            END.
        END.
        ELSE DO:
            FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station)
                              AND PRDREP.TYPE = "PR" 
                              AND PRDREP.Code2 = "" SHARE-LOCK :
                ASSIGN PRDREP.CODE2       = "YYY".
            END.
        END.
    END.
    /**/

    /***************************************** IF BRANCH ********************************************************/

    IF rsFOR = 2 AND TRIM(Product:SCREEN-VALUE) = ""
                 AND INT(RSProduct:SCREEN-VALUE) = 2 THEN DO:
        
        FIND FIRST PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station)
                            AND PRDREP.TYPE = "PR" 
                            AND (PRDREP.Code2 = "XXX" OR PRDREP.Code2 = "YYY") NO-LOCK NO-ERROR.
        IF NOT AVAIL PRDREP THEN DO:
            FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station)
                            AND PRDREP.TYPE = "PR" :
                ASSIGN PRDREP.Code2 = "XXX".
            END.
        END.
        ELSE DO:
            FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK:
           
                FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAIL Product THEN DO:
                    FIND FIRST B-Prdrep WHERE B-PRDREP.STATION_NO = INTEGER(GC_Station)
                                          AND B-PRDREP.TYPE = "BR"
                                          AND B-PRDREP.CODE1 = PRODUCT.BR_CODE NO-LOCK NO-ERROR.
                    IF AVAIL B-PRDREP THEN DO:
                        IF B-PRDREP.CODE2 = "" THEN
                            ASSIGN PRDREP.CODE2       = "YYY" /*Not to select*/
                                   PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
                        ELSE
                            ASSIGN PRDREP.CODE2       = B-PRDREP.CODE2    /*if XXX to select else leave*/
                                   PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
                    END.
                    ELSE ASSIGN PRDREP.CODE2 = ""
                               PRDREP.CODE1 = "".                
                END.
            END.
        END.
    END.

    IF rsFOR = 2 AND TRIM(Product:SCREEN-VALUE) <> ""
                 AND INTEGER(RSProduct:SCREEN-VALUE) = 1 THEN DO:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK:
            FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
            IF AVAILABLE PRODUCT AND PRODUCT.BR_CODE = TRIM(PRODUCT:SCREEN-VALUE) THEN 
                ASSIGN PRDREP.CODE2 = "XXX" /*TRIM(PRODUCT:SCREEN-VALUE)*/
                       PRDREP.DESCRIPTION = TRIM(LC_PRODUCT:SCREEN-VALUE).
            ELSE ASSIGN PRDREP.CODE2 = ""
                        PRDREP.CODE1 = "".    
        END.
    END.
    
    /************************************ IF ACCOUNT DESTINATION ***********************************************/
    
    IF rsFOR = 3 AND TRIM(Product:SCREEN-VALUE) = ""
                 AND INTEGER(RSProduct:SCREEN-VALUE) = 2 THEN DO:
        
        FIND FIRST PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station)
                            AND PRDREP.TYPE = "PR" 
                            AND (PRDREP.Code2 = "XXX" OR PRDREP.Code2 = "YYY") NO-LOCK NO-ERROR.
        IF NOT AVAIL PRDREP THEN DO:
            FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station)
                            AND PRDREP.TYPE = "PR" :
                ASSIGN PRDREP.Code2 = "XXX".
            END.
        END.
        ELSE DO:
            FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK:
                
                FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAIL Product THEN DO:
                    FIND FIRST B-Prdrep WHERE B-PRDREP.STATION_NO = INTEGER(GC_Station)
                                          AND B-PRDREP.TYPE = "AC"
                                          AND B-PRDREP.CODE1 = PRODUCT.Acc_Dest NO-LOCK NO-ERROR.
                    IF AVAIL B-PRDREP THEN DO:
                        IF B-PRDREP.CODE2 = "" THEN
                            ASSIGN PRDREP.CODE2       = "YYY" /*Not to select*/
                                   PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
                        ELSE
                            ASSIGN PRDREP.CODE2       = B-PRDREP.CODE2    /*if XXX to select else leave*/
                                   PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
                    END.
                    ELSE
                        ASSIGN PRDREP.CODE2 = ""
                               PRDREP.CODE1 = "".                
                END.
            END.
        END.
    END.

    IF rsFOR = 3 AND TRIM(Product:SCREEN-VALUE) <> ""
                 AND INTEGER(RSProduct:SCREEN-VALUE) = 1 THEN DO:
        
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK:
            FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
            IF AVAILABLE PRODUCT AND PRODUCT.ACC_DEST = TRIM(PRODUCT:SCREEN-VALUE) THEN 
                ASSIGN PRDREP.CODE2 = "XXX" 
                       PRDREP.DESCRIPTION = TRIM(LC_PRODUCT:SCREEN-VALUE).
            ELSE ASSIGN PRDREP.CODE2 = ""
                        PRDREP.CODE1 = "".    
        END.
    END.

END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateProductOld Main-Dlg 
PROCEDURE UpdateProductOld :
/*------------------------------------------------------------------------------
  Purpose: Update PRDREP File fOR Type "PR"
  Parameters:  <none>
  Notes: 
------------------------------------------------------------------------------*/
DEF BUFFER B-PRDREP FOR PRDREP.

DO WITH FRAME F-PRODUCT:
ASsign  product rsproduct.  

/*************************************** IF PRODUCT *********************************************************/
IF rsFOR = 1 and Trim(Product:screen-value) = "" 
             and integer(RSProduct:screen-value) = 1 THEN DO:
    FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK :
         ASSIGN PRDREP.CODE2       = "XXX"
                PRDREP.DESCRIPTION = "All Products". 
    END.                                           
End.
IF rsFOR = 1 and Trim(Product:screen-value) <> "" 
             and integer(RSProduct:screen-value) = 1 THEN DO:
    FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK :
         IF prdrep.code2 = trim(product:screen-value) THEN
            ASSIGN PRDREP.CODE2       = "XXX"
                   PRDREP.DESCRIPTION = "All Products".
         ELSE 
            ASSIGN PRDREP.CODE2 = "".       
                    
    END.                                           
End.


/***************************************** IF BRANCH ********************************************************/

IF rsFOR = 2 AND TRIM(Product:SCREEN-VALUE) = ""
             AND INT(RSProduct:SCREEN-VALUE) = 2 THEN DO:
    FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK:
        FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
        IF AVAILABLE PRODUCT THEN DO:
            FIND FIRST B-PRDREP WHERE B-PRDREP.STATION_NO = INTEGER(GC_Station) AND B-PRDREP.TYPE = "BR"
                                  AND B-PRDREP.CODE1 = PRODUCT.BR_CODE and b-prdrep.code2 = "XXX" NO-LOCK NO-ERROR.
            IF AVAILABLE B-PRDREP THEN 
                ASSIGN PRDREP.CODE2 = "XXX" /*B-PRDREP.CODE2*/
                       PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
            
            ELSE ASSIGN PRDREP.CODE2 = ""
                        PRDREP.CODE1 = "".
        END.
        ELSE ASSIGN PRDREP.CODE2 = ""
                    PRDREP.CODE1 = "".                
    END.
END.

IF rsFOR = 2 and Trim(Product:screen-value) <> ""
             and integer(RSProduct:screen-value) = 1 THEN DO:
    FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK:
        FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
        IF AVAILABLE PRODUCT AND PRODUCT.BR_CODE = TRIM(PRODUCT:SCREEN-VALUE) THEN 
            ASSIGN PRDREP.CODE2 = "XXX" /*TRIM(PRODUCT:SCREEN-VALUE)*/
                   PRDREP.DESCRIPTION = TRIM(LC_PRODUCT:SCREEN-VALUE).
        ELSE ASSIGN PRDREP.CODE2 = ""
                    PRDREP.CODE1 = "".    
    END.
END.


/************************************ IF ACCOUNT DESTINATION ***********************************************/

IF rsFOR = 3 and Trim(Product:screen-value) = ""
             and integer(RSProduct:screen-value) = 2 THEN DO:
    FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK:
        FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
        IF AVAILABLE PRODUCT THEN DO:
            FIND FIRST B-PRDREP WHERE B-PRDREP.STATION_NO = INTEGER(GC_Station) AND B-PRDREP.TYPE = "AC"
                                  AND B-PRDREP.CODE1 = PRODUCT.Acc_Dest  and b-prdrep.code2 = "XXX" NO-LOCK NO-ERROR.
            IF AVAILABLE B-PRDREP THEN DO:
                ASSIGN PRDREP.CODE2 = "XXX" /*B-PRDREP.CODE2*/
                       PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
            END.
            ELSE ASSIGN PRDREP.CODE2 = ""
                        PRDREP.CODE1 = "".
        END.
        ELSE ASSIGN PRDREP.CODE2 = ""
                    PRDREP.CODE1 = "".                
    END.
END.

IF rsFOR = 3 and Trim(Product:screen-value) <> ""
             and integer(RSProduct:screen-value) = 1 THEN DO:
    FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK:
        FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
        IF AVAILABLE PRODUCT AND PRODUCT.ACC_DEST = TRIM(PRODUCT:SCREEN-VALUE) THEN 
            ASSIGN PRDREP.CODE2 = "XXX" /*  TRIM(PRODUCT:SCREEN-VALUE)*/
                   PRDREP.DESCRIPTION = TRIM(LC_PRODUCT:SCREEN-VALUE).
        ELSE ASSIGN PRDREP.CODE2 = ""
                    PRDREP.CODE1 = "".    
    END.
END.


FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK:
    IF prdrep.code2 <> "XXX" THEN 
       prdrep.code2 = "".
END.


END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION DTOS Main-Dlg 
FUNCTION DTOS RETURNS CHARACTER
  ( /* parameter-DEFinitions */
    input dDate AS date) :
  
/*------------------------------------------------------------------------------
  Purpose: Date to string
    Notes:  
------------------------------------------------------------------------------*/
  
  DEF VAR cString AS CHAR NO-UNDO.
  
  /*ASSIGN cString = STRING(YEAR(dDate) ,"9999") + 
                   STRING(MONTH(dDate),"99")  +
                   STRING(DAY(dDate)  ,"99"). */
                   
  ASSIGN cString = STRING(dDate ,"99/99/9999")
         cString = SUBSTRING(cString,7,4) + SUBSTRING(cString,4,2) + SUBSTRING(cString,1,2). 
                     
  RETURN cString.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION month-of-year Main-Dlg 
FUNCTION month-of-year RETURNS CHARACTER
  ( input lc_month AS char /* parameter-DEFinitions */ ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
DEF VAR x AS char NO-UNDO.
IF  lc_month  = "January" THEN x = "1".
  else IF lc_month = "February" THEN x= "2". 
       else IF lc_month = "March" THEN  x = "3".
            else IF lc_month = "April" THEN  x = "4".
                 else IF lc_month = "May" THEN  x = "5".
                      else IF lc_month = "June" THEN  x = "6".
                           else IF lc_month = "July" THEN  x = "7".
                                else IF lc_month = "August" THEN  x = "8".
                                     else IF lc_month = "September" THEN  x = "9".
                                           else IF lc_month = "October" THEN  x = "10".
                                               else IF lc_month = "November" THEN  x = "11".
                                                    else IF lc_month = "December" THEN  x = "12".
  RETURN x.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION SubMonth Main-Dlg 
FUNCTION SubMonth RETURNS DATE
  ( INPUT In_Date   AS DATE, INPUT nMonth AS INTEGER, INPUT lLASt AS LOGICAL  /* parameter-DEFinitions */ ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/

DEF VAR  In_Day      AS INTEGER NO-UNDO.
DEF VAR  In_Month    AS INTEGER NO-UNDO.
DEF VAR  In_Year     AS INTEGER NO-UNDO.
DEF VAR  New_Month   AS INTEGER NO-UNDO.
DEF VAR  LASt_Day    AS INTEGER NO-UNDO.

   ASSIGN In_Day    = DAY(in_date)
          In_Month  = MONTH(in_date)
          In_Year   = YEAR(in_date)
          New_Month = In_Month + nMonth
          In_Year = In_Year - TRUNCATE(ABSOLUTE(New_Month) / 12, 0).
   
   IF New_Month <= 0 THEN  
      ASSIGN In_Year    = In_Year - 1   
             New_Month  = 12 - (ABSOLUTE(New_Month) MODULO 12).
             
   In_Date    = DATE(New_Month, 1, In_Year).
   
   RUN lib\LAStDay.p (In_Date, OUTPUT LASt_Day).
   IF lLASt THEN 
      IN_Date = DATE(New_Month, LASt_Day, In_Year).
   ELSE DO:
      IF LASt_Day < In_Day 
         THEN   In_Day = LASt_Day.
      IN_Date = DATE(New_Month, In_Day, In_Year).
   END.   

  RETURN IN_DATE.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

