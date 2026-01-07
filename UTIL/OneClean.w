&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
  File: 
  Description: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\process.i}
&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ENDIF

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEF VAR LC_List      AS CHAR   NO-UNDO.
DEF VAR LL_Work      AS LOG    NO-UNDO.
DEF VAR LL_Halted    AS LOG    NO-UNDO.
DEF VAR LL_Done      AS LOG    NO-UNDO.
DEF VAR LI_Work      AS INT    NO-UNDO.
DEF VAR LC_Work      AS CHAR   NO-UNDO.
DEF VAR i            AS INT    NO-UNDO.
DEF VAR LL_CanDoIt   AS LOG    NO-UNDO.
DEF VAR LI_DoneOK    AS INT    NO-UNDO.
DEF VAR LC_FileName  AS CHAR   NO-UNDO.

/* SUBFYL Solution Using TEMP-TABLE */
DEF NEW SHARED TEMP-TABLE T-SUBFYL NO-UNDO
    FIELD  T-PIN        AS INT
    FIELD  T-SEQ        AS INT
    FIELD  T-PINACC     AS CHAR         /* List of SUBFYL.Sub_SerNo */
    INDEX  TPIN         IS UNIQUE PRIMARY  T-PIN T-SEQ DESCENDING.

DEF NEW SHARED STREAM DblStream.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_OK Btn_Cancel RECT-11 
&Scoped-Define DISPLAYED-OBJECTS LI_Total LI_NbrRead LI_Holder LI_Holder-2 ~
LC_Running LC_User LI_Done LD_PctDone LD_PctRem LI_Errors LC_Started ~
LC_Ended LC_PolicyHolder LC_PolicyHolder-2 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_PolicyHolder LC_PolicyHolder-2 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK 
     LABEL "Start" 
     SIZE 14 BY 1.14 TOOLTIP "Start Processing"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Ended AS CHARACTER FORMAT " X(16)":U 
     LABEL "Ended" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 4 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_PolicyHolder AS CHARACTER FORMAT "X(80)":U 
      VIEW-AS TEXT 
     SIZE 68.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PolicyHolder-2 AS CHARACTER FORMAT " X(80)":U 
      VIEW-AS TEXT 
     SIZE 68.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Running AS CHARACTER FORMAT " X(256)":U INITIAL " Cleaning Doubles..." 
      VIEW-AS TEXT 
     SIZE 97.6 BY 1
     BGCOLOR 15 FGCOLOR 9 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Started AS CHARACTER FORMAT " X(16)":U 
     LABEL "Started" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 4 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_User AS CHARACTER FORMAT "X(256)":U 
     LABEL "User" 
      VIEW-AS TEXT 
     SIZE 21.4 BY .62
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_PctDone AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
     LABEL "%Done" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 15 FGCOLOR 9 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_PctRem AS DECIMAL FORMAT " >>9.99 %":U INITIAL 100 
     LABEL "%Remaining" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 9 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_Done AS INTEGER FORMAT " >,>>>,>>9":U INITIAL 0 
     LABEL "#Done" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 15 FGCOLOR 9 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_Errors AS INTEGER FORMAT " >,>>>,>>9":U INITIAL 0 
     LABEL "#Errors" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 12 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_Holder AS INTEGER FORMAT ">>>>>>>>" INITIAL 0 
     LABEL "Copy PIN" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 4 .

DEFINE VARIABLE LI_Holder-2 AS INTEGER FORMAT ">>>>>>>>" INITIAL 0 
     LABEL "To PIN" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 4 .

DEFINE VARIABLE LI_NbrRead AS INTEGER FORMAT ">,>>>,>>9":U INITIAL 0 
     LABEL "#Subscriptions" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_Total AS INTEGER FORMAT ">,>>>,>>9":U INITIAL 0 
     LABEL "#Doubles" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 97.6 BY 7.33.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     LI_Total AT ROW 2.33 COL 13.6 COLON-ALIGNED
     LI_NbrRead AT ROW 2.33 COL 47.4 COLON-ALIGNED
     LI_Holder AT ROW 5.81 COL 13.6 COLON-ALIGNED
     LI_Holder-2 AT ROW 6.95 COL 13.6 COLON-ALIGNED
     Btn_OK AT ROW 8.14 COL 30
     Btn_Cancel AT ROW 8.14 COL 58.2
     LC_Running AT ROW 1.05 COL 2 NO-LABEL
     LC_User AT ROW 2.48 COL 75.2 COLON-ALIGNED
     LI_Done AT ROW 3.67 COL 13.6 COLON-ALIGNED
     LD_PctDone AT ROW 3.67 COL 47.4 COLON-ALIGNED
     LD_PctRem AT ROW 3.67 COL 82.2 COLON-ALIGNED
     LI_Errors AT ROW 4.86 COL 13.6 COLON-ALIGNED
     LC_Started AT ROW 4.86 COL 47.4 COLON-ALIGNED
     LC_Ended AT ROW 4.86 COL 82.2 COLON-ALIGNED
     LC_PolicyHolder AT ROW 5.81 COL 30 NO-LABEL
     LC_PolicyHolder-2 AT ROW 6.95 COL 30 NO-LABEL
     RECT-11 AT ROW 2.14 COL 2
     SPACE(0.59) SKIP(0.14)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Cleaning the Doubles List"
         DEFAULT-BUTTON Btn_OK.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN LC_Ended IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_PolicyHolder IN FRAME Dialog-Frame
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_PolicyHolder-2 IN FRAME Dialog-Frame
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Running IN FRAME Dialog-Frame
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Started IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_User IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_PctDone IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_PctRem IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Done IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Errors IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Holder IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Holder-2 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_NbrRead IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Total IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON END-ERROR OF FRAME Dialog-Frame /* Cleaning the Doubles List */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Cleaning the Doubles List */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Dialog-Frame
ON CHOOSE OF Btn_Cancel IN FRAME Dialog-Frame /* Cancel */
DO:
   IF SELF:LABEL = "Stop" THEN 
      LL_Halted = yes.
   ELSE
      APPLY "GO" TO FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* Start */
DO:
   ASSIGN Btn_OK:SENSITIVE = no
          Btn_Cancel:SENSITIVE = yes
          Btn_Cancel:LABEL = "Stop"
          LC_Started = STRING(TIME, "HH:MM:SS").
   DISPLAY LC_Started
      WITH FRAME Dialog-Frame.
   
   RUN CreateSubfylIndex.
   ASSIGN  LC_Ended = STRING(TIME, "HH:MM:SS").
   DISPLAY LC_Ended
      WITH FRAME Dialog-Frame.
   IF RETURN-VALUE = "ERROR" THEN DO:
      LC_Work = "Cleaning Doubles Process was Interrupted on SUBFYL Creation.".
      RUN SysLog IN DQ-LIB1 (LC_Work).
      RUN DBSysLog IN DQ-LIB1 ("DBL", "CleanDoubles", 90, LC_Work).
      ASSIGN Btn_Cancel:LABEL = "Cancel".
      APPLY "CHOOSE" TO Btn_Cancel.
      RETURN NO-APPLY.
   END.
   IF RETURN-VALUE = "NONE" THEN DO:
      ASSIGN Btn_Cancel:LABEL = "Cancel".
      APPLY "CHOOSE" TO Btn_Cancel.
      RETURN NO-APPLY.
   END.
   RUN CleanDoubles.
   ASSIGN  LC_Ended = STRING(TIME, "HH:MM:SS").
   DISPLAY LC_Ended
      WITH FRAME Dialog-Frame.
   IF RETURN-VALUE = "ERROR" THEN DO:
      LC_Work = "Cleaning Doubles Process was Interrupted.".
      RUN SysLog IN DQ-LIB1 (LC_Work).
      RUN DBSysLog IN DQ-LIB1 ("DBL", "CleanDoubles", 90, LC_Work).
      ASSIGN Btn_Cancel:LABEL = "Cancel".
      APPLY "CHOOSE" TO Btn_Cancel.
      RETURN NO-APPLY.
   END.
   ASSIGN Btn_OK:SENSITIVE = no
          Btn_Cancel:LABEL = "Done".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Holder
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Holder Dialog-Frame
ON HELP OF LI_Holder IN FRAME Dialog-Frame /* Copy PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_PolicyHolder
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\PINHelpD.i}
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Holder Dialog-Frame
ON LEAVE OF LI_Holder IN FRAME Dialog-Frame /* Copy PIN */
DO:
   ASSIGN {&SELF-NAME}.
   IF LI_Holder = 0 THEN DO:
      RETURN NO-APPLY.
   END.
   RUN lib\GetPName.p (LI_Holder, no, OUTPUT LC_PolicyHolder).
   DISPLAY LC_PolicyHolder
      WITH FRAME DIALOG-FRAME.
   IF RETURN-VALUE <> "" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Holder-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Holder-2 Dialog-Frame
ON HELP OF LI_Holder-2 IN FRAME Dialog-Frame /* To PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_PolicyHolder-2
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\PINHelpD.i}
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Holder-2 Dialog-Frame
ON LEAVE OF LI_Holder-2 IN FRAME Dialog-Frame /* To PIN */
DO:
   ASSIGN {&SELF-NAME}.
   IF LI_Holder-2 = 0 or li_holder = li_holder-2 THEN DO:
      RETURN NO-APPLY.
   END.
   RUN lib\GetPName.p (LI_Holder-2, no, OUTPUT LC_PolicyHolder-2).
   DISPLAY LC_PolicyHolder-2
      WITH FRAME DIALOG-FRAME.
   IF RETURN-VALUE <> "" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */
RUN lib\CanDoIt.p  ("OneClean", "VIEW", OUTPUT LL_CanDoIt).
IF NOT LL_CanDoIt THEN DO:
   MESSAGE "Sorry, but you're not Authorized to run this Process."
      VIEW-AS ALERT-BOX INFORMATION.
  &IF DEFINED(UIB_is_Running) EQ 0 &THEN
   RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
  &ENDIF
   RETURN.
END.

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   ASSIGN LC_User = GC_UserID.
   RUN enable_UI.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanDoubles Dialog-Frame 
PROCEDURE CleanDoubles :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
ASSIGN LI_Done   = 0
       LI_Errors = 0
       LC_FileName = GC_Dir + "Doubles.PRN".

OUTPUT STREAM DblStream TO VALUE(LC_FileName) NO-ECHO PAGED PAGE-SIZE 66.

INPUT FROM C:\IMS\CLEAN.TXT.
DEF VAR LC-GENDER AS CHAR NO-UNDO.

REPEAT:
    IMPORT DELIMITER " " li_holder li_holder-2.
   /*ASSIGN   LI_HOLDER =  12345678
          LI_HOLDER-2 =  125896587*/
    FIND Persons WHERE PERSONS.PIN = li_holder NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PERSONS THEN DO:
           LC_WORK =  "********* FAILED - ERROR : "  + STRING(LI_HOLDER) + " INVALID PIN **********".
           DISPLAY STREAM DblStream 
                "" SKIP(1)
                LC_Work       AT 15
                WITH FRAME ERR-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
            NEXT.
       END.
       ELSE DO WITH FRAME DIALOG-FRAME:
           ASSIGN  LC-GENDER = PERSONS.Gender
                   LC_POLICYHOLDER:SCREEN-VALUE = PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family .
      END.     
            
    FIND Persons WHERE PERSONS.PIN = li_holder-2 NO-LOCK NO-ERROR.
        IF NOT AVAILABLE PERSONS THEN DO:
           LC_WORK =  "********* FAILED - ERROR : INVALID PIN **********".
           DISPLAY STREAM DblStream 
                "" SKIP(1)
                LC_Work       AT 15
                WITH FRAME ERR-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
            NEXT.
         END.
         ELSE DO WITH FRAME DIALOG-FRAME:
                LC_POLICYHOLDER-2:SCREEN-VALUE  = PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family. 
         END.  
      
         IF PERSONS.Gender <> LC-GENDER  THEN DO: 
            LC_WORK =  "********* FAILED - ERROR **********".
           DISPLAY STREAM DblStream 
                "" SKIP(1)
                LC_Work       AT 15
                WITH FRAME ERR-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
            NEXT.
         END.
 
    RUN util\CleanDbl.p (li_holder, li_holder-2, OUTPUT LL_Done).
    IF NOT LL_Done THEN DO:
       ASSIGN LC_Work = "********* FAILED - ERROR [" + RETURN-VALUE + "] **********".
       DISPLAY STREAM DblStream 
               "" SKIP(1)
               LC_Work       AT 15
          WITH FRAME ERR-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
       ASSIGN LI_Errors = LI_Errors + 1.
       LC_Work = "Replacing PIN: " + TRIM(STRING(li_holder,">>>>>>>9")) + 
                              " by PIN: " + TRIM(STRING(li_holder-2,">>>>>>>9")) + 
                              " has FAILED!".
       RUN DBSysLog IN DQ-LIB1 ("DBL", "CleanFailed", 91, LC_Work).
       RUN SysLog IN DQ-LIB1 (LC_Work).
    END.
    ELSE DO:
       ASSIGN LI_DoneOK = LI_DoneOK + 1
              LC_Work = "PIN: " + TRIM(STRING(li_holder,">>>>>>>9")) + 
                              " is DOUBLE and was REPLACED by PIN: " + 
                              TRIM(STRING(li_holder-2,">>>>>>>9")).
       RUN DBSysLog IN DQ-LIB1 ("DBL", "DblCleaned", 81, LC_Work).
       RUN SysLog IN DQ-LIB1 (LC_Work).
    END.
    ASSIGN LI_Done = LI_Done + 1
           LD_PctDone = ROUND((LI_Done * 100) / LI_Total,2)
           LD_PctRem  = 100 - LD_PctDone.
    DISPLAY LI_Done LI_Errors LD_PctDone LD_PctRem
       WITH FRAME Dialog-Frame. 
END.
OUTPUT STREAM DblStream CLOSE.
LC_Work = TRIM(STRING(LI_Total, ">>>>>>9")) + " Doubles were Processed - " +
                       TRIM(STRING(LI_DoneOK,">>>>>>9")) + " were OK and " +
                       TRIM(STRING(LI_Errors,">>>>>>9")) + " Failed.".
RUN DBSysLog IN DQ-LIB1 ("DBL", "CleanDoubles", 90, LC_Work).
RUN SysLog IN DQ-LIB1 (LC_Work).

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ConfirmStop Dialog-Frame 
PROCEDURE ConfirmStop :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   ASSIGN LL_Work = no
          LL_Halted = yes.
   MESSAGE "The Running Process was Halted!"  SKIP(1)
           "Sure you wish to STOP Processing?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm"
    UPDATE LL_Work.
    IF NOT LL_Work THEN
       ASSIGN LL_Halted = no.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateSubfylIndex Dialog-Frame 
PROCEDURE CreateSubfylIndex :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR TNB AS INT NO-UNDO.

DO WITH FRAME Dialog-Frame:
    ASSIGN LI_Total   = 0
           LC_Running = "Counting Doubles to Process, Please Wait...".
    DISPLAY LC_Running
       WITH FRAME Dialog-Frame.
  /*  FOR EACH DOUBLES WHERE DOUBLES.NewPIN > 0 
                       AND DOUBLES.IsUpdated = no
                       AND DOUBLES.PIN <> DOUBLES.NewPIN NO-LOCK:
        ASSIGN LI_Total = LI_Total + 1.
        DISPLAY LI_Total
           WITH FRAME Dialog-Frame.
    END.
    IF LI_Total = 0 THEN DO:
       MESSAGE "All Solved Cases were Updated." SKIP(1)
               "    I have nothing to do!"
          VIEW-AS ALERT-BOX INFORMATION.
       RETURN "NONE".
    END.*/
    ASSIGN LI_NbrRead = 0
           LC_Running = "Creating Subscriptions Index, Please Wait...".
    DISPLAY LC_Running
       WITH FRAME Dialog-Frame.
    MAIN-LOOP:
    FOR EACH SUBFYL FIELDS (SUBFYL.Acc_PIN SUBFYL.Sub_SerNo) WHERE SUBFYL.Acc_PIN > 0 NO-LOCK:
        PROCESS EVENTS.
        IF LL_Halted THEN DO:
           RUN ConfirmStop.
           IF LL_Halted THEN LEAVE MAIN-LOOP.
        END.
        ASSIGN LI_NbrRead = LI_NbrRead + 1.
        DISPLAY LI_NbrRead
           WITH FRAME Dialog-Frame.
        FIND FIRST T-SUBFYL WHERE T-SUBFYL.T-PIN = SUBFYL.Acc_PIN NO-ERROR.
        IF NOT AVAILABLE T-SUBFYL THEN DO:
           CREATE T-SUBFYL.
           ASSIGN T-SUBFYL.T-PIN    = SUBFYL.Acc_PIN
                  T-SUBFYL.T-SEQ    = 1   
                  T-SUBFYL.T-PINACC = TRIM(STRING(SUBFYL.Sub_SerNo,"->>>>>>>>9")).
        END.
        ELSE IF LENGTH(T-SUBFYL.T-PINACC) > 30000 then DO:
                Tnb = T-SUBFYL.T-SEQ + 1.   
                CREATE T-SUBFYL.
                ASSIGN T-SUBFYL.T-PIN    = SUBFYL.Acc_PIN
                       T-SUBFYL.T-SEQ    = Tnb   
                       T-SUBFYL.T-PINACC = TRIM(STRING(SUBFYL.Sub_SerNo,"->>>>>>>>9")).
             END.
             ELSE DO:
                ASSIGN T-SUBFYL.T-PINACC = T-SUBFYL.T-PINACC + "," +
                                           TRIM(STRING(SUBFYL.Sub_SerNo,"->>>>>>>>9")).
             END.
    END.
    IF LL_Halted THEN 
       ASSIGN LC_Running = "Process was Interrupted by User.".
    ELSE
       ASSIGN LC_Running = "Subscriptions Index Successfully Created.".
    DISPLAY LC_Running
       WITH FRAME Dialog-Frame.
    IF LL_Halted THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame  _DEFAULT-DISABLE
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
  HIDE FRAME Dialog-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame  _DEFAULT-ENABLE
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
  DISPLAY LI_Total LI_NbrRead LI_Holder LI_Holder-2 LC_Running LC_User LI_Done 
          LD_PctDone LD_PctRem LI_Errors LC_Started LC_Ended LC_PolicyHolder 
          LC_PolicyHolder-2 
      WITH FRAME Dialog-Frame.
  ENABLE Btn_OK Btn_Cancel RECT-11 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

