&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER CLAIMITEM FOR CODES.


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
&SCOPED-DEFINE MAIN-DISPLAY     HOSP-NAME LL_Hospital Doctor-Name LC_IPCur LC_OPCur
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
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
&SCOPED-DEFINE CHILD-DISPLAY    HOSP-NAME LL_Hospital
&SCOPED-DEFINE CKL              {&CHILD-KEY}
&SCOPED-DEFINE ACK              {&CHILD-RELKEY} = {&MAIN-KEY} 
&SCOPED-DEFINE CKOFF            {&MAIN-KEY}:SENSITIVE IN FRAME CHILD-UPDATE-FRAME = no {&CHILD-KEY}:SENSITIVE = no  
&SCOPED-DEFINE C-NXT-P          HOSPCONT.Effective_Date
&SCOPED-DEFINE C-DEL-MSG        "H/C Provider: " + STRING({&MAIN-KEY})  SKIP(1)~
                                " Date: " + STRING({&CHILD-KEY}) SKIP(1)~
                                "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      no

&SCOPED-DEFINE CHILD-VALIDATE    insur\misc\HOSPITAL.VLD
&ENDIF

&SCOPED-DEFINE MANDATORY-LIST    PIN EFFECTIVE_DATE Contract_Ref
/*&SCOPED-DEFINE CALCULATOR-LIST    */
&SCOPED-DEFINE CALENDAR-LIST     {&CHILD-TABLE}.Effective_Date
/*&SCOPED-DEFINE CAPS-LIST         */
&SCOPED-DEFINE RETURN-LIST       HOSPCONT.Inv_Discount,HOSPCONT.PF_Payment, HOSPCONT.TOvr_Rate

/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}                /* Define and Initialize Template Variables */
{incl\GetProg.i}
DEF VAR LC_Program  AS CHAR   NO-UNDO.

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
       LC_ORDLST_MAIN        = "H/C Provider Pin,1"
       LI_ORD_CHILD          = 0                       /* Disabled            */
       LC_ORDLST_CHILD       = "Contract Date,1".

/* APPLICATION LOCAL VARIABLES:                                               */

DEF VAR ANS            AS LOG    NO-UNDO.

DEF VAR LC_IPList      AS CHAR   NO-UNDO.
DEF VAR LC_IPRates     AS CHAR   NO-UNDO.
DEF VAR LC_IPRates1    AS CHAR   NO-UNDO.
DEF VAR LC_IPRates2    AS CHAR   NO-UNDO.
DEF VAR LC_IPRates3    AS CHAR   NO-UNDO.
DEF VAR LC_PayToList   AS CHAR   NO-UNDO.
DEF VAR LC_OPPayToList AS CHAR   NO-UNDO.
DEF VAR LC_EPDscList   AS CHAR   NO-UNDO.
DEF VAR LC_OPList      AS CHAR   NO-UNDO.
DEF VAR LC_OPRates     AS CHAR   NO-UNDO.
DEF VAR LC_OPEPDList   AS CHAR   NO-UNDO.
DEF VAR i              AS INT    NO-UNDO.

DEF TEMP-TABLE T-CONTRACT NO-UNDO
    FIELD ClaimType   AS CHAR COLUMN-LABEL "Item Type"  FORMAT "X(1)"
    /***Marlene 10/05/2004***/
    FIELD PF_Payment  AS CHAR COLUMN-LABEL "Professional Fees to" FORMAT "X(1)"
    /*****/
    FIELD ClaimItem   AS CHAR COLUMN-LABEL "Claim Item" FORMAT "X(20)"
    FIELD ItemDesc    AS CHAR COLUMN-LABEL "Claim Item" FORMAT "X(40)"
    FIELD DiscRate    AS DEC  COLUMN-LABEL "Disc %"     FORMAT ">>9.99"
    FIELD DiscRate1   AS DEC  COLUMN-LABEL "Disc %"     FORMAT ">>9.99"
    FIELD DiscRate2   AS DEC  COLUMN-LABEL "Disc %"     FORMAT ">>9.99"
    FIELD DiscRate3   AS DEC  COLUMN-LABEL "Disc %"     FORMAT ">>9.99"
    FIELD EPDisc      AS LOG  COLUMN-LABEL "Apply!EP Disc?" FORMAT "yes/no"
    FIELD PayTo       AS LOG  COLUMN-LABEL "Pay To!Med.Com?" FORMAT "yes/no"
    INDEX T-CONTRACT  ClaimType PF_Payment ClaimItem.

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
&Scoped-define INTERNAL-TABLES HOSPCONT T-CONTRACT HOSPITAL PERSONS

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW HOSPCONT.Contract_Ref ~
HOSPCONT.Effective_Date ~
(ENTRY (INTEGER(INV_DISCOUNT) + 1,"on Sum Incurred (SI),on (SI) - NSSF,Discounted Invoice",",")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define QUERY-STRING-CHILD-BRW FOR EACH HOSPCONT ~
      WHERE HOSPCONT.PIN = HOSPITAL.PIN NO-LOCK
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH HOSPCONT ~
      WHERE HOSPCONT.PIN = HOSPITAL.PIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW HOSPCONT
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW HOSPCONT


/* Definitions for BROWSE CONT-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-CONT-BRW T-CONTRACT.ItemDesc T-CONTRACT.DiscRate T-CONTRACT.DiscRate1 T-CONTRACT.DiscRate2 T-CONTRACT.DiscRate3 T-CONTRACT.EPDisc T-CONTRACT.PayTo   
&Scoped-define ENABLED-FIELDS-IN-QUERY-CONT-BRW T-CONTRACT.DiscRate ~
T-CONTRACT.DiscRate1 ~
T-CONTRACT.DiscRate2 ~
T-CONTRACT.DiscRate3 ~
T-CONTRACT.EPDisc ~
T-CONTRACT.PayTo   
&Scoped-define ENABLED-TABLES-IN-QUERY-CONT-BRW T-CONTRACT
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-CONT-BRW T-CONTRACT
&Scoped-define SELF-NAME CONT-BRW
&Scoped-define QUERY-STRING-CONT-BRW FOR EACH T-CONTRACT WHERE T-CONTRACT.ClaimType = LC_ClaimType                       /**Marlene 10/05/2004**/                       AND T-CONTRACT.PF_Payment= HOSPCONT.PF_Payment                       /*****/  NO-LOCK
&Scoped-define OPEN-QUERY-CONT-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-CONTRACT WHERE T-CONTRACT.ClaimType = LC_ClaimType                       /**Marlene 10/05/2004**/                       AND T-CONTRACT.PF_Payment= HOSPCONT.PF_Payment                       /*****/  NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CONT-BRW T-CONTRACT
&Scoped-define FIRST-TABLE-IN-QUERY-CONT-BRW T-CONTRACT


/* Definitions for BROWSE CONT-BRW2                                     */
&Scoped-define FIELDS-IN-QUERY-CONT-BRW2 T-CONTRACT.ItemDesc (IF T-CONTRACT.DiscRate > 0 THEN TRIM(STRING(T-CONTRACT.DiscRate, ">9.99")) ELSE "") T-CONTRACT.EPDisc T-CONTRACT.PayTo (IF T-CONTRACT.DiscRate > 0 THEN TRIM(STRING(T-CONTRACT.DiscRate, ">9.99")) ELSE "") (IF T-CONTRACT.DiscRate1 > 0 THEN TRIM(STRING(T-CONTRACT.DiscRate1,">9.99")) ELSE "") (IF T-CONTRACT.DiscRate2 > 0 THEN TRIM(STRING(T-CONTRACT.DiscRate2,">9.99")) ELSE "") (IF T-CONTRACT.DiscRate3 > 0 THEN TRIM(STRING(T-CONTRACT.DiscRate3,">9.99")) ELSE "")   
&Scoped-define ENABLED-FIELDS-IN-QUERY-CONT-BRW2   
&Scoped-define SELF-NAME CONT-BRW2
&Scoped-define QUERY-STRING-CONT-BRW2 FOR EACH T-CONTRACT WHERE T-CONTRACT.ClaimType  = LC_ClaimType                       /**Marlene 10/05/2004**/                       AND T-CONTRACT.PF_Payment = (IF HOSPITAL.MedComCheck THEN "1" ELSE "0")                       /*****/    NO-LOCK
&Scoped-define OPEN-QUERY-CONT-BRW2 OPEN QUERY {&SELF-NAME} FOR EACH T-CONTRACT WHERE T-CONTRACT.ClaimType  = LC_ClaimType                       /**Marlene 10/05/2004**/                       AND T-CONTRACT.PF_Payment = (IF HOSPITAL.MedComCheck THEN "1" ELSE "0")                       /*****/    NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CONT-BRW2 T-CONTRACT
&Scoped-define FIRST-TABLE-IN-QUERY-CONT-BRW2 T-CONTRACT


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW HOSPITAL.PIN ~
(IF INDEX("MF",PERSONS.Gender) > 0 THEN (PERSONS.FirstName +  " "  + PERSONS.Family) ELSE PERSONS.FirstName) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH HOSPITAL NO-LOCK, ~
      EACH PERSONS OF HOSPITAL NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH HOSPITAL NO-LOCK, ~
      EACH PERSONS OF HOSPITAL NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW HOSPITAL PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW HOSPITAL
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW PERSONS


/* Definitions for FRAME CHILD-UPDATE-FRAME                             */

/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS HOSPCONT.Effective_Date HOSPCONT.Contract_Ref ~
HOSPCONT.Period_Days[1] HOSPCONT.Period_Rate[1] HOSPCONT.PF_Payment ~
HOSPCONT.Inv_Discount HOSPCONT.TOvr_Rate 
&Scoped-define ENABLED-TABLES HOSPCONT
&Scoped-define FIRST-ENABLED-TABLE HOSPCONT
&Scoped-Define ENABLED-OBJECTS LC_ClaimType CONT-BRW B_OK_CHILD ~
B_Cancel_CHILD BN_First_Child BN_Prev_Child BN_Next_Child BN_Last_Child ~
B_HELP_CHILD 
&Scoped-Define DISPLAYED-FIELDS HOSPITAL.PIN HOSPCONT.Effective_Date ~
HOSPCONT.Contract_Ref HOSPCONT.Period_Days[1] HOSPCONT.Period_Rate[1] ~
HOSPCONT.PF_Payment HOSPCONT.Inv_Discount HOSPCONT.Period_Days[2] ~
HOSPCONT.TOvr_Rate 
&Scoped-define DISPLAYED-TABLES HOSPITAL HOSPCONT
&Scoped-define FIRST-DISPLAYED-TABLE HOSPITAL
&Scoped-define SECOND-DISPLAYED-TABLE HOSPCONT
&Scoped-Define DISPLAYED-OBJECTS Hosp-Name LL_Hospital LC_ClaimType 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LL_Hospital LL_Doctor LL_Other HOSPITAL.MedComCheck ~
HOSPITAL.DoctorPIN LC_Doctor HOSPITAL.Adm_Contact HOSPITAL.Mgt_Contact ~
HOSPITAL.Fin_Contact LC_IPInv LC_OPInv HOSPITAL.MedComPIN ~
HOSPITAL.Med_Contact ORDER-FILL 
&Scoped-define List-2 HOSPITAL.Adm_Contact HOSPITAL.Mgt_Contact ~
HOSPITAL.Fin_Contact HOSPITAL.Mgt_Info HOSPITAL.MedComCheck ~
HOSPITAL.MedComPIN HOSPITAL.Med_Contact HOSPITAL.Med_Info ~
HOSPITAL.DoctorPIN HOSPITAL.IPCur_Code HOSPITAL.OPCur_Code 
&Scoped-define List-3 HOSPCONT.Contract_Ref HOSPCONT.Period_Days[1] ~
HOSPCONT.Period_Rate[1] HOSPCONT.PF_Payment HOSPCONT.Inv_Discount ~
HOSPCONT.Period_Days[2] HOSPCONT.TOvr_Rate LC_ClaimType 
&Scoped-define List-5 HOSPCONT.Inv_Discount LC_ClaimType ~
HOSPCONT.PF_Payment HOSPCONT.TOvr_Rate 
&Scoped-define List-6 RECT-103 HOSPCONT.Inv_Discount LC_ClaimType CONT-BRW2 ~
HOSPCONT.PF_Payment HOSPCONT.TOvr_Rate LC_Desc HOSPCONT.Period_Days[2] ~
HOSPCONT.Period_Rate[1] HOSPCONT.Period_Days[1] 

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
     SIZE 68.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ClaimType AS CHARACTER INITIAL "I" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "In-Patient", "I",
"Out-Patient", "O"
     SIZE 15.2 BY 2.43
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-100
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18 BY 3.

DEFINE RECTANGLE RECT-102
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 103 BY 11.76.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 88.8 BY 1.67.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 120.6 BY 2.43.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27 BY 3.81.

DEFINE RECTANGLE RECT-98
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 29 BY 3.81.

DEFINE RECTANGLE RECT-99
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 65.4 BY 3.81.

DEFINE VARIABLE LL_Hospital AS LOGICAL INITIAL no 
     LABEL "Hospital Contract" 
     VIEW-AS TOGGLE-BOX
     SIZE 27.8 BY .81
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE BUTTON Bn_Managers 
     LABEL "Define HCP Managers..." 
     SIZE 27 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Find 
     IMAGE-UP FILE "icons\query1_u":U
     IMAGE-DOWN FILE "icons\query1_d":U
     IMAGE-INSENSITIVE FILE "icons\query1_h":U
     LABEL "Find":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "Order":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE LC_Desc AS CHARACTER FORMAT "X(256)":U INITIAL " Contract Discounts" 
      VIEW-AS TEXT 
     SIZE 19.8 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Doctor AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/Dr" 
      VIEW-AS TEXT 
     SIZE 52.2 BY .62 TOOLTIP "Controlling Physician"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_IPInv AS CHARACTER FORMAT "X(256)":U 
     LABEL "I/P Invoice" 
      VIEW-AS TEXT 
     SIZE 36.2 BY .62 TOOLTIP "In-Patient Invoice C/Y"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_OPInv AS CHARACTER FORMAT "X(256)":U 
     LABEL "O/P Invoice" 
      VIEW-AS TEXT 
     SIZE 36.2 BY .62 TOOLTIP "Out-Patient Invoice C/Y"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     LABEL "Order" 
      VIEW-AS TEXT 
     SIZE 28 BY .62
     FGCOLOR 0  NO-UNDO.

DEFINE RECTANGLE MAIN-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 60.2 BY 7.81.

DEFINE RECTANGLE RECT-103
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 11.81.

DEFINE RECTANGLE RECT-104
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 23.6 BY 2.62.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 120.4 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE LL_Doctor AS LOGICAL INITIAL no 
     LABEL "Doctor" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.2 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Other AS LOGICAL INITIAL no 
     LABEL "Other" 
     VIEW-AS TOGGLE-BOX
     SIZE 12.2 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE Doctor-Name AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 85.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_IPCur AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 31.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_OPCur AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 31.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_HCPType AS INTEGER 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Hospital", 1,
"Doctor", 2,
"Other", 3
     SIZE 48.2 BY .91
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 91.6 BY 1.81.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 120.8 BY 16.24.

DEFINE RECTANGLE RECT-96
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 120.8 BY 2.

DEFINE RECTANGLE RECT-97
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 120.8 BY 9.76.

DEFINE BUTTON B_Cancel_ORDER AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Help_ORDER DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_OK_ORDER AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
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
      HOSPCONT SCROLLING.

DEFINE QUERY CONT-BRW FOR 
      T-CONTRACT SCROLLING.

DEFINE QUERY CONT-BRW2 FOR 
      T-CONTRACT SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      HOSPITAL, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      HOSPCONT.Contract_Ref FORMAT "X(20)":U COLUMN-FGCOLOR 4
      HOSPCONT.Effective_Date COLUMN-LABEL "  Effective" FORMAT "99/99/9999":U
            COLUMN-FGCOLOR 4
      (ENTRY (INTEGER(INV_DISCOUNT) + 1,"on Sum Incurred (SI),on (SI) - NSSF,Discounted Invoice",",")) COLUMN-LABEL "Discount Type" FORMAT "x(23)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 60.2 BY 5.33
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE CONT-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CONT-BRW MAIN-WIN _FREEFORM
  QUERY CONT-BRW DISPLAY
      T-CONTRACT.ItemDesc  FORMAT "X(40)"  COLUMN-LABEL " Invoice Item" COLUMN-FGCOLOR 1 COLUMN-FONT 4
      T-CONTRACT.DiscRate  FORMAT ">9.99"  COLUMN-LABEL " Lux!Disc %"   COLUMN-FGCOLOR 1
      T-CONTRACT.DiscRate1 FORMAT ">9.99"  COLUMN-LABEL " 1st!Disc %"   COLUMN-FGCOLOR 1
      T-CONTRACT.DiscRate2 FORMAT ">9.99"  COLUMN-LABEL " 2nd!Disc %"   COLUMN-FGCOLOR 1
      T-CONTRACT.DiscRate3 FORMAT ">9.99"  COLUMN-LABEL " 3rd!Disc %"   COLUMN-FGCOLOR 1
      T-CONTRACT.EPDisc    FORMAT "yes/no" COLUMN-LABEL "Apply!E.P.Disc?" COLUMN-FGCOLOR 1 COLUMN-BGCOLOR 15 COLUMN-FONT 4 
      T-CONTRACT.PayTo     FORMAT "yes/no" COLUMN-LABEL "Pay to!Med.Com?" COLUMN-FGCOLOR 1 COLUMN-BGCOLOR 15 COLUMN-FONT 4 
  ENABLE 
      T-CONTRACT.DiscRate
      T-CONTRACT.DiscRate1
      T-CONTRACT.DiscRate2
      T-CONTRACT.DiscRate3
      T-CONTRACT.EPDisc
      T-CONTRACT.PayTo
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 100.6 BY 11.1
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE CONT-BRW2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CONT-BRW2 MAIN-WIN _FREEFORM
  QUERY CONT-BRW2 DISPLAY
      T-CONTRACT.ItemDesc  FORMAT "X(31)" COLUMN-LABEL " Invoice Item" COLUMN-FGCOLOR 1 COLUMN-FONT 4
      (IF T-CONTRACT.DiscRate  > 0 THEN TRIM(STRING(T-CONTRACT.DiscRate, ">9.99")) ELSE "") FORMAT "X(5)" COLUMN-LABEL "Disc %"   COLUMN-FGCOLOR 1
      T-CONTRACT.EPDisc    FORMAT "yes/"  COLUMN-LABEL "E.P.!Disc?" COLUMN-FGCOLOR 1 COLUMN-FONT 4
      T-CONTRACT.PayTo     FORMAT "yes/"  COLUMN-LABEL "Pay! M/C?" COLUMN-FGCOLOR 1 COLUMN-FONT 4
      (IF T-CONTRACT.DiscRate  > 0 THEN TRIM(STRING(T-CONTRACT.DiscRate, ">9.99")) ELSE "") FORMAT "X(5)" COLUMN-LABEL " Lux!Disc %"   COLUMN-FGCOLOR 9
      (IF T-CONTRACT.DiscRate1 > 0 THEN TRIM(STRING(T-CONTRACT.DiscRate1,">9.99")) ELSE "") FORMAT "X(5)" COLUMN-LABEL " 1st!Disc %"   COLUMN-FGCOLOR 9
      (IF T-CONTRACT.DiscRate2 > 0 THEN TRIM(STRING(T-CONTRACT.DiscRate2,">9.99")) ELSE "") FORMAT "X(5)" COLUMN-LABEL " 2nd!Disc %"   COLUMN-FGCOLOR 9
      (IF T-CONTRACT.DiscRate3 > 0 THEN TRIM(STRING(T-CONTRACT.DiscRate3,">9.99")) ELSE "") FORMAT "X(5)" COLUMN-LABEL " 3rd!Disc %"   COLUMN-FGCOLOR 9
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 57.8 BY 8.48
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      HOSPITAL.PIN FORMAT ">>>>>>>9":U COLUMN-FGCOLOR 4
      (IF INDEX("MF",PERSONS.Gender) > 0 THEN (PERSONS.FirstName +  " "  + PERSONS.Family) ELSE PERSONS.FirstName) COLUMN-LABEL " H/C Provider Name" FORMAT "X(46)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 59.8 BY 10.48
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME CHILD-UPDATE-FRAME
     HOSPITAL.PIN AT ROW 1.14 COL 14.8 COLON-ALIGNED
          LABEL "H/C Provider"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     Hosp-Name AT ROW 1.14 COL 29.6 COLON-ALIGNED NO-LABEL
     LL_Hospital AT ROW 2.48 COL 3.4 HELP
          "You Cannot Change this Value"
     HOSPCONT.Effective_Date AT ROW 3.52 COL 14.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     HOSPCONT.Contract_Ref AT ROW 3.52 COL 83.4 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 36 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     HOSPCONT.Period_Days[1] AT ROW 5.57 COL 46.4 COLON-ALIGNED AUTO-RETURN 
          LABEL "If  Paid  within"
          VIEW-AS FILL-IN 
          SIZE 5.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     HOSPCONT.Period_Rate[1] AT ROW 5.57 COL 83 COLON-ALIGNED AUTO-RETURN 
          LABEL "days of Invoice date, apply"
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     HOSPCONT.PF_Payment AT ROW 5.62 COL 97.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Health Care Provider", "0":U,
"Medical Committee", "1":U
          SIZE 23.8 BY 3.1
          FGCOLOR 1 FONT 4
     HOSPCONT.Inv_Discount AT ROW 5.67 COL 4.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "on Sum Incurred (SI)", "0":U,
"on (SI) - NSSF", "1":U,
"Discounted Inv. or N/A", "2":U
          SIZE 25.8 BY 3
          FGCOLOR 1 FONT 4
     HOSPCONT.Period_Days[2] AT ROW 6.76 COL 46.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "else Pay after" FORMAT ">>9"
          VIEW-AS FILL-IN 
          SIZE 5.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     HOSPCONT.TOvr_Rate AT ROW 8.05 COL 71.8
          VIEW-AS TOGGLE-BOX
          SIZE 23.2 BY .71
          FGCOLOR 1 FONT 4
     LC_ClaimType AT ROW 9.76 COL 4.2 HELP
          "Select Invoice Type" NO-LABEL
     CONT-BRW AT ROW 9.81 COL 21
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
     RECT-99 AT ROW 5.14 COL 30.6
     RECT-9 AT ROW 5.14 COL 95.6
     RECT-100 AT ROW 9.38 COL 2
     RECT-102 AT ROW 9.38 COL 19.6
     RECT-2 AT ROW 21.24 COL 2.2
     RECT-8 AT ROW 2.81 COL 2
     RECT-98 AT ROW 5.14 COL 2
     " Discount Type" VIEW-AS TEXT
          SIZE 15.2 BY .71 AT ROW 4.76 COL 3.4
          FONT 4
     " Early Payment Discount" VIEW-AS TEXT
          SIZE 24.2 BY .71 AT ROW 4.76 COL 32.2
          FONT 4
     " Pay Professional fees to" VIEW-AS TEXT
          SIZE 24 BY .71 AT ROW 4.76 COL 97
          FONT 4
     "days of Invoice date." VIEW-AS TEXT
          SIZE 22.8 BY .67 AT ROW 7 COL 55
     " Invoice Type" VIEW-AS TEXT
          SIZE 14.4 BY .67 AT ROW 9 COL 3.4
          FONT 4
     " Invoice Items Discounts" VIEW-AS TEXT
          SIZE 24.8 BY .67 AT ROW 9 COL 21.2
          FONT 4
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
     B_OK_ORDER AT ROW 5.71 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.71 COL 21.2 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 5.71 COL 55.8 HELP
          "Help"
     RECT-3 AT ROW 5.43 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 30.01 ROW 3.88
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     HOSPITAL.PIN AT ROW 1.24 COL 20.2 COLON-ALIGNED AUTO-RETURN 
          LABEL "H/C Provider"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     Hosp-Name AT ROW 1.24 COL 33.8 COLON-ALIGNED NO-LABEL FORMAT "X(256)":U
          VIEW-AS FILL-IN 
          SIZE 85.4 BY 1.05 TOOLTIP "Health Care Provider"
          BGCOLOR 1 FGCOLOR 15 FONT 4
     LI_HCPType AT ROW 2.43 COL 72.4 NO-LABEL
     HOSPITAL.Adm_Contact AT ROW 3.38 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(80)"
          VIEW-AS FILL-IN 
          SIZE 99 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     HOSPITAL.Mgt_Contact AT ROW 4.48 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(80)"
          VIEW-AS FILL-IN 
          SIZE 99 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     HOSPITAL.Fin_Contact AT ROW 5.57 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(80)"
          VIEW-AS FILL-IN 
          SIZE 99 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     HOSPITAL.Mgt_Info AT ROW 6.76 COL 22.4 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 99 BY 3.52
          BGCOLOR 15 FGCOLOR 1 FONT 4
     HOSPITAL.MedComCheck AT ROW 11.05 COL 22.4
          LABEL "Settle to Medical Committee"
          VIEW-AS TOGGLE-BOX
          SIZE 41.8 BY 1.05
          FGCOLOR 1 FONT 23
     HOSPITAL.MedComPIN AT ROW 11.05 COL 74.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Using PIN" FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05 TOOLTIP "Medical Committee PIN Used for Settlement"
     HOSPITAL.Med_Contact AT ROW 12.19 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Comittee" FORMAT "X(80)"
          VIEW-AS FILL-IN 
          SIZE 99 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     HOSPITAL.Med_Info AT ROW 13.24 COL 22.4 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 99 BY 3.52
          BGCOLOR 15 FGCOLOR 1 FONT 4
     HOSPITAL.DoctorPIN AT ROW 17.48 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "PIN"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05 TOOLTIP "Controlling Physician PIN"
          BGCOLOR 15 FGCOLOR 1 
     Doctor-Name AT ROW 17.48 COL 34 COLON-ALIGNED NO-LABEL
     HOSPITAL.IPCur_Code AT ROW 19.24 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "I/P Invoice in"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05 TOOLTIP "I/P Invoice Currency"
          BGCOLOR 15 FGCOLOR 1 
     LC_IPCur AT ROW 19.24 COL 26.6 COLON-ALIGNED NO-LABEL
     HOSPITAL.OPCur_Code AT ROW 19.24 COL 82.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "O/P Invoice in"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_OPCur AT ROW 19.24 COL 88.4 COLON-ALIGNED NO-LABEL
     B_OK_MAIN AT ROW 21.33 COL 3.4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 21.33 COL 19.6 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 21.33 COL 63.2
     BN_Prev_Main AT ROW 21.33 COL 68.8
     BN_Next_Main AT ROW 21.33 COL 74.4
     BN_Last_Main AT ROW 21.33 COL 80
     B_HELP_MAIN AT ROW 21.33 COL 86.6 HELP
          "Help"
     RECT-96 AT ROW 17.1 COL 1.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123 BY 23.1
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     RECT-10 AT ROW 2.86 COL 1.8
     RECT-97 AT ROW 10.81 COL 1.8
     RECT-1 AT ROW 21.1 COL 2
     " Contacts" VIEW-AS TEXT
          SIZE 9.8 BY .62 AT ROW 2.52 COL 2.8
          FGCOLOR 0 FONT 4
     "Info:" VIEW-AS TEXT
          SIZE 4.8 BY .71 AT ROW 6.76 COL 17.2
     " Medical Committee" VIEW-AS TEXT
          SIZE 19.4 BY .67 AT ROW 10.48 COL 2.8
          FONT 4
     "Info:" VIEW-AS TEXT
          SIZE 4.8 BY .71 AT ROW 13.24 COL 16.6
     " Controlling Physician" VIEW-AS TEXT
          SIZE 21 BY .67 AT ROW 16.76 COL 2.8
          FONT 4
     " Currencies" VIEW-AS TEXT
          SIZE 11.4 BY .67 AT ROW 18.67 COL 2.8
          FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123 BY 23.1
         FONT 8
         TITLE "Health Care Provider":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 3 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 8.6 HELP
          "Add a New Record"
     B_Edit AT ROW 1.38 COL 14.2 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.38 COL 19.8 HELP
          "Delete Selected Record"
     B_Find AT ROW 1.38 COL 25.6 HELP
          "Find Hospital"
     B_ORDER AT ROW 1.38 COL 98 HELP
          "Set Display Order"
     B_Reports AT ROW 1.38 COL 103.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 109.2 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 114.8 HELP
          "Exit this Process"
     Bn_Managers AT ROW 1.48 COL 34.4 HELP
          "Define Heatlh Care Managers"
     MAIN-BRW AT ROW 3.86 COL 1.6 HELP
          "Select Health Care Provider"
     CHILD-BRW AT ROW 3.86 COL 61.8 HELP
          "Select H/C Provider Contract"
     HOSPCONT.Inv_Discount AT ROW 9.38 COL 86.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "/Sum Incurred (SI)", "0":U,
"/(SI) - SS", "1":U,
"Discounted Invoice", "2":U
          SIZE 22.6 BY 2.43 TOOLTIP "Discount Application Mode"
          FGCOLOR 1 FONT 4
     LC_ClaimType AT ROW 10 COL 64.4 HELP
          "Select Invoice Type" NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "In-Patient", "I":U,
"Out-Patient", "O":U
          SIZE 15 BY 1.86 TOOLTIP "Select Invoice Type"
          FGCOLOR 4 FONT 4
     CONT-BRW2 AT ROW 12.62 COL 62.6 HELP
          "Contract Invoice Items Details"
     LL_Hospital AT ROW 14.52 COL 2.8
          LABEL "Hospital"
          VIEW-AS TOGGLE-BOX
          SIZE 15.8 BY .81
          FGCOLOR 4 FONT 23
     LL_Doctor AT ROW 14.52 COL 25.2
     LL_Other AT ROW 14.52 COL 47.4
     HOSPITAL.MedComCheck AT ROW 20.43 COL 8.8
          VIEW-AS TOGGLE-BOX
          SIZE 30.8 BY .62
          FGCOLOR 1 FONT 4
     HOSPCONT.PF_Payment AT ROW 21.24 COL 62.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "To Hospital", "0":U,
"To Medical Committee", "1":U
          SIZE 25 BY 1.67 TOOLTIP "Pay to"
          FGCOLOR 1 FONT 4
     HOSPCONT.TOvr_Rate AT ROW 23.14 COL 63
          VIEW-AS TOGGLE-BOX
          SIZE 23.2 BY .62
          FGCOLOR 3 FONT 4
     LC_Desc AT ROW 11.86 COL 61.6 COLON-ALIGNED NO-LABEL
     HOSPITAL.DoctorPIN AT ROW 15.52 COL 6.8 COLON-ALIGNED
          LABEL "C/D#" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 13 BY .62 TOOLTIP "Controlling Physician PIN"
          BGCOLOR 15 FGCOLOR 1 
     LC_Doctor AT ROW 16.19 COL 6.8 COLON-ALIGNED
     HOSPITAL.Adm_Contact AT ROW 16.86 COL 6.8 COLON-ALIGNED
          LABEL "Adm"
           VIEW-AS TEXT 
          SIZE 52.2 BY .62 TOOLTIP "Admission Contact"
          BGCOLOR 15 FGCOLOR 4 FONT 4
     HOSPITAL.Mgt_Contact AT ROW 17.52 COL 6.8 COLON-ALIGNED
          LABEL "Mgt"
           VIEW-AS TEXT 
          SIZE 52.2 BY .62 TOOLTIP "Management Contact"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     HOSPITAL.Fin_Contact AT ROW 18.19 COL 6.8 COLON-ALIGNED
          LABEL "Fin"
           VIEW-AS TEXT 
          SIZE 52.2 BY .62 TOOLTIP "Financial Contact"
          BGCOLOR 15 FGCOLOR 4 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123 BY 23.1
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LC_IPInv AT ROW 18.86 COL 22.8 COLON-ALIGNED
     LC_OPInv AT ROW 19.52 COL 22.8 COLON-ALIGNED
     HOSPITAL.MedComPIN AT ROW 21.24 COL 6.8 COLON-ALIGNED
          LABEL "M/C#" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 13 BY .62 TOOLTIP "Medical Commitee PIN"
          BGCOLOR 15 FGCOLOR 1 
     HOSPCONT.Period_Days[2] AT ROW 21.29 COL 105.2 COLON-ALIGNED
          LABEL "Pay after" FORMAT " >>> days"
           VIEW-AS TEXT 
          SIZE 12.8 BY .62
          BGCOLOR 9 FGCOLOR 14 
     HOSPITAL.Med_Contact AT ROW 21.91 COL 6.8 COLON-ALIGNED
          LABEL "M/C"
           VIEW-AS TEXT 
          SIZE 52.2 BY .62 TOOLTIP "Medical Comittee Contact"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     HOSPCONT.Period_Rate[1] AT ROW 22.52 COL 105.2 COLON-ALIGNED
          LABEL "Early Paymt Disc" FORMAT " >9.99 %"
           VIEW-AS TEXT 
          SIZE 12.8 BY .62
          BGCOLOR 9 FGCOLOR 15 
     HOSPCONT.Period_Days[1] AT ROW 23.14 COL 105.2 COLON-ALIGNED
          LABEL "if Paid within" FORMAT " >>9 days"
           VIEW-AS TEXT 
          SIZE 12.8 BY .62 TOOLTIP "of Invoice Reception"
          BGCOLOR 9 FGCOLOR 15 
     ORDER-FILL AT ROW 23.33 COL 7.2 COLON-ALIGNED
     MAIN-RECT AT ROW 14.91 COL 1.6
     TOOLBAR-RECT AT ROW 1.14 COL 1.6
     RECT-104 AT ROW 9.62 COL 61.8
     RECT-103 AT ROW 12.14 COL 61.8
     " Contracts" VIEW-AS TEXT
          SIZE 11.2 BY .71 AT ROW 3.1 COL 61.8
          FGCOLOR 0 
     "Health Care Providers" VIEW-AS TEXT
          SIZE 25 BY .67 AT ROW 3.14 COL 2.8
          FGCOLOR 0 
     " Invoice" VIEW-AS TEXT
          SIZE 8.6 BY .62 AT ROW 9.29 COL 63.6
          FONT 4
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
         COLUMN             = 17
         ROW                = 3.57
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
/* BROWSE-TAB CONT-BRW LC_ClaimType CHILD-UPDATE-FRAME */
ASSIGN 
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HOSPCONT-FORM".

/* SETTINGS FOR FILL-IN HOSPCONT.Contract_Ref IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
ASSIGN 
       HOSPCONT.Effective_Date:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN Hosp-Name IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET HOSPCONT.Inv_Discount IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR RADIO-SET LC_ClaimType IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Hospital IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN HOSPCONT.Period_Days[1] IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN HOSPCONT.Period_Days[2] IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE 3 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN HOSPCONT.Period_Rate[1] IN FRAME CHILD-UPDATE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR RADIO-SET HOSPCONT.PF_Payment IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN HOSPITAL.PIN IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR RECTANGLE RECT-100 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-102 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-98 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-99 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX HOSPCONT.TOvr_Rate IN FRAME CHILD-UPDATE-FRAME
   3                                                                    */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Bn_Managers MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW MAIN-BRW MAIN-FRAME */
/* BROWSE-TAB CONT-BRW2 LC_ClaimType MAIN-FRAME */
/* SETTINGS FOR FILL-IN HOSPITAL.Adm_Contact IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR BUTTON Bn_Managers IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HOSPITAL-MAIN".

/* SETTINGS FOR BROWSE CONT-BRW2 IN FRAME MAIN-FRAME
   6                                                                    */
ASSIGN 
       CONT-BRW2:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 1.

/* SETTINGS FOR FILL-IN HOSPITAL.DoctorPIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       HOSPITAL.DoctorPIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN HOSPITAL.Fin_Contact IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR RADIO-SET HOSPCONT.Inv_Discount IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5 6                                             */
ASSIGN 
       HOSPCONT.Inv_Discount:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET LC_ClaimType IN FRAME MAIN-FRAME
   5 6                                                                  */
/* SETTINGS FOR FILL-IN LC_Desc IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LC_Doctor IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_IPInv IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_OPInv IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Doctor IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Hospital IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Other IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RECTANGLE MAIN-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX HOSPITAL.MedComCheck IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN HOSPITAL.MedComPIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       HOSPITAL.MedComPIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN HOSPITAL.Med_Contact IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN HOSPITAL.Mgt_Contact IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN HOSPCONT.Period_Days[1] IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN HOSPCONT.Period_Days[2] IN FRAME MAIN-FRAME
   NO-ENABLE 6 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN HOSPCONT.Period_Rate[1] IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       HOSPCONT.Period_Rate[1]:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET HOSPCONT.PF_Payment IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5 6                                             */
ASSIGN 
       HOSPCONT.PF_Payment:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-103 IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR RECTANGLE RECT-104 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR TOGGLE-BOX HOSPCONT.TOvr_Rate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5 6                                             */
ASSIGN 
       HOSPCONT.TOvr_Rate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN HOSPITAL.Adm_Contact IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HOSPITAL-FORM".

/* SETTINGS FOR FILL-IN Doctor-Name IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN HOSPITAL.DoctorPIN IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       HOSPITAL.DoctorPIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN HOSPITAL.Fin_Contact IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN Hosp-Name IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN HOSPITAL.IPCur_Code IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN LC_IPCur IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_OPCur IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX HOSPITAL.MedComCheck IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN HOSPITAL.MedComPIN IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
ASSIGN 
       HOSPITAL.MedComPIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN HOSPITAL.Med_Contact IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR EDITOR HOSPITAL.Med_Info IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       HOSPITAL.Med_Info:AUTO-INDENT IN FRAME MAIN-UPDATE-FRAME      = TRUE.

/* SETTINGS FOR FILL-IN HOSPITAL.Mgt_Contact IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR EDITOR HOSPITAL.Mgt_Info IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       HOSPITAL.Mgt_Info:AUTO-INDENT IN FRAME MAIN-UPDATE-FRAME      = TRUE.

/* SETTINGS FOR FILL-IN HOSPITAL.OPCur_Code IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN HOSPITAL.PIN IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL                                                            */
ASSIGN 
       HOSPITAL.PIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-10 IN FRAME MAIN-UPDATE-FRAME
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
"HOSPCONT.Contract_Ref" ? ? "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.HOSPCONT.Effective_Date
"HOSPCONT.Effective_Date" "  Effective" ? "date" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(ENTRY (INTEGER(INV_DISCOUNT) + 1,""on Sum Incurred (SI),on (SI) - NSSF,Discounted Invoice"","",""))" "Discount Type" "x(23)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME CHILD-UPDATE-FRAME
/* Query rebuild information for FRAME CHILD-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME CHILD-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CONT-BRW
/* Query rebuild information for BROWSE CONT-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
FOR EACH T-CONTRACT WHERE T-CONTRACT.ClaimType = LC_ClaimType
                      /**Marlene 10/05/2004**/
                      AND T-CONTRACT.PF_Payment= HOSPCONT.PF_Payment
                      /*****/  NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE CONT-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CONT-BRW2
/* Query rebuild information for BROWSE CONT-BRW2
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
FOR EACH T-CONTRACT WHERE T-CONTRACT.ClaimType  = LC_ClaimType
                      /**Marlene 10/05/2004**/
                      AND T-CONTRACT.PF_Payment = (IF HOSPITAL.MedComCheck THEN "1" ELSE "0")
                      /*****/    NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE CONT-BRW2 */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.HOSPITAL,ims.PERSONS OF ims.HOSPITAL"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.HOSPITAL.PIN
"HOSPITAL.PIN" ? ? "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(IF INDEX(""MF"",PERSONS.Gender) > 0 THEN (PERSONS.FirstName +  "" ""  + PERSONS.Family) ELSE PERSONS.FirstName)" " H/C Provider Name" "X(46)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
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
&Scoped-define SELF-NAME HOSPITAL.Adm_Contact
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPITAL.Adm_Contact MAIN-WIN
ON ENTRY OF HOSPITAL.Adm_Contact IN FRAME MAIN-UPDATE-FRAME /* Admission */
DO:
   ASSIGN HOSPITAL.DoctorPIN:SENSITIVE = LL_Hospital.
   APPLY "VALUE-CHANGED" TO HOSPITAL.MedComCheck.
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_CHILD MAIN-WIN
ON ENTRY OF B_OK_CHILD IN FRAME CHILD-UPDATE-FRAME /* OK */
DO:
    RUN OpenChildContract.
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
   ASSIGN LC_CLaimType = "I"
          Bn_Managers:SENSITIVE = no.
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
      DISPLAY {&LIST-5} {&LIST-6} WITH FRAME MAIN-FRAME.
      ENABLE  {&LIST-5} WITH FRAME MAIN-FRAME.
      IF LL_Hospital THEN DO:
         ASSIGN LC_ClaimType:SENSITIVE = yes.
      END.
      ELSE DO:
         ASSIGN LC_ClaimType = "O"
                LC_ClaimType:SCREEN-VALUE = "O"
                LC_ClaimType:SENSITIVE = no.
      END.
      RUN LoadRates.
      RUN OpenMainContract.
   END.
   ELSE DO:
      HIDE {&LIST-6} IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CONT-BRW2
&Scoped-define SELF-NAME CONT-BRW2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CONT-BRW2 MAIN-WIN
ON ENTRY OF CONT-BRW2 IN FRAME MAIN-FRAME
DO:
   DISABLE B_Add B_Delete B_Edit B_Open B_ORDER Bn_Managers WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME HOSPCONT.Contract_Ref
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPCONT.Contract_Ref MAIN-WIN
ON ENTRY OF HOSPCONT.Contract_Ref IN FRAME CHILD-UPDATE-FRAME /* Reference */
DO:
   IF LL_Hospital THEN DO:
      ASSIGN LC_ClaimType:SENSITIVE = yes.
      IF NOT HOSPITAL.MedComCheck THEN DO:
         ASSIGN HOSPCONT.PF_Payment = "0".
         DISPLAY HOSPCONT.PF_Payment WITH FRAME CHILD-UPDATE-FRAME.
         APPLY "VALUE-CHANGED" TO HOSPCONT.PF_Payment.
         HOSPCONT.PF_Payment:SENSITIVE = no.
      END.
      ELSE DO:
         HOSPCONT.PF_Payment:SENSITIVE = HOSPITAL.MedComCheck.
         APPLY "VALUE-CHANGED" TO HOSPCONT.PF_Payment.
      END.
      RUN OpenChildContract.
   END.
   ELSE DO:
      ASSIGN LC_ClaimType = "O"
             LC_ClaimType:SCREEN-VALUE = LC_ClaimType
             LC_ClaimType:SENSITIVE = no
             HOSPCONT.PF_Payment = "0"
             HOSPCONT.PF_Payment:SCREEN-VALUE = "0"
             HOSPCONT.PF_Payment:SENSITIVE = no.
      RUN OpenChildContract.
      RUN SetOPBrowse.
   END.
   HOSPCONT.Period_Days[2]:SENSITIVE = (HOSPCONT.Period_Days[1] = 0).
   APPLY "VALUE-CHANGED" TO HOSPCONT.Inv_Discount.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME HOSPITAL.DoctorPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPITAL.DoctorPIN MAIN-WIN
ON HELP OF HOSPITAL.DoctorPIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPITAL.DoctorPIN MAIN-WIN
ON LEAVE OF HOSPITAL.DoctorPIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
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
&Scoped-define SELF-NAME HOSPCONT.Effective_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPCONT.Effective_Date MAIN-WIN
ON ENTRY OF HOSPCONT.Effective_Date IN FRAME CHILD-UPDATE-FRAME /* Effective */
DO:
   IF LL_Hospital THEN DO:
      ASSIGN LC_ClaimType:SENSITIVE = yes.
   END.
   ELSE DO:
      ASSIGN LC_ClaimType = "O"
             LC_ClaimType:SCREEN-VALUE = LC_CLaimType
             LC_ClaimType:SENSITIVE = no
             HOSPCONT.PF_Payment = "0"
             HOSPCONT.PF_Payment:SCREEN-VALUE = "0"
             HOSPCONT.PF_Payment:SENSITIVE = no.
   END.
   HOSPCONT.Period_Days[2]:SENSITIVE = (HOSPCONT.Period_Days[1] = 0).
   RUN OpenChildContract.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPCONT.Effective_Date MAIN-WIN
ON LEAVE OF HOSPCONT.Effective_Date IN FRAME CHILD-UPDATE-FRAME /* Effective */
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME HOSPCONT.Inv_Discount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPCONT.Inv_Discount MAIN-WIN
ON VALUE-CHANGED OF HOSPCONT.Inv_Discount IN FRAME MAIN-FRAME /* Discount type */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME HOSPCONT.Inv_Discount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPCONT.Inv_Discount MAIN-WIN
ON VALUE-CHANGED OF HOSPCONT.Inv_Discount IN FRAME CHILD-UPDATE-FRAME /* Discount type */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "2" THEN DO:
      ASSIGN T-CONTRACT.DiscRate:READ-ONLY IN BROWSE CONT-BRW = yes
             T-CONTRACT.DiscRate:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.DiscRate:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 7
             T-CONTRACT.DiscRate1:READ-ONLY IN BROWSE CONT-BRW = yes
             T-CONTRACT.DiscRate1:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.DiscRate1:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 7
             T-CONTRACT.DiscRate2:READ-ONLY IN BROWSE CONT-BRW = yes
             T-CONTRACT.DiscRate2:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.DiscRate2:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 7
             T-CONTRACT.DiscRate3:READ-ONLY IN BROWSE CONT-BRW = yes
             T-CONTRACT.DiscRate3:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.DiscRate3:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 7.
      FOR EACH T-CONTRACT:
          ASSIGN T-CONTRACT.DiscRate  = 0
                 T-CONTRACT.DiscRate1 = 0
                 T-CONTRACT.DiscRate2 = 0
                 T-CONTRACT.DiscRate3 = 0.
      END.
   END.
   ELSE DO:
      ASSIGN T-CONTRACT.DiscRate:READ-ONLY IN BROWSE CONT-BRW = no
             T-CONTRACT.DiscRate:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 1
             T-CONTRACT.DiscRate:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.DiscRate1:READ-ONLY IN BROWSE CONT-BRW = (LC_ClaimType = "O")
             T-CONTRACT.DiscRate1:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 1
             T-CONTRACT.DiscRate1:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.DiscRate2:READ-ONLY IN BROWSE CONT-BRW = (LC_ClaimType = "O")
             T-CONTRACT.DiscRate2:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 1
             T-CONTRACT.DiscRate2:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.DiscRate3:READ-ONLY IN BROWSE CONT-BRW = (LC_ClaimType = "O")
             T-CONTRACT.DiscRate3:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 1
             T-CONTRACT.DiscRate3:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 15.
   END.
   CONT-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME HOSPITAL.IPCur_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPITAL.IPCur_Code MAIN-WIN
ON HELP OF HOSPITAL.IPCur_Code IN FRAME MAIN-UPDATE-FRAME /* I/P Invoice in */
DO:
  &SCOPED-DEFINE DESC-FIELD LC_IPCur
  &SCOPED-DEFINE DISPLAY-MSG NO
  {incl\FldHelp.i "help\Cur_Code.w(no,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPITAL.IPCur_Code MAIN-WIN
ON LEAVE OF HOSPITAL.IPCur_Code IN FRAME MAIN-UPDATE-FRAME /* I/P Invoice in */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "" THEN DO:
      ASSIGN LC_IPCur = ""
             LC_IPCur:SCREEN-VALUE = "".
      RETURN.
   END.
   RUN lib\GetCYDes.p ({&SELF-NAME}, yes, OUTPUT LC_IPCur).
   LC_IPCur = ENTRY(1, LC_IPCur).
   DISPLAY LC_IPCur WITH FRAME MAIN-UPDATE-FRAME.
   IF RETURN-VALUE <> "" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LC_ClaimType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ClaimType MAIN-WIN
ON VALUE-CHANGED OF LC_ClaimType IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_ClaimType.
   RUN OpenMainContract.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME LC_ClaimType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ClaimType MAIN-WIN
ON VALUE-CHANGED OF LC_ClaimType IN FRAME CHILD-UPDATE-FRAME
DO:
   ASSIGN LC_ClaimType.
   RUN OpenChildContract.
   IF LC_ClaimType = "O" THEN DO:
      RUN SetOPBrowse.
      CONT-BRW:REFRESH().
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LL_Doctor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Doctor MAIN-WIN
ON VALUE-CHANGED OF LL_Doctor IN FRAME MAIN-FRAME /* Doctor */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME LL_Hospital
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Hospital MAIN-WIN
ON VALUE-CHANGED OF LL_Hospital IN FRAME CHILD-UPDATE-FRAME /* Hospital Contract */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LL_Hospital
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Hospital MAIN-WIN
ON VALUE-CHANGED OF LL_Hospital IN FRAME MAIN-FRAME /* Hospital */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Other
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Other MAIN-WIN
ON VALUE-CHANGED OF LL_Other IN FRAME MAIN-FRAME /* Other */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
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
   HIDE {&LIST-6} IN FRAME MAIN-FRAME.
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
      ASSIGN LC_ClaimType:SENSITIVE = yes
             Bn_Managers:SENSITIVE = (ENTRY(1,Bn_Managers:PRIVATE-DATA) = "1").
      IF LL_Hospital THEN DO:
         LC_ClaimType = "I".
         DISPLAY LC_ClaimType WITH FRAME MAIN-FRAME.
      END.
      APPLY "VALUE-CHANGED" TO CHILD-BRW.
   END.
   ELSE DO:
      HIDE {&LIST-1} IN FRAME MAIN-FRAME.
      ASSIGN LC_ClaimType:SENSITIVE = no
             Bn_Managers:SENSITIVE = no.
      APPLY "VALUE-CHANGED" TO CHILD-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME HOSPITAL.MedComCheck
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPITAL.MedComCheck MAIN-WIN
ON VALUE-CHANGED OF HOSPITAL.MedComCheck IN FRAME MAIN-UPDATE-FRAME /* Settle to Medical Committee */
DO:
   ASSIGN {&SELF-NAME}
          HOSPITAL.Med_Contact:SENSITIVE = NOT {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME HOSPITAL.MedComCheck
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPITAL.MedComCheck MAIN-WIN
ON VALUE-CHANGED OF HOSPITAL.MedComCheck IN FRAME MAIN-FRAME /* Settle to Medical Committee */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME HOSPITAL.MedComPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPITAL.MedComPIN MAIN-WIN
ON HELP OF HOSPITAL.MedComPIN IN FRAME MAIN-UPDATE-FRAME /* Using PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD     HOSPITAL.Med_Contact
  &SCOPED-DEFINE DISPLAY-MSG    yes
  &SCOPED-DEFINE NO-ASSIGN      yes
  {incl\PINHelp.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE NO-ASSIGN
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPITAL.MedComPIN MAIN-WIN
ON LEAVE OF HOSPITAL.MedComPIN IN FRAME MAIN-UPDATE-FRAME /* Using PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD  HOSPITAL.Med_Contact
  &SCOPED-DEFINE DISPLAY-MSG no
  IF INTEGER({&SELF-NAME}:SCREEN-VALUE) = 0 THEN DO:
     IF HOSPITAL.MedComCheck THEN DO:
        MESSAGE "Medical Committee PIN is Required!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
     END.
     ASSIGN {&SELF-NAME} = 0
            HOSPITAL.Med_Contact = ""
            HOSPITAL.Med_Contact:SCREEN-VALUE = ""
            HOSPITAL.Med_Contact:SENSITIVE = yes.
     RETURN.
  END.
  {incl\PINLeave.i}
  ASSIGN {&SELF-NAME}
         HOSPITAL.Med_Contact:SENSITIVE = no.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME HOSPITAL.OPCur_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPITAL.OPCur_Code MAIN-WIN
ON HELP OF HOSPITAL.OPCur_Code IN FRAME MAIN-UPDATE-FRAME /* O/P Invoice in */
DO:
  &SCOPED-DEFINE DESC-FIELD LC_OPCur
  &SCOPED-DEFINE DISPLAY-MSG NO
  {incl\FldHelp.i "help\Cur_Code.w(no,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPITAL.OPCur_Code MAIN-WIN
ON LEAVE OF HOSPITAL.OPCur_Code IN FRAME MAIN-UPDATE-FRAME /* O/P Invoice in */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "" THEN DO:
      ASSIGN LC_OPCur = ""
             LC_OPCur:SCREEN-VALUE = "".
      RETURN.
   END.
   RUN lib\GetCYDes.p ({&SELF-NAME}, yes, OUTPUT LC_OPCur).
   LC_OPCur = ENTRY(1, LC_OPCur).
   DISPLAY LC_OPCur WITH FRAME MAIN-UPDATE-FRAME.
   IF RETURN-VALUE <> "" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME HOSPCONT.Period_Days[1]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPCONT.Period_Days[1] MAIN-WIN
ON LEAVE OF HOSPCONT.Period_Days[1] IN FRAME CHILD-UPDATE-FRAME /* If  Paid  within */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = 0 THEN DO:
      ASSIGN HOSPCONT.Period_Rate[1]:SENSITIVE = no
             HOSPCONT.Period_Rate[1] = 0
             HOSPCONT.Period_Rate[1]:SCREEN-VALUE = ""
             T-CONTRACT.EPDisc:READ-ONLY IN BROWSE CONT-BRW = yes
             T-CONTRACT.EPDisc:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.EPDisc:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 7
             HOSPCONT.Period_Days[2]:SENSITIVE = yes.
      FOR EACH T-CONTRACT:
          ASSIGN T-CONTRACT.EPDisc = no.
      END.
      CONT-BRW:REFRESH().
   END.
   ELSE DO:
      ASSIGN HOSPCONT.Period_Rate[1]:SENSITIVE = yes
             T-CONTRACT.EPDisc:READ-ONLY IN BROWSE CONT-BRW = no
             T-CONTRACT.EPDisc:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 1
             T-CONTRACT.EPDisc:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 15
             HOSPCONT.Period_Days[2]:SCREEN-VALUE = ""
             HOSPCONT.Period_Days[2] = 0
             HOSPCONT.Period_Days[2]:SENSITIVE = no.             
      CONT-BRW:REFRESH().
      APPLY "ENTRY" TO HOSPCONT.Period_Rate[1].
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME HOSPCONT.Period_Rate[1]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPCONT.Period_Rate[1] MAIN-WIN
ON LEAVE OF HOSPCONT.Period_Rate[1] IN FRAME CHILD-UPDATE-FRAME /* days of Invoice date, apply */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <= 0 THEN DO:
      MESSAGE "Invalid Discount Percentage!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME HOSPCONT.PF_Payment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPCONT.PF_Payment MAIN-WIN
ON VALUE-CHANGED OF HOSPCONT.PF_Payment IN FRAME CHILD-UPDATE-FRAME /* Prof.Fees Payment */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "1" AND
      NOT HOSPITAL.MedComCheck THEN DO:
      MESSAGE "Discrepancy with Hospital Data!" SKIP
              "Settlement to Medical Committee must be Set on Hospital" SKIP
              "record and, a Medical Committee PIN defined, in order to" SKIP
              "Set it here!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF {&SELF-NAME} = "0" THEN DO:
      FOR EACH T-CONTRACT 
          /**Marlene 10/05/2004**/
          WHERE T-CONTRACT.PF_Payment = HOSPCONT.PF_Payment:
          /*****/
         ASSIGN T-CONTRACT.PayTo = no.
      END.
      ASSIGN T-CONTRACT.PayTo:READ-ONLY IN BROWSE CONT-BRW = yes
             T-CONTRACT.PayTo:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.PayTo:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 7.
   END.
   ELSE DO:
      ASSIGN T-CONTRACT.PayTo:READ-ONLY IN BROWSE CONT-BRW = no
             T-CONTRACT.PayTo:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 1
             T-CONTRACT.PayTo:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 15.
   END.
   RUN OpenChildContract.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME HOSPCONT.PF_Payment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPCONT.PF_Payment MAIN-WIN
ON VALUE-CHANGED OF HOSPCONT.PF_Payment IN FRAME MAIN-FRAME /* Prof.Fees Payment */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME HOSPITAL.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPITAL.PIN MAIN-WIN
ON HELP OF HOSPITAL.PIN IN FRAME MAIN-UPDATE-FRAME /* H/C Provider */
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPITAL.PIN MAIN-WIN
ON LEAVE OF HOSPITAL.PIN IN FRAME MAIN-UPDATE-FRAME /* H/C Provider */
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
     LI_HCPType = (IF LL_Hospital THEN 1 ELSE (IF LL_Doctor THEN 2 ELSE 3)).
     DISPLAY LI_HCPType WITH FRAME MAIN-UPDATE-FRAME.
     IF NOT LL_Hospital THEN DO:
        ASSIGN HOSPITAL.DoctorPIN = 0
               HOSPITAL.DoctorPIN:SCREEN-VALUE = ""
               HOSPITAL.DoctorPIN:SENSITIVE = no
               Doctor-Name = ""
               Doctor-Name:SCREEN-VALUE = "".
     END.
     ELSE DO:
        HOSPITAL.DoctorPIN:SENSITIVE = yes.
     END.
  END.
  ELSE RETURN NO-APPLY.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME HOSPCONT.TOvr_Rate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HOSPCONT.TOvr_Rate MAIN-WIN
ON VALUE-CHANGED OF HOSPCONT.TOvr_Rate IN FRAME MAIN-FRAME /* Turn Over Discount */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
/* /**Marlene 10/05/2004: stoped and replaced by the following**/
FOR EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM" NO-LOCK:
    CREATE T-CONTRACT.
    ASSIGN T-CONTRACT.ClaimType = (IF CODES.Eng_Short = "MEDIP" THEN "I" ELSE "O")
           T-CONTRACT.ClaimItem = CODES.Code
           T-CONTRACT.ItemDesc  = CODES.Eng_Full
           T-CONTRACT.DiscRate  = 0
           T-CONTRACT.PayTo     = no.
END.*/

/**Marlene 10/05/2004: replacement of the above to make possible any adjustement**/
FOR EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM" NO-LOCK:
    CREATE T-CONTRACT.
    ASSIGN T-CONTRACT.ClaimType = "I"
           T-CONTRACT.PF_Payment= "0"
           T-CONTRACT.ClaimItem = CODES.Code
           T-CONTRACT.ItemDesc  = CODES.Eng_Full
           T-CONTRACT.DiscRate  = 0
           T-CONTRACT.PayTo     = no.
END.

FOR EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM" NO-LOCK:
    CREATE T-CONTRACT.
    ASSIGN T-CONTRACT.ClaimType = "I"
           T-CONTRACT.PF_Payment= "1"
           T-CONTRACT.ClaimItem = CODES.Code
           T-CONTRACT.ItemDesc  = CODES.Eng_Full
           T-CONTRACT.DiscRate  = 0
           T-CONTRACT.PayTo     = no.
END.

FOR EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM" NO-LOCK:
    CREATE T-CONTRACT.
    ASSIGN T-CONTRACT.ClaimType = "O" /*alphabet*/
           T-CONTRACT.PF_Payment= "0" /*zero*/
           T-CONTRACT.ClaimItem = CODES.Code
           T-CONTRACT.ItemDesc  = CODES.Eng_Full
           T-CONTRACT.DiscRate  = 0
           T-CONTRACT.PayTo     = no.
END.

FOR EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM" NO-LOCK:
    CREATE T-CONTRACT.
    ASSIGN T-CONTRACT.ClaimType = "O"
           T-CONTRACT.PF_Payment= "1"
           T-CONTRACT.ClaimItem = CODES.Code
           T-CONTRACT.ItemDesc  = CODES.Eng_Full
           T-CONTRACT.DiscRate  = 0
           T-CONTRACT.PayTo     = no.
END.
/****************/

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

/* SPECIAL CODE: Replace the following 2 includes by appropriate files */

{insur\misc\HOSPITAL.msc}           /* MAIN  Table SPECIAL Code - Void file */
&IF DEFINED(CHILD-TABLE) > 0 &THEN
{insur\misc\HOSPCONT.csc}           /* CHILD Table SPECIAL Code - Void file */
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
  DISPLAY Hosp-Name LL_Hospital LC_ClaimType 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE HOSPCONT THEN 
    DISPLAY HOSPCONT.Effective_Date HOSPCONT.Contract_Ref HOSPCONT.Period_Days[1] 
          HOSPCONT.Period_Rate[1] HOSPCONT.PF_Payment HOSPCONT.Inv_Discount 
          HOSPCONT.Period_Days[2] HOSPCONT.TOvr_Rate 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE HOSPITAL THEN 
    DISPLAY HOSPITAL.PIN 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE HOSPCONT.Effective_Date HOSPCONT.Contract_Ref HOSPCONT.Period_Days[1] 
         HOSPCONT.Period_Rate[1] HOSPCONT.PF_Payment HOSPCONT.Inv_Discount 
         HOSPCONT.TOvr_Rate LC_ClaimType CONT-BRW B_OK_CHILD B_Cancel_CHILD 
         BN_First_Child BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  DISPLAY LC_ClaimType LL_Hospital LL_Doctor LL_Other LC_Desc LC_Doctor LC_IPInv 
          LC_OPInv ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE HOSPCONT THEN 
    DISPLAY HOSPCONT.Period_Days[2] 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE HOSPITAL THEN 
    DISPLAY HOSPITAL.MedComCheck HOSPITAL.Adm_Contact HOSPITAL.Mgt_Contact 
          HOSPITAL.Fin_Contact HOSPITAL.Med_Contact 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_Find B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW CHILD-BRW LC_ClaimType CONT-BRW2 LL_Hospital LL_Doctor 
         LL_Other HOSPITAL.MedComCheck 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY Hosp-Name LI_HCPType Doctor-Name LC_IPCur LC_OPCur 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE HOSPITAL THEN 
    DISPLAY HOSPITAL.PIN HOSPITAL.Adm_Contact HOSPITAL.Mgt_Contact 
          HOSPITAL.Fin_Contact HOSPITAL.Mgt_Info HOSPITAL.MedComCheck 
          HOSPITAL.MedComPIN HOSPITAL.Med_Contact HOSPITAL.Med_Info 
          HOSPITAL.DoctorPIN HOSPITAL.IPCur_Code HOSPITAL.OPCur_Code 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE HOSPITAL.PIN LI_HCPType HOSPITAL.Adm_Contact HOSPITAL.Mgt_Contact 
         HOSPITAL.Fin_Contact HOSPITAL.Mgt_Info HOSPITAL.MedComCheck 
         HOSPITAL.MedComPIN HOSPITAL.Med_Contact HOSPITAL.Med_Info 
         HOSPITAL.DoctorPIN HOSPITAL.IPCur_Code HOSPITAL.OPCur_Code B_OK_MAIN 
         B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main 
         B_HELP_MAIN 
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
/***Marlene 10/05/2004 : variable LC_OPPayToList***/ 
DO:
   FOR EACH T-CONTRACT :
       ASSIGN T-CONTRACT.DiscRate  = 0
              T-CONTRACT.DiscRate1 = 0
              T-CONTRACT.DiscRate2 = 0
              T-CONTRACT.DiscRate3 = 0
              T-CONTRACT.EPDisc    = no
              T-CONTRACT.PayTo     = no.
   END.
   ASSIGN LI_Work = NUM-ENTRIES(HOSPCONT.ClaimItemsList,"|").
   IF LI_Work = 0 THEN DO:
      ASSIGN LC_IPList      = ""
             LC_IPRates     = ""
             LC_IPRates1    = ""
             LC_IPRates2    = ""
             LC_IPRates3    = ""
             LC_EPDscList   = ""
             LC_OPEPDList   = ""
             LC_PayToList   = ""
             LC_OPPayToList = ""
             LC_OPList      = ""
             LC_OPRates     = "".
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
      ASSIGN LC_PayToList   = ENTRY(1, HOSPCONT.PayToList, "|")
             LC_OPPayToList = (IF NUM-ENTRIES(HOSPCONT.PayToList, "|") > 1
                                  THEN ENTRY(2, HOSPCONT.PayToList, "|")
                                  ELSE "")
             LC_EPDscList   = ENTRY(1, HOSPCONT.EPDiscList, "|")
             LC_OPEPDList   = (IF NUM-ENTRIES(HOSPCONT.EPDiscList, "|") > 1
                                  THEN ENTRY(2, HOSPCONT.EPDiscList, "|")
                                  ELSE "")
             LC_OPList      = ENTRY(2, HOSPCONT.ClaimItemsList,"|")
             LC_OPRates     = ENTRY(2, HOSPCONT.DiscRatesList, "|")
             LI_Work        = NUM-ENTRIES(LC_IPList).
      IF LI_Work > 0 THEN DO:
         DO i = 1 TO LI_Work:
            LC_Work = ENTRY(i, LC_IPList).
            FIND T-CONTRACT WHERE T-CONTRACT.ClaimType = "I"
                              /**Marlene 10/05/2004**/  
                              AND T-CONTRACT.PF_Payment= (IF HOSPITAL.MedComCheck THEN "1" ELSE "0")
                              /*****/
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
                              /**Marlene 10/05/2004**/  
                              AND T-CONTRACT.PF_Payment= (IF HOSPITAL.MedComCheck THEN "1" ELSE "0")
                              /*****/  
                              AND T-CONTRACT.ClaimItem = LC_Work NO-LOCK NO-ERROR.
            IF AVAILABLE T-CONTRACT THEN 
               ASSIGN T-CONTRACT.DiscRate = DECIMAL(ENTRY(i, LC_OPRates))
                      T-CONTRACT.EPDisc   = (ENTRY(i, LC_OPEPDList) = "Y")
                      T-CONTRACT.PayTo    = (IF LC_OPPayToList <> "" THEN (ENTRY(i, LC_OPPayToList) = "Y") ELSE NO).
         END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenChildContract MAIN-WIN 
PROCEDURE OpenChildContract :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME CHILD-UPDATE-FRAME:
   IF HOSPCONT.PF_Payment = "0" THEN DO:
      ASSIGN T-CONTRACT.PayTo:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.PayTo:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 7
             T-CONTRACT.PayTo:READ-ONLY IN BROWSE CONT-BRW = yes.
   END.
   ELSE DO:
      ASSIGN T-CONTRACT.PayTo:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 1
             T-CONTRACT.PayTo:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.PayTo:READ-ONLY IN BROWSE CONT-BRW = (LC_Action = "View").
   END.
   ASSIGN T-CONTRACT.DiscRate:LABEL IN BROWSE CONT-BRW = " Lux!Disc%"
          T-CONTRACT.DiscRate1:LABEL IN BROWSE CONT-BRW = " 1st!Disc%"
          T-CONTRACT.DiscRate2:LABEL IN BROWSE CONT-BRW = " 2nd!Disc%"
          T-CONTRACT.DiscRate3:LABEL IN BROWSE CONT-BRW = " 3rd!Disc%".
   IF HOSPCONT.Inv_Discount = "2" THEN DO:
      ASSIGN T-CONTRACT.DiscRate:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.DiscRate:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 7
             T-CONTRACT.DiscRate:READ-ONLY IN BROWSE CONT-BRW = yes
             T-CONTRACT.DiscRate1:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.DiscRate1:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 7
             T-CONTRACT.DiscRate1:READ-ONLY IN BROWSE CONT-BRW = yes
             T-CONTRACT.DiscRate2:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.DiscRate2:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 7
             T-CONTRACT.DiscRate2:READ-ONLY IN BROWSE CONT-BRW = yes
             T-CONTRACT.DiscRate3:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.DiscRate3:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 7
             T-CONTRACT.DiscRate3:READ-ONLY IN BROWSE CONT-BRW = yes.
   END.
   ELSE DO:
      ASSIGN T-CONTRACT.DiscRate:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 1
             T-CONTRACT.DiscRate:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.DiscRate:READ-ONLY IN BROWSE CONT-BRW = (LC_Action = "View")
             T-CONTRACT.DiscRate1:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 1
             T-CONTRACT.DiscRate1:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.DiscRate1:READ-ONLY IN BROWSE CONT-BRW = (LC_Action = "View") OR (LC_ClaimType = "O")
             T-CONTRACT.DiscRate2:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 1
             T-CONTRACT.DiscRate2:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.DiscRate2:READ-ONLY IN BROWSE CONT-BRW = (LC_Action = "View") OR (LC_ClaimType = "O")
             T-CONTRACT.DiscRate3:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 1
             T-CONTRACT.DiscRate3:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.DiscRate3:READ-ONLY IN BROWSE CONT-BRW = (LC_Action = "View") OR (LC_ClaimType = "O").
   END.
   IF HOSPCONT.Period_Days[1] = 0 THEN DO:
      ASSIGN HOSPCONT.Period_Rate[1]:SENSITIVE = no
             T-CONTRACT.EPDisc:READ-ONLY IN BROWSE CONT-BRW = yes
             T-CONTRACT.EPDisc:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.EPDisc:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 7.
   END.
   ELSE DO:
      ASSIGN HOSPCONT.Period_Rate[1]:SENSITIVE = (LC_Action <> "View")
             T-CONTRACT.EPDisc:READ-ONLY IN BROWSE CONT-BRW = (LC_Action = "View")
             T-CONTRACT.EPDisc:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 1
             T-CONTRACT.EPDisc:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 15.
   END.
   OPEN QUERY CONT-BRW 
          FOR EACH T-CONTRACT WHERE T-CONTRACT.ClaimType = LC_ClaimType 
                                /**Marlene 10/05/2004**/
                                AND T-CONTRACT.PF_Payment= HOSPCONT.PF_Payment 
                                /*****/ NO-LOCK.
   DISPLAY CONT-BRW WITH FRAME CHILD-UPDATE-FRAME.
   ENABLE  CONT-BRW WITH FRAME CHILD-UPDATE-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenMainContract MAIN-WIN 
PROCEDURE OpenMainContract :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY CONT-BRW2 
          FOR EACH T-CONTRACT WHERE T-CONTRACT.ClaimType = LC_ClaimType
                                /**Marlene 10/05/2004**/
                                AND T-CONTRACT.PF_Payment= (IF HOSPITAL.MedComCheck THEN "1" ELSE "0") 
                                /*****/ NO-LOCK.
   DISPLAY CONT-BRW2 WITH FRAME MAIN-FRAME.
   ENABLE  CONT-BRW2 WITH FRAME MAIN-FRAME.
   ASSIGN T-CONTRACT.DiscRate:READ-ONLY IN BROWSE CONT-BRW = yes.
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
   ASSIGN LC_IPList      = ""
          LC_IPRates     = ""
          LC_IPRates1    = ""
          LC_IPRates2    = ""
          LC_IPRates3    = ""
          LC_PayToList   = ""
          /**Marlene 10/05/2004**/  
          LC_OPPayToList = ""  
          /*****/  
          LC_EPDscList   = ""
          LC_OPEPDList   = ""
          LC_OPList      = ""
          LC_OPRates     = "".
   FOR EACH T-CONTRACT WHERE T-CONTRACT.ClaimType = "I"
                         /**Marlene 10/05/2004**/
                         AND T-CONTRACT.PF_Payment= HOSPCONT.PF_Payment  
                         /*****/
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
                         /**Marlene 10/05/2004**/
                         AND T-CONTRACT.PF_Payment= HOSPCONT.PF_Payment  
                         /*****/
                         AND (T-CONTRACT.DiscRate > 0 
                           OR T-CONTRACT.EPDisc = YES 
                           /**Marlene 10/05/2004**/
                           OR T-CONTRACT.PayTo = yes
                           /*****/   ) NO-LOCK:
       ASSIGN LC_OPList  = LC_OPList  + "," + T-CONTRACT.ClaimItem
              LC_OPRates = LC_OPRates + "," + TRIM(STRING(T-CONTRACT.DiscRate,">9.9<"))
              LC_OPEPDList = LC_OPEPDList + "," + STRING(T-CONTRACT.EPDisc, "Y/N")
              LC_OPPayToList = LC_OPPayToList + "," + STRING(T-CONTRACT.PayTo,  "Y/N")  .
   END.
   IF LC_OPList <> "" THEN
      ASSIGN LC_OPList  = SUBSTR(LC_OPList ,2)
             LC_OPRates = SUBSTR(LC_OPRates,2)
             LC_OPEPDList = SUBSTR(LC_OPEPDList,2)
             LC_OPPayToList = SUBSTR(LC_OPPayToList, 2).
   ASSIGN HOSPCONT.ClaimItemsList = LC_IPList  + "|" + LC_OPList
          HOSPCONT.DiscRatesList  = LC_IPRates + "/" + LC_IPRates1 + "/" + LC_IPRates2 + "/" + LC_IPRates3 +
                                                 "|" + LC_OPRates
          HOSPCONT.EPDiscList     = LC_EPDscList + "|" + LC_OPEPDList
          HOSPCONT.PayToList      = LC_PayToList + "|" + LC_OPPayToList.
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
      GET FIRST CONT-BRW.
      DO WHILE AVAILABLE T-CONTRACT:
         /**Marlene 10/05/2004**/
         IF T-CONTRACT.PF_Payment = "0" THEN
         /*****/
            ASSIGN T-CONTRACT.PayTo = no.
         GET NEXT CONT-BRW.
      END.
      ASSIGN T-CONTRACT.DiscRate:LABEL IN BROWSE CONT-BRW = "O/P!Disc%"
             T-CONTRACT.DiscRate1:LABEL IN BROWSE CONT-BRW = " N/A"
             T-CONTRACT.DiscRate2:LABEL IN BROWSE CONT-BRW = " N/A"
             T-CONTRACT.DiscRate3:LABEL IN BROWSE CONT-BRW = " N/A"
             T-CONTRACT.DiscRate1:READ-ONLY IN BROWSE CONT-BRW = yes
             T-CONTRACT.DiscRate1:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.DiscRate1:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 7
             T-CONTRACT.DiscRate2:READ-ONLY IN BROWSE CONT-BRW = yes
             T-CONTRACT.DiscRate2:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.DiscRate2:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 7
             T-CONTRACT.DiscRate3:READ-ONLY IN BROWSE CONT-BRW = yes
             T-CONTRACT.DiscRate3:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.DiscRate3:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 7
             T-CONTRACT.PayTo:READ-ONLY IN BROWSE CONT-BRW = yes
             T-CONTRACT.PayTo:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.PayTo:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 7.
          /* T-CONTRACT.EPDisc:READ-ONLY IN BROWSE CONT-BRW = yes
             T-CONTRACT.EPDisc:COLUMN-FGCOLOR IN BROWSE CONT-BRW = 15
             T-CONTRACT.EPDisc:COLUMN-BGCOLOR IN BROWSE CONT-BRW = 7. */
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

