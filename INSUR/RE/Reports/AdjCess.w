&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\re\reports\AdjCess.w
  Description: Adjust R/I Cessions Creation date

------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEF VAR LC_Class        LIKE RIPATH.Class_Code NO-UNDO.
DEF VAR LI_Path         LIKE RIPATH.Path_Seq   NO-UNDO.
DEF VAR LR_Recid        AS RECID NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CESS-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CESSION POLCOM PERSONS CURRENCY SUBFYL

/* Definitions for BROWSE CESS-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-CESS-BRW ~
CESSION.Product +  "/"  +  TRIM (STRING (CESSION.Policy_No,">>>>>>>9") ) ~
POLCOM.Issued CESSION.Created_on CURRENCY.Cur_Short ~
String(POLCOM.OldSystem,"Old/") CESSION.NetPremium ~
PERSONS.FirstName +  " "  + PERSONS.Father + " "  +  PERSONS.Family 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CESS-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-CESS-BRW
&Scoped-define OPEN-QUERY-CESS-BRW OPEN QUERY CESS-BRW FOR EACH CESSION ~
      WHERE CESSION.Rec_Type = "1" ~
 AND CESSION.Rec_Sign >= "0" ~
 AND CESSION.Rec_Sign <= "3" ~
 AND CESSION.NetPremium <> 0 ~
 AND CESSION.Created_on >= LD_From ~
 AND CESSION.Created_on <= LD_To NO-LOCK, ~
      EACH POLCOM OF CESSION NO-LOCK, ~
      EACH PERSONS OF POLCOM NO-LOCK, ~
      EACH CURRENCY OF CESSION NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CESS-BRW CESSION POLCOM PERSONS CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-CESS-BRW CESSION


/* Definitions for BROWSE SUB-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-SUB-BRW ~
ENTRY ( INTEGER (SUBFYL.Sub_Type) + 1,  "New,Endorsement,,Renewal,,(+) Born Dead),(-) Born Dead") ~
SUBFYL.Issued SUBFYL.Endors_No SUBFYL.Inception SUBFYL.Expiry SUBFYL.FC_Net 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SUB-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-SUB-BRW
&Scoped-define OPEN-QUERY-SUB-BRW OPEN QUERY SUB-BRW FOR EACH SUBFYL ~
      WHERE SUBFYL.Product = POLCOM.Product ~
 AND SUBFYL.Policy_No = POLCOM.Policy_No ~
 AND SUBFYL.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-SUB-BRW SUBFYL
&Scoped-define FIRST-TABLE-IN-QUERY-SUB-BRW SUBFYL


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Bn_Query Bn_Change Btn_OK LD_From CESS-BRW ~
SUB-BRW 
&Scoped-Define DISPLAYED-OBJECTS LD_From 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LD_From 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Change 
     LABEL "Change" 
     SIZE 15 BY 1.14.

DEFINE BUTTON Bn_Query 
     LABEL "Display" 
     SIZE 15 BY 1.14.

DEFINE BUTTON Btn_OK AUTO-GO 
     LABEL "OK" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LD_From AS DATE FORMAT "99/99/9999":U 
     LABEL "Date" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CESS-BRW FOR 
      CESSION, 
      POLCOM, 
      PERSONS, 
      CURRENCY SCROLLING.

DEFINE QUERY SUB-BRW FOR 
      SUBFYL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CESS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CESS-BRW MAIN-FRAME _STRUCTURED
  QUERY CESS-BRW NO-LOCK DISPLAY
      CESSION.Product +  "/"  +  TRIM (STRING (CESSION.Policy_No,">>>>>>>9") ) COLUMN-LABEL "Policy No" FORMAT "X(13)"
      POLCOM.Issued COLUMN-LABEL "  Issue Date" COLUMN-FGCOLOR 4
      CESSION.Created_on COLUMN-LABEL "  Created On" COLUMN-FGCOLOR 4
      CURRENCY.Cur_Short COLUMN-LABEL " C/Y"
      String(POLCOM.OldSystem,"Old/") COLUMN-LABEL "Src" FORMAT "X(3)"
      CESSION.NetPremium COLUMN-LABEL "Cession Net"
      PERSONS.FirstName +  " "  + PERSONS.Father + " "  +  PERSONS.Family COLUMN-LABEL "Policy Holder" FORMAT "X(55)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 126.8 BY 10.71
         BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE BROWSE SUB-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SUB-BRW MAIN-FRAME _STRUCTURED
  QUERY SUB-BRW DISPLAY
      ENTRY ( INTEGER (SUBFYL.Sub_Type) + 1,  "New,Endorsement,,Renewal,,(+) Born Dead),(-) Born Dead") COLUMN-LABEL "Subscription type" FORMAT "X(15)"
            COLUMN-FGCOLOR 1
      SUBFYL.Issued COLUMN-LABEL "  Issue date"
      SUBFYL.Endors_No COLUMN-LABEL "Endors.No" FORMAT ">>>>>>>>"
      SUBFYL.Inception COLUMN-LABEL "   Inception"
      SUBFYL.Expiry COLUMN-LABEL "Expiry Date"
      SUBFYL.FC_Net
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 95.8 BY 4.43
         BGCOLOR 15 FGCOLOR 4 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Bn_Query AT ROW 1.24 COL 57.6
     Bn_Change AT ROW 1.24 COL 74
     Btn_OK AT ROW 1.24 COL 113.6
     LD_From AT ROW 1.29 COL 5.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     CESS-BRW AT ROW 2.57 COL 1.8
     SUB-BRW AT ROW 13.48 COL 1.8
     SPACE(31.79) SKIP(0.13)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Adjust R/I Cession Creation Date"
         DEFAULT-BUTTON Btn_OK.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB CESS-BRW LD_From MAIN-FRAME */
/* BROWSE-TAB SUB-BRW CESS-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN LD_From IN FRAME MAIN-FRAME
   2                                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CESS-BRW
/* Query rebuild information for BROWSE CESS-BRW
     _TblList          = "ims.CESSION,ims.POLCOM OF ims.CESSION,ims.PERSONS OF ims.POLCOM,ims.CURRENCY OF ims.CESSION"
     _Options          = "NO-LOCK"
     _Where[1]         = "CESSION.Rec_Type = ""1""
 AND CESSION.Rec_Sign >= ""0""
 AND CESSION.Rec_Sign <= ""3""
 AND CESSION.NetPremium <> 0
 AND CESSION.Created_on >= LD_From
 AND CESSION.Created_on <= LD_To"
     _FldNameList[1]   > "_<CALC>"
"CESSION.Product +  ""/""  +  TRIM (STRING (CESSION.Policy_No,"">>>>>>>9"") )" "Policy No" "X(13)" ? ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.POLCOM.Issued
"POLCOM.Issued" "  Issue Date" ? "date" ? 4 ? ? ? ? no ?
     _FldNameList[3]   > ims.CESSION.Created_on
"CESSION.Created_on" "  Created On" ? "date" ? 4 ? ? ? ? no ?
     _FldNameList[4]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C/Y" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[5]   > "_<CALC>"
"String(POLCOM.OldSystem,""Old/"")" "Src" "X(3)" ? ? ? ? ? ? ? no ?
     _FldNameList[6]   > ims.CESSION.NetPremium
"CESSION.NetPremium" "Cession Net" ? "decimal" ? ? ? ? ? ? no ?
     _FldNameList[7]   > "_<CALC>"
"PERSONS.FirstName +  "" ""  + PERSONS.Father + "" ""  +  PERSONS.Family" "Policy Holder" "X(55)" ? ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE CESS-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SUB-BRW
/* Query rebuild information for BROWSE SUB-BRW
     _TblList          = "ims.SUBFYL"
     _Where[1]         = "SUBFYL.Product = POLCOM.Product
 AND SUBFYL.Policy_No = POLCOM.Policy_No
 AND SUBFYL.Pol_SerNo = POLCOM.Pol_SerNo"
     _FldNameList[1]   > "_<CALC>"
"ENTRY ( INTEGER (SUBFYL.Sub_Type) + 1,  ""New,Endorsement,,Renewal,,(+) Born Dead),(-) Born Dead"")" "Subscription type" "X(15)" ? ? 1 ? ? ? ? no ?
     _FldNameList[2]   > ims.SUBFYL.Issued
"Issued" "  Issue date" ? "date" ? ? ? ? ? ? no ?
     _FldNameList[3]   > ims.SUBFYL.Endors_No
"Endors_No" "Endors.No" ">>>>>>>>" "integer" ? ? ? ? ? ? no ?
     _FldNameList[4]   > ims.SUBFYL.Inception
"Inception" "   Inception" ? "date" ? ? ? ? ? ? no ?
     _FldNameList[5]   > ims.SUBFYL.Expiry
"Expiry" "Expiry Date" ? "date" ? ? ? ? ? ? no ?
     _FldNameList[6]   = ims.SUBFYL.FC_Net
     _Query            is NOT OPENED
*/  /* BROWSE SUB-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Adjust R/I Cession Creation Date */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Change
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Change MAIN-FRAME
ON CHOOSE OF Bn_Change IN FRAME MAIN-FRAME /* Change */
DO:
   FIND CESSION WHERE RECID(CESSION) = LR_Recid EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   ASSIGN CESSION.Created_On = POLCOM.Issued.
   FIND CESSION WHERE RECID(CESSION) = LR_Recid NO-LOCK NO-ERROR.
   CESS-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Query
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Query MAIN-FRAME
ON CHOOSE OF Bn_Query IN FRAME MAIN-FRAME /* Display */
DO:
   ASSIGN {&LIST-2} NO-ERROR.
   
   IF ERROR-STATUS:ERROR OR
      LD_From = ? THEN DO:
      MESSAGE "Invalid Data, Correct and Retry." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
   Run OpenQuery.
   APPLY "ENTRY" TO CESS-BRW.
   APPLY "VALUE-CHANGED" TO CESS-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CESS-BRW
&Scoped-define SELF-NAME CESS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESS-BRW MAIN-FRAME
ON VALUE-CHANGED OF CESS-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CESSION THEN DO:
      ASSIGN LR_Recid = RECID(CESSION).
      OPEN QUERY SUB-BRW
           FOR EACH SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                             AND SUBFYL.Policy_No = POLCOM.Policy_No
                             AND SUBFYL.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY SUB-BRW
           FOR EACH SUBFYL WHERE SUBFYL.Product = ?
                             AND SUBFYL.Policy_No = ?
                             AND SUBFYL.Pol_SerNo = ? NO-LOCK.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
   ASSIGN LD_From = DATE(2,1,1999).
   RUN enable_UI.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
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
  DISPLAY LD_From 
      WITH FRAME MAIN-FRAME.
  ENABLE Bn_Query Bn_Change Btn_OK LD_From CESS-BRW SUB-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY CESS-BRW
        FOR EACH CESSION WHERE CESSION.Rec_Type = "1"
                           AND CESSION.Rec_Sign >= "0"
                           AND CESSION.Rec_Sign <= "3"
                           AND CESSION.NetPremium <> 0
                           AND CESSION.Created_on < LD_From NO-LOCK,
           EACH POLCOM WHERE POLCOM.Pol_SerNo = CESSION.Pol_SerNo 
                         AND NOT POLCOM.OldSystem NO-LOCK,
           EACH PERSONS OF POLCOM NO-LOCK,
           EACH CURRENCY OF CESSION NO-LOCK.
   DISPLAY CESS-BRW WITH FRAME MAIN-FRAME.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


