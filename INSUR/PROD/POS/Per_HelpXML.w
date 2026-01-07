&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE SHARED TEMP-TABLE T-ADDRESS NO-UNDO LIKE ADDRESS.
DEFINE TEMP-TABLE T-CODES NO-UNDO LIKE CODES.
DEFINE SHARED TEMP-TABLE t-persons NO-UNDO LIKE PERSONS
       FIELD PINLIST AS CHAR
       FIELD NoCreate AS LOGICAL
       FIELD NEWPIN AS CHAR INIT "XX"
       INDEX NEWPINS NEWPIN
       .
DEFINE TEMP-TABLE t-relations NO-UNDO LIKE PERSONS.
DEFINE SHARED TEMP-TABLE TEMP-RELATIONS NO-UNDO LIKE RELATIONS.
DEFINE TEMP-TABLE TN-PERSONS NO-UNDO LIKE PERSONS
       FIELD TRN_NBR as int
       FIELD PINLIST AS CHAR
       FIELD NoCreate AS LOGICAL
       FIELD NEWPIN AS CHAR INIT "XX"
       INDEX NEWPINS NEWPIN
       INDEX MAINKEY IS PRIMARY PIN TRN_NBR.
       .


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  TABLES.W
  Description:  System Tables & Codes Maintenance
   Parameters:  Input        <none>
                Output       <none>
       Author:  MARIE S. BARAKAT
      Created:  07/03/2003
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE MODULE           t-persons
&SCOPED-DEFINE MAIN-TABLE       t-persons
&SCOPED-DEFINE PRE-CLOSE-CODE   CHECK-PERSONS
&SCOPED-DEFINE MAIN-KEY         t-persons.pinLIST
&SCOPED-DEFINE MAIN-LOG         string(t-persons.pin)
&SCOPED-DEFINE MAIN-WHERE       WHERE t-persons.NEWPIN = "XX"
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-NXT-P          {&MAIN-KEY}
&SCOPED-DEFINE M-DESC           string(t-persons.pin)
&SCOPED-DEFINE M-DEL-MSG        "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      True
&SCOPED-DEFINE MKOFF            {&main-key}:sensitive = no

&SCOPED-DEFINE CHILD-TABLE      TN-persons
&SCOPED-DEFINE CHILD-RELKEY     TN-persons.PINLIST
&SCOPED-DEFINE CHILD-KEY        TN-persons.pin
&SCOPED-DEFINE CHILD-LOG        string(TN-persons.pin)
&SCOPED-DEFINE CHILD-WHERE      WHERE TN-PERSONS.PINLIST = T-PERSONS.PINLIST NO-LOCK, ~
                                FIRST POLCOM WHERE POLCOM.PIN = TN-PERSONS.PIN OUTER-JOIN
&SCOPED-DEFINE CHILD-WHERE-DEL

&SCOPED-DEFINE CHILD-BY-1       
&SCOPED-DEFINE CHILD-BY-2       
&SCOPED-DEFINE CHILD-ADD-ONE    False
&SCOPED-DEFINE CKL              {&CHILD-KEY}
&SCOPED-DEFINE ACK              {&CHILD-RELKEY} = {&MAIN-KEY}
&SCOPED-DEFINE C-DEL-MSG        "Proceed with DELETE"
&SCOPED-DEFINE CKOFF            {&CHILD-KEY}:SENSITIVE = no  
&SCOPED-DEFINE C-NXT-P          TN-persons.firstname
&SCOPED-DEFINE CHILD-DISPLAY    TN-persons.firstname
/*&SCOPED-DEFINE CAPS-LIST        */
&SCOPED-DEFINE MANDATORY-LIST   TN-persons.firstname
&SCOPED-DEFINE RETURN-LIST      TN-persons.firstname


/* PARAMETERS DEFINITIONS:                                                    */


{incl\TM-Init.i}                /* Define & Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
       LC_ORDLST_MAIN        = "Table Name,1".


&IF DEFINED(UIB_is_Running) NE 0 &THEN
     DEF VAR P_RETURN  AS CHAR               NO-UNDO.        /* DNC */
&ELSE
    DEF INPUT-OUTPUT PARAMETER P_RETURN  AS CHAR NO-UNDO.    /* DNC */
    DEFINE INPUT PARAMETER li_sourcepin  AS INT NO-UNDO.
&ENDIF


/* APPLICATION LOCAL VARIABLES:                                               */

DEF VAR PI_PIN     AS INT  NO-UNDO.


DEF VAR LC_CRITERIA    AS CHAR NO-UNDO.
DEF VAR LC_Result      AS CHAR NO-UNDO.

DEF VAR LC_STRING      AS CHAR NO-UNDO.
DEF VAR LC_PinList     AS CHAR NO-UNDO.
DEF VAR LL_FIRSTTIME   AS LOG  NO-UNDO INIT TRUE.

DEF VAR Li_RetPin     AS INT  NO-UNDO. 
DEF VAR LI_CCSEQ      AS INT  NO-UNDO.
DEF VAR LC_FilesLoc   AS CHAR NO-UNDO.

DEF VAR NEW-NO        AS INT  NO-UNDO.
DEF VAR I             AS INT  NO-UNDO.
DEF VAR PC_RETURN     AS CHAR NO-UNDO.


DEF VAR OLD_PIN       AS INT NO-UNDO.
DEF VAR LC_CRLF       AS CHAR NO-UNDO.
DEF VAR Li_Pin        AS INT NO-UNDO. /*MirnaA*/
DEF VAR Li_Nbr        AS INT  NO-UNDO.
DEF VAR LL_PREMAIN    AS LOG  NO-UNDO INIT TRUE.

DEF TEMP-TABLE T-NewPerson NO-UNDO 
FIELD T-Pin    AS INT
FIELD T-NewPin AS INT
FIELD T-Type   AS CHAR
INDEX I-Index T-NewPin . /*MirnaA*/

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
&Scoped-define INTERNAL-TABLES TN-PERSONS POLCOM PRODUCT ADDRESS RELATIONS ~
t-relations INSURED t-persons

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW TN-PERSONS.PIN TN-PERSONS.Gender ~
(TN-PERSONS.FirstName +  " "  + TN-PERSONS.Father +  " " + TN-PERSONS.Family +  IF (TRIM(TN-PERSONS.Maiden) = "") THEN ("") ELSE (" (" + TN-PERSONS.Maiden + ")")) + " " + IF (AVAILABLE POLCOM) THEN ("*") ELSE ("") ~
STRING (TN-PERSONS.DOB_Day,"99")  + "/" +  STRING (TN-PERSONS.DOB_Month,"99")  + "/" +  STRING (TN-PERSONS.DOB_Year,"9999") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define QUERY-STRING-CHILD-BRW FOR EACH TN-PERSONS ~
      WHERE TN-PERSONS.PINLIST = T-PERSONS.PINLIST NO-LOCK, ~
      FIRST POLCOM OF TN-PERSONS ~
      WHERE POLCOM.PIN = TN-PERSONS.PIN OUTER-JOIN NO-LOCK
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH TN-PERSONS ~
      WHERE TN-PERSONS.PINLIST = T-PERSONS.PINLIST NO-LOCK, ~
      FIRST POLCOM OF TN-PERSONS ~
      WHERE POLCOM.PIN = TN-PERSONS.PIN OUTER-JOIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW TN-PERSONS POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW TN-PERSONS
&Scoped-define SECOND-TABLE-IN-QUERY-CHILD-BRW POLCOM


/* Definitions for BROWSE CHILD-BRW-2                                   */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW-2 POLCOM.PIN POLCOM.Product ~
PRODUCT.Prod_Desc POLCOM.Policy_No POLCOM.Issued POLCOM.Inception ~
POLCOM.Expiry 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW-2 
&Scoped-define QUERY-STRING-CHILD-BRW-2 FOR EACH POLCOM ~
      WHERE POLCOM.PIN = TN-PERSONS.PIN ~
 AND POLCOM.Rec_Type = "1" NO-LOCK, ~
      EACH PRODUCT OF POLCOM ~
      WHERE product.product = polcom.product NO-LOCK
&Scoped-define OPEN-QUERY-CHILD-BRW-2 OPEN QUERY CHILD-BRW-2 FOR EACH POLCOM ~
      WHERE POLCOM.PIN = TN-PERSONS.PIN ~
 AND POLCOM.Rec_Type = "1" NO-LOCK, ~
      EACH PRODUCT OF POLCOM ~
      WHERE product.product = polcom.product NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW-2 POLCOM PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW-2 POLCOM
&Scoped-define SECOND-TABLE-IN-QUERY-CHILD-BRW-2 PRODUCT


/* Definitions for BROWSE CHILD-BRW-3                                   */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW-3 ~
(ADDRESS.CoName +  " "  + ADDRESS.Adr_Line1 +  " - "  + ADDRESS.Adr_Line2 +  " - "  + ADDRESS.Adr_Line3) ~
(ADDRESS.Adr_Line2 +  " "  + ADDRESS.Adr_Line3) ADDRESS.Adr_Line3 ~
ADDRESS.Loc_Code ADDRESS.Adr_Type 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW-3 
&Scoped-define QUERY-STRING-CHILD-BRW-3 FOR EACH ADDRESS ~
      WHERE ADDRESS.PIN = TN-persons.pin NO-LOCK
&Scoped-define OPEN-QUERY-CHILD-BRW-3 OPEN QUERY CHILD-BRW-3 FOR EACH ADDRESS ~
      WHERE ADDRESS.PIN = TN-persons.pin NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW-3 ADDRESS
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW-3 ADDRESS


/* Definitions for BROWSE CHILD-BRW-4                                   */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW-4 t-relations.Maiden ~
RELATIONS.To_PIN ~
t-relations.FirstName + " " + t-relations.Father + " " + t-relations.Family 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW-4 
&Scoped-define QUERY-STRING-CHILD-BRW-4 FOR EACH RELATIONS ~
      WHERE relations.pin = TN-persons.pin NO-LOCK, ~
      EACH t-relations WHERE t-relations.PIN = relations.to_pin OUTER-JOIN NO-LOCK
&Scoped-define OPEN-QUERY-CHILD-BRW-4 OPEN QUERY CHILD-BRW-4 FOR EACH RELATIONS ~
      WHERE relations.pin = TN-persons.pin NO-LOCK, ~
      EACH t-relations WHERE t-relations.PIN = relations.to_pin OUTER-JOIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW-4 RELATIONS t-relations
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW-4 RELATIONS
&Scoped-define SECOND-TABLE-IN-QUERY-CHILD-BRW-4 t-relations


/* Definitions for BROWSE CHILD-BRW-5                                   */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW-5 INSURED.Product ~
PRODUCT.Prod_Desc INSURED.Policy_No POLCOM.Inception POLCOM.Issued ~
POLCOM.Expiry 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW-5 
&Scoped-define QUERY-STRING-CHILD-BRW-5 FOR EACH INSURED ~
      WHERE INSURED.PIN =TN-PERSONS.PIN NO-LOCK, ~
      EACH POLCOM OF INSURED ~
      WHERE POLCOM.REC_TYPE = "1" ~
 NO-LOCK, ~
      EACH PRODUCT WHERE PRODUCT.Product = POLCOM.PRODUCT NO-LOCK
&Scoped-define OPEN-QUERY-CHILD-BRW-5 OPEN QUERY CHILD-BRW-5 FOR EACH INSURED ~
      WHERE INSURED.PIN =TN-PERSONS.PIN NO-LOCK, ~
      EACH POLCOM OF INSURED ~
      WHERE POLCOM.REC_TYPE = "1" ~
 NO-LOCK, ~
      EACH PRODUCT WHERE PRODUCT.Product = POLCOM.PRODUCT NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW-5 INSURED POLCOM PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW-5 INSURED
&Scoped-define SECOND-TABLE-IN-QUERY-CHILD-BRW-5 POLCOM
&Scoped-define THIRD-TABLE-IN-QUERY-CHILD-BRW-5 PRODUCT


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW t-persons.Gender ~
(t-persons.FirstName +  " "  + t-persons.Father +  " " + t-persons.Family +  IF (TRIM(t-persons.Maiden) = "") THEN ("") ELSE (" (" + t-persons.Maiden + ")")) ~
string(T-PERSONS.DOB_Day,"99") + "/" + string(T-PERSONS.DOB_Month,"99") + "/" + string(T-PERSONS.DOB_Year,"9999") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH t-persons ~
      WHERE NEWPIN = "XX" NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH t-persons ~
      WHERE NEWPIN = "XX" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW t-persons
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW t-persons


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-CHILD-BRW-2}~
    ~{&OPEN-QUERY-CHILD-BRW-3}~
    ~{&OPEN-QUERY-CHILD-BRW-4}~
    ~{&OPEN-QUERY-CHILD-BRW-5}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS TN-PERSONS.FirstName PERSONS.PIN 
&Scoped-define ENABLED-TABLES TN-PERSONS PERSONS
&Scoped-define FIRST-ENABLED-TABLE TN-PERSONS
&Scoped-define SECOND-ENABLED-TABLE PERSONS
&Scoped-Define ENABLED-OBJECTS B_OK_CHILD B_Cancel_CHILD BN_First_Child ~
BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
&Scoped-Define DISPLAYED-FIELDS TN-PERSONS.FirstName PERSONS.PIN 
&Scoped-define DISPLAYED-TABLES TN-PERSONS PERSONS
&Scoped-define FIRST-DISPLAYED-TABLE TN-PERSONS
&Scoped-define SECOND-DISPLAYED-TABLE PERSONS


/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 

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
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Last_Child 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Next_Child 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Prev_Child 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_CHILD AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38.

DEFINE BUTTON B_HELP_CHILD 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK_CHILD AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 75 BY 1.86.

DEFINE BUTTON Btn-LnkPin 
     LABEL "Link To Pin" 
     SIZE 20 BY 1.14
     FGCOLOR 4 FONT 1.

DEFINE BUTTON Btn-NewPin 
     LABEL "Assign New Pin" 
     SIZE 20 BY 1.14
     FGCOLOR 4 FONT 1.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON Bt_address 
     LABEL "Address" 
     SIZE 20 BY 1.14
     FGCOLOR 4 FONT 1.

DEFINE BUTTON BT_DETAILS 
     LABEL "Details" 
     SIZE 20 BY 1.14
     FGCOLOR 4 FONT 1.

DEFINE BUTTON BT_INSURED 
     LABEL "Is Insured" 
     SIZE 3 BY .62
     FONT 1.

DEFINE BUTTON bt_OK 
     LABEL "&Load File" 
     SIZE 2.6 BY .67
     FONT 1.

DEFINE BUTTON bt_policy 
     LABEL "Policies" 
     SIZE 20 BY 1.14
     FGCOLOR 4 FONT 1.

DEFINE BUTTON bt_relations 
     LABEL "Relations" 
     SIZE 2.8 BY .62
     FONT 1.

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

DEFINE VARIABLE LC_Address AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 37.4 BY 4.33 TOOLTIP "Contact (Collection) Address"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_DISP AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 26 BY 1.1
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_MARITAL AS CHARACTER FORMAT "X(256)":U 
     LABEL "Marital Status" 
     VIEW-AS FILL-IN 
     SIZE 28 BY 1.1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Morality AS CHARACTER FORMAT "X(256)":U 
     LABEL "Morality" 
     VIEW-AS FILL-IN 
     SIZE 28 BY 1.1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Nationality AS CHARACTER FORMAT "X(256)":U 
     LABEL "Nationality" 
     VIEW-AS FILL-IN 
     SIZE 28 BY 1.1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_profession AS CHARACTER FORMAT "X(256)":U 
     LABEL "Profession" 
     VIEW-AS FILL-IN 
     SIZE 28 BY 1.1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 6 BY .62
     BGCOLOR 1 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-148
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 136.6 BY 2.14.

DEFINE RECTANGLE RECT-149
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 98 BY 4.24.

DEFINE RECTANGLE RECT-150
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 37.8 BY 5.48.

DEFINE RECTANGLE RECT-151
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 37.8 BY 6.38.

DEFINE VARIABLE LC_APNDADR AS LOGICAL INITIAL no 
     LABEL "Append to Addresses" 
     VIEW-AS TOGGLE-BOX
     SIZE 29.6 BY .57 NO-UNDO.

DEFINE VARIABLE LC_APNDREL AS LOGICAL INITIAL no 
     LABEL "Append to Relations" 
     VIEW-AS TOGGLE-BOX
     SIZE 29.6 BY .76 NO-UNDO.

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

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 78.6 BY 1.81.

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
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CHILD-BRW FOR 
      TN-PERSONS, 
      POLCOM SCROLLING.

DEFINE QUERY CHILD-BRW-2 FOR 
      POLCOM, 
      PRODUCT SCROLLING.

DEFINE QUERY CHILD-BRW-3 FOR 
      ADDRESS SCROLLING.

DEFINE QUERY CHILD-BRW-4 FOR 
      RELATIONS, 
      t-relations SCROLLING.

DEFINE QUERY CHILD-BRW-5 FOR 
      INSURED, 
      POLCOM, 
      PRODUCT SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      t-persons SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      TN-PERSONS.PIN FORMAT ">>>>99999":U
      TN-PERSONS.Gender FORMAT "X(1)":U
      (TN-PERSONS.FirstName +  " "  + TN-PERSONS.Father +  " " + TN-PERSONS.Family +  IF (TRIM(TN-PERSONS.Maiden) = "") THEN ("") ELSE (" (" + TN-PERSONS.Maiden + ")")) + " " + IF (AVAILABLE POLCOM) THEN ("*") ELSE ("") COLUMN-LABEL "FullName" FORMAT "x(70)":U
            WIDTH 58.8
      STRING (TN-PERSONS.DOB_Day,"99")  + "/" +  STRING (TN-PERSONS.DOB_Month,"99")  + "/" +  STRING (TN-PERSONS.DOB_Year,"9999") COLUMN-LABEL "Date of Birth" FORMAT "X(10)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 98 BY 6.95
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE CHILD-BRW-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW-2 MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW-2 NO-LOCK DISPLAY
      POLCOM.PIN COLUMN-LABEL "Pin" FORMAT ">>>>>>>9":U
      POLCOM.Product FORMAT "X(10)":U
      PRODUCT.Prod_Desc FORMAT "X(45)":U
      POLCOM.Policy_No COLUMN-LABEL "Policy no" FORMAT ">>>>>>>9":U
      POLCOM.Issued COLUMN-LABEL "               Issued" FORMAT "99/99/9999":U
      POLCOM.Inception COLUMN-LABEL "        Inception" FORMAT "99/99/9999":U
      POLCOM.Expiry COLUMN-LABEL "               Expiry" FORMAT "99/99/9999":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 98 BY 4.24
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE CHILD-BRW-3
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW-3 MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW-3 NO-LOCK DISPLAY
      (ADDRESS.CoName +  " "  + ADDRESS.Adr_Line1 +  " - "  + ADDRESS.Adr_Line2 +  " - "  + ADDRESS.Adr_Line3) COLUMN-LABEL "ADDRESS" FORMAT "X(60)":U
      (ADDRESS.Adr_Line2 +  " "  + ADDRESS.Adr_Line3) COLUMN-LABEL "...ADDRESS" FORMAT "X(60)":U
      ADDRESS.Adr_Line3 FORMAT "X(40)":U
      ADDRESS.Loc_Code FORMAT "X(8)":U
      ADDRESS.Adr_Type FORMAT "X(1)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 98 BY 4.24
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE CHILD-BRW-4
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW-4 MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW-4 NO-LOCK DISPLAY
      t-relations.Maiden COLUMN-LABEL "          Relation" FORMAT "X(60)":U
      RELATIONS.To_PIN FORMAT ">>>>>>>9":U
      t-relations.FirstName + " " + t-relations.Father + " " + t-relations.Family COLUMN-LABEL "      To Person" FORMAT "x(70)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 98 BY 4.24
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE CHILD-BRW-5
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW-5 MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW-5 NO-LOCK DISPLAY
      INSURED.Product FORMAT "X(3)":U
      PRODUCT.Prod_Desc FORMAT "X(80)":U
      INSURED.Policy_No FORMAT ">>>>>>>9":U
      POLCOM.Inception FORMAT "99/99/9999":U
      POLCOM.Issued FORMAT "99/99/9999":U
      POLCOM.Expiry FORMAT "99/99/9999":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS MULTIPLE SIZE 98 BY 4.24
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .67.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      t-persons.Gender FORMAT "X(1)":U WIDTH 10.8
      (t-persons.FirstName +  " "  + t-persons.Father +  " " + t-persons.Family +  IF (TRIM(t-persons.Maiden) = "") THEN ("") ELSE (" (" + t-persons.Maiden + ")")) COLUMN-LABEL "FullName" FORMAT "x(70)":U
            WIDTH 68.2
      string(T-PERSONS.DOB_Day,"99") + "/" + string(T-PERSONS.DOB_Month,"99") + "/" + string(T-PERSONS.DOB_Year,"9999") COLUMN-LABEL "Date of Birth" FORMAT "X(10)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 98 BY 8.57
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     t-persons.PIN AT ROW 2 COL 25 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.1
     BN_First_Main AT ROW 17.19 COL 45
     BN_Prev_Main AT ROW 17.19 COL 50.6
     BN_Next_Main AT ROW 17.19 COL 56.2
     BN_Last_Main AT ROW 17.19 COL 61.8
     B_HELP_MAIN AT ROW 17.19 COL 68.4 HELP
          "Help"
     B_OK_MAIN AT ROW 17.24 COL 4.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 17.24 COL 20.8 HELP
          "Abort Update & Exit"
     RECT-1 AT ROW 17 COL 2.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 91.8 BY 19.29
         FONT 8
         TITLE "Persons File":L.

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
         AT COL 7.8 ROW 4.86
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME CHILD-UPDATE-FRAME
     TN-PERSONS.FirstName AT ROW 3 COL 24 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 34 BY 1.1
     PERSONS.PIN AT ROW 6 COL 35 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.1
     B_OK_CHILD AT ROW 8.14 COL 3.4 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 8.14 COL 20.8 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 8.24 COL 47
     BN_Prev_Child AT ROW 8.24 COL 52.6
     BN_Next_Child AT ROW 8.24 COL 58.2
     BN_Last_Child AT ROW 8.24 COL 63.8
     B_HELP_CHILD AT ROW 8.24 COL 70.8 HELP
          "Help"
     RECT-2 AT ROW 7.91 COL 2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 14 ROW 9.24
         SIZE 88 BY 11.81
         FONT 8
         TITLE "Code":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.67 COL 119.8 HELP
          "View Selected Record"
     B_HELP AT ROW 1.67 COL 125.8 HELP
          "Help"
     Btn_Done AT ROW 1.67 COL 131.8 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 3.62 COL 2 HELP
          "Select System Table"
     Btn-LnkPin AT ROW 4.33 COL 111.2 HELP
          "Link To Pin"
     B_Add AT ROW 5.52 COL 15 HELP
          "Add a New Record"
     B_Edit AT ROW 5.52 COL 21 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 5.52 COL 28 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 5.52 COL 39.2 HELP
          "Set Display Order"
     B_Reports AT ROW 5.52 COL 45 HELP
          "Generate Reports"
     Btn-NewPin AT ROW 6.67 COL 111.4 HELP
          "Assign New Pin"
     LC_APNDADR AT ROW 8.38 COL 105.6
     LC_APNDREL AT ROW 9.14 COL 105.6
     LC_DISP AT ROW 10.29 COL 106.4 COLON-ALIGNED NO-LABEL
     bt_relations AT ROW 11.81 COL 128 HELP
          "bt_relations"
     BT_INSURED AT ROW 11.81 COL 132.4 HELP
          "bt_insured"
     bt_OK AT ROW 11.86 COL 124.4 HELP
          "bt_ok"
     CHILD-BRW AT ROW 12.62 COL 2
     Bt_address AT ROW 13.86 COL 110.8 HELP
          "BT_ADDRESS"
     BT_DETAILS AT ROW 15.29 COL 110.8 HELP
          "bt_details"
     bt_policy AT ROW 16.71 COL 110.8 HELP
          "bt_policy"
     CHILD-BRW-3 AT ROW 20.57 COL 2
     CHILD-BRW-5 AT ROW 20.57 COL 2
     LC_Address AT ROW 20.57 COL 101.2 HELP
          "Collection Address" NO-LABEL
     CHILD-BRW-4 AT ROW 20.62 COL 2
     CHILD-BRW-2 AT ROW 20.67 COL 2
     LC_Nationality AT ROW 21.14 COL 16 COLON-ALIGNED
     LC_Morality AT ROW 21.14 COL 67 COLON-ALIGNED
     LC_profession AT ROW 22.57 COL 16 COLON-ALIGNED
     LC_MARITAL AT ROW 22.57 COL 67 COLON-ALIGNED
     ORDER-FILL AT ROW 1.71 COL 40 COLON-ALIGNED NO-LABEL BLANK 
     RECT-148 AT ROW 1.24 COL 2
     RECT-149 AT ROW 20.67 COL 2
     RECT-150 AT ROW 12.91 COL 101
     RECT-151 AT ROW 3.86 COL 101
     "* Is Policy Holder" VIEW-AS TEXT
          SIZE 21 BY .67 AT ROW 19.86 COL 3
          FGCOLOR 12 FONT 1
     "New Person" VIEW-AS TEXT
          SIZE 14 BY .95 AT ROW 3.38 COL 102
          FGCOLOR 1 
     "Old Person" VIEW-AS TEXT
          SIZE 14 BY .95 AT ROW 12.43 COL 102
          FGCOLOR 1 
     "                        Persons Duplication" VIEW-AS TEXT
          SIZE 50 BY 1.67 AT ROW 1.48 COL 39
          BGCOLOR 1 FGCOLOR 15 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 138.4 BY 24.91
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-ADDRESS T "SHARED" NO-UNDO ims ADDRESS
      TABLE: T-CODES T "?" NO-UNDO ims CODES
      TABLE: t-persons T "SHARED" NO-UNDO ims PERSONS
      ADDITIONAL-FIELDS:
          FIELD PINLIST AS CHAR
          FIELD NoCreate AS LOGICAL
          FIELD NEWPIN AS CHAR INIT "XX"
          INDEX NEWPINS NEWPIN
          
      END-FIELDS.
      TABLE: t-relations T "?" NO-UNDO ims PERSONS
      TABLE: TEMP-RELATIONS T "SHARED" NO-UNDO ims RELATIONS
      TABLE: TN-PERSONS T "?" NO-UNDO ims PERSONS
      ADDITIONAL-FIELDS:
          FIELD TRN_NBR as int
          FIELD PINLIST AS CHAR
          FIELD NoCreate AS LOGICAL
          FIELD NEWPIN AS CHAR INIT "XX"
          INDEX NEWPINS NEWPIN
          INDEX MAINKEY IS PRIMARY PIN TRN_NBR.
          
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Persons File"
         COLUMN             = 30.2
         ROW                = 13.38
         HEIGHT             = 25
         WIDTH              = 138.8
         MAX-HEIGHT         = 33.29
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 33.29
         VIRTUAL-WIDTH      = 204.8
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
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME CHILD-UPDATE-FRAME:MOVABLE          = TRUE
       FRAME CHILD-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "CODES-FORM".

/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Btn_Done MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW bt_OK MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW-3 bt_policy MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW-5 CHILD-BRW-3 MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW-4 LC_Address MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW-2 CHILD-BRW-4 MAIN-FRAME */
/* SETTINGS FOR BUTTON BT_INSURED IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       BT_INSURED:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON bt_OK IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       bt_OK:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON bt_relations IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       bt_relations:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Add:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Delete:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Edit:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_HELP IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "persons-MAIN".

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_ORDER IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_ORDER:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Reports IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Reports:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       LC_Address:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_DISP IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_MARITAL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Morality IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Nationality IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_profession IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME ORDER-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "Temp-Tables.TN-PERSONS,ims.POLCOM OF Temp-Tables.TN-PERSONS"
     _Options          = "NO-LOCK"
     _TblOptList       = ", FIRST OUTER"
     _Where[1]         = "TN-PERSONS.PINLIST = T-PERSONS.PINLIST"
     _Where[2]         = "POLCOM.PIN = TN-PERSONS.PIN"
     _FldNameList[1]   > Temp-Tables.TN-PERSONS.PIN
"TN-PERSONS.PIN" ? ">>>>99999" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   = Temp-Tables.TN-PERSONS.Gender
     _FldNameList[3]   > "_<CALC>"
"(TN-PERSONS.FirstName +  "" ""  + TN-PERSONS.Father +  "" "" + TN-PERSONS.Family +  IF (TRIM(TN-PERSONS.Maiden) = """") THEN ("""") ELSE ("" ("" + TN-PERSONS.Maiden + "")"")) + "" "" + IF (AVAILABLE POLCOM) THEN (""*"") ELSE ("""")" "FullName" "x(70)" ? ? ? ? ? ? ? no ? no no "58.8" yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"STRING (TN-PERSONS.DOB_Day,""99"")  + ""/"" +  STRING (TN-PERSONS.DOB_Month,""99"")  + ""/"" +  STRING (TN-PERSONS.DOB_Year,""9999"")" "Date of Birth" "X(10)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW-2
/* Query rebuild information for BROWSE CHILD-BRW-2
     _TblList          = "ims.POLCOM,ims.PRODUCT OF ims.POLCOM"
     _Options          = "NO-LOCK"
     _Where[1]         = "POLCOM.PIN = TN-PERSONS.PIN
 AND POLCOM.Rec_Type = ""1"""
     _Where[2]         = "product.product = polcom.product"
     _FldNameList[1]   > ims.POLCOM.PIN
"POLCOM.PIN" "Pin" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.POLCOM.Product
"POLCOM.Product" ? "X(10)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" ? "X(45)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.POLCOM.Policy_No
"POLCOM.Policy_No" "Policy no" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.POLCOM.Issued
"POLCOM.Issued" "               Issued" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.POLCOM.Inception
"POLCOM.Inception" "        Inception" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.POLCOM.Expiry
"POLCOM.Expiry" "               Expiry" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE CHILD-BRW-2 */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW-3
/* Query rebuild information for BROWSE CHILD-BRW-3
     _TblList          = "ims.ADDRESS"
     _Options          = "NO-LOCK"
     _Where[1]         = "ims.ADDRESS.PIN = TN-persons.pin"
     _FldNameList[1]   > "_<CALC>"
"(ADDRESS.CoName +  "" ""  + ADDRESS.Adr_Line1 +  "" - ""  + ADDRESS.Adr_Line2 +  "" - ""  + ADDRESS.Adr_Line3)" "ADDRESS" "X(60)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(ADDRESS.Adr_Line2 +  "" ""  + ADDRESS.Adr_Line3)" "...ADDRESS" "X(60)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   = ims.ADDRESS.Adr_Line3
     _FldNameList[4]   = ims.ADDRESS.Loc_Code
     _FldNameList[5]   = ims.ADDRESS.Adr_Type
     _Query            is OPENED
*/  /* BROWSE CHILD-BRW-3 */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW-4
/* Query rebuild information for BROWSE CHILD-BRW-4
     _TblList          = "ims.RELATIONS,Temp-Tables.t-relations WHERE ims.RELATIONS  ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ", OUTER"
     _Where[1]         = "relations.pin = TN-persons.pin"
     _JoinCode[2]      = "Temp-Tables.t-relations.PIN = relations.to_pin"
     _FldNameList[1]   > Temp-Tables.t-relations.Maiden
"t-relations.Maiden" "          Relation" "X(60)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   = ims.RELATIONS.To_PIN
     _FldNameList[3]   > "_<CALC>"
"t-relations.FirstName + "" "" + t-relations.Father + "" "" + t-relations.Family" "      To Person" "x(70)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE CHILD-BRW-4 */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW-5
/* Query rebuild information for BROWSE CHILD-BRW-5
     _TblList          = "ims.INSURED,ims.POLCOM OF ims.INSURED,ims.PRODUCT WHERE ims.INSURED ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "ims.INSURED.PIN =TN-PERSONS.PIN"
     _Where[2]         = "POLCOM.REC_TYPE = ""1""
"
     _JoinCode[3]      = "ims.PRODUCT.Product = POLCOM.PRODUCT"
     _FldNameList[1]   = ims.INSURED.Product
     _FldNameList[2]   = ims.PRODUCT.Prod_Desc
     _FldNameList[3]   = ims.INSURED.Policy_No
     _FldNameList[4]   = ims.POLCOM.Inception
     _FldNameList[5]   = ims.POLCOM.Issued
     _FldNameList[6]   = ims.POLCOM.Expiry
     _Query            is OPENED
*/  /* BROWSE CHILD-BRW-5 */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME CHILD-UPDATE-FRAME
/* Query rebuild information for FRAME CHILD-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME CHILD-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.t-persons"
     _Options          = "NO-LOCK"
     _Where[1]         = "NEWPIN = ""XX"""
     _FldNameList[1]   > Temp-Tables.t-persons.Gender
"t-persons.Gender" ? ? "character" ? ? ? ? ? ? no ? no no "10.8" yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(t-persons.FirstName +  "" ""  + t-persons.Father +  "" "" + t-persons.Family +  IF (TRIM(t-persons.Maiden) = """") THEN ("""") ELSE ("" ("" + t-persons.Maiden + "")""))" "FullName" "x(70)" ? ? ? ? ? ? ? no ? no no "68.2" yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"string(T-PERSONS.DOB_Day,""99"") + ""/"" + string(T-PERSONS.DOB_Month,""99"") + ""/"" + string(T-PERSONS.DOB_Year,""9999"")" "Date of Birth" "X(10)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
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

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Persons File */
DO:
  RUN CHECK-PERSONS.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CHILD-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON ENTRY OF FRAME CHILD-UPDATE-FRAME /* Code */
DO:
   /*
   IF GL_Develop THEN
      ASSIGN CODES.WordIndex:SCREEN-VALUE = CODES.WordIndex.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME CHILD-UPDATE-FRAME /* Code */
DO:
  APPLY "CHOOSE" TO B_HELP_CHILD.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON ENTRY OF FRAME MAIN-FRAME
DO:
IF LL_FIRSTTIME THEN DO:
  ASSIGN CHILD-BRW-3:VISIBLE     = NO
         CHILD-BRW-4:VISIBLE     = NO
         CHILD-BRW-5:VISIBLE     = NO
         LC_PROFESSION:VISIBLE   = NO
         LC_NATIONALITY:VISIBLE  = NO
         LC_MORALITY:VISIBLE     = NO
         LC_MARITAL:VISIBLE      = NO. 

   RUN PRE-MAIN.
  {&OPEN-QUERY-MAIN-BRW} 
  apply "entry" to main-brw.
  BT_OK:SENSITIVE = YES.
  LL_FIRSTTIME = FALSE.  
END.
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Persons File */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ORDER-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDER-FRAME MAIN-WIN
ON END-ERROR OF FRAME ORDER-FRAME /* Set Order To */
DO:
  APPLY "CHOOSE" TO B_Cancel_ORDER.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDER-FRAME MAIN-WIN
ON GO OF FRAME ORDER-FRAME /* Set Order To */
DO:
  FRAME MAIN-FRAME:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDER-FRAME MAIN-WIN
ON HELP OF FRAME ORDER-FRAME /* Set Order To */
DO:
  APPLY "CHOOSE" TO B_Help_ORDER.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
&Scoped-define SELF-NAME Btn-LnkPin
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn-LnkPin MAIN-WIN
ON CHOOSE OF Btn-LnkPin IN FRAME MAIN-FRAME /* Link To Pin */
DO:
  /*MirnaA*/
    IF NOT AVAILABLE T-PERSONS  THEN DO :
        MESSAGE "Please select a Person first!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "error". 
    END .
    FIND T-NewPerson WHERE T-NewPerson.T-NewPin = ABS(T-Persons.pin) AND T-NewPerson.T-Type = "A" /*assign new pin*/ NO-ERROR.
    IF AVAIL T-NewPerson THEN DO:
        MESSAGE "You Have already assigned a New Pin to this Person"
           VIEW-AS ALERT-BOX ERROR.
        RETURN "".
    END. /*MirnaA*/
    RUN LINK_TOPIN.
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn-NewPin
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn-NewPin MAIN-WIN
ON CHOOSE OF Btn-NewPin IN FRAME MAIN-FRAME /* Assign New Pin */
DO:
    IF NOT AVAILABLE T-PERSONS  THEN do:
        MESSAGE "Please select a Person first!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error". 
    END.
    ASSIGN Li_Pin = ABS(T-Persons.pin).
    FIND T-NewPerson WHERE T-NewPerson.T-NewPin = Li_pin AND T-NewPerson.T-Type = "A" NO-ERROR.
    IF AVAIL T-NewPerson THEN DO:
        MESSAGE "You Have already assigned a New Pin to this Person"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "".
    END.
    ASSIGN T-PERSONS.NEWPIN = "00".
    ASSIGN LL_PREMAIN = FALSE.
    RUN CREATE-NEWPERSONS.
    ASSIGN LC_DISP:SCREEN-VALUE  = "CREATED PIN " + STRING(T-PERSONS.PIN).
    CREATE T-NewPerson .
    ASSIGN T-NewPerson.T-Pin    = Li_PIN
           T-NewPerson.T-NewPin = ABS (T-Persons.Pin)
           T-NewPerson.T-Type   = "A". /*Type Assign*/          


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Done */
DO:
    RUN CHECK-PERSONS.
    APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bt_address
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bt_address MAIN-WIN
ON CHOOSE OF Bt_address IN FRAME MAIN-FRAME /* Address */
DO:
ASSIGN CHILD-BRW-2:VISIBLE     = NO
       CHILD-BRW-3:VISIBLE     = YES
       CHILD-BRW-4:VISIBLE     = NO
       CHILD-BRW-5:VISIBLE     = NO
       LC_PROFESSION:VISIBLE   = NO
       LC_NATIONALITY:VISIBLE  = NO
       LC_MORALITY:VISIBLE     = NO
       LC_MARITAL:VISIBLE      = NO. 
APPLY  "entry" to main-brw.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BT_DETAILS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BT_DETAILS MAIN-WIN
ON CHOOSE OF BT_DETAILS IN FRAME MAIN-FRAME /* Details */
DO:
ASSIGN  CHILD-BRW-2:VISIBLE     = NO
        CHILD-BRW-3:VISIBLE     = NO
        CHILD-BRW-4:VISIBLE     = NO
        CHILD-BRW-5:VISIBLE     = NO
        LC_PROFESSION:VISIBLE   = YES
        LC_NATIONALITY:VISIBLE  = YES
        LC_MORALITY:VISIBLE     = YES
        LC_MARITAL:VISIBLE      = YES. 

APPLY  "entry" to main-brw.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BT_INSURED
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BT_INSURED MAIN-WIN
ON CHOOSE OF BT_INSURED IN FRAME MAIN-FRAME /* Is Insured */
DO:
  ASSIGN CHILD-BRW-2:VISIBLE     = NO
         CHILD-BRW-3:VISIBLE     = no
         CHILD-BRW-4:VISIBLE     = NO
         CHILD-BRW-5:VISIBLE     = YES
         LC_PROFESSION:VISIBLE   = NO
         LC_NATIONALITY:VISIBLE  = NO
         LC_MORALITY:VISIBLE     = NO
         LC_MARITAL:VISIBLE      = NO. 
      apply "entry" to main-brw.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt_OK MAIN-WIN
ON CHOOSE OF bt_OK IN FRAME MAIN-FRAME /* Load File */
DO: /*
 IF TXTFILE = "" THEN DO: 
     MESSAGE "Please Choose a file to proceed." VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
 END.
 BT_OK:SENSITIVE = NO.
FOR EACH T-PERSONS:
    DELETE T-PERSONS.
END.
 DEF VAR LL_OK AS LOG NO-UNDO.
 DEF VAR LI_I AS INT NO-UNDO.
  ASSIGN LI_I = 0.
  input from value(txtfile).
  repeat:
    create t-persons.
    LI_I = LI_I + 1 .
    import delimiter "," t-persons.gender t-persons.firstname t-persons.father t-persons.family t-persons.status_date.
    ASSIGN T-PERSONS.PIN = LI_I.
    ASSIGN P_GENDER = T-PERSONS.GENDER
           P_FIRST  = T-PERSONS.FIRSTNAME
           P_FATHER = T-PERSONS.FATHER 
           P_FAMILY = T-PERSONS.FAMILY.
           IF T-PERSONS.STATUS_DATE  <> ? THEN
              ASSIGN P_DAY    = DAY(T-PERSONS.STATUS_DATE) 
                     P_MONTH  = MONTH(T-PERSONS.STATUS_DATE)
                     P_YEAR   = YEAR(T-PERSONS.STATUS_DATE) 
                     LL_DOB   = TRUE.
           ELSE 
              ASSIGN P_DAY    = 0 
                     P_MONTH  = 0
                     P_YEAR   = 0 
                     LL_DOB   = FALSE.
           IF P_GENDER <> "" THEN LL_GENDER = TRUE.
           IF P_FATHER <> "" THEN LL_FATHER = TRUE.
           RUN Makestring.
           ASSIGN  T-PERSONS.WORD_INDEX = LC_LOOKFOR
                   LL_OK = FALSE.           
           FOR EACH PERSONS WHERE PERSONS.WORD_INDEX CONTAINS (T-PERSONS.WORD_INDEX)  NO-LOCK:
             LL_OK = TRUE.
             RELEASE T-PERSONS.             
             LEAVE.
           END.
           IF NOT LL_OK  THEN 
               DELETE T-PERSONS.
           
   
  END.
  
  FIND FIRST T-PERSONS WHERE T-PERSONS.PIN = 0 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
  IF AVAILABLE T-PERSONS THEN DELETE T-PERSONS.
  input close.
    */
  {&OPEN-QUERY-MAIN-BRW} 
  apply "entry" to main-brw.
  BT_OK:SENSITIVE = YES.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt_policy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt_policy MAIN-WIN
ON CHOOSE OF bt_policy IN FRAME MAIN-FRAME /* Policies */
DO:
ASSIGN  CHILD-BRW-2:VISIBLE     = YES
        CHILD-BRW-3:VISIBLE     = NO
        CHILD-BRW-4:VISIBLE     = NO
        CHILD-BRW-5:VISIBLE     = NO
        LC_PROFESSION:VISIBLE   = NO
        LC_NATIONALITY:VISIBLE  = NO
        LC_MORALITY:VISIBLE     = NO
        LC_MARITAL:VISIBLE      = NO. 

APPLY  "entry" to main-brw.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt_relations
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt_relations MAIN-WIN
ON CHOOSE OF bt_relations IN FRAME MAIN-FRAME /* Relations */
DO:
ASSIGN   CHILD-BRW-2:VISIBLE     = NO
         CHILD-BRW-3:VISIBLE     = NO
         CHILD-BRW-4:VISIBLE     = YES
         CHILD-BRW-5:VISIBLE     = NO
         LC_PROFESSION:VISIBLE   = NO
         LC_NATIONALITY:VISIBLE  = NO
         LC_MORALITY:VISIBLE     = NO
         LC_MARITAL:VISIBLE      = NO. 

apply "entry" to main-brw.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   IF LC_FOCUS = "C" 
      THEN APPLY "ENTRY" TO CHILD-BRW IN FRAME MAIN-FRAME.
   {incl\TM-ADD.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_CHILD MAIN-WIN
ON CHOOSE OF B_Cancel_CHILD IN FRAME CHILD-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KclC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KclM.i}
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
  {incl\TM-OkC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OkM.i}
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
/*
   IF LC_FOCUS = "M" THEN DO:
      RUN PrintTables.
      LC_GoTo:SCREEN-VALUE = LC_GoTo.
   END.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&Scoped-define SELF-NAME CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON ENTRY OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  IF AVAILABLE PERSONS THEN ASSIGN PI_PIN = PERSONS.PIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON VALUE-CHANGED OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
    RUN APV_CHILDBRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW-2
&Scoped-define SELF-NAME CHILD-BRW-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW-2 MAIN-WIN
ON VALUE-CHANGED OF CHILD-BRW-2 IN FRAME MAIN-FRAME
DO:
   {incl\TM-CHVCh.i}
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW-3
&Scoped-define SELF-NAME CHILD-BRW-3
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW-3 MAIN-WIN
ON VALUE-CHANGED OF CHILD-BRW-3 IN FRAME MAIN-FRAME
DO:
   {incl\TM-CHVCh.i}
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW-4
&Scoped-define SELF-NAME CHILD-BRW-4
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW-4 MAIN-WIN
ON VALUE-CHANGED OF CHILD-BRW-4 IN FRAME MAIN-FRAME
DO:
   {incl\TM-CHVCh.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW-5
&Scoped-define SELF-NAME CHILD-BRW-5
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW-5 MAIN-WIN
ON VALUE-CHANGED OF CHILD-BRW-5 IN FRAME MAIN-FRAME
DO:
   {incl\TM-CHVCh.i}
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Address
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Address MAIN-WIN
ON RETURN OF LC_Address IN FRAME MAIN-FRAME
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Address MAIN-WIN
ON RIGHT-MOUSE-CLICK OF LC_Address IN FRAME MAIN-FRAME
DO:
   IF GL_Develop THEN DO:
      MESSAGE PERSONS.Word_index SKIP(1)
        
 VIEW-AS ALERT-BOX INFORMATION
        TITLE "Word Index...".
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
    RUN APV_MAINBRW.
    RUN DispPin.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */



{incl\TM-MainB.i}


{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

{incl\void.msc}                     /* MAIN  Table SPECIAL Code - Void file */
{incl\Void.csc}                    /* CHILD Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Adjust_Token MAIN-WIN 
PROCEDURE Adjust_Token :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
{\dqprog\lib\AdjToken.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE APV_CHILDBRW MAIN-WIN 
PROCEDURE APV_CHILDBRW :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:

  DEF BUFFER B-PERSONS FOR PERSONS.
  DEF VAR LC_WORK AS CHAR NO-UNDO.
  {incl\TM-CHVCh.i}
  IF AVAILABLE TN-PERSONS THEN DO:
     ASSIGN PI_PIN = TN-PERSONS.PIN.
     FIND PROFESSION WHERE PROFESSION.Prof_Code = TN-PERSONS.PROF_CODE NO-LOCK NO-ERROR.
     IF AVAILABLE PROFESSION THEN ASSIGN LC_Profession:SCREEN-VALUE = PROFESSION.Prof_Desc.
     IF TN-PERSONS.MORALITY = "0" THEN LC_MORALITY = "Normal".
     ELSE IF TN-PERSONS.MORALITY = "1" THEN LC_MORALITY = "VIP".
          ELSE IF TN-PERSONS.MORALITY = "2" THEN LC_MORALITY = "Good".
               ELSE IF TN-PERSONS.MORALITY = "8" THEN LC_MORALITY = "Bad". 
                    ELSE IF TN-PERSONS.MORALITY = "9" THEN LC_MORALITY = "Very Bad".
                         ELSE LC_MORALITY = "N/A".
     LC_MORALITY:SCREEN-VALUE = LC_MORALITY.               
     FIND FIRST CODES WHERE CODES.TBL_NAME = "_COUNTRIES" AND CODES.CODE = TN-PERSONS.NATIONALITY NO-LOCK NO-ERROR.
     IF AVAILABLE CODES THEN ASSIGN LC_NATIONALITY = CODES.ENG_FULL
                                    LC_NATIONALITY:SCREEN-VALUE = LC_NATIONALITY.
     FIND FIRST CODES WHERE CODES.TBL_NAME = "MARITAL" AND CODES.CODE = TN-PERSONS.MARITAL NO-LOCK NO-ERROR.
     IF AVAILABLE CODES THEN ASSIGN LC_MARITAL = CODES.ENG_FULL
                                    LC_MARITAL:SCREEN-VALUE = LC_MARITAL .  
  END.
  /*ELSE BTN-LNKPIN:SENSITIVE = FALSE.*/
    {&OPEN-QUERY-CHILD-BRW-2} 
    {&OPEN-QUERY-CHILD-BRW-3} 
    {&OPEN-QUERY-CHILD-BRW-4} 
    {&OPEN-QUERY-CHILD-BRW-5}   

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE APV_MAINBRW MAIN-WIN 
PROCEDURE APV_MAINBRW :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:

  {incl\TM-MNVCh.i}
  APPLY "VALUE-CHANGED" TO CHILD-BRW.

  IF T-PERSONS.NEWPIN <> "XX"  THEN 
     ASSIGN Btn-LnkPin:SENSITIVE = FALSE
            Btn-NewPin:SENSITIVE = FALSE
            LC_APNDADR:SENSITIVE = FALSE
            LC_APNDREL:SENSITIVE = FALSE.
  ELSE 
      ASSIGN Btn-LnkPin:SENSITIVE = TRUE
             Btn-NewPin:SENSITIVE = TRUE
             LC_APNDADR:SENSITIVE = TRUE
             LC_APNDREL:SENSITIVE = TRUE.
 ASSIGN LC_dISP:SCREEN-VALUE = "".
 
 FIND T-ADDRESS WHERE T-ADDRESS.PIN = ABS(T-PERSONS.PIN) 
                  AND T-ADDRESS.Adr_Seq = 1 NO-LOCK NO-ERROR.
 IF AVAILABLE T-ADDRESS THEN DO:
    IF T-ADDRESS.CoName = "" THEN DO:
        LC_Address = "[ " + T-ADDRESS.Adr_Type + " ]" + LC_CRLF.
    END.
    ELSE
        ASSIGN LC_Address = T-ADDRESS.CoName     + LC_CRLF.

    ASSIGN LC_Address = LC_Address +
                         T-ADDRESS.Adr_Line1  + LC_CRLF +
                         T-ADDRESS.Adr_Line2  + LC_CRLF +
                         T-ADDRESS.Adr_Line3  + LC_CRLF.
    IF T-ADDRESS.Adr_Phone[1] + T-ADDRESS.Adr_Phone[2] + T-ADDRESS.Adr_Phone[3] <> "" THEN
            LC_Address = LC_Address + "Phones: " + 
                     "  "   + T-ADDRESS.Adr_Phone[1] + LC_CRLF +
                     chr(9) + T-ADDRESS.Adr_Phone[2] + LC_CRLF +
                    chr(9) + T-ADDRESS.Adr_Phone[3].
END.
ELSE 
    LC_Address = "No Address Found".

ASSIGN LC_ADDRESS:SCREEN-VALUE = LC_ADDRESS.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ChangePin MAIN-WIN 
PROCEDURE ChangePin :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:

DEFINE INPUT PARAMETER PI_OLDPIN AS INT NO-UNDO.    
DEF BUFFER Bt-Address FOR T-Address.
DEF VAR Li_Seq AS INT NO-UNDO.
/*cFileName = LC_FILESLOC + "ToPOS\PinNotUsed.TXT".
Output to VALUE(cFileName) Append.*/
LI_RetPin = INT(PC_RETURN).
FOR EACH T-ADDRESS WHERE T-ADDRESS.PIN = PI_OLDPIN :
    FIND LAST bT-Address WHERE bT-Address.Pin = T-PERSONS.PIN NO-LOCK NO-ERROR.
    IF NOT AVAIL bT-Address  THEN ASSIGN li_Seq = 1.
    ELSE ASSIGN Li_Seq = bT-Address.Adr_Seq + 1 .
    ASSIGN T-ADDRESS.PIN     = T-PERSONS.PIN
           T-address.Adr_Seq = Li_Seq.
END.
FOR EACH TEMP-RELATIONS WHERE TEMP-RELATIONS.PIN = PI_OLDPIN:
    ASSIGN TEMP-RELATIONS.PIN = T-PERSONS.PIN.
END.
/*Output Close.                       */
RETURN "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CHECK-PERSONS MAIN-WIN 
PROCEDURE CHECK-PERSONS :
/*------------------------------------------------------------------------------
  Purpose:     TO CHECK IF ALL THE PERSONS HAVE BEEN MANIPULATED
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

    FOR EACH T-PERSONS NO-LOCK:
        IF T-PERSONS.NEWPIN = "XX" THEN DO:
           MESSAGE "THERE ARE STILL SOME UNCHECKED PERSONS." VIEW-AS ALERT-BOX ERROR.
           P_RETURN = "".
           RETURN "ERROR".
       END.
    END.
    P_RETURN = "SUCCESS".
    RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CREATE-NEWPERSONS MAIN-WIN 
PROCEDURE CREATE-NEWPERSONS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    I = 0.
    REPEAT:
       FIND LAST PERSONS EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
       IF NOT AVAILABLE PERSONS THEN DO:
         IF NOT LOCKED PERSONS THEN DO:
             MESSAGE "PERSONS RECORD NOT FOUND" VIEW-AS ALERT-BOX ERROR.
             RETURN "ERROR".
         END.
         I = I + 1.
       END.
       ELSE LEAVE.
       IF I > 10 THEN DO:
          MESSAGE "PERSONS RECORD LOCKED" VIEW-AS ALERT-BOX INFORMATION.
          RETURN "ERROR".
       END.
    END. 
        
    IF NOT LL_PREMAIN THEN DO:
        FIND T-NewPerson WHERE T-NewPerson.T-NewPin = Li_pin 
                           AND T-NewPerson.T-Type   = "L" NO-LOCK NO-ERROR.  /*MirnaA*/
        IF AVAIL T-NewPerson THEN DO:
           ASSIGN OLD_Pin = T-NewPerson.T-Pin.
           FIND PERFORID WHERE PERFORID.Pin        = T-PERSONS.PIN  
                           AND PERFORID.SourcePin  = LI_SOURCEPIN
                           AND PERFORID.PersonId   = STRING(T-NewPerson.T-Pin) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
           IF AVAIL PERFORID THEN DELETE PERFORID.   /* MirnaA */
        END.  
        ELSE 
           ASSIGN Old_Pin = Li_Pin.
    END.
    ELSE DO:
        ASSIGN OLD_PIN       = T-PERSONS.PIN * (- 1).
    END.

    NEW-NO = INTEGER(SUBSTR(STRING(PERSONS.PIN,"99999999"),1,7)) + 1.
    RUN lib\CkPIN.p(INPUT-OUTPUT NEW-NO).
    ASSIGN T-PERSONS.PIN = NEW-NO.

    RUN FindgMbr.
    ASSIGN  T-PERSONS.WORD_INDEX = LC_String.


    CREATE PERSONS.
    BUFFER-COPY T-PERSONS TO PERSONS.
    
    FIND Perforid WHERE PERFORID.PIN       = T-PERSONS.PIN 
                    AND PERFORID.SOURCEPIN = LI_SOURCEPIN   
                    AND PERFORID.PERSONID  = STRING(OLD_PIN ) NO-LOCK NO-ERROR. /* MirnaA */
    IF NOT AVAIL Perforid THEN DO: 
        CREATE PERFORID.
        ASSIGN PERFORID.SOURCEPIN = LI_SOURCEPIN
               PERFORID.PIN       = T-PERSONS.PIN 
               PERFORID.PERSONID  = STRING(OLD_PIN ).
    END.
    RUN ChangePin(OLD_PIN) .
    FOR EACH t-address WHERE t-ADDRESS.PIN = T-PERSONS.PIN :
        CREATE ADDRESS.
        BUFFER-COPY T-ADDRESS TO ADDRESS.
    END.

    FOR EACH TEMP-RELATIONS WHERE TEMP-RELATIONS.PIN = T-PERSONS.PIN:
        FIND PERFORID WHERE PERFORID.SOURCEPIN = LI_SOURCEPIN
                        AND PERFORID.PERSONID  = STRING(TEMP-RELATIONS.TO_PIN) NO-LOCK NO-ERROR.
        IF AVAIL PERFORID  THEN DO:
            FIND RELATIONS WHERE RELATIONS.PIN    = TEMP-RELATIONS.PIN 
                             AND RELATIONS.TO_PIN = TEMP-RELATIONS.TO_PIN NO-LOCK NO-ERROR.
            IF NOT AVAIL RELATIONS  THEN DO:
                CREATE RELATIONS.
                BUFFER-COPY TEMP-RELATIONS TO RELATIONS ASSIGN RELATIONS.TO_PIN = PERFORID.PIN.
            END.
        END.
    END.


END.
RETURN "".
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DispPin MAIN-WIN 
PROCEDURE DispPin :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
FIND T-NewPerson WHERE T-NewPerson.T-NewPin = T-Persons.Pin NO-LOCK NO-ERROR.
IF NOT AVAIL T-NewPerson THEN RETURN "".
ASSIGN LC_Disp:SCREEN-VALUE =
     (IF T-NewPerson.T-Type = "A" THEN "New Pin : " ELSE "Linked To Pin : " ) + 
      STRING(T-Persons.Pin).
        
END.
RETURN "".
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
  DISPLAY LC_APNDADR LC_APNDREL LC_DISP LC_Address LC_Nationality LC_Morality 
          LC_profession LC_MARITAL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE Btn_Done MAIN-BRW Btn-LnkPin Btn-NewPin LC_APNDADR LC_APNDREL 
         CHILD-BRW Bt_address BT_DETAILS bt_policy CHILD-BRW-3 CHILD-BRW-5 
         LC_Address CHILD-BRW-4 CHILD-BRW-2 RECT-148 RECT-149 RECT-150 RECT-151 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE t-persons THEN 
    DISPLAY t-persons.PIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE t-persons.PIN BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main 
         B_HELP_MAIN B_OK_MAIN B_Cancel_MAIN RECT-1 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  IF AVAILABLE PERSONS THEN 
    DISPLAY PERSONS.PIN 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE TN-PERSONS THEN 
    DISPLAY TN-PERSONS.FirstName 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE TN-PERSONS.FirstName PERSONS.PIN B_OK_CHILD B_Cancel_CHILD 
         BN_First_Child BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  FRAME CHILD-UPDATE-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FindgMbr MAIN-WIN 
PROCEDURE FindgMbr :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_IDCard AS CHAR NO-UNDO.
DO WITH FRAME HELP-FRAME:
   ASSIGN Lc_Criteria = ""
          Lc_String   = ""
          Lc_PinList  = "".

   IF T-Persons.Gender <> "" THEN DO:  
       CASE T-PERSONS.GENDER:
           WHEN "M" THEN LC_Criteria = "$M".
           WHEN "F" THEN LC_Criteria = "$F".
           WHEN "J" THEN LC_Criteria = "$J".
           WHEN "B" THEN LC_Criteria = "$B".
           WHEN "I" THEN LC_Criteria = "$I".
           WHEN "H" THEN LC_Criteria = "($O #H)".
           WHEN "G" THEN LC_Criteria = "$G".
           WHEN "O" THEN LC_Criteria = "$O".
       END CASE.
   END.
   IF INDEX("MF", T-PERSONS.GENDER) > 0 THEN DO:
     /* First Name */
     IF TRIM(T-PERSONS.FIRSTNAME) <> "" THEN DO:
         RUN Adjust_Token (T-PERSONS.FIRSTNAME, " %1", OUTPUT LC_Result).
         IF LC_Result <> "" THEN DO:
            ASSIGN LC_String = LC_String + LC_Result.
         END.
     END.    
     /* Father */   
     IF TRIM(T-PERSONS.FATHER) = "" THEN 
        ASSIGN LC_String = LC_String + " %2_" .
     ELSE DO:
        RUN Adjust_Token (T-PERSONS.Father, " %2", OUTPUT LC_Result).
        IF LC_Result <> "" THEN 
           ASSIGN LC_String = LC_String + LC_Result .
     END. 
     /* Family */
     RUN Adjust_Token (T-PERSONS.FAMILY, " %3", OUTPUT LC_Result).
     IF LC_Result <> "" THEN 
        ASSIGN LC_String = LC_String + LC_Result.
     /* Maiden */ 
     IF TRIM(T-PERSONS.MAIDEN) <> "" THEN DO:
        RUN Adjust_Token (T-PERSONS.MAIDEN, " %3", OUTPUT LC_Result).
        IF LC_Result <> "" THEN 
            ASSIGN  LC_String = LC_String + LC_Result. 
     END. 
     /* ID Card */
     IF TRIM(T-PERSONS.ID_Card) <> "" THEN DO:
        RUN Lib\AdjIdCrd.p (T-PERSONS.ID_Card,INPUT-OUTPUT LC_IDCARD).
        ASSIGN LC_String = LC_String + " %I" + T-PERSONS.ID_Type + "%" + LC_IdCard .
     END.
     /* Date of Birth */
     IF T-Persons.Dob_Year = 0 OR T-Persons.Dob_Year = 1900 THEN DO:
          ASSIGN LC_String = LC_String + " %D_ %M_ %Y_" .
     END.
     ELSE DO :
          ASSIGN LC_String = LC_String +
                 " %D" + (IF T-Persons.DOB_Day   > 0 THEN STRING(T-PERSONS.DOB_Day, "99")    ELSE "_") +
                 " %M" + (IF T-Persons.DOB_Month > 0 THEN STRING(T-PERSONS.DOB_Month, "99")  ELSE "_") +
                 " %Y" + (IF T-Persons.DOB_Year  > 0 THEN STRING(T-PERSONS.DOB_Year, "9999") ELSE "_").
     END.

     IF TRIM(T-PERSONS.BA_Code) <> "" THEN
        ASSIGN Lc_String = Lc_String + " %A" + T-PERSONS.BA_Code.

     IF T-PERSONS.Prof_Code > 0 THEN
        ASSIGN Lc_String = Lc_String + " %P" + TRIM(STRING(T-PERSONS.Prof_Code, ">>>>>9")).

   END.  
   ELSE DO: 

      RUN Adjust_Token (T-PERSONS.FIRSTNAME, " %1", OUTPUT LC_Result).
      IF LC_Result <> "" THEN 
          ASSIGN LC_String = LC_String  + LC_Result.

      RUN Adjust_Token (T-PERSONS.MAIDEN, " %1", OUTPUT LC_Result).
      IF LC_Result <> "" THEN 
          ASSIGN LC_String = LC_String  + LC_Result .

      IF TRIM(T-PERSONS.ID_Card) <> "" THEN DO:
         RUN Lib\AdjIdCrd.p (T-PERSONS.ID_Card,INPUT-OUTPUT LC_IDCARD).
         ASSIGN LC_String = LC_String + " %IR%" + T-PERSONS.ID_Type + "%" + LC_IdCard .
      END.

      IF TRIM(T-PERSONS.BA_Code) <> "" THEN
         ASSIGN lc_String = lc_String + " %A" + T-PERSONS.BA_Code.
   END.

   ASSIGN LC_String = LC_String + " " + LC_Criteria
          Li_Nbr    = 0 .
 
   
   FOR EACH PERSONS WHERE Persons.Word_Index CONTAINS LC_String NO-LOCK:
       ASSIGN LC_PinList = LC_PinList + "," + TRIM(STRING(PERSONS.PIN, "->>>>>>>9"))
              LI_Nbr = LI_Nbr + 1  .
       IF LI_Nbr > 2000 THEN DO: 
          LC_PinList = LC_PinList + ",...".
          LEAVE.
       END.
   END.

   IF SUBSTR(LC_PinList,1,1) = ","
      THEN LC_PinList = SUBSTR(LC_PinList,2).
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Get-CCSeq MAIN-WIN 
PROCEDURE Get-CCSeq :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FIND LAST CRCARDS WHERE CRCARDS.PIN = Li_RetPin NO-LOCK NO-ERROR.
IF NOT AVAILABLE CRCARDS THEN DO:
   ASSIGN LI_CCSEQ = 1.
   RETURN "ERROR".
END.
ASSIGN LI_CCSEQ = CRCARDS.CC_Seq + 1.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Link_toPin MAIN-WIN 
PROCEDURE Link_toPin :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:

    DEF VAR LI_LSTADR AS INT NO-UNDO.
    FIND CURRENT T-PERSONS NO-ERROR.
    IF NOT AVAILABLE T-PERSONS  THEN RETURN "".
    /*MirnaA*/
    IF T-Persons.Pin = TN-Persons.Pin THEN RETURN "". 
    FIND T-NewPerson WHERE T-NewPerson.T-NewPin = ABS(T-Persons.pin) 
                       AND T-NewPerson.T-Type   = "L" NO-ERROR.
    IF NOT AVAIL T-NewPerson THEN DO:
       CREATE T-NewPerson.
       ASSIGN T-NewPerson.T-Pin  = ABS (T-Persons.pin) 
              T-NewPerson.T-Type = "L". /* Link to Pin*/ 
    END.
    ELSE DO :   
        /*already linked */
        FIND Perforid WHERE Perforid.Pin       = T-PERSONS.PIN 
                        AND Perforid.SourcePin = li_sourcepin
                        AND Perforid.PersonID  = STRING(T-NewPerson.T-Pin) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF AVAIL Perforid  THEN DELETE Perforid.
    END.
    ASSIGN T-PERSONS.NEWPIN = STRING(TN-PERSONS.PIN)
           old_pin              =  T-NewPerson.T-Pin 
           T-PERSONS.PIN        =  TN-PERSONS.PIN
           T-NewPerson.T-NewPin =  TN-PERSONS.PIN .
   /*New Cel - update DOB*/
 
   IF TN-PERSONS.DOB_Day = 0 OR TN-PERSONS.DOB_Month = 0 OR TN-PERSONS.DOB_Year = 0 
                             AND T-Persons.DOB_Day <> 0 AND T-PERSONS.DOB_Month <> 0 AND T-PERSONS.DOB_Year <> 0 THEN DO:
       
       FIND CURRENT TN-PERSONS EXCLUSIVE-LOCK NO-ERROR.
       ASSIGN TN-PERSONS.DOB_Day   = T-PERSONS.DOB_Day
              TN-PERSONS.DOB_Month = T-PERSONS.DOB_Month 
              TN-PERSONS.DOB_Year  = T-PERSONS.DOB_Year .
       FIND CURRENT TN-PERSONS NO-LOCK NO-ERROR.
       FIND Persons WHERE Persons.PIN = TN-Persons.PIN EXCLUSIVE-LOCK NO-ERROR.
       IF NOT AVAIL Persons THEN DO:
           MESSAGE "The person record is locked by another user!" SKIP
                   "Please try sometime later "
               VIEW-AS ALERT-BOX ERROR.
           RETURN "Error".
       END.
       ASSIGN Persons.DOB_Day   =  TN-PERSONS.DOB_Day  
              Persons.DOB_Month =  TN-PERSONS.DOB_Month
              Persons.DOB_Year  =  TN-PERSONS.DOB_Year .
       FIND Persons WHERE Persons.PIN = TN-Persons.PIN NO-LOCK NO-ERROR.
       CHILD-BRW:REFRESH().
   END.
     
   /**/
   /*New cel - update profession code */
   IF TN-PERSONS.PROF_Code = 0 AND T-Persons.Prof_Code <> 0 THEN DO:
       FIND CURRENT TN-PERSONS EXCLUSIVE-LOCK NO-ERROR.
       ASSIGN TN-PERSONS.Prof_Code   = T-PERSONS.Prof_Code.
       FIND CURRENT TN-PERSONS NO-LOCK NO-ERROR.
       FIND Persons WHERE Persons.PIN = TN-Persons.PIN EXCLUSIVE-LOCK NO-ERROR.
       IF NOT AVAIL Persons THEN DO:
           MESSAGE "The person record is locked by another user!" SKIP
                   "Please try sometime later "
               VIEW-AS ALERT-BOX ERROR.
           RETURN "Error".
       END.
       ASSIGN Persons.Prof_Code   =  TN-PERSONS.Prof_Code.  
       FIND Persons WHERE Persons.PIN = TN-Persons.PIN NO-LOCK NO-ERROR.
       CHILD-BRW:REFRESH().
   END.
   /**/
   FIND PERFORID WHERE PERFORID.Pin        = T-PERSONS.PIN 
                    AND PERFORID.SOURCEPIN = li_sourcepin
                    AND PERFORID.PERSONID  = STRING(OLD_pin) NO-LOCK NO-ERROR.
    IF NOT AVAIL perforid  THEN DO:
            CREATE PERFORID.
            ASSIGN PERFORID.SOURCEPIN = LI_SOURCEPIN
                   PERFORID.PIN       = T-PERSONS.PIN 
                   PERFORID.PERSONID = STRING(OLD_PIN).
            
    END.
    RUN ChangePin (old_pin).       
    IF LC_APNDADR:CHECKED THEN DO:
        FIND LAST ADDRESS WHERE ADDRESS.PIN = T-PERSONS.PIN NO-LOCK NO-ERROR.
        IF AVAILABLE ADDRESS THEN ASSIGN LI_LSTADR = ADDRESS.ADR_SEQ.
        ELSE  ASSIGN LI_LSTADR = 1.
        FOR EACH T-ADDRESS WHERE T-ADDRESS.PIN = T-PERSONS.PIN:
            CREATE ADDRESS.
            BUFFER-COPY T-ADDRESS TO ADDRESS ASSIGN ADDRESS.ADR_SEQ = LI_LSTADR + 1.
        END.
    END.
    IF LC_APNDREL:CHECKED  THEN DO:
       FOR EACH TEMP-RELATIONS WHERE TEMP-RELATIONS.PIN = T-PERSONS.PIN:
           FIND PERFORID WHERE PERFORID.SOURCEPIN = LI_SOURCEPIN
                           AND PERFORID.PERSONID  = STRING(TEMP-RELATIONS.TO_PIN) NO-LOCK NO-ERROR.
           IF AVAIL PERFORID  THEN DO:
               FIND RELATIONS WHERE RELATIONS.PIN    = TEMP-RELATIONS.PIN 
                                AND RELATIONS.TO_PIN = TEMP-RELATIONS.TO_PIN NO-LOCK NO-ERROR.
               IF NOT AVAIL RELATIONS  THEN DO:
                   CREATE RELATIONS.
                   BUFFER-COPY TEMP-RELATIONS TO RELATIONS ASSIGN RELATIONS.TO_PIN = PERFORID.PIN.
               END.
           END.
       END.
    END.
    ASSIGN LC_DISP:SCREEN-VALUE  = "LINKED TO PIN " + STRING(TN-PERSONS.PIN).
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRE-MAIN MAIN-WIN 
PROCEDURE PRE-MAIN :
/*------------------------------------------------------------------------------
  Purpose:     FLAG ALL THE T-PERSONS THAT D0 NOT HAVE ANY MATCH IN THE PERSONS TABLE
  Parameters:  <none>
  Notes:       
  Author:      MARIE S. BARAKAT & JOSEPH A. JABBOUR
  Date:        07/04/2003
------------------------------------------------------------------------------*/


DEF VAR LL_Exist  AS LOG NO-UNDO.
DEF VAR FOUND_PER AS LOG NO-UNDO.

 DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Exist = FALSE
          LC_CRLF  = chr(13) + chr(10).
   RUN lib\GetParam.p ("_SYSTEM.INI", "_DOCUMENTS-DIR", OUTPUT LC_FilesLoc).
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   ASSIGN LC_FilesLoc  = LC_FilesLoc + "\pos\".
   DEF VAR I AS INT NO-UNDO.
   FOR EACH T-PERSONS:
       T-PERSONS.PIN = T-PERSONS.PIN * (- 1).
   END.

   FOR EACH T-PERSONS WHERE T-PERSONS.PIN < 0 : 
       
      LC_DISP:SCREEN-VALUE = STRING(T-PERSONS.PIN).
      FIND perforid WHERE PERFORID.SOURCEPIN = LI_SOURCEPIN
                      AND PERFORID.PERSONID  = STRING(T-PERSONS.PIN * (- 1)) NO-LOCK NO-ERROR.
      IF AVAILABLE PERFORID  THEN DO:
          ASSIGN T-PERSONS.PIN    = PERFORID.PIN 
                 T-PERSONS.NEWPIN = "00".
          RUN CHANGEPIN(INT(PERFORID.PERSONID)). /*CREATE NEW ADDRESSES?*/
          NEXT.
      END.
      RUN FindgMbr. 
      IF RETURN-VALUE <> "" THEN DO :
          MESSAGE "An Error Occured while Proceeding!" SKIP(1)
                  "Please contact your Administrator" 
              VIEW-AS ALERT-BOX ERROR.
          RETURN "Error".
      END.
      ASSIGN T-PERSONS.PINLIST = LC_PinList .
      
      IF T-PERSONS.PINLIST = "" OR T-PERSONS.PINLIST = "ERROR" THEN DO:
         T-PERSONS.NEWPIN = "00".
         ASSIGN LL_PREMAIN = TRUE.
         RUN CREATE-NEWPERSONS.
         NEXT.
      END.    
      DO I = 1 TO NUM-ENTRIES(T-PERSONS.PINLIST):
          IF ENTRY(i, T-PERSONS.PINLIST) = "..." THEN DO:
              MESSAGE  T-PERSONS.FIRSTNAME T-PERSONS.FATHER T-PERSONS.FAMILY " :" SKIP(1)
                      "Not ALL AMBIGUOUS PERSONS are" SKIP
                      "Listed for the above Insured" SKIP(1)
                  VIEW-AS ALERT-BOX WARNING.
              LEAVE .
          END.
         LL_Exist = TRUE.
         FIND PERSONS WHERE PERSONS.PIN = INT(ENTRY(I,T-PERSONS.PINLIST)) NO-LOCK NO-ERROR.
         IF NOT AVAIL Persons  THEN DO:
             RETURN "Error".
         END.
         FIND Tn-Persons WHERE Tn-Persons.Pin     = Persons.Pin  
                           AND Tn-Persons.PinList = T-PERSONS.PINLIST NO-LOCK NO-ERROR.
         IF NOT AVAIL Tn-Persons THEN DO:
         CREATE TN-PERSONS.
         BUFFER-COPY PERSONS TO TN-PERSONS ASSIGN TN-PERSONS.PINLIST = T-PERSONS.PINLIST.
         END.
      END.
   END.   
   LC_DISP:SCREEN-VALUE = "".
   IF (NOT LL_Exist) THEN DO:
       ASSIGN BTN-LNKPIN:SENSITIVE = FALSE
              BTN-NEWPIN:SENSITIVE = FALSE
              LC_APNDADR:SENSITIVE = FALSE
              LC_APNDREL:SENSITIVE = FALSE
              BT_ADDRESS:SENSITIVE = FALSE
              BT_DETAILS:SENSITIVE = FALSE
              BT_POLICY:SENSITIVE  = FALSE.
       MESSAGE "All the records have been either automatically created or were found in your database !".
   END.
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
  assign b_edit:sensitive     = no
         b_add:sensitive      = no
         b_delete:sensitive   = no
         b_open:sensitive     = no
         b_reports:sensitive  = no
         b_order:sensitive    = no
         b_help:sensitive     = no
         ORDER-FILL:sensitive = no. 
         
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

