&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: root\BldIndex.w
  Description: Build Persons Word Index
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\process.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRun.i}
&ENDIF
/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEF VAR LC_List      AS CHAR   NO-UNDO.
DEF VAR LC_First     AS CHAR   NO-UNDO.
DEF VAR LC_Father    AS CHAR   NO-UNDO.
DEF VAR LC_Family    AS CHAR   NO-UNDO.
DEF VAR LC_Maiden    AS CHAR   NO-UNDO.
DEF VAR LI_Hit       AS INT    NO-UNDO.
DEF VAR LC_HitList   AS CHAR   NO-UNDO.
DEF VAR LL_Person    AS LOG    NO-UNDO.
DEF VAR LL_Work      AS LOG    NO-UNDO.
DEF VAR LL_Halted    AS LOG    NO-UNDO.
DEF VAR LI_Work      AS INT    NO-UNDO.
DEF VAR LC_Work      AS CHAR   NO-UNDO.
DEF VAR i            AS INT    NO-UNDO.
DEF VAR LL_CanDoIt   AS LOG    NO-UNDO.
DEF VAR LI_OnFile    AS INT    NO-UNDO.
DEF VAR LI_Solved    AS INT    NO-UNDO.
DEF VAR LI_Done      AS INT    NO-UNDO.
DEF VAR LI_Unsolved  AS INT    NO-UNDO.
/* Progress Bar Variables */
DEF VAR PB_NRecords  AS INT          NO-UNDO.
DEF VAR PB_Total     AS INT          NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS PERSONS.PIN 
&Scoped-Define DISPLAYED-OBJECTS LC_Header LI_TotalRecs LI_NbrRead LD_Done ~
LC_Started LC_Ended LC_User 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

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

DEFINE VARIABLE LC_Ended AS CHARACTER FORMAT "X(16)":U 
     LABEL "Ended at" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.8 BY 1.1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "X(256)":U INITIAL "WARNING - This is a Lengthy Process" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 98.4 BY 1.19
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Started AS CHARACTER FORMAT "X(16)":U 
     LABEL "Started at" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_User AS CHARACTER FORMAT "X(256)":U 
     LABEL "User" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Done AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     LABEL "% Done" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.8 BY 1.05 TOOLTIP "% Done"
     BGCOLOR 7 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_NbrRead AS INTEGER FORMAT ">,>>>,>>9":U INITIAL 0 
     LABEL "#Processed" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.1
     BGCOLOR 7 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_TotalRecs AS INTEGER FORMAT ">,>>>,>>9":U INITIAL 0 
     LABEL "#Persons on File" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.8 BY 1.1 TOOLTIP "#Persons on File"
     BGCOLOR 7 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 98.4 BY 9.14.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     LC_Header AT ROW 1.24 COL 1.6 NO-LABEL
     LI_TotalRecs AT ROW 3.19 COL 29.8 COLON-ALIGNED
     LI_NbrRead AT ROW 4.43 COL 29.8 COLON-ALIGNED
     LD_Done AT ROW 4.43 COL 78 COLON-ALIGNED
     PERSONS.PIN AT ROW 6.81 COL 29.8 COLON-ALIGNED
          LABEL "PIN" FORMAT ">>>>>>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.1
          BGCOLOR 7 FGCOLOR 14 
     LC_Started AT ROW 8.05 COL 29.8 COLON-ALIGNED
     LC_Ended AT ROW 8.05 COL 78 COLON-ALIGNED
     LC_User AT ROW 9.19 COL 78 COLON-ALIGNED
     Btn_OK AT ROW 12.05 COL 31.8
     Btn_Cancel AT ROW 12.05 COL 59.4
     RECT-1 AT ROW 2.57 COL 1.6
     SPACE(1.19) SKIP(1.66)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Rebuilding Persons Word Index"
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
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN LC_Ended IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Header IN FRAME Dialog-Frame
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Started IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_User IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Done IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_NbrRead IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_TotalRecs IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PERSONS.PIN IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Rebuilding Persons Word Index */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Dialog-Frame
ON CHOOSE OF Btn_Cancel IN FRAME Dialog-Frame /* Cancel */
DO:
   IF SELF:LABEL = "Stop" THEN DO:
      LL_Halted = yes.
      RETURN NO-APPLY.
   END.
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
   RUN BuildIndex.
   ASSIGN  LC_Ended = STRING(TIME, "HH:MM:SS").
   DISPLAY LC_Ended
      WITH FRAME Dialog-Frame.
   ASSIGN Btn_Cancel:LABEL = "Done".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */
{incl\SnglMode.i}

RUN lib\CanDoIt.p  ("PERSONS", "BUILD-INDEX", OUTPUT LL_CanDoIt).
IF NOT LL_CanDoIt THEN DO:
   RUN SysLog IN DQ-LIB1 ("*** Unauthorized Attempt to Build Index ***").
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
   ASSIGN LC_User = GC_UserID.
   RUN enable_UI.
   LL_Work = no.
   MESSAGE "Sure you want to Re-Build Persons Index?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN LEAVE MAIN-BLOCK.
   ASSIGN LC_Header = "Building Persons Index".
   DISPLAY LC_Header
      WITH FRAME Dialog-Frame.
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BuildIndex Dialog-Frame 
PROCEDURE BuildIndex :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR lc_Names  AS CHAR NO-UNDO.
DEF VAR lc_Words  AS CHAR NO-UNDO.
DEF VAR lc_work   AS CHAR NO-UNDO.
DEF VAR lc_work1  AS CHAR NO-UNDO.
DEF VAR lc_IDCard AS CHAR NO-UNDO.
DEF VAR i         AS INT  NO-UNDO.

DO WITH FRAME Dialog-Frame:
   ASSIGN LI_NbrRead   = 0
          LL_Halted    = no.
   ASSIGN LC_Header = "Counting Persons/File, Please wait... it'll take around 2 minutes".
   DISPLAY LC_Header
      WITH FRAME Dialog-Frame.
   /* Count Records */
   {incl\DBCount.i &DB-TABLE     = "PERSONS" 
                   &WHERE-CLAUSE = " " 
                   &COUNTER      = "PB_Total"}
   ASSIGN LI_TotalRecs = PB_Total
          LC_Header    = "Rebuilding Word Index, Please wait... (or press Stop to Interrupt)".
   DISPLAY LC_Header LI_TotalRecs
      WITH FRAME Dialog-Frame.
   RUN SetProgressBar(0).
   RUN SysLog IN DQ-LIB1 ("Reindex - " + Trim(String(LI_TotalRecs,"->>>>>>>>>>9")) +
                          " Persons/File - Started.").
   
   FOR EACH PERSONS:

      PROCESS EVENTS.
      IF LL_Halted THEN DO:
         RUN ConfirmStop.
         IF LL_Halted THEN LEAVE.
      END.
       /* Start */
       IF PERSONS.STATUS_CODE = "7" THEN DO:  /* Double */
          lc_Words = "".
       END.
       ELSE DO: 
           IF PERSONS.Gender = "M" OR
              PERSONS.Gender = "F" THEN DO:
              ASSIGN LC_Words = ""
                     LC_Work  = "".
              RUN lib\adjtoken.p (PERSONS.FirstName, INPUT-OUTPUT LC_WORK).
              DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
                 ASSIGN LC_Words = LC_Words + " %1" + ENTRY(i, LC_WORK," ").
              END.
              IF TRIM(PERSONS.Father) = ""
                 THEN ASSIGN LC_Words = LC_Words + " %2_".
                 ELSE DO:
                         RUN lib\adjtoken.p (PERSONS.Father, INPUT-OUTPUT LC_WORK).
                         DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
                            ASSIGN LC_Words = LC_Words + " %2" + ENTRY(i, LC_WORK," ").
                         END.
                      END.
              RUN lib\adjtoken.p (PERSONS.Family, INPUT-OUTPUT LC_WORK).
              DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
                 ASSIGN LC_Words = LC_Words + " %3" + ENTRY(i, LC_WORK," ").
              END.
              IF TRIM(PERSONS.Maiden) <> "" THEN DO:
                 RUN lib\adjtoken.p (PERSONS.Maiden, INPUT-OUTPUT LC_WORK).
                 DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
                    ASSIGN LC_Words = LC_Words + " %3" + ENTRY(i, LC_WORK," ").
                 END.
              END.                                                            
              IF TRIM(PERSONS.ID_Card) <> "" THEN DO:
                 RUN lib\AdjIDCrd.p (PERSONS.ID_Card, INPUT-OUTPUT LC_IDCard).
                 ASSIGN LC_Words = LC_Words + " %I" + PERSONS.ID_Type + "%" + LC_IDCard.
              END.
              ASSIGN LC_Words = LC_Words +
                     " %D" + (IF Persons.DOB_Day > 0 THEN string(PERSONS.DOB_Day, "99") ELSE "_") +
                     " %M" + (IF Persons.DOB_Month > 0 THEN string(PERSONS.DOB_Month, "99") ELSE "_") +
                     " %Y" + (IF Persons.DOB_Year > 0 THEN string(PERSONS.DOB_Year, "9999") ELSE "_").
              IF TRIM(PERSONS.BA_Code) <> "" THEN
                 ASSIGN lc_Words = lc_Words + " %A" + PERSONS.BA_Code.
              IF PERSONS.Prof_Code > 0 THEN
                 ASSIGN lc_Words = lc_Words + 
                                   " %P" + trim(string(PERSONS.Prof_Code, ">>>>>9")).
           END.
           ELSE DO:                     
                 ASSIGN LC_Words = ""
                        LC_Work  = ""
                        LC_Names = PERSONS.FirstName + " " + PERSONS.Maiden.
                 RUN lib\adjtoken.p (LC_Names, INPUT-OUTPUT LC_WORK1).
                 DO i = 1 TO NUM-ENTRIES(LC_WORK1, " "):
                    LC_Work = "%1" + ENTRY(i, LC_WORK1, " ").
                    IF LOOKUP(LC_Work, LC_Words) = 0 THEN         /* Consider Token Once */
                       ASSIGN LC_Words = LC_Words + " " + LC_Work.
                 END. 
                 IF TRIM(PERSONS.ID_Card) <> "" THEN DO:
                    RUN lib\AdjIDCrd.p (PERSONS.ID_Card, INPUT-OUTPUT LC_IDCard).
                    ASSIGN LC_Words = LC_Words + " %IR%" + LC_IDCard.
                 END.
                 IF TRIM(PERSONS.BA_Code) <> "" THEN
                    ASSIGN LC_Words = LC_Words + " %A" + PERSONS.BA_Code.
           END.
               
           ASSIGN LC_Words = LC_Words + " $" + PERSONS.Gender.
          
           IF PERSONS.Status_Code = "8"           /* Black-listed */
              THEN ASSIGN LC_Words = LC_Words + " #B".
          
           IF CAN-FIND(FIRST AGENTS WHERE AGENTS.PIN = PERSONS.PIN) 
              THEN ASSIGN LC_Words = LC_Words + " #A".
          
           IF CAN-FIND(FIRST HOSPITAL WHERE HOSPITAL.PIN = PERSONS.PIN) OR
              PERSONS.Gender = "O" AND PERSONS.BA_Code = "HMC"
              THEN ASSIGN LC_Words = LC_Words + " #H".
    
           /* Profession Codes under Category 245 (245000 - 245999) 
                are reserved for Medical Doctors */
       
           IF CAN-FIND(FIRST DOCTORS WHERE DOCTORS.PIN = PERSONS.PIN) OR
              (PERSONS.Gender = "M" OR PERSONS.Gender = "F") AND 
              (PERSONS.Prof_Code >= 245000 AND PERSONS.Prof_Code <= 245999)
              THEN ASSIGN LC_Words = LC_Words + " #D".
       END.
       ASSIGN PERSONS.Word_index = lc_Words.  
      /* End */
      ASSIGN LI_NbrRead = LI_NbrRead + 1.
      DISPLAY LI_NbrRead
              LD_Done
              PERSONS.PIN
         WITH FRAME Dialog-Frame.
      RUN SetProgressBar(1).
   END.
   
   IF LL_Halted THEN DO:
      ASSIGN LC_Header = "Process was Interrupted by User".
   END.
   ELSE
      ASSIGN LC_Header = "Word Index Successfully Created".
   RUN SysLog IN DQ-LIB1 ("Reindex - " + LC_Header + " (" +
                          Trim(String(LI_NbrRead,">>>>>>>9")) + " Processed (" +
                          Trim(String(LD_Done,">>9.99 %")) + ") Done").
   DISPLAY LI_NbrRead LC_Header
           LD_Done
      WITH FRAME Dialog-Frame.
   
   RETURN  "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ConfirmStop Dialog-Frame 
PROCEDURE ConfirmStop :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   ASSIGN LL_Halted = no.
   MESSAGE "The Running Process was Halted!"  SKIP(1)
           "Sure you wish to STOP Processing?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm"
    UPDATE LL_Halted.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame _DEFAULT-ENABLE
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
  DISPLAY LC_Header LI_TotalRecs LI_NbrRead LD_Done LC_Started LC_Ended LC_User 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE PERSONS THEN 
    DISPLAY PERSONS.PIN 
      WITH FRAME Dialog-Frame.
  ENABLE Btn_OK Btn_Cancel 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Dialog-Frame 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Note: IF iIncrementValue = 0 Then Reser P-Bar to 0.
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.
DO WITH FRAME Dialog-Frame:
   IF iIncrementValue = 0 THEN
      ASSIGN /*chCtrlFrame:CONTROLS:ITEM(1):Value = 0*/
             PB_NRecords = 0
             LD_Done     = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue
             LD_Done     = ROUND((PB_NRecords * 100) / PB_Total, 2)
             /*chCtrlFrame:CONTROLS:ITEM(1):Value = (PB_NRecords * 100) / PB_Total*/.
   DISPLAY LD_Done
      WITH FRAME Dialog-Frame.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


