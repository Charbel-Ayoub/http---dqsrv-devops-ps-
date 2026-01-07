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

&SCOPED-DEFINE MODULE           ADDRESS
&SCOPED-DEFINE MAIN-TABLE       ADDRESS
&SCOPED-DEFINE MAIN-KEY         ADDRESS.PIN
&SCOPED-DEFINE MAIN-KEY1        ADDRESS.Adr_Seq
&SCOPED-DEFINE MAIN-LOG         String(ADDRESS.PIN,"->>>>>>>9") + "-" + String(ADDRESS.Adr_Seq,">9")
&SCOPED-DEFINE MAIN-WHERE       WHERE ADDRESS.PIN = LI_PIN
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     
/* &SCOPED-DEFINE MKL           */
&SCOPED-DEFINE M-DEL-MSG        "Address: " + string({&MAIN-KEY1},"99") SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY1}:SENSITIVE = no
&SCOPED-DEFINE M-ANXT-P         ADDRESS.Adr_Type
&SCOPED-DEFINE M-NXT-P          ADDRESS.Adr_Type
/* &SCOPED-DEFINE MANDATORY-LIST   Loc_Code */
&SCOPED-DEFINE RETURN-LIST      ADDRESS.Adr_Key, ADDRESS.Adr_Type, ADDRESS.IsOwner
&SCOPED-DEFINE CAPS-LIST        ADDRESS.Loc_Code
&SCOPED-DEFINE MAIN-VALIDATE    root\address.vld
/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER ENTITY-RECID AS RECID         NO-UNDO.
    DEF INPUT PARAMETER WIN-HANDLE   AS WIDGET-HANDLE NO-UNDO.
    DEF INPUT PARAMETER Allow_Update AS LOG           NO-UNDO.
&ELSE
   DO:
      DEF VAR ENTITY-RECID AS RECID        NO-UNDO.
      DEF VAR Allow_Update AS LOG  INIT no NO-UNDO.
      FIND FIRST PERSONS WHERE PERSONS.Gender = "M" NO-LOCK NO-ERROR.
      IF AVAILABLE PERSONS THEN ENTITY-RECID = RECID(PERSONS).
                           ELSE ENTITY-RECID = ?.
   END.
&ENDIF


{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

DEF VAR LI_PIN   LIKE ADDRESS.PIN   NO-UNDO.
DEF VAR LL_Moral AS LOG             NO-UNDO.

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
&Scoped-define INTERNAL-TABLES ADDRESS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ADDRESS.Adr_Seq 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ADDRESS ~
      WHERE ADDRESS.PIN = LI_PIN NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ADDRESS ~
      WHERE ADDRESS.PIN = LI_PIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ADDRESS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ADDRESS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Add B_Edit B_Delete B_ORDER B_Reports ~
B_HELP Btn_Done MAIN-BRW LL_Contact 
&Scoped-Define DISPLAYED-FIELDS ADDRESS.Adr_Type ADDRESS.Adr_Seq ~
ADDRESS.Adr_Line1 ADDRESS.Adr_Line2 ADDRESS.Adr_Line3 ADDRESS.Adr_Key ~
ADDRESS.Loc_Code ADDRESS.Adr_Pobox ADDRESS.Adr_Telex ADDRESS.Adr_Phone[1] ~
ADDRESS.Adr_Phone[2] ADDRESS.Adr_Phone[3] ADDRESS.Adr_Fax[1] ~
ADDRESS.Adr_Fax[2] ADDRESS.Adr_Fax[3] 
&Scoped-define DISPLAYED-TABLES ADDRESS
&Scoped-define FIRST-DISPLAYED-TABLE ADDRESS
&Scoped-Define DISPLAYED-OBJECTS Li_MPIN ORDER-FILL LC_MName LC_Temporary ~
LI_CoAdrNo LL_Contact LC_Location 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL ADDRESS.Adr_Type ADDRESS.Adr_Seq ~
ADDRESS.Adr_Line1 ADDRESS.Adr_Line2 ADDRESS.Adr_Line3 ADDRESS.Adr_Key ~
ADDRESS.Loc_Code ADDRESS.Adr_Pobox ADDRESS.Adr_Telex ADDRESS.Adr_Phone[1] ~
ADDRESS.Adr_Phone[2] ADDRESS.Adr_Phone[3] ADDRESS.Adr_Fax[1] ~
ADDRESS.Adr_Fax[2] ADDRESS.Adr_Fax[3] 
&Scoped-define List-2 ADDRESS.Adr_Type ADDRESS.CoPIN ADDRESS.CoName ~
LI_CoAdrNo ADDRESS.Adr_Line1 ADDRESS.Adr_Line2 ADDRESS.Adr_Line3 ~
ADDRESS.IsOwner ADDRESS.Adr_Key ADDRESS.Loc_Code ADDRESS.Adr_Pobox ~
ADDRESS.Adr_Telex ADDRESS.Adr_Phone[1] ADDRESS.Adr_Phone[2] ~
ADDRESS.Adr_Phone[3] ADDRESS.Adr_Fax[1] ADDRESS.Adr_Fax[2] ~
ADDRESS.Adr_Fax[3] 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Flag-Contact 
     LABEL "Set to Contact &Address":L 
     SIZE 30.6 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "&Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "&Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "&Edit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38.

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

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "&Order":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE LC_Location AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 40 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_MName AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 85.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Temporary AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_CoAdrNo AS INTEGER FORMAT "99":U INITIAL 0 
     LABEL "Co.Addr#" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Li_MPIN AS INTEGER FORMAT "->>>>>>>9":U INITIAL 0 
     LABEL "Addresses of PIN" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 3.6 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE Btn-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 105.6 BY 1.76.

DEFINE RECTANGLE RECT-16
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 28.6 BY 1.76.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 105.6 BY 11.71.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 105.6 BY 1.86.

DEFINE VARIABLE LL_Contact AS LOGICAL INITIAL no 
     LABEL "Contact Address":L 
     VIEW-AS TOGGLE-BOX
     SIZE 26.4 BY 1.05
     FGCOLOR 9 FONT 23 NO-UNDO.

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
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      ADDRESS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ADDRESS.Adr_Seq COLUMN-LABEL "Adr#" FORMAT "99":U COLUMN-FONT 8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 9 BY 10.71
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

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
         AT COL 21.01 ROW 3.17
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.62 COL 3.6 HELP
          "View  Selected Record"
     B_Add AT ROW 1.62 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.62 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.62 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.62 COL 83.8 HELP
          "Change Order"
     B_Reports AT ROW 1.62 COL 89.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.62 COL 95 HELP
          "Help"
     Btn_Done AT ROW 1.62 COL 101 HELP
          "Exit this Process"
     Li_MPIN AT ROW 1.76 COL 57.8 COLON-ALIGNED
     ORDER-FILL AT ROW 1.81 COL 77.6 COLON-ALIGNED NO-LABEL
     LC_MName AT ROW 3.29 COL 2.6 NO-LABEL
     LC_Temporary AT ROW 3.29 COL 89.4 COLON-ALIGNED NO-LABEL
     Bn_Flag-Contact AT ROW 4.76 COL 76.2 HELP
          "Set Selected Address as Contact one"
     ADDRESS.Adr_Type AT ROW 4.86 COL 39.2 NO-LABEL
          VIEW-AS RADIO-SET HORIZONTAL
          RADIO-BUTTONS 
                    "&Residence", "R":U,
"&Business", "B":U
          SIZE 35.6 BY 1.05
          FGCOLOR 1 FONT 23
     MAIN-BRW AT ROW 4.91 COL 3.8 HELP
          "Select Message"
     ADDRESS.Adr_Seq AT ROW 4.91 COL 23.2 COLON-ALIGNED
          LABEL "Addr#" FORMAT "99"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     ADDRESS.CoPIN AT ROW 6.1 COL 23.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     ADDRESS.CoName AT ROW 6.1 COL 48.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 56 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LI_CoAdrNo AT ROW 7.19 COL 23.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     ADDRESS.Adr_Line1 AT ROW 7.19 COL 48.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 56 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     ADDRESS.Adr_Line2 AT ROW 8.29 COL 48.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 56 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LL_Contact AT ROW 8.76 COL 14.8 HELP
          "Press Button to Set Selected Address as Contact Address"
     ADDRESS.Adr_Line3 AT ROW 9.38 COL 48.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 56 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     ADDRESS.IsOwner AT ROW 10.33 COL 14.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "&Owner", "O":U,
"&Lease-holder", "L":U,
"Not applicable", "N":U
          SIZE 19.6 BY 2.67
          FGCOLOR 1 FONT 4
     ADDRESS.Adr_Key AT ROW 10.52 COL 48.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Postal Code"
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     ADDRESS.Loc_Code AT ROW 11.62 COL 48.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "&Location"
          VIEW-AS FILL-IN NATIVE 
          SIZE 15.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_Location AT ROW 11.62 COL 64.8 COLON-ALIGNED NO-LABEL
     ADDRESS.Adr_Pobox AT ROW 12.71 COL 48.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 108.2 BY 17.38
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     ADDRESS.Adr_Telex AT ROW 12.71 COL 80.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 24 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     ADDRESS.Adr_Phone[1] AT ROW 13.81 COL 25.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     ADDRESS.Adr_Phone[2] AT ROW 13.81 COL 48.8 COLON-ALIGNED NO-LABEL DEBLANK 
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     ADDRESS.Adr_Phone[3] AT ROW 13.81 COL 72.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     ADDRESS.Adr_Fax[1] AT ROW 14.91 COL 25.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     ADDRESS.Adr_Fax[2] AT ROW 14.91 COL 48.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     ADDRESS.Adr_Fax[3] AT ROW 14.91 COL 72.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     B_OK_MAIN AT ROW 16.57 COL 4.4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 16.57 COL 20.4 HELP
          "Abort Update & Exit"
     B_HELP_MAIN AT ROW 16.57 COL 101.2 HELP
          "Help"
     TOOLBAR-RECT AT ROW 1.29 COL 2.4
     RECT-9 AT ROW 4.52 COL 2.6
     RECT-16 AT ROW 8.43 COL 13.6
     Btn-RECT AT ROW 16.38 COL 2.6
     "Fax nos:" VIEW-AS TEXT
          SIZE 9 BY 1.05 AT ROW 14.91 COL 17.8
     "Phone nos:" VIEW-AS TEXT
          SIZE 12.4 BY 1.05 AT ROW 13.81 COL 14.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 108.2 BY 17.38
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* SUPPRESS Window definition (used by the UIB) 
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Addresses Table"
         COLUMN             = 22.6
         ROW                = 4.81
         HEIGHT             = 17.57
         WIDTH              = 108.4
         MAX-HEIGHT         = 24.76
         MAX-WIDTH          = 128
         VIRTUAL-HEIGHT     = 24.76
         VIRTUAL-WIDTH      = 128
         RESIZE             = yes
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
                                                                        */
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME
ASSIGN MAIN-WIN = CURRENT-WINDOW.




/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Adr_Type MAIN-FRAME */
/* SETTINGS FOR FILL-IN ADDRESS.Adr_Fax[1] IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FILL-IN ADDRESS.Adr_Fax[2] IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FILL-IN ADDRESS.Adr_Fax[3] IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FILL-IN ADDRESS.Adr_Key IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-LABEL                                              */
/* SETTINGS FOR FILL-IN ADDRESS.Adr_Line1 IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FILL-IN ADDRESS.Adr_Line2 IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FILL-IN ADDRESS.Adr_Line3 IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FILL-IN ADDRESS.Adr_Phone[1] IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FILL-IN ADDRESS.Adr_Phone[2] IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FILL-IN ADDRESS.Adr_Phone[3] IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FILL-IN ADDRESS.Adr_Pobox IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FILL-IN ADDRESS.Adr_Seq IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN ADDRESS.Adr_Telex IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR RADIO-SET ADDRESS.Adr_Type IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR BUTTON Bn_Flag-Contact IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE Btn-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn-RECT:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Cancel_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ADDRESS-MAIN".

/* SETTINGS FOR BUTTON B_HELP_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ADDRESS-FORM".

/* SETTINGS FOR BUTTON B_OK_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_OK_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ADDRESS.CoName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       ADDRESS.CoName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN ADDRESS.CoPIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       ADDRESS.CoPIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       ADDRESS.CoPIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RADIO-SET ADDRESS.IsOwner IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       ADDRESS.IsOwner:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Location IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_MName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Temporary IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_CoAdrNo IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
ASSIGN 
       LI_CoAdrNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LI_CoAdrNo:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN Li_MPIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ADDRESS.Loc_Code IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-LABEL                                              */
ASSIGN 
       ADDRESS.Loc_Code:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-16 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.ADDRESS"
     _Options          = "NO-LOCK"
     _Where[1]         = "ADDRESS.PIN = LI_PIN"
     _FldNameList[1]   > ims.ADDRESS.Adr_Seq
"ADDRESS.Adr_Seq" "Adr#" "99" "integer" ? ? 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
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


&Scoped-define SELF-NAME ADDRESS.Adr_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ADDRESS.Adr_Type MAIN-WIN
ON ENTRY OF ADDRESS.Adr_Type IN FRAME MAIN-FRAME /* Type */
DO:
   ASSIGN Bn_Flag-Contact:VISIBLE = no.
   IF LL_Moral 
   THEN ASSIGN ADDRESS.Adr_Type = "B"
               LL_WORK = ADDRESS.Adr_Type:DISABLE("Residence")
               ADDRESS.CoPIN   = 0
               ADDRESS.CoName  = "".
   ELSE ASSIGN LL_WORK = ADDRESS.Adr_Type:ENABLE("Residence").
   APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ADDRESS.Adr_Type MAIN-WIN
ON VALUE-CHANGED OF ADDRESS.Adr_Type IN FRAME MAIN-FRAME /* Type */
DO:
   ASSIGN {&SELF-NAME}.
   CASE {&SELF-NAME}:
        WHEN "R" THEN DO:
             ASSIGN ADDRESS.CoPIN:VISIBLE     = no
                    ADDRESS.CoPIN             = 0
                    ADDRESS.CoName:VISIBLE    = no
                    ADDRESS.CoName            = ""
                    LI_CoAdrNo:VISIBLE        = no
                    ADDRESS.IsOwner:VISIBLE   = yes
                    ADDRESS.IsOwner:SENSITIVE = yes
                    LL_WORK = ADDRESS.IsOwner:DISABLE("Not applicable").
        END.
        WHEN "B" THEN DO:
             ASSIGN ADDRESS.CoPIN:VISIBLE     = NOT LL_Moral
                    ADDRESS.CoName:VISIBLE    = NOT LL_Moral
                    ADDRESS.CoName:SENSITIVE  = NOT LL_Moral AND
                                                (INTEGER(ADDRESS.CoPIN:SCREEN-VALUE) = 0)
                    LI_CoAdrNo:VISIBLE        = NOT LL_Moral AND
                                                (INTEGER(ADDRESS.CoPIN:SCREEN-VALUE) > 0)
                    ADDRESS.IsOwner:VISIBLE   = no
                    ADDRESS.IsOwner           = "N".
        END.
   END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Flag-Contact
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Flag-Contact MAIN-WIN
ON CHOOSE OF Bn_Flag-Contact IN FRAME MAIN-FRAME /* Set to Contact Address */
DO:
   IF NOT LL_Contact THEN DO:
      FIND PERSONS WHERE PERSONS.PIN = LI_PIN EXCLUSIVE-LOCK NO-ERROR.
      IF AVAILABLE PERSONS THEN DO:
         PERSONS.Col_Adr = ADDRESS.Adr_Seq.
         FIND PERSONS WHERE PERSONS.PIN = LI_PIN NO-LOCK NO-ERROR.
      END.
      ELSE DO:
         MESSAGE "Person's Record Locked by Another User" SKIP
                 "Please Try sometimes later"
            VIEW-AS ALERT-BOX WARNING
              IN WINDOW MAIN-WIN.
         RETURN NO-APPLY.
      END.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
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


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   {incl\TM-Add.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-FRAME /* Cancel */
DO:
  {incl\TM-KCLM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   /* Modified by E-I on 18/01/2000 */
   /* Added functionality: search if address before deletion */
   DEFINE VAR I             AS INT  NO-UNDO INIT 0.
   DEFINE VAR LC_Policies   AS CHAR NO-UNDO INIT "".
   FOR EACH POLCOM NO-LOCK WHERE POLCOM.PIN = Li_MPIN AND POLCOM.Adr_Seq = ADDRESS.Adr_Seq:
       ASSIGN LC_Policies = LC_Policies + POLCOM.Product + "/" + STRING(POLCOM.Policy_No) + "  "
              I = I + 1.
   END.
   IF I = 0 THEN DO:
       {incl\TM-Del.i}
   END.
   ELSE DO:
       MESSAGE "Could not delete Person's address. Currently in use in the following policies:" SKIP
               LC_Policies
                VIEW-AS ALERT-BOX ERROR TITLE "ERROR".
   END.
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


&Scoped-define SELF-NAME B_HELP_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_MAIN MAIN-WIN
ON CHOOSE OF B_HELP_MAIN IN FRAME MAIN-FRAME /* Help */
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-FRAME /* OK */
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
   {incl\TM-Del.i}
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


&Scoped-define SELF-NAME ADDRESS.CoPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ADDRESS.CoPIN MAIN-WIN
ON HELP OF ADDRESS.CoPIN IN FRAME MAIN-FRAME /* Co. PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD        ADDRESS.CoName
  &SCOPED-DEFINE DISPLAY-MSG       no
  &SCOPED-DEFINE DEF-FILTER        "C"
  {incl\PINHelp.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE DEF-FILTER
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ADDRESS.CoPIN MAIN-WIN
ON LEAVE OF ADDRESS.CoPIN IN FRAME MAIN-FRAME /* Co. PIN */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <> 0 THEN DO:
      RUN lib\GetPName.p ({&SELF-NAME}, no, OUTPUT LC_WORK).
      IF RETURN-VALUE = "ERROR" THEN DO:
         ASSIGN ADDRESS.CoName:SCREEN-VALUE = "*** PIN Not Found ***".
         APPLY "HELP" TO {&SELF-NAME}.
         RETURN NO-APPLY.
      END.
      ASSIGN ADDRESS.CoName = LC_WORK
             ADDRESS.CoName:SCREEN-VALUE = LC_WORK
             ADDRESS.CoName:SENSITIVE = no
             LI_CoAdrNo:VISIBLE         = yes
             LI_CoAdrNo:SENSITIVE       = yes.
   END.
   ELSE DO:
      ASSIGN ADDRESS.CoName:SENSITIVE = yes
             LI_CoAdrNo:VISIBLE         = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_CoAdrNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_CoAdrNo MAIN-WIN
ON HELP OF LI_CoAdrNo IN FRAME MAIN-FRAME /* Co.Addr# */
DO:
  ASSIGN ADDRESS.CoPIN.
  {incl\FldHelp.i "help\adr_no.w (ADDRESS.CoPIN,False, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_CoAdrNo MAIN-WIN
ON LEAVE OF LI_CoAdrNo IN FRAME MAIN-FRAME /* Co.Addr# */
DO:
   ASSIGN {&SELF-NAME}
          ADDRESS.CoPIN.
   IF LI_CoAdrNo <> 0 THEN DO:
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.PIN     = ADDRESS.CoPIN
                         AND MAIN-BUFFER.Adr_Seq = LI_CoAdrNo
                          NO-LOCK NO-ERROR.
      IF NOT AVAILABLE MAIN-BUFFER THEN DO:
         APPLY "HELP" TO {&SELF-NAME}.
         RETURN NO-APPLY.
      END.
      ASSIGN ADDRESS.Adr_Line1    = MAIN-BUFFER.Adr_Line1
             ADDRESS.Adr_Line2    = MAIN-BUFFER.Adr_Line2
             ADDRESS.Adr_Line3    = MAIN-BUFFER.Adr_Line3
             ADDRESS.Adr_Key      = MAIN-BUFFER.Adr_Key
             ADDRESS.Loc_Code     = MAIN-BUFFER.Loc_Code
             ADDRESS.Adr_Pobox    = MAIN-BUFFER.Adr_PoBox
             ADDRESS.Adr_Telex    = MAIN-BUFFER.Adr_Telex
             ADDRESS.Adr_Phone[1] = MAIN-BUFFER.Adr_Phone[1]
             ADDRESS.Adr_Phone[2] = MAIN-BUFFER.Adr_Phone[2]
             ADDRESS.Adr_Phone[3] = MAIN-BUFFER.Adr_Phone[3]
             ADDRESS.Adr_Fax[1]   = MAIN-BUFFER.Adr_Fax[1]
             ADDRESS.Adr_Fax[2]   = MAIN-BUFFER.Adr_Fax[2]
             ADDRESS.Adr_Fax[3]   = MAIN-BUFFER.Adr_Fax[3].
      DISPLAY ADDRESS.Adr_Line1    ADDRESS.Adr_Line2    ADDRESS.Adr_Line3
              ADDRESS.Adr_Key      ADDRESS.Loc_Code     ADDRESS.Adr_Pobox
              ADDRESS.Adr_Telex    
              ADDRESS.Adr_Phone[1] ADDRESS.Adr_Phone[2] ADDRESS.Adr_Phone[3]
              ADDRESS.Adr_Fax[1]   ADDRESS.Adr_Fax[2]   ADDRESS.Adr_Fax[3]
         WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Contact
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Contact MAIN-WIN
ON VALUE-CHANGED OF LL_Contact IN FRAME MAIN-FRAME /* Contact Address */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ADDRESS.Loc_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ADDRESS.Loc_Code MAIN-WIN
ON HELP OF ADDRESS.Loc_Code IN FRAME MAIN-FRAME /* Location */
DO:
  DEF VAR LC_ADDRESS AS CHAR NO-UNDO.
  ASSIGN ADDRESS.Adr_Line1 
         ADDRESS.Adr_Line2 
         ADDRESS.Adr_Line3
         LC_Address = ADDRESS.Adr_Line1 + chr(13) + chr(10) +
                      ADDRESS.Adr_Line2 + chr(13) + chr(10) +
                      ADDRESS.Adr_Line3.
  {incl\fldhelp.i "help\Location.w(False, LC_Address, INPUT-OUTPUT LC_RETURN)"}
  IF LC_RETURN <> "" 
  THEN ASSIGN LC_Location:SCREEN-VALUE = ENTRY(2, LC_RETURN).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ADDRESS.Loc_Code MAIN-WIN
ON LEAVE OF ADDRESS.Loc_Code IN FRAME MAIN-FRAME /* Location */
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
   IF AVAILABLE ADDRESS THEN DO:
      DISABLE {&LIST-2} WITH FRAME MAIN-FRAME.
      ASSIGN Bn_Flag-Contact:VISIBLE = yes.
   END.
   Btn-RECT:VISIBLE = no.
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
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      IF ADDRESS.Loc_Code = "" THEN
         ASSIGN LC_LOCATION:SCREEN-VALUE = "( Unknown )".
      ELSE DO:
         RUN lib\GetLoc.p (ADDRESS.Loc_Code, no, OUTPUT LC_WORK).
         IF RETURN-VALUE = "ERROR"
         THEN ASSIGN LC_LOCATION:SCREEN-VALUE = "*** Error ***".
         ELSE ASSIGN LC_LOCATION:SCREEN-VALUE = LC_WORK.
      END.
      ASSIGN LI_CoAdrNo:VISIBLE      = no
             ADDRESS.CoPIN:VISIBLE   = (ADDRESS.Adr_Type = "B") AND NOT LL_Moral
             ADDRESS.CoName:VISIBLE  = (ADDRESS.Adr_Type = "B") AND NOT LL_Moral
             ADDRESS.IsOwner:VISIBLE = (ADDRESS.Adr_Type = "R")
             LL_Contact              = (IF PERSONS.Col_Adr = ADDRESS.Adr_Seq
                                           THEN yes ELSE no)
             LL_Contact:SCREEN-VALUE = (IF LL_Contact THEN "yes" ELSE "no")
             Bn_Flag-Contact:SENSITIVE = NOT LL_Contact.
      DISPLAY ADDRESS.CoPIN   WHEN (ADDRESS.Adr_Type = "B") AND NOT LL_Moral
              ADDRESS.CoName  WHEN (ADDRESS.Adr_Type = "B") AND NOT LL_Moral
              ADDRESS.IsOwner WHEN (ADDRESS.Adr_Type = "R")
              LL_Contact
         WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

FIND PERSONS WHERE RECID(PERSONS) = ENTITY-RECID NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN DO:
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.
ASSIGN LI_PIN   = PERSONS.PIN
       LC_Temporary = (IF LI_PIN < 0 THEN "(Temporary)" ELSE "")
       LI_MPin  = LI_PIN
       LC_MNAME = {incl\FullName.i}
       LL_Moral = (INDEX("MF",PERSONS.Gender) = 0)
       LL_HELP  = Allow_Update.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
IF NOT VALID-HANDLE(WIN-HANDLE) THEN DO:
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN           = YES
         TITLE            = "Person's Addresses"
         COLUMN           = 1.57
         ROW              = 1.25
         HEIGHT           = 18.5
         WIDTH            = 108.20 /* 88.86 */
         MAX-HEIGHT       = 18.5
         MAX-WIDTH        = 108.20 /* 88.86 */
         VIRTUAL-HEIGHT   = 18.5
         VIRTUAL-WIDTH    = 108.20 /* 88.86 */
         RESIZE           = yes
         SCROLL-BARS      = yes
         STATUS-AREA      = no
         BGCOLOR          = ?
         FGCOLOR          = ?
         MESSAGE-AREA     = no
         THREE-D          = yes
         SENSITIVE        = yes.
   CURRENT-WINDOW = MAIN-WIN.
END.
ELSE
ASSIGN MAIN-WIN = WIN-HANDLE             /* DO NOT REMOVE */
       CURRENT-WINDOW:TITLE = "Person Addresses".
&ELSE
{incl\UIB_NOW.i}                         /* DO NOT REMOVE */
&ENDIF

{incl\TM-Main1.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLb1.i}                   /* TBLMAINT  Template Library #1        */

{root\Address.msc}                  /* Address SPECIAL Code */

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
  /* Hide all frames. */
  HIDE FRAME MAIN-FRAME.
  HIDE FRAME ORDER-FRAME.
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
  DISPLAY Li_MPIN ORDER-FILL LC_MName LC_Temporary LI_CoAdrNo LL_Contact 
          LC_Location 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE ADDRESS THEN 
    DISPLAY ADDRESS.Adr_Type ADDRESS.Adr_Seq ADDRESS.Adr_Line1 ADDRESS.Adr_Line2 
          ADDRESS.Adr_Line3 ADDRESS.Adr_Key ADDRESS.Loc_Code ADDRESS.Adr_Pobox 
          ADDRESS.Adr_Telex ADDRESS.Adr_Phone[1] ADDRESS.Adr_Phone[2] 
          ADDRESS.Adr_Phone[3] ADDRESS.Adr_Fax[1] ADDRESS.Adr_Fax[2] 
          ADDRESS.Adr_Fax[3] 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done MAIN-BRW 
         LL_Contact 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER RECT-3 
      WITH FRAME ORDER-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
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
  {incl\TM-IPUB1.i}
  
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

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

