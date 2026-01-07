&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-DOCPRINT FOR DOCPRINT.
DEFINE SHARED TEMP-TABLE T-DOCPRINT NO-UNDO LIKE DOCPRINT.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\reports\ConfPrn.w
  Description: Confirm Pending Printing Sessions
------------------------------------------------------------------------*/
/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\process.i}

/* ***************************  Definitions  ************************** */
/* Parameters Definitions ---                                           */
DEF INPUT PARAMETER PC_Document  AS CHAR NO-UNDO.

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work             AS  CHAR        NO-UNDO.
DEF VAR LI_Work             AS  INT         NO-UNDO.
DEF VAR LL_Work             AS  LOG         NO-UNDO.
DEF VAR LD_Date             AS  DATE        NO-UNDO.

DEF VAR LC_Prefix           AS  CHAR        NO-UNDO.
DEF VAR LC_Begins           AS  CHAR        NO-UNDO.
DEF VAR LL_Saved            AS  LOG         NO-UNDO.
DEF VAR LI_Printed          AS  INT         NO-UNDO.
DEF VAR LI_NotPrinted       AS  INT         NO-UNDO.
DEF VAR LC_Session          AS  CHAR        NO-UNDO.
DEF VAR LC_DocType          AS  CHAR        NO-UNDO.
DEF VAR LC_UpToDocType      AS  CHAR        NO-UNDO.
DEF VAR LI_PolSerNo         AS  INT         NO-UNDO.
DEF VAR LI_SubSerNo         AS  INT         NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME PRINT-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-DOCPRINT POLCOM SUBFYL CURRENCY

/* Definitions for BROWSE PRINT-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-PRINT-BRW T-DOCPRINT.Product + "/" + Trim(String(POLCOM.Policy_No,">>>>>>>9") ) (IF SUBFYL.Sub_SerNo = 0 THEN POLCOM.Endors_No ELSE SUBFYL.Endors_No) POLCOM.PolicyName (IF SUBFYL.Sub_SerNo = 0 THEN POLCOM.Issued ELSE SUBFYL.Issued) CURRENCY.Cur_Short + " " + Trim(String(SUBFYL.FC_Total, "->>>,>>>,>>>,>>9.99<")) T-DOCPRINT.PrintedOn T-DOCPRINT.IsPrinted   
&Scoped-define ENABLED-FIELDS-IN-QUERY-PRINT-BRW   
&Scoped-define SELF-NAME PRINT-BRW
&Scoped-define QUERY-STRING-PRINT-BRW FOR EACH T-DOCPRINT NO-LOCK, ~
             EACH POLCOM OF T-DOCPRINT NO-LOCK, ~
             EACH SUBFYL OF T-DOCPRINT NO-LOCK, ~
             EACH CURRENCY OF POLCOM NO-LOCK         BY T-DOCPRINT.DocType         BY T-DOCPRINT.WordDoc
&Scoped-define OPEN-QUERY-PRINT-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-DOCPRINT NO-LOCK, ~
             EACH POLCOM OF T-DOCPRINT NO-LOCK, ~
             EACH SUBFYL OF T-DOCPRINT NO-LOCK, ~
             EACH CURRENCY OF POLCOM NO-LOCK         BY T-DOCPRINT.DocType         BY T-DOCPRINT.WordDoc.
&Scoped-define TABLES-IN-QUERY-PRINT-BRW T-DOCPRINT POLCOM SUBFYL CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-PRINT-BRW T-DOCPRINT
&Scoped-define SECOND-TABLE-IN-QUERY-PRINT-BRW POLCOM
&Scoped-define THIRD-TABLE-IN-QUERY-PRINT-BRW SUBFYL
&Scoped-define FOURTH-TABLE-IN-QUERY-PRINT-BRW CURRENCY


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-PRINT-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Save Btn_Close LL_UpTo LL_ViewAll ~
PRINT-BRW 
&Scoped-Define DISPLAYED-OBJECTS LC_DocumentName LC_Upto LL_UpTo LC_Station ~
LC_DocDesc LL_ViewAll 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_AllNotPrinted 
     LABEL "ALL NOT Printed" 
     SIZE 19.6 BY 1.14 TOOLTIP "ALL Documents were NOT Printed".

DEFINE BUTTON Bn_AllPrinted 
     LABEL "ALL were PRINTED" 
     SIZE 21.4 BY 1.14.

DEFINE BUTTON Bn_SelNotPrinted 
     LABEL "Not Printed" 
     SIZE 14 BY 1.14.

DEFINE BUTTON Bn_SelPrinted 
     LABEL "Printed" 
     SIZE 14 BY 1.14.

DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24 TOOLTIP "Close"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save" 
     SIZE 5.6 BY 1.24 TOOLTIP "Save and Exit"
     BGCOLOR 8 .

DEFINE VARIABLE LC_DocDesc AS CHARACTER FORMAT "X(256)":U 
     LABEL "Document" 
     VIEW-AS FILL-IN 
     SIZE 84 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_DocumentName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Pending Printing Session for Document" 
     VIEW-AS FILL-IN 
     SIZE 71.2 BY 1.1
     BGCOLOR 1 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Station AS CHARACTER FORMAT "99":U 
     VIEW-AS FILL-IN 
     SIZE 4.8 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Upto AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 32.2 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LL_UpTo AS LOGICAL INITIAL no 
     LABEL "Up to Record:" 
     VIEW-AS TOGGLE-BOX
     SIZE 17.2 BY .81
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LL_ViewAll AS LOGICAL INITIAL no 
     LABEL "View those Printed from Station:" 
     VIEW-AS TOGGLE-BOX
     SIZE 33.6 BY .81 TOOLTIP "Select Station no."
     FGCOLOR 0 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY PRINT-BRW FOR 
      T-DOCPRINT, 
      POLCOM, 
      SUBFYL, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE PRINT-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PRINT-BRW MAIN-FRAME _FREEFORM
  QUERY PRINT-BRW NO-LOCK DISPLAY
      T-DOCPRINT.Product +  "/"  +  Trim(String(POLCOM.Policy_No,">>>>>>>9") ) COLUMN-LABEL "Policy no" FORMAT "X(13)"
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      (IF SUBFYL.Sub_SerNo = 0 THEN POLCOM.Endors_No ELSE SUBFYL.Endors_No) COLUMN-LABEL "End/Rcpt" FORMAT ">>>>>>>>"
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      POLCOM.PolicyName COLUMN-LABEL "Policy Holder" FORMAT "X(43)"
            COLUMN-FONT 4
      (IF SUBFYL.Sub_SerNo = 0 THEN POLCOM.Issued ELSE SUBFYL.Issued) COLUMN-LABEL "Issue date" FORMAT "99/99/9999"
      CURRENCY.Cur_Short +  " "  + Trim(String(SUBFYL.FC_Total, "->>>,>>>,>>>,>>9.99<")) COLUMN-LABEL "Total Premium" FORMAT "X(24)"
      T-DOCPRINT.PrintedOn COLUMN-FGCOLOR 3 COLUMN-BGCOLOR 15
      T-DOCPRINT.IsPrinted LABEL " Printed? " FORMAT " Printed/" COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 134.2 BY 11.29
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Documents in Pending Printed Session".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Btn_Save AT ROW 1.1 COL 125
     Btn_Close AT ROW 1.1 COL 130.8
     LC_DocumentName AT ROW 1.24 COL 50.6 COLON-ALIGNED
     Bn_SelPrinted AT ROW 2.57 COL 52.6
     Bn_SelNotPrinted AT ROW 2.57 COL 67
     Bn_AllPrinted AT ROW 2.57 COL 81.8
     Bn_AllNotPrinted AT ROW 2.57 COL 104
     LC_Upto AT ROW 2.67 COL 17.8 COLON-ALIGNED NO-LABEL
     LL_UpTo AT ROW 2.76 COL 2.2
     LC_Station AT ROW 4 COL 34.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LC_DocDesc AT ROW 4 COL 50.4 COLON-ALIGNED
     LL_ViewAll AT ROW 4.1 COL 2.2
     PRINT-BRW AT ROW 5.1 COL 2.2
     SPACE(0.59) SKIP(0.12)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Confirming Pending Printing Sessions...".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-DOCPRINT B "?" ? ims DOCPRINT
      TABLE: T-DOCPRINT T "SHARED" NO-UNDO ims DOCPRINT
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB PRINT-BRW LL_ViewAll MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_AllNotPrinted IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_AllPrinted IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_SelNotPrinted IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_SelPrinted IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_DocDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_DocumentName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Station IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Upto IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PRINT-BRW
/* Query rebuild information for BROWSE PRINT-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-DOCPRINT NO-LOCK,
      EACH POLCOM OF T-DOCPRINT NO-LOCK,
      EACH SUBFYL OF T-DOCPRINT NO-LOCK,
      EACH CURRENCY OF POLCOM NO-LOCK
        BY T-DOCPRINT.DocType
        BY T-DOCPRINT.WordDoc.
     _END_FREEFORM
     _Options          = "NO-LOCK"
     _Query            is OPENED
*/  /* BROWSE PRINT-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Confirming Pending Printing Sessions... */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_AllNotPrinted
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_AllNotPrinted MAIN-FRAME
ON CHOOSE OF Bn_AllNotPrinted IN FRAME MAIN-FRAME /* ALL NOT Printed */
DO:
   FOR EACH T-DOCPRINT:
       T-DOCPRINT.IsPrinted = no.
   END.
   PRINT-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_AllPrinted
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_AllPrinted MAIN-FRAME
ON CHOOSE OF Bn_AllPrinted IN FRAME MAIN-FRAME /* ALL were PRINTED */
DO:
   FOR EACH T-DOCPRINT:
       T-DOCPRINT.IsPrinted = yes.
   END.
   PRINT-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SelNotPrinted
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SelNotPrinted MAIN-FRAME
ON CHOOSE OF Bn_SelNotPrinted IN FRAME MAIN-FRAME /* Not Printed */
DO:
   FIND CURRENT T-DOCPRINT EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-DOCPRINT THEN DO:
      T-DOCPRINT.IsPrinted = no.
      FIND CURRENT T-DOCPRINT NO-LOCK NO-ERROR.
      PRINT-BRW:REFRESH().
      APPLY "ENTRY" TO PRINT-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SelPrinted
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SelPrinted MAIN-FRAME
ON CHOOSE OF Bn_SelPrinted IN FRAME MAIN-FRAME /* Printed */
DO:
   IF NOT LL_UpTo THEN DO:
      FIND CURRENT T-DOCPRINT EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE T-DOCPRINT THEN DO:
         T-DOCPRINT.IsPrinted = yes.
         FIND CURRENT T-DOCPRINT NO-LOCK NO-ERROR.
      END.
   END.
   ELSE DO:
      FOR EACH T-DOCPRINT:
          T-DOCPRINT.IsPrinted = yes.
          IF T-DOCPRINT.DocType   = LC_UpToDocType AND
             T-DOCPRINT.Pol_SerNo = LI_PolSerNo AND
             T-DOCPRINT.Sub_SerNo = LI_SubSerNo THEN LEAVE.
      END.
   END.
   PRINT-BRW:REFRESH().
   APPLY "ENTRY" TO PRINT-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Close
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Close MAIN-FRAME
ON CHOOSE OF Btn_Close IN FRAME MAIN-FRAME /* Close */
DO:
/*    MESSAGE LL_Saved GL_Develop  GL_Admin.*/
    IF NOT LL_Saved AND 
      NOT GL_Develop AND
      NOT GL_Admin  THEN DO:
      LL_Work = no.
      
      MESSAGE "               ATTENTION!" SKIP(1)
              "Printing Session will Remain Openned," SKIP
              "because you did not Save your Changes!" SKIP(1)
              "   Would you Still want leave Anyway?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Printing Session was Not Closed!"
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Save MAIN-FRAME
ON CHOOSE OF Btn_Save IN FRAME MAIN-FRAME /* Save */
DO:
   LL_Work = no.
   MESSAGE "Sure you want to Confirm the Pending" SKIP
           "Printing Session as Detailed below?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   RUN ConfirmPrvSession.
   APPLY "CHOOSE" TO Btn_Close.
   RETURN "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Station
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Station MAIN-FRAME
ON HELP OF LC_Station IN FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Station MAIN-FRAME
ON LEAVE OF LC_Station IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Station NO-ERROR.
   IF ERROR-STATUS:ERROR OR
      LC_Station = "00" THEN DO:
      MESSAGE "Enter Station No. as 99 (2 digits)" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   LC_Begins = "S" + LC_Station + LC_DocType.
   RUN ViewAllPending.
   APPLY "ENTRY" TO PRINT-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_UpTo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_UpTo MAIN-FRAME
ON VALUE-CHANGED OF LL_UpTo IN FRAME MAIN-FRAME /* Up to Record: */
DO:
   ASSIGN LL_UpTo.
   IF LL_UpTo THEN DO:
      ASSIGN LC_UpToDocType = T-DOCPRINT.DocType
             LI_PolSerNo    = T-DOCPRINT.Pol_SerNo
             LI_SubSerNo    = T-DOCPRINT.Sub_SerNo
             Bn_SelPrinted:LABEL = "were Printed".
      DISABLE Bn_AllNotPrinted Bn_SelNotPrinted Bn_AllPrinted PRINT-BRW
         WITH FRAME MAIN-FRAME.
      IF GL_Develop OR
         GL_Admin THEN DO:
         DISABLE LL_ViewAll LC_Station WITH FRAME MAIN-FRAME.
      END.
   END.
   ELSE DO:
      ASSIGN LC_UpToDocType = ""
             LI_PolSerNo    = 0
             LI_SubSerNo    = 0
             Bn_SelPrinted:LABEL = "Printed".
      ENABLE  Bn_AllNotPrinted Bn_SelNotPrinted Bn_AllPrinted PRINT-BRW
         WITH FRAME MAIN-FRAME.
      IF GL_Develop OR
         GL_Admin THEN DO:
         ENABLE LL_ViewAll 
                LC_Station WHEN LL_ViewAll WITH FRAME MAIN-FRAME.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ViewAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ViewAll MAIN-FRAME
ON VALUE-CHANGED OF LL_ViewAll IN FRAME MAIN-FRAME /* View those Printed from Station: */
DO:
   ASSIGN LL_ViewAll.
   IF LL_ViewAll THEN DO:
      ENABLE LC_Station WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO LC_Station.
   END.
   ELSE DO:
      LC_Station = GC_Station.
      DISPLAY LC_Station WITH FRAME MAIN-FRAME.
      DISABLE LC_Station WITH FRAME MAIN-FRAME.
      LC_Begins = "S" + LC_Station + LC_DocType.
      FOR EACH T-DOCPRINT:
          IF T-DOCPRINT.DocType BEGINS LC_Begins THEN DO:
             LL_Work = no.
          END.
          ELSE DO:
             DELETE T-DOCPRINT.
          END.
      END.
      OPEN QUERY PRINT-BRW
             FOR EACH T-DOCPRINT NO-LOCK,
             EACH POLCOM OF T-DOCPRINT NO-LOCK,
             EACH SUBFYL OF T-DOCPRINT NO-LOCK,
             EACH CURRENCY OF POLCOM NO-LOCK
               BY T-DOCPRINT.DocType
               BY T-DOCPRINT.WordDoc.
      APPLY "ENTRY" TO PRINT-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PRINT-BRW
&Scoped-define SELF-NAME PRINT-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRINT-BRW MAIN-FRAME
ON DELETE-CHARACTER OF PRINT-BRW IN FRAME MAIN-FRAME
DO:
  IF Bn_SelNotPrinted:SENSITIVE THEN APPLY "CHOOSE" TO Bn_SelNotPrinted.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRINT-BRW MAIN-FRAME
ON ENTRY OF PRINT-BRW IN FRAME MAIN-FRAME
DO:
   /*APPLY "VALUE-CHANGED" TO PRINT-BRW.*/
   {\dqprog\incl\TM-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRINT-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF PRINT-BRW IN FRAME MAIN-FRAME
DO:
   IF Bn_SelPrinted:SENSITIVE THEN APPLY "CHOOSE" TO Bn_SelPrinted.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRINT-BRW MAIN-FRAME
ON RETURN OF PRINT-BRW IN FRAME MAIN-FRAME
DO:
  IF Bn_SelPrinted:SENSITIVE THEN APPLY "CHOOSE" TO Bn_SelPrinted.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRINT-BRW MAIN-FRAME
ON VALUE-CHANGED OF PRINT-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-DOCPRINT THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_Prefix  = SUBSTR(T-DOCPRINT.DocType,1,7)
             LC_Station = SUBSTR(LC_Prefix,2,4)
             LC_Work    = SUBSTR(LC_Prefix,6,2)
             LI_Work    = LOOKUP(LC_Work, "01,02,03,11,ID,12,21,VG")
             LC_DocDesc = ENTRY(LI_Work,"Policy/Amendment/Renewal,Reinsurance Slip,Due From Notice,Policy Cancellation,ID Card(s),R/I Slip Cancellation,Non-Technical Endorsement,Print Vignette")
             Bn_AllPrinted:SENSITIVE = yes
             Bn_AllNotPrinted:SENSITIVE = yes
             Bn_SelNotPrinted:SENSITIVE = T-DOCPRINT.IsPrinted
             Bn_SelPrinted:SENSITIVE = NOT T-DOCPRINT.IsPrinted
             LC_Upto = T-DOCPRINT.Product + "/" + Trim(String(POLCOM.Policy_No,">>>>>>>9")) +
                       (IF SUBFYL.Endors_No = 0 
                           THEN ""
                           ELSE ("/" + TRIM(STRING(SUBFYL.Endors_No,">>>>>>>>")))).
      ENABLE LL_UpTo Btn_Save.
      DISPLAY LC_DocDesc LC_Station LC_Upto.
   END.
   ELSE DO:
      HIDE LC_DocDesc LC_UpTo IN FRAME MAIN-FRAME.
      DISABLE Bn_AllNotPrinted Bn_AllPrinted Bn_SelNotPrinted Bn_SelPrinted Btn_Save LL_UpTo
         WITH FRAME MAIN-FRAME.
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
   RUN SetFrame.
   RUN enable_UI.
   IF GL_Develop OR
      GL_Admin THEN DO:
      DISPLAY LL_ViewAll WITH FRAME MAIN-FRAME.
      ENABLE  LL_ViewAll WITH FRAME MAIN-FRAME.
   END.
   APPLY "ENTRY" TO PRINT-BRW.
   WAIT-FOR CHOOSE OF Btn_Close.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanDocDet MAIN-FRAME 
PROCEDURE CleanDocDet :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH DOCDET WHERE DOCDET.DocType   = T-DOCPRINT.DocType 
                     AND DOCDET.Pol_SerNo = T-DOCPRINT.Pol_SerNo
                     AND DOCDET.Sub_SerNo = T-DOCPRINT.Sub_SerNo:
       DELETE DOCDET.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ConfirmOne MAIN-FRAME 
PROCEDURE ConfirmOne :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER  cPrefix   AS CHAR  NO-UNDO.
DEF INPUT PARAMETER  iPolSerNo AS INT   NO-UNDO.
DEF INPUT PARAMETER  iSubSerNo AS INT   NO-UNDO.
DEF VAR LL_Found     AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FIND DOCPRINT WHERE DOCPRINT.DocType   = cPrefix
                   AND DOCPRINT.Pol_SerNo = iPolSerNo
                   AND DOCPRINT.Sub_SerNo = iSubSerNo
                 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE DOCPRINT THEN DO:
      LI_Work = LI_Work + 1.
      RETURN "ERROR".
   END.
   
   LL_Found = yes.
/*   MESSAGE SUBSTR(DOCPRINT.DocType,6,2) DOCPRINT.Pol_SerNo DOCPRINT.Sub_SerNo.*/
   FIND B-DOCPRINT WHERE B-DOCPRINT.DocType   = SUBSTR(DOCPRINT.DocType,6,2)
                     AND B-DOCPRINT.Pol_SerNo = DOCPRINT.Pol_SerNo
                     AND B-DOCPRINT.Sub_SerNo = DOCPRINT.Sub_SerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-DOCPRINT THEN DO:
      /* MESSAGE "Not Found:" cPrefix SKIP
              iPolSerNo SKIP
              iSubSerNo. */
      ASSIGN DOCPRINT.DocType = SUBSTR(cPrefix,6,2)
             DOCPRINT.WordDoc = ENTRY(1, DOCPRINT.WordHdr, "|")
             LL_Found = no.
   END.
   IF T-DOCPRINT.IsPrinted THEN DO:
      IF DOCPRINT.IsPrinted = no THEN DO:
         ASSIGN DOCPRINT.IsPrinted = yes
                DOCPRINT.PrintedBy = INTEGER(ENTRY(2, DOCPRINT.WordHdr, "|"))
                DOCPRINT.PrintedOn = DATE(ENTRY(3, DOCPRINT.WordHdr, "|"))
                DOCPRINT.ReprintBy = 0
                DOCPRINT.ReprintOn = ?
                DOCPRINT.Reprints  = 0.
      END.
      ELSE DO:
         ASSIGN DOCPRINT.ReprintBy = INTEGER(ENTRY(2, DOCPRINT.WordHdr, "|"))
                DOCPRINT.ReprintOn = DATE(ENTRY(3, DOCPRINT.WordHdr, "|"))
                DOCPRINT.Reprints  = DOCPRINT.Reprints + 1.
      END.
      LI_Printed = LI_Printed + 1.
   END.
   ELSE DO:
      LI_NotPrinted = LI_NotPrinted + 1.
   END.
   RUN CleanDocDet.
   IF LL_Found THEN DO:
      DELETE DOCPRINT.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ConfirmPrvSession MAIN-FRAME 
PROCEDURE ConfirmPrvSession :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Work = 0
          LI_Printed = 0
          LI_NotPrinted = 0
          LC_DocDesc:LABEL = "Saving"
          LC_DocDesc = ""
          LC_Station:VISIBLE = no.
   FOR EACH T-DOCPRINT /* WHERE T-DOCPRINT.IsPrinted = yes */ NO-LOCK:
       RUN ConfirmOne (T-DOCPRINT.DocType, T-DOCPRINT.Pol_SerNo, T-DOCPRINT.Sub_SerNo).
       ASSIGN LC_DocDesc = (IF LENGTH(LC_DocDesc) >= 70 THEN ">" ELSE LC_DocDesc + ">").
       DISPLAY LC_DocDesc WITH FRAME MAIN-FRAME.
   END.
   ASSIGN LL_Saved = yes
          LC_Work  = "Documents Printing Session: " + LC_Session + " was Confirmed with " +
                     " #Printed: "       + TRIM(STRING(LI_Printed)) + 
                     " and #Not Printed: " + TRIM(STRING(LI_NotPrinted)).
   MESSAGE LC_WORK.
   RUN DBSysLog IN DQ-LIB1 ("U/W", "Printing", 0, LC_Work).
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
  DISPLAY LC_DocumentName LC_Upto LL_UpTo LC_Station LC_DocDesc LL_ViewAll 
      WITH FRAME MAIN-FRAME.
  ENABLE Btn_Save Btn_Close LL_UpTo LL_ViewAll PRINT-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
FOR EACH T-DOCPRINT:
    ASSIGN T-DOCPRINT.IsPrinted = no
           LC_DocType = SUBSTR(T-DOCPRINT.DocType,6,2). /* Document Type */
END.
ASSIGN LL_Saved = no
       LC_Station = GC_Station
       LC_DocumentName = PC_Document.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ViewAllPending MAIN-FRAME 
PROCEDURE ViewAllPending :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT CAN-FIND (FIRST DOCPRINT WHERE DOCPRINT.DocType BEGINS LC_Begins NO-LOCK)
      THEN DO:
      MESSAGE "No Pending Session exists for:" SKIP(1)
              "Station:" LC_Station "and" SKIP
              "Document type:" LC_DocumentName SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
   END.
   CLOSE QUERY PRINT-BRW.
   FOR EACH T-DOCPRINT:
       DELETE T-DOCPRINT.
   END.
   FOR EACH DOCPRINT WHERE DOCPRINT.DocType BEGINS LC_Begins NO-LOCK:
       CREATE T-DOCPRINT.
       BUFFER-COPY   DOCPRINT
                TO T-DOCPRINT.
   END.
   OPEN QUERY PRINT-BRW
          FOR EACH T-DOCPRINT NO-LOCK,
          EACH POLCOM OF T-DOCPRINT NO-LOCK,
          EACH SUBFYL OF T-DOCPRINT NO-LOCK,
          EACH CURRENCY OF POLCOM NO-LOCK
            BY T-DOCPRINT.DocType
            BY T-DOCPRINT.WordDoc.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

