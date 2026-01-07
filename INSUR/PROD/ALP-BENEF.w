&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Frame 
/*------------------------------------------------------------------------
       File: Insur\Prod\MedicDpn.W
Description: Individual Medical Insurance Dependant Data Entry
 Parameters: BUFFER POLCOM
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */


&SCOPED-DEFINE DIALOGBOX        YES
&SCOPED-DEFINE PRODUCT-TABLE    SMAALP

&SCOPED-DEFINE GET-BENEFICIARY  yes
&SCOPED-DEFINE MAX-CHAR-SIZE    800
&SCOPED-DEFINE MAX-NBR-LINES    20

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           SMAALP
&SCOPED-DEFINE MAIN-TABLE       POLCOM
/* &SCOPED-DEFINE CAPS-LIST     */
&SCOPED-DEFINE RETURN-LIST      rs-opt
&SCOPED-DEFINE PRE-RUN          DisplayFields
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE

&SCOPED-DEFINE RELAT-LBL        " Relation: "
&SCOPED-DEFINE DOB-LBL          (IF PERSONS.COR_LANG = "1" THEN " NEE LE: " ELSE " Born on: ")
&SCOPED-DEFINE SHARE-LBL        (IF PERSONS.COR_LANG = "1" THEN " Pct: " ELSE " With Share: ")

{incl\TM-InitX.i}
{incl\GetProg.i}

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEFINE SHARED TEMP-TABLE T-ALPDPND  NO-UNDO LIKE ALPDPND.
 DEFINE SHARED TEMP-TABLE T-POLSPCL  NO-UNDO LIKE POLSPCL.
 DEFINE SHARED TEMP-TABLE TT-POLSPCL NO-UNDO LIKE POLSPCL.
 DEF INPUT          PARAMETER P_Action      AS CHAR NO-UNDO.
 DEF                PARAMETER BUFFER POLCOM FOR POLCOM.
 DEF INPUT          PARAMETER P_EDUCT       AS LOG NO-UNDO.
 DEF INPUT-OUTPUT   PARAMETER PC_rsopt      AS CHAR NO-UNDO.
 DEF INPUT-OUTPUT   PARAMETER PL-Irrecv     AS LOG  NO-UNDO.
&ELSE
 DEF NEW SHARED VAR lMainFleet          AS LOG NO-UNDO.
 DEF NEW SHARED VAR lFleetMbr           AS LOG NO-UNDO.
 DEF NEW SHARED VAR cFleetMain          AS CHAR NO-UNDO.
 DEF NEW SHARED VAR cFleetStr           AS CHAR NO-UNDO.
 DEF NEW SHARED VAR iFleetStrNo         AS INT NO-UNDO.
 DEF VAR ENTITY-RECID  AS RECID         NO-UNDO.
 DEFINE NEW SHARED TEMP-TABLE T-ALPDPND  NO-UNDO LIKE ALPDPND.
 DEFINE NEW SHARED TEMP-TABLE T-POLSPCL  NO-UNDO LIKE POLSPCL.
 DEFINE NEW SHARED TEMP-TABLE TT-POLSPCL NO-UNDO LIKE POLSPCL.
 DEF VAR P_Action      AS CHAR INIT "EDIT"  NO-UNDO.
 DEF VAR P_EDUCT       AS LOG               NO-UNDO.
 DEF VAR PC_rsopt      AS CHAR              NO-UNDO.
 DEF VAR PL-Irrecv     AS LOG               NO-UNDO.
 
 FIND FIRST POLCOM WHERE POLCOM.PRODUCT = "VUP" NO-ERROR.
 IF AVAILABLE POLCOM THEN ENTITY-RECID = RECID(POLCOM).
                     ELSE ENTITY-RECID = ?.
 FIND SMAALP OF POLCOM NO-LOCK NO-ERROR.
 ASSIGN PC_rsopt  = (IF smaalp.BenfType = "" THEN "F" ELSE smaalp.BenfType)
        PL-Irrecv = smaalp.benfcvbl.
 FOR EACH ALPDPND WHERE ALPDPND.POL_SERNO = POLCOM.POL_SERNO NO-LOCK:
     CREATE T-ALPDPND.
     BUFFER-COPY ALPDPND TO T-ALPDPND.
     P_EDUCT = YES.
 END.
 DO TRANSACTION:
    FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                   AND POLSPCL.RecType     = "8"   /* Beneficiary */
                   AND POLSPCL.RecNo       = 1 NO-LOCK NO-ERROR.
    IF AVAILABLE POLSPCL THEN DO:
       CREATE T-POLSPCL.
       BUFFER-COPY POLSPCL TO T-POLSPCL.
    END.
    FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                   AND POLSPCL.RecType     = "T"   /* Beneficiary */
                   AND POLSPCL.RecNo       = 1 NO-LOCK NO-ERROR.
    IF AVAILABLE POLSPCL THEN DO:
       CREATE TT-POLSPCL.
       BUFFER-COPY POLSPCL TO TT-POLSPCL.
    END.
 END.
 
&ENDIF
DEF VAR PL_Cancel   AS LOG                 NO-UNDO.

DEF VAR LL_Error         AS LOG   NO-UNDO.
DEF VAR LI_Error         AS INT   NO-UNDO.
DEF VAR LL_Enable        AS LOG   NO-UNDO.
DEF VAR i                AS INT   NO-UNDO.
DEF VAR LR_RecID AS RECID NO-UNDO.

DEF BUFFER B-PERSONS FOR PERSONS.
DEF BUFFER B-POLCOM  FOR POLCOM.
DEF BUFFER I-ALPINS  FOR ALPINS.
DEF BUFFER I-PERSONS FOR PERSONS.



DEFINE TEMP-TABLE T-benef NO-UNDO
       FIELD bf-key    as int  LABEL "Seq."      FORMAT ">9"
       FIELD bf-Name  AS CHAR LABEL "Name"       FORMAT "X(57)"
       FIELD bf-relat  AS CHAR LABEL "Relation"  FORMAT "X(10)"
       FIELD bf-dob    AS DATE LABEL "  Date of Birth" FORMAT "99/99/9999"
       FIELD bf-Share AS DEC LABEL "  Share %" FORMAT ">>9.99"
       .

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Frame
&Scoped-define BROWSE-NAME benf-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-benef

/* Definitions for BROWSE benf-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-benf-BRW T-benef.bf-key T-benef.bf-Name T-benef.bf-relat T-benef.bf-dob T-benef.bf-Share   
&Scoped-define ENABLED-FIELDS-IN-QUERY-benf-BRW T-benef.bf-Name ~
T-benef.bf-relat ~
T-benef.bf-dob ~
T-benef.bf-Share   
&Scoped-define ENABLED-TABLES-IN-QUERY-benf-BRW T-benef
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-benf-BRW T-benef
&Scoped-define SELF-NAME benf-BRW
&Scoped-define QUERY-STRING-benf-BRW FOR EACH T-benef
&Scoped-define OPEN-QUERY-benf-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-benef.
&Scoped-define TABLES-IN-QUERY-benf-BRW T-benef
&Scoped-define FIRST-TABLE-IN-QUERY-benf-BRW T-benef


/* Definitions for DIALOG-BOX Main-Frame                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS LLL_Amendment B_Add B_Sort B_Del rs-opt ~
Bn_LoadUserText Bn_AppendUserText Bn_SaveUserText TG-Irrecv benf-BRW ~
LC_Beneficiary LC_Message B_Done B_Help B_Reports Bn_Cancel 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type POLCOM.Product ~
POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Proposal 
&Scoped-define DISPLAYED-TABLES POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS LC_Gender LC_2Gender LLL_Amendment rs-opt ~
TG-Irrecv LC_Beneficiary LC_Message LI_PIN LC_PINName LC_Product LI_Insured ~
LC_InsuredName TT_2INS LI_2ins lc_2insname LD_Inception 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Gender LC_Message LI_PIN LC_PINName POLCOM.Product ~
LC_Product LI_Insured LC_InsuredName POLCOM.Policy_No POLCOM.Proposal ~
LD_Inception 
&Scoped-define List-2 rs-opt LC_Beneficiary 
&Scoped-define List-3 Bn_Validate B_Done Bn_Reset 
&Scoped-define List-4 RT-2INS LC_2Gender TT_2INS LI_2ins lc_2insname 
&Scoped-define List-6 RT-2INS LC_2Gender benf-BRW TT_2INS LI_2ins ~
lc_2insname 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_AppendUserText 
     LABEL "Append File..." 
     SIZE 15 BY 1.14 TOOLTIP "Append User-Defined Text file"
     FONT 4.

DEFINE BUTTON Bn_Cancel 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON Bn_LoadUserText 
     LABEL "Load File..." 
     SIZE 15 BY 1.14 TOOLTIP "Load User-Defined Text file"
     FONT 4.

DEFINE BUTTON Bn_Reset 
     IMAGE-UP FILE "icons\del-au":U
     IMAGE-DOWN FILE "icons\del-ad":U
     IMAGE-INSENSITIVE FILE "icons\del-ai":U
     LABEL "Reset":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Undo Changes"
     FONT 4.

DEFINE BUTTON Bn_SaveUserText 
     LABEL "Save File..." 
     SIZE 15 BY 1.14 TOOLTIP "Load User-Defined Text file"
     FONT 4.

DEFINE BUTTON Bn_Validate 
     LABEL "Validate":L 
     SIZE 14.8 BY 1.14
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Add a New Limit"
     BGCOLOR 8 .

DEFINE BUTTON B_Del 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Delete Limit"
     BGCOLOR 8 .

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save and Exit":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Save and Exit"
     FONT 4.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Report":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Sort 
     IMAGE-UP FILE "icons\sort_u":U
     IMAGE-DOWN FILE "icons\sort_d":U
     IMAGE-INSENSITIVE FILE "icons\sort_h":U
     LABEL "Sort":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Sort Limits"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Beneficiary AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 102.2 BY 8.95 TOOLTIP "Beneficiary Clause"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Message AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 69.4 BY 2.33 TOOLTIP "Errors / Warnings details"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE lc_2insname AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 68 BY .62 TOOLTIP "Insured's Profession Description"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 68 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 68 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 68 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Inception AS DATE FORMAT "99/99/9999":U 
     LABEL "Inception" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_2ins AS INTEGER FORMAT " >>>>>>>9" INITIAL 0 
     LABEL "PIN" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Insured AS INTEGER FORMAT " >>>>>>>9" INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "P/Holder" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE TT_2INS AS CHARACTER FORMAT "X(20)":U INITIAL " 2nd Insured" 
      VIEW-AS TEXT 
     SIZE 12.2 BY .62 TOOLTIP "Date use to compute Age"
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_2Gender AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Male", "M",
"Female", "F"
     SIZE 11 BY 1.33 TOOLTIP "Insured's Gender"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Gender AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Male", "M",
"Female", "F"
     SIZE 11 BY 1.48 TOOLTIP "Insured's Gender"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE rs-opt AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Free Text", "F",
"Standard Options", "S",
"Nominated Benefiary", "N"
     SIZE 25.8 BY 2.24 TOOLTIP "Select Option"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-72
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 106.6 BY 17.14.

DEFINE RECTANGLE RT-2INS
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 106.6 BY 4.33.

DEFINE VARIABLE LLL_Amendment AS LOGICAL INITIAL no 
     LABEL "Amendment" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.2 BY .71
     FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE TG-Irrecv AS LOGICAL INITIAL no 
     LABEL "Irrevocable" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.2 BY .81 TOOLTIP "Is Beneficiary Irrevocable?"
     FGCOLOR 12 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY benf-BRW FOR 
      T-benef SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE benf-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS benf-BRW Main-Frame _FREEFORM
  QUERY benf-BRW DISPLAY
      T-benef.bf-key   COLUMN-FONT 4
      T-benef.bf-Name   COLUMN-FONT 4
      T-benef.bf-relat  COLUMN-FONT 4
      T-benef.bf-dob    COLUMN-FONT 4
      T-benef.bf-Share  COLUMN-FONT 4
  ENABLE
      T-benef.bf-Name
      T-benef.bf-relat
      T-benef.bf-dob
      T-benef.bf-Share
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 102.6 BY 9
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Frame
     LC_Gender AT ROW 2.43 COL 96.4 HELP
          "Insured's Gender" NO-LABEL
     LC_2Gender AT ROW 4.29 COL 96.4 HELP
          "Insured's Gender" NO-LABEL
     POLCOM.Rec_Type AT ROW 5.91 COL 13.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U
          SIZE 12.8 BY 2.24
          FGCOLOR 1 FONT 4
     LLL_Amendment AT ROW 7.33 COL 54 HELP
          "Cannot change this setting"
     B_Add AT ROW 8.33 COL 75.8 HELP
          "New Limit"
     B_Sort AT ROW 8.33 COL 91.2 HELP
          "Sort Limits"
     B_Del AT ROW 8.33 COL 101.4 HELP
          "Delete Limit"
     rs-opt AT ROW 8.52 COL 3.2 NO-LABEL
     Bn_LoadUserText AT ROW 9.71 COL 60.6 HELP
          "Load User-Defined Text File"
     Bn_AppendUserText AT ROW 9.71 COL 76.2 HELP
          "Append User-Defined Text File"
     Bn_SaveUserText AT ROW 9.71 COL 91.6 HELP
          "Save User-Defined Text File"
     TG-Irrecv AT ROW 9.95 COL 38.2
     benf-BRW AT ROW 10.95 COL 4.4
     LC_Beneficiary AT ROW 11.05 COL 4.6 HELP
          "Enter Beneficiary clause" NO-LABEL
     Bn_Validate AT ROW 20.14 COL 4.6 HELP
          "Validate Data and Compute Premium"
     LC_Message AT ROW 20.29 COL 37.6 NO-LABEL
     B_Done AT ROW 21.38 COL 4.4 HELP
          "Save Policy Record"
     Bn_Reset AT ROW 21.38 COL 14 HELP
          "Reset Original Data"
     B_Help AT ROW 21.38 COL 20 HELP
          "Get Help"
     B_Reports AT ROW 21.38 COL 25.8 HELP
          "Print Components"
     Bn_Cancel AT ROW 21.38 COL 31.6 HELP
          "Close"
     LI_PIN AT ROW 1.14 COL 11.4 COLON-ALIGNED
     LC_PINName AT ROW 1.14 COL 27.8 NO-LABEL
     POLCOM.Product AT ROW 1.81 COL 11.4 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_Product AT ROW 1.81 COL 27.8 NO-LABEL
     LI_Insured AT ROW 2.57 COL 11.4 COLON-ALIGNED HELP
          "Driver PIN" AUTO-RETURN 
     LC_InsuredName AT ROW 2.57 COL 27.8 NO-LABEL
     TT_2INS AT ROW 3.67 COL 1.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LI_2ins AT ROW 4.33 COL 11.4 COLON-ALIGNED HELP
          "Insured's Profession" DEBLANK  AUTO-RETURN 
     lc_2insname AT ROW 4.33 COL 27.8 NO-LABEL
     POLCOM.Policy_No AT ROW 5.91 COL 36.2 COLON-ALIGNED AUTO-RETURN 
          LABEL "Policy no" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_Seq AT ROW 5.91 COL 50.4 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.8 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Proposal AT ROW 6.57 COL 36.2 COLON-ALIGNED AUTO-RETURN 
          LABEL "Proposal" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LD_Inception AT ROW 7.43 COL 36.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     POLCOM.EndInception AT ROW 7.43 COL 72 COLON-ALIGNED
          LABEL "on" FORMAT "99/99/9999"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Amendment Inception"
          BGCOLOR 7 FGCOLOR 11 
     RECT-72 AT ROW 5.76 COL 1.6
     RT-2INS AT ROW 4 COL 1.6
     SPACE(0.79) SKIP(14.85)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Policy Subject Matter Assured":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Frame
   EXP-POSITION                                                         */
/* BROWSE-TAB benf-BRW TG-Irrecv Main-Frame */
ASSIGN 
       FRAME Main-Frame:SCROLLABLE       = FALSE
       FRAME Main-Frame:ROW              = 1
       FRAME Main-Frame:COLUMN           = 1.

/* SETTINGS FOR BROWSE benf-BRW IN FRAME Main-Frame
   6                                                                    */
ASSIGN 
       Bn_AppendUserText:HIDDEN IN FRAME Main-Frame           = TRUE.

ASSIGN 
       Bn_LoadUserText:HIDDEN IN FRAME Main-Frame           = TRUE.

/* SETTINGS FOR BUTTON Bn_Reset IN FRAME Main-Frame
   NO-ENABLE 3                                                          */
ASSIGN 
       Bn_Reset:HIDDEN IN FRAME Main-Frame           = TRUE.

ASSIGN 
       Bn_SaveUserText:HIDDEN IN FRAME Main-Frame           = TRUE.

/* SETTINGS FOR BUTTON Bn_Validate IN FRAME Main-Frame
   NO-ENABLE 3                                                          */
ASSIGN 
       Bn_Validate:HIDDEN IN FRAME Main-Frame           = TRUE.

/* SETTINGS FOR BUTTON B_Done IN FRAME Main-Frame
   3                                                                    */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME Main-Frame     = 
                "SMATLA-MAIN".

/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME Main-Frame
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       POLCOM.EndInception:HIDDEN IN FRAME Main-Frame           = TRUE.

/* SETTINGS FOR RADIO-SET LC_2Gender IN FRAME Main-Frame
   NO-ENABLE 4 6                                                        */
/* SETTINGS FOR FILL-IN lc_2insname IN FRAME Main-Frame
   NO-ENABLE ALIGN-L 4 6                                                */
/* SETTINGS FOR EDITOR LC_Beneficiary IN FRAME Main-Frame
   2                                                                    */
ASSIGN 
       LC_Beneficiary:AUTO-INDENT IN FRAME Main-Frame      = TRUE.

/* SETTINGS FOR RADIO-SET LC_Gender IN FRAME Main-Frame
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME Main-Frame
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR EDITOR LC_Message IN FRAME Main-Frame
   1                                                                    */
ASSIGN 
       LC_Message:READ-ONLY IN FRAME Main-Frame        = TRUE.

/* SETTINGS FOR FILL-IN LC_PINName IN FRAME Main-Frame
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME Main-Frame
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LD_Inception IN FRAME Main-Frame
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_2ins IN FRAME Main-Frame
   NO-ENABLE 4 6                                                        */
/* SETTINGS FOR FILL-IN LI_Insured IN FRAME Main-Frame
   NO-ENABLE 1                                                          */
ASSIGN 
       LI_Insured:PRIVATE-DATA IN FRAME Main-Frame     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME Main-Frame
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME Main-Frame
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME Main-Frame
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME Main-Frame
   NO-ENABLE 1 EXP-FORMAT                                               */
ASSIGN 
       POLCOM.Product:PRIVATE-DATA IN FRAME Main-Frame     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME Main-Frame
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE RECT-72 IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET rs-opt IN FRAME Main-Frame
   2                                                                    */
/* SETTINGS FOR RECTANGLE RT-2INS IN FRAME Main-Frame
   NO-ENABLE 4 6                                                        */
/* SETTINGS FOR FILL-IN TT_2INS IN FRAME Main-Frame
   NO-ENABLE 4 6                                                        */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE benf-BRW
/* Query rebuild information for BROWSE benf-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-benef.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE benf-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Frame
/* Query rebuild information for DIALOG-BOX Main-Frame
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Frame */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame Main-Frame
ON END-ERROR OF FRAME Main-Frame /* Policy Subject Matter Assured */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME benf-BRW
&Scoped-define SELF-NAME benf-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL benf-BRW Main-Frame
ON DELETE-CHARACTER OF benf-BRW IN FRAME Main-Frame
DO:
   IF B_Del:SENSITIVE AND NOT P_EDUCT THEN APPLY "CHOOSE" TO B_Del.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL benf-BRW Main-Frame
ON INSERT-MODE OF benf-BRW IN FRAME Main-Frame
DO:
   IF B_Add:SENSITIVE AND NOT P_EDUCT THEN APPLY "CHOOSE" TO B_ADD.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL benf-BRW Main-Frame
ON LEAVE OF benf-BRW IN FRAME Main-Frame
DO:
/*  message "Leave".*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL benf-BRW Main-Frame
ON ROW-LEAVE OF benf-BRW IN FRAME Main-Frame
DO:
 /*
 def var lh as handle no-undo.
 lh = benf-brw:current-column.
 message lh:name skip lh:screen-value.
 */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_AppendUserText
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_AppendUserText Main-Frame
ON CHOOSE OF Bn_AppendUserText IN FRAME Main-Frame /* Append File... */
DO:
   RUN LoadFile("A").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Cancel Main-Frame
ON CHOOSE OF Bn_Cancel IN FRAME Main-Frame /* Close */
DO:
   FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_LoadUserText
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_LoadUserText Main-Frame
ON CHOOSE OF Bn_LoadUserText IN FRAME Main-Frame /* Load File... */
DO:
   RUN LoadFile("L").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Reset
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reset Main-Frame
ON CHOOSE OF Bn_Reset IN FRAME Main-Frame /* Reset */
DO:
   run InitialiseVariables.
   RUN InitialiseWindow.
   assign rs-opt:screen-value = rs-opt
          TG-Irrecv:screen-value = string(TG-Irrecv)
          LC_Beneficiary:screen-value = LC_Beneficiary.
   RUN DisplayFields.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SaveUserText
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SaveUserText Main-Frame
ON CHOOSE OF Bn_SaveUserText IN FRAME Main-Frame /* Save File... */
DO:
   IF TRIM(LC_Beneficiary:SCREEN-VALUE) = "" THEN DO:
      MESSAGE "There is Nothing to Save!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN SaveFile.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Validate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Validate Main-Frame
ON CHOOSE OF Bn_Validate IN FRAME Main-Frame /* Validate */
DO:
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN DO:
      /*APPLY "ENTRY" TO LH_Widget.*/
      RETURN NO-APPLY.
   END.
   ASSIGN B_Done:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add Main-Frame
ON CHOOSE OF B_Add IN FRAME Main-Frame /* Add */
DO:
   IF P_Action = "View" THEN RETURN NO-APPLY.
   RUN AddBenef.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Del
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Del Main-Frame
ON CHOOSE OF B_Del IN FRAME Main-Frame /* Delete */
DO:
   IF P_Action = "View" THEN RETURN NO-APPLY.
   RUN DelBenef.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done Main-Frame
ON CHOOSE OF B_Done IN FRAME Main-Frame /* Save and Exit */
DO:
   IF P_Action <> "View" THEN DO:
      RUN SaveRecord.
      IF RETURN-VALUE = "ERROR" THEN DO:
         MESSAGE "Couldn't Save Record!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
   FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
   &IF DEFINED(UIB_is_Running) EQ 0 &THEN
    APPLY "CLOSE" TO THIS-PROCEDURE.
   &ENDIF
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help Main-Frame
ON CHOOSE OF B_Help IN FRAME Main-Frame /* Help */
DO:
  /*
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   VIEW FRAME DEBUG-FRAME.
   OPEN QUERY DEBUG-BRW FOR EACH TEMPSTR.
   DO WITH FRAME DEBUG-FRAME:
      ASSIGN RATES-BRW:VISIBLE = no
             DEBUG-BRW:NUM-LOCKED-COLUMNS = 1
             Btn_Strategy:SENSITIVE = no.
      DISPLAY DEBUG-BRW
              Btn_Done.
      ENABLE  DEBUG-BRW
              Btn_Rates
              Btn_Done.
      APPLY "ENTRY" TO DEBUG-BRW.
   END.
  &ELSE
   RUN help\AppHelp.p ({&SELF-NAME}:PRIVATE-DATA).
  &ENDIF
  */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports Main-Frame
ON CHOOSE OF B_Reports IN FRAME Main-Frame /* Report */
DO:
  /* IF GL_Develop THEN RUN PrintRoutine.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Sort
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Sort Main-Frame
ON CHOOSE OF B_Sort IN FRAME Main-Frame /* Sort */
DO:
   LR_RecID = RECID(T-benef).
   li_work = 1.
   for each t-benef break by t-benef.bf-key:
       assign t-benef.bf-key = li_work.
       li_work = li_work + 1.
   end.
   OPEN QUERY benf-BRW FOR EACH T-benef.
   REPOSITION benf-BRW TO RECID LR_RecID NO-ERROR.
   APPLY "ENTRY" TO benf-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_2Gender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_2Gender Main-Frame
ON VALUE-CHANGED OF LC_2Gender IN FRAME Main-Frame
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Beneficiary
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Beneficiary Main-Frame
ON ENTRY OF LC_Beneficiary IN FRAME Main-Frame
DO:
   IF P_Action <> "View" THEN
      ASSIGN B_Done:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Beneficiary Main-Frame
ON LEAVE OF LC_Beneficiary IN FRAME Main-Frame
DO:
   assign {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Gender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Gender Main-Frame
ON VALUE-CHANGED OF LC_Gender IN FRAME Main-Frame
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Message
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Message Main-Frame
ON LEFT-MOUSE-DBLCLICK OF LC_Message IN FRAME Main-Frame
DO:
   IF GL_Develop THEN DO:
      RUN ShowInfo.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_2ins
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_2ins Main-Frame
ON HELP OF LI_2ins IN FRAME Main-Frame /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD         lc_2insname
  &SCOPED-DEFINE DISPLAY-MSG        yes
  {incl\PINhelp.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LLL_Amendment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LLL_Amendment Main-Frame
ON VALUE-CHANGED OF LLL_Amendment IN FRAME Main-Frame /* Amendment */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Rec_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Rec_Type Main-Frame
ON VALUE-CHANGED OF POLCOM.Rec_Type IN FRAME Main-Frame /* Record Type */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rs-opt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rs-opt Main-Frame
ON VALUE-CHANGED OF rs-opt IN FRAME Main-Frame
DO:
DO WITH FRAME MAIN-FRAME:
  assign {&self-name}.
  CASE {&self-name}:
    WHEN "F" THEN DO:
         HIDE B_Add B_Sort B_Del benf-BRW .
         VIEW LC_Beneficiary Bn_LoadUserText Bn_AppendUserText Bn_SaveUserText.
         IF P_Action <> "View" then ASSIGN TG-Irrecv:SCREEN-VALUE = "no"
                                           TG-Irrecv
                                           TG-Irrecv:SENSITIVE = (P_Action <> "View") /*NO*/
                                           LC_Beneficiary:SENSITIVE = YES.
    END.
    WHEN "S" THEN DO:
         HIDE B_Add B_Sort B_Del benf-BRW  Bn_LoadUserText Bn_AppendUserText Bn_SaveUserText.
         VIEW LC_Beneficiary.
         IF P_Action <> "View" then ASSIGN TG-Irrecv:SCREEN-VALUE = "no"
                                           TG-Irrecv
                                           TG-Irrecv:SENSITIVE = (P_Action <> "View") /*NO*/
                                           LC_Beneficiary:SENSITIVE = NO.
         FIND codes WHERE codes.tbl_name = "web-defaults" AND codes.CODE = "def-benef" NO-LOCK NO-ERROR.
         IF AVAIL codes THEN LC_Beneficiary:SCREEN-VALUE = codes.frn_full.

    END.
    WHEN "N" THEN DO:
         HIDE LC_Beneficiary Bn_LoadUserText Bn_AppendUserText Bn_SaveUserText.
         IF NOT P_EDUCT THEN DO:
            VIEW B_Add B_Sort B_Del.
            assign TG-Irrecv:SENSITIVE = (P_Action <> "View")
                   T-benef.bf-Name:read-only in browse benf-BRW  = (P_Action = "View")
                   T-benef.bf-relat:read-only in browse benf-BRW  = (P_Action = "View")
                   T-benef.bf-dob:read-only in browse benf-BRW   = (P_Action = "View")
                   T-benef.bf-Share:read-only in browse benf-BRW = (P_Action = "View").
         END.
         ELSE do:
             ASSIGN /*TG-Irrecv:SCREEN-VALUE = "yes" */
/*                    TG-Irrecv                      */
/*                    TG-Irrecv:SENSITIVE = NO       */
                   TG-Irrecv:SENSITIVE = (P_Action <> "View")
                   T-benef.bf-Name:read-only in browse benf-BRW = yes
                   T-benef.bf-relat:read-only in browse benf-BRW  = (P_Action = "View")
                   T-benef.bf-dob:read-only in browse benf-BRW = yes
                   T-benef.bf-Share:read-only in browse benf-BRW = yes.
            hide B_Add B_Sort B_Del.
         end.
         VIEW benf-BRW.
         APPLY "ENTRY" TO benf-BRW.
    END.
  END.
END.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TG-Irrecv
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TG-Irrecv Main-Frame
ON VALUE-CHANGED OF TG-Irrecv IN FRAME Main-Frame /* Irrevocable */
DO:
  assign {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Frame 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */

    run InitialiseVariables.
    IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
    RUN InitialiseWindow.


ON ENTRY OF benf-BRW, LC_Beneficiary
         IN FRAME MAIN-FRAME DO:
   ASSIGN B_Done:SENSITIVE = no.
END.

&IF DEFINED(RETURN-LIST) > 0 &THEN
ON RETURN OF {&RETURN-LIST} DO:
   Assign {&SELF}.
   APPLY "TAB" TO SELF.
END.
&ENDIF


MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN PL_Cancel   = no.
   CASE P_Action:
        WHEN "View" THEN DO:
             RUN enable_UI.
             RUN {&PRE-RUN}.
             IF RETURN-VALUE = "ERROR" then RETURN "ERROR".
             WAIT-FOR CLOSE OF THIS-PROCEDURE.
             /*WAIT-FOR GO OF FRAME {&FRAME-NAME}.*/
         END.
        WHEN "Edit" THEN DO TRANSACTION 
                            ON ERROR  UNDO, RETURN "ERROR"
                            ON ENDKEY UNDO, RETURN "ERROR"
                            ON STOP   UNDO, RETURN "ERROR"
                            ON QUIT   UNDO, RETURN "ERROR":
             RUN enable_UI.
             RUN {&PRE-RUN}.
             IF RETURN-VALUE = "ERROR" then RETURN "ERROR".
             WAIT-FOR CLOSE OF THIS-PROCEDURE.
             IF PL_Cancel THEN UNDO, LEAVE.
         END.
   END CASE.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddBenef Main-Frame 
PROCEDURE AddBenef :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LH AS HANDLE NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   find last t-benef NO-ERROR.
   LI_Work = (IF NOT AVAILABLE T-Benef THEN 0 ELSE T-BENEF.BF-KEY) + 1.
   CREATE T-benef.
   ASSIGN T-benef.BF-KEY = LI_Work.
          LR_RecID = RECID(T-benef).
   OPEN QUERY benf-BRW FOR EACH T-benef.
   REPOSITION benf-BRW TO RECID LR_RecID NO-ERROR.
   benf-BRW:CURRENT-COLUMN = benf-BRW:FIRST-COLUMN.
   /*LH = benf-BRW:NEXT-COLUMN.
     benf-BRW:CURRENT-COLUMN = LH.*/
   /*benf-BRW:CURRENT-COLUMN = benf-BRW:next-tab-item.*/
   APPLY "ENTRY" TO benf-BRW.
END.
return "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DelBenef Main-Frame 
PROCEDURE DelBenef :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND CURRENT T-benef EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-benef THEN DO:
      DELETE T-benef.
   END.
   OPEN QUERY benf-BRW FOR EACH T-benef.
   APPLY "ENTRY" TO benf-BRW.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DisplayFields Main-Frame 
PROCEDURE DisplayFields :
/* -----------------------------------------------------------
     Purpose:     
-------------------------------------------------------------*/
DEF VAR LI_Month     AS INT      NO-UNDO.
DEF VAR LI_Day       AS INT      NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    IF P_Action = "View" then do:
       ASSIGN Bn_Cancel:TOOLTIP = "Done"
              B_Done:VISIBLE = no
              LC_Beneficiary:SENSITIVE   = yes
              LC_Beneficiary:READ-ONLY   = yes
              Bn_LoadUserText:SENSITIVE   = no
              Bn_AppendUserText:SENSITIVE   = no
              Bn_SaveUserText:SENSITIVE   = no
              TG-Irrecv:SENSITIVE   = no
              B_add:SENSITIVE   = no
              B_Sort:SENSITIVE   = no
              B_del:SENSITIVE   = no.
       DISABLE {&LIST-2}.
       benf-BRW:READ-ONLY   = yes.
    END.
    ELSE DO:
        DISPLAY {&LIST-3}.
        ENABLE  {&LIST-3}.
        ASSIGN B_Done:Label = "Save"
               B_Done:SENSITIVE = no.
        IF NOT PRODUCT.ALPRODUCT THEN DO:
           LL_WORK = rs-opt:DISABLE("Nominated Benefiary").
        END.
    END.
    OPEN QUERY benf-BRW FOR EACH T-benef.

    APPLY "VALUE-CHANGED" TO rs-opt.
END.  
RETURN "".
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
  DISPLAY LC_Gender LC_2Gender LLL_Amendment rs-opt TG-Irrecv LC_Beneficiary 
          LC_Message LI_PIN LC_PINName LC_Product LI_Insured LC_InsuredName 
          TT_2INS LI_2ins lc_2insname LD_Inception 
      WITH FRAME Main-Frame.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.Product POLCOM.Policy_No POLCOM.Policy_Seq 
          POLCOM.Proposal 
      WITH FRAME Main-Frame.
  ENABLE POLCOM.Rec_Type LLL_Amendment B_Add B_Sort B_Del rs-opt 
         Bn_LoadUserText Bn_AppendUserText Bn_SaveUserText TG-Irrecv benf-BRW 
         LC_Beneficiary LC_Message B_Done B_Help B_Reports Bn_Cancel 
      WITH FRAME Main-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Main-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitialiseVariables Main-Frame 
PROCEDURE InitialiseVariables :
/* -----------------------------------------------------------
     Purpose:  Initialise Strategy Variables
  Parameters:  <none>   
-------------------------------------------------------------*/
DEF VAR LI_E AS INT NO-UNDO.
DEF VAR LI_J AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    IF P_Action = "View" THEN 
       FIND {&PRODUCT-TABLE} WHERE {&PRODUCT-TABLE}.Pol_SerNo = POLCOM.Pol_SerNo 
                                NO-LOCK NO-ERROR.
    ELSE
       FIND {&PRODUCT-TABLE} WHERE {&PRODUCT-TABLE}.Pol_SerNo = POLCOM.Pol_SerNo 
                               EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    /***
    IF NOT AVAILABLE {&PRODUCT-TABLE} THEN DO:
       CASE P_Action:
            WHEN "View" THEN DO:
                 MESSAGE "Subject Matter Assured Record Not Found!"
                    VIEW-AS ALERT-BOX ERROR.
                 RETURN "ERROR".
             END.
            OTHERWISE DO:
                 IF LOCKED {&PRODUCT-TABLE} THEN DO:
                    MESSAGE "Record is Currently Locked by another user," SKIP
                            "       Please try sometimes later." SKIP(1)
                       VIEW-AS ALERT-BOX INFORMATION.
                    RETURN "ERROR".
                 END.
                 RUN CreateRecord.
             END.
       END CASE.
    END.
    ***/
/*** Special Code Starts Here *****/
    find alpins where alpins.pol_SerNo   = POLCOM.Pol_SerNo
                    and alpins.pin         = POLCOM.InsPIN NO-LOCK no-error.
    FIND FIRST I-ALPINS WHERE I-alpins.pol_SerNo   = POLCOM.Pol_SerNo
                          and I-alpins.pin         <> POLCOM.InsPIN NO-LOCK no-error.
    FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
    FIND PERSONS WHERE PERSONS.PIN     = POLCOM.PIN NO-LOCK NO-ERROR.
    RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
    ASSIGN LI_PIN         = POLCOM.PIN
           LI_Insured     = POLCOM.InsPIN
           LC_Product     = PRODUCT.Prod_Desc
           LC_PINName     = POLCOM.PolicyName
           LD_Inception   = polcom.Inception
           LC_Beneficiary = ""
           .
    ASSIGN rs-opt         = (IF PC_rsopt = "" THEN "F" ELSE PC_rsopt)
           TG-Irrecv      = PL-Irrecv.
    if available i-alpins then do:
       assign LI_2ins    = i-alpins.pin
              LC_2Gender = i-alpins.Gender.
       FIND i-PERSONS WHERE i-PERSONS.PIN = LI_2ins NO-LOCK NO-ERROR.
       lc_2insname = (if not available i-persons then "**Not Found **" else i-PERSONS.firstname + " " + i-PERSONS.father + " " + i-PERSONS.family).
    end.    
    FOR EACH T-BENEF:
        DELETE T-BENEF.
    END.
    FIND FIRST TT-POLSPCL NO-LOCK NO-ERROR.
    IF P_EDUCT AND NOT AVAILABLE TT-POLSPCL THEN DO:
       FOR EACH T-ALPDPND.
           CREATE T-BENEF.
           ASSIGN T-BENEF.bf-key   = T-ALPDPND.DP_SEQ
                  T-BENEF.bf-Name  = T-ALPDPND.Dp_Name
                  T-BENEF.BF-DOB   = T-ALPDPND.Dp_DoBirth
                  T-BENEF.BF-SHARE = T-ALPDPND.Dp_CvrC_pct
                  .
       END.
    END.
    IF rs-opt = "F" THEN DO:
       FIND FIRST T-POLSPCL NO-LOCK NO-ERROR.
       IF AVAILABLE T-POLSPCL THEN LC_Beneficiary = T-POLSPCL.Details.
    END.
    ELSE DO:
        IF P_EDUCT THEN DO:
           TG-Irrecv = yes.
        END.
        IF AVAILABLE TT-POLSPCL THEN DO:
           DO LI_WORK = 1 TO NUM-ENTRIES(TT-POLSPCL.Details,CHR(13)):
              LC_WORK = ENTRY(LI_WORK,TT-POLSPCL.Details,CHR(13)).
              LC_WORK = REPLACE(LC_WORK,"  "," ").
              IF LC_WORK <> "" THEN DO:
                 CREATE T-BENEF.
                 ASSIGN T-BENEF.bf-key   = LI_WORK
                        T-BENEF.bf-Name  =       ENTRY(1,LC_WORK,"|")
                        T-BENEF.BF-RELAT =       ENTRY(2,LC_WORK,"|")
                        T-BENEF.BF-DOB   = DATE (ENTRY(3,LC_WORK,"|"))
                        T-BENEF.BF-SHARE = DEC  (ENTRY(4,LC_WORK,"|"))
                        .
              END.
           END.
        END.
    END.
    
IF LI_Insured <> LI_PIN THEN DO:
   FIND PERSONS WHERE PERSONS.PIN = LI_Insured NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN DO:
      MESSAGE "Insured PIN " + TRIM(STRING(LI_Insured, ">>>>>>>9")) + " Not Found!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.
ASSIGN LC_InsuredName = {incl\FullName.i}.


ASSIGN LC_Work       = (IF POLCOM.Rec_Type = "0"
                           THEN (IF (POLCOM.Policy_Seq MODULO 100) > 0
                                    THEN "Policy Amendment" 
                                    ELSE (IF POLCOM.Policy_Seq > 0 
                                             THEN "Policy Renewal"
                                             ELSE "New Business Proposal"))
                           ELSE (IF POLCOM.Rec_Type = "1"
                                    THEN "Most Recent Policy"
                                    ELSE "Policy History"))
       frame Main-Frame:TITLE = LC_Work + " - " + PRODUCT.Prod_Desc.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitialiseWindow Main-Frame 
PROCEDURE InitialiseWindow :
/* -----------------------------------------------------------
  Purpose:     
  ParChars:  <none>
------------------------------------------------------------- */
DEF VAR LI_Month     AS INT      NO-UNDO.
DEF VAR LI_Day       AS INT      NO-UNDO.
IF POLCOM.InsPIN <> LI_PIN THEN DO:
   FIND PERSONS WHERE PERSONS.PIN = POLCOM.InsPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN DO:
      MESSAGE "Insured PIN " + TRIM(STRING(POLCOM.InsPIN, ">>>>>>>9")) + " Not Found!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadFile Main-Frame 
PROCEDURE LoadFile :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PL_Action AS CHAR NO-UNDO.
DEF VAR LC_Contents AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   LC_Work = "".
   RUN help\UtfFile.w (no, INPUT-OUTPUT LC_Work).
   IF LC_Work <> "" THEN DO:
      IF PL_Action = "A" THEN
         LC_Contents = LC_Beneficiary:SCREEN-VALUE + chr(10).
      ELSE 
         LC_Contents = "".
      ASSIGN LC_Work = ENTRY(1,LC_Work)
             LL_Work = LC_Beneficiary:READ-FILE(LC_Work)
             LC_Beneficiary
             LC_Beneficiary = LC_Contents + LC_Beneficiary.
      DISPLAY LC_Beneficiary WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO LC_Beneficiary.
   END.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveFile Main-Frame 
PROCEDURE SaveFile :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR FileName   AS CHAR       NO-UNDO.
DEF VAR LC_FilesLoc AS CHAR       NO-UNDO.
DEF VAR DirName    AS CHAR       NO-UNDO.
DEF VAR OK_Pressed AS LOG        NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN lib\GetParam.p ("_SYSTEM.INI", "_DOCUMENTS-DIR", OUTPUT LC_FilesLoc).
      ASSIGN LC_FilesLoc = LC_FilesLoc + "\Insur\UserText\".

   ASSIGN DirName  = LC_FilesLoc
          FileName = "".
   
   DO WHILE True:
      SYSTEM-DIALOG GET-FILE FileName
                    TITLE   "Save Note as User Text File"
                    FILTERS "User Text Files"  "*.UTF"
                    DEFAULT-EXTENSION "prn"
                    INITIAL-DIR DirName
                    RETURN-TO-START-DIR
                    ASK-OVERWRITE
                    SAVE-AS
                    UPDATE OK_Pressed /*
 *                  IN WINDOW MAIN-frame*/.
      IF OK_Pressed THEN DO:
         lc_work = (if num-entries(LC_FilesLoc,":") > 1 then LC_FilesLoc else entry(1,FileName,":") + ":" + LC_FilesLoc).
         IF FileName BEGINS LC_work THEN DO:
            LL_Work = LC_Beneficiary:SAVE-FILE(FileName).
            IF NOT LL_Work THEN DO:
               MESSAGE "File Could Not be Saved Due to an Error" SKIP
                       "Returned from the Operating System!" SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               RETURN "ERROR".
            END.
            MESSAGE "Text was Saved on File:" FileName SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
             LEAVE.
         END.
         MESSAGE "User-Defined Text must be Saved under the" SKIP
                 LC_FilesLoc "Directory Structure Only!" SKIP(1)
                 "Text was Not Saved - Please Retry." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         NEXT.
      END.
      MESSAGE "File was NOT SAVED - Operation Aborted!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveRecord Main-Frame 
PROCEDURE SaveRecord :
/* -----------------------------------------------------------
     Purpose:  Save DB Fields
  Parameters:  <none>       PROUTIL
-------------------------------------------------------------*/
DEF VAR Lc_temp    AS char     NO-UNDO.
DO ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   /******************/
    ASSIGN PC_rsopt  = rs-opt
           PL-Irrecv = TG-Irrecv.
   
    FIND FIRST T-POLSPCL EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE T-POLSPCL THEN DO:
       CREATE T-POLSPCL.
       ASSIGN T-POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
              T-POLSPCL.RecType     = "8"
              T-POLSPCL.RecNo       = 1
              .
    END.
    if rs-opt = "F" OR rs-opt = "S" THEN ASSIGN T-POLSPCL.UserDefined = yes
                                                lc_work = LC_Beneficiary
                                                Lc_temp = "".
    ELSE DO:
       T-POLSPCL.UserDefined = no.
       assign LC_WORK = ""
              lc_temp = "".
       FOR EACH T-BENEF BREAK BY T-BENEF.BF-KEY:
           lc_temp = lc_temp + T-benef.bf-Name + "|" + 
                               T-benef.bf-relat + "|" + 
                               (IF T-benef.bf-dob   <> ?  THEN string(T-benef.bf-dob) else "") + "|" +
                               string(T-benef.bf-Share) + chr(13).
           LC_WORK = LC_WORK + T-benef.bf-Name + 
                               (IF T-benef.bf-relat <> "" THEN " (" + T-benef.bf-relat + ") " ELSE "") +
                               (IF T-benef.bf-dob   <> ?  THEN {&DOB-LBL} + string(T-benef.bf-dob,"99/99/9999") else "") +
                               (IF T-benef.bf-Share  > 0  THEN {&SHARE-LBL} + string(T-benef.bf-Share,">>9.99 %")  else "") + chr(13).
       END.
       
    END.
    ASSIGN T-POLSPCL.Details = LC_work.
    /*******/
    FIND FIRST TT-POLSPCL EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE TT-POLSPCL THEN DO:
       if lc_temp <> "" then do:
          CREATE TT-POLSPCL.
          ASSIGN TT-POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                 TT-POLSPCL.RecType     = "T"
                 TT-POLSPCL.RecNo       = 1
                 TT-POLSPCL.UserDefined = no.
       end.
    end.
    if lc_temp <> "" then do:
       ASSIGN TT-POLSPCL.Details = LC_temp.
    END.
    ELSE DO:
       IF AVAILABLE TT-POLSPCL THEN DELETE TT-POLSPCL.
    END.    
    /******************/
    RETURN "".
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetMessage Main-Frame 
PROCEDURE SetMessage :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
  DEF INPUT PARAMETER PC_Message AS CHAR    NO-UNDO.
  ASSIGN LI_Error   = LI_Error + 1
         LC_Message = LC_Message + CRLF + 
                      TRIM(STRING(LI_Error, ">>9")) + " - " + PC_Message.
  RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData Main-Frame 
PROCEDURE ValidateData :
/* -----------------------------------------------------------
     Purpose:  Validate Data
-------------------------------------------------------------*/

DEF VAR LD_TOTS AS DEC NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN {&LIST-2}.
   assign LI_Error = 0
          LC_Message = "".
   IF rs-opt = "N" THEN DO:
      FOR EACH T-BENEF no-lock break by t-benef.bf-key :
          LC_WORK = "".
          IF T-benef.bf-Name = "" THEN LC_WORK = LC_WORK + "(Undefined Name) ".
          
          IF T-benef.bf-Share = 0 THEN LC_WORK = LC_WORK + "(Undefined Share)".
          ELSE if T-benef.bf-Share > 100 THEN LC_WORK = LC_WORK + "(Share > 100 %)".
          
          IF LC_WORK <> "" THEN run SetMessage("Seq " + string(T-benef.bf-key,">9") + ": " + LC_WORK).
          LD_TOTS = LD_TOTS + T-benef.bf-Share.
      END.
      IF LD_TOTS <> 100 THEN run SetMessage("Beneficiaries Total Shares <> 100%").
   END.
   assign LC_Message:screen-value = LC_Message.
   if li_error > 0 then return "error".
END.  
return "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

