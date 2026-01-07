&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-dlg 
/*------------------------------------------------------------------------

         File: acc\reports\R-UnpCol.w
  Description: Prints reports based on the persons pins.
       Author: Wassim El-DEEK
------------------------------------------------------------------------*/

{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}
&SCOPED-DEFINE MENU_RUN     no

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */

&SCOPED-DEFINE REP_NAME     "Unpaid_By_Agent"
&SCOPED-DEFINE REP_DESC     "Unpaid Collector"
&SCOPED-DEFINE REP_TABLE    UNPAID
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE PROG_NAME    "R-UNPCOL.W"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "acc\reports\accrep.prl"

DEF VAR LC_Work             AS CHAR         NO-UNDO.
def var LC_Return           as Char         no-undo.
DEF VAR LC_Mois             AS CHAR         no-undo.
DEF VAR LI_Mois             AS INT          no-undo.


/* Local Variable Definitions ---                                       */
DEF VAR LC_LocType          AS CHAR NO-UNDO.
DEFINE VARIABLE ColPin as integer no-undo.
define variable MyTitle as char no-undo.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS FL-Code LL_Collectors Rs_Date CmbMnt2 CmbY2 ~
CmbMnt3 CmbY3 LI_NbLDays Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS FL-Code FL_Desc LL_Collectors Rs_Date ~
CmbMnt2 CmbY2 CmbMnt3 CmbY3 LI_NbLDays CmbMnt1 CmbY1 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "&Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print AUTO-GO 
     LABEL "&Print" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE CmbMnt1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE CmbMnt2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE CmbMnt3 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE CmbY1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 11.4 BY 1 NO-UNDO.

DEFINE VARIABLE CmbY2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 11.4 BY 1 NO-UNDO.

DEFINE VARIABLE CmbY3 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 10.2 BY 1 NO-UNDO.

DEFINE VARIABLE FL-Code AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05 NO-UNDO.

DEFINE VARIABLE FL_Desc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 82.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_NbLDays AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 10.2 BY 1 NO-UNDO.

DEFINE VARIABLE Rs_Date AS INTEGER INITIAL 2 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "From", 2,
"As At", 1
     SIZE 12 BY 2.43
     FGCOLOR 9  NO-UNDO.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 99.8 BY 2.62.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 83.6 BY 3.38.

DEFINE VARIABLE LL_Collectors AS LOGICAL INITIAL no 
     LABEL "Consider Only Premiums to Collect By Agent" 
     VIEW-AS TOGGLE-BOX
     SIZE 96.2 BY .81
     FGCOLOR 9  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-dlg
     FL-Code AT ROW 2.05 COL 2.8 NO-LABEL
     FL_Desc AT ROW 2.05 COL 16.8 NO-LABEL
     LL_Collectors AT ROW 3.29 COL 3.2
     Rs_Date AT ROW 5.43 COL 1.8 NO-LABEL
     CmbMnt2 AT ROW 5.43 COL 14 COLON-ALIGNED NO-LABEL
     CmbY2 AT ROW 5.43 COL 31 COLON-ALIGNED NO-LABEL
     CmbMnt3 AT ROW 5.48 COL 53.6 COLON-ALIGNED NO-LABEL
     CmbY3 AT ROW 5.48 COL 71 COLON-ALIGNED NO-LABEL
     LI_NbLDays AT ROW 6.76 COL 71 COLON-ALIGNED NO-LABEL
     Btn_Print AT ROW 5.52 COL 86.2
     CmbMnt1 AT ROW 6.76 COL 14 COLON-ALIGNED NO-LABEL
     CmbY1 AT ROW 6.76 COL 31 COLON-ALIGNED NO-LABEL
     Btn_Cancel AT ROW 6.86 COL 86.4
     RECT-10 AT ROW 1.67 COL 1.4
     RECT-9 AT ROW 4.71 COL 1.4
     " Agent" VIEW-AS TEXT
          SIZE 8.4 BY .62 AT ROW 1.33 COL 2.6
     " Date Options" VIEW-AS TEXT
          SIZE 14.4 BY .62 AT ROW 4.38 COL 2.6
     "To:" VIEW-AS TEXT
          SIZE 4.8 BY .62 AT ROW 5.62 COL 47.2
          FGCOLOR 9 
     "For Late Days >=" VIEW-AS TEXT
          SIZE 17.6 BY .81 AT ROW 6.91 COL 54.8
     SPACE(29.59) SKIP(0.46)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Unpaid Bordereau by Agent"
         DEFAULT-BUTTON Btn_Print CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-dlg
   Custom                                                               */
ASSIGN 
       FRAME Main-dlg:SCROLLABLE       = FALSE
       FRAME Main-dlg:HIDDEN           = TRUE.

/* SETTINGS FOR COMBO-BOX CmbMnt1 IN FRAME Main-dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR COMBO-BOX CmbY1 IN FRAME Main-dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FL-Code IN FRAME Main-dlg
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN FL_Desc IN FRAME Main-dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RECTANGLE RECT-10 IN FRAME Main-dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME Main-dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-dlg Main-dlg
ON END-ERROR OF FRAME Main-dlg /* Unpaid Bordereau by Agent */
DO:
  Return no-apply.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-dlg Main-dlg
ON WINDOW-CLOSE OF FRAME Main-dlg /* Unpaid Bordereau by Agent */
DO:
  /*APPLY "END-ERROR":U TO SELF.*/
  RETURN NO-APPLY.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-dlg
ON CHOOSE OF Btn_Print IN FRAME Main-dlg /* Print */
DO:
  ASSIGN LI_NbLDays .
  RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   RUN valid_latedays .
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   RUN Generate.
   ASSIGN LC_Work = "Generated Report: " + {&REP_DESC}
          Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint...".
    /*APPLY "ENTRY" TO BTN_CANCEL.*/
    RUN SysLog IN DQ-LIB1 (LC_Work).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FL-Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FL-Code Main-dlg
ON HELP OF FL-Code IN FRAME Main-dlg
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_PinName
  &SCOPED-DEFINE DISPLAY-MSG       no
  
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  DEF VAR LC_LAST   AS CHAR          NO-UNDO.
  DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
  
  ASSIGN LH_PARENT           = SELF:FRAME
         LC_RETURN           = SELF:SCREEN-VALUE
         LC_LAST             = SELF:SCREEN-VALUE.
        /* LL_WORK = no.   */
  run Help\Agents.w(true, Input-output Lc_Return).
  
  IF LC_RETURN <> "" AND LC_LAST <> LC_RETURN THEN DO:
     ASSIGN self:SCREEN-VALUE = ENTRY(1,LC_RETURN).
     ASSIGN FL_Desc:SCREEN-VALUE = ENTRY(2,LC_RETURN).
  END.
  
  APPLY "ENTRY" TO SELF.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FL-Code Main-dlg
ON LEAVE OF FL-Code IN FRAME Main-dlg
DO:
  assign {&self-name}.
  if trim(FL-Code) <> "" then do:
      find AGENTS where AGENTS.Agt_Code = trim(FL-Code:screen-value) no-lock no-error.
      if not available AGENTS then do:
             message "Agent Code Not Found !" view-as alert-box error.
             apply "help" to self.
             return no-apply.
      end.
      else do:
            assign ColPin = AGENTS.PIN.
            find Persons where Persons.Pin = ColPin.
            assign FL_Desc:screen-value = Persons.FirstName + " " + Persons.Father + " " + Persons.Family.
      end.
   end.
   else 
      assign FL_Desc:screen-value = "All Agents".
     
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FL-Code Main-dlg
ON RETURN OF FL-Code IN FRAME Main-dlg
DO:
   assign {&self-name}.
  if trim(FL-Code) <> "" then do:
      find AGENTS where AGENTS.Agt_Code = trim(FL-Code:screen-value) no-lock no-error.
      if not available AGENTS then do:
             message "Agent Code Not Found !" view-as alert-box error.
             apply "help" to self.
             return no-apply.
      end.
      else do:
            assign ColPin = AGENTS.PIN.
            find Persons where Persons.Pin = ColPin.
            assign FL_Desc:screen-value = Persons.FirstName + " " + Persons.Father + " " + Persons.Family.
      end.
   end.
   else 
      assign FL_Desc:screen-value = "All Agents".

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_NbLDays
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_NbLDays Main-dlg
ON LEAVE OF LI_NbLDays IN FRAME Main-dlg
DO:
  ASSIGN {&SELF-NAME}  .
  RUN valid_latedays .
  IF RETURN-VALUE = "error" THEN
      RETURN NO-APPLY .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Collectors
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Collectors Main-dlg
ON VALUE-CHANGED OF LL_Collectors IN FRAME Main-dlg /* Consider Only Premiums to Collect By Agent */
DO:
  assign {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Rs_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Rs_Date Main-dlg
ON VALUE-CHANGED OF Rs_Date IN FRAME Main-dlg
DO:
    Assign {&self-name}.
    If Rs_Date = 2 then Do:
        Assign CmbMnt2:sensitive = yes
               CmbMnt3:sensitive = yes
               CmbY2:sensitive   = yes
               CmbY3:sensitive   = yes
               CmbMnt1:sensitive = no
               CmbY1:sensitive   = no.
               
    End.
    Else Do:
        Assign CmbMnt2:sensitive   = no
               CmbMnt3:sensitive   = no
               CmbY2:sensitive   = no
               CmbY3:sensitive   = no
               CmbMnt1:sensitive = yes
               CmbY1:sensitive   = yes.
    End.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-dlg 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   Run Init.
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanDocPrint Main-dlg 
PROCEDURE CleanDocPrint :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH DOCPRINT WHERE DOCPRINT.DocType = "OVR":
    DELETE DOCPRINT.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocPrint Main-dlg 
PROCEDURE CreateDocPrint :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER PC_DocType    AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Product    AS CHAR NO-UNDO. 
DEF INPUT  PARAMETER PI_Polserno   AS INT  NO-UNDO.
DEF INPUT  PARAMETER PI_Subserno   AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_WordDoc    AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_WordHdr    AS CHAR NO-UNDO.

CREATE DOCPRINT.
ASSIGN DOCPRINT.DocType   = PC_DocType
       DOCPRINT.Product   = PC_Product
       DOCPRINT.Pol_SerNo = PI_Polserno
       DOCPRINT.Sub_SerNo = PI_Subserno  
       DOCPRINT.WordDoc   = PC_WordDoc
       DOCPRINT.WordHdr   = PC_WordHdr.
       
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-dlg  _DEFAULT-DISABLE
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
  HIDE FRAME Main-dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-dlg  _DEFAULT-ENABLE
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
  DISPLAY FL-Code FL_Desc LL_Collectors Rs_Date CmbMnt2 CmbY2 CmbMnt3 CmbY3 
          LI_NbLDays CmbMnt1 CmbY1 
      WITH FRAME Main-dlg.
  ENABLE FL-Code LL_Collectors Rs_Date CmbMnt2 CmbY2 CmbMnt3 CmbY3 LI_NbLDays 
         Btn_Print Btn_Cancel 
      WITH FRAME Main-dlg.
  VIEW FRAME Main-dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate Main-dlg 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.
DEF VAR ScrD1           AS CHAR NO-UNDO.
DEF VAR ScrD2           AS CHAR NO-UNDO. 
DEF VAR X               AS CHAR NO-UNDO.
DEF VAR Y               AS DATE NO-UNDO.
DEF VAR D1              AS CHAR NO-UNDO.
DEF VAR D2              AS CHAR NO-UNDO.
DEF VAR LD_AgtComRate   AS DEC  NO-UNDO.
DEF VAR LD_IntComRate   AS DEC  NO-UNDO.
DEF VAR LD_OvrComRate   AS DEC  NO-UNDO.
DEF VAR LD_AgtComFC     AS DEC  NO-UNDO.
DEF VAR LD_AgtComLC     AS DEC  NO-UNDO.
DEF VAR LD_AgtComCC     AS DEC  NO-UNDO.
DEF VAR LD_IntComFC     AS DEC  NO-UNDO.
DEF VAR LD_IntComLC     AS DEC  NO-UNDO.
DEF VAR LD_IntComCC     AS DEC  NO-UNDO.
DEF VAR LD_OvrComFC     AS DEC  NO-UNDO.
DEF VAR LD_OvrComLC     AS DEC  NO-UNDO.
DEF VAR LD_OvrComCC     AS DEC  NO-UNDO.

DO WITH FRAME {&frame-name}:
    RUN CleanDocPrint.
    /* Set the report parameters: */
    IF trim(FL-Code:screen-value) <> "" then
       myTitle = "Unpaid Balances".
    else
       myTitle = "Unpaid Balances".

    Assign rs_Date.       
              
    ASSIGN
           LC_RepLib = GetProgram({&REP_LIB}, GL_Develop)
           LC_RepName = {&REP_NAME}
           LC_Title = {&Rep_Desc}
           LI_Copies = 0. /* Set to 0 to enable the user to choose */
    IF trim(FL-Code:SCREEN-VALUE) = "" then do:
             assign LC_FilterType = "O"     /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
                    LC_Filter     = 'UNPAID.Prm_Status = "U"' + 
                                    ' AND UNPAID.Agt_Code <> ""' .

             FOR EACH UNPAID WHERE UNPAID.Prm_Status = "U"
                               AND UNPAID.Agt_Code  <> "" NO-LOCK:
                 FIND CODES WHERE CODES.Tbl_Name = "_UNPAID-REFER-CODE"
                              AND CODES.CODE     = UNPAID.ReferCode NO-LOCK NO-ERROR.
                 IF AVAIL CODES THEN DO:
                     IF LOOKUP("RECEIV-PREMIUMS", CODES.Frn_Full,"|") > 0 OR LOOKUP("REFUND-PREMIUM", CODES.Frn_Full,"|") > 0 THEN DO:
                        FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
                        IF AVAIL SUBFYL THEN DO:
                            RUN Lib\ComputeCOM.p (BUFFER SUBFYL, OUTPUT LD_AgtComRate, OUTPUT LD_IntComRate, OUTPUT LD_OvrComRate,
                                                  OUTPUT LD_AgtComFC, OUTPUT LD_AgtComLC, OUTPUT LD_AgtComCC, OUTPUT LD_IntComFC,
                                                  OUTPUT LD_IntComLC, OUTPUT LD_IntComCC, OUTPUT LD_OvrComFC, OUTPUT LD_OvrComLC,
                                                  OUTPUT LD_OvrComCC).
                            RUN CreateDocPrint("OVR", SUBFYL.Product, SUBFYL.Pol_SerNo, SUBFYL.Sub_SerNo,
                                                STRING(LD_AgtComRate) + "|" + STRING(LD_AgtComFC), STRING(LD_AgtComLC)).
                        END.
                     END.
                 END.
             END.
    END . 
    ELSE DO :
       ASSIGN
           LC_FilterType = "O"     /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
           LC_Filter     = 'UNPAID.Prm_Status = "U" AND ' + 
                           'UNPAID.Agt_Code = "' + 
                           trim(FL-Code:SCREEN-VALUE) + '"'.
           FOR EACH UNPAID WHERE UNPAID.Prm_Status = "U"
                             AND UNPAID.Agt_Code   = TRIM(FL-Code:SCREEN-VALUE) NO-LOCK:
               
               FIND CODES WHERE CODES.Tbl_Name = "_UNPAID-REFER-CODE"
                            AND CODES.CODE     = UNPAID.ReferCode NO-LOCK NO-ERROR.
               IF AVAIL CODES THEN DO:
                   IF LOOKUP("RECEIV-PREMIUMS", CODES.Frn_Full,"|") > 0 OR LOOKUP("REFUND-PREMIUM", CODES.Frn_Full,"|") > 0 THEN DO:
                      FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
                      IF AVAIL SUBFYL THEN DO:
                          RUN Lib\ComputeCOM.p (BUFFER SUBFYL, OUTPUT LD_AgtComRate, OUTPUT LD_IntComRate, OUTPUT LD_OvrComRate,
                                                OUTPUT LD_AgtComFC, OUTPUT LD_AgtComLC, OUTPUT LD_AgtComCC, OUTPUT LD_IntComFC,
                                                OUTPUT LD_IntComLC, OUTPUT LD_IntComCC, OUTPUT LD_OvrComFC, OUTPUT LD_OvrComLC,
                                                OUTPUT LD_OvrComCC).
                          RUN CreateDocPrint("OVR", SUBFYL.Product, SUBFYL.Pol_SerNo, SUBFYL.Sub_SerNo,
                                              STRING(LD_AgtComRate) + "|" + STRING(LD_AgtComFC), STRING(LD_AgtComLC)).
                      END.
                   END.
               END.
           END.
     end.     

     Run lib\lastdate.p (cmbmnt3:lookup(cmbmnt3:screen-value),input integer(cmby3:screen-value), output Y).
     
     If RS_Date = 2 then Assign d1    = string(cmbMnt2:lookup(cmbMnt2:screen-value),"99") + "/" + "01/" + (cmby2:screen-value)
                                d2    = string(cmbMnt3:lookup(cmbMnt3:screen-value),"99") + "/" + string(DAy(y),"99") + "/" + (cmby3:screen-value)
                                x     = ' AND UNPAID.DueDate >= ' + D1 + ' And UNPAID.DueDate <= ' + D2 
                                ScrD1 = "01/" + string(cmbMnt2:lookup(cmbMnt2:screen-value),"99") + "/" + (cmby2:screen-value)
                                ScrD2 = string(Day(y),"99") + "/" + string(cmbMnt3:lookup(cmbMnt3:screen-value),"99") + "/" + (cmby3:screen-value).
                                
    Else Do:
/*        If cmbmnt1:lookup(cmbmnt1:screen-value) = month(today) and integer(cmby1:screen-value) = year(today) then Do:
               Assign D1    = string(month(Today),"99") + "/" + string(day(Today),"99") + "/" + string(year(today),"9999")
                      ScrD1 = string(day(today),"99") + "/" +  string(cmbMnt1:lookup(cmbMnt1:screen-value),"99") + "/" + (cmby1:screen-value).
        End.
        else Do: */
                Run lib\lastdate.p (cmbmnt1:lookup(cmbmnt1:screen-value),input integer(cmby1:screen-value), output Y).
                Assign d1    = string(cmbMnt1:lookup(cmbMnt1:screen-value),"99") + "/" + string(DAy(y),"99") + "/" + (cmby1:screen-value)
                       ScrD1 = string(day(y),"99") + "/" +  string(cmbMnt1:lookup(cmbMnt1:screen-value),"99") + "/" + (cmby1:screen-value).

/*        end. */
        Assign x = ' AND UNPAID.DueDate <= ' + D1
               ScrD2 = "".
                 
    End.            
    /*Assign Lc_Filter = LC_Filter + x + " and (UNPAID.ReferCode = 'pol#'  or UNPAID.ReferCode = 'ref#') "
           LC_OtherParameters = 'myTitle = ' + myTitle + chr(10) + "Date1 = " + ScrD1 + CHR(10) + "Date2 = " + ScrD2.  /* String expression separated with CHR(10) ex: "SubTitle = testing" + chr(10) + "username = elie" ... */.*/
    IF LL_Collectors THEN                                                                                       
         Assign Lc_Filter = LC_Filter + x + " and (UNPAID.ReferCode = 'pol#'  or UNPAID.ReferCode = 'ref#') AND UNPAID.Agt_Code = SUBSTRING(UNPAID.CollectorCode,2) ".
    ELSE
         Assign Lc_Filter = LC_Filter + x + " and (UNPAID.ReferCode = 'pol#'  or UNPAID.ReferCode = 'ref#') ".
   
    Lc_Filter = LC_Filter + " and ((TODAY() - UNPAID.DueDate) >= " + STRING (LI_NbLDays)  + 
                            " OR ((TODAY() - UNPAID.DueDate) < 0 and " + STRING (LI_NbLDays) + " = 0"  + "))" . 

    LC_OtherParameters = 'myTitle = ' + myTitle + chr(10) + "Date1 = " + ScrD1 + CHR(10) + "Date2 = " + ScrD2 + CHR(10) + "DueLateDays = " + STRING (LI_NbLDays) .  /* String expression separated with CHR(10) ex: "SubTitle = testing" + chr(10) + "username = elie" ... */
    
    run UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies).

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Init Main-dlg 
PROCEDURE Init :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-DLG:

   lc_mois = "".
   do li_mois = 1 to month(today) :
      lc_mois = lc_mois + "," + entry(li_mois, 
                "January,February,March,April,May,June,July,August,September,October,November,December",
                ",").
   end.
   lc_mois = (if month(today) = 1 then "January,February,March,April,May,June,July,August,September,October,November,December"
                                  else substring(lc_mois,2)).
   assign lc_mois = "January,February,March,April,May,June,July,August,September,October,November,December".

   Assign CmbMnt1:list-items = LC_Mois
          CmbMnt2:list-items = LC_Mois
          CmbMnt3:list-items = Lc_Mois.
/*   IF month(today) = 1 then 
      ASSIGN CmbY1:list-items = string(year(today) - 1) + "," + string(year(today) - 2) + "," + string(year(today) - 3)
             CmbY2:list-items = string(year(today) - 1) + "," + string(year(today) - 2) + "," + string(year(today) - 3)
             CmbY3:list-items = string(year(today) - 1) + "," + string(year(today) - 2) + "," + string(year(today) - 3).
   ELSE */             
      ASSIGN CmbY1:list-items = string(year(today)) + "," + string(year(today) - 1) + "," + string(year(today) - 2)
             CmbY2:list-items = string(year(today)) + "," + string(year(today) - 1) + "," + string(year(today) - 2)
             CmbY3:list-items = string(year(today)) + "," + string(year(today) - 1) + "," + string(year(today) - 2).
          
   Assign Cmbmnt1:screen-value = Cmbmnt1:entry (1)
          Cmby1:screen-value  = Cmby1:entry (1)          
          Cmbmnt2:screen-value = (IF Month(today) = 1 THEN Cmbmnt1:entry (12) ELSE Cmbmnt1:entry (MONTH(today)))
          Cmby2:screen-value  = Cmby1:entry (1)
          Cmbmnt3:screen-value = (IF Month(today) = 1 THEN Cmbmnt1:entry (12) ELSE Cmbmnt1:entry (MONTH(today)))
          Cmby3:screen-value  = Cmby1:entry (1).   
   
END.


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Main-dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-dlg:
  /* Validation code goes here... If an error is encountered RETURN "ERROR" */
   
    assign FL-Code.
         
end.
RETURN "".  


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Valid_LateDays Main-dlg 
PROCEDURE Valid_LateDays :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME {&frame-name}:
DEFINE VARIABLE D_Fr AS DATE       NO-UNDO.
DEFINE VARIABLE D_To AS DATE       NO-UNDO.
DEFINE VARIABLE D_MthLast AS DATE       NO-UNDO.
DEFINE VARIABLE D_FRnb AS INTEGER    NO-UNDO.
DEFINE VARIABLE D_Tonb AS INTEGER    NO-UNDO.

IF Rs_Date:SCREEN-VALUE = "2" THEN DO:
    Run lib\lastdate.p (cmbmnt3:lookup(cmbmnt3:screen-value),input integer(cmby3:screen-value), output D_MthLast).
    ASSIGN D_Fr    = DATE ("01/" + string(cmbMnt2:lookup(cmbMnt2:screen-value),"99") + "/" + (cmby2:screen-value))
           D_To    = DATE (string(DAy(D_MthLast),"99") + "/" + string(cmbMnt3:lookup(cmbMnt3:screen-value),"99") + "/" + (cmby3:screen-value)) .
    IF LI_NbLDays < ( IF TODAY - d_to < 0 THEN 0 ELSE TODAY - d_to)
           OR  LI_NbLDays > TODAY - d_Fr  THEN DO:
       MESSAGE "Range of Late Days should be between: " SKIP (1)
                "          " + (IF (TODAY - d_to) < 0 THEN "0" ELSE TRIM (STRING ((TODAY - d_to),">>>,>>9" ))) 
           + " And " + TRIM (STRING ((TODAY - d_Fr) ,"->>>,>>9" ))  VIEW-AS ALERT-BOX WARNING TITLE "Warning" .
        RETURN "" .
    END.
END.
ELSE DO:
    Run lib\lastdate.p (cmbmnt1:lookup(cmbmnt1:screen-value),input integer(cmby1:screen-value), output D_MthLast).
    Assign D_To  = DATE (string(DAy(D_MthLast),"99") + "/" + string(cmbMnt1:lookup(cmbMnt1:screen-value),"99") + "/" +  (cmby1:screen-value) ) .
    IF LI_NbLDays < ( IF TODAY - d_to < 0 THEN 0 ELSE TODAY - d_to) THEN DO:
       MESSAGE "Late Days should be Greater or Equal to " + (IF (TODAY - d_to) < 0 THEN "0" ELSE TRIM (STRING ((TODAY - d_to),">>>,>>9" )))
           VIEW-AS ALERT-BOX WARNING TITLE "Warning " .
       RETURN "" .
    END.
END.

END.
 RETURN "" .
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

