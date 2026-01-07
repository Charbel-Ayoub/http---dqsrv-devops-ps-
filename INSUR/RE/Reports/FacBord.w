&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-PERSONS FOR ims.PERSONS.
DEFINE TEMP-TABLE T-Insurco NO-UNDO LIKE ims.PERFORID.
DEFINE TEMP-TABLE T-SELECTED NO-UNDO LIKE ims.CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: 
  Description: Dialog Box Template
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE-NAME      "FACBORD"

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&ELSE
{incl\UIBisRUN.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR cFileName   AS CHAR NO-UNDO.
DEF VAR LC_ViewFile AS CHAR NO-UNDO.
DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR iX          AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LR_Recid    AS RECID NO-UNDO.
DEF VAR LL_Stopped  AS LOG  NO-UNDO.
DEF VAR LL_Running  AS LOG  NO-UNDO.
DEF VAR Rec_Found   AS LOG  NO-UNDO.
DEF VAR LI_NbrSelected  AS INT  NO-UNDO.
DEF VAR LC_Old_Policy   AS CHAR NO-UNDO.
DEF VAR LC_Old_Claim    AS CHAR NO-UNDO.
DEF VAR LC_UnpStatus    AS CHAR NO-UNDO.
DEF VAR LC_paiddate     AS CHAR NO-UNDO.
DEF VAR LC_ProdList AS CHAR NO-UNDO.
DEF VAR LC_Product  AS CHAR NO-UNDO.
DEF VAR LC_TYPE     AS CHAR NO-UNDO.
DEF VAR LI_Nbr      AS INT NO-UNDO.
DEF VAR LI_Ctr      AS INT NO-UNDO.
DEF VAR LD_ClmAmt   AS DEC NO-UNDO.

DEF VAR iXLSNRec    AS INT  NO-UNDO.
DEF BUFFER B-CLAIMDET FOR CLAIMDET.

DEF VAR LC_Files    AS CHAR NO-UNDO.
DEF VAR iXNRec      AS INT  NO-UNDO.

DEF STREAM Out-STREAM.

/* DEFINE TEMP-TABLES */
DEF TEMP-TABLE T-SUBFYL NO-UNDO
FIELD Pol_Serno      AS INT
FIELD Endors_No      AS INT
INDEX T-POLSerno     Pol_SerNo.

DEF TEMP-TABLE T-Policy NO-UNDO
FIELD T-IssueDate    AS CHAR
FIELD T-Type         AS CHAR
FIELD T-Product      AS CHAR
FIELD T-Policy       AS INT
FIELD T-Pol_Serno    AS INT
FIELD T-EndNo        AS INT
FIELD T-PIN          AS INT
FIELD T-Holder       AS CHAR 
FIELD T-Inception    AS CHAR
FIELD T-Expiry       AS CHAR
FIELD T-FCNet        AS DEC
FIELD T-LCNet        AS DEC
FIELD T-OldNo        AS CHAR
INDEX T-POLICY       T-Pol_SerNo
INDEX I-INDEX        
      T-Product   ASCENDING      
      T-IssueDate    ASCENDING.

DEF TEMP-TABLE T-Files  NO-UNDO
    field PFileName     AS CHAR FORMAT "X(28)"
    field PFullName     AS CHAR FORMAT "X(70)"
    FIELD Ctr           AS INT
    index by-Fileid      is primary PFileName.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME FILES-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-Files ims.INSURCO ims.PERSONS ims.PRODUCT ~
T-SELECTED T-Insurco

/* Definitions for BROWSE FILES-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-FILES-BRW T-Files.PFileName T-Files.Ctr   
&Scoped-define ENABLED-FIELDS-IN-QUERY-FILES-BRW   
&Scoped-define SELF-NAME FILES-BRW
&Scoped-define QUERY-STRING-FILES-BRW FOR EACH T-Files NO-LOCK
&Scoped-define OPEN-QUERY-FILES-BRW OPEN QUERY {&SELF-NAME}        FOR EACH T-Files NO-LOCK.
&Scoped-define TABLES-IN-QUERY-FILES-BRW T-Files
&Scoped-define FIRST-TABLE-IN-QUERY-FILES-BRW T-Files


/* Definitions for BROWSE ICO-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-ICO-BRW ims.INSURCO.PIN ~
ims.PERSONS.FirstName 
&Scoped-define ENABLED-FIELDS-IN-QUERY-ICO-BRW 
&Scoped-define QUERY-STRING-ICO-BRW FOR EACH ims.INSURCO NO-LOCK, ~
      EACH ims.PERSONS OF ims.INSURCO NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-ICO-BRW OPEN QUERY ICO-BRW FOR EACH ims.INSURCO NO-LOCK, ~
      EACH ims.PERSONS OF ims.INSURCO NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-ICO-BRW ims.INSURCO ims.PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-ICO-BRW ims.INSURCO
&Scoped-define SECOND-TABLE-IN-QUERY-ICO-BRW ims.PERSONS


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ims.PRODUCT.Product ~
ims.PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ims.PRODUCT NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ims.PRODUCT NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ims.PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ims.PRODUCT


/* Definitions for BROWSE SEL-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-SEL-BRW T-SELECTED.Code 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SEL-BRW 
&Scoped-define QUERY-STRING-SEL-BRW FOR EACH T-SELECTED NO-LOCK
&Scoped-define OPEN-QUERY-SEL-BRW OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
&Scoped-define TABLES-IN-QUERY-SEL-BRW T-SELECTED
&Scoped-define FIRST-TABLE-IN-QUERY-SEL-BRW T-SELECTED


/* Definitions for BROWSE SELICO-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-SELICO-BRW T-Insurco.PIN 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SELICO-BRW 
&Scoped-define QUERY-STRING-SELICO-BRW FOR EACH T-Insurco NO-LOCK
&Scoped-define OPEN-QUERY-SELICO-BRW OPEN QUERY SELICO-BRW FOR EACH T-Insurco NO-LOCK.
&Scoped-define TABLES-IN-QUERY-SELICO-BRW T-Insurco
&Scoped-define FIRST-TABLE-IN-QUERY-SELICO-BRW T-Insurco


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-ICO-BRW}~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-SEL-BRW}~
    ~{&OPEN-QUERY-SELICO-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS SEL-BRW MAIN-BRW B_Done RB_Type dtFrom dtTo ~
ICO-BRW SELICO-BRW Btn_Run FILES-BRW 
&Scoped-Define DISPLAYED-OBJECTS RB_Type RB_ClmType iNbrPol 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 MAIN-BRW B_SelectAll Bn_View FILES-BRW B_ICOAll 
&Scoped-define List-3 RB_Type RB_ClmType 
&Scoped-define List-4 cMsg1 cMsg2 cMsg-3 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD Get-Old-Policy MAIN-FRAME 
FUNCTION Get-Old-Policy RETURNS CHARACTER
  ( P_Prod  AS CHAR, P_Policy_No AS INT )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Stop 
     IMAGE-UP FILE "icons\stop-u":U
     LABEL "Stop" 
     SIZE 7.2 BY 1.62 TOOLTIP "Stop Process".

DEFINE BUTTON Bn_View 
     LABEL "View file..." 
     SIZE 37.8 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_Run 
     IMAGE-UP FILE "icons\run-u":U
     IMAGE-DOWN FILE "icons\run-d":U
     IMAGE-INSENSITIVE FILE "icons\run-i":U
     LABEL "Run" 
     SIZE 7.2 BY 1.62 TOOLTIP "Capture Data".

DEFINE BUTTON B_DeICOAll 
     LABEL "<<" 
     SIZE 5.2 BY 1.14 TOOLTIP "Remove All"
     FONT 4.

DEFINE BUTTON B_DeICOOne 
     LABEL "<" 
     SIZE 5.2 BY 1.14 TOOLTIP "Remove Selected"
     FONT 4.

DEFINE BUTTON B_DeSelectAll 
     LABEL "<<" 
     SIZE 5.2 BY 1.14 TOOLTIP "Remove All"
     FONT 4.

DEFINE BUTTON B_DeSelectOne 
     LABEL "<" 
     SIZE 5.2 BY 1.14 TOOLTIP "Remove Selected"
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_ICOAll 
     LABEL ">>" 
     SIZE 5.2 BY 1.14 TOOLTIP "Print All"
     FONT 4.

DEFINE BUTTON B_ICOOne 
     LABEL ">" 
     SIZE 5.2 BY 1.14 TOOLTIP "Print Selected"
     FONT 4.

DEFINE BUTTON B_SelectAll 
     LABEL ">>" 
     SIZE 5.2 BY 1.14 TOOLTIP "Print All"
     FONT 4.

DEFINE BUTTON B_SelectOne 
     LABEL ">" 
     SIZE 5.2 BY 1.14 TOOLTIP "Print Selected"
     FONT 4.

DEFINE VARIABLE cMsg-3 AS CHARACTER FORMAT "X(256)":U 
     LABEL "" 
      VIEW-AS TEXT 
     SIZE 30 BY .62
     BGCOLOR 14 FONT 6 NO-UNDO.

DEFINE VARIABLE cMsg1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
      VIEW-AS TEXT 
     SIZE 85.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 6 NO-UNDO.

DEFINE VARIABLE cMsg2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
      VIEW-AS TEXT 
     SIZE 85.4 BY .62
     BGCOLOR 14 FONT 6 NO-UNDO.

DEFINE VARIABLE dtclaim AS DATE FORMAT "99/99/9999":U 
     LABEL "Claim Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dtFrom AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dtTo AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE iNbrPol AS INTEGER FORMAT " >>>,>>>,>>9":U INITIAL 0 
     LABEL "#Policies" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 1 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE RB_ClmType AS CHARACTER INITIAL "A" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Accident", "A",
"Declared ", "D"
     SIZE 15 BY 2
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE RB_Type AS CHARACTER INITIAL "P" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Premium ", "P",
"Claims  ", "C"
     SIZE 15 BY 2.52
     FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 29 BY 1.91.

DEFINE RECTANGLE RECT-146
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 29 BY 2.1.

DEFINE RECTANGLE RECT-147
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 38.4 BY 3.91.

DEFINE RECTANGLE RECT-148
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 28.4 BY 4.52.

DEFINE RECTANGLE RECT-149
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 28.4 BY 2.62.

DEFINE RECTANGLE RECT-74
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 71.8 BY 10.86.

DEFINE RECTANGLE RECT-75
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 99.8 BY 13.38.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY FILES-BRW FOR 
      T-Files SCROLLING.

DEFINE QUERY ICO-BRW FOR 
      ims.INSURCO, 
      ims.PERSONS SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      ims.PRODUCT SCROLLING.

DEFINE QUERY SEL-BRW FOR 
      T-SELECTED SCROLLING.

DEFINE QUERY SELICO-BRW FOR 
      T-Insurco SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE FILES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS FILES-BRW MAIN-FRAME _FREEFORM
  QUERY FILES-BRW DISPLAY
      T-Files.PFileName  COLUMN-LABEL "Files to View"  FORMAT "X(22)" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-Files.Ctr  COLUMN-LABEL "Count"  FORMAT ">>>>>9" COLUMN-FONT 4 COLUMN-FGCOLOR 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 37.8 BY 7.52
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE ICO-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS ICO-BRW MAIN-FRAME _STRUCTURED
  QUERY ICO-BRW NO-LOCK DISPLAY
      ims.INSURCO.PIN COLUMN-LABEL "PIN" FORMAT ">>>>>>>9":U COLUMN-FGCOLOR 4
      ims.PERSONS.FirstName COLUMN-LABEL "Insurance Company" FORMAT "X(40)":U
            WIDTH 59.8 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 74.6 BY 10.48
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      ims.PRODUCT.Product FORMAT "X(3)":U COLUMN-FONT 4
      ims.PRODUCT.Prod_Desc FORMAT "X(35)":U WIDTH 42.2 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 52.4 BY 9.86
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE TOOLTIP "All Insurance Products".

DEFINE BROWSE SEL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SEL-BRW MAIN-FRAME _STRUCTURED
  QUERY SEL-BRW DISPLAY
      T-SELECTED.Code COLUMN-LABEL " Print" FORMAT "X(5)":U COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 COLUMN-FONT 4
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SIZE 9.6 BY 9.86
         BGCOLOR 15 FGCOLOR 9 FONT 4 TOOLTIP "Selected Products".

DEFINE BROWSE SELICO-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SELICO-BRW MAIN-FRAME _STRUCTURED
  QUERY SELICO-BRW NO-LOCK DISPLAY
      T-Insurco.PIN FORMAT ">>>>>>>9":U WIDTH 10.6
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SIZE 15 BY 10.48
         BGCOLOR 15 FGCOLOR 9 FONT 4 EXPANDABLE TOOLTIP "Selected Products".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     SEL-BRW AT ROW 1.86 COL 63
     MAIN-BRW AT ROW 1.86 COL 3.4
     Btn_Print AT ROW 1.76 COL 112
     B_Done AT ROW 1.76 COL 133.8
     RB_Type AT ROW 2.24 COL 75 NO-LABEL
     RB_ClmType AT ROW 3.14 COL 95.2 NO-LABEL
     dtclaim AT ROW 5.48 COL 84 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     dtFrom AT ROW 8.14 COL 84 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     dtTo AT ROW 9.24 COL 84 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     B_SelectAll AT ROW 3.1 COL 56.8
     ICO-BRW AT ROW 12.71 COL 3.4 HELP
          "Select Insurance Co."
     SELICO-BRW AT ROW 12.71 COL 85.2
     Btn_Run AT ROW 3.52 COL 111.8
     Bn_Stop AT ROW 3.57 COL 131.8
     B_SelectOne AT ROW 4.52 COL 56.8
     Bn_View AT ROW 5.48 COL 102.2
     FILES-BRW AT ROW 6.71 COL 102.2
     B_DeSelectOne AT ROW 7.38 COL 56.8
     B_DeSelectAll AT ROW 8.76 COL 56.8
     B_ICOAll AT ROW 14.57 COL 79
     B_ICOOne AT ROW 16 COL 79
     B_DeICOOne AT ROW 18.86 COL 79
     B_DeICOAll AT ROW 20.24 COL 79
     cMsg1 AT ROW 23.48 COL 13 COLON-ALIGNED
     iNbrPol AT ROW 24.81 COL 84.4 COLON-ALIGNED
     cMsg2 AT ROW 24.14 COL 13 COLON-ALIGNED
     cMsg-3 AT ROW 24.81 COL 13 COLON-ALIGNED
     RECT-145 AT ROW 1.48 COL 111
     RECT-146 AT ROW 3.29 COL 111
     RECT-147 AT ROW 1.48 COL 73
     RECT-148 AT ROW 7.81 COL 73
     RECT-149 AT ROW 5.29 COL 73
     RECT-74 AT ROW 1.48 COL 1.6
     RECT-75 AT ROW 12.24 COL 1.6
     " Insurance Products" VIEW-AS TEXT
          SIZE 20 BY .62 AT ROW 1.14 COL 2.8
          FONT 4
     " Report by" VIEW-AS TEXT
          SIZE 10.6 BY .62 AT ROW 1.14 COL 73.8
          FONT 4
     " Issued" VIEW-AS TEXT
          SIZE 7.6 BY .62 AT ROW 7.52 COL 74
          FONT 4
     " Risk Carriers" VIEW-AS TEXT
          SIZE 13.2 BY .62 AT ROW 11.95 COL 3.4
          FONT 4
     SPACE(124.39) SKIP(13.13)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Facultative Reinsurance Portfolio Analysis".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-PERSONS B "?" ? ims PERSONS
      TABLE: T-Insurco T "?" NO-UNDO ims PERFORID
      TABLE: T-SELECTED T "?" NO-UNDO ims CODES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
   Custom                                                               */
/* BROWSE-TAB SEL-BRW 1 MAIN-FRAME */
/* BROWSE-TAB MAIN-BRW SEL-BRW MAIN-FRAME */
/* BROWSE-TAB ICO-BRW B_SelectAll MAIN-FRAME */
/* BROWSE-TAB SELICO-BRW ICO-BRW MAIN-FRAME */
/* BROWSE-TAB FILES-BRW Bn_View MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Stop IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_View IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR BUTTON Btn_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Print:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_DeICOAll IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_DeICOOne IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_DeSelectAll IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_DeSelectOne IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_ICOAll IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR BUTTON B_ICOOne IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_SelectAll IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR BUTTON B_SelectOne IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cMsg-3 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cMsg-3:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cMsg1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cMsg1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cMsg2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cMsg2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN dtclaim IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       dtclaim:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN dtFrom IN FRAME MAIN-FRAME
   NO-DISPLAY                                                           */
/* SETTINGS FOR FILL-IN dtTo IN FRAME MAIN-FRAME
   NO-DISPLAY                                                           */
/* SETTINGS FOR BROWSE FILES-BRW IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       ICO-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 1.

/* SETTINGS FOR FILL-IN iNbrPol IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BROWSE MAIN-BRW IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET RB_ClmType IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       RB_ClmType:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET RB_Type IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-146 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-147 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-148 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-149 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-74 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-75 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       SEL-BRW:PRIVATE-DATA IN FRAME MAIN-FRAME           = 
                "SEL-BRW".

ASSIGN 
       SELICO-BRW:PRIVATE-DATA IN FRAME MAIN-FRAME           = 
                "SEL-BRW".

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE FILES-BRW
/* Query rebuild information for BROWSE FILES-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
       FOR EACH T-Files NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE FILES-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE ICO-BRW
/* Query rebuild information for BROWSE ICO-BRW
     _TblList          = "ims.INSURCO,ims.PERSONS OF ims.INSURCO"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _FldNameList[1]   > ims.INSURCO.PIN
"INSURCO.PIN" "PIN" ? "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.PERSONS.FirstName
"PERSONS.FirstName" "Insurance Company" "X(40)" "character" ? ? 4 ? ? ? no ? no no "59.8" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE ICO-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.PRODUCT"
     _FldNameList[1]   > ims.PRODUCT.Product
"PRODUCT.Product" ? ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" ? "X(35)" "character" ? ? 4 ? ? ? no ? no no "42.2" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SEL-BRW
/* Query rebuild information for BROWSE SEL-BRW
     _TblList          = "Temp-Tables.T-SELECTED"
     _FldNameList[1]   > Temp-Tables.T-SELECTED.Code
"T-SELECTED.Code" " Print" "X(5)" "character" 15 9 4 9 15 ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE SEL-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SELICO-BRW
/* Query rebuild information for BROWSE SELICO-BRW
     _TblList          = "Temp-Tables.T-Insurco"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > Temp-Tables.T-Insurco.PIN
"T-Insurco.PIN" ? ? "integer" ? ? ? ? ? ? no ? no no "10.6" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE SELICO-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Facultative Reinsurance Portfolio Analysis */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Facultative Reinsurance Portfolio Analysis */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Stop
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Stop MAIN-FRAME
ON CHOOSE OF Bn_Stop IN FRAME MAIN-FRAME /* Stop */
DO:
   RUN StopProcess.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_View
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_View MAIN-FRAME
ON CHOOSE OF Bn_View IN FRAME MAIN-FRAME /* View file... */
DO:
   IF LC_ViewFile <> "" THEN DO:
      ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
      RUN util\ViewFilD.w (LC_ViewFile).
      ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
      APPLY "ENTRY" TO MAIN-BRW.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.
   ELSE DO:
      MESSAGE "No File is Selected!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Run
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Run MAIN-FRAME
ON CHOOSE OF Btn_Run IN FRAME MAIN-FRAME /* Run */
DO:
   RUN AssignList.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   IF LI_NbrSelected = 0 THEN DO:
      MESSAGE "No Reinsurance Company is Selected!" SKIP(1)
              "Please Select one or more Company and Retry." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN NO-APPLY.
   END.
   CASE RB_Type:
       WHEN "P" THEN RUN CapturePolicy.
       WHEN "C" THEN RUN CaptureClaim.
   END CASE.
   APPLY "ENTRY" TO FILES-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeICOAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeICOAll MAIN-FRAME
ON CHOOSE OF B_DeICOAll IN FRAME MAIN-FRAME /* << */
DO:
   FOR EACH T-INSURCO:
       DELETE T-INSURCO.
   END.
   LI_NbrSelected  = 0.
   DISABLE B_DeICOAll B_DeICOOne 
           WITH FRAME MAIN-FRAME.
   OPEN QUERY SELICO-BRW FOR EACH T-INSURCO NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeICOOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeICOOne MAIN-FRAME
ON CHOOSE OF B_DeICOOne IN FRAME MAIN-FRAME /* < */
DO:
   LI_Work = T-INSURCO.Pin.
   FIND CURRENT T-INSURCO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-INSURCO THEN DO:
      DISABLE Btn_Print Btn_Run WITH FRAME MAIN-FRAME.
      DELETE T-INSURCO.
      LI_NbrSelected  = LI_NbrSelected - 1.
      OPEN QUERY SELICO-BRW FOR EACH T-INSURCO NO-LOCK.
      FIND LAST T-INSURCO WHERE T-INSURCO.Pin = LI_Work
                          NO-LOCK NO-ERROR.
      IF AVAILABLE T-INSURCO THEN DO:
         REPOSITION SEL-BRW TO RECID RECID(T-INSURCO).
         APPLY "ENTRY" TO SELICO-BRW.
      END.
      ELSE 
         DISABLE B_DeICOAll B_DeICOOne WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeSelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeSelectAll MAIN-FRAME
ON CHOOSE OF B_DeSelectAll IN FRAME MAIN-FRAME /* << */
DO:
   FOR EACH T-SELECTED:
       DELETE T-SELECTED.
   END.
   LI_NbrSelected  = 0.
   DISABLE B_DeSelectAll B_DeSelectOne 
           WITH FRAME MAIN-FRAME.
   OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeSelectOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeSelectOne MAIN-FRAME
ON CHOOSE OF B_DeSelectOne IN FRAME MAIN-FRAME /* < */
DO:
   LC_Work = T-SELECTED.Code.
   FIND CURRENT T-SELECTED EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-SELECTED THEN DO:
      DISABLE Btn_Print WITH FRAME MAIN-FRAME.
      DELETE T-SELECTED.
      LI_NbrSelected  = LI_NbrSelected - 1.
      OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
      FIND LAST T-SELECTED WHERE T-SELECTED.Tbl_Name = ""
                              AND T-SELECTED.Code <= LC_Work NO-LOCK NO-ERROR.
      IF AVAILABLE T-SELECTED THEN DO:
         REPOSITION SEL-BRW TO RECID RECID(T-SELECTED).
         APPLY "ENTRY" TO SEL-BRW.
      END.
      ELSE 
         DISABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF LL_Running THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ICOAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ICOAll MAIN-FRAME
ON CHOOSE OF B_ICOAll IN FRAME MAIN-FRAME /* >> */
DO:
   RUN SelectAllICO.
   DISABLE Btn_Print WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ICOOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ICOOne MAIN-FRAME
ON CHOOSE OF B_ICOOne IN FRAME MAIN-FRAME /* > */
DO:
   IF NOT CAN-FIND(T-INSURCO WHERE T-INSURCO.Pin = INSURCO.Pin NO-LOCK)
      THEN DO:
      DISABLE Btn_Print WITH FRAME MAIN-FRAME.
      CREATE T-INSURCO.
      ASSIGN T-INSURCO.Pin = INSURCO.Pin
             T-INSURCO.PersonID = Person.FirstName
             LI_NbrSelected  = LI_NbrSelected + 1.
   END.
   OPEN QUERY SELICO-BRW FOR EACH T-INSURCO NO-LOCK.
   DISABLE B_ICOOne WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SelectAll MAIN-FRAME
ON CHOOSE OF B_SelectAll IN FRAME MAIN-FRAME /* >> */
DO:
   RUN SelectAll.
   DISABLE Btn_Print WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO ICO-BRW.
   APPLY "ENTRY" TO ICO-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SelectOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SelectOne MAIN-FRAME
ON CHOOSE OF B_SelectOne IN FRAME MAIN-FRAME /* > */
DO:
   IF NOT CAN-FIND(T-SELECTED WHERE T-SELECTED.Code = PRODUCT.Product NO-LOCK)
      THEN DO:
      DISABLE Btn_Print WITH FRAME MAIN-FRAME.
      CREATE T-SELECTED.
      ASSIGN T-SELECTED.Code = PRODUCT.Product
             LI_NbrSelected  = LI_NbrSelected + 1.
   END.
   OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
   DISABLE B_SelectOne WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dtclaim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dtclaim MAIN-FRAME
ON LEAVE OF dtclaim IN FRAME MAIN-FRAME /* Claim Date */
DO:
   ASSIGN dtclaim NO-ERROR.
   IF ERROR-STATUS:ERROR THEN RETURN NO-APPLY.
   IF dtclaim = ? OR dtclaim > dtto THEN DO:
      MESSAGE "Invalid Accident/Declared Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dtFrom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dtFrom MAIN-FRAME
ON LEAVE OF dtFrom IN FRAME MAIN-FRAME /* From */
DO:
   ASSIGN dtFrom NO-ERROR.
   IF ERROR-STATUS:ERROR THEN RETURN NO-APPLY.
   IF dtFrom = ? OR dtFrom > TODAY THEN DO:
      MESSAGE "Invalid Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dtTo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dtTo MAIN-FRAME
ON LEAVE OF dtTo IN FRAME MAIN-FRAME /* To */
DO:
   ASSIGN dtTo NO-ERROR.
   IF ERROR-STATUS:ERROR THEN RETURN NO-APPLY.
   IF dtTo = ? OR 
      dtTo < dtFrom THEN DO:
      MESSAGE "Cannot be < From Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME FILES-BRW
&Scoped-define SELF-NAME FILES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FILES-BRW MAIN-FRAME
ON ENTRY OF FILES-BRW IN FRAME MAIN-FRAME
DO:
  APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FILES-BRW MAIN-FRAME
ON MOUSE-SELECT-DBLCLICK OF FILES-BRW IN FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO Bn_View.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FILES-BRW MAIN-FRAME
ON VALUE-CHANGED OF FILES-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-FILES THEN DO:
      ASSIGN LC_ViewFile = T-FILES.PFullName
             Bn_View:LABEL = "View file " + T-Files.PFileName
             Bn_View:ToolTip = Gc_Dir
             Bn_View:SENSITIVE = yes.
   END.
   ELSE DO:
      ASSIGN LC_ViewFile = ""
             Bn_View:LABEL = "View file... "
             Bn_View:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ICO-BRW
&Scoped-define SELF-NAME ICO-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ICO-BRW MAIN-FRAME
ON VALUE-CHANGED OF ICO-BRW IN FRAME MAIN-FRAME
DO:
    IF AVAILABLE INSURCO THEN DO:
      ENABLE B_ICOAll WITH FRAME MAIN-FRAME.
      IF CAN-FIND(T-INSURCO WHERE T-INSURCO.Pin = INSURCO.Pin NO-LOCK) THEN
         DISABLE B_ICOOne WITH FRAME MAIN-FRAME.
      ELSE 
         ENABLE B_ICOOne WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      DISABLE B_ICOAll B_ICOOne WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE B_SelectAll B_SelectOne {&LIST-5} WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_SelectOne:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_SelectOne:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE PRODUCT THEN DO:
      ENABLE B_SelectAll WITH FRAME MAIN-FRAME.
      IF CAN-FIND(T-SELECTED WHERE T-SELECTED.Tbl_Name = "" 
                               AND T-SELECTED.Code = PRODUCT.Product NO-LOCK) THEN
         DISABLE B_SelectOne WITH FRAME MAIN-FRAME.
      ELSE 
         ENABLE B_SelectOne WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      DISABLE B_SelectAll B_SelectOne WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_ClmType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_ClmType MAIN-FRAME
ON VALUE-CHANGED OF RB_ClmType IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_ClmType.
   IF RB_ClmType = "A" THEN ASSIGN dtClaim:LABEL   = "Accident"
                                   dtClaim:TOOLTIP = "Enter Accident Date".
                       ELSE ASSIGN dtClaim:LABEL   = "Declared"
                                   dtClaim:TOOLTIP = "Enter Declared Date".
   DISPLAY dtClaim WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO dtClaim.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Type MAIN-FRAME
ON VALUE-CHANGED OF RB_Type IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_Type.

   DisABLE RB_ClmType dtClaim  WHEN Rb_Type = "P" WITH FRAME MAIN-FRAME.
   ASSIGN RB_ClmType:SENSITIVE = (Rb_Type = "C")
          dtClaim:SENSITIVE = (Rb_Type = "C")
          RB_ClmType:VISIBLE = (Rb_Type = "C")
          dtClaim:VISIBLE = (Rb_Type = "C")
          dtClaim           = TODAY
          CMsg-3:LABEL = "Policy#"
          iNbrPol:LABEL = "#Policies".
    IF Rb_Type = "C" THEN DO:
       APPLY "VALUE-CHANGED" TO RB_ClmType.
       ASSIGN iNbrPol:LABEL = "#Claims"
              CMsg-3:LABEL = "Claim#".
   END.
   ENABLE Btn_Run WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SEL-BRW
&Scoped-define SELF-NAME SEL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW MAIN-FRAME
ON ENTRY OF SEL-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE B_SelectAll B_SelectOne {&LIST-5} WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO SEL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF SEL-BRW IN FRAME MAIN-FRAME
DO:
   IF B_DeSelectOne:SENSITIVE THEN
      APPLY "CHOOSE" TO B_DeSelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW MAIN-FRAME
ON RETURN OF SEL-BRW IN FRAME MAIN-FRAME
DO:
   IF B_DeSelectOne:SENSITIVE THEN
      APPLY "CHOOSE" TO B_DeSelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW MAIN-FRAME
ON VALUE-CHANGED OF SEL-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-SELECTED THEN DO:
      ENABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-FRAME.
      FIND PRODUCT WHERE PRODUCT.Product = T-SELECTED.Code NO-LOCK NO-ERROR.
      IF AVAILABLE PRODUCT THEN DO:
         ASSIGN Sel-BRW:TOOLTIP = PRODUCT.Prod_Desc.
      END.
   END.
   ELSE DO:
      DISABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SELICO-BRW
&Scoped-define SELF-NAME SELICO-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SELICO-BRW MAIN-FRAME
ON ENTRY OF SELICO-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE B_SelectAll B_SelectOne {&LIST-5} WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO SEL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SELICO-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF SELICO-BRW IN FRAME MAIN-FRAME
DO:
   IF B_DeSelectOne:SENSITIVE THEN
      APPLY "CHOOSE" TO B_DeSelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SELICO-BRW MAIN-FRAME
ON RETURN OF SELICO-BRW IN FRAME MAIN-FRAME
DO:
   IF B_DeSelectOne:SENSITIVE THEN
      APPLY "CHOOSE" TO B_DeSelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SELICO-BRW MAIN-FRAME
ON VALUE-CHANGED OF SELICO-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-INSURCO THEN DO:
      ENABLE B_DeICOAll B_DeICOOne WITH FRAME MAIN-FRAME.
         ASSIGN SELICO-BRW:TOOLTIP = T-INSURCO.PersonID.
   END.
   ELSE DO:
      DISABLE B_DeICOAll B_DeICOOne WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME FILES-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


ASSIGN FRAME Main-Frame:TITLE = FRAME Main-FRAME:TITLE + 
                        Fill(" ",20) + GC_UserID + "/" + GC_STATION +
                        Fill(" ",20) + STRING(TODAY, "99/99/9999") + "-" + STRING(TIME, "HH:MM").
/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   LI_NbrSelected = 0.
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.

   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO RB_Type.
   APPLY "ENTRY" TO MAIN-BRW. 

   WAIT-FOR CHOOSE OF B_Done.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AssignList MAIN-FRAME 
PROCEDURE AssignList :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME Main-FRAME:
    ASSIGN LC_ProdList = ""
           dtFrom dtTo
           RB_Type.
    FOR EACH T-SELECTED NO-LOCK:
        LC_ProdList = LC_ProdList + "," + T-SELECTED.Code.
    END.
    IF LC_ProdList = "" THEN DO:
       MESSAGE "No Product was Selested!" SKIP
               "Please Select Product(s) and Retry" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
    LC_ProdList = SUBSTR(LC_ProdList,2).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CaptureClaim MAIN-FRAME 
PROCEDURE CaptureClaim :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR inx             AS INT NO-UNDO.

Get-Claim:                      
DO WITH FRAME Main-FRAME:
   ASSIGN cFileName = GC_Dir + "FacClaims.csv"
          iNbrPol   =   0.

   OUTPUT STREAM OUT-STREAM TO VALUE(cFileName).
   ASSIGN cMsg2 = ""
          cMsg1  = "Exporting Facultative Claims, Please wait...".
   DISPLAY cMsg1 iNbrPol cMsg2 WITH FRAME MAIN-FRAME.
   SESSION:SET-WAIT-STATE ("GENERAL").

   RUN Set_Widget_Property(NO).
   RUN CreateTemp.
   IF NOT CAN-FIND(FIRST T-SUBFYL NO-LOCK) THEN RETURN "".
   RUN ExportHdrCl.

   FOR EACH T-SUBFYL  NO-LOCK,
       EACH POLCOM WHERE POLCOM.Pol_SerNo  = T-SUBFYL.Pol_SerNo 
                    AND  POLCOM.Fac_Share > 0 NO-LOCK,
       EACH PERSONS FIELDS (PERSONS.FirstName PERSONS.Father PERSONS.Family) WHERE PERSONS.Pin  = POLCOM.PIN NO-LOCK:

       /*IF NOT CAN-FIND(FIRST FACESS WHERE FACESS.Pol_SerNo = T-SUBFYL.Pol_SerNo NO-LOCK) THEN NEXT. */

       FOR EACH Claims  WHERE CLAIMS.product = POLCOM.Product
                        AND CLAIMS.Policy_No = POLCOM.Policy_no
                        AND CLAIMS.POL_SERNO = POLCOM.POL_SERNO
                        AND (IF RB_ClmType = "A" THEN CLAIMS.DateDeclared ELSE CLAIMS.DateOccured)  <= dtclaim
                      NO-LOCK:
            IF NOT CAN-FIND(FIRST claimdet WHERE claimdet.claimSerNo = Claims.claimSerNo
                               AND (Claimdet.RecType > "1") NO-LOCK) THEN NEXT. 
            
            PROCESS EVENTS.
            IF LL_Stopped THEN LEAVE.
            ASSIGN CMsg-3       = CLAIMS.Sub_Journal + "/" + string(CLAIMS.ClaimYear) + "/" + trim(string(CLAIMS.ClaimNo,">>>>>>>9"))
                   Rec_Found  = NO
                   inx          = INDEX(CLAIMS.WordIdx,"TC$")
                   LC_Old_Claim = IF inx > 0 THEN Entry(1,Substr(CLAIMS.WordIdx, inX + 3)," ") ELSE "".
            LC_Old_Policy = Get-Old-Policy(POLCOM.Product, POLCOM.Policy_no).

            RUN GetFacClaim.
            IF Rec_Found THEN DO:
               ASSIGN LI_Nbr   = LI_NBR + 1
                      iNbrPol  = iNbrPol + 1.
               RUN Synchronize(LI_NBR). 
            END.
      END. /* of for each Claims */

    END. /* of for each T-SUBFYL */

  OUTPUT STREAM OUT-STREAM CLOSE.
  RUN UpdateFiles(cFileName).
 
  RUN Set_Widget_Property(YES).
  SESSION:SET-WAIT-STATE ("").

  cMsg1  = "End Of Processing...".
  cMsg2  = "................" + Trim(STRING(iNbrPol,">>>>>9")) + " Records Proced .....".
  DISPLAY cMsg1 cMsg2 iNbrPol WITH FRAME MAIN-FRAME.
END.  /* DO WITH FRAME */
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CapturePolicy MAIN-FRAME 
PROCEDURE CapturePolicy :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

Get-Policy:                      
DO WITH FRAME Main-FRAME:

   ASSIGN cFileName = GC_Dir + "FacPolicy.csv"
          iNbrPol   =   0.

   OUTPUT STREAM Out-STREAM TO VALUE(cFileName).
   ASSIGN cMsg2 = ""
          cMsg1  = "Exporting Facultative Premium, Please wait...".
   DISPLAY cMsg1 iNbrPol cMsg2 WITH FRAME MAIN-FRAME.
   SESSION:SET-WAIT-STATE ("GENERAL").
   RUN Set_Widget_Property(NO).
   RUN ExportHdrPr.
   FOR EACH SUBFYL    WHERE SUBFYL.Issued         >= dtFrom
                        AND SUBFYL.Issued         <= dtTo
                        and LOOKUP(SUBFYL.Product, LC_ProdList) > 0 NO-LOCK,
       EACH POLCOM FIELDS (Polcom.Policy_no Polcom.Pol_Serno Polcom.Inception Polcom.Expiry 
                           POLCOM.STATUS_CODE POLCOM.Policy_Seq POLCOM.PolicyName)
                      WHERE POLCOM.Pol_SerNo  = SUBFYL.POL_SERNO 
                        AND POLCOM.Fac_Share  > 0 NO-LOCK,
       EACH PERSONS FIELDS (PERSONS.FirstName PERSONS.Father PERSONS.Family) WHERE PERSONS.Pin  = SUBFYL.PIN NO-LOCK:
         /*   IF NOT CAN-FIND(FIRST FACESS WHERE FACESS.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK) THEN NEXT. */
            
            PROCESS EVENTS.
            IF LL_Stopped THEN LEAVE.
            IF (SUBFYL.SUB_TYPE  = "7" AND POLCOM.Status_Code = "C")
                  OR (SUBFYL.FC_NET <= 0 AND POLCOM.STATUS_CODE   = "C") 
                  OR SUBFYL.SUB_TYPE = "6" 
                THEN ASSIGN LC_TYPE = "Cancel.".
                Else ASSIGN LC_TYPE = "Add".
            /*
            CREATE T-Policy.
            ASSIGN     T-Policy.T-IssueDate  = STRING(SUBFYL.Issued,"99/99/9999") 
                       T-Policy.T-Type       = LC_TYPE
                       T-Policy.T-product    = SUBFYL.Product 
                       T-Policy.T-Policy     = SUBFYL.Policy_No
                       T-Policy.T-Pol_SerNo  = SUBFYL.Pol_SerNo
                       T-Policy.T-EndNo      = SUBFYL.Endors_No
                       T-Policy.T-PIN        = SUBFYL.PIN
                       T-Policy.T-Holder     = PERSONS.FirstName + " " + Trim(PERSONS.Father + " " + PERSONS.Family)
                       T-Policy.T-Inception  = STRING(SUBFYL.Inception,"99/99/9999") 
                       T-Policy.T-Expiry     = STRING(SUBFYL.Expiry,"99/99/9999") 
                       T-Policy.T-FCNet      = SUBFYL.FC_Net
                       T-Policy.T-LCNet      = SUBFYL.LC_Net.
            */
            ASSIGN CMsg-3        = SUBFYL.Product + "/" + TRIM(STRING(subfyl.Policy_no,">>>>>>9"))
                   Rec_Found     = NO
                   LC_Old_Policy = Get-Old-Policy(SUBFYL.Product, subfyl.Policy_no).
            RUN GetFacPrem.
            IF Rec_Found THEN DO:
               ASSIGN LI_Nbr   = LI_NBR + 1
                      iNbrPol  = iNbrPol + 1.
               RUN Synchronize(LI_NBR). 
            END.

      END. /* of for each Subfyl */
    /*
OUTPUT TO C:\ims\T-Policy.txt.
FOR EACH T-Policy NO-LOCK :
    EXPORT T-Policy.
END.
Output Close.
*/
 OUTPUT STREAM OUT-STREAM CLOSE.
 RUN UpdateFiles(cFileName).
 
 RUN Set_Widget_Property(YES).
 SESSION:SET-WAIT-STATE ("").
 cMsg1  = "End Of Processing...".
 cMsg2  = "................" + Trim(STRING(iNbrPol,">>>>>9")) + " Records Proced .....".
 DISPLAY cMsg1 cMsg2 iNbrPol WITH FRAME MAIN-FRAME.
 END.  /* DO WITH FRAME */
 RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateTemp MAIN-FRAME 
PROCEDURE CreateTemp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-FRAME:
   FOR EACH SUBFYL    WHERE SUBFYL.Issued         >= dtFrom
                        AND SUBFYL.Issued         <= dtTo
                        and LOOKUP(SUBFYL.Product, LC_ProdList) > 0 NO-LOCK:
       FIND T-SUBFYL WHERE T-SUBFYL.Pol_SerNo = SUBFYL.Pol_SerNo NO-ERROR.
       IF NOT AVAILABLE T-SUBFYL THEN DO:
          CREATE T-SUBFYL.
          ASSIGN T-SUBFYL.Pol_SerNo = SUBFYL.Pol_SerNo
                 T-SUBFYL.Endors_No = SUBFYL.Endors_No.
       END.
   END.
   OUTPUT TO c:\ims\T-SUBFYL.txt.
   FOR EACH t-subfyl NO-LOCK:
       EXPORT t-subfyl.
   END.
   OUTPUT CLOSE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME  _DEFAULT-DISABLE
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
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE dummy MAIN-FRAME 
PROCEDURE dummy :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*
DEF VAR LC_TYPE          AS CHAR NO-UNDO.
DEF VAR LI_Nbr           AS INT NO-UNDO.

MAIN-LOOP:                      
DO WITH FRAME Main-FRAME:
   ASSIGN dtFrom dtTo
          RB_Type.
   ASSIGN LI_WORK = NUM-ENTRIES(LC_PRODLIST).
    DO iX = 1 TO LI_WORK:
        LC_Product = ENTRY(iX, LC_ProdList).
        FOR EACH SUBFYL    WHERE SUBFYL.Issued         >= dtFrom
                             AND SUBFYL.Issued         <= dtTo
                             AND SUBFYL.Product         = LC_Product NO-LOCK,
            EACH POLCOM    WHERE POLCOM.Pol_SerNo       = SUBFYL.POL_SERNO NO-LOCK,
            EACH PERSONS FIELDS (PERSONS.FirstName PERSONS.Father PERSONS.Family) WHERE PERSONS.Pin  = SUBFYL.PIN NO-LOCK:
                                                           
                IF (SUBFYL.SUB_TYPE  = "7" AND POLCOM.Status_Code = "C")
                  OR (SUBFYL.FC_NET <= 0 AND POLCOM.STATUS_CODE   = "C") 
                  OR SUBFYL.SUB_TYPE = "6" 
                THEN ASSIGN LC_TYPE = "Cancel.".
                Else ASSIGN LC_TYPE = "Add".

                CREATE T-Policy.
                ASSIGN T-Policy.T-IssueDate  = STRING(SUBFYL.Issued,"99/99/9999") 
                       T-Policy.T-Type       = LC_TYPE
                       T-Policy.T-product    = SUBFYL.Product 
                       T-Policy.T-Policy     = SUBFYL.Policy_No
                       T-Policy.T-Pol_SerNo  = SUBFYL.Pol_SerNo
                       T-Policy.T-EndNo      = SUBFYL.Endors_No
                       T-Policy.T-PIN        = SUBFYL.PIN
                       T-Policy.T-Holder     = PERSONS.FirstName + " " + Trim(PERSONS.Father + " " + PERSONS.Family)
                       T-Policy.T-Inception  = STRING(SUBFYL.Inception,"99/99/9999") 
                       T-Policy.T-Expiry     = STRING(SUBFYL.Expiry,"99/99/9999") 
                       T-Policy.T-FCNet      = SUBFYL.FC_Net
                       T-Policy.T-LCNet      = SUBFYL.LC_Net.
            ASSIGN LI_Nbr   = LI_NBR + 1.
            RUN SetProgressBar(LI_NBR).                         
        END.
    END. /* DO LOOP*/

END.  /* DO WITH FRAME */
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME  _DEFAULT-ENABLE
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
  DISPLAY RB_Type RB_ClmType iNbrPol 
      WITH FRAME MAIN-FRAME.
  ENABLE SEL-BRW MAIN-BRW B_Done RB_Type dtFrom dtTo ICO-BRW SELICO-BRW Btn_Run 
         FILES-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportFacClaim MAIN-FRAME 
PROCEDURE ExportFacClaim :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LD_ComAmt       AS DEC NO-UNDO.
DO WITH FRAME MAIN-FRAME:
       ASSIGN LD_ComAmt = Round(Facess.CededPrem * Facess.ComRate / 100,2).   
       EXPORT STREAM Out-STREAM DELIMITER ","
              Claims.Product
              Polcom.Policy_no
              Polcom.Endors_No
              LC_Old_Policy
              STRING(Polcom.Inception,"99/99/9999")
              STRING(Polcom.Expiry,"99/99/9999") 
              TRIM(STRING(Claims.PIN,">>>>>>>9"))
              PERSONS.FirstName + " " + Trim(PERSONS.Father + " " + PERSONS.Family)
              CLAIMS.Sub_Journal + "/" + string(CLAIMS.ClaimYear) + "/" + trim(string(CLAIMS.ClaimNo,">>>>>>>9"))  
              LC_Old_Claim
              LC_Type
              STRING(CLAIMS.DateDeclared ,"99/99/9999")
              STRING(CLAIMS.DateOccured ,"99/99/9999")
              String(LD_ClmAmt,"->>>,>>>,>>9.99<") 
              LC_UnpStatus
              LC_PaidDate
              TRIM(STRING(Facess.PIN,">>>>>>>9")) 
              B-PERSONS.FirstName + " " + Trim(B-PERSONS.Father + " " + B-PERSONS.Family)
              string(Facess.CededPct,">>9.99<")
              string(Facess.CededPrem,"->>>,>>>,>>9.99<")
              ENTRY(1,Facess.SARList)
              string(Facess.ComRate,">>9.99<")
              String(LD_ComAmt,"->>>,>>>,>>9.99<")
              String((Facess.CededPrem - LD_ComAmt),"->>>,>>>,>>9.99<")
              Facess.ConfirmRef
              Polcom.PolicyName
              .
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportFacPrem MAIN-FRAME 
PROCEDURE ExportFacPrem :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LD_ComAmt       AS DEC NO-UNDO.
DO WITH FRAME MAIN-FRAME:
       ASSIGN LD_ComAmt = Round(Facess.CededPrem * Facess.ComRate / 100,2).
       EXPORT STREAM Out-STREAM DELIMITER ","
              SUBFYL.Product
              POLCOM.Policy_No
              SUBFYL.Endors_No
              LC_Old_Policy
              TRIM(STRING(SUBFYL.PIN,">>>>>>>9")) 
              PERSONS.FirstName + " " + Trim(PERSONS.Father + " " + PERSONS.Family)
              LC_TYPE
              STRING(SUBFYL.Issued,"99/99/9999")
              STRING(SUBFYL.Inception,"99/99/9999")
              STRING(SUBFYL.Expiry,"99/99/9999") 
              String(SUBFYL.LC_Net,"->>>,>>>,>>9.99<")
              TRIM(STRING(Facess.PIN,">>>>>>>9"))
              B-PERSONS.FirstName + " " + Trim(B-PERSONS.Father + " " + B-PERSONS.Family)
              String(Facess.CededPct,">>9.99<")
              String(Facess.CededPrem,"->>>,>>>,>>9.99<")
              ENTRY(1,Facess.SARList)
              String(Facess.ComRate,">>9.99<")
              String(LD_ComAmt,"->>>,>>>,>>9.99<")
              String((Facess.CededPrem - LD_ComAmt),"->>>,>>>,>>9.99<")
              Facess.ConfirmRef
              Polcom.PolicyName
              .
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportHdrCl MAIN-FRAME 
PROCEDURE ExportHdrCl :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
   EXPORT STREAM Out-STREAM DELIMITER ","
       "Product"
       "Policy_No"
       "End#"
       "Old Policy#"
       "Inception"
       "Expiry"
       "Cl/Pin"
       "Client Name"
       "Claim No"
       "Old Claims No"
       "Type"
       "Declared"
       "Occured On"
       "Claim Amt."
       "Status"
       "Piad Date"
       "R/I Pin"
       "Reinsurance Company"
       "Share%"
       "REI Premium"
       "Sum Insured"
       "Our Comm%"
       "Comm. Amt."
       "REI Net"
       "Reference"
       "Policy Name"
        .
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportHdrPr MAIN-FRAME 
PROCEDURE ExportHdrPr :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
    EXPORT STREAM Out-STREAM DELIMITER ","
           "Product"
           "Policy_No"
           "End#"
           "Old Polciy#"
           "CL/Pin"
           "Client Name"
           "Type"
           "Issued"
           "Inception"
           "Expiry"
           "Net Premium"
           "R/I Pin"
           "Reinsurance Company"
           "Share%"
           "REI Premium"
           "Sum Insured"
           "Our Comm%"
           "Comm. Amt."
           "REI Net"
           "Reference"
           "Policy Name"
              .
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Get-Unpaid MAIN-FRAME 
PROCEDURE Get-Unpaid :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR cRefercode  AS CHAR NO-UNDO.
DEF VAR iSerialNo   AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
        /* POLCOM.Src_of_Bus = "0"  (Direct Business) */
        CASE CLAIMDET.RecType:
             WHEN "2" OR WHEN "3" THEN cReferCode = "PCF#".
             WHEN "4" THEN cReferCode = (IF POLCOM.Src_of_Bus = "0" THEN "CPD#" ELSE "CPA#").
             WHEN "5" THEN cReferCode = (IF POLCOM.Src_of_Bus = "0" THEN "CRD#" ELSE "CRA#").
        END CASE.
        
        IF CLAIMDET.CancelSerial = 0 THEN
           ASSIGN iSerialNo = CLAIMDET.ClaimSerial.
        ELSE
           ASSIGN iSerialNo = (IF CLAIMDET.Cancelled  THEN CLAIMDET.ClaimSerial
                                                      ELSE CLAIMDET.CancelSerial).

        FIND UNPAID WHERE UNPAID.ReferCode = cReferCode
                      AND UNPAID.SerialNo  = iSerialNo NO-LOCK NO-ERROR.
        IF NOT AVAILABLE UNPAID THEN RETURN "".
        LC_PaidDate  = IF UNPAID.PaidDate <> ? THEN STRING(UNPAID.PaidDate,"99/99/9999") ELSE "".
        CASE UNPAID.Prm_Status: 
                WHEN "P" THEN ASSIGN LC_UnpStatus = " Paid".
                WHEN "W" THEN ASSIGN LC_UnpStatus = " Waiting".
                WHEN "C" THEN ASSIGN LC_UnpStatus = " Cancelled".
                WHEN "U" THEN ASSIGN LC_UnpStatus = " UnPaid".
        END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE getclaims MAIN-FRAME 
PROCEDURE getclaims :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR inx             AS INT NO-UNDO.
/*
Get-Claim:                      
DO WITH FRAME Main-FRAME:
   ASSIGN cFileName = GC_Dir + "FacClaims.txt"
          iNbrPol   =   0.

   OUTPUT STREAM OUT-STREAM TO VALUE(cFileName).
   ASSIGN cMsg2 = ""
          cMsg1  = "Exporting Facultative Claims, Please wait...".
   DISPLAY cMsg1 iNbrPol cMsg2 WITH FRAME MAIN-FRAME.
   SESSION:SET-WAIT-STATE ("GENERAL").

   RUN Set_Widget_Property(NO).
   RUN ExportHdrCl.
   FOR EACH SUBFYL    WHERE SUBFYL.Issued         >= dtFrom
                        AND SUBFYL.Issued         <= dtTo
                        and LOOKUP(SUBFYL.Product, LC_ProdList) > 0 NO-LOCK,
       EACH POLCOM FIELDS (Polcom.Policy_no Polcom.Pol_Serno Polcom.Inception Polcom.Expiry POLCOM.STATUS_CODE PolCom.Src_Of_Bus)
                               WHERE POLCOM.Pol_SerNo       = SUBFYL.POL_SERNO NO-LOCK,
       EACH PERSONS FIELDS (PERSONS.FirstName PERSONS.Father PERSONS.Family) WHERE PERSONS.Pin  = SUBFYL.PIN NO-LOCK:

       IF NOT CAN-FIND(FIRST FACESS WHERE FACESS.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK) THEN NEXT. 
       FOR EACH Claims  WHERE CLAIMS.product =  SUBFYL.Product
                      AND CLAIMS.Policy_No = subfyl.Policy_no
                      AND CLAIMS.POL_SERNO = SUBFYL.POL_SERNO
                      AND CLAIMS.ClaimStatus > "1"
                      AND (IF RB_ClmType = "A" THEN CLAIMS.DateDeclared ELSE CLAIMS.DateOccured)  >= dtclaim
                      NO-LOCK
           BREAK BY SUBFYL.POL_SERNO:
           
            IF NOT CAN-FIND(FIRST B-claimdet WHERE B-claimdet.claimSerNo = Claims.claimSerNo
                               AND (B-Claimdet.RecType = "4" OR B-Claimdet.RecType = "5") NO-LOCK) THEN NEXT. 
            
            PROCESS EVENTS.
            IF LL_Stopped THEN LEAVE.
            ASSIGN inx          = INDEX(CLAIMS.WordIdx,"TC$")
                   LC_Old_Claim = IF inx > 0 THEN Entry(1,Substr(CLAIMS.WordIdx, inX + 3)," ") ELSE "".
            LC_Old_Policy = Get-Old-Policy(SUBFYL.Product, subfyl.Policy_no).
            RUN GetFacClaim.

            ASSIGN LI_Nbr   = LI_NBR + 1
                   iNbrPol  = iNbrPol + 1.
            RUN Synchronize(LI_NBR).   
      END. /* of for each Claims */

    END. /* of for each Subfyl */

  OUTPUT STREAM OUT-STREAM CLOSE.
  RUN UpdateFiles(cFileName).
 
  RUN Set_Widget_Property(YES).
  SESSION:SET-WAIT-STATE ("").

  cMsg1  = "End Of Processing...".
  cMsg2  = "................" + Trim(STRING(iNbrPol,">>>>>9")) + " Records Proced .....".
  DISPLAY cMsg1 cMsg2 iNbrPol WITH FRAME MAIN-FRAME.
END.  /* DO WITH FRAME */
*/
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetCodes MAIN-FRAME 
PROCEDURE GetCodes :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER PC_Table    AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Code     AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER ReturnVar   AS CHAR NO-UNDO.


ReturnVar = "".

FIND CODES WHERE CODES.Tbl_Name = PC_Table
             AND CODES.Code     = PC_Code NO-LOCK NO-ERROR.

IF NOT AVAILABLE CODES THEN DO:
   ReturnVar = "*** ERROR ***".
END.
ELSE Do:
     ASSIGN ReturnVar = CODES.Eng_Full .
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetFacClaim MAIN-FRAME 
PROCEDURE GetFacClaim :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
   FOR each claimdet WHERE claimdet.claimSerNo  = Claims.claimSerNo
                      AND Claimdet.RecType > "1"  NO-LOCK,
        EACH FACESS WHERE FACESS.Pol_SerNo = T-SUBFYL.Pol_SerNo
                     AND FACESS.CSerNo    = claimdet.claimSerial
                     AND FACESS.CSign  > 5 NO-LOCK,
       EACH T-Insurco WHERE  T-Insurco.Pin  = Facess.PIN NO-LOCK,
       EACH B-PERSONS FIELDS (B-PERSONS.FirstName B-PERSONS.Father B-PERSONS.Family) 
                      WHERE B-PERSONS.Pin  = Facess.PIN NO-LOCK:
            
            ASSIGN LC_UnpStatus = ""
                   LC_PaidDate  = ""
                   Rec_Found  = YES
                   LD_ClmAmt = CLAIMDET.LC_Amount
                   LC_TYPE   = ENTRY(INTEGER(CLAIMDET.RecType),",X/Fees,L/Fees,Payment,Recovery").

            RUN Get-Unpaid.
            RUN ExportFacClaim.
   END.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetFacPrem MAIN-FRAME 
PROCEDURE GetFacPrem :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iCSerno   LIKE FACESS.CSerNo NO-UNDO.
IF SUBFYL.Endors_No = 0 THEN iCSerNo = (POLCOM.Policy_Seq * 100).
                        ELSE iCSerNo = SUBFYL.Endors_No.
DO WITH FRAME MAIN-FRAME:
   FOR EACH FACESS WHERE FACESS.Pol_SerNo = SUBFYL.Pol_SerNo
                      AND FACESS.CSerNo = iCSerNo
                      AND FACESS.CSign  < 7  NO-LOCK,
       EACH T-Insurco WHERE  T-Insurco.Pin  = Facess.PIN NO-LOCK,
       EACH B-PERSONS FIELDS (B-PERSONS.FirstName B-PERSONS.Father  B-PERSONS.Family) WHERE B-PERSONS.Pin  = Facess.PIN NO-LOCK:
       RUN ExportFacPrem.
       Rec_Found     = YES.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SelectAll MAIN-FRAME 
PROCEDURE SelectAll :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LI_NbrSelected  = 0.
   GET FIRST MAIN-BRW NO-LOCK.
   DO WHILE AVAILABLE PRODUCT:
      IF NOT CAN-FIND(T-SELECTED WHERE T-SELECTED.Tbl_Name = "" 
                                   AND T-SELECTED.Code = PRODUCT.Product NO-LOCK)
         THEN DO:
         CREATE T-SELECTED.
         ASSIGN T-SELECTED.Code = PRODUCT.Product
                T-SELECTED.Eng_Full = PRODUCT.Prod_Desc
                LI_NbrSelected  = LI_NbrSelected + 1.
      END.
      GET NEXT MAIN-BRW NO-LOCK.
   END.
   OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SelectAllICO MAIN-FRAME 
PROCEDURE SelectAllICO :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LI_NbrSelected  = 0.
   GET FIRST ICO-BRW NO-LOCK.
   DO WHILE AVAILABLE InsurCO:
      IF NOT CAN-FIND(T-InsurCO WHERE T-InsurCO.Pin = InsurCO.Pin NO-LOCK)
         THEN DO:
         CREATE T-InsurCO.
         ASSIGN T-InsurCO.Pin = InsurCO.Pin
                T-INSURCO.PersonID = Person.FirstName
                LI_NbrSelected  = LI_NbrSelected + 1.
      END.
      GET NEXT ICO-BRW NO-LOCK.
   END.
   OPEN QUERY SELICO-BRW FOR EACH T-InsurCO NO-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND FIRST SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN DO:
      MESSAGE "Could Not Find Company:" GC_CoNo "System Record!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.

   ASSIGN dtFrom       = DATE(1,1,YEAR(TODAY))
          dtTo         = TODAY.
   DISPLAY dtFrom  dtTo.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Set_Widget_Property MAIN-FRAME 
PROCEDURE Set_Widget_Property :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER ON_OFF  AS LOGICAL NO-UNDO.
DEF VAR Onn      AS LOGICAL INIT YES NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF ON_OFF <> Onn  THEN
            ENABLE  Bn_Stop WITH FRAME MAIN-FRAME.
   ELSE    DisABLE  Bn_Stop WITH FRAME MAIN-FRAME.
   ASSIGN Btn_Run:SENSITIVE = ON_OFF
          RB_Type:SENSITIVE = ON_OFF
          dtFrom:SENSITIVE  = ON_OFF
          dtTo:SENSITIVE    = ON_OFF
          MAIN-BRW:SENSITIVE    = ON_OFF
          SEL-BRW:SENSITIVE     = ON_OFF 
          B_SelectOne:SENSITIVE  = ON_OFF 
          B_DeSelectOne:SENSITIVE  = ON_OFF 
          B_SelectAll:SENSITIVE = ON_OFF 
          B_DeSelectAll:SENSITIVE  = ON_OFF
          B_ICOOne:SENSITIVE  = ON_OFF 
          B_DeICOOne:SENSITIVE  = ON_OFF 
          B_ICOAll:SENSITIVE = ON_OFF 
          B_DeICOAll:SENSITIVE  = ON_OFF.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE StopProcess MAIN-FRAME 
PROCEDURE StopProcess :
DO WITH FRAME MAIN-FRAME:
   LL_Stopped = no.
   MESSAGE "ATTENTION" GC_UserID + "," SKIP(1)
           "This will STOP the Process and" SKIP
           "  Delete All Extracted Data." SKIP(1)
           "Sure you want to Stop this Process?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Stopped.
    IF LL_Stopped THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Synchronize MAIN-FRAME 
PROCEDURE Synchronize :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR PB_NRecords                 AS INT.
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.

DO WITH FRAME Main-Frame:
   IF iIncrementValue = 0 THEN
      ASSIGN cMsg2   = "Wait..."
             PB_NRecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue.
      
      cMsg2 = cMsg2 + ">".
      DISPLAY cMsg2 CMsg-3.
      IF LENGTH(cMsg2) > 65 THEN 
         cMsg2 = "".
      
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateFiles MAIN-FRAME 
PROCEDURE UpdateFiles :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_FileName AS CHAR NO-UNDO.
DEF VAR LC_File AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Work = R-INDEX(PC_FileName, "\").
   IF LI_Work > 0 THEN
      LC_File = SUBSTR(PC_FileName, LI_Work + 1).
   ELSE
      LC_File = PC_FileName.
   FIND T-Files WHERE T-Files.PFileName = LC_File NO-LOCK NO-ERROR.
   IF NOT AVAILABLE T-Files THEN DO:
      CREATE T-Files.
      ASSIGN T-Files.PFileName = LC_File
             T-Files.PFullName = PC_FileName.
   END.
   ASSIGN T-Files.Ctr   = iNbrPol.
   OPEN QUERY FILES-BRW FOR EACH T-FILES NO-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION Get-Old-Policy MAIN-FRAME 
FUNCTION Get-Old-Policy RETURNS CHARACTER
  ( P_Prod  AS CHAR, P_Policy_No AS INT ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
    DEF VAR RETURN_Var  AS CHAR NO-UNDO INIT "".

    FIND POLPORTF WHERE POLPORTF.Product = P_Prod 
                    AND POLPORTF.Policy_No = P_Policy_No NO-LOCK NO-ERROR.
    IF AVAILABLE POLPORTF THEN
                  RETURN_Var =  POLPORTF.SourcePolicyNo.    
    RETURN RETURN_Var.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

