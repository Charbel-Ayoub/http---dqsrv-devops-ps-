&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-CLAIMSRQ FOR CLAIMSRQ.
DEFINE BUFFER B-CODES FOR CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\claims\ClaimsRq.w
  Description: Claims Requirements
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\GetProg.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEFINE PARAMETER BUFFER CLAIMS FOR CLAIMS.
DEFINE INPUT PARAMETER PL_CanEdit AS LOG NO-UNDO.
&ELSE
DEF VAR PL_CanEdit AS LOG INIT yes NO-UNDO.
FIND CLAIMS WHERE CLAIMS.Sub_Journal = "05"
              AND CLAIMS.ClaimYear = 2002
              AND CLAIMS.ClaimNo = 1
               NO-LOCK NO-ERROR.
{incl\UIBisRun.i}
&ENDIF

/* Local Variable Definitions ---                                       */
DEF VAR LC_Work             AS CHAR         NO-UNDO.
DEF VAR LI_Work             AS INT          NO-UNDO.
DEF VAR LD_Work             AS DEC          NO-UNDO.
DEF VAR LL_Work             AS LOG          NO-UNDO.
DEF VAR LD_Date             AS DATE         NO-UNDO.
DEF VAR i                   AS INT          NO-UNDO.
DEF VAR LR_RecID            AS RECID        NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CLAIMSRQ CODES PRODCLMRQ B-CODES

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CLAIMSRQ.ClmReqCode ~
CLAIMSRQ.ClmReqSeq CLAIMSRQ.CreatedOn CODES.Eng_Full ~
ENTRY(INTEGER(CLAIMSRQ.ReqStatus) + 1, ",Pending,Received, Waived") ~
CLAIMSRQ.DateReceived 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW CLAIMSRQ.ClmReqCode 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW CLAIMSRQ
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW CLAIMSRQ
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH CLAIMSRQ ~
      WHERE CLAIMSRQ.ClaimSerNo = CLAIMS.ClaimSerNo NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "_CLAIM-REQ" ~
  AND CODES.Code = CLAIMSRQ.ClmReqCode NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CLAIMSRQ ~
      WHERE CLAIMSRQ.ClaimSerNo = CLAIMS.ClaimSerNo NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "_CLAIM-REQ" ~
  AND CODES.Code = CLAIMSRQ.ClmReqCode NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CLAIMSRQ CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CLAIMSRQ
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CODES


/* Definitions for BROWSE REQ-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-REQ-BRW PRODCLMRQ.ClmReqCode ~
B-CODES.Eng_Full PRODCLMRQ.EffectiveDate PRODCLMRQ.ReqSCode ~
PRODCLMRQ.IsMandatory ~
ENTRY(INTEGER(B-CODES.Eng_Short) + 1, ",Internal,External") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-REQ-BRW 
&Scoped-define QUERY-STRING-REQ-BRW FOR EACH PRODCLMRQ ~
      WHERE PRODCLMRQ.Product = CLAIMS.Product NO-LOCK, ~
      EACH B-CODES WHERE B-CODES.Tbl_Name = "_CLAIM-REQ" ~
  AND B-CODES.Code = PRODCLMRQ.ClmReqCode NO-LOCK
&Scoped-define OPEN-QUERY-REQ-BRW OPEN QUERY REQ-BRW FOR EACH PRODCLMRQ ~
      WHERE PRODCLMRQ.Product = CLAIMS.Product NO-LOCK, ~
      EACH B-CODES WHERE B-CODES.Tbl_Name = "_CLAIM-REQ" ~
  AND B-CODES.Code = PRODCLMRQ.ClmReqCode NO-LOCK.
&Scoped-define TABLES-IN-QUERY-REQ-BRW PRODCLMRQ B-CODES
&Scoped-define FIRST-TABLE-IN-QUERY-REQ-BRW PRODCLMRQ
&Scoped-define SECOND-TABLE-IN-QUERY-REQ-BRW B-CODES


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-REQ-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Bn_Add Bn_Done MAIN-BRW cUserNotes cReqNotes ~
LL_Mandatory cIncludeRef REQ-BRW 
&Scoped-Define DISPLAYED-FIELDS CLAIMS.DateOccured CLAIMS.DateDeclared 
&Scoped-define DISPLAYED-TABLES CLAIMS
&Scoped-define FIRST-DISPLAYED-TABLE CLAIMS
&Scoped-Define DISPLAYED-OBJECTS cUserNotes cReqNotes LL_Mandatory ~
cIncludeRef cClaimNo cPolicyNo cName cUserID LD_ClaimLimit cFileName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-4 cUserNotes cReqNotes LL_Mandatory cIncludeRef ~
Bn_Attach Bn_Open cUserID LD_ClaimLimit cFileName 
&Scoped-define List-6 Bn_Edit Bn_Waive Bn_Print Bn_Received Bn_NotReceived ~
Bn_Open 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-MAIN-BRW 
       MENU-ITEM m_EditNotes    LABEL "Edit Notes"    
       MENU-ITEM m_AttachFile   LABEL "Attach File"   
       MENU-ITEM m_ViewAttachement LABEL "View Attachement"
       RULE
       MENU-ITEM m_FlagAsReceived LABEL "Flag as Received"
       MENU-ITEM m_FlagAsNotReceived LABEL "Flag as Not Received"
       RULE
       MENU-ITEM m_WaiveRequirement LABEL "Waive Requirement".

DEFINE MENU POPUP-MENU-REQ-BRW 
       MENU-ITEM m_IncludeRequirement LABEL "Include Requirement".


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Add 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "Add" 
     SIZE 5.6 BY 1.24 TOOLTIP "Add a New Requirement"
     BGCOLOR 8 .

DEFINE BUTTON Bn_Attach 
     LABEL "Attach..." 
     SIZE 11.2 BY 1.14 TOOLTIP "Attach File...".

DEFINE BUTTON Bn_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "Edit" 
     SIZE 5.6 BY 1.24 TOOLTIP "Edit User Notes"
     BGCOLOR 8 .

DEFINE BUTTON Bn_NotReceived 
     LABEL "Not Received" 
     SIZE 20 BY 1.14.

DEFINE BUTTON Bn_Open 
     IMAGE-UP FILE "icons\view_u":U
     IMAGE-DOWN FILE "icons\view_d":U
     IMAGE-INSENSITIVE FILE "icons\view_h":U
     LABEL "Open" 
     SIZE 5.6 BY 1.24 TOOLTIP "View Attachment"
     BGCOLOR 8 .

DEFINE BUTTON Bn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_Received 
     LABEL "Received..." 
     SIZE 20 BY 1.14 TOOLTIP "Flag Requirement as Received".

DEFINE BUTTON Bn_Waive 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "Waive" 
     SIZE 5.6 BY 1.24 TOOLTIP "Waive Requirement"
     BGCOLOR 8 .

DEFINE VARIABLE cReqNotes AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 56.4 BY 2.48
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE cUserNotes AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 1000 SCROLLBAR-VERTICAL
     SIZE 56.4 BY 6.38
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cClaimNo AS CHARACTER FORMAT " X(256)":U 
     LABEL "Claim Official no" 
      VIEW-AS TEXT 
     SIZE 21.2 BY .62
     BGCOLOR 12 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE cCoverName AS CHARACTER FORMAT " X(256)":U 
     LABEL "Cover" 
      VIEW-AS TEXT 
     SIZE 45.8 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cFileName AS CHARACTER FORMAT " X(100)" 
     LABEL "File" 
      VIEW-AS TEXT 
     SIZE 34.6 BY .62
     BGCOLOR 15 FGCOLOR 9 .

DEFINE VARIABLE cName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 79.4 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cPolicyNo AS CHARACTER FORMAT " X(256)":U 
     LABEL "Policy no" 
      VIEW-AS TEXT 
     SIZE 21.2 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE cUserID AS CHARACTER FORMAT " X(256)":U 
     LABEL ". Created by" 
      VIEW-AS TEXT 
     SIZE 22.8 BY .62
     FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_ClaimLimit AS DECIMAL FORMAT " >>>,>>>,>>>,>>>":U INITIAL 0 
     LABEL "Claim Limit/USD" 
      VIEW-AS TEXT 
     SIZE 22.8 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE cIncludeRef AS CHARACTER INITIAL "0" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Manually", "0":U,
"Always", "1":U,
"Cover Based", "2":U
     SIZE 16.6 BY 2.43 TOOLTIP "Include Condition"
     FGCOLOR 1 .

DEFINE RECTANGLE RECT-87
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 79.4 BY 1.57.

DEFINE RECTANGLE RECT-88
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 117.4 BY 8.81.

DEFINE RECTANGLE RECT-89
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 58.4 BY 8.81.

DEFINE VARIABLE SEL-Covers AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 17 BY 3.38 TOOLTIP "Covers where Applicable"
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LL_Mandatory AS LOGICAL INITIAL no 
     LABEL "Mandatory" 
     VIEW-AS TOGGLE-BOX
     SIZE 14.4 BY .62
     FGCOLOR 4  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      CLAIMSRQ, 
      CODES SCROLLING.

DEFINE QUERY REQ-BRW FOR 
      PRODCLMRQ, 
      B-CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CLAIMSRQ.ClmReqCode COLUMN-LABEL " C o d e" FORMAT "X(8)":U
      CLAIMSRQ.ClmReqSeq FORMAT ">>>>":U
      CLAIMSRQ.CreatedOn COLUMN-LABEL "  Created" FORMAT "99/99/9999":U
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 1
      CODES.Eng_Full COLUMN-LABEL "Requirement Description" FORMAT "X(55)":U
            WIDTH 60.6
      ENTRY(INTEGER(CLAIMSRQ.ReqStatus) + 1, ",Pending,Received, Waived") COLUMN-LABEL " Status" FORMAT " X(10)":U
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      CLAIMSRQ.DateReceived COLUMN-LABEL " Received on" FORMAT "99/99/9999":U
  ENABLE
      CLAIMSRQ.ClmReqCode
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 117.4 BY 4.95
         BGCOLOR 15 FGCOLOR 1  EXPANDABLE TOOLTIP "Claim Requirements".

DEFINE BROWSE REQ-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS REQ-BRW MAIN-FRAME _STRUCTURED
  QUERY REQ-BRW NO-LOCK DISPLAY
      PRODCLMRQ.ClmReqCode COLUMN-LABEL " C o d e" FORMAT "X(8)":U
      B-CODES.Eng_Full COLUMN-LABEL "Product Requirement" FORMAT "X(58)":U
            WIDTH 59
      PRODCLMRQ.EffectiveDate COLUMN-LABEL "     Effective" FORMAT "99/99/9999":U
      PRODCLMRQ.ReqSCode FORMAT "/no":U LABEL-FGCOLOR 15 LABEL-BGCOLOR 1
      PRODCLMRQ.IsMandatory FORMAT "yes/":U LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      ENTRY(INTEGER(B-CODES.Eng_Short) + 1, ",Internal,External") COLUMN-LABEL " Source" FORMAT "X(14)":U
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 1
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 117.4 BY 4.95
         BGCOLOR 8 FGCOLOR 1  EXPANDABLE TOOLTIP "Double-Click to Include Selected Requirement".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Bn_Add AT ROW 1.38 COL 41
     Bn_Edit AT ROW 1.38 COL 47.2
     Bn_Waive AT ROW 1.38 COL 53.2
     Bn_Print AT ROW 1.38 COL 106.2
     Bn_Done AT ROW 1.38 COL 113.6
     Bn_Received AT ROW 1.43 COL 61.2
     Bn_NotReceived AT ROW 1.43 COL 84.2
     MAIN-BRW AT ROW 3.86 COL 2.2
     cUserNotes AT ROW 9.81 COL 3.8 HELP
          "User Notes" NO-LABEL
     cReqNotes AT ROW 9.81 COL 62.2 HELP
          "Requirement Notes" NO-LABEL
     LL_Mandatory AT ROW 12.38 COL 62.4
     cIncludeRef AT ROW 13.24 COL 62.4 HELP
          "When to Include" NO-LABEL
     SEL-Covers AT ROW 13.24 COL 79.4 NO-LABEL
     Bn_Attach AT ROW 16.33 COL 3.8
     Bn_Open AT ROW 16.33 COL 54.8
     REQ-BRW AT ROW 17.86 COL 2.2
     cClaimNo AT ROW 1.1 COL 16.2 COLON-ALIGNED
     CLAIMS.DateOccured AT ROW 1.76 COL 16.2 COLON-ALIGNED
          LABEL "Occured on" FORMAT "99/99/9999"
           VIEW-AS TEXT 
          SIZE 21.2 BY .62
          BGCOLOR 15 FGCOLOR 12 FONT 8
     CLAIMS.DateDeclared AT ROW 2.43 COL 16.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 21.2 BY .62
          BGCOLOR 15 FGCOLOR 9 FONT 8
     cPolicyNo AT ROW 3.1 COL 16.2 COLON-ALIGNED
     cName AT ROW 3.1 COL 38.2 COLON-ALIGNED NO-LABEL
     cUserID AT ROW 9.1 COL 31.8 COLON-ALIGNED
     LD_ClaimLimit AT ROW 12.38 COL 93.8 COLON-ALIGNED
     cFileName AT ROW 16.62 COL 18 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     cCoverName AT ROW 16.81 COL 70.8 COLON-ALIGNED
     RECT-87 AT ROW 1.24 COL 40.2
     RECT-88 AT ROW 8.91 COL 2.2
     RECT-89 AT ROW 8.91 COL 61.2
     " User Notes" VIEW-AS TEXT
          SIZE 12 BY .76 AT ROW 9.1 COL 3.8
          BGCOLOR 0 FGCOLOR 15 
     " Requirement Notes" VIEW-AS TEXT
          SIZE 20 BY .76 AT ROW 9.1 COL 62.2
          BGCOLOR 0 FGCOLOR 15 
     SPACE(38.19) SKIP(13.18)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Claim Requirements...".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-CLAIMSRQ B "?" ? ims CLAIMSRQ
      TABLE: B-CODES B "?" ? ims CODES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Bn_NotReceived MAIN-FRAME */
/* BROWSE-TAB REQ-BRW Bn_Open MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Attach IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR BUTTON Bn_Edit IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON Bn_NotReceived IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON Bn_Open IN FRAME MAIN-FRAME
   NO-ENABLE 4 6                                                        */
/* SETTINGS FOR BUTTON Bn_Print IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON Bn_Received IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON Bn_Waive IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN cClaimNo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cCoverName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cCoverName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cFileName IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR RADIO-SET cIncludeRef IN FRAME MAIN-FRAME
   4                                                                    */
/* SETTINGS FOR FILL-IN cName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cPolicyNo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR cReqNotes IN FRAME MAIN-FRAME
   4                                                                    */
ASSIGN 
       cReqNotes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cUserID IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR EDITOR cUserNotes IN FRAME MAIN-FRAME
   4                                                                    */
ASSIGN 
       cUserNotes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN CLAIMS.DateDeclared IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CLAIMS.DateOccured IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN LD_ClaimLimit IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Mandatory IN FRAME MAIN-FRAME
   4                                                                    */
ASSIGN 
       MAIN-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-MAIN-BRW:HANDLE.

/* SETTINGS FOR RECTANGLE RECT-87 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-88 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-89 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       REQ-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-REQ-BRW:HANDLE.

/* SETTINGS FOR SELECTION-LIST SEL-Covers IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       SEL-Covers:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CLAIMSRQ,ims.CODES WHERE ims.CLAIMSRQ ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "CLAIMSRQ.ClaimSerNo = CLAIMS.ClaimSerNo"
     _JoinCode[2]      = "ims.CODES.Tbl_Name = ""_CLAIM-REQ""
  AND ims.CODES.Code = ims.CLAIMSRQ.ClmReqCode"
     _FldNameList[1]   > ims.CLAIMSRQ.ClmReqCode
"CLAIMSRQ.ClmReqCode" " C o d e" "X(8)" "character" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CLAIMSRQ.ClmReqSeq
"CLAIMSRQ.ClmReqSeq" ? ">>>>" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CLAIMSRQ.CreatedOn
"CLAIMSRQ.CreatedOn" "  Created" ? "date" ? ? ? 1 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Requirement Description" "X(55)" "character" ? ? ? ? ? ? no ? no no "60.6" yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"ENTRY(INTEGER(CLAIMSRQ.ReqStatus) + 1, "",Pending,Received, Waived"")" " Status" " X(10)" ? ? ? ? 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.CLAIMSRQ.DateReceived
"CLAIMSRQ.DateReceived" " Received on" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE REQ-BRW
/* Query rebuild information for BROWSE REQ-BRW
     _TblList          = "ims.PRODCLMRQ,ims.B-CODES WHERE ims.PRODCLMRQ ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "ims.PRODCLMRQ.Product = CLAIMS.Product"
     _JoinCode[2]      = "B-CODES.Tbl_Name = ""_CLAIM-REQ""
  AND B-CODES.Code = ims.PRODCLMRQ.ClmReqCode"
     _FldNameList[1]   > ims.PRODCLMRQ.ClmReqCode
"PRODCLMRQ.ClmReqCode" " C o d e" "X(8)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.B-CODES.Eng_Full
"B-CODES.Eng_Full" "Product Requirement" "X(58)" "character" ? ? ? ? ? ? no ? no no "59" yes no no "U" "" ""
     _FldNameList[3]   > ims.PRODCLMRQ.EffectiveDate
"PRODCLMRQ.EffectiveDate" "     Effective" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.PRODCLMRQ.ReqSCode
"PRODCLMRQ.ReqSCode" ? "/no" "logical" ? ? ? 1 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.PRODCLMRQ.IsMandatory
"PRODCLMRQ.IsMandatory" ? "yes/" "logical" ? ? ? 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"ENTRY(INTEGER(B-CODES.Eng_Short) + 1, "",Internal,External"")" " Source" "X(14)" ? ? ? ? 1 15 ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE REQ-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Claim Requirements... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Add MAIN-FRAME
ON CHOOSE OF Bn_Add IN FRAME MAIN-FRAME /* Add */
DO:
   RUN AddNewReq.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Attach
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Attach MAIN-FRAME
ON CHOOSE OF Bn_Attach IN FRAME MAIN-FRAME /* Attach... */
DO:
   IF SELF:LABEL = "Attach..." THEN DO:
      RUN AttachFile.
   END.
   ELSE DO:
      RUN RemoveAttachement.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Edit MAIN-FRAME
ON CHOOSE OF Bn_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   RUN EditNotes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_NotReceived
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_NotReceived MAIN-FRAME
ON CHOOSE OF Bn_NotReceived IN FRAME MAIN-FRAME /* Not Received */
DO:
   RUN NotReceived.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Open MAIN-FRAME
ON CHOOSE OF Bn_Open IN FRAME MAIN-FRAME /* Open */
DO:
   RUN ViewAttachement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN PrintList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Received
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Received MAIN-FRAME
ON CHOOSE OF Bn_Received IN FRAME MAIN-FRAME /* Received... */
DO:
   RUN Received.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Waive
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Waive MAIN-FRAME
ON CHOOSE OF Bn_Waive IN FRAME MAIN-FRAME /* Waive */
DO:
   RUN WaiveRequirement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cIncludeRef
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cIncludeRef MAIN-FRAME
ON VALUE-CHANGED OF cIncludeRef IN FRAME MAIN-FRAME
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Mandatory
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Mandatory MAIN-FRAME
ON VALUE-CHANGED OF LL_Mandatory IN FRAME MAIN-FRAME /* Mandatory */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  /* APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF Bn_Edit:SENSITIVE THEN RUN EditNotes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CLAIMSRQ THEN DO:
      ASSIGN LL_Mandatory = no
             LD_ClaimLimit = 0
             cReqNotes = ""
             cUserNotes = CLAIMSRQ.UserNotes
             cReqNotes:BGCOLOR = 7
             cReqNotes:FGCOLOR = 14
             Bn_Print:SENSITIVE = yes
             Bn_Add:SENSITIVE = PL_CanEdit
             Bn_Edit:SENSITIVE = PL_CanEdit
             Bn_Open:SENSITIVE = PL_CanEdit AND (CLAIMSRQ.FileName <> "")
             Bn_Attach:SENSITIVE = PL_CanEdit
             Bn_Attach:LABEL = (IF CLAIMSRQ.FileName <> "" THEN "Remove" ELSE "Attach...")
             Bn_Waive:SENSITIVE = (CLAIMSRQ.ReqStatus = "1") AND PL_CanEdit
             Bn_Received:SENSITIVE = (CLAIMSRQ.ReqStatus = "1") AND PL_CanEdit
             Bn_NotReceived:SENSITIVE = (CLAIMSRQ.ReqStatus <> "1") AND PL_CanEdit
             Bn_NotReceived:LABEL = (IF CLAIMSRQ.ReqStatus = "3" THEN "Reset as Pending" ELSE "Not Received")
             cIncludeRef = "0".
      IF LENGTH(CLAIMSRQ.FileName) > 25 THEN DO:
         ASSIGN cFileName = "..." + SUBSTR(CLAIMSRQ.FileName, LENGTH(CLAIMSRQ.FileName) - 25)
                cFileName:TOOLTIP = CLAIMSRQ.FileName.
      END.
      ELSE DO:
         ASSIGN cFileName = CLAIMSRQ.FileName
                cFileName:TOOLTIP = "".
      END.
      HIDE cCoverName IN FRAME MAIN-FRAME.
      IF CLAIMSRQ.ClmReqCode <> "_UDF" THEN DO:
         FIND PRODCLMRQ WHERE PRODCLMRQ.Product = CLAIMS.Product
                          AND PRODCLMRQ.ClmReqCode = CLAIMSRQ.ClmReqCode NO-LOCK NO-ERROR.
         IF AVAILABLE PRODCLMRQ THEN DO:
            ASSIGN LL_Mandatory = PRODCLMRQ.IsMandatory 
                   LD_ClaimLimit = PRODCLMRQ.ClaimLimit 
                   cReqNotes = PRODCLMRQ.ReqNotes
                   LL_Mandatory = PRODCLMRQ.IsMandatory 
                   cIncludeRef = PRODCLMRQ.IncludeRef 
                   SEL-Covers:LIST-ITEMS = PRODCLMRQ.CoversList.
         END.
      END.
      RUN lib\GetUserID.p (CLAIMSRQ.User_No, OUTPUT cUserID).
      DISPLAY {&LIST-4} WITH FRAME MAIN-FRAME.
      IF cIncludeRef < "2" THEN DO:
         HIDE SEL-Covers cCoverName IN FRAME MAIN-FRAME.
      END.
      ELSE DO:
         DISPLAY SEL-Covers WITH FRAME MAIN-FRAME.
         ENABLE  SEL-Covers WITH FRAME MAIN-FRAME.
      END.
   END.
   ELSE DO:
      ASSIGN cFileName:TOOLTIP = ""
             Bn_Add:SENSITIVE = PL_CanEdit.
      HIDE {&LIST-4} SEL-Covers cCoverName IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_AttachFile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_AttachFile MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_AttachFile /* Attach File */
DO:
  IF Bn_Attach:SENSITIVE IN FRAME MAIN-FRAME THEN RUN AttachFile.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_EditNotes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_EditNotes MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_EditNotes /* Edit Notes */
DO:
   IF Bn_Edit:SENSITIVE IN FRAME MAIN-FRAME THEN RUN EditNotes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_FlagAsNotReceived
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_FlagAsNotReceived MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_FlagAsNotReceived /* Flag as Not Received */
DO:
   IF Bn_NotReceived:SENSITIVE IN FRAME MAIN-FRAME THEN RUN NotReceived.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_FlagAsReceived
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_FlagAsReceived MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_FlagAsReceived /* Flag as Received */
DO:
   IF Bn_Received:SENSITIVE IN FRAME MAIN-FRAME THEN RUN Received.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_IncludeRequirement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_IncludeRequirement MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_IncludeRequirement /* Include Requirement */
DO:
   RUN IncludeRequirement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ViewAttachement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ViewAttachement MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_ViewAttachement /* View Attachement */
DO:
   IF Bn_Open:SENSITIVE IN FRAME MAIN-FRAME THEN RUN ViewAttachement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_WaiveRequirement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_WaiveRequirement MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_WaiveRequirement /* Waive Requirement */
DO:
   IF Bn_Waive:SENSITIVE IN FRAME MAIN-FRAME THEN RUN WaiveRequirement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME REQ-BRW
&Scoped-define SELF-NAME REQ-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REQ-BRW MAIN-FRAME
ON ENTRY OF REQ-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE Bn_Attach Bn_Open WITH FRAME MAIN-FRAME.
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REQ-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF REQ-BRW IN FRAME MAIN-FRAME
DO:
   RUN IncludeRequirement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REQ-BRW MAIN-FRAME
ON VALUE-CHANGED OF REQ-BRW IN FRAME MAIN-FRAME
DO:
  IF AVAILABLE PRODCLMRQ THEN DO:
     ASSIGN cReqNotes:BGCOLOR = 15
            cReqNotes:FGCOLOR = 4
            cReqNotes:SCREEN-VALUE = PRODCLMRQ.ReqNotes
            LD_ClaimLimit:SCREEN-VALUE = STRING(PRODCLMRQ.ClaimLimit,">>>,>>>,>>>,>>>")
            LL_Mandatory = PRODCLMRQ.IsMandatory 
            cIncludeRef = PRODCLMRQ.IncludeRef 
            SEL-Covers:LIST-ITEMS = PRODCLMRQ.CoversList.
     VIEW cReqNotes LD_ClaimLimit IN FRAME MAIN-FRAME.
     DISPLAY LL_Mandatory cIncludeRef WITH FRAME MAIN-FRAME.
     IF cIncludeRef < "2" THEN DO:
        HIDE SEL-Covers cCoverName IN FRAME MAIN-FRAME.
     END.
     ELSE DO:
        DISPLAY SEL-Covers WITH FRAME MAIN-FRAME.
        ENABLE  SEL-Covers WITH FRAME MAIN-FRAME.
     END.
  END.
  ELSE DO:
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-Covers
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Covers MAIN-FRAME
ON VALUE-CHANGED OF SEL-Covers IN FRAME MAIN-FRAME
DO:
   IF SEL-Covers:SCREEN-VALUE = "" OR
      SEL-Covers:SCREEN-VALUE = ? THEN DO:
      HIDE cCoverName IN FRAME MAIN-FRAME.
   END.
   ELSE DO:
      FIND COVERAGE WHERE COVERAGE.Cover = SEL-Covers:SCREEN-VALUE NO-LOCK NO-ERROR.
      cCoverName = (IF AVAILABLE COVERAGE 
                       THEN COVERAGE.Eng_Desc
                       ELSE (SEL-Covers:SCREEN-VALUE + " Not Found!")).
      DISPLAY cCoverName WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetFrame.
   RUN enable_UI.
   APPLY "ENTRY" TO MAIN-BRW.
   WAIT-FOR CHOOSE OF Bn_Done.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddNewReq MAIN-FRAME 
PROCEDURE AddNewReq :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "Sure you Want to Add a New User-Defined Requirement?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "New Requirement..."
    UPDATE LL_Work.
   IF NOT LL_WORK THEN RETURN "".
   ASSIGN cUserNotes = ""
          LL_Work = no.
   RUN util\InpEdit.w ("Describe Requirement below",
                       "Please describe the User-Defined Claim Requirement you are Creating",
                       INPUT-OUTPUT LC_Work, INPUT-OUTPUT LL_Work).
   IF LL_Work THEN RETURN "".
   IF LC_Work = "" THEN DO:
      MESSAGE "User-Defined Requirement needs a Description!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR
        TITLE "Missing Requirement Description".
      RETURN "".
   END.
   
   DO TRANSACTION
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR":
      FIND LAST B-CLAIMSRQ WHERE B-CLAIMSRQ.ClaimSerNo = CLAIMS.ClaimSerNo
                             AND B-CLAIMSRQ.ClmReqCode = "_UDF" NO-LOCK NO-ERROR.
      i = (IF AVAILABLE B-CLAIMSRQ THEN B-CLAIMSRQ.ClmReqSeq + 1 ELSE 1).
      CREATE CLAIMSRQ.
      ASSIGN CLAIMSRQ.ClaimSerNo = CLAIMS.ClaimSerNo
             CLAIMSRQ.ClmReqCode = "_UDF"
             CLAIMSRQ.ClmReqSeq = i
             CLAIMSRQ.CreatedOn = TODAY
             CLAIMSRQ.DateReceived = ?
             CLAIMSRQ.ReqStatus = "1"
             CLAIMSRQ.UserNotes = LC_Work
             CLAIMSRQ.User_No = GI_UserNo
             LR_RecID = RECID(CLAIMSRQ).
   END.
   LC_Work = "".
   OPEN QUERY MAIN-BRW
          FOR EACH CLAIMSRQ WHERE CLAIMSRQ.ClaimSerNo = CLAIMS.ClaimSerNo NO-LOCK,
              EACH CODES WHERE CODES.Tbl_Name = "_CLAIM-REQ"
                           AND CODES.Code = CLAIMSRQ.ClmReqCode NO-LOCK.
   REPOSITION MAIN-BRW TO RECID LR_RecID NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AttachFile MAIN-FRAME 
PROCEDURE AttachFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR FileName   AS CHAR       NO-UNDO.
DEF VAR OK_Pressed AS LOG        NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN FileName = CLAIMSRQ.FileName.
   SYSTEM-DIALOG GET-FILE FileName
                 TITLE "Choose file to Attach"
                 FILTERS "Printer files (*.prn)"  "*.prn",
                         "Text files    (*.txt)"  "*.txt",
                         "Excel Sheets  (*.xls)"  "*.xls",
                         "Word Documents(*.doc)"  "*.doc",
                         "Presentations (*.ppt)"  "*.ppt",
                         "HTML (*.htm *.html)"  "*.htm,*.html",
                         "Multimedia files (*.avi *.wav)" "*.avi,*.wav",
                         "Pictures (*.bmp *.gif)" "*.bmp,*.gif",
                         "All files     (*.*)"    "*.*"
                 INITIAL-FILTER 4
                 /* RETURN-TO-START-DIR */
                 MUST-EXIST
                 UPDATE OK_Pressed
              IN WINDOW ACTIVE-WINDOW.
   IF NOT OK_Pressed THEN RETURN "ERROR".
   DO TRANSACTION
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR":
      FIND CURRENT CLAIMSRQ EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE CLAIMSRQ THEN DO:
         MESSAGE "Claim Requirement is Locked by Another User!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR
           TITLE "Please Try Later...".
         UNDO, RETURN "ERROR".
      END.
      ASSIGN CLAIMSRQ.FileName = FileName
             CLAIMSRQ.User_No = GI_UserNo.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditNotes MAIN-FRAME 
PROCEDURE EditNotes :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Work = cUserNotes
          LL_Work = no.
   RUN util\InpEdit.w ("Describe Requirement below",
                       "Enter Notes regarding the Claim Requirement: " +
                       TRIM(CLAIMSRQ.ClmReqCode) +  
                       (IF CLAIMSRQ.ClmReqSeq > 0 THEN ("/" + TRIM(STRING(CLAIMSRQ.ClmReqSeq))) ELSE ""),
                       INPUT-OUTPUT LC_Work, INPUT-OUTPUT LL_Work).
   IF LL_Work THEN RETURN "".
   IF CLAIMSRQ.ClmReqCode = "_UDF" AND 
      LC_Work = "" THEN DO:
      MESSAGE "User-Defined Requirement needs a Description!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR
        TITLE "Missing Requirement Description".
      RETURN "".
   END.
   
   DO TRANSACTION
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR":
      FIND CURRENT CLAIMSRQ EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE CLAIMSRQ THEN DO:
         MESSAGE "Claim Requirement is Locked by Another User!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR
           TITLE "Please Try Later...".
         UNDO, RETURN "ERROR".
      END.
      ASSIGN CLAIMSRQ.UserNotes = LC_Work
             CLAIMSRQ.User_No = GI_UserNo.
   END.
   LC_Work = "".
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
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
  DISPLAY cUserNotes cReqNotes LL_Mandatory cIncludeRef cClaimNo cPolicyNo cName 
          cUserID LD_ClaimLimit cFileName 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE CLAIMS THEN 
    DISPLAY CLAIMS.DateOccured CLAIMS.DateDeclared 
      WITH FRAME MAIN-FRAME.
  ENABLE Bn_Add Bn_Done MAIN-BRW cUserNotes cReqNotes LL_Mandatory cIncludeRef 
         REQ-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE IncludeRequirement MAIN-FRAME 
PROCEDURE IncludeRequirement :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND B-CLAIMSRQ WHERE B-CLAIMSRQ.ClaimSerNo = CLAIMS.ClaimSerNo
                     AND B-CLAIMSRQ.ClmReqCode = PRODCLMRQ.ClmReqCode NO-LOCK NO-ERROR.
   IF AVAILABLE B-CLAIMSRQ THEN DO:
      MESSAGE "Claim Requirement:" PRODCLMRQ.ClmReqCode "Already Included!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   LL_Work = no.
   IF cIncludeRef = "2" THEN DO:
      ASSIGN LL_Work = no
             LI_Work = NUM-ENTRIES(SEL-Covers:LIST-ITEMS).
      DO i = 1 TO LI_Work:
         LC_Work = ENTRY(i, SEL-COVERS:LIST-ITEMS).
         IF CAN-FIND(CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                               AND CLAIMRI.RecType = "1"
                               AND CLAIMRI.CoverClass = LC_Work 
                               AND CLAIMRI.ClaimEval <> 0 NO-LOCK) THEN DO:
            LL_Work = yes.
            LEAVE.
         END.
      END.
      IF NOT LL_Work THEN DO:
         MESSAGE "Claim Requirement:" PRODCLMRQ.ClmReqCode "-" B-CODES.Eng_Full SKIP
                 "is COVER-BASED and Claim Does Not include any of" SKIP
                 "the Related Covers with an Evaluation > 0" SKIP(1)
                 "Sure you Still Want to INCLUDE Requirement?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Include Requirement..."
          UPDATE LL_Work.
         IF NOT LL_Work THEN RETURN "ERROR".
      END.
   END.
   IF NOT LL_Work THEN DO:
      MESSAGE "Sure you Want to Add the Claim Requirement:" SKIP(1)
              PRODCLMRQ.ClmReqCode "-" B-CODES.Eng_Full SKIP(1)
              "to Claim:" cClaimNo + "?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Include Requirement..."
       UPDATE LL_Work.
      IF NOT LL_WORK THEN RETURN "".
   END.
   DO TRANSACTION
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR":
      CREATE CLAIMSRQ.
      ASSIGN CLAIMSRQ.ClaimSerNo = CLAIMS.ClaimSerNo
             CLAIMSRQ.ClmReqCode = PRODCLMRQ.ClmReqCode
             CLAIMSRQ.ClmReqSeq = 0
             CLAIMSRQ.CreatedOn = TODAY
             CLAIMSRQ.DateReceived = ?
             CLAIMSRQ.ReqStatus = "1"
             CLAIMSRQ.UserNotes = ""
             CLAIMSRQ.User_No = GI_UserNo
             LR_RecID = RECID(CLAIMSRQ).
   END.
   LC_Work = "".
   OPEN QUERY MAIN-BRW
          FOR EACH CLAIMSRQ WHERE CLAIMSRQ.ClaimSerNo = CLAIMS.ClaimSerNo NO-LOCK,
              EACH CODES WHERE CODES.Tbl_Name = "_CLAIM-REQ"
                           AND CODES.Code = CLAIMSRQ.ClmReqCode NO-LOCK.
   REPOSITION MAIN-BRW TO RECID LR_RecID NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE NotReceived MAIN-FRAME 
PROCEDURE NotReceived :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "Sure you Want to Reset Selected Requirement as PENDING?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Reset as Pending"
    UPDATE LL_Work.
   IF NOT LL_WORK THEN RETURN "".
   DO TRANSACTION
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR":
      FIND CURRENT CLAIMSRQ EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE CLAIMSRQ THEN DO:
         MESSAGE "Claim Requirement is Locked by Another User!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR
           TITLE "Please Try Later...".
         UNDO, RETURN "ERROR".
      END.
      ASSIGN CLAIMSRQ.ReqStatus = "1"
             CLAIMSRQ.DateReceived = ?
             CLAIMSRQ.User_No = GI_UserNo.
   END.
   LC_Work = "".
   MAIN-BRW:REFRESH().
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintList MAIN-FRAME 
PROCEDURE PrintList :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN MAIN-BRW:PRIVATE-DATA = "Claim Requirements of Claim no: " + 
                                  cClaimNo:SCREEN-VALUE + " Occured on: " + CLAIMS.DateOccured:SCREEN-VALUE +
                                  chr(10) +
                                  " Policy no: " + cPolicyNo:SCREEN-VALUE + 
                                  " Insured: " +
                                  TRIM(STRING(CLAIMS.PIN)) + " - " + cName:SCREEN-VALUE.
   RUN util\BrwSend.w (MAIN-BRW:Handle).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Received MAIN-FRAME 
PROCEDURE Received :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LD_Date = CLAIMSRQ.DateReceived.
   RUN util\InpDate.w ("Date Requirement was Received",
                       "Declaring Reception of Claim Requirement...",
                       "99/99/9999",
                       "Please Enter the Date you received the Claim Requirement",
                       INPUT-OUTPUT LD_Date).
   IF LD_Date = ? OR
      LD_Date > TODAY OR
      LD_Date < CLAIMS.DateOccured THEN DO:
      MESSAGE "Date Entered:" STRING(LD_Date,"99/99/9999") "is Invalid!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR
        TITLE "Invalid Reception Date".
      RETURN "ERROR".
   END.

   DO TRANSACTION
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR":
      FIND CURRENT CLAIMSRQ EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE CLAIMSRQ THEN DO:
         MESSAGE "Claim Requirement is Locked by Another User!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR
           TITLE "Please Try Later...".
         UNDO, RETURN "ERROR".
      END.
      ASSIGN CLAIMSRQ.ReqStatus = "2"
             CLAIMSRQ.DateReceived = LD_Date
             CLAIMSRQ.User_No = GI_UserNo.
   END.
   MAIN-BRW:REFRESH().
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RemoveAttachement MAIN-FRAME 
PROCEDURE RemoveAttachement :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR FileName   AS CHAR       NO-UNDO.
DEF VAR OK_Pressed AS LOG        NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   DO TRANSACTION
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR":
      FIND CURRENT CLAIMSRQ EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE CLAIMSRQ THEN DO:
         MESSAGE "Claim Requirement is Locked by Another User!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR
           TITLE "Please Try Later...".
         UNDO, RETURN "ERROR".
      END.
      ASSIGN CLAIMSRQ.FileName = ""
             CLAIMSRQ.User_No = GI_UserNo
             cFileName = "".
   END.
   APPLY "ENTRY" TO MAIN-BRW.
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
   ASSIGN cClaimNo = CLAIMS.Sub_Journal + "/" + STRING(CLAIMS.ClaimYear,"9999") + "/" + TRIM(STRING(CLAIMS.ClaimNo))
          cPolicyNo = TRIM(CLAIMS.Product) + "/" + TRIM(STRING(CLAIMS.Policy_No))
          CLAIMSRQ.ClmReqCode:READ-ONLY IN BROWSE MAIN-BRW = yes.
   RUN lib\GetPName.p (CLAIMS.PIN, no, OUTPUT cName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ViewAttachement MAIN-FRAME 
PROCEDURE ViewAttachement :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cExtension AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF SEARCH(CLAIMSRQ.FileName) = ? THEN DO:
      MESSAGE "Could Not Find Attached File:" SKIP(1)
              CLAIMSRQ.FileName SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "ERROR".
   END.
   ASSIGN cExtension = ENTRY(2,CLAIMSRQ.FileName,".").
   IF LOOKUP(cExtension, "xls,doc,ppt,htm,html,gif,avi,bmp,wav") > 0 THEN DO:
      RUN winapi\OpenDocument.p (CLAIMSRQ.FileName).
   END.
   ELSE IF LOOKUP(cExtension, "prn,txt") > 0 THEN DO:
      RUN util\ViewFilD.w (CLAIMSRQ.FileName).
   END.
   ELSE DO:
      MESSAGE "I Don't know how to Open the Attached File:" SKIP(1)
              CLAIMSRQ.FileName SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE WaiveRequirement MAIN-FRAME 
PROCEDURE WaiveRequirement :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = yes.
   IF cIncludeRef <> "0" THEN DO:
      IF cIncludeRef = "1" THEN DO:
         MESSAGE "Claim Requirement:" CLAIMSRQ.ClmReqCode "-" CODES.Eng_Full SKIP
                 "is ALWAYS REQUIRED and Cannot be Waived!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
      LI_Work = NUM-ENTRIES(SEL-Covers:LIST-ITEMS).
      DO i = 1 TO LI_Work:
         ASSIGN LC_Work = ENTRY(i, SEL-COVERS:LIST-ITEMS).
         IF CAN-FIND(CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                               AND CLAIMRI.RecType = "1"
                               AND CLAIMRI.CoverClass = LC_Work 
                               AND CLAIMRI.ClaimEval <> 0 NO-LOCK) THEN DO:
            MESSAGE "Claim Requirement:" CLAIMSRQ.ClmReqCode "-" CODES.Eng_Full SKIP
                    "is COVER-BASED and Claim includes the Cover:" LC_Work SKIP
                    "with an Evaluation > 0" SKIP(1)
                    "    Requirement Cannot be Deleted/Waived!" SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
            RETURN "ERROR".
         END.
      END.
      LL_Work = no.
   END.
   IF LL_Work AND LL_Mandatory THEN DO:
      MESSAGE "Claim Requirement:" CLAIMSRQ.ClmReqCode "-" CODES.Eng_Full SKIP
              "is MANDATORY and Cannot be Waived!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   LL_Work = no.
   MESSAGE "Sure you Want to WAIVE the Selected Requirement?" SKIP(1)
           "This will Not Delete it, Just Flag it as Waived." SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Waive Requirement..."
    UPDATE LL_Work.
   IF NOT LL_WORK THEN RETURN "".
   DO TRANSACTION
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR":
      FIND CURRENT CLAIMSRQ EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE CLAIMSRQ THEN DO:
         MESSAGE "Claim Requirement is Locked by Another User!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR
           TITLE "Please Try Later...".
         UNDO, RETURN "ERROR".
      END.
      ASSIGN CLAIMSRQ.ReqStatus = "3"
             CLAIMSRQ.UserNotes = "Waived on: " + STRING(TODAY,"99/99/9999") + 
                                  (IF CLAIMSRQ.UserNotes <> "" THEN (chr(10) + CLAIMSRQ.UserNotes) ELSE "").
             CLAIMSRQ.User_No = GI_UserNo.
   END.
   LC_Work = "".
   MAIN-BRW:REFRESH().
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

