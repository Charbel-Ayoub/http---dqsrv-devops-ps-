&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------

        File: run_patch.w
 Description: running patch file
      Author: V. Ghobeira
     Created: january 4th, 2002
 ------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}


&SCOPED-DEFINE dir_name     PATCH\
&SCOPED-DEFINE file_name    PATCH.R

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {\dqprog\incl\UIBisRUN.i}
    RUN \dqprog\util\SesSetup.p.
&ENDIF

/* DEFINITIONS: *****************************************************/

DEF VAR LC_UserDir      AS CHAR                     NO-UNDO.
DEF VAR LC_RepName      AS CHAR                     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.
DEF VAR LC_RepTime      AS CHAR FORMAT "X(5)"  LABEL "Time" NO-UNDO.
DEF VAR LC_Fill         AS CHAR                     NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.
DEF VAR LC_Empty        AS CHAR NO-UNDO.
DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LI_Work         AS INT  NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LL_Started      AS LOG  NO-UNDO.
DEF VAR LL_Stopped      AS LOG  NO-UNDO.
DEF VAR LC_CAGC         AS CHAR NO-UNDO.
DEF VAR li_ver          AS INT  NO-UNDO.
/* Local Variable Definitions ---*/  

DEF VAR P_Filename  AS CHAR NO-UNDO.
DEF VAR LC_Filename AS CHAR NO-UNDO.
DEF VAR LC_HdrDate  AS CHAR NO-UNDO.
DEF VAR LC_AgcDesc  AS CHAR NO-UNDO.
def var lc_fullname as char no-undo.
DEF VAR LC_File     AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Bn_Process Btn_Cancel RECT-160 
&Scoped-Define DISPLAYED-OBJECTS LC_Agc LC_UserID LC_Station 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Process 
     LABEL "&Process":L 
     SIZE 14 BY 1.24.

DEFINE BUTTON Btn_Cancel DEFAULT 
     LABEL "Cancel":L 
     SIZE 14 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE LC_Agc AS CHARACTER FORMAT "X(256)":U 
     LABEL "Agency" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 46 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Station AS CHARACTER FORMAT "X(256)":U 
     LABEL "Station" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UserID AS CHARACTER FORMAT "X(256)":U 
     LABEL "User" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 26.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 47.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 62.4 BY 3.19
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-160
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 41 BY 2.14.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LC_Agc AT ROW 1.57 COL 15.4 COLON-ALIGNED
     LC_UserID AT ROW 2.76 COL 15.4 COLON-ALIGNED
     LC_Station AT ROW 2.76 COL 54.4 COLON-ALIGNED
     REP-MSG1 AT ROW 6 COL 14 COLON-ALIGNED
     Bn_Process AT ROW 7.91 COL 24 HELP
          "Print Report"
     Btn_Cancel AT ROW 7.91 COL 42
     RECT-1 AT ROW 1.24 COL 6
     RECT-160 AT ROW 7.43 COL 20
     "     Processing Patch" VIEW-AS TEXT
          SIZE 26 BY .95 AT ROW 4.81 COL 25
          BGCOLOR 15 FGCOLOR 1 
     SPACE(25.39) SKIP(4.52)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Patch Processing":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN LC_Agc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Station IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_UserID IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Patch Processing */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON ENTRY OF FRAME MAIN-FRAME /* Patch Processing */
DO:
    assign lc_fullname = "{&dir_name}{&file_name}".
    lc_file = search(lc_fullname).
    if lc_file <> ? then assign Bn_Process:sensitive = yes.
    else assign Bn_Process:sensitive = no.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Process
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Process MAIN-FRAME
ON CHOOSE OF Bn_Process IN FRAME MAIN-FRAME /* Process */
DO:
   {INCL\TM-ANYBT.I}
   ASSIGN {&LIST-2}.
   RUN ValidateData.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN REP-MSG1:HIDDEN  = no.
   ASSIGN REP-MSG1 = "".
   display REP-MSG1   WITH FRAME MAIN-FRAME.
   DISABLE {&LIST-2} Bn_Process WITH FRAME MAIN-FRAME.
   RUN ReportLogic.
   ASSIGN LL_Started = no.
   ENABLE {&LIST-2} WITH FRAME MAIN-FRAME. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
{INCL\TM-ANYBT.I}
   IF NOT LL_Started THEN RETURN.
   ASSIGN LL_Work = no.
   MESSAGE "Report is being Generated" SKIP(1)
           "You wish to Stop Printing?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     UPDATE LL_Work.
   IF NOT LL_WORK THEN RETURN NO-APPLY.
   ASSIGN LL_Stopped = yes.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
/* DO NOT CHANGE THIS CODE ************************/
ASSIGN LI_User     = GI_UserNo
       LC_UserID   = GC_UserID
       LC_Station  = GC_Station
       LC_UserDir  = GC_DIR
       P_Filename  = LC_RepName
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM")
       LC_Fill     = FILL("-", 130).

RUN lib\GetAgency.p (GC_AGENCY, no, OUTPUT LC_Agc).
LC_AgcDesc = LC_Agc + " AGENCY".

/* Report Housekeeping Code **********************************************/

FIND SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.

/* End of Report Housekeeping Code **************************************/

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = VOID-WIN.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  
   RUN enable_UI.
   RUN SET_COMBO.
   WAIT-FOR CHOOSE OF Btn_Cancel.
  
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN dq-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  DISPLAY LC_Agc LC_UserID LC_Station 
      WITH FRAME MAIN-FRAME.
  ENABLE Bn_Process Btn_Cancel RECT-160 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-FRAME 
PROCEDURE ErrorMsg :
/* -----------------------------------------------------------
  Purpose:
-------------------------------------------------------------*/
  {incl\ErrorMsg.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetVersion MAIN-FRAME 
PROCEDURE GetVersion :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER PI_VER AS INT NO-UNDO.
DO TRANSACTION 
   ON ERROR  UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR":
   FIND CODES WHERE CODES.TBL_NAME = "_PATCHES"
                AND CODES.CODE     = "_00000"    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      IF LOCKED CODES THEN RETURN "ERROR".
      CREATE CODES.
      ASSIGN CODES.TBL_NAME  = "_PATCHES"
             CODES.CODE      = "_00000"
             CODES.ENG_FULL  = "00000"
             CODES.ENG_Short = "Done"
             .
   END.
   PI_VER = INT(CODES.ENG_FULL).
   IF CODES.ENG_Short = "Done" THEN DO:
      PI_VER = PI_VER + 1.
      ASSIGN CODES.ENG_FULL  = string(PI_VER,"99999")
             CODES.ENG_Short = "Started".
      
   END.
   ELSE DO:
       IF CODES.Frn_Short = "Backup" THEN DO:
          MESSAGE "You have to restore your Database first".
          RETURN "error".
       END.
   END.
   RELEASE codes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE nop MAIN-FRAME 
PROCEDURE nop :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
return "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReportLogic MAIN-FRAME 
PROCEDURE ReportLogic :
/* -----------------------------------------------------------
   Purpose:
   ----------------------------------------------------------- */
/* REPORT LOGIC STARTS HERE ********************************** */

DEF VAR LC_CHOOSE    AS CHAR    NO-UNDO.
DEF VAR LC_RETURN    AS CHAR    NO-UNDO.

do with frame main-frame:
    ASSIGN REP-MSG1 = "Please Wait While Processing File........................................".
    display REP-MSG1   WITH FRAME MAIN-FRAME.

    assign lc_fullname = "{&dir_name}{&file_name}".
    lc_file = search(lc_fullname).
    if lc_file <> ? then do:
        RUN GetVersion(OUTPUT li_ver).
        IF RETURN-VALUE <> "" THEN RETURN "ERROR".
        ASSIGN REP-MSG1 = "".
        ASSIGN LL_Started = yes
               LL_Stopped = no.
        ASSIGN REP-MSG1:VISIBLE = NO.
        run value(lc_fullname) (li_ver, OUTPUT LC_RETURN).            
        if LC_RETURN <> "DONE" then DO:
           MESSAGE "Not Done: " LC_RETURN.
           return "error".
        END.
        RUN SetVersion(li_ver).
        IF RETURN-VALUE <> "" THEN DO:
           return "error".
        END.
        /*  ENABLE Bn_Process WITH FRAME MAIN-FRAME. */
        os-delete value(lc_fullname).
        IF OS-ERROR <> 0 THEN MESSAGE "OS-ERROR: " OS-ERROR.
        MESSAGE "Process Completed".
    end.        
    else do:
        message "Nothing To Process" view-as alert-box information.
        REP-MSG1:visible = no.
    end.
end.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetVersion MAIN-FRAME 
PROCEDURE SetVersion :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PI_VER AS INT NO-UNDO.
DO TRANSACTION 
   ON ERROR  UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR":
   FIND CODES WHERE CODES.TBL_NAME = "_PATCHES"
                AND CODES.CODE     = "_00000"    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      RETURN "ERROR".
   END.
   IF PI_VER <> INT(CODES.ENG_FULL) THEN DO:
      RETURN "ERROR".
   END.
   ASSIGN CODES.Frn_Short = ""
          CODES.ENG_Short = "Done".

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Set_Combo MAIN-FRAME 
PROCEDURE Set_Combo :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData MAIN-FRAME 
PROCEDURE ValidateData :
/* -----------------------------------------------------------
  Purpose:
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    RUN lib\CountUser.p (OUTPUT LI_Work).
    IF LI_Work > 0 THEN DO:
       MESSAGE "It is Required to Run this Process while" SKIP
               "No Other User is Working on the System."   SKIP
               "Please, Ask Users to Log-off then Retry."
          VIEW-AS ALERT-BOX INFORMATION.
       RETURN "ERROR".
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

