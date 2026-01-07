&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS C-Win 
{incl\sysvar.i}

&SCOPED-DEFINE MENU_RUN     yes

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ELSE
&IF "{&MENU_RUN}" = "yes" &THEN
{incl\process.i}
&ENDIF
&ENDIF

CREATE WIDGET-POOL.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME F-main

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Cancel lc_Product li_policy BTN_Run 
&Scoped-Define DISPLAYED-OBJECTS lc_Product li_policy 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR C-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 15 BY 1.14.

DEFINE BUTTON BTN_Run 
     LABEL "Run" 
     SIZE 15 BY 1.14.

DEFINE VARIABLE lc_Product AS CHARACTER FORMAT "X(4)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN 
     SIZE 8.2 BY 1 NO-UNDO.

DEFINE VARIABLE li_policy AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Policy_no" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME F-main
     Btn_Cancel AT ROW 1.91 COL 31.2
     lc_Product AT ROW 2 COL 11.8 COLON-ALIGNED
     li_policy AT ROW 3.86 COL 11.6 COLON-ALIGNED
     BTN_Run AT ROW 3.86 COL 31.2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 80 BY 16.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW C-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "Statement By Product/Policy#"
         HEIGHT             = 5.48
         WIDTH              = 58.4
         MAX-HEIGHT         = 26.33
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.33
         VIRTUAL-WIDTH      = 160
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW C-Win
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME F-main
                                                                        */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
THEN C-Win:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON END-ERROR OF C-Win /* Statement By Product/Policy# */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON WINDOW-CLOSE OF C-Win /* Statement By Product/Policy# */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel C-Win
ON CHOOSE OF Btn_Cancel IN FRAME F-main /* Cancel */
DO:
  run local-exit.
end.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BTN_Run
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BTN_Run C-Win
ON CHOOSE OF BTN_Run IN FRAME F-main /* Run */
DO:
DEF VAR LC_STATUS AS CHAR NO-UNDO.
DEF VAR LC_WORK   AS CHAR NO-UNDO.
RUN CREATE-OUTPUT.
if trim(return-value) = "" then do:
   LC_WORK = "C:\IMS\SubByPol.txt.".
   MESSAGE "Successful termination".
   RUN util\ViewFilD.w (LC_WORK).
end.
else do:
   apply "entry" to lc_product in frame f-main.
end.
RETURN "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME lc_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL lc_Product C-Win
ON LEAVE OF lc_Product IN FRAME F-main /* Product */
DO:
     ASSIGN {&SELF-NAME}.
     lc_product:screen-value = caps(lc_product). 
     if trim(lc_product) = "" then do: 
     RETURN NO-APPLY.
     end.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME li_policy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL li_policy C-Win
ON LEAVE OF li_policy IN FRAME F-main /* Policy_no */
DO:
       ASSIGN {&SELF-NAME}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK C-Win 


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
&IF "{&MENU_RUN}" = "yes" &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Create-Output C-Win 
PROCEDURE Create-Output :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME F-MAIN:
    def var lc_type   as char    no-undo.
    def var lc_status as char    no-undo.
    DEFINE VARIABLE LI_Counter  AS INTEGER    NO-UNDO.
    def var ld_TotalU like subfyl.fc_total no-undo init 0.
    def var ld_TotalP like subfyl.fc_total no-undo init 0.
    
    Find first SUBFYL WHERE SUBFYL.PRODUCT = lc_product
                      AND SUBFYL.POLICY_NO = li_policy NO-LOCK no-error.
         if not available subfyl then do:
            message "invalid Product/Policy_no." view-as alert-box.
            return "error".
         end.           
    find polcom where polcom.pol_serno = subfyl.pol_serno no-lock no-error.           
    find currency where currency.cur_code = polcom.cur_code no-lock no-error.           
    
    output to c:\ims\SubByPol.txt PAGED PAGE-SIZE 82.
    display  "     " skip (10) 
             "Statement for: " polcom.PolicyName no-label format "x(40)" 
             "Date :" at 80 today format "99/99/9999"
    
             skip 
             "Product:"     Polcom.product no-label 
             "  Policy_no:" polcom.Policy_no no-label
            WITH FRAME ZZZ DOWN STREAM-IO WIDTH 200.                  
    FOR EACH SUBFYL WHERE SUBFYL.PRODUCT = lc_product
                      AND SUBFYL.POLICY_NO = li_policy no-lock
                      by  subfyl.issued :
        case subfyl.sub_status:
            when "W" then ld_totalU = ld_totalU + subfyl.fc_total.
            when "U" then ld_totalU = ld_totalU + subfyl.fc_total.
            when "P" then ld_totalP = ld_totalP + subfyl.fc_total.
        end case.    
    
        find codes where codes.Tbl_Name = "_sub-Types"  
                     and codes.code = subfyl.sub_type no-lock no-error.
        assign lc_type = Codes.Eng_Full. 
        find codes where codes.Tbl_Name = "_sub-Status"  
                     and codes.code = subfyl.sub_status no-lock no-error.
        
        assign lc_Status = Codes.Eng_Full. 
        DISPLAY  subfyl.Endors_No lc_type format "x(15)" subfyl.Issued subfyl.Inception subfyl.Expiry 
                 subfyl.FC_Total Cur_Short COLumn-LABEL "Currency" lc_status format "x(22)"
                WITH FRAME XXX DOWN STREAM-IO WIDTH 200.
        LI_Counter = LI_Counter + 1.
       
        IF LI_Counter = 64 THEN DO:
            LI_Counter = 0.
            DISPLAY " " SKIP (10).
        END.
    END.        
    display "    Total   Paid =" ld_totalp no-label skip
            "      ''  UnPaid =" ld_totalU no-label
            with frame yyy down stream-io width 200.

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI C-Win  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
  THEN DELETE WIDGET C-Win.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI C-Win  _DEFAULT-ENABLE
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
  DISPLAY lc_Product li_policy 
      WITH FRAME F-main IN WINDOW C-Win.
  ENABLE Btn_Cancel lc_Product li_policy BTN_Run 
      WITH FRAME F-main IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-F-main}
  VIEW C-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE local-exit C-Win 
PROCEDURE local-exit :
/* -----------------------------------------------------------
  Purpose:  Starts an "exit" by APPLYing CLOSE event, which starts "destroy".
  Parameters:  <none>
  Notes:    If activated, should APPLY CLOSE, *not* dispatch adm-exit.   
-------------------------------------------------------------*/
   APPLY "CLOSE":U TO THIS-PROCEDURE.
   
   RETURN.
       
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

