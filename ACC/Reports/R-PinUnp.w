&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Pins_dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Pins_dlg 
/*------------------------------------------------------------------------
         File: R-PinUnp.w
  Description: Prints reports based on the persons pins.
       Author: Wassim El-DEEK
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

&SCOPED-DEFINE REP_NAME     "Unpaid_By_Pin"
&SCOPED-DEFINE REP_DESC     "Unpaid by PIN"
&SCOPED-DEFINE REP_TABLE    UNPAID
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE PROG_NAME    "R-PINUNP.W"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "acc\reports\accrep.prl"

DEF VAR LC_Work             AS CHAR         NO-UNDO.
def var LC_Return           as Char         no-undo.
DEF VAR myTitle             as char         no-undo.
/* Local Variable Definitions ---                                       */
DEF VAR LC_LocType          AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Pins_dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS FL-Pin rd_Options beg_Date end_Date ~
Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS FL-Pin FL_Desc rd_Options beg_Date ~
end_Date 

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
     VIEW-AS FILL-IN 
     SIZE 17 BY 1.05 NO-UNDO.

DEFINE VARIABLE end_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1.05 NO-UNDO.

DEFINE VARIABLE FL-Pin AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05 NO-UNDO.

DEFINE VARIABLE FL_Desc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 61 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE rd_Options AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Outstanding", 1,
"Statement From:", 2
     SIZE 19.2 BY 3 NO-UNDO.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 77 BY 2.62.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 94 BY 3.57.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Pins_dlg
     FL-Pin AT ROW 2.43 COL 2 COLON-ALIGNED NO-LABEL
     FL_Desc AT ROW 2.43 COL 16 COLON-ALIGNED NO-LABEL
     rd_Options AT ROW 4.81 COL 4 NO-LABEL
     beg_Date AT ROW 6.57 COL 22 COLON-ALIGNED NO-LABEL AUTO-RETURN 
     end_Date AT ROW 6.57 COL 46.4 COLON-ALIGNED AUTO-RETURN 
     Btn_Print AT ROW 1.71 COL 82
     Btn_Cancel AT ROW 3.14 COL 82
     RECT-8 AT ROW 1.71 COL 3
     RECT-9 AT ROW 4.57 COL 3
     "Person" VIEW-AS TEXT
          SIZE 8 BY .95 AT ROW 1.24 COL 4
     SPACE(86.19) SKIP(6.37)
    WITH VIEW-AS DIALOG-BOX 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Outstanding Statement by PIN"
         DEFAULT-BUTTON Btn_Print CANCEL-BUTTON Btn_Cancel.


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

/* SETTINGS FOR FILL-IN FL_Desc IN FRAME Pins_dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME Pins_dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME Pins_dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Pins_dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Pins_dlg Pins_dlg
ON END-ERROR OF FRAME Pins_dlg /* Outstanding Statement by PIN */
DO:
 Return no-apply.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Pins_dlg Pins_dlg
ON ENTRY OF FRAME Pins_dlg /* Outstanding Statement by PIN */
DO:
  assign rd_Options.
  if rd_Options = 1 then
    do:
        assign beg_Date:Hidden = true.
               end_Date:Hidden = true.
     end.
  else
    do:
      assign   beg_Date:Hidden = false.
               end_Date:Hidden = false.
    end. 

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Pins_dlg Pins_dlg
ON WINDOW-CLOSE OF FRAME Pins_dlg /* Outstanding Statement by PIN */
DO:
  /*APPLY "END-ERROR":U TO SELF.*/
  RETURN NO-APPLY.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME beg_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL beg_Date Pins_dlg
ON LEAVE OF beg_Date IN FRAME Pins_dlg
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
ON RETURN OF beg_Date IN FRAME Pins_dlg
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


&Scoped-define SELF-NAME FL-Pin
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FL-Pin Pins_dlg
ON HELP OF FL-Pin IN FRAME Pins_dlg
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_PinName
  &SCOPED-DEFINE DISPLAY-MSG       no
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
  ASSIGN LH_PARENT           = SELF:FRAME
         LC_RETURN           = SELF:SCREEN-VALUE.
        /* LL_WORK = no.   */
  run Help\Persons0.w(true,"", Input-output Lc_Return).
  
  IF LC_RETURN <> "" THEN DO:
     ASSIGN self:SCREEN-VALUE = ENTRY(1,LC_RETURN).
     
     ASSIGN FL_Desc:SCREEN-VALUE = ENTRY(2,LC_RETURN).
     apply "Entry" to rd_options.
  END.
  APPLY "ENTRY" TO SELF.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FL-Pin Pins_dlg
ON LEAVE OF FL-Pin IN FRAME Pins_dlg
DO:
   assign {&self-name}.
   if trim(FL-Pin) <> "" then do:
        find persons where persons.pin = integer(FL-Pin) no-lock no-error.
        if not available persons then do:
             message "PIN Not Found !" view-as alert-box error.
             apply "help" to self.
             return no-apply.
           end.
        assign FL_Desc:screen-value = Persons.FirstName + " " + Persons.Father + " " + Persons.Family.
   end.
   else do: 
      assign FL_Desc:screen-value = "All Persons".
      message "Invalid PIN!" SKIP(1) view-as alert-box error.
      APPLY "HELP" TO SELF.
   end.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FL-Pin Pins_dlg
ON RETURN OF FL-Pin IN FRAME Pins_dlg
DO:
 assign {&self-name}.
   if trim(FL-Pin) <> "" then do:
        find persons where persons.pin = integer(FL-Pin:screen-value) no-error.
        if error-status:error then do:
             message "PIN Not Found !" view-as alert-box error.
             apply "help" to self.
           
         end.
      
       else 
         assign FL_Desc:screen-value = Persons.FirstName + ", " + Persons.Family.
         apply "Entry" to rd_options.
   end.
   else  
      assign FL_Desc:screen-value = "All Persons".
       return no-apply.         
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rd_Options
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rd_Options Pins_dlg
ON ENTRY OF rd_Options IN FRAME Pins_dlg
DO:
  display rd_options with frame pins_dlg.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rd_Options Pins_dlg
ON VALUE-CHANGED OF rd_Options IN FRAME Pins_dlg
DO:
  assign {&self-name}
         beg_Date:Hidden = (if rd_Options = 2 then false else true)
         end_Date:Hidden = (if rd_Options = 2 then false else true).
  if rd_Options = 2 then do:
     assign beg_Date = date(1,1,year(today))
            end_Date = today.
     display beg_Date end_Date with frame pins_dlg.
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
  DISPLAY FL-Pin FL_Desc rd_Options beg_Date end_Date 
      WITH FRAME Pins_dlg.
  ENABLE FL-Pin rd_Options beg_Date end_Date Btn_Print Btn_Cancel 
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
DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.

define variable D1 as character no-undo.
define variable D2 as character no-undo.
define variable thePin as character no-undo.

define variable cond1 as character no-undo.
define variable cond2 as character no-undo.
define variable cond3 as character no-undo.

define variable ScrD1 as character no-undo.
define variable ScrD2 as character no-undo.
define variable day1 as character no-undo.
define variable day2 as character no-undo.
define variable month1 as character no-undo.
define variable month2 as character no-undo.
define variable year1 as character no-undo.
define variable year2 as character no-undo.


DO WITH FRAME {&frame-name}:
    /* Set the report parameters: */
    
    assign ScrD1 = (IF rd_Options = 1 THEN STRING(TODAY) ELSE beg_Date:screen-value)
           ScrD2 = (IF rd_Options = 1 THEN "" ELSE end_Date:screen-value).
           
    assign day1 = substring(ScrD1,1,2)
           day2 = substring(ScrD2,1,2)
           month1 = substring(ScrD1,4,2)
           month2 = substring(ScrD2,4,2)
           year1 = substring(ScrD1,7,4)
           year2 = substring(ScrD2,7,4).
           
    assign D1 = month1 + "/" + day1 + "/" + year1
           D2 = month2 + "/" + day2 + "/" + year2.

    if rd_Options = 1 then
       myTitle = "Outstanding Balances".
    else
       myTitle = "Unpaid From " + ScrD1 + " To " + ScrD2.
 
    ASSIGN
        LC_RepLib = {&REP_LIB}
        LC_RepName = {&REP_NAME}
        LC_Title = {&Rep_Desc}
        LC_OtherParameters = 'myTitle = ' + myTitle + chr(10) + "Date1 = " + ScrD1 + CHR(10) + "Date2 = " + ScrD2.  /* String expression separated with CHR(10) ex: "SubTitle = testing" + chr(10) + "username = elie" ... */
        LI_Copies = 0. /* Set to 0 to enable the user to choose */
   
    ASSIGN
        LC_FilterType = "O".     /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
        if rd_Options = 1 then
           assign LC_Filter = 'UNPAID.PIN = ' +  trim(FL-Pin:SCREEN-VALUE) + ' AND UNPAID.Prm_Status = "U"'.
        else
           assign LC_Filter = 'UNPAID.PIN = ' +  trim(FL-Pin:SCREEN-VALUE) + ' AND ((UNPAID.DueDate >= ' + D1 + ' And UNPAID.DueDate <= ' + D2 + ') Or (UNPAID.Prm_Status <> "P" and UNPAID.Prm_Status <> "C" and UNPAID.DueDate <= ' + D2 + ') Or (UNPAID.Prm_Status = "P" and Unpaid.PaidDate >= ' + D1 + ' and UNPAID.PaidDate <= ' + D2 + '))'.
                            
     /* Call the report engine routine: */
    IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
       MESSAGE "Printing From:" SKIP(1)
               " - Library:" LC_RepLib SKIP
               " - Report:"  LC_RepName SKIP
               " - Filter:"  LC_Filter. 
    END.
   
    RUN util\r-print.w (LC_RepLib, LC_RepName, LC_Title, 
                        LC_FilterType, LC_Filter, 
                        LC_OtherParameters, LI_Copies).
END.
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
   assign beg_Date end_Date FL_Desc FL-Pin rd_Options.
    
   if (trim(beg_Date:screen-value) = "/  /" or beg_date > today or beg_date < today - 3600 ) and rd_Options = 2 then do:
     message "Pls. Enter a valid from date" view-as alert-box error.
     apply "entry" to beg_date .
     return "ERROR".
  end.

  if (trim(end_Date:screen-value) = "/  /" or end_date > today or end_date < beg_date ) and rd_Options = 2 then do:
     message "Pls. Enter a valid to date" view-as alert-box error.
     apply "entry" to end_date .
     return "ERROR".
  end.
    
  
    /* Assign all widgets on the form */
    
    assign FL-Pin
            rd_Options
            beg_Date
            end_Date.
   
end.
RETURN "".  

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


