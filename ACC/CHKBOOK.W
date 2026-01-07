&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: acc\ChkBook.w
Description: Creat a New Check Book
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
DEF INPUT  PARAMETER PL_ParallelRUN AS LOG NO-UNDO.
DEF OUTPUT PARAMETER PL_Cancel      AS LOG NO-UNDO.
&ELSE
{incl\UIBisRUN.i}
FIND BANKAC WHERE BANKAC.PIN = 910020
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

DEF VAR LC_Work AS CHAR         NO-UNDO.
DEF VAR i       AS INT          NO-UNDO.
DEF VAR LL_Work AS LOG          NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES BANKAC PERSONS ACCOUNTS

/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define FIELDS-IN-QUERY-Main-Dlg BANKAC.PIN BANKAC.PIN_Seq ~
PERSONS.FirstName ACCOUNTS.Acc_Name BANKAC.CheckBooks BANKAC.NbrChecks ~
BANKAC.CheckNo 
&Scoped-define ENABLED-FIELDS-IN-QUERY-Main-Dlg BANKAC.CheckBooks 
&Scoped-define ENABLED-TABLES-IN-QUERY-Main-Dlg BANKAC
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-Main-Dlg BANKAC
&Scoped-define OPEN-QUERY-Main-Dlg OPEN QUERY Main-Dlg FOR EACH BANKAC SHARE-LOCK, ~
      EACH PERSONS OF BANKAC SHARE-LOCK, ~
      EACH ACCOUNTS OF BANKAC SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-Main-Dlg BANKAC PERSONS ACCOUNTS
&Scoped-define FIRST-TABLE-IN-QUERY-Main-Dlg BANKAC


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS BANKAC.CheckBooks 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES BANKAC
&Scoped-define FIRST-ENABLED-TABLE BANKAC
&Scoped-Define ENABLED-OBJECTS LI_FirstCheckNo LI_NbrChecks Btn_OK ~
Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS BANKAC.PIN BANKAC.PIN_Seq PERSONS.FirstName ~
ACCOUNTS.Acc_Name BANKAC.CheckBooks BANKAC.NbrChecks BANKAC.CheckNo 
&Scoped-Define DISPLAYED-OBJECTS LC_CurDesc LI_FromCheck LI_FirstCheckNo ~
LI_NbrChecks LI_LastCheckNo 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LI_FromCheck 
&Scoped-define List-2 LI_FirstCheckNo LI_NbrChecks LI_LastCheckNo 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 14 BY 1.14 TOOLTIP "Cancel"
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "OK":L 
     SIZE 14 BY 1.14 TOOLTIP "Save Transaction"
     BGCOLOR 8 .

DEFINE VARIABLE LC_CurDesc AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/Y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 44.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_CheckNo AS DECIMAL FORMAT ">>>,>>>,>>9":U INITIAL 0 
     LABEL "Checking Check No" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_FirstCheckNo AS INTEGER FORMAT ">>>,>>>,>>>":U INITIAL 0 
     LABEL "&New Checks Box" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_FromCheck AS INTEGER FORMAT ">>>,>>>,>>>":U INITIAL 0 
     LABEL "Previous" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_LastCheckNo AS INTEGER FORMAT ">>>,>>>,>>>":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15 BY 1.05
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LI_NbrChecks AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 11 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 101 BY 2.67.

DEFINE RECTANGLE RECT-24
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 79 BY 4.48.

DEFINE RECTANGLE RECT-25
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 79 BY 1.05.

DEFINE RECTANGLE RECT-26
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 79 BY 2.76.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Main-Dlg FOR 
      BANKAC, 
      PERSONS, 
      ACCOUNTS SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     BANKAC.PIN AT ROW 1.48 COL 12 COLON-ALIGNED
          LABEL "Bank A/c"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     BANKAC.PIN_Seq AT ROW 1.48 COL 25.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     PERSONS.FirstName AT ROW 1.48 COL 32.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 67.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     ACCOUNTS.Acc_Name AT ROW 2.57 COL 25.8 COLON-ALIGNED
          LABEL "A/c Description"
          VIEW-AS FILL-IN NATIVE 
          SIZE 74.2 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     BANKAC.CheckBooks AT ROW 4.38 COL 32 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Manual", "1":U,
"Pre-Numbered", "2":U
          SIZE 18.2 BY 2
          FGCOLOR 4 FONT 4
     LC_CurDesc AT ROW 4.38 COL 55.2 COLON-ALIGNED
     LI_FromCheck AT ROW 8.71 COL 31.4 COLON-ALIGNED
     BANKAC.NbrChecks AT ROW 8.71 COL 52.8 COLON-ALIGNED NO-LABEL FORMAT ">>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     BANKAC.CheckNo AT ROW 8.71 COL 70.4 COLON-ALIGNED NO-LABEL FORMAT ">>>,>>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 15 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LI_FirstCheckNo AT ROW 10.43 COL 31.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_NbrChecks AT ROW 10.43 COL 52.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LI_LastCheckNo AT ROW 10.43 COL 70.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LI_CheckNo AT ROW 12.14 COL 44 COLON-ALIGNED
     Btn_OK AT ROW 13.57 COL 32.2
     Btn_Cancel AT ROW 13.57 COL 60.6
     RECT-1 AT ROW 1.24 COL 2.4
     "Checks Printing:" VIEW-AS TEXT
          SIZE 18.2 BY .95 AT ROW 4.38 COL 13
     RECT-24 AT ROW 7.43 COL 12.4
     RECT-26 AT ROW 7.43 COL 12.4
     RECT-25 AT ROW 7.43 COL 12.4
     "First Check No." VIEW-AS TEXT
          SIZE 17 BY .71 AT ROW 7.62 COL 33.4
     "#Checks" VIEW-AS TEXT
          SIZE 10 BY .71 AT ROW 7.62 COL 54.8
     "Last Check No." VIEW-AS TEXT
          SIZE 17.4 BY .71 AT ROW 7.62 COL 72.4
     SPACE(13.99) SKIP(6.76)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Creating a New Check Book":L.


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
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN ACCOUNTS.Acc_Name IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN BANKAC.CheckNo IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN PERSONS.FirstName IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CurDesc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_CheckNo IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_CheckNo:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LI_FirstCheckNo IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_FromCheck IN FRAME Main-Dlg
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_LastCheckNo IN FRAME Main-Dlg
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LI_NbrChecks IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR FILL-IN BANKAC.NbrChecks IN FRAME Main-Dlg
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN BANKAC.PIN IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN BANKAC.PIN_Seq IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-24 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-25 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-26 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _TblList          = "ims.BANKAC,ims.PERSONS OF ims.BANKAC,ims.ACCOUNTS OF ims.BANKAC"
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Creating a New Check Book */
DO:
   APPLY "CHOOSE" TO Btn_Cancel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Creating a New Check Book */
DO:
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PL_Cancel.
  &ENDIF
   RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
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
ON CHOOSE OF Btn_OK IN FRAME Main-Dlg /* OK */
DO:
   ASSIGN {&LIST-2}.
   RUN SetLastNo.

   IF LI_FirstCheckNo = 0 THEN DO:
      MESSAGE "Invalid First Check No."
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LI_FirstCheckNo.
      RETURN NO-APPLY.
   END.
   IF LI_NbrChecks < 10 THEN DO:
      MESSAGE "Invalid Nbr of Checks!" SKIP(1)
              "Minimum Value is 10 Checks"
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LI_NbrChecks.
      RETURN NO-APPLY.
   END.

   IF BANKAC.CheckBooks = "2" THEN DO:
      IF LI_FirstCheckNo <= BANKAC.CheckNo AND
         NOT PL_ParallelRun THEN DO:
         MESSAGE "For Pre-numbered Checks, the Check Nos"
                 "may not Decrease in Sequence!"
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO LI_FirstCheckNo.
         RETURN NO-APPLY.
      END.
   END.
   ELSE DO:
      ASSIGN LL_Work = SESSION:SET-WAIT-STATE("General").
      DO i = LI_FirstCheckNo TO LI_LastCheckNo:
         FIND OGCHK WHERE OGCHK.PIN     = BANKAC.PIN
                      AND OGCHK.PIN_Seq = BANKAC.PIN_Seq
                      AND OGCHK.CheckNo = i NO-LOCK NO-ERROR.
         ASSIGN LI_CheckNo = i.
         DISPLAY LI_CheckNo
            WITH FRAME Main-Dlg.
         IF AVAILABLE OGCHK THEN DO:
            MESSAGE "System has Found Check No. " + 
                       TRIM(STRING(OGCHK.CheckNo, ">>>,>>>,>>9")) SKIP(1)
                    "with a Status of [" + 
                      ENTRY(INTEGER(OGCHK.RecType), "Pending,Issued,Cancelled,Void") +
                      "]" SKIP(1)
                    "Please Check your Entries, and Retry."
               VIEW-AS ALERT-BOX ERROR.
            APPLY "ENTRY" TO LI_FirstCheckNo.
            RETURN NO-APPLY.            
         END.
      END.
      ASSIGN LL_Work = SESSION:SET-WAIT-STATE("").
   END.

   ASSIGN BANKAC.CheckNo   = LI_FirstCheckNo
          BANKAC.NbrChecks = LI_NbrChecks
          BANKAC.NbrUsed   = 0
          PL_Cancel        = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BANKAC.CheckBooks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKAC.CheckBooks Main-Dlg
ON VALUE-CHANGED OF BANKAC.CheckBooks IN FRAME Main-Dlg /* Check Book */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_FirstCheckNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_FirstCheckNo Main-Dlg
ON LEAVE OF LI_FirstCheckNo IN FRAME Main-Dlg /* New Checks Box */
DO:
   ASSIGN {&LIST-2}.
   RUN SetLastNo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_NbrChecks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_NbrChecks Main-Dlg
ON LEAVE OF LI_NbrChecks IN FRAME Main-Dlg
DO:
   ASSIGN {&LIST-2}.
   RUN SetLastNo.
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
          PL_Cancel             = yes
          FRAME Main-Dlg:TITLE  = (IF BANKAC.CheckBooks = "1" 
                                      THEN "Creating a New Checkbook"
                                      ELSE "Creating a New Checks Box")
          LI_FirstCheckNo:LABEL = (IF BANKAC.CheckBooks = "1" 
                                      THEN "&New Checkbook"
                                      ELSE "&New Checks Box")
          LL_Work = BANKAC.CheckBooks:MOVE-AFTER-TAB(Btn_Cancel:handle).

   RUN enable_UI.

   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  DISPLAY LC_CurDesc LI_FromCheck LI_FirstCheckNo LI_NbrChecks LI_LastCheckNo 
      WITH FRAME Main-Dlg.
  IF AVAILABLE ACCOUNTS THEN 
    DISPLAY ACCOUNTS.Acc_Name 
      WITH FRAME Main-Dlg.
  IF AVAILABLE BANKAC THEN 
    DISPLAY BANKAC.PIN BANKAC.PIN_Seq BANKAC.CheckBooks BANKAC.NbrChecks 
          BANKAC.CheckNo 
      WITH FRAME Main-Dlg.
  IF AVAILABLE PERSONS THEN 
    DISPLAY PERSONS.FirstName 
      WITH FRAME Main-Dlg.
  ENABLE BANKAC.CheckBooks LI_FirstCheckNo LI_NbrChecks Btn_OK Btn_Cancel 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetLastNo Main-Dlg 
PROCEDURE SetLastNo :
/* -----------------------------------------------------------
  Purpose: 
-------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   IF LI_FirstCheckNo > 0 AND
      LI_NbrChecks > 0 THEN 
      ASSIGN LI_LastCheckNo = LI_FirstCheckNo + LI_NbrChecks - 1.
   ELSE
      ASSIGN LI_LastCheckNo = 0.
   DISPLAY LI_LastCheckNo.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


