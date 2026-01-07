&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER CLAIMITEM FOR ims.CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  insur\misc\HOSPITAL.W
  Description:  Hospitals & Hospital Contracts Maintenance
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE DIR              
&SCOPED-DEFINE HC-IS-HOSPITAL   

&SCOPED-DEFINE MODULE           HOSPITAL
&SCOPED-DEFINE SUB-MODULE       HOSPCONT
&SCOPED-DEFINE MAIN-TABLE       HOSPITAL
&SCOPED-DEFINE MAIN-KEY         HOSPITAL.PIN
&SCOPED-DEFINE MAIN-LOG         STRING(HOSPITAL.PIN)
&SCOPED-DEFINE MAIN-WHERE       NO-LOCK, EACH PERSONS OF HOSPITAL 
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     TRUE
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DESC           STRING(HOSPITAL.PIN)
&SCOPED-DEFINE MAIN-DISPLAY     HOSP-NAME Doctor-Name LC_Location HOSPITAL.HCP-Type
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = NO 
/*&SCOPED-DEFINE M-ANXT-P       used for Add button   */
&SCOPED-DEFINE M-NXT-P          HOSPITAL.PIN
&SCOPED-DEFINE M-DEL-MSG        "H/C Provider: " + STRING({&MAIN-KEY}) SKIP(1) ~
    "Proceed with DELETE"

/* &SCOPED-DEFINE MAIN-VALIDATE    */

&SCOPED-DEFINE CHILD-TABLE      HOSPCONT
&IF DEFINED(CHILD-TABLE) > 0 &THEN
&SCOPED-DEFINE CHILD-RELKEY     HOSPCONT.PIN
&SCOPED-DEFINE CHILD-KEY        HOSPCONT.Effective_Date
&SCOPED-DEFINE CHILD-LOG        "Contract: " + STRING(HOSPCONT.Effective_Date,"99/99/9999")
&SCOPED-DEFINE CHILD-WHERE      WHERE HOSPCONT.PIN = HOSPITAL.PIN
&SCOPED-DEFINE CHILD-By-1       
&SCOPED-DEFINE CHILD-By-2       
&SCOPED-DEFINE CHILD-ADD-ONE    yes
&SCOPED-DEFINE CHILD-DISPLAY    HOSP-NAME
&SCOPED-DEFINE CKL              {&CHILD-KEY}
&SCOPED-DEFINE ACK              {&CHILD-RELKEY} = {&MAIN-KEY} 
&SCOPED-DEFINE CKOFF            {&MAIN-KEY}:SENSITIVE IN FRAME CHILD-UPDATE-FRAME = no {&CHILD-KEY}:SENSITIVE = no  
&SCOPED-DEFINE C-NXT-P          HOSPCONT.Effective_Date
&SCOPED-DEFINE C-DEL-MSG        "H/C Provider: " + STRING({&MAIN-KEY})  SKIP(1)~
                                " Date: " + STRING({&CHILD-KEY}) SKIP(1)~
                                "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      no

&SCOPED-DEFINE CHILD-VALIDATE    insur\misc\HCProviders.VLD
&ENDIF

&SCOPED-DEFINE MANDATORY-LIST    PIN EFFECTIVE_DATE Contract_Ref
/*&SCOPED-DEFINE CALCULATOR-LIST    */
&SCOPED-DEFINE CALENDAR-LIST     {&CHILD-TABLE}.Effective_Date
/*&SCOPED-DEFINE CAPS-LIST       
&SCOPED-DEFINE RETURN-LIST         */

/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}                /* Define and Initialize Template Variables */
{incl\GetProg.i}
DEF VAR LC_Program  AS CHAR   NO-UNDO.

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
       LC_ORDLST_MAIN        = "HCP Pin,1"
       LI_ORD_CHILD          = 0                       /* Disabled            */
       LC_ORDLST_CHILD       = "Contract Date,1".

/* APPLICATION LOCAL VARIABLES:                                               */

DEF VAR ANS           AS LOG    NO-UNDO.

DEF VAR LC_IPList     AS CHAR   NO-UNDO.
DEF VAR LC_IPRates    AS CHAR   NO-UNDO.
DEF VAR LC_IPRates1   AS CHAR   NO-UNDO.
DEF VAR LC_IPRates2   AS CHAR   NO-UNDO.
DEF VAR LC_IPRates3   AS CHAR   NO-UNDO.
DEF VAR LC_PayToList  AS CHAR   NO-UNDO.
DEF VAR LC_EPDscList  AS CHAR   NO-UNDO.
DEF VAR LC_OPList     AS CHAR   NO-UNDO.
DEF VAR LC_OPRates    AS CHAR   NO-UNDO.
DEF VAR LC_OPEPDList  AS CHAR   NO-UNDO.
DEF VAR i             AS INT    NO-UNDO.
DEF VAR LL_Hospital AS LOG NO-UNDO.
DEF VAR LL_Doctor AS LOG NO-UNDO.
DEF VAR LL_Other AS LOG NO-UNDO.

DEF TEMP-TABLE T-CONTRACT NO-UNDO
    FIELD ClaimType   AS CHAR COLUMN-LABEL "Item Type"  FORMAT "X(1)"
    FIELD ClaimItem   AS CHAR COLUMN-LABEL "Claim Item" FORMAT "X(20)"
    FIELD ItemDesc    AS CHAR COLUMN-LABEL "Claim Item" FORMAT "X(40)"
    FIELD DiscRate    AS DEC  COLUMN-LABEL "Disc %"     FORMAT ">>9.99"
    FIELD DiscRate1   AS DEC  COLUMN-LABEL "Disc %"     FORMAT ">>9.99"
    FIELD DiscRate2   AS DEC  COLUMN-LABEL "Disc %"     FORMAT ">>9.99"
    FIELD DiscRate3   AS DEC  COLUMN-LABEL "Disc %"     FORMAT ">>9.99"
    FIELD EPDisc      AS LOG  COLUMN-LABEL "Apply!EP Disc?" FORMAT "yes/no"
    FIELD PayTo       AS LOG  COLUMN-LABEL "Pay To!Med.Com?" FORMAT "yes/no"
    INDEX T-CONTRACT  ClaimType ClaimItem.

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
&Scoped-define INTERNAL-TABLES ims.HOSPCONT ims.GRPHCP ims.GROUPS ~
ims.GRPPOL ims.GRPBNF ims.POLCOM ims.HOSPITAL ims.PERSONS

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW ims.HOSPCONT.Contract_Ref ~
ims.HOSPCONT.Effective_Date ims.HOSPCONT.Period_Days[2] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define QUERY-STRING-CHILD-BRW FOR EACH ims.HOSPCONT ~
      WHERE HOSPCONT.PIN = HOSPITAL.PIN NO-LOCK
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH ims.HOSPCONT ~
      WHERE HOSPCONT.PIN = HOSPITAL.PIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW ims.HOSPCONT
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW ims.HOSPCONT


/* Definitions for BROWSE GRP-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-GRP-BRW ims.GROUPS.Group_ID ~
TRIM(POLCOM.Product) + "/" + TRIM(STRING(ims.POLCOM.Policy_No)) ~
ims.GRPPOL.Inception ims.GRPPOL.Expiry 
&Scoped-define ENABLED-FIELDS-IN-QUERY-GRP-BRW 
&Scoped-define QUERY-STRING-GRP-BRW FOR EACH ims.GRPHCP ~
      WHERE ims.GRPHCP.HCP-PIN = HOSPITAL.PIN NO-LOCK, ~
      EACH ims.GROUPS OF ims.GRPHCP  NO-LOCK, ~
      FIRST ims.GRPPOL OF ims.GROUPS NO-LOCK, ~
      EACH ims.GRPBNF WHERE ims.GRPBNF.Grp_Serial = ims.GRPPOL.Grp_Serial ~
  AND ims.GRPBNF.Major_Benefit = "6" NO-LOCK, ~
      EACH ims.POLCOM OF ims.GRPBNF NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-GRP-BRW OPEN QUERY GRP-BRW FOR EACH ims.GRPHCP ~
      WHERE ims.GRPHCP.HCP-PIN = HOSPITAL.PIN NO-LOCK, ~
      EACH ims.GROUPS OF ims.GRPHCP  NO-LOCK, ~
      FIRST ims.GRPPOL OF ims.GROUPS NO-LOCK, ~
      EACH ims.GRPBNF WHERE ims.GRPBNF.Grp_Serial = ims.GRPPOL.Grp_Serial ~
  AND ims.GRPBNF.Major_Benefit = "6" NO-LOCK, ~
      EACH ims.POLCOM OF ims.GRPBNF NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-GRP-BRW ims.GRPHCP ims.GROUPS ims.GRPPOL ~
ims.GRPBNF ims.POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-GRP-BRW ims.GRPHCP
&Scoped-define SECOND-TABLE-IN-QUERY-GRP-BRW ims.GROUPS
&Scoped-define THIRD-TABLE-IN-QUERY-GRP-BRW ims.GRPPOL
&Scoped-define FOURTH-TABLE-IN-QUERY-GRP-BRW ims.GRPBNF
&Scoped-define FIFTH-TABLE-IN-QUERY-GRP-BRW ims.POLCOM


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ims.HOSPITAL.PIN ~
(IF INDEX("MF",PERSONS.Gender) > 0 THEN (PERSONS.FirstName +  " "  + PERSONS.Family) ELSE PERSONS.FirstName) ~
ims.PERSONS.Arab_Name 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ims.HOSPITAL NO-LOCK, ~
      EACH ims.PERSONS OF ims.HOSPITAL NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ims.HOSPITAL NO-LOCK, ~
      EACH ims.PERSONS OF ims.HOSPITAL NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ims.HOSPITAL ims.PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ims.HOSPITAL
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW ims.PERSONS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-GRP-BRW}~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS ims.HOSPCONT.Effective_Date ~
ims.HOSPCONT.Contract_Ref 
&Scoped-define ENABLED-TABLES ims.HOSPCONT
&Scoped-define FIRST-ENABLED-TABLE ims.HOSPCONT
&Scoped-Define ENABLED-OBJECTS B_OK_CHILD B_Cancel_CHILD BN_First_Child ~
BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
&Scoped-Define DISPLAYED-FIELDS ims.HOSPITAL.PIN ~
ims.HOSPCONT.Effective_Date ims.HOSPCONT.Contract_Ref ~
ims.HOSPCONT.Period_Days[2] 
&Scoped-define DISPLAYED-TABLES ims.HOSPITAL ims.HOSPCONT
&Scoped-define FIRST-DISPLAYED-TABLE ims.HOSPITAL
&Scoped-define SECOND-DISPLAYED-TABLE ims.HOSPCONT
&Scoped-Define DISPLAYED-OBJECTS Hosp-Name 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ims.HOSPITAL.HCP-VIP ims.HOSPITAL.HCP-A ~
ims.HOSPITAL.HCP-B ims.HOSPITAL.HCP-C ims.HOSPITAL.Adm_Contact ~
ims.HOSPITAL.Mgt_Contact ims.HOSPITAL.Fin_Contact ims.HOSPITAL.HCP-FaxNo ~
ims.HOSPITAL.DoctorPIN ims.HOSPITAL.HCP-eMail LC_Doctor ORDER-FILL 
&Scoped-define List-2 ims.HOSPITAL.Loc_Code ims.HOSPITAL.DelegateName ~
ims.HOSPITAL.HCP-VIP ims.HOSPITAL.DelegateContact ims.HOSPITAL.HCP-A ~
ims.HOSPITAL.HCP-B ims.HOSPITAL.HCP-C ims.HOSPITAL.Adm_Contact ~
ims.HOSPITAL.Mgt_Contact ims.HOSPITAL.Fin_Contact ims.HOSPITAL.HCP-FaxNo ~
ims.HOSPITAL.HCP-eMail ims.HOSPITAL.Mgt_Info ims.HOSPITAL.DoctorPIN 
&Scoped-define List-3 ims.HOSPCONT.Contract_Ref ims.HOSPCONT.Period_Days[2] 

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

DEFINE VARIABLE Hosp-Name AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 90.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 88.8 BY 1.67.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 120.6 BY 3.91.

DEFINE BUTTON Bn_Managers 
     LABEL "Define HCP Managers..." 
     SIZE 27 BY 1.14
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

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Find 
     IMAGE-UP FILE "icons\query1_u":U
     IMAGE-DOWN FILE "icons\query1_d":U
     IMAGE-INSENSITIVE FILE "icons\query1_h":U
     LABEL "Find":L 
     SIZE 5.6 BY 1.24.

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

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE LC_Doctor AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/Dr" 
      VIEW-AS TEXT 
     SIZE 64.6 BY .62 TOOLTIP "Controlling Physician"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 9.6 BY .62
     FGCOLOR 0  NO-UNDO.

DEFINE RECTANGLE MAIN-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 120.6 BY 4.33.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 120.4 BY 1.86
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

DEFINE VARIABLE Doctor-Name AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 85.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Location AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 70.8 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 75.2 BY 1.81.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 120.8 BY 17.24.

DEFINE RECTANGLE RECT-105
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.4 BY 5.29.

DEFINE RECTANGLE RECT-106
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 84.4 BY 5.29.

DEFINE RECTANGLE RECT-96
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 120.8 BY 3.33.

DEFINE RECTANGLE RECT-97
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 120.8 BY 9.48.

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
     SIZE 35 BY 2.48
     FGCOLOR 9  NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 9  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CHILD-BRW FOR 
      ims.HOSPCONT SCROLLING.

DEFINE QUERY GRP-BRW FOR 
      ims.GRPHCP, 
      ims.GROUPS, 
      ims.GRPPOL, 
      ims.GRPBNF, 
      ims.POLCOM SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      ims.HOSPITAL, 
      ims.PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      ims.HOSPCONT.Contract_Ref FORMAT "X(20)":U WIDTH 22.2 COLUMN-FGCOLOR 4
      ims.HOSPCONT.Effective_Date COLUMN-LABEL "  Effective" FORMAT "99/99/9999":U
            COLUMN-FGCOLOR 4
      ims.HOSPCONT.Period_Days[2] COLUMN-LABEL " #Days" FORMAT ">>9":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 46 BY 5.29
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .67 EXPANDABLE.

DEFINE BROWSE GRP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS GRP-BRW MAIN-WIN _STRUCTURED
  QUERY GRP-BRW NO-LOCK DISPLAY
      ims.GROUPS.Group_ID FORMAT "X(20)":U WIDTH 23
      TRIM(POLCOM.Product) + "/" + TRIM(STRING(ims.POLCOM.Policy_No)) COLUMN-LABEL "Policy No" FORMAT "X(15)":U
            WIDTH 13
      ims.GRPPOL.Inception FORMAT "99/99/9999":U WIDTH 13
      ims.GRPPOL.Expiry FORMAT "99/99/9999":U WIDTH 13.8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 69.6 BY 5.29
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .67 EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ims.HOSPITAL.PIN FORMAT ">>>>>>>9":U WIDTH 12.4 COLUMN-FGCOLOR 4
      (IF INDEX("MF",PERSONS.Gender) > 0 THEN (PERSONS.FirstName +  " "  + PERSONS.Family) ELSE PERSONS.FirstName) COLUMN-LABEL " H/C Provider Name" FORMAT "X(46)":U
            WIDTH 55.2
      ims.PERSONS.Arab_Name COLUMN-LABEL " Arabic Name" FORMAT "X(45)":U
            WIDTH 46.8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 120.4 BY 9.52
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .67.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME CHILD-UPDATE-FRAME
     ims.HOSPITAL.PIN AT ROW 1.14 COL 14.8 COLON-ALIGNED
          LABEL "H/C Provider"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          BGCOLOR 7 FGCOLOR 14 
     Hosp-Name AT ROW 1.14 COL 29.6 COLON-ALIGNED NO-LABEL
     ims.HOSPCONT.Effective_Date AT ROW 3.1 COL 14.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 4 
     ims.HOSPCONT.Contract_Ref AT ROW 4.19 COL 14.8 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 36 BY 1
          BGCOLOR 15 FGCOLOR 1 
     ims.HOSPCONT.Period_Days[2] AT ROW 5.38 COL 14.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Pay after" FORMAT ">>9"
          VIEW-AS FILL-IN 
          SIZE 5.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     B_OK_CHILD AT ROW 21.43 COL 3.2 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 21.43 COL 18.8 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 21.43 COL 61.2
     BN_Prev_Child AT ROW 21.43 COL 66.8
     BN_Next_Child AT ROW 21.43 COL 72.4
     BN_Last_Child AT ROW 21.43 COL 78
     B_HELP_CHILD AT ROW 21.43 COL 84 HELP
          "Help"
     RECT-2 AT ROW 21.24 COL 2.2
     RECT-8 AT ROW 2.81 COL 2
     "days of Invoice date." VIEW-AS TEXT
          SIZE 22.8 BY .67 AT ROW 5.62 COL 23.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123 BY 23.1
         FONT 8
         TITLE "Health Care Provider Contract":L.

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.48 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 4.33 COL 6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 5.76 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.76 COL 21.2 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 5.76 COL 55.8 HELP
          "Help"
     RECT-3 AT ROW 5.48 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 30.01 ROW 3.88
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     ims.HOSPITAL.PIN AT ROW 1.24 COL 20.2 COLON-ALIGNED AUTO-RETURN 
          LABEL "H/C Provider"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1
          BGCOLOR 15 FGCOLOR 4 
     Hosp-Name AT ROW 1.24 COL 33.8 COLON-ALIGNED NO-LABEL FORMAT "X(256)":U
          VIEW-AS FILL-IN 
          SIZE 85.6 BY 1 TOOLTIP "Health Care Provider"
          BGCOLOR 1 FGCOLOR 15 FONT 4
     ims.HOSPITAL.Loc_Code AT ROW 2.76 COL 33.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14.4 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_Location AT ROW 2.76 COL 48.6 COLON-ALIGNED NO-LABEL
     ims.HOSPITAL.HCP-Type AT ROW 2.95 COL 3.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Hospital", "1":U,
"Clinic", "C":U,
"Laboratory", "L":U,
"Radiology", "R":U,
"Pharmacy", "P":U,
"Dental Care", "D":U,
"Optical Care", "V":U,
"Other HCP", "Z":U
          SIZE 18.4 BY 8.14
          FGCOLOR 4 
     ims.HOSPITAL.DelegateName AT ROW 4.71 COL 33.8 COLON-ALIGNED
          LABEL "Name" FORMAT "X(60)"
          VIEW-AS FILL-IN 
          SIZE 69.6 BY 1 TOOLTIP "Delegate Name"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ims.HOSPITAL.HCP-VIP AT ROW 4.71 COL 107.6
          VIEW-AS TOGGLE-BOX
          SIZE 9.6 BY .81
          FGCOLOR 1 FONT 23
     ims.HOSPITAL.DelegateContact AT ROW 5.76 COL 33.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 69.6 BY 1 TOOLTIP "Delegate Contact Information"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ims.HOSPITAL.HCP-A AT ROW 5.95 COL 107.6
          LABEL "A (1st)"
          VIEW-AS TOGGLE-BOX
          SIZE 13 BY .81
          FGCOLOR 1 FONT 23
     ims.HOSPITAL.HCP-B AT ROW 7.24 COL 107.6
          LABEL "B (2nd)"
          VIEW-AS TOGGLE-BOX
          SIZE 14 BY .81
          FGCOLOR 1 FONT 23
     ims.HOSPITAL.HCP-C AT ROW 8.48 COL 107.6
          LABEL "C (3rd)"
          VIEW-AS TOGGLE-BOX
          SIZE 13.6 BY .81
          FGCOLOR 1 FONT 23
     ims.HOSPITAL.Adm_Contact AT ROW 12.1 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(80)"
          VIEW-AS FILL-IN 
          SIZE 99 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ims.HOSPITAL.Mgt_Contact AT ROW 13.14 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(80)"
          VIEW-AS FILL-IN 
          SIZE 99 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ims.HOSPITAL.Fin_Contact AT ROW 14.19 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(80)"
          VIEW-AS FILL-IN 
          SIZE 99 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ims.HOSPITAL.HCP-FaxNo AT ROW 15.24 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 34.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     ims.HOSPITAL.HCP-eMail AT ROW 15.24 COL 84.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 34.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     ims.HOSPITAL.Mgt_Info AT ROW 16.76 COL 3.6 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 117.8 BY 2.43
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ims.HOSPITAL.DoctorPIN AT ROW 19.95 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "PIN"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1 TOOLTIP "Controlling Physician PIN"
          BGCOLOR 15 FGCOLOR 1 
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123 BY 23.1
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     Doctor-Name AT ROW 19.95 COL 34 COLON-ALIGNED NO-LABEL
     B_OK_MAIN AT ROW 21.52 COL 3.4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 21.52 COL 19.6 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 21.52 COL 47.4
     BN_Prev_Main AT ROW 21.52 COL 53
     BN_Next_Main AT ROW 21.52 COL 58.6
     BN_Last_Main AT ROW 21.52 COL 64.2
     B_HELP_MAIN AT ROW 21.52 COL 70.8 HELP
          "Help"
     RECT-1 AT ROW 21.24 COL 2
     RECT-96 AT ROW 16.43 COL 1.8
     RECT-97 AT ROW 11.67 COL 1.8
     RECT-105 AT ROW 4.29 COL 106.2
     RECT-10 AT ROW 2.52 COL 1.8
     RECT-106 AT ROW 4.29 COL 22.2
     " Contacts" VIEW-AS TEXT
          SIZE 9.8 BY .62 AT ROW 11.33 COL 2.8
          FGCOLOR 0 FONT 4
     " Delegate Information" VIEW-AS TEXT
          SIZE 21.2 BY .67 AT ROW 3.95 COL 23.8
          FONT 4
     " Controlling Physician" VIEW-AS TEXT
          SIZE 21 BY .62 AT ROW 19.29 COL 2.8
          FONT 4
     " Other Information" VIEW-AS TEXT
          SIZE 17.6 BY .62 AT ROW 16.1 COL 2.8
          FONT 4
     " Class" VIEW-AS TEXT
          SIZE 6.4 BY .67 AT ROW 3.95 COL 107.4
          FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123 BY 23.1
         FONT 8
         TITLE "Health Care Provider":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.43 COL 2.4 HELP
          "View Selected Record"
     B_Add AT ROW 1.43 COL 8 HELP
          "Add a New Record"
     B_Edit AT ROW 1.43 COL 13.6 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.43 COL 19.2 HELP
          "Delete Selected Record"
     B_Find AT ROW 1.43 COL 25 HELP
          "Find Hospital"
     B_ORDER AT ROW 1.43 COL 98 HELP
          "Set Display Order"
     B_Reports AT ROW 1.43 COL 103.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.43 COL 109.2 HELP
          "Help"
     Btn_Done AT ROW 1.43 COL 115.4 HELP
          "Exit this Process"
     Bn_Managers AT ROW 1.48 COL 34.4 HELP
          "Define Heatlh Care Managers"
     MAIN-BRW AT ROW 3.86 COL 1.6 HELP
          "Select Health Care Provider"
     GRP-BRW AT ROW 14.19 COL 1.6 HELP
          "Serviced Group Schemes"
     CHILD-BRW AT ROW 14.19 COL 76 HELP
          "Select H/C Provider Contract"
     ims.HOSPITAL.HCP-VIP AT ROW 19.76 COL 104.8
          VIEW-AS TOGGLE-BOX
          SIZE 8.6 BY .71
          FGCOLOR 9 FONT 4
     ims.HOSPITAL.HCP-A AT ROW 20.57 COL 104.8
          VIEW-AS TOGGLE-BOX
          SIZE 16 BY .71
          FGCOLOR 9 FONT 4
     ims.HOSPITAL.HCP-B AT ROW 21.38 COL 104.8
          VIEW-AS TOGGLE-BOX
          SIZE 16.6 BY .71
          FGCOLOR 9 FONT 4
     ims.HOSPITAL.HCP-C AT ROW 22.19 COL 104.8
          VIEW-AS TOGGLE-BOX
          SIZE 16 BY .71
          FGCOLOR 9 FONT 4
     ims.HOSPITAL.Adm_Contact AT ROW 19.81 COL 20.4 COLON-ALIGNED
          LABEL "Business Center" FORMAT "X(80)"
           VIEW-AS TEXT 
          SIZE 60 BY .62
          BGCOLOR 15 FGCOLOR 4 FONT 4
     ims.HOSPITAL.Mgt_Contact AT ROW 20.48 COL 20.4 COLON-ALIGNED
          LABEL "Mgt. Contact" FORMAT "X(80)"
           VIEW-AS TEXT 
          SIZE 60 BY .62 TOOLTIP "Management Contact"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ims.HOSPITAL.Fin_Contact AT ROW 21.14 COL 20.4 COLON-ALIGNED
          LABEL "Financial Contact" FORMAT "X(80)"
           VIEW-AS TEXT 
          SIZE 60 BY .62
          BGCOLOR 15 FGCOLOR 4 FONT 4
     ims.HOSPITAL.HCP-FaxNo AT ROW 21.81 COL 41.4 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 30 BY .62
          BGCOLOR 1 FGCOLOR 14 FONT 4
     ims.HOSPITAL.DoctorPIN AT ROW 22.48 COL 6.8 COLON-ALIGNED
          LABEL "C/D#" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 13 BY .62 TOOLTIP "Controlling Physician PIN"
          BGCOLOR 15 FGCOLOR 1 
     ims.HOSPITAL.HCP-eMail AT ROW 22.48 COL 41.4 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 30 BY .62
          BGCOLOR 1 FGCOLOR 14 FONT 4
     LC_Doctor AT ROW 23.14 COL 6.8 COLON-ALIGNED
     ORDER-FILL AT ROW 23.14 COL 110 COLON-ALIGNED NO-LABEL
     MAIN-RECT AT ROW 19.62 COL 1.6
     TOOLBAR-RECT AT ROW 1.14 COL 1.6
     " Group Schemes" VIEW-AS TEXT
          SIZE 19.6 BY .71 AT ROW 13.48 COL 1.6
          BGCOLOR 0 FGCOLOR 15 
     " Contracts" VIEW-AS TEXT
          SIZE 12.2 BY .71 AT ROW 13.48 COL 76
          BGCOLOR 0 FGCOLOR 15 
     " Health Care Providers" VIEW-AS TEXT
          SIZE 25.8 BY .71 AT ROW 3.14 COL 1.8
          BGCOLOR 0 FGCOLOR 15 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123 BY 23.1
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: CLAIMITEM B "?" ? ims CODES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Health Care Providers"
         COLUMN             = 10.4
         ROW                = 2.71
         HEIGHT             = 23.1
         WIDTH              = 123
         MAX-HEIGHT         = 23.1
         MAX-WIDTH          = 123
         VIRTUAL-HEIGHT     = 23.1
         VIRTUAL-WIDTH      = 123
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
/* SETTINGS FOR FRAME CHILD-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HCPCONT-FORM".

/* SETTINGS FOR FILL-IN ims.HOSPCONT.Contract_Ref IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
ASSIGN 
       ims.HOSPCONT.Effective_Date:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN Hosp-Name IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ims.HOSPCONT.Period_Days[2] IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE 3 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN ims.HOSPITAL.PIN IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Bn_Managers MAIN-FRAME */
/* BROWSE-TAB GRP-BRW MAIN-BRW MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW GRP-BRW MAIN-FRAME */
/* SETTINGS FOR FILL-IN ims.HOSPITAL.Adm_Contact IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR BUTTON Bn_Managers IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Managers:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HCPROVIDERS-MAIN".

/* SETTINGS FOR FILL-IN ims.HOSPITAL.DoctorPIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       ims.HOSPITAL.DoctorPIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN ims.HOSPITAL.Fin_Contact IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR TOGGLE-BOX ims.HOSPITAL.HCP-A IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX ims.HOSPITAL.HCP-B IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX ims.HOSPITAL.HCP-C IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ims.HOSPITAL.HCP-eMail IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ims.HOSPITAL.HCP-FaxNo IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX ims.HOSPITAL.HCP-VIP IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Doctor IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE MAIN-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ims.HOSPITAL.Mgt_Contact IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN ims.HOSPITAL.Adm_Contact IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HCPROVIDERS-FORM".

/* SETTINGS FOR FILL-IN ims.HOSPITAL.DelegateContact IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.HOSPITAL.DelegateName IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN Doctor-Name IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ims.HOSPITAL.DoctorPIN IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       ims.HOSPITAL.DoctorPIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN ims.HOSPITAL.Fin_Contact IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR TOGGLE-BOX ims.HOSPITAL.HCP-A IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX ims.HOSPITAL.HCP-B IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX ims.HOSPITAL.HCP-C IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ims.HOSPITAL.HCP-eMail IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.HOSPITAL.HCP-FaxNo IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX ims.HOSPITAL.HCP-VIP IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN Hosp-Name IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Location IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ims.HOSPITAL.Loc_Code IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.HOSPITAL.Mgt_Contact IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR EDITOR ims.HOSPITAL.Mgt_Info IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       ims.HOSPITAL.Mgt_Info:AUTO-INDENT IN FRAME MAIN-UPDATE-FRAME      = TRUE.

/* SETTINGS FOR FILL-IN ims.HOSPITAL.PIN IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL                                                            */
ASSIGN 
       ims.HOSPITAL.PIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-10 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-105 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-106 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-96 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-97 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

ASSIGN 
       ORDER-RADIO:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9501".

ASSIGN 
       USE_PRIMARY:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9502".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "ims.HOSPCONT"
     _Options          = "NO-LOCK"
     _Where[1]         = "HOSPCONT.PIN = HOSPITAL.PIN"
     _FldNameList[1]   > ims.HOSPCONT.Contract_Ref
"Contract_Ref" ? ? "character" ? 4 ? ? ? ? no ? no no "22.2" yes no no "U" "" ""
     _FldNameList[2]   > ims.HOSPCONT.Effective_Date
"Effective_Date" "  Effective" ? "date" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.HOSPCONT.Period_Days[2]
"Period_Days[2]" " #Days" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME CHILD-UPDATE-FRAME
/* Query rebuild information for FRAME CHILD-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME CHILD-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE GRP-BRW
/* Query rebuild information for BROWSE GRP-BRW
     _TblList          = "ims.GRPHCP,ims.GROUPS OF ims.GRPHCP ,ims.GRPPOL OF ims.GROUPS,ims.GRPBNF WHERE ims.GRPPOL ...,ims.POLCOM OF ims.GRPBNF"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _TblOptList       = ",, FIRST,,"
     _Where[1]         = "ims.GRPHCP.HCP-PIN = HOSPITAL.PIN"
     _JoinCode[4]      = "ims.GRPBNF.Grp_Serial = ims.GRPPOL.Grp_Serial
  AND ims.GRPBNF.Major_Benefit = ""6"""
     _FldNameList[1]   > ims.GROUPS.Group_ID
"GROUPS.Group_ID" ? ? "character" ? ? ? ? ? ? no ? no no "23" yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"TRIM(POLCOM.Product) + ""/"" + TRIM(STRING(ims.POLCOM.Policy_No))" "Policy No" "X(15)" ? ? ? ? ? ? ? no ? no no "13" yes no no "U" "" ""
     _FldNameList[3]   > ims.GRPPOL.Inception
"GRPPOL.Inception" ? ? "date" ? ? ? ? ? ? no ? no no "13" yes no no "U" "" ""
     _FldNameList[4]   > ims.GRPPOL.Expiry
"GRPPOL.Expiry" ? ? "date" ? ? ? ? ? ? no ? no no "13.8" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE GRP-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.HOSPITAL,ims.PERSONS OF ims.HOSPITAL"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.HOSPITAL.PIN
"HOSPITAL.PIN" ? ? "integer" ? 4 ? ? ? ? no ? no no "12.4" yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(IF INDEX(""MF"",PERSONS.Gender) > 0 THEN (PERSONS.FirstName +  "" ""  + PERSONS.Family) ELSE PERSONS.FirstName)" " H/C Provider Name" "X(46)" ? ? ? ? ? ? ? no ? no no "55.2" yes no no "U" "" ""
     _FldNameList[3]   > ims.PERSONS.Arab_Name
"PERSONS.Arab_Name" " Arabic Name" ? "character" ? ? ? ? ? ? no ? no no "46.8" yes no no "U" "" ""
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

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME CHILD-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME CHILD-UPDATE-FRAME /* Health Care Provider Contract */
DO:
  APPLY "CHOOSE" TO B_HELP_CHILD.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
   APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Health Care Provider */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ims.HOSPITAL.Adm_Contact
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.HOSPITAL.Adm_Contact MAIN-WIN
ON ENTRY OF ims.HOSPITAL.Adm_Contact IN FRAME MAIN-UPDATE-FRAME /* Admission */
DO:
   ASSIGN HOSPITAL.DoctorPIN:SENSITIVE = LL_Hospital.
   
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
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Managers
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Managers MAIN-WIN
ON CHOOSE OF Bn_Managers IN FRAME MAIN-FRAME /* Define HCP Managers... */
DO:
   LC_Program = GetProgram("insur\claims\HospManagers.w", GL_Develop).
   RUN VALUE(LC_Program). 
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
&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   {incl\TM-Del.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   {incl\TM-Edit.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Find
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Find MAIN-WIN
ON CHOOSE OF B_Find IN FRAME MAIN-FRAME /* Find */
DO:
   ASSIGN LC_Work = "".
   RUN help\Persons.w (no, "H", INPUT-OUTPUT LC_Work).
   IF LC_Work <> "" THEN DO:
      ASSIGN LI_Work = INTEGER(ENTRY(1, LC_Work)).
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.PIN = LI_Work NO-LOCK NO-ERROR.
      IF AVAILABLE MAIN-BUFFER THEN DO:
         REPOSITION MAIN-BRW TO RECID RECID(MAIN-BUFFER) NO-ERROR.
      END.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OKM.i}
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


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   {incl\TM-Reprt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&Scoped-define SELF-NAME CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON CTRL-J OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN DO:
      {incl\TM-Edit.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON DELETE-CHARACTER OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE = yes THEN DO:
      {incl\TM-Del.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON ENTRY OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-CHEnt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON INSERT-MODE OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE = yes THEN DO:
      {incl\TM-Add.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN DO:
      {incl\TM-Edit.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RETURN OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN DO:
      {incl\TM-Open.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN DO:
      {incl\TM-Open.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON VALUE-CHANGED OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-CHVCh.i}
   IF AVAILABLE HOSPCONT THEN DO:
      DISPLAY {&LIST-5} WITH FRAME MAIN-FRAME.
      ENABLE  {&LIST-5} WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:

   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME ims.HOSPCONT.Contract_Ref
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.HOSPCONT.Contract_Ref MAIN-WIN
ON ENTRY OF ims.HOSPCONT.Contract_Ref IN FRAME CHILD-UPDATE-FRAME /* Reference */
DO:
   IF LL_Hospital THEN DO:
   END.
   ELSE DO:
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ims.HOSPITAL.DoctorPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.HOSPITAL.DoctorPIN MAIN-WIN
ON HELP OF ims.HOSPITAL.DoctorPIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD     Doctor-Name
  &SCOPED-DEFINE DISPLAY-MSG    yes
  &SCOPED-DEFINE NO-ASSIGN      yes
  &SCOPED-DEFINE DEF-FILTER     "P,D"
  &SCOPED-DEFINE ADD-NEW        yes
  {incl\PINHelp.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE NO-ASSIGN
  &UNDEFINE DEF-FILTER
  &UNDEFINE ADD-NEW
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.HOSPITAL.DoctorPIN MAIN-WIN
ON LEAVE OF ims.HOSPITAL.DoctorPIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD  Doctor-Name
  &SCOPED-DEFINE DISPLAY-MSG no
  IF INTEGER({&SELF-NAME}:SCREEN-VALUE) = 0 THEN DO:
     ASSIGN {&SELF-NAME} = 0
            Doctor-Name = ""
            Doctor-Name:SCREEN-VALUE = "".
     RETURN.
  END.
  {incl\PINLeave.i}
  ASSIGN {&SELF-NAME}.
  FIND PERSONS WHERE PERSONS.PIN = {&SELF-NAME} NO-LOCK NO-ERROR.
  IF AVAILABLE PERSONS THEN DO:
     IF INDEX("MF",PERSONS.Gender) > 0 AND 
        (PERSONS.Prof_Code >= 245000 AND PERSONS.Prof_Code <= 245999)
        THEN LC_WORK = "".
     ELSE DO:
        MESSAGE Doctor-Name "is Not a Medical Physician!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
     END.
  END.
  ELSE RETURN NO-APPLY.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME ims.HOSPCONT.Effective_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.HOSPCONT.Effective_Date MAIN-WIN
ON LEAVE OF ims.HOSPCONT.Effective_Date IN FRAME CHILD-UPDATE-FRAME /* Effective */
DO:
   &SCOPED-DEFINE  CHILD-UNIQUE CHILD-BUFFER.PIN = HOSPITAL.PIN AND ~
                                CHILD-BUFFER.EFFECTIVE_DATE = DATE(SELF:SCREEN-VALUE)
   {incl\TM-CUniq.i}
   FIND FIRST CHILD-BUFFER WHERE CHILD-BUFFER.PIN = HOSPITAL.PIN 
                             AND CHILD-BUFFER.EFFECTIVE_DATE < DATE(SELF:SCREEN-VALUE) NO-LOCK NO-ERROR.
   IF AVAILABLE CHILD-BUFFER AND 
      CHILD-BUFFER.EFFECTIVE_DATE > DATE(SELF:SCREEN-VALUE) THEN
      {incl\MsgRna.i "GN1012"}
   &UNDEFINE CHILD-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ims.HOSPITAL.HCP-Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.HOSPITAL.HCP-Type MAIN-WIN
ON VALUE-CHANGED OF ims.HOSPITAL.HCP-Type IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ims.HOSPITAL.Loc_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.HOSPITAL.Loc_Code MAIN-WIN
ON HELP OF ims.HOSPITAL.Loc_Code IN FRAME MAIN-UPDATE-FRAME /* Location */
DO:
    {incl\fldhelp.i "help\Location.w(False, '', INPUT-OUTPUT LC_RETURN)"}
    IF LC_RETURN <> "" 
    THEN ASSIGN LC_Location:SCREEN-VALUE = ENTRY(2, LC_RETURN).  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.HOSPITAL.Loc_Code MAIN-WIN
ON LEAVE OF ims.HOSPITAL.Loc_Code IN FRAME MAIN-UPDATE-FRAME /* Location */
DO:
    ASSIGN {&SELF-NAME}.
    {incl\IfHelpGo.i}
    IF {&SELF-NAME} <> "" THEN DO:
       RUN lib\GetLoc.p ({&SELF-NAME}, yes, OUTPUT LC_WORK).
       IF RETURN-VALUE = "ERROR" THEN DO:
          APPLY "HELP" TO {&SELF-NAME}.
          RETURN NO-APPLY.
       END.
    END.
    ELSE 
       LC_Work = "( Unknown )".
    ASSIGN LC_Location:SCREEN-VALUE = LC_WORK.  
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
      {incl\TM-Edit.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE = yes THEN DO:
      {incl\TM-Del.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE = yes THEN DO:
      {incl\TM-Add.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN DO:
      {incl\TM-Edit.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN DO:
      {incl\TM-Open.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN DO:
      {incl\TM-Open.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE HOSPITAL THEN DO:
      RUN OpenGroupsQuery.
   END.
   ELSE DO:
      CLOSE QUERY GRP-BRW.
      HIDE {&LIST-1} GRP-BRW IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ims.HOSPITAL.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.HOSPITAL.PIN MAIN-WIN
ON HELP OF ims.HOSPITAL.PIN IN FRAME MAIN-UPDATE-FRAME /* H/C Provider */
DO:  
  &SCOPED-DEFINE DESC-FIELD     Hosp-Name
  &SCOPED-DEFINE DISPLAY-MSG    yes
  &SCOPED-DEFINE NO-ASSIGN      yes
  &SCOPED-DEFINE DEF-FILTER     "H"
  &SCOPED-DEFINE ADD-NEW        yes
  {incl\PINHelp.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE NO-ASSIGN
  &UNDEFINE DEF-FILTER
  &UNDEFINE ADD-NEW
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.HOSPITAL.PIN MAIN-WIN
ON LEAVE OF ims.HOSPITAL.PIN IN FRAME MAIN-UPDATE-FRAME /* H/C Provider */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.PIN = INTEGER({&SELF-NAME}:SCREEN-VALUE)
  &SCOPED-DEFINE DESC-FIELD  Hosp-Name
  &SCOPED-DEFINE DISPLAY-MSG no
  {incl\TM-MUniq.i}
  {incl\PINLeave.i}
  ASSIGN {&SELF-NAME}.
  FIND PERSONS WHERE PERSONS.PIN = {&SELF-NAME} NO-LOCK NO-ERROR.
  IF AVAILABLE PERSONS THEN DO:
     ASSIGN LL_Hospital = SUBSTR(PERSONS.BA_Code,1,3) = "622"
            LL_Doctor   = INDEX("MF", PERSONS.Gender) > 0 AND
                          (PERSONS.Prof_Code >= 245000 AND PERSONS.Prof_Code <= 245999)
            LL_Other    = NOT LL_Hospital AND NOT LL_Doctor.
     IF (PERSONS.Gender = "O" AND PERSONS.BA_Code BEGINS "62") OR LL_Doctor 
        THEN LC_WORK = "".
     ELSE DO:
        MESSAGE Hosp-Name "is Not a Health Care Provider!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
     END.
  END.
  ELSE RETURN NO-APPLY.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
FOR EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM" NO-LOCK:
    CREATE T-CONTRACT.
    ASSIGN T-CONTRACT.ClaimType = (IF CODES.Eng_Short = "MEDIP" THEN "I" ELSE "O")
           T-CONTRACT.ClaimItem = CODES.Code
           T-CONTRACT.ItemDesc  = CODES.Eng_Full
           T-CONTRACT.DiscRate  = 0
           T-CONTRACT.PayTo     = no.
END.

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

/* SPECIAL CODE: Replace the following 2 includes by appropriate files */

{insur\misc\HCProviders.msc}           /* MAIN  Table SPECIAL Code - Void file */
&IF DEFINED(CHILD-TABLE) > 0 &THEN
{insur\misc\HCPContract.CSC}           /* CHILD Table SPECIAL Code - Void file */
&ENDIF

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
  DISPLAY Hosp-Name 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ims.HOSPCONT THEN 
    DISPLAY ims.HOSPCONT.Effective_Date ims.HOSPCONT.Contract_Ref 
          ims.HOSPCONT.Period_Days[2] 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ims.HOSPITAL THEN 
    DISPLAY ims.HOSPITAL.PIN 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE ims.HOSPCONT.Effective_Date ims.HOSPCONT.Contract_Ref B_OK_CHILD 
         B_Cancel_CHILD BN_First_Child BN_Prev_Child BN_Next_Child 
         BN_Last_Child B_HELP_CHILD 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  DISPLAY LC_Doctor 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ims.HOSPITAL THEN 
    DISPLAY ims.HOSPITAL.HCP-VIP ims.HOSPITAL.HCP-A ims.HOSPITAL.HCP-B 
          ims.HOSPITAL.HCP-C ims.HOSPITAL.Adm_Contact ims.HOSPITAL.Mgt_Contact 
          ims.HOSPITAL.Fin_Contact ims.HOSPITAL.HCP-FaxNo ims.HOSPITAL.HCP-eMail 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_Find B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW GRP-BRW CHILD-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY Hosp-Name LC_Location Doctor-Name 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ims.HOSPITAL THEN 
    DISPLAY ims.HOSPITAL.PIN ims.HOSPITAL.Loc_Code ims.HOSPITAL.HCP-Type 
          ims.HOSPITAL.DelegateName ims.HOSPITAL.HCP-VIP 
          ims.HOSPITAL.DelegateContact ims.HOSPITAL.HCP-A ims.HOSPITAL.HCP-B 
          ims.HOSPITAL.HCP-C ims.HOSPITAL.Adm_Contact ims.HOSPITAL.Mgt_Contact 
          ims.HOSPITAL.Fin_Contact ims.HOSPITAL.HCP-FaxNo ims.HOSPITAL.HCP-eMail 
          ims.HOSPITAL.Mgt_Info ims.HOSPITAL.DoctorPIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE ims.HOSPITAL.PIN ims.HOSPITAL.Loc_Code ims.HOSPITAL.HCP-Type 
         ims.HOSPITAL.DelegateName ims.HOSPITAL.HCP-VIP 
         ims.HOSPITAL.DelegateContact ims.HOSPITAL.HCP-A ims.HOSPITAL.HCP-B 
         ims.HOSPITAL.HCP-C ims.HOSPITAL.Adm_Contact ims.HOSPITAL.Mgt_Contact 
         ims.HOSPITAL.Fin_Contact ims.HOSPITAL.HCP-FaxNo ims.HOSPITAL.HCP-eMail 
         ims.HOSPITAL.Mgt_Info ims.HOSPITAL.DoctorPIN B_OK_MAIN B_Cancel_MAIN 
         BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadRates MAIN-WIN 
PROCEDURE LoadRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO:
   FOR EACH T-CONTRACT:
       ASSIGN T-CONTRACT.DiscRate  = 0
              T-CONTRACT.DiscRate1 = 0
              T-CONTRACT.DiscRate2 = 0
              T-CONTRACT.DiscRate3 = 0
              T-CONTRACT.EPDisc    = no
              T-CONTRACT.PayTo     = no.
   END.
   ASSIGN LI_Work = NUM-ENTRIES(HOSPCONT.ClaimItemsList,"|").
   IF LI_Work = 0 THEN DO:
      ASSIGN LC_IPList    = ""
             LC_IPRates   = ""
             LC_IPRates1  = ""
             LC_IPRates2  = ""
             LC_IPRates3  = ""
             LC_EPDscList = ""
             LC_OPEPDList = ""
             LC_PayToList = ""
             LC_OPList    = ""
             LC_OPRates   = "".
   END.
   ELSE DO:
      ASSIGN LC_IPList    = ENTRY(1, HOSPCONT.ClaimItemsList,"|")
             LC_Work      = ENTRY(1, HOSPCONT.DiscRatesList, "|")
             LC_IPRates   = ENTRY(1, LC_Work, "/").
      IF NUM-ENTRIES(LC_Work,"/") > 1 THEN
         ASSIGN LC_IPRates1  = ENTRY(2, LC_Work, "/")
                LC_IPRates2  = ENTRY(3, LC_Work, "/")
                LC_IPRates3  = ENTRY(4, LC_Work, "/").
      ELSE
         ASSIGN LC_IPRates1  = LC_IPRates
                LC_IPRates2  = LC_IPRates
                LC_IPRates3  = LC_IPRates.
      ASSIGN LC_PayToList = HOSPCONT.PayToList
             LC_EPDscList = ENTRY(1, HOSPCONT.EPDiscList, "|")
             LC_OPEPDList = (IF NUM-ENTRIES(HOSPCONT.EPDiscList, "|") > 1
                                THEN ENTRY(2, HOSPCONT.EPDiscList, "|")
                                ELSE "")
             LC_OPList    = ENTRY(2, HOSPCONT.ClaimItemsList,"|")
             LC_OPRates   = ENTRY(2, HOSPCONT.DiscRatesList, "|")
             LI_Work      = NUM-ENTRIES(LC_IPList).
      IF LI_Work > 0 THEN DO:
         DO i = 1 TO LI_Work:
            LC_Work = ENTRY(i, LC_IPList).
            FIND T-CONTRACT WHERE T-CONTRACT.ClaimType = "I"
                              AND T-CONTRACT.ClaimItem = LC_Work NO-LOCK NO-ERROR.
            IF AVAILABLE T-CONTRACT THEN 
               ASSIGN T-CONTRACT.DiscRate  = DECIMAL(ENTRY(i, LC_IPRates))
                      T-CONTRACT.DiscRate1 = DECIMAL(ENTRY(i, LC_IPRates1))
                      T-CONTRACT.DiscRate2 = DECIMAL(ENTRY(i, LC_IPRates2))
                      T-CONTRACT.DiscRate3 = DECIMAL(ENTRY(i, LC_IPRates3))
                      T-CONTRACT.EPDisc    = (ENTRY(i, LC_EPDscList) = "Y")
                      T-CONTRACT.PayTo     = (ENTRY(i, LC_PayToList) = "Y").
         END.
      END.
      
      LI_Work = NUM-ENTRIES(LC_OPList).
      IF LI_Work > 0 THEN DO:
         DO i = 1 TO LI_Work:
            LC_Work = ENTRY(i, LC_OPList).
            FIND T-CONTRACT WHERE T-CONTRACT.ClaimType = "O"
                              AND T-CONTRACT.ClaimItem = LC_Work NO-LOCK NO-ERROR.
            IF AVAILABLE T-CONTRACT THEN 
               ASSIGN T-CONTRACT.DiscRate = DECIMAL(ENTRY(i, LC_OPRates))
                      T-CONTRACT.EPDisc   = (ENTRY(i, LC_OPEPDList) = "Y").
         END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenGroupsQuery MAIN-WIN 
PROCEDURE OpenGroupsQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY GRP-BRW
          FOR EACH GRPHCP WHERE GRPHCP.HCP-PIN = HOSPITAL.PIN NO-LOCK,
              EACH GROUPS WHERE GROUPS.Grp_SerNo = GRPHCP.Grp_SerNo  NO-LOCK,
              FIRST GRPPOL WHERE GRPPOL.Grp_SerNo = GROUPS.Grp_SerNo NO-LOCK,
              EACH GRPBNF WHERE GRPBNF.Grp_Serial = GRPPOL.Grp_Serial
                            AND GRPBNF.Major_Benefit = "6" NO-LOCK,
              EACH POLCOM WHERE POLCOM.Pol_SerNo = GRPBNF.Pol_SerNo NO-LOCK.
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

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i
 &SCOPED-DEFINE CHILD-OTHER-INDEXES   incl\void.i

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
 &UNDEFINE CHILD-OTHER-INDEXES

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveData MAIN-WIN 
PROCEDURE SaveData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO:
   ASSIGN LC_IPList    = ""
          LC_IPRates   = ""
          LC_IPRates1  = ""
          LC_IPRates2  = ""
          LC_IPRates3  = ""
          LC_PayToList = ""
          LC_EPDscList = ""
          LC_OPEPDList = ""
          LC_OPList    = ""
          LC_OPRates   = "".
   FOR EACH T-CONTRACT WHERE T-CONTRACT.ClaimType = "I"
                         AND (T-CONTRACT.DiscRate > 0 OR
                              T-CONTRACT.DiscRate1 > 0 OR
                              T-CONTRACT.DiscRate2 > 0 OR
                              T-CONTRACT.DiscRate3 > 0 OR
                              T-CONTRACT.EPDisc = yes OR
                              T-CONTRACT.PayTo = yes) NO-LOCK:
       ASSIGN LC_IPList    = LC_IPList    + "," + T-CONTRACT.ClaimItem
              LC_IPRates   = LC_IPRates   + "," + TRIM(STRING(T-CONTRACT.DiscRate,">9.9<"))
              LC_IPRates1  = LC_IPRates1  + "," + TRIM(STRING(T-CONTRACT.DiscRate1,">9.9<"))
              LC_IPRates2  = LC_IPRates2  + "," + TRIM(STRING(T-CONTRACT.DiscRate2,">9.9<"))
              LC_IPRates3  = LC_IPRates3  + "," + TRIM(STRING(T-CONTRACT.DiscRate3,">9.9<"))
              LC_EPDscList = LC_EPDscList + "," + STRING(T-CONTRACT.EPDisc, "Y/N")
              LC_PayToList = LC_PayToList + "," + STRING(T-CONTRACT.PayTo,  "Y/N").
   END.
   IF LC_IPList <> "" THEN
      ASSIGN LC_IPList    = SUBSTR(LC_IPList ,2)
             LC_IPRates   = SUBSTR(LC_IPRates,2)
             LC_IPRates1  = SUBSTR(LC_IPRates1,2)
             LC_IPRates2  = SUBSTR(LC_IPRates2,2)
             LC_IPRates3  = SUBSTR(LC_IPRates3,2)
             LC_EPDscList = SUBSTR(LC_EPDscList, 2)
             LC_PayToList = SUBSTR(LC_PayToList, 2).
   FOR EACH T-CONTRACT WHERE T-CONTRACT.ClaimType = "O"
                         AND (T-CONTRACT.DiscRate > 0 OR 
                              T-CONTRACT.EPDisc = yes) NO-LOCK:
       ASSIGN LC_OPList  = LC_OPList  + "," + T-CONTRACT.ClaimItem
              LC_OPRates = LC_OPRates + "," + TRIM(STRING(T-CONTRACT.DiscRate,">9.9<"))
              LC_OPEPDList = LC_OPEPDList + "," + STRING(T-CONTRACT.EPDisc, "Y/N").
   END.
   IF LC_OPList <> "" THEN
      ASSIGN LC_OPList  = SUBSTR(LC_OPList ,2)
             LC_OPRates = SUBSTR(LC_OPRates,2)
             LC_OPEPDList = SUBSTR(LC_OPEPDList,2).
   ASSIGN HOSPCONT.ClaimItemsList = LC_IPList  + "|" + LC_OPList
          HOSPCONT.DiscRatesList  = LC_IPRates + "/" + LC_IPRates1 + "/" + LC_IPRates2 + "/" + LC_IPRates3 +
                                                 "|" + LC_OPRates
          HOSPCONT.EPDiscList     = LC_EPDscList + "|" + LC_OPEPDList
          HOSPCONT.PayToList      = LC_PayToList.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetOPBrowse MAIN-WIN 
PROCEDURE SetOPBrowse :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME CHILD-UPDATE-FRAME:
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
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}
  
  /*** Note: In case you wish to add a new Button then insert the
             following lines

  IF (LC_FOCUS = "M" AND MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) OR
     (LC_FOCUS = "C" AND CHILD-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) THEN
     ASSIGN B_xxxx:SENSITIVE = yes AND (ENTRY(Pos,B_xxxx:PRIVATE-DATA) = "1")
            B_yyyy:SENSITIVE = yes AND (ENTRY(Pos,B_yyyy:PRIVATE-DATA) = "1")
            etc... .
   ELSE
     ASSIGN B_xxxx:SENSITIVE = no
            B_yyyy:SENSITIVE = no
            etc... .

   where B_xxxx and B_yyyy are new Button Names that will be SENSITIVE
   if the relative Browse contains any record, otherwise it will not.

  ***/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

