&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-POLCOM FOR POLCOM.
DEFINE BUFFER B-POLSPCL FOR POLSPCL.
DEFINE TEMP-TABLE T-POLCOM NO-UNDO LIKE POLCOM.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
  File: INSUR\SUBSTANDARD.W
  Description: USED TO APPLY SUBSTANDARD ON PROPOSALS CREATED IN FRONT-OFFICE (BAS)
  Author: TERRY
  Created: 
------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

{incl\sysvar.i}
{incl\GetProg.i}

/* ******************** Parameters Definitions ************************ */
&SCOPED-DEFINE MENU_RUN     yes

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* ***************************  Definitions  ************************** */

&SCOPED-DEFINE MAIN-TABLE       POLCOM
/*&SCOPED-DEFINE MAIN-WHERE       WHERE POLCOM.Rec_Type = "0"*/

DEF VAR MAIN-REC                    AS RECID NO-UNDO.
DEF VAR PORT-REC                    AS RECID NO-UNDO.

DEF VAR LL_Subs                     AS LOG   NO-UNDO.
DEF VAR LD_Sum                      AS DEC   NO-UNDO.
DEF VAR LL_Work                     AS LOG   NO-UNDO.
DEF VAR LL_Work2                    AS LOG   NO-UNDO.
DEF VAR LC_Work                     AS CHAR  NO-UNDO.
DEF VAR LI_Work                     AS INT   NO-UNDO.
DEF VAR LC_Program                  AS CHAR  NO-UNDO.
DEF VAR LC_Temp                     AS CHAR  NO-UNDO.
DEF VAR LC_Temp2                    AS CHAR  NO-UNDO.
DEF VAR LC_Temp3                    AS CHAR  NO-UNDO.
DEF VAR LC_Codes                    AS CHAR  NO-UNDO.
DEF VAR LC_Descr                    AS CHAR  NO-UNDO.
DEF VAR LC_Decision                 AS CHAR  NO-UNDO.
DEF VAR LC_Condition                AS CHAR  NO-UNDO.
DEF VAR LC_Signature                AS CHAR  NO-UNDO.
DEF VAR LC_StatusCode               AS CHAR  NO-UNDO.
DEF VAR LC_Result                   AS CHAR  NO-UNDO.
DEF VAR LL_Answered                 AS LOG   NO-UNDO.
DEF VAR i                           AS INT   NO-UNDO.
DEF VAR LC_PRODUCTS                 AS CHAR  NO-UNDO.
DEF VAR LC_PROD_CODES               AS CHAR  NO-UNDO.
DEF VAR LI_PIN                      AS INT   NO-UNDO.
DEF VAR LC_Msg                      AS CHAR  NO-UNDO.

DEF NEW SHARED VAR LL_CanEdit        AS LOG  NO-UNDO.
DEF NEW SHARED VAR LL_1UWMember      AS LOG  NO-UNDO.
DEF NEW SHARED VAR LL_2UWMember      AS LOG  NO-UNDO.
DEF NEW SHARED VAR LL_3UWMember      AS LOG  NO-UNDO.
DEF NEW SHARED VAR LI_UWLevel        AS INT  NO-UNDO.
DEF NEW SHARED VAR lMainFleet        AS LOG  NO-UNDO.
DEF NEW SHARED VAR lFleetMbr         AS LOG  NO-UNDO.
DEF NEW SHARED VAR cFleetMain        AS CHAR NO-UNDO.
DEF NEW SHARED VAR cFleetStr         AS CHAR NO-UNDO.
DEF NEW SHARED VAR iFleetStrNo       AS INT  NO-UNDO.
DEF NEW SHARED VAR cFleetPaySchedule AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES POLCOM POLSPCL T-POLCOM CURRENCY PRODUCT

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW POLCOM.Product ~
TRIM(String(POLCOM.Proposal,">>>>>>>>>")) POLCOM.AgencyNo 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH POLCOM ~
      WHERE POLCOM.Rec_Type = "0" ~
AND INDEX("CRX", POLCOM.Status_Code) = 0 NO-LOCK, ~
      EACH POLSPCL OF POLCOM ~
      WHERE POLSPCL.RecType = "UW" ~
AND CAN-DO(LC_StatusCode,ENTRY(2,POLSPCL.Details,"#")) NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH POLCOM ~
      WHERE POLCOM.Rec_Type = "0" ~
AND INDEX("CRX", POLCOM.Status_Code) = 0 NO-LOCK, ~
      EACH POLSPCL OF POLCOM ~
      WHERE POLSPCL.RecType = "UW" ~
AND CAN-DO(LC_StatusCode,ENTRY(2,POLSPCL.Details,"#")) NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW POLCOM POLSPCL
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW POLCOM
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW POLSPCL


/* Definitions for BROWSE PORT-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-PORT-BRW T-POLCOM.Product ~
(IF (T-POLCOM.Rec_Type = "0" and T-POLCOM.Policy_Seq = 0) THEN (0) ELSE  (T-POLCOM.Policy_No)) ~
CURRENCY.Cur_Short ~
(IF (T-POLCOM.Rec_Type = "0")  THEN (IF T-POLCOM.PIN = 1 THEN "Prototype" ELSE TRIM(String(T-POLCOM.Proposal,">>>>>>>>>"))) ELSE (IF PRODUCT.Open_Cover THEN (IF T-POLCOM.Policy_Seq = 0 then "" else ("End/" + TRIM(String(T-POLCOM.Endors_No,">>>>>>>>>"))))  ELSE (IF Substr(String(T-POLCOM.Policy_Seq,"9999"),3,2) = "00" THEN (IF Substr(String(T-POLCOM.Policy_Seq,"9999"),1,2) = "00" THEN "" ELSE "Ren/") ELSE "End/ " ) + TRIM(String(T-POLCOM.Endors_No,">>>>>>>>>")))) ~
T-POLCOM.Inception 
&Scoped-define ENABLED-FIELDS-IN-QUERY-PORT-BRW 
&Scoped-define QUERY-STRING-PORT-BRW FOR EACH T-POLCOM NO-LOCK, ~
      EACH CURRENCY OF T-POLCOM NO-LOCK, ~
      EACH PRODUCT OF T-POLCOM NO-LOCK
&Scoped-define OPEN-QUERY-PORT-BRW OPEN QUERY PORT-BRW FOR EACH T-POLCOM NO-LOCK, ~
      EACH CURRENCY OF T-POLCOM NO-LOCK, ~
      EACH PRODUCT OF T-POLCOM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-PORT-BRW T-POLCOM CURRENCY PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-PORT-BRW T-POLCOM
&Scoped-define SECOND-TABLE-IN-QUERY-PORT-BRW CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-PORT-BRW PRODUCT


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Done LC_ProdCode CB_Product ~
MAIN-BRW B_Lock RS_Status LC_Message B_Portfolio PORT-BRW LC_Info 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Inception POLCOM.Agt_Code ~
POLCOM.Expiry POLCOM.Status_Date POLCOM.PIN POLCOM.PolicyName POLCOM.InsPIN 
&Scoped-define DISPLAYED-TABLES POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS LC_ProdCode CB_Product RS_Status ~
LC_Message LC_Info txtLock LC_Agent LC_Status LC_Underwriter LC_InsuredName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 MAIN-FRAME POLCOM.Inception POLCOM.Expiry ~
POLCOM.Status_Date 
&Scoped-define List-3 Btn_SPCL Btn_UWReq 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_SPCL  NO-FOCUS
     LABEL "&Attachements":L 
     SIZE 15.4 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_UWReq  NO-FOCUS
     LABEL "&U/w Req.":L 
     SIZE 14.2 BY 1.14
     FONT 4.

DEFINE BUTTON B_Decision 
     LABEL "&Decision":L 
     SIZE 14.2 BY 1.14
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Exit":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Lock 
     IMAGE-UP FILE "icons/lockit.bmp":U
     LABEL "":L 
     SIZE 11.6 BY 1.81
     FONT 4.

DEFINE BUTTON B_Notes 
     LABEL "View &Notes":L 
     SIZE 14.2 BY 1.14
     FONT 4.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Portfolio 
     LABEL "Show &Portfolio":L 
     SIZE 15.4 BY 1.67
     FONT 4.

DEFINE BUTTON B_Sub 
     LABEL "&Substandard":L 
     SIZE 14.2 BY 1.14
     FONT 4.

DEFINE VARIABLE CB_Product AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS COMBO-BOX SORT INNER-LINES 27
     DROP-DOWN-LIST
     SIZE 54 BY 1 TOOLTIP "Select Product"
     FGCOLOR 9 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_Info AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 74.6 BY 4.14 TOOLTIP "Infomation About Selected Policy"
     BGCOLOR 15 FGCOLOR 4 FONT 4.

DEFINE VARIABLE LC_Message AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 84.8 BY 2.52 TOOLTIP "Special Underwriting Reason"
     BGCOLOR 15 FGCOLOR 4 FONT 4.

DEFINE VARIABLE LC_Agent AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 31 BY .62 TOOLTIP "Agent"
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 41.2 BY .62 TOOLTIP "Underwriter"
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProdCode AS CHARACTER FORMAT "X(3)":U 
     VIEW-AS FILL-IN 
     SIZE 10 BY 1
     FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U 
     LABEL "Status" 
      VIEW-AS TEXT 
     SIZE 31 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Underwriter AS CHARACTER FORMAT " X(256)":U 
     LABEL "u/wr" 
      VIEW-AS TEXT 
     SIZE 31 BY .62 TOOLTIP "Underwriter"
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE txtLock AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 20.6 BY .57
     FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE RS_Status AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Need Decision", 1,
"All Proposals", 2
     SIZE 21.8 BY 2.05 NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 122.4 BY 1.86.

DEFINE RECTANGLE TOOLBAR-RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 85.2 BY 2.43.

DEFINE RECTANGLE TOOLBAR-RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 85.2 BY 3.33.

DEFINE RECTANGLE TOOLBAR-RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 85.4 BY 2.57.

DEFINE RECTANGLE TOOLBAR-RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 122.2 BY 1.86.

DEFINE RECTANGLE TOOLBAR-RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 85.4 BY 2.76.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      POLCOM, 
      POLSPCL SCROLLING.

DEFINE QUERY PORT-BRW FOR 
      T-POLCOM, 
      CURRENCY, 
      PRODUCT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      POLCOM.Product COLUMN-LABEL " Prod." FORMAT "X(3)":U WIDTH 6.8
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 COLUMN-FONT 4
      TRIM(String(POLCOM.Proposal,">>>>>>>>>")) COLUMN-LABEL "Proposal#" FORMAT "X(16)":U
            COLUMN-FONT 4
      POLCOM.AgencyNo COLUMN-LABEL "Agc" FORMAT "999":U WIDTH 6.8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 35.4 BY 14.71
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .62.

DEFINE BROWSE PORT-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PORT-BRW MAIN-WIN _STRUCTURED
  QUERY PORT-BRW NO-LOCK DISPLAY
      T-POLCOM.Product COLUMN-LABEL "Prod." FORMAT "X(3)":U
      (IF (T-POLCOM.Rec_Type = "0" and T-POLCOM.Policy_Seq = 0) THEN (0) ELSE  (T-POLCOM.Policy_No)) COLUMN-LABEL "Policy" FORMAT ">>>>>>>>":U
            COLUMN-FGCOLOR 4
      CURRENCY.Cur_Short COLUMN-LABEL " C/y" FORMAT "X(6)":U WIDTH 4.2
      (IF (T-POLCOM.Rec_Type = "0") 
THEN (IF T-POLCOM.PIN = 1 THEN "Prototype" ELSE TRIM(String(T-POLCOM.Proposal,">>>>>>>>>")))
ELSE (IF PRODUCT.Open_Cover THEN (IF T-POLCOM.Policy_Seq = 0 then "" else ("End/" + TRIM(String(T-POLCOM.Endors_No,">>>>>>>>>"))))  ELSE
(IF Substr(String(T-POLCOM.Policy_Seq,"9999"),3,2) = "00" THEN (IF Substr(String(T-POLCOM.Policy_Seq,"9999"),1,2) = "00" THEN "" ELSE "Ren/") ELSE "End/ " ) +
TRIM(String(T-POLCOM.Endors_No,">>>>>>>>>")))) COLUMN-LABEL "Proposal" FORMAT "x(20)":U
            WIDTH 10.6 COLUMN-FGCOLOR 4
      T-POLCOM.Inception FORMAT "99/99/9999":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 48.2 BY 4.81
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .57.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Btn_SPCL AT ROW 6.05 COL 92.2 HELP
          "Policy Attached Documents"
     Btn_UWReq AT ROW 6.05 COL 76.6 HELP
          "U/writing Requirements"
     B_Open AT ROW 1.62 COL 3 HELP
          "View Selected Record"
     B_Done AT ROW 1.62 COL 117 HELP
          "Exit this Process"
     LC_ProdCode AT ROW 3.91 COL 12.4 COLON-ALIGNED HELP
          "Enter Product Code (Leave Empty for All)" NO-LABEL DEBLANK  AUTO-RETURN 
     CB_Product AT ROW 3.91 COL 24.2 COLON-ALIGNED HELP
          "Select Product you want to Display" NO-LABEL
     MAIN-BRW AT ROW 5.57 COL 2.6 HELP
          "Proposals"
     B_Lock AT ROW 5.76 COL 43.4 HELP
          "View U/writing Notes"
     B_Sub AT ROW 6.05 COL 60.4 HELP
          "Apply/Remove Substandard"
     B_Decision AT ROW 6.05 COL 108.4 HELP
          "Take a Decision"
     RS_Status AT ROW 9 COL 53 NO-LABEL
     B_Notes AT ROW 9.24 COL 108.4 HELP
          "View U/writing Notes"
     LC_Message AT ROW 15 COL 39.2 HELP
          "Special Underwriting Reason" NO-LABEL
     B_Portfolio AT ROW 18.24 COL 107.2 HELP
          "Apply/Remove Substandard"
     PORT-BRW AT ROW 20.81 COL 2.2 HELP
          "Policies / Proposals"
     LC_Info AT ROW 21.48 COL 51 HELP
          "Special Underwriting Reason" NO-LABEL
     txtLock AT ROW 7.52 COL 38.6 COLON-ALIGNED NO-LABEL
     POLCOM.Inception AT ROW 11.81 COL 105.2 COLON-ALIGNED
          LABEL "From"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Inception Date"
          BGCOLOR 14 FGCOLOR 1 
     POLCOM.Agt_Code AT ROW 11.86 COL 46.8 COLON-ALIGNED
          LABEL "Agent"
           VIEW-AS TEXT 
          SIZE 8.2 BY .62 TOOLTIP "Underwriter"
          BGCOLOR 7 FGCOLOR 11 FONT 4
     LC_Agent AT ROW 11.86 COL 55.4 COLON-ALIGNED NO-LABEL
     POLCOM.Expiry AT ROW 12.67 COL 105.2 COLON-ALIGNED
          LABEL "To"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Expiry Date"
          BGCOLOR 14 FGCOLOR 1 
     LC_Status AT ROW 12.71 COL 55.4 COLON-ALIGNED
     LC_Underwriter AT ROW 13.57 COL 55.4 COLON-ALIGNED
     POLCOM.Status_Date AT ROW 13.57 COL 105.2 COLON-ALIGNED
          LABEL "Last Updated"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 15 FGCOLOR 12 
     POLCOM.PIN AT ROW 18.33 COL 51.4 COLON-ALIGNED DEBLANK 
          LABEL "Policy Holder"
           VIEW-AS TEXT 
          SIZE 11.8 BY .62
          BGCOLOR 7 FGCOLOR 11 
     POLCOM.PolicyName AT ROW 18.33 COL 63.4 COLON-ALIGNED NO-LABEL
           VIEW-AS TEXT 
          SIZE 41.2 BY .62
          BGCOLOR 7 FGCOLOR 11 
     POLCOM.InsPIN AT ROW 19.29 COL 51.4 COLON-ALIGNED
          LABEL "Insured"
           VIEW-AS TEXT 
          SIZE 12 BY .62
          BGCOLOR 7 FGCOLOR 11 
     LC_InsuredName AT ROW 19.29 COL 63.6 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT-4 AT ROW 8.57 COL 38.8
     TOOLBAR-RECT-3 AT ROW 11.48 COL 38.8
     TOOLBAR-RECT-2 AT ROW 17.86 COL 39.2
     TOOLBAR-RECT AT ROW 1.33 COL 2.4
     TOOLBAR-RECT-5 AT ROW 3.43 COL 2.4
     TOOLBAR-RECT-6 AT ROW 5.52 COL 39.2
     "  Show Status:" VIEW-AS TEXT
          SIZE 15.2 BY .62 AT ROW 8.33 COL 39.8
     "Product" VIEW-AS TEXT
          SIZE 9.2 BY .95 AT ROW 3.95 COL 4.4
          FONT 8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125.2 BY 25.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     "Substandard:" VIEW-AS TEXT
          SIZE 14.2 BY .62 AT ROW 20.76 COL 51.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125.2 BY 25.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Temp-Tables and Buffers:
      TABLE: B-POLCOM B "?" NO-UNDO ims POLCOM
      TABLE: B-POLSPCL B "?" NO-UNDO ims POLSPCL
      TABLE: T-POLCOM T "?" NO-UNDO ims POLCOM
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Substandard"
         HEIGHT             = 24.95
         WIDTH              = 125.4
         MAX-HEIGHT         = 34.33
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 34.33
         VIRTUAL-WIDTH      = 204.8
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
   NOT-VISIBLE 1                                                        */
/* BROWSE-TAB MAIN-BRW CB_Product MAIN-FRAME */
/* BROWSE-TAB PORT-BRW B_Portfolio MAIN-FRAME */
/* SETTINGS FOR FILL-IN POLCOM.Agt_Code IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR BUTTON Btn_SPCL IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR BUTTON Btn_UWReq IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR BUTTON B_Decision IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Notes IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Sub IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.InsPIN IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN LC_Agent IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Info:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Message:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Underwriter IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.PIN IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
ASSIGN 
       PORT-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Status_Date IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT-3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT-4 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT-5 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT-6 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN txtLock IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.POLCOM,ims.POLSPCL OF ims.POLCOM"
     _Options          = "NO-LOCK"
     _Where[1]         = "POLCOM.Rec_Type = ""0""
AND INDEX(""CRX"", POLCOM.Status_Code) = 0"
     _Where[2]         = "POLSPCL.RecType = ""UW""
AND CAN-DO(LC_StatusCode,ENTRY(2,POLSPCL.Details,""#""))"
     _FldNameList[1]   > ims.POLCOM.Product
"POLCOM.Product" " Prod." ? "character" 15 4 4 ? ? ? no ? no no "6.8" yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"TRIM(String(POLCOM.Proposal,"">>>>>>>>>""))" "Proposal#" "X(16)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.POLCOM.AgencyNo
"POLCOM.AgencyNo" "Agc" ? "integer" ? ? ? ? ? ? no ? no no "6.8" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PORT-BRW
/* Query rebuild information for BROWSE PORT-BRW
     _TblList          = "Temp-Tables.T-POLCOM,ims.CURRENCY OF Temp-Tables.T-POLCOM,ims.PRODUCT OF Temp-Tables.T-POLCOM"
     _Options          = "NO-LOCK"
     _TblOptList       = ",,"
     _FldNameList[1]   > Temp-Tables.T-POLCOM.Product
"T-POLCOM.Product" "Prod." ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(IF (T-POLCOM.Rec_Type = ""0"" and T-POLCOM.Policy_Seq = 0) THEN (0) ELSE  (T-POLCOM.Policy_No))" "Policy" ">>>>>>>>" ? ? 4 ? ? ? ? no "Policy No." no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C/y" "X(6)" "character" ? ? ? ? ? ? no ? no no "4.2" yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(IF (T-POLCOM.Rec_Type = ""0"") 
THEN (IF T-POLCOM.PIN = 1 THEN ""Prototype"" ELSE TRIM(String(T-POLCOM.Proposal,"">>>>>>>>>"")))
ELSE (IF PRODUCT.Open_Cover THEN (IF T-POLCOM.Policy_Seq = 0 then """" else (""End/"" + TRIM(String(T-POLCOM.Endors_No,"">>>>>>>>>""))))  ELSE
(IF Substr(String(T-POLCOM.Policy_Seq,""9999""),3,2) = ""00"" THEN (IF Substr(String(T-POLCOM.Policy_Seq,""9999""),1,2) = ""00"" THEN """" ELSE ""Ren/"") ELSE ""End/ "" ) +
TRIM(String(T-POLCOM.Endors_No,"">>>>>>>>>""))))" "Proposal" "x(20)" ? ? 4 ? ? ? ? no "Proposal / Endorsement No." no no "10.6" yes no no "U" "" ""
     _FldNameList[5]   = Temp-Tables.T-POLCOM.Inception
     _Query            is NOT OPENED
*/  /* BROWSE PORT-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON END-ERROR OF MAIN-WIN /* Substandard */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Substandard */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_SPCL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_SPCL MAIN-WIN
ON CHOOSE OF Btn_SPCL IN FRAME MAIN-FRAME /* Attachements */
DO:
    ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
    RUN attached.
    APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_UWReq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_UWReq MAIN-WIN
ON CHOOSE OF Btn_UWReq IN FRAME MAIN-FRAME /* U/w Req. */
DO:
    ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
    RUN UWReq.
    APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Decision
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Decision MAIN-WIN
ON CHOOSE OF B_Decision IN FRAME MAIN-FRAME /* Decision */
DO:
    ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
    RUN Decision.
    APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Exit */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Lock
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Lock MAIN-WIN
ON CHOOSE OF B_Lock IN FRAME MAIN-FRAME
DO:
  
  IF AVAILABLE {&MAIN-TABLE} THEN DO: 
       LL_Answered = NO.
       FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                      AND POLSPCL.RecType   = "UW"   
                      AND POLSPCL.RecNo     = 1 EXCLUSIVE-LOCK NO-ERROR.
       IF AVAIL POLSPCL THEN DO:
           IF ENTRY(5,POLSPCL.Details,"#") = "U" THEN DO:
               ASSIGN LL_Answered = YES.
               IF ENTRY(1,POLCOM.UWReq) <> "" THEN DO:
                   ASSIGN LC_Work = ENTRY(2,POLCOM.UWReq).
                   DO i = 1 TO LENGTH(LC_Work):
                       IF SUBSTR(LC_Work,i,1) = "N" THEN DO: 
                            LL_Answered = NO.
                            LEAVE.
                       END.
                   END.
               END.
               
               ASSIGN TxtLock:SCREEN-VALUE         = "Proposal is Locked"
                      B_Lock:TOOLTIP               = "Press to Unlock Proposal"
                      ENTRY(5,POLSPCL.Details,"#") = "L"
                      B_Sub:SENSITIVE              = YES
                      B_Decision:SENSITIVE         = YES /*(LL_Answered = YES)*/
                      Btn_UWReq:SENSITIVE          = (ENTRY(1,POLCOM.UWReq) <> "")
                      Btn_SPCL:SENSITIVE           = YES
                      LC_Msg = "- " + STRING(TODAY,"99/99/9999") + " @ " + STRING(TIME,"HH:MM:SS") +
                               " User: " + TRIM(STRING(GI_UserNo)) + "-" + GC_UserID + ": Proposal Was LOCKED.".
           END.
           ELSE DO:
               ASSIGN TxtLock:SCREEN-VALUE         = "Proposal is Unlocked"
                      B_Lock:TOOLTIP               = "Press to Lock Proposal for Editing"
                      ENTRY(5,POLSPCL.Details,"#") = "U"
                      B_Sub:SENSITIVE              = NO
                      B_Decision:SENSITIVE         = NO
                      Btn_UWReq:SENSITIVE          = NO
                      Btn_SPCL:SENSITIVE           = NO
                      LC_Msg = "- " + STRING(TODAY,"99/99/9999") + " @ " + STRING(TIME,"HH:MM:SS") +
                               " User: " + TRIM(STRING(GI_UserNo)) + "-" + GC_UserID + ": Proposal Was UNLOCKED." .
                    
           END.
       
       END.
       
       RUN util\PolicyLog.p (POLCOM.Pol_SerNo, LC_Msg).
       /*RUN DBSysLog IN DQ-LIB1 ("U/W", "ApplicationUnderwriting", 61, LC_Msg).*/
       
       FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                      AND POLSPCL.RecType   = "UW"   
                      AND POLSPCL.RecNo     = 1 NO-LOCK NO-ERROR.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Notes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Notes MAIN-WIN
ON CHOOSE OF B_Notes IN FRAME MAIN-FRAME /* View Notes */
DO:
  RUN UTIL\ViewEdit.w ("Acceptance Condition(s)","",ENTRY(4,POLSPCL.DETAILS,"#")).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open MAIN-WIN
ON CHOOSE OF B_Open IN FRAME MAIN-FRAME /* View */
DO:
    RUN SubjectAssured("View").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Portfolio
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Portfolio MAIN-WIN
ON CHOOSE OF B_Portfolio IN FRAME MAIN-FRAME /* Show Portfolio */
DO:
  
  IF MAIN-WIN:HEIGHT = 25 THEN ASSIGN MAIN-WIN:HEIGHT   = 19.5
                                      B_Portfolio:LABEL = "Show Portfolio".
                          ELSE ASSIGN MAIN-WIN:HEIGHT   = 25
                                      B_Portfolio:LABEL = "Hide Portfolio".
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Sub
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Sub MAIN-WIN
ON CHOOSE OF B_Sub IN FRAME MAIN-FRAME /* Substandard */
DO:
  IF PRODUCT.ALProduct THEN RUN SubjectAssured("Edit").
                       ELSE RUN SubjectAssured("Subs").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Product MAIN-WIN
ON VALUE-CHANGED OF CB_Product IN FRAME MAIN-FRAME
DO:
   RUN OnProductChange.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_ProdCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ProdCode MAIN-WIN
ON HELP OF LC_ProdCode IN FRAME MAIN-FRAME
DO:
  &SCOPED-DEFINE DISPLAY-MSG   no
  {incl\FldHelp.i "help\PRODUCT.w(False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DISPLAY-MSG
  
  RUN CheckProduct.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ProdCode MAIN-WIN
ON LEAVE OF LC_ProdCode IN FRAME MAIN-FRAME
DO:
   RUN OnLeaveOfProduct.
   RUN CheckProduct.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RUN OnPolicyChange.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PORT-BRW
&Scoped-define SELF-NAME PORT-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PORT-BRW MAIN-WIN
ON ENTRY OF PORT-BRW IN FRAME MAIN-FRAME
DO:
   APPLY "VALUE-CHANGED" TO PORT-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PORT-BRW MAIN-WIN
ON VALUE-CHANGED OF PORT-BRW IN FRAME MAIN-FRAME
DO:
  RUN GetInfo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RS_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RS_Status MAIN-WIN
ON VALUE-CHANGED OF RS_Status IN FRAME MAIN-FRAME
DO:
  RUN ShowStatus.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  ASSIGN MAIN-WIN:HEIGHT   = 19.5.
  RUN enable_UI.
  RUN SetFrame.
  /*RUN GetVariables.*/
  FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".

  /**************/
  ASSIGN LC_PRODUCTS   = ",All Products"
         LC_PROD_CODES = ",All".

  FOR EACH PRODUCT WHERE LOOKUP("BAS",PRODUCT.ProductScope) > 0 NO-LOCK
        BY PRODUCT.Prod_Desc
        BY PRODUCT.Prod_Scod:
      ASSIGN LC_Products   = LC_Products   + "," + REPLACE(PRODUCT.Prod_Desc,","," ") +
                                  (IF PRODUCT.Prod_Scod <> "N" 
                                      THEN " [" + PRODUCT.Prod_Scod + "]"
                                      ELSE "") 
             LC_PROD_CODES = LC_PROD_CODES + "," + PRODUCT.Product.
  END.

  ASSIGN LC_Products   = SUBSTR(LC_Products,2)
         LC_PROD_CODES = SUBSTR(LC_PROD_CODES,2)
         CB_Product    = ""
         CB_Product:LIST-ITEMS    = LC_Products
         CB_Product:SCREEN-VALUE  = "All Products"
         LC_ProdCode:SCREEN-VALUE = "All".

  /************/

  IF NOT THIS-PROCEDURE:PERSISTENT THEN
    WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    &IF "{&MENU_RUN}" = "yes" &THEN
        RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
    &ENDIF
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Attached MAIN-WIN 
PROCEDURE Attached :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
LC_Program = "insur\PolSpcl.w".

FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN DO:
   MESSAGE "Could Not Find P/Holder Record!"
      VIEW-AS ALERT-BOX ERROR.
   RETURN NO-APPLY.
END.

FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN DO:
   MESSAGE "Could Not Find Product Record!"
      VIEW-AS ALERT-BOX ERROR.
   RETURN NO-APPLY.
END.

{insur\seekprodstr.i}
IF NOT AVAILABLE PRODSTR THEN DO:
   MESSAGE "Could Not Find Product Strategy Record!"
      VIEW-AS ALERT-BOX ERROR.
   RETURN NO-APPLY.
END.

attach-TRN:
DO TRANSACTION 
   ON ERROR  UNDO attach-TRN, LEAVE attach-TRN
   ON ENDKEY UNDO attach-TRN, LEAVE attach-TRN
   ON STOP   UNDO attach-TRN, LEAVE attach-TRN
   ON QUIT   UNDO attach-TRN, LEAVE attach-TRN:

        FIND POLCOM WHERE RECID(POLCOM) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE POLCOM THEN DO:
            MESSAGE "Policy Record is Currently Locked by Another User" SKIP
                 "Please, Try Sometimes Later" SKIP(1)
                 VIEW-AS ALERT-BOX INFORMATION.  
            FIND POLCOM WHERE RECID(POLCOM) = MAIN-REC NO-LOCK NO-ERROR.
            RETURN "ERROR".
        END.

        RUN VALUE(LC_Program) (BUFFER POLCOM,  BUFFER PERSONS,
                               BUFFER PRODUCT, BUFFER PRODSTR,
                               "Edit", MAIN-WIN).
        ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
  
        LC_Msg = "- " + STRING(TODAY,"99/99/9999") + " @ " + STRING(TIME,"HH:MM:SS") +
                 " User: " + TRIM(STRING(GI_UserNo)) + "-" + GC_UserID + ": Attachements were VIEWED/EDITED." .

        RUN util\PolicyLog.p (POLCOM.Pol_SerNo, LC_Msg).
        /*RUN DBSysLog IN DQ-LIB1 ("U/W", "ApplicationUnderwriting", 61, LC_Msg).*/

        RUN OnPolicyChange.
        RUN ShowStatus.

END. /* END OF attach-TRN */
FIND POLCOM WHERE RECID(POLCOM) = MAIN-REC NO-LOCK NO-ERROR.
    
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckProduct MAIN-WIN 
PROCEDURE CheckProduct :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FIND PRODUCT WHERE PRODUCT.PRODUCT = LC_prodcode NO-LOCK NO-ERROR.
IF AVAIL PRODUCT THEN DO:
  IF LOOKUP("BAS",PRODUCT.ProductScope) = 0 THEN DO:
      MESSAGE "Not a BancAssurance Product!" VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
  END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Decision MAIN-WIN 
PROCEDURE Decision :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
RUN GetSubstandard (POLCOM.PRODUCT, POLCOM.POL_SERNO, OUTPUT LC_Temp2).

ASSIGN LC_temp3 = "".
IF CAN-FIND(FIRST POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                            AND POLSPCL.RecType   = "3" NO-LOCK) THEN LC_temp3 = "With Exclusion".
ASSIGN LL_Work      = YES
       LL_Work2     = YES
       LC_Codes     = (IF LL_Answered = YES THEN "A," ELSE "") + "R,C"
       LC_Temp      = (IF LL_Subs THEN "With Substandard " ELSE "")
       LC_Temp      = LC_temp + (IF LC_temp3 <> "" THEN (IF LC_Temp <> "" THEN "/ " ELSE "") +  LC_temp3 + " " ELSE "")
       LC_Temp      = (IF LC_temp <> "" THEN LC_temp ELSE "as is")
       LC_Descr     = (IF LL_Answered = YES THEN "Accept " + LC_Temp + "," ELSE "") + "Decline,Return to Front Office " 
       LC_Work      = LC_Descr + "|" + LC_Codes
       LC_Decision  = ""
       LC_Condition = ""
       LC_Program   = (IF PRODUCT.ALProduct THEN "insur\prod\ALP-chkdiff.p"
                                            ELSE "insur\prod\" + PRODUCT.TemplateCode + "-chkdiff.p")

       LC_Program   = GetProgram(LC_Program, GL_Develop).

RUN util\InpCombo.w ("Decision",
                    "Please Complete Data Below",
                    LC_Work,
                    "Please, Take a Decision Concerning this Proposal.",
                    INPUT-OUTPUT LC_Decision,
                    INPUT-OUTPUT LL_Work).
IF LL_Work THEN RETURN NO-APPLY.  /* CANCEL was Pressed */

IF LC_Decision = "C" THEN DO:
    RUN util\InpEdit.w ("Acceptance Condition(s)",
                        "Please, Enter a brief description of the Condition(s) needed to Accept this case.",
                        INPUT-OUTPUT LC_Condition,
                        INPUT-OUTPUT LL_Work2).
    IF LL_Work2 THEN RETURN "ERROR".  
    IF LC_Condition = "" THEN DO:       
        MESSAGE "You must State the Condition(s)!" SKIP(1)
                "Decision was Not Saved"
             VIEW-AS ALERT-BOX ERROR.
        RETURN "ERROR".
    END.
END.


DECISION-TRN:
DO TRANSACTION 
   ON ERROR  UNDO DECISION-TRN, LEAVE DECISION-TRN
   ON ENDKEY UNDO DECISION-TRN, LEAVE DECISION-TRN
   ON STOP   UNDO DECISION-TRN, LEAVE DECISION-TRN
   ON QUIT   UNDO DECISION-TRN, LEAVE DECISION-TRN:
        RUN VALUE(LC_Program)(POLCOM.Pol_SerNo, "", "crt,UW", "compare", OUTPUT LC_Result).
        
        FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                       AND POLSPCL.RecType   = "UW"   /* Refer to Insurance Company */
                       AND POLSPCL.RecNo     = 1 EXCLUSIVE-LOCK NO-ERROR.
        IF AVAILABLE POLSPCL THEN DO:
            ASSIGN ENTRY(2,POLSPCL.Details,"#")  = LC_Decision
                   ENTRY(4,POLSPCL.DETAILS,"#")  = LC_Condition
                   ENTRY(5,POLSPCL.DETAILS,"#")  = "U".
            FIND CURRENT POLSPCL NO-LOCK NO-ERROR.
        END.
        ELSE DO:
            MESSAGE "Polspcl N/A".
            RETURN "Error".
        END.

        LC_Msg = "- " + STRING(TODAY,"99/99/9999") + " @ " + STRING(TIME,"HH:MM:SS") +
                 " User: " + TRIM(STRING(GI_UserNo))  + "-" + GC_UserID + ": DECISION is " + ENTRY(LOOKUP(LC_Decision,LC_Codes),LC_Descr).

        /*****/
         IF LC_Decision = "R" THEN RUN UpdateError("Proposal was Declined by " + GC_CoDir ).
         IF LC_Decision = "C" THEN DO: 
             RUN UpdateError(LC_Condition).
             ASSIGN LC_Msg = LC_Msg + CHR(13) + "(Condition: " + TRIM(LC_Condition) + ")".
         END.
        /*****/

        RUN util\PolicyLog.p (POLCOM.Pol_SerNo, LC_Msg).
        /* RUN DBSysLog IN DQ-LIB1 ("U/W", "ApplicationUnderwriting", 61, LC_Msg).*/

        RUN OnPolicyChange.
        RUN ShowStatus.

END. /* END OF DECISION-TRN */
FIND POLCOM WHERE RECID(POLCOM) = MAIN-REC NO-LOCK NO-ERROR.
    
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
  DISPLAY LC_ProdCode CB_Product RS_Status LC_Message LC_Info txtLock LC_Agent 
          LC_Status LC_Underwriter LC_InsuredName 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Inception POLCOM.Agt_Code POLCOM.Expiry POLCOM.Status_Date 
          POLCOM.PIN POLCOM.PolicyName POLCOM.InsPIN 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Done LC_ProdCode CB_Product MAIN-BRW B_Lock RS_Status 
         LC_Message B_Portfolio PORT-BRW LC_Info 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fillportfolio MAIN-WIN 
PROCEDURE Fillportfolio :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_ProdList  AS CHAR NO-UNDO.
DEF VAR LC_ClassList AS CHAR NO-UNDO.
DEF VAR LC_UniqueProduct AS CHAR NO-UNDO.
DEF VAR LC_Category AS CHAR NO-UNDO.
DEF VAR LL_GroupAccumDone AS LOG NO-UNDO.
DEF VAR LC_ClassCode AS CHAR NO-UNDO.
DEF VAR LL_Group     AS LOG  NO-UNDO.
DEF VAR LD_Inception AS DATE NO-UNDO.
DEF VAR cBnfID AS CHAR NO-UNDO.
DEF VAR cBnfList AS CHAR NO-UNDO.
DEF VAR nBnf AS INT NO-UNDO.

DEF BUFFER B-PRODRI FOR PRODRI.
DEF BUFFER B-CODES FOR CODES.

FOR EACH T-POLCOM:
    DELETE T-POLCOM.
END.
ASSIGN LD_Inception = (IF POLCOM.Policy_Seq = 0
                          THEN POLCOM.Inception
                          ELSE POLCOM.EndInception)
       LL_Group    = no.
FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN RETURN "BAD-PRODUCT".
LC_Category = PRODUCT.Category.

FOR EACH B-POLCOM WHERE B-POLCOM.PIN = POLCOM.PIN
                    AND B-POLCOM.REC_TYPE = "0"
                    AND INDEX("CRX",B-POLCOM.STATUS_CODE) = 0 NO-LOCK:
    FIND T-POLCOM WHERE T-POLCOM.REC_TYPE  = B-POLCOM.REC_TYPE
                    AND T-POLCOM.PRODUCT   = B-POLCOM.PRODUCT
                    AND T-POLCOM.POLICY_NO = B-POLCOM.POLICY_NO  NO-LOCK NO-ERROR.
    IF NOT AVAILABLE T-POLCOM THEN DO:
        CREATE T-POLCOM.
        BUFFER-COPY B-POLCOM TO T-POLCOM.
    END.
END.

FOR EACH B-PRODRI WHERE B-PRODRI.Product = POLCOM.Product NO-LOCK:
    FIND CODES WHERE CODES.Tbl_Name = "_ACCUM"
                 AND CODES.Code = "_" + POLCOM.Product NO-LOCK NO-ERROR.
    IF AVAILABLE CODES THEN DO:
       ASSIGN LC_ProdList = "," + CODES.Arb_Full
              LC_UniqueProduct = CODES.Arb_Short.
    END.
    ELSE DO:
       LC_UniqueProduct = "".
       FIND FIRST CODES WHERE CODES.Tbl_Name = "_ACCUM"
                          AND LOOKUP(B-PRODRI.Class_Code,CODES.Arb_Full) > 0 NO-LOCK NO-ERROR.
       IF AVAILABLE CODES THEN
          ASSIGN LC_ClassList = CODES.Arb_Full.
       DO i = 1 TO NUM-ENTRIES(LC_ClassList):
          LC_ClassCode = ENTRY(i,LC_ClassList).
          FOR EACH PRODRI WHERE PRODRI.Class_Code = LC_ClassCode NO-LOCK,
              EACH PRODUCT OF PRODRI NO-LOCK:
              FIND B-CODES WHERE B-CODES.Tbl_Name = "_ACCUM"
                             AND B-CODES.CODE = "_" + PRODRI.Product NO-LOCK NO-ERROR.
              IF NOT AVAILABLE B-CODES THEN DO:
                 ASSIGN LC_ProdList = LC_ProdList + "," + PRODRI.Product
                        LL_Group = LL_Group OR PRODUCT.Group_Pol.
              END.
         END.
       END.
    END.
    IF LC_ProdList <> "" THEN LC_ProdList = SUBSTR(LC_ProdList,2).
    IF LL_Group          THEN LC_ProdList = "_GR," + LC_ProdList.
    IF LC_ProdList  = "" OR
       LC_ClassList BEGINS "OR" THEN RETURN "".

    INSURED-LOOP:
    FOR EACH INSURED WHERE INSURED.PIN = POLCOM.PIN 
                       AND LOOKUP(INSURED.Product, LC_ProdList) > 0 NO-LOCK:
        IF INSURED.Product = "_GR" THEN DO:
           IF NOT LL_GroupAccumDone THEN DO:
               /**********************/
               CASE LC_Category:
                    WHEN "L" THEN ASSIGN cBnfList = "10".
                    WHEN "H" THEN RETURN "".
                    OTHERWISE ASSIGN cBnfList = "20,16".
               END CASE.
               nBnf = NUM-ENTRIES(cBnfList).
               DO i = 1 TO nBnf:
                  cBnfID = ENTRY(i, cBnfList).
                  FOR EACH GRPMBR WHERE GRPMBR.PIN = POLCOM.PIN
                                    AND GRPMBR.RecType = "0" 
                                    AND GRPMBR.CANCELLED = NO NO-LOCK,
                      EACH GROUPS WHERE GROUPS.Grp_SerNo  = GRPMBR.Grp_SerNo 
                                    AND GROUPS.Grp_Status <> "P6" NO-LOCK,
                      EACH GRPPOL WHERE GRPPOL.Grp_Serial = GRPMBR.Grp_Serial 
                                    AND GRPPOL.Expiry > LD_Inception NO-LOCK,
                      EACH GRPMBSI WHERE GRPMBSI.Grp_SerNo = GROUPS.Grp_SerNo
                                     AND GRPMBSI.Grp_CertNo = GRPMBR.Grp_CertNo
                                     AND GRPMBSI.Dep_No = 0
                                     AND GRPMBSI.GCV_BnfID = cBnfID
                                     AND GRPMBSI.RecSeq = GRPMBR.RecSeq 
                                     AND GRPMBSI.BnfSI > 0 NO-LOCK:
                      FIND LAST GRPBNF WHERE GRPBNF.Grp_Serial = GRPPOL.Grp_Serial
                                          AND GRPBNF.PRODUCT    = "GRL" NO-LOCK NO-ERROR.
                      IF AVAILABLE GRPBNF THEN DO:
                         FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = GRPBNF.Pol_SerNo NO-LOCK NO-ERROR.
                         IF AVAILABLE B-POLCOM THEN DO:
                             FIND T-POLCOM WHERE T-POLCOM.REC_TYPE  = B-POLCOM.REC_TYPE
                                             AND T-POLCOM.PRODUCT   = B-POLCOM.PRODUCT
                                             AND T-POLCOM.POLICY_NO = B-POLCOM.POLICY_NO  NO-LOCK NO-ERROR.
                             IF NOT AVAILABLE T-POLCOM THEN DO:
                                 CREATE T-POLCOM.
                                 BUFFER-COPY B-POLCOM TO T-POLCOM.
                             END.
                         END.
                      END.
                  END.
               END.
              /********************************/
              LL_GroupAccumDone = YES.
           END.
        END.
        ELSE DO:
           IF INSURED.Product = POLCOM.PRODUCT AND
              INSURED.Policy_No = POLCOM.POL_SERNO THEN NEXT INSURED-LOOP.
           FIND B-POLCOM WHERE B-POLCOM.Rec_Type  = "1"
                           AND B-POLCOM.Product   = INSURED.Product
                           AND B-POLCOM.Policy_No = INSURED.Policy_No NO-LOCK NO-ERROR.
           IF NOT AVAILABLE B-POLCOM                THEN NEXT INSURED-LOOP.
           IF B-POLCOM.Pol_SerNo = POLCOM.Pol_SerNo THEN NEXT INSURED-LOOP.
           IF INDEX("IA",B-POLCOM.Status_Code) = 0  THEN NEXT INSURED-LOOP.
           IF B-POLCOM.Status_Code = "I" AND
              B-POLCOM.Expiry <= LD_Inception       THEN NEXT INSURED-LOOP.
           FIND T-POLCOM WHERE T-POLCOM.REC_TYPE  = B-POLCOM.REC_TYPE
                           AND T-POLCOM.PRODUCT   = B-POLCOM.PRODUCT
                           AND T-POLCOM.POLICY_NO = B-POLCOM.POLICY_NO  NO-LOCK NO-ERROR.
           IF NOT AVAILABLE T-POLCOM THEN DO:
               CREATE T-POLCOM.
               BUFFER-COPY B-POLCOM TO T-POLCOM.
           END.
        END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetInfo MAIN-WIN 
PROCEDURE GetInfo :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAIL T-POLCOM THEN DO:
        ASSIGN PORT-REC = RECID(T-POLCOM).
        RUN GetSubstandard (T-POLCOM.PRODUCT, T-POLCOM.POL_SERNO, OUTPUT LC_INFO).
        IF LC_Info = "" THEN LC_Info = " - No Substandard".
        ASSIGN LC_Info:SCREEN-VALUE = T-POLCOM.PRODUCT + "/" 
                                    + STRING(T-POLCOM.POLICY_NO)
                                    + CHR(13) + LC_INFO.
    END.
    ELSE ASSIGN LC_Info:SCREEN-VALUE = "".
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetSubstandard MAIN-WIN 
PROCEDURE GetSubstandard :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT  PARAM PC_PROD  AS CHAR NO-UNDO.
DEF INPUT  PARAM PI_SERNO AS INT  NO-UNDO.
DEF OUTPUT PARAM LC_Info AS CHAR NO-UNDO.

DEF VAR LC_Info1 AS CHAR NO-UNDO INIT " * COVERS SUBSTANDARD:".
DEF VAR LC_Info2 AS CHAR NO-UNDO INIT " * ADDITIONAL SUBSTANDARD:".

ASSIGN LD_Sum = 0.

FIND PRODUCT WHERE PRODUCT.Product = PC_PROD NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN DO:
    MESSAGE "Could Not Find Product Record!" VIEW-AS ALERT-BOX ERROR.
    RETURN "ERROR".
END.
IF PRODUCT.Group_Pol THEN DO:
    LC_Info = "Group policy".
    RETURN "".
END.
IF PRODUCT.TemplateCode <> "" THEN DO:
    CASE PRODUCT.TemplateCode:
         WHEN "AMI" THEN DO:
            FIND SMAMVI WHERE SMAMVI.Pol_SerNo = PI_SERNO NO-LOCK NO-ERROR.
            IF AVAIL SMAMVI THEN DO:
                ASSIGN LD_Sum  = SMAMVI.Substandard
                       LC_Info = (IF SMAMVI.Substandard <> 0
                                     THEN " - Percentage = " + STRING(SMAMVI.Substandard,">>9.99") + " % "
                                     ELSE "").
            END.
            ELSE DO:
                MESSAGE "MOTOR SMA FILE NOT AVAILABLE!" VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
            END.
         END.
         WHEN "PA" THEN DO:
            FIND SMAPA WHERE SMAPA.Pol_SerNo = PI_SERNO NO-LOCK NO-ERROR.
            IF AVAIL SMAPA THEN DO:
                ASSIGN LD_Sum = SMAPA.SBDthRate + SMAPA.SBPPDRate 
                              + SMAPA.SBPTDRate + SMAPA.SBMXRate 
                              + SMAPA.SBWarDthRate + SMAPA.SBWarPTDRate 
                              + SMAPA.SBWIRate
                      LC_Info = (IF SMAPA.SBDthRate <> 0 
                                    THEN " - Death : " + STRING(SMAPA.SBDthRate,">>9.99") + " %" + CHR(13)
                                    ELSE "")
                              + (IF SMAPA.SBPPDRate <> 0  
                                     THEN " - PPD  : " + STRING(SMAPA.SBPPDRate,">>9.99") + " % " + CHR(13)  
                                     ELSE "")
                              + (IF SMAPA.SBPTDRate <> 0  
                                     THEN " - PTD  : " + STRING(SMAPA.SBPTDRate,">>9.99") + " % " + CHR(13)  
                                     ELSE "")
                              + (IF SMAPA.SBMXRate <> 0  
                                     THEN " - Med. Exp. : " + STRING(SMAPA.SBMXRate,">>9.99") + " % " + CHR(13)  
                                     ELSE "")
                              + (IF SMAPA.SBWarDthRate <> 0  
                                     THEN " - War (Death). : " + STRING(SMAPA.SBWarDthRate,">>9.99") + " % " + CHR(13)  
                                     ELSE "")
                              + (IF SMAPA.SBWarPTDRate <> 0  
                                     THEN " - War (PTD). : " + STRING(SMAPA.SBWarPTDRate,">>9.99") + " % " + CHR(13)  
                                     ELSE "")
                               + (IF SMAPA.SBWIRate <> 0  
                                     THEN " - Weekly Ind. : " + STRING(SMAPA.SBWIRate,">>9.99") + " % " + CHR(13)  
                                     ELSE "").
            END.
            ELSE DO:
                MESSAGE "PERSONAL ACCIDENT SMA FILE NOT AVAILABLE!" VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
            END.
         END.
         WHEN "TLA" THEN DO:
            FIND SMALIFE WHERE SMALIFE.Pol_SerNo = PI_SERNO NO-LOCK NO-ERROR.
            IF AVAIL SMALIFE THEN DO: 
                ASSIGN LD_Sum = SMALIFE.SBDthRate 
                              + SMALIFE.SBPPDRate
                              + SMALIFE.SBPTDRate
                              + SMALIFE.SBWarRate
                       LC_Info = (IF SMALIFE.SBDthRate <> 0 
                                    THEN " - Death : " + STRING(SMALIFE.SBDthRate,">>9.99") + " %" + CHR(13)
                                    ELSE "")
                              + (IF SMALIFE.SBPPDRate <> 0  
                                     THEN " - PPD  : " + STRING(SMALIFE.SBPPDRate,">>9.99") + " % " + CHR(13)  
                                     ELSE "")
                              + (IF SMALIFE.SBPTDRate <> 0  
                                     THEN " - PTD  : " + STRING(SMALIFE.SBPTDRate,">>9.99") + " % " + CHR(13)  
                                     ELSE "")
                              + (IF SMALIFE.SBWarRate <> 0  
                                     THEN " - War  : " + STRING(SMALIFE.SBWarRate,">>9.99") + " % " + CHR(13)  
                                     ELSE "").
            END.
            ELSE DO:
                MESSAGE "LIFE SMA FILE NOT AVAILABLE!" VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
            END.
         END.
         OTHERWISE DO:
             RETURN "ERROR".
         END.
    END CASE.
END.
ELSE DO:
    IF PRODUCT.ALPRODUCT THEN DO:
       FOR EACH ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = PI_SERNO NO-LOCK,
           EACH COVERAGE OF ALPINSCVR NO-LOCK:
           ASSIGN LD_Sum   = LD_Sum + ALPINSCVR.Add_Subr +  ALPINSCVR.CvrSubr.
           IF ALPINSCVR.CvrSubr <> 0 THEN
                  LC_Info1 = LC_Info1 + CHR(10) + " - " 
                                      + LC(COVERAGE.Eng_Desc) + " " 
                                      + STRING(ALPINSCVR.CvrSubr,">>9.99")
                                      + " % " .
           IF ALPINSCVR.Add_Subr <> 0 THEN
                  LC_Info2 = LC_Info2 + CHR(10) + " - " 
                                      + LC(COVERAGE.Eng_Desc) + " " 
                                      + STRING(ALPINSCVR.Add_Subr,">>>9.99") 
                                      + " /mil " .
       END.
       IF LD_Sum <> 0 THEN LC_Info = (IF TRIM(LC_Info1) <> "" THEN LC_Info1 ELSE "") + CHR(13) + CHR(13) 
                                   + (IF TRIM(LC_Info2) <> "" THEN LC_Info2 ELSE "") .
    END.
END.

IF LD_Sum <> 0 THEN ASSIGN LL_Subs = YES.
               ELSE ASSIGN LL_Subs = NO.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetVariables MAIN-WIN 
PROCEDURE GetVariables :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
RUN lib\CanDoIt.p  ("PolCom",         "Edit_All",      OUTPUT LL_CanEdit). /*not used*/
RUN lib\CanDoIt.p  ("UWREQ-1ST-GROUP", POLCOM.Product, OUTPUT LL_1UWMember).
RUN lib\CanDoIt.p  ("UWREQ-2ND-GROUP", POLCOM.Product, OUTPUT LL_2UWMember).
RUN lib\CanDoIt.p  ("UWREQ-3RD-GROUP", POLCOM.Product, OUTPUT LL_3UWMember).

     IF LL_3UWMember THEN LI_UWLevel = 3.
ELSE IF LL_2UWMember THEN LI_UWLevel = 2.
ELSE IF LL_1UWMember THEN LI_UWLevel = 1.
ELSE                      LI_UWLevel = 0.

IF LI_UWLevel < 3 THEN DISABLE B_Lock B_Sub B_Notes B_Decision Btn_UWReq Btn_SPCL B_Open  WITH FRAME MAIN-FRAME.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LockProposal MAIN-WIN 
PROCEDURE LockProposal :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE {&MAIN-TABLE} THEN DO: 
       FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                      AND POLSPCL.RecType   = "UW"   
                      AND POLSPCL.RecNo     = 1 EXCLUSIVE-LOCK NO-ERROR.
       IF AVAIL POLSPCL THEN DO:
           IF ENTRY(5,POLSPCL.Details,"#") = "U" THEN DO:
               ASSIGN TxtLock:SCREEN-VALUE         = "Proposal is Locked"
                      B_Lock:TOOLTIP               = "Press to Unlock Proposal"
                      ENTRY(5,POLSPCL.Details,"#") = "L"
                      LL_Answered                  = YES.
               IF ENTRY(1,POLCOM.UWReq) <> "" THEN DO:
                   ASSIGN LC_Work = ENTRY(2,POLCOM.UWReq).
                   DO i = 1 TO LENGTH(LC_Work):
                       IF SUBSTR(LC_Work,i,1) = "N" THEN DO: 
                            LL_Answered = NO.
                            LEAVE.
                       END.
                   END.
               END.
               
               ASSIGN MAIN-REC = RECID(POLCOM)
                      B_Sub:SENSITIVE      = YES
                      B_Decision:SENSITIVE = (LL_Answered = YES)
                      Btn_UWReq:SENSITIVE  = (ENTRY(1,POLCOM.UWReq) <> "")
                      Btn_SPCL:SENSITIVE  = YES.
           END.
           ELSE DO:
               ASSIGN TxtLock:SCREEN-VALUE         = "Proposal is Unlocked"
                      B_Lock:TOOLTIP               = "Press to Lock Proposal for Editing"
                      ENTRY(5,POLSPCL.Details,"#") = "U"
                      B_Sub:SENSITIVE      = NO
                      B_Decision:SENSITIVE = NO
                      Btn_UWReq:SENSITIVE  = NO
                      Btn_SPCL:SENSITIVE   = NO.
           END.
       
       END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OnLeaveOfProduct MAIN-WIN 
PROCEDURE OnLeaveOfProduct :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_ProdCode
          LI_WORK = LOOKUP(LC_ProdCode, LC_PROD_CODES).
   IF LC_ProdCode = "" THEN DO:
      ASSIGN LC_ProdCode = "All"
             LC_ProdCode:SCREEN-VALUE = "All"
             LI_Work = 1.
   END.

   IF LI_Work = 0 THEN RETURN.
   ASSIGN CB_Product = ENTRY(LI_WORK,LC_Products).
   DISPLAY CB_Product WITH FRAME MAIN-FRAME.

     
   IF LI_Work = 1 THEN RETURN "".

   APPLY "VALUE-CHANGED" TO CB_Product.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OnPolicyChange MAIN-WIN 
PROCEDURE OnPolicyChange :
DO WITH FRAME MAIN-FRAME:
   IF AVAILABLE {&MAIN-TABLE} THEN DO: 
      
       ASSIGN MAIN-REC = RECID(POLCOM)
              LI_PIN   = POLCOM.PIN /* POLCOM.InsPIN ????? */
              B_Lock:SENSITIVE     = YES
              LL_Answered = NO
           /* B_Sub:SENSITIVE      = NO
              B_Decision:SENSITIVE = NO
              Btn_UWReq:SENSITIVE  = NO
              Btn_SPCL:SENSITIVE   = NO*/.
       
       RUN OpenPortQuery.
       APPLY "VALUE-CHANGED" TO PORT-BRW.

       FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                      AND POLSPCL.RecType   = "UW"   
                      AND POLSPCL.RecNo     = 1 NO-LOCK NO-ERROR.
       IF AVAIL POLSPCL THEN DO:
          IF ENTRY(5,POLSPCL.Details,"#") = "L" THEN DO:
              ASSIGN LL_Answered = YES.
              IF ENTRY(1,POLCOM.UWReq) <> "" THEN DO:
                  ASSIGN LC_Work = ENTRY(2,POLCOM.UWReq).
                  DO i = 1 TO LENGTH(LC_Work):
                      IF SUBSTR(LC_Work,i,1) = "N" THEN DO: 
                           LL_Answered = NO.
                           LEAVE.
                      END.
                  END.
              END.
    
              ASSIGN MAIN-REC = RECID(POLCOM)
                     TxtLock:SCREEN-VALUE = "Proposal is Locked"
                     B_Lock:TOOLTIP       =  "Press to Unlock Proposal"
                     B_Sub:SENSITIVE      = YES
                     B_Decision:SENSITIVE = YES
                     Btn_UWReq:SENSITIVE  = (ENTRY(1,POLCOM.UWReq) <> "")
                     Btn_SPCL:SENSITIVE   = YES.
          END.
          ELSE DO:
             IF ENTRY(2,POLSPCL.DETAILS,"#") <> "N" THEN B_Lock:SENSITIVE = NO.
             ASSIGN TxtLock:SCREEN-VALUE = "Proposal is Unlocked"
                      B_Lock:TOOLTIP       =  "Press to Lock Proposal for Editing"
                      B_Sub:SENSITIVE      = NO
                      B_Decision:SENSITIVE = NO
                      Btn_UWReq:SENSITIVE  = NO
                      Btn_SPCL:SENSITIVE   = NO.
          END.
       END. /*if avail polspcl*/
       /********/
       RUN GetVariables. 
       
       IF POLCOM.InsPIN <> POLCOM.PIN THEN DO:
          IF POLCOM.InsPIN <> 0 THEN DO:
             RUN lib\GetPName.p (POLCOM.InsPIN, no, OUTPUT LC_InsuredName).
          END.
          ELSE DO:
             ASSIGN LC_InsuredName = "".
          END.
       END.
       ELSE DO:
          ASSIGN LC_InsuredName = POLCOM.PolicyName.
       END.                 

       RUN lib\GetUser.p (POLCOM.User_No, no, OUTPUT LC_Underwriter).
       RUN lib\GetAName.p (POLCOM.Agt_Code, no, OUTPUT LC_Agent).

       RUN GetSubstandard (POLCOM.PRODUCT, POLCOM.POL_SERNO, OUTPUT LC_Temp2).
     
       FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                      AND POLSPCL.RecType   = "UW"   /* Refer to Insurance Company */
                      AND POLSPCL.RecNo     = 1 NO-LOCK NO-ERROR.
       IF AVAIL POLSPCL THEN DO:
           ASSIGN LC_StatusCode     = ENTRY(2,POLSPCL.DETAILS,"#")
                  LC_Message        = TRIM(ENTRY(1,POLSPCL.DETAILS,"#"))
                  B_Notes:SENSITIVE = (ENTRY(4,POLSPCL.DETAILS,"#") <> "").
           CASE LC_StatusCode:
               WHEN "N" THEN ASSIGN LC_STATUS = "Needs Decision".
               WHEN "A" THEN ASSIGN LC_STATUS = (IF LL_Subs THEN "Accepted With Substandard" ELSE "Accepted as Is").
               WHEN "R" THEN ASSIGN LC_STATUS = "Declined".
               WHEN "C" THEN ASSIGN LC_STATUS = "Returned to Front Office".
           END CASE.
       END.
       ELSE ASSIGN LC_Status = "***ERROR***".

       DISPLAY LC_Underwriter 
               POLCOM.Status_Date 
               POLCOM.Agt_Code
               LC_Agent
               POLCOM.PIN 
               POLCOM.PolicyName 
               POLCOM.InsPIN
               LC_InsuredName
               POLCOM.Inception 
               POLCOM.Expiry
               LC_Status
               LC_Message.
   END.
   ELSE DO:
       ASSIGN MAIN-REC = ?    
              B_Lock:SENSITIVE     = NO
              B_Sub:SENSITIVE      = NO
              B_Decision:SENSITIVE = NO
              B_Notes:SENSITIVE    = NO
              Btn_UWReq:SENSITIVE  = NO
              Btn_SPCL:SENSITIVE   = NO.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OnProductChange MAIN-WIN 
PROCEDURE OnProductChange :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN CB_Product
          LC_Work = CB_Product:SCREEN-VALUE
          i = LOOKUP(LC_Work, LC_Products)
          LC_ProdCode = ENTRY(i,LC_PROD_CODES)
          LC_ProdCode:SCREEN-VALUE = LC_ProdCode
          LC_Work = CB_Product:SCREEN-VALUE.
    
   IF LC_ProdCode = "All" THEN DO:
      /*IF LC_Mode = "P" AND LI_Show = 1 THEN 
         RETURN "".
      ELSE DO:*/
         MAIN-REC = ?.
         RUN OpenQuery.
         APPLY "ENTRY" TO MAIN-BRW.
         RETURN "".
      /*END.*/
   END.
   
   MAIN-REC = ?.
   RUN OpenQuery.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenPortQuery MAIN-WIN 
PROCEDURE OpenPortQuery :
DO WITH FRAME MAIN-FRAME:
   RUN Fillportfolio.


    IF LI_PIN <> 0  THEN DO:
            OPEN QUERY PORT-BRW 
            FOR EACH T-POLCOM  NO-LOCK,
                EACH CURRENCY OF T-POLCOM NO-LOCK,
                EACH PRODUCT  OF T-POLCOM NO-LOCK.

   END.

   
   /*APPLY "ENTRY" TO PORT-BRW.*/
   
   
    LL_WORK = no.
      
    IF PORT-REC <> ? THEN DO:
       REPOSITION PORT-BRW TO RECID PORT-REC NO-ERROR.
       IF ERROR-STATUS:ERROR THEN LL_WORK = YES.
    END.
     
    IF LL_Work THEN DO:
       GET FIRST PORT-BRW NO-LOCK.
       IF AVAILABLE T-POLCOM THEN
          PORT-REC = RECID(T-POLCOM).
    END.
  
    REPOSITION PORT-BRW TO RECID PORT-REC NO-ERROR.
    
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-WIN 
PROCEDURE OpenQuery :
DO WITH FRAME MAIN-FRAME:
    IF LC_ProdCode = "" OR LC_ProdCode = "All" THEN DO:
        OPEN QUERY MAIN-BRW 
            FOR EACH POLCOM WHERE POLCOM.Rec_Type  = "0" 
                              AND INDEX("CRX", POLCOM.Status_Code) = 0 NO-LOCK,
                   EACH POLSPCL OF POLCOM WHERE POLSPCL.RecType = "UW" 
                                 AND CAN-DO(LC_StatusCode,ENTRY(2,POLSPCL.Details,"#"))
                                 /*AND ENTRY(2,POLSPCL.DETAILS,"#") = "N"*/ NO-LOCK.

    END.
    ELSE DO:
        OPEN QUERY MAIN-BRW 
          FOR EACH POLCOM WHERE POLCOM.Rec_Type  = "0" 
                            AND POLCOM.Product   = LC_ProdCode
                            AND INDEX("CRX", POLCOM.Status_Code) = 0 NO-LOCK,
                 EACH POLSPCL OF POLCOM WHERE POLSPCL.RecType = "UW" 
                               AND CAN-DO(LC_StatusCode,ENTRY(2,POLSPCL.Details,"#"))
                               /*AND ENTRY(2,POLSPCL.DETAILS,"#") = "N"*/ NO-LOCK.
    END.

    LL_WORK = no.
      
    IF MAIN-REC <> ? THEN DO:
       REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
       IF ERROR-STATUS:ERROR THEN LL_WORK = yes.
    END.
     
    IF LL_Work THEN DO:
       GET FIRST MAIN-BRW NO-LOCK.
       IF AVAILABLE {&MAIN-TABLE} THEN
          MAIN-REC = RECID({&MAIN-TABLE}).
    END.
  
    REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
DO WITH FRAME MAIN-FRAME:
    RUN OpenQuery.
    RUN OnPolicyChange.
    RUN ShowStatus.
END.  

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowStatus MAIN-WIN 
PROCEDURE ShowStatus :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
   ASSIGN RS_Status.
   CASE RS_Status:
        WHEN 1 THEN ASSIGN LC_StatusCode = "N"
                           MAIN-BRW:TOOLTIP = "Proposals that Need Decision".
        WHEN 2 THEN ASSIGN LC_StatusCode = "*"
                           MAIN-BRW:TOOLTIP = "ALL Proposals".
   END CASE.
   RUN OpenQuery.
  
   APPLY "ENTRY" TO MAIN-BRW.
  
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SubjectAssured MAIN-WIN 
PROCEDURE SubjectAssured :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER LC_Action AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN OnPolicyChange.
   
   FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN DO:
      MESSAGE "Could Not Find P/Holder Record!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.

   FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODUCT THEN DO:
      MESSAGE "Could Not Find Product Record!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.

   {insur\seekprodstr.i}
   IF NOT AVAILABLE PRODSTR THEN DO:
      MESSAGE "Could Not Find Product Strategy Record!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.

   IF PRODUCT.Template = "" OR lookup("no-template", PRODUCT.ProductScope) > 0 THEN DO:
      ASSIGN LC_Program = (IF PRODUCT.Tech_Program <> ""
                              THEN "insur\" + PRODUCT.Tech_Program
                              ELSE "insur\PolSMA.w").
      IF PRODUCT.ALProduct THEN DO:
         ASSIGN LC_Program = "insur\prod\GetALPProg.p"
                LC_Program = GetProgram(LC_Program, GL_Develop).
         RUN VALUE(LC_Program) (BUFFER PRODUCT, OUTPUT LC_Work).
         ASSIGN LC_Program = "insur\prod\" + LC_Work.
      END.
   END.
   ELSE DO: /*for testing only-to remove later*/
       ASSIGN LC_Program = "insur\prod\" + TRIM(PRODUCT.TemplateCode) + "-DE.w".
   END.
   ASSIGN LC_Program = GetProgram(LC_Program, GL_Develop).
 
   IF SEARCH(LC_Program) = ? THEN DO:
      MESSAGE "Subject Matter Assured Data Entry Program" SKIP
              "for Product: " + PRODUCT.Prod_Desc SKIP
              "is not Coded yet!" SKIP(1)
              "Program:" LC_Program "Not Found!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
     RETURN "ERROR".
   END.
    
   DO TRANSACTION 
      ON ERROR     UNDO,  LEAVE
      ON STOP      UNDO,  LEAVE
      ON QUIT      UNDO,  LEAVE:
      
      FIND POLCOM WHERE RECID(POLCOM) = MAIN-REC EXCLUSIVE-LOCK NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         MESSAGE "Policy Record is Currently Locked by Another User" SKIP
                 "Please, Try Sometimes Later" SKIP(1)
                 VIEW-AS ALERT-BOX INFORMATION.  
         FIND POLCOM WHERE RECID(POLCOM) = MAIN-REC NO-LOCK NO-ERROR.
         RETURN "ERROR".
      END.
      
      RUN VALUE(LC_Program) (BUFFER POLCOM,  BUFFER PERSONS,
                             BUFFER PRODUCT, BUFFER PRODSTR, BUFFER SYSENV,
                             LC_Action, MAIN-WIN).
      
      LC_Msg = "- " + STRING(TODAY,"99/99/9999") + " @ " + STRING(TIME,"HH:MM:SS") +
               " User: " + TRIM(STRING(GI_UserNo)) + "-" + GC_UserID + ": Proposal Was " +
                (IF LC_Action = "View" THEN "VIEWED." ELSE "Edited for SUBSTANDARD.").

      RUN util\PolicyLog.p (POLCOM.Pol_SerNo, LC_Msg).
      /*RUN DBSysLog IN DQ-LIB1 ("U/W", "ApplicationUnderwriting", 61, LC_Msg).*/

   END.
   
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   FIND POLCOM WHERE RECID(POLCOM) = MAIN-REC NO-LOCK NO-ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateError MAIN-WIN 
PROCEDURE UpdateError :
DEF INPUT PARAMETER cMessage AS CHAR NO-UNDO. 
DEF VAR LI_DTStamp AS INT   NO-UNDO.
DEF VAR ll_Flag    AS LOG   NO-UNDO.

DO ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR":

   FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                  AND POLSPCL.RecType   = "9"   /* Error */
                  AND POLSPCL.RecNo     = 0 EXCLUSIVE-LOCK NO-ERROR.
   IF cMessage <> ""  THEN DO:
      IF NOT AVAILABLE POLSPCL THEN DO:
         CREATE POLSPCL.
         ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                POLSPCL.RecType     = "9"  /* Error */
                POLSPCL.RecNo       = 0
                POLSPCL.UserDefined = yes.
      END.
          /*RUN lib\DTStamp.p(OUTPUT LI_DTStamp).*/
      ASSIGN POLSPCL.Details = cMessage.
           /* + chr(10) + "(" + STRING(LI_DTStamp,"999999999") + ")". */
      POLSPCL.UserDefined = yes.
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLSPCL.RecType   = "9"   /* Error */
                     AND POLSPCL.RecNo     = 0 NO-LOCK NO-ERROR.
      IF NOT LOCKED polcom THEN DO:
         FIND CURRENT polcom EXCLUSIVE-LOCK.
         ll_flag = TRUE.
      END.
      
      ASSIGN POLCOM.Status_Code = "0"
                polcom.Status_date = TODAY.
         IF ll_flag THEN
             FIND CURRENT polcom NO-LOCK NO-ERROR.
   END.
   ELSE DO:
      IF AVAILABLE POLSPCL THEN DO:
         DELETE POLSPCL.
      END.
   END.   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UWReq MAIN-WIN 
PROCEDURE UWReq :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
LC_Program = "insur\PolUWReq.w".

FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN DO:
   MESSAGE "Could Not Find P/Holder Record!"
      VIEW-AS ALERT-BOX ERROR.
   RETURN NO-APPLY.
END.

FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN DO:
   MESSAGE "Could Not Find Product Record!"
      VIEW-AS ALERT-BOX ERROR.
   RETURN NO-APPLY.
END.

{insur\seekprodstr.i}
IF NOT AVAILABLE PRODSTR THEN DO:
   MESSAGE "Could Not Find Product Strategy Record!"
      VIEW-AS ALERT-BOX ERROR.
   RETURN NO-APPLY.
END.

UWReq-TRN:
DO TRANSACTION 
   ON ERROR  UNDO UWReq-TRN, LEAVE UWReq-TRN
   ON ENDKEY UNDO UWReq-TRN, LEAVE UWReq-TRN
   ON STOP   UNDO UWReq-TRN, LEAVE UWReq-TRN
   ON QUIT   UNDO UWReq-TRN, LEAVE UWReq-TRN:

        FIND POLCOM WHERE RECID(POLCOM) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE POLCOM THEN DO:
            MESSAGE "Policy Record is Currently Locked by Another User" SKIP
                 "Please, Try Sometimes Later" SKIP(1)
                 VIEW-AS ALERT-BOX INFORMATION.  
            FIND POLCOM WHERE RECID(POLCOM) = MAIN-REC NO-LOCK NO-ERROR.
            RETURN "ERROR".
        END.

        RUN VALUE(LC_Program) (BUFFER POLCOM,  BUFFER PERSONS,
                               BUFFER PRODUCT, BUFFER PRODSTR,
                               "Subs", MAIN-WIN).
        ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
  
        LC_Msg = "- " + STRING(TODAY,"99/99/9999") + " @ " + STRING(TIME,"HH:MM:SS") +
                 " User: " + TRIM(STRING(GI_UserNo)) + "-" + GC_UserID + ": U/W Requirements Were VIEWED/EDITED." .

        RUN util\PolicyLog.p (POLCOM.Pol_SerNo, LC_Msg).
        /*RUN DBSysLog IN DQ-LIB1 ("U/W", "ApplicationUnderwriting", 61, LC_Msg).*/

        RUN OnPolicyChange.
        RUN ShowStatus.

END. /* END OF UWReq-TRN */
FIND POLCOM WHERE RECID(POLCOM) = MAIN-REC NO-LOCK NO-ERROR.
    
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

