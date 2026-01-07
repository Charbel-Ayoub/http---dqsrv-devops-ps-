&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-dlg 
/*------------------------------------------------------------------------

         File: acc\reports\R-Taxestamps.w
  Description: Prints reports based For Taxes & stamps Declaration.
       Author: c.Yanni
------------------------------------------------------------------------*/

{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}

&SCOPED-DEFINE MENU_RUN     no

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */

&SCOPED-DEFINE REP_NAME     "TAXESSTAMPS"
&SCOPED-DEFINE REP_DESC     "TAXESSTAMPS"
&SCOPED-DEFINE REP_TABLE    SUBFYL
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE PROG_NAME    "R-TAXSTP.W"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "acc\reports\accrep.prl"

DEF VAR LC_Work             AS CHAR         NO-UNDO.
def var LC_Return           as Char         no-undo.
DEF VAR LC_Mois             AS CHAR         no-undo.
DEF VAR LI_Mois             AS INT          no-undo.
DEF VAR LC_DocNo            AS INT          NO-UNDO.


/* Local Variable Definitions ---                                       */
DEF VAR LC_LocType          AS CHAR NO-UNDO.
DEF VAR PB_NRecords         AS INT  NO-UNDO.

define variable MyTitle as char no-undo.

    DEF VAR LC_RepLib           AS CHAR     NO-UNDO.
    DEF VAR LC_RepName          AS CHAR     NO-UNDO.
    DEF VAR LC_Filter           AS CHAR     NO-UNDO     FORMAT "X(512)" INIT "".
    DEF VAR LC_FilterType       AS CHAR     NO-UNDO.
    DEF VAR LC_TITLE            AS CHAR     NO-UNDO.
    DEF VAR LC_OtherParameters  AS CHAR     NO-UNDO.
    DEF VAR LI_Copies           AS INT      NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS CmbMnt2 CmbY2 CmbMnt3 CmbY3 Btn_Print ~
Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS CmbMnt2 CmbY2 CmbMnt3 CmbY3 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "&Cancel" 
     SIZE 17.2 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print AUTO-GO 
     LABEL "&Print" 
     SIZE 16.8 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE CmbMnt2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE CmbMnt3 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE CmbY2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 11.4 BY 1 NO-UNDO.

DEFINE VARIABLE CmbY3 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 10.2 BY 1 NO-UNDO.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 80 BY 2.76.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-dlg
     CmbMnt2 AT ROW 2.33 COL 9.8 COLON-ALIGNED NO-LABEL
     CmbY2 AT ROW 2.33 COL 27 COLON-ALIGNED NO-LABEL
     CmbMnt3 AT ROW 2.38 COL 49.4 COLON-ALIGNED NO-LABEL
     CmbY3 AT ROW 2.38 COL 66.8 COLON-ALIGNED NO-LABEL
     Btn_Print AT ROW 4.71 COL 11
     Btn_Cancel AT ROW 4.76 COL 51.2
     "From:" VIEW-AS TEXT
          SIZE 8 BY 1 AT ROW 2.43 COL 4
          FGCOLOR 9 
     RECT-9 AT ROW 1.62 COL 1.8
     "To:" VIEW-AS TEXT
          SIZE 4.8 BY .62 AT ROW 2.52 COL 43
          FGCOLOR 9 
     " Date Options" VIEW-AS TEXT
          SIZE 14.4 BY .62 AT ROW 1.29 COL 3
     SPACE(68.39) SKIP(4.84)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Taxes & Stamps & Fixed Stamps Declaration"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-dlg
                                                                        */
ASSIGN 
       FRAME Main-dlg:SCROLLABLE       = FALSE
       FRAME Main-dlg:HIDDEN           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME Main-dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-dlg Main-dlg
ON END-ERROR OF FRAME Main-dlg /* Taxes  Stamps  Fixed Stamps Declaration */
DO:
  Return no-apply.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-dlg Main-dlg
ON WINDOW-CLOSE OF FRAME Main-dlg /* Taxes  Stamps  Fixed Stamps Declaration */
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
  RUN ValidateForm.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-dlg _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-dlg _DEFAULT-ENABLE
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
  DISPLAY CmbMnt2 CmbY2 CmbMnt3 CmbY3 
      WITH FRAME Main-dlg.
  ENABLE CmbMnt2 CmbY2 CmbMnt3 CmbY3 Btn_Print Btn_Cancel 
      WITH FRAME Main-dlg.
  VIEW FRAME Main-dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE generate Main-dlg 
PROCEDURE generate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR ScrD1           AS CHAR NO-UNDO.
DEF VAR ScrD2           AS CHAR NO-UNDO.
DEF VAR D1rsp           AS CHAR NO-UNDO.
DEF VAR D2rsp           AS CHAR NO-UNDO.

DEF VAR X               AS CHAR NO-UNDO.
DEF VAR Y               AS DATE NO-UNDO.
DEF VAR D1              AS CHAR NO-UNDO.
DEF VAR D2              AS CHAR NO-UNDO.

DO WITH FRAME {&frame-name}:
    /* Set the report parameters: */
ASSIGN myTitle = "Taxes Stamps Totals".

    ASSIGN LC_RepLib  = {&REP_LIB}
           LC_RepName = {&REP_NAME}
           LC_Title   = {&Rep_Desc}
           LI_Copies  = 0 /* Set to 0 to enable the user to choose */
           LC_FilterType = "O"     /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
           LC_Filter     = 'SUBFYL.Sub_Journal <> "" '.

    Run lib\lastdate.p (cmbmnt3:lookup(cmbmnt3:screen-value),input integer(cmby3:screen-value), output Y).

       Assign   D1 = STRING(DATE(int(cmbMnt2:lookup(cmbMnt2:screen-value)),01,INT(cmby2:screen-value)),"99/99/9999")
                D2 = STRING(DATE(int(cmbMnt3:lookup(cmbMnt3:screen-value)),DAY(y),INT(cmby3:screen-value)),"99/99/9999")
                D1 = SUBSTRING(D1,4,2) + "/" + SUBSTRING(D1,1,2) + "/" + SUBSTRING(D1,7,4) 
                D2 = SUBSTRING(D2,4,2) + "/" + SUBSTRING(D2,1,2) + "/" + SUBSTRING(D2,7,4)
                
                x  = ' AND Subfyl.Issued >= ' + D1 
                   + ' And Subfyl.Issued <= ' + D2.
    Assign Lc_Filter = LC_Filter + x
           LC_OtherParameters = 'myTitle = ' + myTitle + chr(10) + "Date1 = " + D1 + CHR(10) + "Date2 = " + D2.

     IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
       MESSAGE "Printing From:" SKIP(1)
               " - Library:" LC_RepLib SKIP
               " - Report:"  LC_RepName SKIP
               " - OtherParameters:"  LC_OtherParameters skip
               " - Filter:"  LC_Filter SKIP
               " - FilterType: " LC_FilterType. 
    END.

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
   do li_mois = 1 to 12 :
      lc_mois = lc_mois + "," + entry(li_mois, 
                "January,February,March,April,May,June,July,August,September,October,November,December",
                ",").
   end.
   lc_mois = "January,February,March,April,May,June,July,August,September,October,November,December".

   Assign CmbMnt2:list-items = LC_Mois
          CmbMnt3:list-items = Lc_Mois.
      ASSIGN CmbY2:list-items = string(year(today)) + "," + string(year(today) - 1) + "," + string(year(today) - 2) + "," + string(year(today) - 3)
             CmbY3:list-items = string(year(today)) + "," + string(year(today) - 1) + "," + string(year(today) - 2) + "," + string(year(today) - 3).
          
   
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
   
        
end.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


