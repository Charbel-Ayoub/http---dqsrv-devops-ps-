&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\re\RIRenewals.w
  Description: Extract R/I Cessions to Renew
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE-NAME      ...

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&ELSE
{incl\UIBisRUN.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LL_Stopped  AS LOG  NO-UNDO.
DEF VAR LL_Running  AS LOG  NO-UNDO.

DEF VAR LC_CCDesc   AS CHAR NO-UNDO.
DEF VAR LC_CCShort  AS CHAR NO-UNDO.
DEF VAR LC_CCCur    AS CHAR NO-UNDO.
DEF VAR LD_CYRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CCRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CurRate  AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LI_CCDec    AS INT  NO-UNDO.

DEF STREAM R-STREAM.

/* DEFINE TEMP-TABLES */
DEF TEMP-TABLE T-Policies NO-UNDO
    FIELD Pol_SerNo LIKE POLCOM.Pol_SerNo
    INDEX T-Policies Pol_SerNo.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-Policies POLCOM

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)) POLCOM.Inception POLCOM.Expiry POLCOM.Next_Premium " " + STRING(POLCOM.NextRIPrem,"99/99/9999")   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW POLCOM.Inception   
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW~
 ~{&FP1}Inception ~{&FP2}Inception ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW POLCOM
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW POLCOM
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-Policies NO-LOCK, ~
              EACH POLCOM WHERE POLCOM.Pol_SerNo = T-Policies.Pol_SerNo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-Policies POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-Policies


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH POLCOM SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME POLCOM


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS dRIDate B_Run MAIN-BRW B_Help B_Done 
&Scoped-Define DISPLAYED-OBJECTS dRIDate cHelp iNbr 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-4 cProduct cMsg1 cMsg2 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "Help" 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Run 
     LABEL "Extract Policies..." 
     SIZE 24 BY 1.14.

DEFINE VARIABLE cHelp AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 84.6 BY 4 NO-BOX 
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cMsg1 AS CHARACTER FORMAT " X(256)":U 
     LABEL "Processing" 
      VIEW-AS TEXT 
     SIZE 70.6 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cMsg2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
      VIEW-AS TEXT 
     SIZE 70.6 BY .62
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE cProduct AS CHARACTER FORMAT " X(256)":U 
     LABEL "Product" 
      VIEW-AS TEXT 
     SIZE 70.6 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE dRIDate AS DATE FORMAT "99/99/9999":U 
     LABEL "Before" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE iNbr AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 10.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 43.8 BY 1.67.

DEFINE RECTANGLE RECT-146
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27.4 BY 1.67.

DEFINE RECTANGLE RECT-147
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 14.2 BY 1.67.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-Policies, 
      POLCOM SCROLLING.

DEFINE QUERY MAIN-FRAME FOR 
      POLCOM SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _FREEFORM
  QUERY MAIN-BRW DISPLAY
      TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No))
          COLUMN-LABEL "Policy no" FORMAT "X(17)"
      POLCOM.Inception COLUMN-LABEL " Inception" FORMAT "99/99/9999"
      POLCOM.Expiry    COLUMN-LABEL " Expiry date" FORMAT "99/99/9999"
      POLCOM.Next_Premium COLUMN-LABEL " Next Premium" FORMAT "99/99/9999"
      "    " + STRING(POLCOM.NextRIPrem,"99/99/9999")  COLUMN-LABEL " Next R/I Cession" FORMAT "X(15)"
                        COLUMN-BGCOLOR 14 COLUMN-FGCOLOR 1
enable
      POLCOM.Inception
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 84.6 BY 7.43
         BGCOLOR 15 FGCOLOR 1 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     dRIDate AT ROW 1.81 COL 11.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     B_Run AT ROW 1.67 COL 43.8
     MAIN-BRW AT ROW 3.29 COL 2 HELP
          "Policies with R/I Cessions to Renew"
     B_Print AT ROW 1.62 COL 68.4
     B_Help AT ROW 1.62 COL 74.4
     B_Done AT ROW 1.62 COL 80.4
     cHelp AT ROW 12.38 COL 2 NO-LABEL
     iNbr AT ROW 1.81 COL 29 COLON-ALIGNED NO-LABEL
     cProduct AT ROW 10.91 COL 14 COLON-ALIGNED
     cMsg1 AT ROW 10.91 COL 14 COLON-ALIGNED
     POLCOM.PolicyName AT ROW 11.62 COL 14 COLON-ALIGNED
          LABEL "Policy Holder" FORMAT " X(90)"
           VIEW-AS TEXT 
          SIZE 70.6 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     cMsg2 AT ROW 11.62 COL 14 COLON-ALIGNED
     RECT-145 AT ROW 1.38 COL 42.8
     RECT-146 AT ROW 1.38 COL 2
     RECT-147 AT ROW 1.38 COL 29
     " R/I Cessions to Renew" VIEW-AS TEXT
          SIZE 23.8 BY .62 AT ROW 1.1 COL 3.4
     " #Policies" VIEW-AS TEXT
          SIZE 10.2 BY .62 AT ROW 1.1 COL 30.4
     SPACE(46.99) SKIP(15.03)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Extract Reinsurance Cessions to Renew...".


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
   Custom                                                               */
/* BROWSE-TAB MAIN-BRW B_Run MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "RIRENEWALS-MAIN".

/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR cHelp IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       cHelp:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cMsg1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cMsg1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cMsg2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cMsg2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cProduct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cProduct:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN iNbr IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       POLCOM.PolicyName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-146 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-147 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-Policies NO-LOCK,
       EACH POLCOM WHERE POLCOM.Pol_SerNo = T-Policies.Pol_SerNo NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _TblList          = "ims.POLCOM"
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Extract Reinsurance Cessions to Renew... */
DO:
   RETURN NO-APPLY.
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


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-FRAME
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
   RUN CallHelp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print MAIN-FRAME
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN PrintList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Run
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Run MAIN-FRAME
ON CHOOSE OF B_Run IN FRAME MAIN-FRAME /* Extract Policies... */
DO:
   RUN ExtractPolicies.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dRIDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dRIDate MAIN-FRAME
ON LEAVE OF dRIDate IN FRAME MAIN-FRAME /* Before */
DO:
   ASSIGN dRIDate NO-ERROR.
   IF dRIDate = ? OR ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date - Please Retry!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   /*APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF AVAILABLE POLCOM THEN DO:
     
RUN lib\GetProd.p (POLCOM.Product, no, OUTPUT cProduct).
     ENABLE B_Print WITH FRAME MAIN-FRAME.
     DISPLAY POLCOM.PolicyName cProduct WITH FRAME MAIN-FRAME.
  END.
  ELSE DO:
     DISABLE B_Print WITH FRAME MAIN-FRAME.
     HIDE POLCOM.PolicyName cProduct IN FRAME MAIN-FRAME.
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
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallHelp MAIN-FRAME 
PROCEDURE CallHelp :
DO WITH FRAME MAIN-FRAME:
   IF SELF:PRIVATE-DATA = "NYD" THEN DO:
      MESSAGE "HELP IS NOT YET DEFINED!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "".
   END.
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
   APPLY "ENTRY" TO SELF.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
  DISPLAY dRIDate cHelp iNbr 
      WITH FRAME MAIN-FRAME.
  ENABLE dRIDate B_Run MAIN-BRW B_Help B_Done 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExtractPolicies MAIN-FRAME 
PROCEDURE ExtractPolicies :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   SESSION:SET-WAIT-STATE("GENERAL").
   FOR EACH T-Policies:
       DELETE T-Policies.
   END.
   CLOSE QUERY MAIN-BRW.
   HIDE cProduct POLCOM.PolicyName.
   iNbr = 0.
   FOR EACH PRODUCT WHERE PRODUCT.Category = "N" 
                      AND PRODUCT.WholePeriod = no NO-LOCK:
       cMsg1 = TRIM(PRODUCT.Product) + " - " + PRODUCT.Prod_Desc.
       DISPLAY cMsg1 WITH FRAME MAIN-FRAME.
       FOR EACH POLCOM  WHERE POLCOM.Product = PRODUCT.Product
                          AND POLCOM.Rec_Type = "1"
                          AND POLCOM.status_code = "I"
                        /*AND POLCOM.Expiry > date(2,29,2000)*/
                          AND POLCOM.pay_frq = "S"
                          AND POLCOM.Next_Premium = POLCOM.Expiry
                          AND POLCOM.NextRIPrem < POLCOM.Expiry
                        /*AND POLCOM.NextRIPrem >= date(2,1,2000)*/
                          AND POLCOM.NextRIPrem < dRIDate NO-LOCK:
           CREATE T-Policies.
          ASSIGN T-Policies.Pol_SerNo = POLCOM.Pol_SerNo
                 iNbr = iNbr + 1
                 cMsg2 = (IF LENGTH(TRIM(cMsg2)) > 70
                             THEN ""
                             ELSE cMsg2) + ">".
          DISPLAY iNbr cMsg2 WITH FRAME MAIN-FRAME.
      END.
   END.
   HIDE cMsg1 cMsg2.
   IF iNbr > 0 THEN DO:
      OPEN QUERY MAIN-BRW FOR
            EACH T-Policies NO-LOCK,
            EACH POLCOM WHERE POLCOM.Pol_SerNo = T-Policies.Pol_SerNo NO-LOCK.
      DISPLAY MAIN-BRW WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
   SESSION:SET-WAIT-STATE("").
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
   /*
   ASSIGN MAIN-BRW:PRIVATE-DATA = "Policies which must have Reinsurance Cessions Renewal Before: " + 
                                  dRIDate:SCREEN-VALUE + 
                                  " - Date of Run: " + STRING(TODAY,"99/99/9999") +
                                  " - User: " + GC_UserID + chr(10) + chr(10) +
                                  cHelp:SCREEN-VALUE.
   RUN util\BrwSend.w (MAIN-BRW:Handle).
   */
   OUTPUT STREAM R-STREAM TO VALUE(GC_Dir + "RIRen.prn") PAGED PAGE-SIZE 60.
   DISPLAY STREAM R-STREAM
           "Policies which must have Reinsurance Cessions Renewal Before:" AT 5
           dRIDate:SCREEN-VALUE FORMAT "X(10)" SKIP(1)
           "Run on:" AT 5 TODAY FORMAT "99/99/9999" "  
            by:" GC_UserID FORMAT "X(20)" SKIP(1)
      WITH FRAME H-FRAME NO-LABELS STREAM-IO WIDTH 240.
   GET FIRST MAIN-BRW.
   DO WHILE AVAILABLE T-Policies:
      DISPLAY STREAM R-STREAM
              TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No))
                   AT 5 COLUMN-LABEL "Policy No" FORMAT "X(13)"
              POLCOM.PolicyName COLUMN-LABEL "Policyholder" FORMAT "X(50)"
              POLCOM.Inception  COLUMN-LABEL "Inception" FORMAT "99/99/9999"
              POLCOM.Expiry     COLUMN-LABEL "Expiry" FORMAT "99/99/9999"
              POLCOM.NextRIPrem COLUMN-LABEL "Next R/I" FORMAT "99/99/9999"
         WITH FRAME D-FRAME DOWN STREAM-IO WIDTH 240.
      DOWN STREAM R-STREAM 1 WITH FRAME D-FRAME.
      GET NEXT MAIN-BRW.
   END.
   OUTPUT STREAM R-STREAM CLOSE.
   RUN util\ViewFilD.w (GC_Dir + "RIRen.prn").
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
DEF VAR LI_Day AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   RUN lib\CanDoIt.p ("RIRenewals", "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   FIND FIRST SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN DO:
      MESSAGE "Could Not Find Company:" GC_CoNo "System Record!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN dRIDate = TODAY
          POLCOM.Inception:READ-ONLY IN BROWSE MAIN-BRW = yes.
   RUN lib\LastDay.p (dRIDate, OUTPUT LI_Day).
   ASSIGN dRIDate = DATE(MONTH(dRIDate), LI_Day, YEAR(dRIDate))
          cHelp = "Note:" + chr(10) + "- A Policy Reinsurance Cessions Renewal is done by Creating a Technical Amendment " +
                  "with an EFFECTIVE Date EQUAL to the NEXT R/I CESSION Date." + chr(10) + chr(10) +
                  "- If the RISK is NOT CHANGED by this Amendment, then the resulting Net Premium is NIL, " +
                  "but a NEW R/I Cession will be Created for the NEXT Year or until the Policy EXPIRY.".
   /*** COMPANY SPECIFIC SETTINGS
   CASE GC_CoDir:
        WHEN "SNA"  THEN iCur = 3.
        WHEN "NISR" THEN iCur = 3.
               OTHERWISE iCur = 3.
   END CASE.
   ***/
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


