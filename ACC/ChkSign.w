&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: acc\ChkSign.w
Description: Who Can Sign anf for How Much  
 Parameters: Input BUFFER BANKAC
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
{incl\sysvar.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF PARAMETER BUFFER BANKAC   FOR BANKAC.
DEF PARAMETER BUFFER PERSONS  FOR PERSONS.
DEF PARAMETER BUFFER ACCOUNTS FOR ACCOUNTS.
DEF OUTPUT PARAMETER PL_Cancel AS LOG NO-UNDO.
&ELSE
{incl\UIBisRUN.i}
FIND BANKAC WHERE BANKAC.PIN = 145
              AND BANKAC.PIN_Seq = 1 NO-ERROR.
     IF NOT AVAILABLE BANKAC THEN RETURN "ERROR".
FIND PERSONS OF BANKAC NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
FIND ACCOUNTS OF BANKAC NO-LOCK NO-ERROR.
     IF NOT AVAILABLE ACCOUNTS THEN RETURN "ERROR".
              DEF VAR PC_Reason AS CHAR NO-UNDO.
DEF VAR PL_Cancel AS LOG NO-UNDO.
&ENDIF
/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR         NO-UNDO.
DEF VAR i           AS INT          NO-UNDO.
DEF VAR j           AS INT          NO-UNDO.
DEF VAR LI_NLim     AS INT          NO-UNDO.
DEF VAR LL_Work     AS LOG          NO-UNDO.
DEF VAR LI_Amt      AS DEC          NO-UNDO.
DEF VAR LC_List     AS CHAR         NO-UNDO.
DEF VAR LC_List2    AS CHAR         NO-UNDO.
DEF VAR LC_Cur4     AS CHAR         NO-UNDO.
DEF VAR MAIN-REC    AS RECID        NO-UNDO.
DEF VAR LC_LogMsg   AS CHAR         NO-UNDO.
DEF VAR LC_CheckSignLevels AS CHAR  NO-UNDO.

DEF TEMP-TABLE UWRGRILL NO-UNDO 
    FIELD UW_Grill   AS CHAR FORMAT "X(3)"
    FIELD UW_ReqList AS CHAR FORMAT "X(100)" EXTENT 7
    FIELD UW_SI      AS DEC FORMAT ">>>,>>>,>>>,>>9"
    INDEX UWRGRILL UW_Grill UW_SI.
    
DEF TEMP-TABLE T-LIMITS NO-UNDO
    FIELD UW_Grill   AS CHAR FORMAT "X(3)"
    FIELD UW_ReqList AS CHAR FORMAT "X(100)" EXTENT 7
    FIELD UW_SI      AS DEC FORMAT ">>>,>>>,>>>,>>9"
    INDEX T-LIMITS UW_Grill UW_SI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES UWRGRILL

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW UWRGRILL.UW_SI ~
UWRGRILL.UW_ReqList[1] UWRGRILL.UW_ReqList[2] UWRGRILL.UW_ReqList[3] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH UWRGRILL NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW UWRGRILL
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW UWRGRILL


/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Dlg ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Bn_Add LI_Update MAIN-BRW Btn_OK LC_SList1 ~
Btn_Cancel LC_SList2 
&Scoped-Define DISPLAYED-FIELDS BANKAC.PIN BANKAC.PIN_Seq PERSONS.FirstName ~
ACCOUNTS.Acc_Name BANKAC.BankAccNo 
&Scoped-Define DISPLAYED-OBJECTS LI_Update LC_SList1 LC_SList2 LC_CurDesc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Add 
     LABEL "&Add Limit" 
     SIZE 13 BY 1.1 TOOLTIP "Add a New Amount Limit"
     FONT 4.

DEFINE BUTTON Bn_Delete 
     LABEL "&Delete Limit" 
     SIZE 13 BY 1.1 TOOLTIP "Delete Selected Limit"
     FONT 4.

DEFINE BUTTON Bn_Edit 
     LABEL "&Edit List" 
     SIZE 13 BY 1.1 TOOLTIP "Edit List of Persons who may Sign"
     FONT 4.

DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel Changes":L 
     SIZE 25 BY 1.14 TOOLTIP "Cancel Changes"
     BGCOLOR 8 FONT 23.

DEFINE BUTTON Btn_OK 
     LABEL "Save Limits":L 
     SIZE 25 BY 1.14 TOOLTIP "Save Limits"
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_ChangeLevel 
     LABEL "Minimum Signature Level" 
     SIZE 28.6 BY 1.1
     FONT 4.

DEFINE VARIABLE LC_CurDesc AS CHARACTER FORMAT " X(256)":U 
     LABEL "C/Y" 
      VIEW-AS TEXT 
     SIZE 35.8 BY .62 TOOLTIP "Checking A/c Currency"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_SList1 AS CHARACTER FORMAT "X(800)":U 
     LABEL "Single Signature" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 82.6 BY 1.05
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_SList2 AS CHARACTER FORMAT "X(800)":U 
     LABEL "Joint Signatures" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 82.6 BY 1.05
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Update AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Single", 1,
"Joint Signatures", 2
     SIZE 26 BY 1.81 TOOLTIP "Select Signatures List to Update"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 127.6 BY 1.86.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      UWRGRILL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Dlg _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      UWRGRILL.UW_SI COLUMN-LABEL "Limit / USD" FORMAT ">>,>>>,>>>,>>>,>>9"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      UWRGRILL.UW_ReqList[1] COLUMN-LABEL " Single Signature Persons" FORMAT "X(35)"
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 COLUMN-FONT 4 LABEL-FGCOLOR 14 LABEL-BGCOLOR 9
      UWRGRILL.UW_ReqList[2] COLUMN-LABEL " Any 2 Signatures Persons" FORMAT "X(63)"
            COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 COLUMN-FONT 4 LABEL-FGCOLOR 9 LABEL-BGCOLOR 14
      UWRGRILL.UW_ReqList[3] COLUMN-LABEL "M/L" FORMAT " X(1)"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 COLUMN-FONT 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 LABEL-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 127.8 BY 7.76
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Defined Limits".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Bn_Add AT ROW 3.33 COL 1.8 HELP
          "Create a New Amount Limit"
     Bn_Edit AT ROW 3.33 COL 15.4 HELP
          "Update the List of Persons who may Sign"
     Bn_Delete AT ROW 3.33 COL 29 HELP
          "Delete Selected Limit"
     LI_Update AT ROW 3.33 COL 43.6 HELP
          "Which List to Update" NO-LABEL
     B_ChangeLevel AT ROW 3.33 COL 101
     MAIN-BRW AT ROW 5.29 COL 1.8 HELP
          "Limits and Signing Persons"
     Btn_OK AT ROW 13.24 COL 104.6
     LC_SList1 AT ROW 13.29 COL 19.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Btn_Cancel AT ROW 14.52 COL 104.6
     LC_SList2 AT ROW 14.57 COL 19.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     BANKAC.PIN AT ROW 1.48 COL 15.2 COLON-ALIGNED
          LABEL "Bank A/c" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 13 BY .62 TOOLTIP "Bank PIN"
          BGCOLOR 7 FGCOLOR 14 
     BANKAC.PIN_Seq AT ROW 1.48 COL 28.6 COLON-ALIGNED NO-LABEL FORMAT " 99"
           VIEW-AS TEXT 
          SIZE 5.6 BY .62 TOOLTIP "Bank A/c in o/books"
          BGCOLOR 7 FGCOLOR 14 
     PERSONS.FirstName AT ROW 1.48 COL 35 COLON-ALIGNED NO-LABEL FORMAT " X(60)"
           VIEW-AS TEXT 
          SIZE 49.4 BY .62 TOOLTIP "Bank Name"
          BGCOLOR 7 FGCOLOR 14 FONT 4
     LC_CurDesc AT ROW 1.48 COL 90.6 COLON-ALIGNED
     ACCOUNTS.Acc_Name AT ROW 2.24 COL 15.2 COLON-ALIGNED
          LABEL "Description" FORMAT " X(90)"
           VIEW-AS TEXT 
          SIZE 69.2 BY .62 TOOLTIP "A/c Description in o/books"
          BGCOLOR 7 FGCOLOR 14 FONT 4
     BANKAC.BankAccNo AT ROW 2.24 COL 90.6 COLON-ALIGNED
          LABEL "A/c#" FORMAT " X(50)"
           VIEW-AS TEXT 
          SIZE 35.8 BY .62 TOOLTIP "A/c no. as shown on Checking Book"
          BGCOLOR 7 FGCOLOR 11 FONT 4
     RECT-1 AT ROW 1.24 COL 1.8
     SPACE(0.99) SKIP(12.65)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Who Can Sign and for How Much":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
/* BROWSE-TAB MAIN-BRW B_ChangeLevel Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN ACCOUNTS.Acc_Name IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN BANKAC.BankAccNo IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR BUTTON Bn_Delete IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Edit IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_ChangeLevel IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PERSONS.FirstName IN FRAME Main-Dlg
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN LC_CurDesc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN BANKAC.PIN IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN BANKAC.PIN_Seq IN FRAME Main-Dlg
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.UWRGRILL"
     _FldNameList[1]   > ims.UWRGRILL.UW_SI
"UWRGRILL.UW_SI" "Limit / USD" ">>,>>>,>>>,>>>,>>9" "integer" 15 12 ? 15 12 ? no ?
     _FldNameList[2]   > ims.UWRGRILL.UW_ReqList[1]
"UWRGRILL.UW_ReqList[1]" " Single Signature Persons" "X(35)" "character" 15 4 4 9 14 ? no "Persons"
     _FldNameList[3]   > ims.UWRGRILL.UW_ReqList[2]
"UWRGRILL.UW_ReqList[2]" " Any 2 Signatures Persons" "X(63)" "character" 15 9 4 14 9 ? no "2 Signatures Users"
     _FldNameList[4]   > ims.UWRGRILL.UW_ReqList[3]
"UWRGRILL.UW_ReqList[3]" "M/L" " X(1)" "character" 15 12 4 12 15 4 no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Who Can Sign and for How Much */
DO:
   APPLY "CHOOSE" TO Btn_Cancel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Who Can Sign and for How Much */
DO:
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PL_Cancel.
  &ENDIF
   RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Add Main-Dlg
ON CHOOSE OF Bn_Add IN FRAME Main-Dlg /* Add Limit */
DO:
  RUN AddLimit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Delete Main-Dlg
ON CHOOSE OF Bn_Delete IN FRAME Main-Dlg /* Delete Limit */
DO:
   RUN DelLimit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Edit Main-Dlg
ON CHOOSE OF Bn_Edit IN FRAME Main-Dlg /* Edit List */
DO:
   RUN EditList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel Changes */
DO:
  ASSIGN PL_Cancel = yes.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PL_Cancel.
  &ENDIF
   RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Dlg
ON CHOOSE OF Btn_OK IN FRAME Main-Dlg /* Save Limits */
DO:
   RUN ValidateLists.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   ASSIGN LC_Work = "".
   FOR EACH UWRGRILL NO-LOCK:
       IF UWRGRILL.UW_ReqList[1] = "" AND
          UWRGRILL.UW_ReqList[2] = "" THEN NEXT.
       ASSIGN LC_Work = LC_Work + "\" +
                        TRIM(STRING(UWRGRILL.UW_SI,">>>>>>>>>>>9")) + ":" +
                        UWRGRILL.UW_ReqList[1] + ":" +
                        UWRGRILL.UW_ReqList[2] + ":" +
                        UWRGRILL.UW_ReqList[3].
   END.
   FIND CURRENT BANKAC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE BANKAC THEN DO:
      MESSAGE "Bank A/c Record is Locked!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   IF LC_Work <> "" THEN
      ASSIGN BANKAC.Signataire = SUBSTR(LC_Work, 2).
   ELSE
      ASSIGN BANKAC.Signataire = "".
   /* MESSAGE BANKAC.Signataire. */
   RUN DBSysLog IN DQ-LIB1 ("ACC","CheckSigning",40,LC_LogMsg).
   ASSIGN PL_Cancel = no.
   APPLY "GO" TO FRAME Main-Dlg.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ChangeLevel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ChangeLevel Main-Dlg
ON CHOOSE OF B_ChangeLevel IN FRAME Main-Dlg /* Minimum Signature Level */
DO:
   RUN GetSignatureLevel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_SList1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_SList1 Main-Dlg
ON LEAVE OF LC_SList1 IN FRAME Main-Dlg /* Single Signature */
DO:
   IF LC_SList1:SCREEN-VALUE <> LC_SList1 THEN DO:
      LC_SList1:SCREEN-VALUE = LC_SList1.
      MESSAGE "  You cannot Change List from Here" SKIP(1)
              "Press the [Edit List Button]to do so." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_SList2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_SList2 Main-Dlg
ON LEAVE OF LC_SList2 IN FRAME Main-Dlg /* Joint Signatures */
DO:
   IF LC_SList2:SCREEN-VALUE <> LC_SList2 THEN DO:
      LC_SList2:SCREEN-VALUE = LC_SList2.
      MESSAGE "  You cannot Change List from Here" SKIP(1)
              "Press the [Edit List Button]to do so." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Update
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Update Main-Dlg
ON VALUE-CHANGED OF LI_Update IN FRAME Main-Dlg
DO:
   ASSIGN LI_Update.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON CTRL-J OF MAIN-BRW IN FRAME Main-Dlg
DO:
   RUN EditList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME Main-Dlg
DO:
   RUN DelLimit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON INSERT-MODE OF MAIN-BRW IN FRAME Main-Dlg
DO:
   RUN AddLimit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME Main-Dlg
DO:
   RUN EditList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON RETURN OF MAIN-BRW IN FRAME Main-Dlg
DO:
   RUN EditList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Main-Dlg
DO:
  IF AVAILABLE UWRGRILL THEN DO:
     ASSIGN MAIN-REC = RECID(UWRGRILL)
            LC_List  = UWRGRILL.UW_ReqList[1]
            LC_SList1 = UWRGRILL.UW_ReqList[1]
            LC_SList2 = UWRGRILL.UW_ReqList[2]
            Bn_Edit:SENSITIVE = yes
            Bn_Delete:SENSITIVE = yes
            B_ChangeLevel:SENSITIVE = (UW_ReqList[2] <> "").
     DISPLAY LC_SList1 LC_SList2 WITH FRAME Main-Dlg.
  END.
  ELSE DO:
     ASSIGN MAIN-REC = ?
            LC_List  = ""
            Bn_Edit:SENSITIVE = no
            Bn_Delete:SENSITIVE = no
            B_ChangeLevel:SENSITIVE = no.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN lib\GetCYDes.p (BANKAC.Cur_Code, no, OUTPUT LC_Work).
   ASSIGN LC_CurDesc = ENTRY(1, LC_Work)
          LC_Cur4    = ENTRY(2, LC_Work)
          PL_Cancel  = yes
          LI_NLim = NUM-ENTRIES(BANKAC.Signataire, "\")
          UWRGRILL.UW_SI:LABEL IN BROWSE MAIN-BRW = "L i m i t /" + LC_Cur4
          LC_LogMsg = "Signature Limits for Checking a/c# " +
                      TRIM(STRING(BANKAC.PIN,">>>>>>>9")) + "-" +
                      STRING(BANKAC.PIN_Seq,"99") + " - " +
                      PERSONS.Firstname + " was Changed.".
   IF LI_NLim > 0 THEN DO:
      DO i = 1 TO LI_NLim:
         ASSIGN LC_Work  = ENTRY(i, BANKAC.Signataire, "\")
                LI_Amt   = DECIMAL(ENTRY(1, LC_Work, ":"))
                LC_List  = ENTRY(2, LC_Work, ":")
                LC_List2 = ENTRY(3, LC_Work, ":") NO-ERROR.
         CREATE UWRGRILL.
         ASSIGN UWRGRILL.UW_Grill = ""
                UWRGRILL.UW_SI    = LI_Amt
                UWRGRILL.UW_ReqList[1] = LC_List
                UWRGRILL.UW_ReqList[2] = LC_List2
                UWRGRILL.UW_ReqList[3] = (IF NUM-ENTRIES(LC_Work,":") > 3 
                                             THEN ENTRY(4, LC_Work, ":")
                                             ELSE "").
      END.
   END.
   RUN lib\GetParam.p ("_SYSTEM.INI", "CHECK-SIGN-LEVELS", OUTPUT LC_CheckSignLevels).

   RUN enable_UI.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddLimit Main-Dlg 
PROCEDURE AddLimit :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   ASSIGN LI_Amt = 0.
   RUN util\InpDec.w ("Limit in " + LC_Cur4,
                      "Adding a New Check Signature Limit",
                      ">>>,>>>,>>>,>>9",
                      "Enter a Non-Zero Limit",
                      INPUT-OUTPUT LI_Amt).
   IF LI_Amt = 0 THEN RETURN "ERROR".

   FIND UWRGRILL WHERE UWRGRILL.UW_Grill = ""
                   AND UWRGRILL.UW_SI = LI_Amt NO-LOCK NO-ERROR.
   IF AVAILABLE UWRGRILL THEN DO:
      MESSAGE "Signature Limit Already Exists!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   CREATE UWRGRILL.
   ASSIGN UWRGRILL.UW_Grill = ""
          UWRGRILL.UW_SI    = LI_Amt
          UWRGRILL.UW_ReqList[1] = ""
          UWRGRILL.UW_ReqList[2] = ""
          UWRGRILL.UW_ReqList[3] = ""     /* Minimum Req. Level */
          MAIN-REC = RECID(UWRGRILL)
          LI_Update = 1.
   DISPLAY LI_Update.
   OPEN QUERY MAIN-BRW FOR EACH UWRGRILL NO-LOCK.
   REPOSITION MAIN-BRW TO RECID MAIN-REC.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   RETURN "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DelLimit Main-Dlg 
PROCEDURE DelLimit :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   FIND UWRGRILL WHERE RECID(UWRGRILL) = MAIN-REC EXCLUSIVE-LOCK NO-ERROR.
   IF NOT AVAILABLE UWRGRILL THEN DO:
      MESSAGE "Signature Limit Not Found!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   DELETE UWRGRILL.
   OPEN QUERY MAIN-BRW FOR EACH UWRGRILL NO-LOCK.
   GET FIRST MAIN-BRW.   
   IF AVAILABLE UWRGRILL THEN DO:
      ASSIGN MAIN-REC = RECID(UWRGRILL).
      REPOSITION MAIN-BRW TO RECID MAIN-REC.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   RETURN "".
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg _DEFAULT-DISABLE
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
  HIDE FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditList Main-Dlg 
PROCEDURE EditList :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   FIND UWRGRILL WHERE RECID(UWRGRILL) = MAIN-REC EXCLUSIVE-LOCK NO-ERROR.
   IF NOT AVAILABLE UWRGRILL THEN DO:
      MESSAGE "Signature Limit Not Found!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LI_Amt  = UWRGRILL.UW_SI
          LC_List = UWRGRILL.UW_ReqList[LI_Update].
   RUN help\DUserSel.w (False, INPUT-OUTPUT LC_List).
   IF LC_List = "" THEN DO:
      IF LI_Update = 1 THEN
         LC_Work = LC_List + UWRGRILL.UW_ReqList[2].
      ELSE
         LC_Work = LC_List + UWRGRILL.UW_ReqList[1].
      IF LC_Work = "" THEN
         MESSAGE "Both List are Empty!" SKIP(1)
                 "Limit will be Deleted on Exit."
            VIEW-AS ALERT-BOX WARNING.
   END.
   IF INDEX(LC_List, "*") > 0 OR
      INDEX(LC_LIST, "!") > 0 THEN DO:
      MESSAGE "You may not Specify Wild Card (*) or" SKIP
              "Negation (!) Operators, Just User Name(s) only"
         VIEW-AS ALERT-BOX ERROR.
      FIND UWRGRILL WHERE RECID(UWRGRILL) = MAIN-REC NO-LOCK NO-ERROR.
      RETURN "".
   END.
   IF LI_Update = 2 AND LC_List <> "" AND
      NUM-ENTRIES(LC_List) < 2 THEN DO:
      MESSAGE "For Joint Signatures, you need at least 2 Persons!" SKIP
         VIEW-AS ALERT-BOX ERROR.
      FIND UWRGRILL WHERE RECID(UWRGRILL) = MAIN-REC NO-LOCK NO-ERROR.
      RETURN "".
   END.
   IF LI_Update = 2 AND LC_List = "" then
      ASSIGN UWRGRILL.UW_ReqList[3] = "".
   ASSIGN UWRGRILL.UW_ReqList[LI_Update] = LC_List.
   FIND UWRGRILL WHERE RECID(UWRGRILL) = MAIN-REC NO-LOCK NO-ERROR.
   LL_Work = MAIN-BRW:REFRESH().
   REPOSITION MAIN-BRW TO RECID MAIN-REC.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   RETURN "".
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg _DEFAULT-ENABLE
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
  DISPLAY LI_Update LC_SList1 LC_SList2 LC_CurDesc 
      WITH FRAME Main-Dlg.
  IF AVAILABLE ACCOUNTS THEN 
    DISPLAY ACCOUNTS.Acc_Name 
      WITH FRAME Main-Dlg.
  IF AVAILABLE BANKAC THEN 
    DISPLAY BANKAC.PIN BANKAC.PIN_Seq BANKAC.BankAccNo 
      WITH FRAME Main-Dlg.
  IF AVAILABLE PERSONS THEN 
    DISPLAY PERSONS.FirstName 
      WITH FRAME Main-Dlg.
  ENABLE Bn_Add LI_Update MAIN-BRW Btn_OK LC_SList1 Btn_Cancel LC_SList2 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetSignatureLevel Main-Dlg 
PROCEDURE GetSignatureLevel :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR lError AS LOG     NO-UNDO.

DO WITH FRAME Main-Dlg:
   FIND UWRGRILL WHERE RECID(UWRGRILL) = MAIN-REC EXCLUSIVE-LOCK NO-ERROR.
   IF NOT AVAILABLE UWRGRILL THEN DO:
      MESSAGE "Signature Limit Not Found!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LC_Work = UWRGRILL.UW_ReqList[3].
   RUN util\InpChar.w ("Joint Signature Minimum Level Code",
                       "Signature Level...",
                       "X(1)",
                      "Enter the Minimum Required Signature Level in case of a Joint Signature.",
                      INPUT-OUTPUT LC_Work,
                      INPUT-OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      ASSIGN lError = no.
      IF LC_Work = "" THEN DO:
         MESSAGE "Signature Level will Not be Controlled." SKIP(1)
            VIEW-AS ALERT-BOX WARNING.
      END.
      ELSE DO:
         ASSIGN LC_Work = CAPS(LC_Work).
         IF INDEX(LC_CheckSignLevels, LC_Work) = 0 THEN DO:
            MESSAGE "Invalid Level [" LC_Work "] Code!" SKIP(1)
                    "Valid Codes [" LC_CheckSignLevels "]" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            lError = yes.
         END.
      END.
      IF NOT lError THEN DO:
         UWRGRILL.UW_ReqList[3] = LC_Work.
      END.
   END.
   FIND UWRGRILL WHERE RECID(UWRGRILL) = MAIN-REC NO-LOCK NO-ERROR.
   LL_Work = MAIN-BRW:REFRESH().
   REPOSITION MAIN-BRW TO RECID MAIN-REC.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateLists Main-Dlg 
PROCEDURE ValidateLists :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Error AS LOG NO-UNDO.
DO WITH FRAME Main-Dlg:
   ASSIGN LL_Error = no.
   /* Check Joint List with Single List */
   FOR EACH UWRGRILL WHERE UWRGRILL.UW_ReqList[2] <> "" NO-LOCK:
       DO i = 1 TO NUM-ENTRIES(UWRGRILL.UW_ReqList[2]):
          LC_Work = ENTRY(i, UWRGRILL.UW_ReqList[2]).
          IF LOOKUP(LC_Work, UWRGRILL.UW_ReqList[1]) > 0 THEN DO:
             MESSAGE "For Limit: " + TRIM(STRING(UWRGRILL.UW_SI,">>>,>>>,>>>,>>9")) +
                            " " + LC_Cur4 SKIP(1)
                     LC_Work + " may Sign Alone, and is Listed" SKIP
                     "in the Joint Signatures List!"
                VIEW-AS ALERT-BOX ERROR
               TITLE "Signature Discrepancy".
             ASSIGN LL_Error = yes.
          END.
       END.
   END.
   FOR EACH T-LIMITS:
       DELETE T-LIMITS.
   END.
   FOR EACH UWRGRILL NO-LOCK:
       CREATE T-LIMITS.
       ASSIGN T-LIMITS.UW_Grill      = ""
              T-LIMITS.UW_SI         = UWRGRILL.UW_SI
              T-LIMITS.UW_ReqList[1] = UWRGRILL.UW_ReqList[1]
              T-LIMITS.UW_ReqList[2] = UWRGRILL.UW_ReqList[2].
   END.
   /* Check Single List Structure */
   FOR EACH UWRGRILL WHERE UWRGRILL.UW_ReqList[1] <> "" NO-LOCK:
       DO i = 1 TO NUM-ENTRIES(UWRGRILL.UW_ReqList[1]):
          LC_Work = ENTRY(i, UWRGRILL.UW_ReqList[1]).
          FOR EACH T-LIMITS WHERE T-LIMITS.UW_Grill = "" 
                              AND T-LIMITS.UW_SI    > UWRGRILL.UW_SI NO-LOCK:
             IF LOOKUP(LC_Work, T-LIMITS.UW_ReqList[1]) > 0 THEN DO:
                MESSAGE "For Limit: " + TRIM(STRING(UWRGRILL.UW_SI,">>>,>>>,>>>,>>9")) +
                               " " + LC_Cur4 SKIP(1)
                        LC_Work + " may Sign a Higher Limit" SKIP
                        "of " + TRIM(STRING(T-LIMITS.UW_SI,">>>,>>>,>>>,>>9")) + " " + LC_Cur4
                   VIEW-AS ALERT-BOX ERROR
                  TITLE "Signature Conflict".
                ASSIGN LL_Error = yes.
             END.
          END.
       END.
   END.
END.
IF LL_Error THEN
   RETURN "ERROR".
ELSE
   RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


