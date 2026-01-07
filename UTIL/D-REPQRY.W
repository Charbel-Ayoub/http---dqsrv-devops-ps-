&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME DIALOG-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS DIALOG-WIN 
/*------------------------------------------------------------------------
       File: util\D-RepQry.w
    Purpose: Create a New REPQUERY record.
 Parameters: INPUT  P_REP-NAME
             INPUT  P_QUERY-VALUES
             OUTPUT P_Saved        Logical.
     Author: Nabil J. Salloum
    Created: August 24, 1996

  ------------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {\dqprog\incl\sysvar.i "NEW" "GLOBAL"}
    {\dqprog\incl\UIBisRUN.i}
    RUN \dqprog\util\SesSetup.p.
    DEF VAR P_REP-NAME     AS CHAR INIT "UNITS" NO-UNDO.
    DEF VAR P_QUERY-VALUES AS CHAR INIT ""      NO-UNDO.
    DEF VAR P_SAVED        AS LOG  INIT no      NO-UNDO.
    DEF VAR P_Query        AS INT               NO-UNDO.
 &ELSE
    {\dqprog\incl\sysvar.i}
    DEF INPUT  PARAMETER P_REP-NAME     AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER P_QUERY-VALUES AS CHAR NO-UNDO.
    DEF OUTPUT PARAMETER P_SAVED        AS LOG  NO-UNDO.
    DEF OUTPUT PARAMETER P_Query        AS INT  NO-UNDO.
 &ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_WORK AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME DIALOG-WIN

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_Query_Hdr LL_Is_Shared LC_Query_Desc ~
Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LC_Rep_Name LI_Query_Seq LC_Query_Hdr ~
LL_Is_Shared LL_Is_Protected LC_Query_Desc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LC_Query_Hdr LL_Is_Shared LL_Is_Protected ~
LC_Query_Desc 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 16.8 BY 1.14 TOOLTIP "Cancel"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "Save Query":L 
     SIZE 16.8 BY 1.14 TOOLTIP "Save Query"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_Query_Desc AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 100 BY 4.43
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LC_Query_Hdr AS CHARACTER FORMAT "X(60)" 
     LABEL "Header" 
     VIEW-AS FILL-IN 
     SIZE 99.6 BY 1.05
     FGCOLOR 1 FONT 4.

DEFINE VARIABLE LC_Rep_Name AS CHARACTER FORMAT "X(20)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 35 BY 1.05 TOOLTIP "Report Name"
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LI_Query_Seq AS INTEGER FORMAT ">>>>9" INITIAL 0 
     LABEL "Query no" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LL_Is_Protected AS LOGICAL INITIAL no 
     LABEL "Protected":L 
     VIEW-AS TOGGLE-BOX
     SIZE 13.8 BY .86 TOOLTIP "Activate to protect Overwritting Query by other Users."
     FGCOLOR 1 FONT 4.

DEFINE VARIABLE LL_Is_Shared AS LOGICAL INITIAL yes 
     LABEL "Shared":L 
     VIEW-AS TOGGLE-BOX
     SIZE 11.2 BY .86 TOOLTIP "Activate to make this Query Public"
     FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME DIALOG-WIN
     LC_Rep_Name AT ROW 1.19 COL 9 COLON-ALIGNED NO-LABEL
     LI_Query_Seq AT ROW 1.19 COL 95.2 COLON-ALIGNED
     LC_Query_Hdr AT ROW 2.29 COL 2 HELP
          "Query Header" DEBLANK  AUTO-RETURN 
     LL_Is_Shared AT ROW 3.52 COL 11 HELP
          "Check Box to make this Query Public."
     LL_Is_Protected AT ROW 3.52 COL 36.8 HELP
          "Protect Query from being Overwritten by other users?"
     LC_Query_Desc AT ROW 5.29 COL 10.6 HELP
          "Query Description" NO-LABEL
     Btn_OK AT ROW 10 COL 38.2 HELP
          "Save Query and Exit"
     Btn_Cancel AT ROW 10 COL 61 HELP
          "Abort and Exit"
     "Report:" VIEW-AS TEXT
          SIZE 8.4 BY .71 AT ROW 1.48 COL 2.4
     "Description:" VIEW-AS TEXT
          SIZE 14.8 BY .71 AT ROW 4.48 COL 2.2
     SPACE(94.79) SKIP(6.18)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Saving Report Query":L
         DEFAULT-BUTTON Btn_OK CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX DIALOG-WIN
                                                                        */
ASSIGN 
       FRAME DIALOG-WIN:SCROLLABLE       = FALSE.

/* SETTINGS FOR EDITOR LC_Query_Desc IN FRAME DIALOG-WIN
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_Query_Hdr IN FRAME DIALOG-WIN
   ALIGN-L 2                                                            */
/* SETTINGS FOR FILL-IN LC_Rep_Name IN FRAME DIALOG-WIN
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Query_Seq IN FRAME DIALOG-WIN
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_Is_Protected IN FRAME DIALOG-WIN
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Is_Shared IN FRAME DIALOG-WIN
   2                                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX DIALOG-WIN
/* Query rebuild information for DIALOG-BOX DIALOG-WIN
     _Options          = "NO-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX DIALOG-WIN */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK DIALOG-WIN
ON CHOOSE OF Btn_OK IN FRAME DIALOG-WIN /* Save Query */
DO:
   DEF VAR LI_Seq  AS INT  NO-UNDO.
   IF LC_Query_Hdr = "" THEN DO:
      APPLY "ENTRY" TO LC_Query_Hdr.
      RETURN NO-APPLY.
   END.
   Assign {&LIST-2}.
   DO TRANSACTION:
      /* Check if Meanwhile someone else has created a Query */
      FIND LAST REPQUERY WHERE REPQUERY.Rep_Name = LC_Rep_Name 
                            NO-LOCK NO-ERROR.      
      IF AVAILABLE REPQUERY 
         THEN LI_Seq = REPQUERY.Query_Seq + 1.
         ELSE LI_Seq = 1.
      IF LI_Query_Seq <> LI_Seq
         THEN Assign LI_Query_Seq = LI_Seq
                     LI_Seq = 0.
     
      CREATE REPQUERY.
      Assign REPQUERY.Rep_Name        = LC_Rep_Name
             REPQUERY.Query_Seq       = LI_Query_Seq
             REPQUERY.Query_Hdr       = LC_Query_Hdr
             REPQUERY.Is_Shared       = LL_Is_Shared
             REPQUERY.Is_Protected    = LL_Is_Protected
             REPQUERY.Query_Desc      = LC_Query_Desc
             REPQUERY.Query_Values    = P_QUERY-VALUES
             REPQUERY.Created_By_User = GI_UserNo
             REPQUERY.Date_Created    = TODAY
             REPQUERY.Last_Used_Date  = TODAY
             REPQUERY.Last_Used_Time  = string(TIME, "HH:MM:SS")
             REPQUERY.Last_User       = GI_UserNo
             P_Saved                  = yes
             P_Query                  = LI_Query_Seq.
   END.
   RUN SYSLOG IN DQ-LIB1 ("Query: " + LC_Rep_Name + "-" + 
                                      string(LI_Query_Seq) + " Created.").
   IF LI_Seq = 0 THEN DO:
      DISPLAY LI_Query_Seq
         WITH FRAME DIALOG-WIN.
      {\dqprog\incl\Message.i "QR7002"}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Query_Hdr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Query_Hdr DIALOG-WIN
ON LEAVE OF LC_Query_Hdr IN FRAME DIALOG-WIN /* Header */
DO:
   Assign {&SELF-NAME}.
   IF {&SELF-NAME} = "" THEN DO:
      MESSAGE "Field is Mandatory.".
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Is_Protected
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Is_Protected DIALOG-WIN
ON RETURN OF LL_Is_Protected IN FRAME DIALOG-WIN /* Protected */
DO:
  {\dqprog\incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Is_Shared
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Is_Shared DIALOG-WIN
ON RETURN OF LL_Is_Shared IN FRAME DIALOG-WIN /* Shared */
DO:
  {\dqprog\incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Is_Shared DIALOG-WIN
ON VALUE-CHANGED OF LL_Is_Shared IN FRAME DIALOG-WIN /* Shared */
DO:
   Assign {&SELF-NAME}.
   IF NOT LL_Is_Shared
      THEN Assign LL_Is_Protected = yes
                  LL_Is_Protected:SCREEN-VALUE = "yes"
                  LL_Is_Protected:SENSITIVE = no.
      ELSE LL_Is_Protected:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK DIALOG-WIN 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
Assign LC_Rep_Name = P_Rep-Name
       P_Saved     = no.
FIND LAST REPQUERY WHERE REPQUERY.Rep_Name = LC_Rep_Name NO-LOCK NO-ERROR.
IF AVAILABLE REPQUERY 
   THEN LI_Query_Seq = REPQUERY.Query_Seq + 1.
   ELSE LI_Query_Seq = 1.
       
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN enable_UI.
  WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI DIALOG-WIN _DEFAULT-DISABLE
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
  HIDE FRAME DIALOG-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI DIALOG-WIN _DEFAULT-ENABLE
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
  DISPLAY LC_Rep_Name LI_Query_Seq LC_Query_Hdr LL_Is_Shared LL_Is_Protected 
          LC_Query_Desc 
      WITH FRAME DIALOG-WIN.
  ENABLE LC_Query_Hdr LL_Is_Shared LC_Query_Desc Btn_OK Btn_Cancel 
      WITH FRAME DIALOG-WIN.
  {&OPEN-BROWSERS-IN-QUERY-DIALOG-WIN}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


