&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Pins_dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Pins_dlg 
/*------------------------------------------------------------------------
         File: R-AccDest.w
  Description: 
       Author: 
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

&SCOPED-DEFINE REP_NAME     ""
&SCOPED-DEFINE REP_DESC     ""
&SCOPED-DEFINE REP_TABLE    SUBFYL
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE PROG_NAME    "R-ProdAccDest.W"
&SCOPED-DEFINE REP_TEMP     "Production.prn"
&SCOPED-DEFINE REP_LIB      ""

DEF VAR LC_Work             AS CHAR         NO-UNDO.
def var LC_Return           as Char         no-undo.
DEF VAR PB_NRecords         AS INT          NO-UNDO.
DEF VAR myTitle             as char         no-undo.
/* Local Variable Definitions ---                                       */
DEF VAR LC_LocType          AS CHAR NO-UNDO.

DEFINE TEMP-TABLE SUBSTAT
  FIELD Sub_type    AS CHAR
  FIELD Product     AS CHAR
  FIELD Cur_code    AS CHAR
  FIELD LC_Net      AS DEC
  FIELD LC_Charges  AS DEC
  FIELD LC_Cost     AS DEC
  FIELD LC_Fixed    AS DEC
  FIELD LC_Stamps   AS DEC
  FIELD LC_Tax      AS DEC
  FIELD LC_Deduct   AS DEC
  FIELD LC_Total    AS DEC
  INDEX SUBSTAT PRODUCT SUB_TYPE ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Pins_dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS beg_Date end_Date Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS beg_Date end_Date 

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

DEFINE VARIABLE beg_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1.05 NO-UNDO.

DEFINE VARIABLE end_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1.05 NO-UNDO.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 60.2 BY 3.57.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Pins_dlg
     beg_Date AT ROW 2.95 COL 11 COLON-ALIGNED AUTO-RETURN 
     end_Date AT ROW 2.95 COL 35.4 COLON-ALIGNED AUTO-RETURN 
     Btn_Print AT ROW 1.81 COL 65
     Btn_Cancel AT ROW 3.81 COL 65.2
     RECT-9 AT ROW 1.67 COL 3
     "Period" VIEW-AS TEXT
          SIZE 7 BY .62 AT ROW 1.43 COL 5.2
     SPACE(70.79) SKIP(3.85)
    WITH VIEW-AS DIALOG-BOX 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Production by Accounting Destination"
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
/* SETTINGS FOR DIALOG-BOX Pins_dlg
   Custom                                                               */
ASSIGN 
       FRAME Pins_dlg:SCROLLABLE       = FALSE
       FRAME Pins_dlg:HIDDEN           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME Pins_dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Pins_dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Pins_dlg Pins_dlg
ON END-ERROR OF FRAME Pins_dlg /* Production by Accounting Destination */
DO:
 Return no-apply.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Pins_dlg Pins_dlg
ON WINDOW-CLOSE OF FRAME Pins_dlg /* Production by Accounting Destination */
DO:
  /*APPLY "END-ERROR":U TO SELF.*/
  RETURN NO-APPLY.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME beg_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL beg_Date Pins_dlg
ON LEAVE OF beg_Date IN FRAME Pins_dlg /* From */
DO:
  assign {&self-name}.
  if trim(beg_Date:screen-value) = "/  /"  or beg_date > today or beg_date < today - 3600 then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     return no-apply.
  end.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL beg_Date Pins_dlg
ON RETURN OF beg_Date IN FRAME Pins_dlg /* From */
DO:
 assign {&self-name}.
  if trim(beg_Date:screen-value) = "/  /"  or beg_date > today or beg_date < today - 3600 then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     return no-apply.
  end.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Pins_dlg
ON CHOOSE OF Btn_Print IN FRAME Pins_dlg /* Print */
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


&Scoped-define SELF-NAME end_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL end_Date Pins_dlg
ON LEAVE OF end_Date IN FRAME Pins_dlg /* To */
DO:
  assign {&self-name}.

  if trim(end_Date:screen-value) = "/  /" or end_date > today or end_date < beg_date then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     return no-apply.
  end.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL end_Date Pins_dlg
ON RETURN OF end_Date IN FRAME Pins_dlg /* To */
DO:
   assign {&self-name}.

  if trim(end_Date:screen-value) = "/  /" or end_date > today or end_date < beg_date then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     return no-apply.
  end.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Pins_dlg 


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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Pins_dlg _DEFAULT-DISABLE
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
  HIDE FRAME Pins_dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Pins_dlg _DEFAULT-ENABLE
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
  DISPLAY beg_Date end_Date 
      WITH FRAME Pins_dlg.
  ENABLE beg_Date end_Date Btn_Print Btn_Cancel 
      WITH FRAME Pins_dlg.
  VIEW FRAME Pins_dlg.
  {&OPEN-BROWSERS-IN-QUERY-Pins_dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate Pins_dlg 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR i AS INT INIT 0.

DEF VAR NB_POLICY           AS INT  EXTENT 90    INIT 0.
DEF VAR NB_ENDORSEMENT      AS INT  EXTENT 90    INIT 0.
DEF VAR NB_RENEWAL          AS INT  EXTENT 90    INIT 0.
DEF VAR NB_OTHER            AS INT  EXTENT 90    INIT 0.
DEF VAR ACC_DEST            AS CHAR EXTENT 90    INIT "".
DEF VAR LC_TYPE             AS CHAR     NO-UNDO.
DEF VAR LI                  AS INT      INIT 1   NO-UNDO.
DEF VAR TOT_FC_NET          AS DEC      INIT 0.
DEF VAR TOT_FC_CHARGES      AS DEC      INIT 0.
DEF VAR TOT_FC_COST         AS DEC      INIT 0.
DEF VAR TOT_FC_FIXED        AS DEC      INIT 0.
DEF VAR TOT_FC_STAMPS       AS DEC      INIT 0.
DEF VAR TOT_FC_TAX          AS DEC      INIT 0.
DEF VAR TOT_FC_TOTAL        AS DEC      INIT 0.

DEF VAR TOT_LC_NET          AS DEC      INIT 0.
DEF VAR TOT_LC_CHARGES      AS DEC      INIT 0.
DEF VAR TOT_LC_COST         AS DEC      INIT 0.
DEF VAR TOT_LC_FIXED        AS DEC      INIT 0.
DEF VAR TOT_LC_STAMPS       AS DEC      INIT 0.
DEF VAR TOT_LC_TAX          AS DEC      INIT 0.
DEF VAR TOT_LC_TOTAL        AS DEC      INIT 0.


DO WITH FRAME {&frame-name}: 
    ASSIGN BEG_DATE END_DATE.
    FOR EACH SUBFYL WHERE SUBFYL.Issued >= BEG_DATE AND SUBFYL.Issued <= END_DATE NO-LOCK:
        LC_TYPE = (IF SUBFYL.SUB_TYPE < "5" THEN SUBFYL.SUB_TYPE ELSE "4").
        FIND SUBSTAT WHERE SUBSTAT.SUB_TYPE = LC_TYPE AND 
                           SUBSTAT.Product  = SUBFYL.Acc_Dest AND SUBSTAT.Cur_Code = SUBFYL.Cur_Code NO-ERROR.

        IF NOT AVAILABLE SUBSTAT THEN DO:
           CREATE SUBSTAT.
           ASSIGN SUBSTAT.Product   = SUBFYL.Acc_Dest
                  SUBSTAT.Cur_Code  = SUBFYL.Cur_Code
                  SUBSTAT.SUB_TYPE  = LC_Type.
        END.
        
        ASSIGN  SUBSTAT.LC_Net      = SUBSTAT.LC_Net      + SUBFYL.LC_NET     
                SUBSTAT.LC_Charges  = SUBSTAT.LC_Charges  + SUBFYL.LC_CHARGES
                SUBSTAT.LC_Cost     = SUBSTAT.LC_Cost     + SUBFYL.LC_COST
                SUBSTAT.LC_Fixed    = SUBSTAT.LC_Fixed    + SUBFYL.LC_FIXED 
                SUBSTAT.LC_Stamps   = SUBSTAT.LC_Stamps   + SUBFYL.LC_Stamps  + SUBFYL.LC_StpCost + SUBFYL.LC_ExtraStamps
                SUBSTAT.LC_Tax      = SUBSTAT.LC_Tax      + SUBFYL.LC_TaxCost + SUBFYL.LC_Tax
                SUBSTAT.LC_Deduct   = SUBSTAT.LC_Deduct   + (SUBFYL.Discount + SUBFYL.AddDiscount) * (SUBFYL.LC_TOTAL / SUBFYL.FC_TOTAL)
                SUBSTAT.LC_Total    = SUBSTAT.LC_Total    + SUBFYL.LC_Total.
              
   END. /* FOR EACH */
   
   OUTPUT TO C:\IMS\PREMIUMS.TXT.
   FOR EACH SUBSTAT NO-LOCK:
      EXPORT SUBSTAT.
   END.
   OUTPUT CLOSE.
END. /* DO */
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Pins_dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Pins_dlg:
    /* Validation code goes here... If an error is encountered RETURN "ERROR" */
   assign beg_Date end_Date .
    
   if (trim(beg_Date:screen-value) = "/  /" or beg_date > today or beg_date < today - 3600 )then do:
     message "Pls. Enter a valid from date" view-as alert-box error.
     apply "entry" to beg_date .
     return "ERROR".
  end.

  if (trim(end_Date:screen-value) = "/  /" or end_date > today or end_date < beg_date ) then do:
     message "Pls. Enter a valid to date" view-as alert-box error.
     apply "entry" to end_date .
     return "ERROR".
  end.
    
  
    /* Assign all widgets on the form */
    
    assign  beg_Date
            end_Date.
   
end.
RETURN "".  

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


