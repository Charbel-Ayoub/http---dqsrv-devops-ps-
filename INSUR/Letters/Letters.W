&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  root\address.w
      PURPOSE:  Addresses Table
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 17, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           Letters
&SCOPED-DEFINE MAIN-TABLE       Letters
&SCOPED-DEFINE MAIN-KEY         Letters.Pol_SerNo
&SCOPED-DEFINE MAIN-KEY1        Letters.ltrtype
&SCOPED-DEFINE MAIN-LOG         String(Letters.Pol_SerNo,">>>,>>>,>>9")
/*&SCOPED-DEFINE MAIN-WHERE       where can-do(lc_type,letters.ltrtype) no-lock,~
 *                                 EACH ims.POLCOM  OF ims.Letters NO-LOCK, ~
 *                                 EACH ims.PRODUCT OF ims.Letters NO-LOCK, ~
 *                                 EACH ims.CODES WHERE CODES.Tbl_Name = "_letters_type" ~
 *                                                  and CODES.CODE     = LETTERS.LTRTYPE NO-LOCK, ~
 *                                 EACH ims.PERSONS OF ims.POLCOM*/
/*&SCOPED-DEFINE MAIN-WHERE-2     where CAN-DO(string(lcb_agc),STRING(int(Letters.AgencyNo),"999")) ~
                                  and can-do(lc_prod,TRIM(letters.product)) no-lock USE-INDEX BYPOL,~
                                EACH ims.POLCOM  OF ims.Letters NO-LOCK , ~
                                EACH ims.PRODUCT OF ims.Letters NO-LOCK, ~
                                EACH ims.CODES WHERE CODES.Tbl_Name = "_letters_type" ~
                                                 and CODES.CODE     = LETTERS.LTRTYPE NO-LOCK, ~
                                EACH ims.PERSONS OF ims.POLCOM*/
&SCOPED-DEFINE MAIN-WHERE-2    where CAN-DO(string(lcb_agc),STRING(int(Letters.AgencyNo),"999")) ~
                                  and CAN-DO(lc_prod,TRIM(letters.product)) no-lock ,~
                                EACH POLCOM  OF Letters NO-LOCK , ~
                                EACH PRODUCT OF Letters NO-LOCK, ~
                                EACH CODES WHERE CODES.Tbl_Name = "_letters_type" ~
                                             AND CODES.CODE     = LETTERS.LTRTYPE NO-LOCK, ~
                                EACH PERSONS OF POLCOM

&SCOPED-DEFINE MAIN-WHERE       where CAN-DO(string(lcb_agc),STRING(int(Letters.AgencyNo),"999")) ~
                                  AND CAN-DO(lc_type,letters.ltrtype) ~
                                  AND LETTERS.LTRREF BEGINS F_year ~
                                   NO-LOCK USE-INDEX ByAgency,~
                                EACH ims.POLCOM  OF ims.Letters NO-LOCK, ~
                                EACH ims.PRODUCT OF ims.Letters NO-LOCK, ~
                                EACH ims.CODES WHERE CODES.Tbl_Name = "_letters_type" ~
                                                 and CODES.CODE     = LETTERS.LTRTYPE NO-LOCK, ~
                                EACH ims.PERSONS OF ims.POLCOM
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-BY-2        
&SCOPED-DEFINE MAIN-BY-3        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     Letters.Policy_No 
 &SCOPED-DEFINE MKL             Letters.Policy_No Letters.ltrtype Letters.LtrRef LETTERS.PRODUCT Letters.Pol_SerNo
&SCOPED-DEFINE M-DEL-MSG        "Letter: " + Letters.Ltrtype + "\" + Letters.LtrRef SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY1}:SENSITIVE = no 
&SCOPED-DEFINE M-NXT-P          Letters.Ltrtype
&SCOPED-DEFINE MANDATORY-LIST   Letters.Ltrtype Letters.Policy_No Letters.Pol_SerNo
&SCOPED-DEFINE PATH_LTR         Insur\LETTERS\OneLtr.p
&SCOPED-DEFINE PATH_SOP         Insur\LETTERS\ONE-SOP.P
/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 1                            /*     */
       LC_ORDLST_MAIN        = "Letter Type,1,Product,2".
       /*LC_ORDLST_MAIN        = "Letter Type,1,Product,2,Agency,3".*/

DEF VAR LC_TYPE     AS CHAR   init "*"  NO-UNDO.
DEF VAR LC_PROD     AS CHAR   init "*"  NO-UNDO.
DEF VAR LC_PTYP     AS CHAR   init "*"  NO-UNDO.
DEF VAR LC_PTYPC    AS CHAR             NO-UNDO.
DEF VAR LC_PTYPD    AS CHAR             NO-UNDO.
DEF VAR LC_TYPEC    AS CHAR             NO-UNDO.
DEF VAR LC_PRODC    AS CHAR             NO-UNDO.
DEF VAR LC_TYPED    AS CHAR             NO-UNDO.
DEF VAR LC_PRODT    AS CHAR             NO-UNDO.
DEF VAR LR_REC      AS RECID            NO-UNDO.
DEF VAR LC_ORDER    AS CHAR             NO-UNDO.
DEF VAR LCB_AGC     AS CHAR   init "*"  NO-UNDO.
DEF VAR LI_AGC1     AS INT              NO-UNDO.
DEF VAR LI_AGC2     AS INT              NO-UNDO.
DEF VAR LC_REP_NAME AS CHAR             NO-UNDO.
DEF VAR F_REF       AS CHAR             NO-UNDO.


DEF BUFFER B-LETTERS FOR LETTERS.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES Letters POLCOM PRODUCT CODES PERSONS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
Letters.Ltrtype + "/" + entry(1,trim(Letters.LtrRef),"/") + "/" +   string(int(entry(2,Letters.LtrRef,"/"))) ~
CODES.Eng_Full Letters.LtrDate ~
IF (PERSONS.Gender = "F" and lookup(PERSONS.Marital,"2,4",",") > 0 and PERSONS.Maiden <> "") THEN PERSONS.FirstName + " " + PERSONS.Maiden + " " + PERSONS.Family ELSE PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family ~
TRIM(Letters.Product) + "/"  + TRIM(STRING(Letters.Policy_No)) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH Letters NO-LOCK, ~
      EACH POLCOM OF Letters NO-LOCK, ~
      EACH PRODUCT OF Letters NO-LOCK, ~
      EACH CODES WHERE CODES.Code = Letters.Ltrtype NO-LOCK, ~
      EACH PERSONS OF POLCOM NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH Letters NO-LOCK, ~
      EACH POLCOM OF Letters NO-LOCK, ~
      EACH PRODUCT OF Letters NO-LOCK, ~
      EACH CODES WHERE CODES.Code = Letters.Ltrtype NO-LOCK, ~
      EACH PERSONS OF POLCOM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW Letters POLCOM PRODUCT CODES ~
PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW Letters
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW POLCOM
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW PRODUCT
&Scoped-define FOURTH-TABLE-IN-QUERY-MAIN-BRW CODES
&Scoped-define FIFTH-TABLE-IN-QUERY-MAIN-BRW PERSONS


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done CB_Agc F_year cb_Prod cb_type F_pol F_2_ref ~
MAIN-BRW Bn_PRT Bn_fback 
&Scoped-Define DISPLAYED-FIELDS Letters.SentOn 
&Scoped-define DISPLAYED-TABLES Letters
&Scoped-define FIRST-DISPLAYED-TABLE Letters
&Scoped-Define DISPLAYED-OBJECTS ORDER-FILL CB_Agc F_year cb_Prod cb_type ~
F_pol F_2_ref RS-STATUS 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL Letters.SentOn 
&Scoped-define List-2 Letters.Ltrtype Letters.Cor_Lang Letters.Details 
&Scoped-define List-4 F_year cb_type F_2_ref 
&Scoped-define List-5 cb_Prod F_pol 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_fback 
     LABEL "&Feed Back Letter" 
     SIZE 23.6 BY 1.14 TOOLTIP "Search in Down Payments file"
     FONT 4.

DEFINE BUTTON Bn_PRT 
     LABEL "&Print Current Letter" 
     SIZE 23.6 BY 1.14 TOOLTIP "Search in Down Payments file"
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "&Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "&Delete":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "&Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "&View":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "&Order":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE CB_Agc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 9
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 42.6 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cb_Prod AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 36.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cb_type AS CHARACTER FORMAT "X(256)":U 
     LABEL "Type" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 32.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE F_2_ref AS CHARACTER FORMAT "X(9)":U 
     LABEL "Reference" 
     VIEW-AS FILL-IN 
     SIZE 26 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE F_pol AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Policy #" 
     VIEW-AS FILL-IN 
     SIZE 17.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE F_year AS CHARACTER FORMAT "X(4)":U INITIAL "2002" 
     LABEL "Fiscal" 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     LABEL "Sort By" 
     VIEW-AS FILL-IN 
     SIZE 21.2 BY 1
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE RS-STATUS AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Waiting", "W",
"Printed", "P",
"FeedBack", "D"
     SIZE 15 BY 2.81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.2 BY 3.38.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 127.2 BY 2.52.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 127.2 BY 1.86.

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

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15.8 BY 3.14.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 66.6 BY 1.86.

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
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      Letters, 
      POLCOM, 
      PRODUCT, 
      CODES, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      Letters.Ltrtype + "/" + entry(1,trim(Letters.LtrRef),"/") + "/" + 
 string(int(entry(2,Letters.LtrRef,"/"))) COLUMN-LABEL "Reference" FORMAT "x(20)":U
      CODES.Eng_Full COLUMN-LABEL "Description" FORMAT "X(22)":U
      Letters.LtrDate COLUMN-LABEL "             Date" FORMAT "99/99/9999":U
      IF (PERSONS.Gender = "F" and lookup(PERSONS.Marital,"2,4",",") > 0 and PERSONS.Maiden <> "") THEN PERSONS.FirstName + " " + PERSONS.Maiden + " " + PERSONS.Family ELSE PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family COLUMN-LABEL "Client Name" FORMAT "x(45)":U
            WIDTH 45.6
      TRIM(Letters.Product) + "/"  + TRIM(STRING(Letters.Policy_No)) COLUMN-LABEL "   Proposal~\Contract" FORMAT "x(17)":U
            WIDTH 19.4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 127.2 BY 12.33
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .62.


/* ************************  Frame Definitions  *********************** */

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
         AT COL 29.4 ROW 1.43
         SIZE 64.4 BY 7.79
         FONT 9
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     Letters.Pol_SerNo AT ROW 1.48 COL 10.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 13 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     Letters.Ltrtype AT ROW 2.57 COL 10.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     Letters.LtrRef AT ROW 2.57 COL 32.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 23.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     Letters.Cor_Lang AT ROW 3 COL 60.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "English", "0":U,
"French", "1":U,
"Arabic", "2":U
          SIZE 12.8 BY 2.38
          FONT 4
     Letters.Product AT ROW 3.67 COL 10.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 7.6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     Letters.Policy_No AT ROW 3.67 COL 32.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     Letters.Details AT ROW 5.95 COL 12.6 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 112.4 BY 6.19
     B_OK_MAIN AT ROW 19.14 COL 4.2 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 19.14 COL 19.6 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 19.14 COL 39.8
     BN_Prev_Main AT ROW 19.14 COL 45.4
     BN_Next_Main AT ROW 19.14 COL 51
     BN_Last_Main AT ROW 19.14 COL 56.6
     B_HELP_MAIN AT ROW 19.14 COL 62.6 HELP
          "Help"
     RECT-10 AT ROW 2.62 COL 58.6
     RECT-8 AT ROW 18.86 COL 2.8
     "Details" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 5.24 COL 12.6
          FGCOLOR 1 FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 127.2 BY 20.95
         FONT 8
         TITLE "Letters":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.38 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.38 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.38 COL 105.2 HELP
          "Change Order"
     B_Reports AT ROW 1.38 COL 110.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 116.4 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 122 HELP
          "Exit this Process"
     ORDER-FILL AT ROW 3.19 COL 4.2
     CB_Agc AT ROW 3.19 COL 32.6 COLON-ALIGNED NO-LABEL
     F_year AT ROW 4.24 COL 60.6 COLON-ALIGNED
     cb_Prod AT ROW 4.29 COL 13.8 COLON-ALIGNED
     cb_type AT ROW 4.29 COL 15.6 COLON-ALIGNED
     F_pol AT ROW 4.29 COL 73.8 COLON-ALIGNED
     F_2_ref AT ROW 4.29 COL 86.2 COLON-ALIGNED
     MAIN-BRW AT ROW 5.67 COL 1.8 HELP
          "Select Letter"
     Bn_PRT AT ROW 18.14 COL 105.4 HELP
          "Letter Printing"
     RS-STATUS AT ROW 18.76 COL 3.4 NO-LABEL
     Bn_fback AT ROW 19.38 COL 105.4 HELP
          "Letter FeedBack"
     Letters.SentOn AT ROW 21.05 COL 28.4 COLON-ALIGNED
          LABEL "Sent on"
           VIEW-AS TEXT 
          SIZE 15 BY .62
          FGCOLOR 1 FONT 4
     RECT-11 AT ROW 18.43 COL 1.8
     TOOLBAR-RECT AT ROW 1.14 COL 1.8
     RECT-9 AT ROW 3.05 COL 1.8
     " Status" VIEW-AS TEXT
          SIZE 7.4 BY .67 AT ROW 18.1 COL 2.6
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 129.2 BY 20.91
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Letters Table"
         COLUMN             = 62.4
         ROW                = 5.14
         HEIGHT             = 20.95
         WIDTH              = 129.4
         MAX-HEIGHT         = 26.62
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.62
         VIRTUAL-WIDTH      = 160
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
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW F_2_ref MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:MOVABLE          = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "LETTERS-MAIN".

/* SETTINGS FOR COMBO-BOX cb_Prod IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR COMBO-BOX cb_type IN FRAME MAIN-FRAME
   4                                                                    */
/* SETTINGS FOR FILL-IN F_2_ref IN FRAME MAIN-FRAME
   4                                                                    */
/* SETTINGS FOR FILL-IN F_pol IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR FILL-IN F_year IN FRAME MAIN-FRAME
   4                                                                    */
ASSIGN 
       MAIN-BRW:MAX-DATA-GUESS IN FRAME MAIN-FRAME         = 0.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR RECTANGLE RECT-11 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET RS-STATUS IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Letters.SentOn IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:MOVABLE          = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "ADDRESS-FORM".

/* SETTINGS FOR RADIO-SET Letters.Cor_Lang IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR EDITOR Letters.Details IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN Letters.LtrRef IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Letters.Ltrtype IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN Letters.Policy_No IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Letters.Pol_SerNo IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Letters.Product IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-10 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.Letters,ims.POLCOM OF ims.Letters,ims.PRODUCT OF ims.Letters,ims.CODES WHERE ims.Letters ...,ims.PERSONS OF ims.POLCOM"
     _Options          = "NO-LOCK"
     _JoinCode[4]      = "CODES.Code = Letters.Ltrtype"
     _FldNameList[1]   > "_<CALC>"
"Letters.Ltrtype + ""/"" + entry(1,trim(Letters.LtrRef),""/"") + ""/"" + 
 string(int(entry(2,Letters.LtrRef,""/"")))" "Reference" "x(20)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Description" "X(22)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.Letters.LtrDate
"Letters.LtrDate" "             Date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"IF (PERSONS.Gender = ""F"" and lookup(PERSONS.Marital,""2,4"","","") > 0 and PERSONS.Maiden <> """") THEN PERSONS.FirstName + "" "" + PERSONS.Maiden + "" "" + PERSONS.Family ELSE PERSONS.FirstName + "" "" + PERSONS.Father + "" "" + PERSONS.Family" "Client Name" "x(45)" ? ? ? ? ? ? ? no ? no no "45.6" yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"TRIM(Letters.Product) + ""/""  + TRIM(STRING(Letters.Policy_No))" "   Proposal\Contract" "x(17)" ? ? ? ? ? ? ? no ? no no "19.4" yes no no "U" "" ""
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Letters */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_fback
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_fback MAIN-WIN
ON CHOOSE OF Bn_fback IN FRAME MAIN-FRAME /* Feed Back Letter */
DO:
  RUN Fback_LETTER.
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


&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_PRT
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PRT MAIN-WIN
ON CHOOSE OF Bn_PRT IN FRAME MAIN-FRAME /* Print Current Letter */
DO:
  RUN PRT_LETTER.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Exit */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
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


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-FRAME /* Help */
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
   ASSIGN LC_TYPE = "*"
          LC_PROD = "*"
          {INCL\SETCOMBO.I lc_type cb_type}
          {INCL\SETCOMBO.I lc_PROD cb_PROD}
          cb_type:SCREEN-VALUE = cb_type
          cb_PROD:SCREEN-VALUE = cb_PROD.
   IF INT(GC_AGENCY) < 100 THEN 
      ASSIGN LCB_AGC = "*"
             {INCL\SETCOMBO.I lcB_AGC cb_AGC}
             CB_Agc:SCREEN-VALUE  = CB_Agc.  
   {incl\TM-Order.i}
   ASSIGN LC_ORDER = ORDER-RADIO.
   RUN VC_RADIO.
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


&Scoped-define SELF-NAME CB_Agc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Agc MAIN-WIN
ON VALUE-CHANGED OF CB_Agc IN FRAME MAIN-FRAME
DO:
  ASSIGN {&SELF-NAME}
         {INCL\GETCOMBO.I LCB_AGC CB_AGC}.
/*  IF LCB_AGC = "*" THEN ASSIGN LI_AGC1 = 0
 *                                LI_AGC2 = 999.
 *                    ELSE ASSIGN LI_AGC1 = INT(LCB_AGC)
 *                                LI_AGC2 = LI_AGC1.*/
  RUN OPEN_QUERY.
  APPLY "VALUE-CHANGED" TO MAIN-BRW.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cb_Prod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cb_Prod MAIN-WIN
ON VALUE-CHANGED OF cb_Prod IN FRAME MAIN-FRAME /* Product */
DO:
   ASSIGN {&SELF-NAME}.
   {incl\GETCOMBO.I LC_PROD CB_PROD}.
   RUN Open_Query.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cb_type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cb_type MAIN-WIN
ON VALUE-CHANGED OF cb_type IN FRAME MAIN-FRAME /* Type */
DO:
   ASSIGN {&SELF-NAME}.
   {incl\GETCOMBO.I LC_type CB_type}.
   RUN Open_Query.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_2_ref
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_2_ref MAIN-WIN
ON LEAVE OF F_2_ref IN FRAME MAIN-FRAME /* Reference */
DO:
  ASSIGN {&SELF-NAME}.
  ASSIGN F_REF = F_YEAR + "/" + STRING(INT(F_2_REF),"999999999").
  /*RUN REPOS_TYPE.*/
  RUN FIND_AGC.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_pol
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_pol MAIN-WIN
ON LEAVE OF F_pol IN FRAME MAIN-FRAME /* Policy # */
DO:
    IF int(f_pol:SCREEN-VALUE) = f_pol THEN RETURN "".
    ASSIGN {&SELF-NAME}.
    RUN FIND_AGC.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_year MAIN-WIN
ON LEAVE OF F_year IN FRAME MAIN-FRAME /* Fiscal */
DO:
  ASSIGN {&SELF-NAME}.
  RUN Open_Query.
  APPLY "VALUE-CHANGED" TO MAIN-BRW.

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
ON CTRL-PAGE-DOWN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  RETURN NO-APPLY.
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
ON END OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  RETURN NO-APPLY.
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
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
    DO WITH FRAME main-frame:
       Bn_fback:SENSITIVE   = (AVAILABLE LETTERS AND letters.STATUS_code = "P").
       IF AVAILABLE letters  THEN DO:
           ASSIGN RS-STATUS = letters.STATUS_code.
           DISPLAY RS-STATUS .
       END.
       ELSE HIDE RS-STATUS letters.senton.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
MAIN-BRW:MAX-DATA-GUESS IN FRAME MAIN-FRAME     = 100.
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library   */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library   */

{INSUR\LETTERS\letters.msc}               /* Letters SPECIAL Code         */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE combo-agc MAIN-WIN 
PROCEDURE combo-agc :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_LIST AS CHAR NO-UNDO.
DEF BUFFER B-AGENCY   FOR AGENCY.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_WORK = ""
          LC_LIST = "".
          
   IF INT(GC_AGENCY) < 100 THEN DO:
      ASSIGN LC_WORK = ""
             LC_LIST = "".
      FOR EACH B-AGENCY no-lock:
          ASSIGN LC_WORK = LC_WORK + "," + STRING(B-AGENCY.AgencyNo,"999") + " - " + B-AGENCY.AgencyName
                 LC_LIST = LC_LIST + "," + STRING(B-AGENCY.AgencyNo,"999").
      END.
      ASSIGN cb_AGC:PRIVATE-DATA = "All" + LC_WORK + "|" + "*" + LC_LIST.
      assign LCB_AGC = "*"
             LI_AGC1 = 0
             LI_AGC2 = 999.
   END.
   ELSE DO:
      FIND B-AGENCY WHERE B-AGENCY.AgencyNo = INT(GC_AGENCY) no-lock NO-ERROR.
      IF NOT AVAILABLE B-AGENCY THEN RETURN "ERROR".
      ASSIGN LC_WORK = STRING(B-AGENCY.AgencyNo,"999") + " - " + B-AGENCY.AgencyName
             LC_LIST = STRING(B-AGENCY.AgencyNo,"999").
      ASSIGN cb_AGC:PRIVATE-DATA = LC_WORK + "|" + LC_LIST.
      assign LCB_AGC = GC_AGENCY
             LI_AGC1 = INT(GC_AGENCY)
             LI_AGC2 = LI_AGC1.
   END.
   ASSIGN {INCL\INICOMBO.I CB_AGC}
          {INCL\SETCOMBO.I LCB_AGC CB_AGC}
          CB_AGC:SCREEN-VALUE = CB_AGC.
   /****************************/
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE COMBO_PRODUCT MAIN-WIN 
PROCEDURE COMBO_PRODUCT :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    assign LC_PRODC = ""
           LC_PRODT = "".
    FOR EACH PRODUCT WHERE PRODUCT.ALPRODUCT NO-LOCK:
        ASSIGN LC_PRODC = LC_PRODC  + "," + PRODUCT.PRODUCT 
               LC_PRODT = LC_PRODT  + "," + PRODUCT.Prod_Desc.
    END.
    IF LC_PROD  <> "" 
    THEN ASSIGN LC_PRODC = "*"   + "," + SUBSTR(LC_PRODC,2)
                LC_PRODT = "All" + "," + SUBSTR(LC_PRODT,2).
    ASSIGN cb_PROD:PRIVATE-DATA = LC_PRODT + "|" + LC_PRODC
           LC_PRODc = "*"
           {INCL\INICOMBO.I CB_PROD}
           {INCL\SETCOMBO.I lc_PRODc CB_PROD}
           CB_PROD:SCREEN-VALUE = CB_PROD.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE COMBO_PTYPE MAIN-WIN 
PROCEDURE COMBO_PTYPE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*DO WITH FRAME MAIN-FRAME:
 *     ASSIGN LC_PTYPC = "*,0,1" 
 *            LC_PTYPD = "Both,Proposal,Contract".
 *     ASSIGN cb_ptyp:PRIVATE-DATA = LC_PTYPD + "|" + LC_PTYPC
 *            LC_PTYPc = "*"
 *            {INCL\INICOMBO.I cb_ptyp}
 *            {INCL\SETCOMBO.I LC_PTYPc cb_ptyp}
 *            cb_ptyp:SCREEN-VALUE = cb_ptyp .
 * END.*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE combo_type MAIN-WIN 
PROCEDURE combo_type :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    assign LC_TYPEC = ""
           LC_TYPED = "".
    FOR EACH Codes WHERE Codes.Tbl_Name = "_LETTERS_TYPE" NO-LOCK:
        ASSIGN LC_TYPEC = LC_TYPEC  + "," + CODES.Code
               LC_TYPED = LC_TYPED  + "," + CODES.Eng_Full.
    END.
    IF LC_TYPE  <> "" 
    THEN ASSIGN LC_TYPEC = "*"   + "," + SUBSTR(LC_TYPEC,2)  
                LC_TYPED = "All" + "," + SUBSTR(LC_TYPED,2) .
    
    ASSIGN cb_TYPE:PRIVATE-DATA = LC_TYPED + "|" + LC_TYPEC
           LC_typec = "*"
           {INCL\INICOMBO.I CB_TYPE}
           {INCL\SETCOMBO.I LC_typec CB_type}
           CB_TYPE:SCREEN-VALUE = CB_TYPE.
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
  DISPLAY ORDER-FILL CB_Agc F_year cb_Prod cb_type F_pol F_2_ref RS-STATUS 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE Letters THEN 
    DISPLAY Letters.SentOn 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done CB_Agc 
         F_year cb_Prod cb_type F_pol F_2_ref MAIN-BRW Bn_PRT Bn_fback 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE Letters THEN 
    DISPLAY Letters.Pol_SerNo Letters.Ltrtype Letters.LtrRef Letters.Cor_Lang 
          Letters.Product Letters.Policy_No Letters.Details 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE Letters.Cor_Lang Letters.Details B_OK_MAIN B_Cancel_MAIN BN_First_Main 
         BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN RECT-8 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fback_LETTER MAIN-WIN 
PROCEDURE Fback_LETTER :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    LL_Work = no.
    MESSAGE "Sure you receive the Letter FeedBack?"
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN "".

    RUN INSUR\LETTERS\FlagLetter.p(Letters.Ltrtype + "/" + Letters.LtrRef,"D","").
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE "Could not Update Letter".
    END.
    APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FIND_AGC MAIN-WIN 
PROCEDURE FIND_AGC :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
CASE LC_ORDER:
    WHEN "1" THEN DO:
        FIND B-LETTERS WHERE can-do("*",B-letters.ltrtype)
                         AND B-Letters.LtrRef = entry(1,trim(f_ref),"/") + "/" + 
                                                string(int(entry(2,f_ref,"/")),"999999999")
                       no-lock USE-INDEX ByAgency NO-ERROR.
        if available B-LETTERS AND (B-Letters.AgencyNo = INT(GC_AGENCY) OR INT(GC_AGENCY) < 100) then DO:
            if STRING(B-Letters.AgencyNo) <> LCB_AGC and LCB_AGC <> "*" then do:
                assign LCB_AGC = "*"
                       {INCL\SETCOMBO.I LCB_AGC CB_Agc}
                       CB_Agc:SCREEN-VALUE = CB_Agc.
            END.
            if STRING(B-letters.ltrtype) <> lc_type and lc_type <> "*" then do:
                assign lc_type = "*"
                       {INCL\SETCOMBO.I lc_type cb_type}
                       cb_type:SCREEN-VALUE = cb_type.
            END.
            RUN Open_Query.
            RUN REPOS_TYPE.
        END.
    END.
    WHEN "2" THEN DO:
        IF LC_PROD = "*" THEN DO:
            FIND FIRST B-LETTERS WHERE CAN-DO("*",STRING(B-Letters.AgencyNo))
                                   AND can-do("*",(B-letters.product)) 
                                   AND B-Letters.Policy_No = F_pol
                                 no-lock USE-INDEX BYPOL NO-ERROR.
        END.
        ELSE DO:
            FIND FIRST B-LETTERS WHERE CAN-DO("*",STRING(B-Letters.AgencyNo))
                                   AND B-letters.product   = LC_PROD
                                   AND B-Letters.Policy_No = F_pol
                                 no-lock USE-INDEX BYPOL NO-ERROR.
        END.
        if available B-LETTERS AND (B-Letters.AgencyNo = INT(GC_AGENCY) OR INT(GC_AGENCY) < 100) then DO:
            if STRING(B-Letters.AgencyNo) <> LCB_AGC and LCB_AGC <> "*" then do:
                assign LCB_AGC = "*"
                       {INCL\SETCOMBO.I LCB_AGC CB_Agc}
                       CB_Agc:SCREEN-VALUE = CB_Agc.
            END.
            IF TRIM(B-letters.product) <> LC_PROD AND LC_PROD <> "*" THEN DO:
                assign LC_PROD = "*"
                       {INCL\SETCOMBO.I LC_PROD cb_Prod}
                       cb_Prod:SCREEN-VALUE = cb_Prod.

            END.
            RUN Open_Query.
            RUN REPOS_PROD.
        END.
    END.
END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    INSUR\LETTERS\oq-Letter.i

  {incl\TM-IPOQr.i}
&UNDEFINE MAIN-OTHER-INDEXES
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRT_LETTER MAIN-WIN 
PROCEDURE PRT_LETTER :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_REP_NAME = Letters.Ltrtype + "/" + Letters.LtrRef.
   RUN {&PATH_LTR} (LC_REP_NAME).
   IF RETURN-VALUE <> "" THEN RETURN "".
   IF LETTERS.STATUS_CODE = "W" THEN DO:
       LL_Work = no.
       MESSAGE "Sure your Printing Ended Normaly?"
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         TITLE "Please Confirm..."
        UPDATE LL_Work.
       IF NOT LL_Work THEN RETURN "".
       RUN INSUR\LETTERS\FlagLetter.p(LC_REP_NAME,"P","").
       IF RETURN-VALUE <> "" THEN DO:
          MESSAGE "Could not Update Letter".
       END.
       APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE REPOS_PROD MAIN-WIN 
PROCEDURE REPOS_PROD :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

          
FIND FIRST B-LETTERS WHERE CAN-DO(LC_PTYP,B-Letters.Rec_Type)
                 AND CAN-DO(lc_prod,TRIM(B-Letters.Product))
                 AND B-Letters.Policy_No = F_POL
               NO-LOCK NO-ERROR.
IF AVAILABLE B-LETTERS THEN DO:  
   ASSIGN LR_REC = RECID(B-LETTERS).
   REPOSITION MAIN-BRW TO RECID LR_REC.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE REPOS_TYPE MAIN-WIN 
PROCEDURE REPOS_TYPE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-LETTERS FOR LETTERS.

/*IF {&AGC-HO}*/

FIND B-LETTERS WHERE can-do(lc_type,B-letters.ltrtype)
                 AND B-Letters.LtrRef = entry(1,trim(f_ref),"/") + "/" + 
                                        string(int(entry(2,f_ref,"/")),"999999999")
               NO-LOCK NO-ERROR.
IF AVAILABLE B-LETTERS THEN DO:
   ASSIGN LR_REC = RECID(B-LETTERS).
   REPOSITION MAIN-BRW TO RECID LR_REC.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW based on EACH BUTTON's PRIVATE-DATA which 
              holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}
  
  /*** Note: In case you wish to add a new Button then insert the
             following lines

  IF MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0 THEN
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
    ASSIGN B_Add:SENSITIVE    = NO
           B_Open:SENSITIVE   = (AVAILABLE LETTERS) AND (GL_DEVELOP)
           B_Edit:SENSITIVE   = (AVAILABLE LETTERS) AND (GL_DEVELOP)
           B_Delete:SENSITIVE = NO
           BN_PRT:SENSITIVE   = (AVAILABLE LETTERS)
           .
           
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE VC_RADIO MAIN-WIN 
PROCEDURE VC_RADIO :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
IF LC_ORDER = "" THEN LC_ORDER = STRING(LI_ORD_MAIN).

IF AVAILABLE LETTERS THEN DO:
    DO WITH FRAME MAIN-FRAME:
        CASE LC_ORDER:
            WHEN "1" THEN DO:
                /*RUN combo_type.*/
                ASSIGN CB_TYPE:VISIBLE    = YES
                       F_year:VISIBLE     = YES
                       F_2_REF:VISIBLE    = YES
                       LC_PROD            = "*"
                       LC_PTYP            = "*"
                       F_POL:SCREEN-VALUE = "".
                HIDE {&LIST-5}.
            END.
            WHEN "2" THEN DO:
                ASSIGN cb_Prod:VISIBLE    = YES
                       F_pol:VISIBLE      = YES
                       LC_TYPE            = "*"
                       F_year:SCREEN-VALUE  = GC_FISCAL
                       F_2_REF:SCREEN-VALUE = ""
                       F_YEAR
                       F_2_REF.
                HIDE {&LIST-4}.
                /*RUN COMBO_PTYPE.*/
                /*RUN COMBO_PRODUCT.*/
            END.
/*            WHEN "3" THEN DO:
 *                 ASSIGN CB_TYPE:VISIBLE    = YES
 *                        F_year:VISIBLE     = YES
 *                        F_2_REF:VISIBLE    = YES
 *                        LC_PROD            = "*"
 *                        LC_PTYP            = "*"
 *                        F_POL:SCREEN-VALUE = "".                
 *                 RUN combo_type.                
 *                 HIDE {&LIST-5}.                
 *             END.  */ 
        END.
    END.
END.
ELSE DO:
    HIDE {&LIST-4}.
    HIDE {&LIST-5}.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

