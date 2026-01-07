&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\group\medgulf\GrpMBSI.w
  Description: Group Member Coverages
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE-NAME      "AGTMEMBER"

&IF DEFINED(UIB_is_Running) EQ 0 &THEN

DEF INPUT PARAM cAction     AS CHAR NO-UNDO.
DEF INPUT PARAMETER  iNbr   AS INT NO-UNDO.
DEF INPUT PARAM dFirstDate  AS DATE FORMAT "99/99/9999" NO-UNDO.
DEF INPUT PARAM cHeader     AS CHAR NO-UNDO.
DEF INPUT PARAM cLabel      AS CHAR NO-UNDO.

DEF INPUT-OUTPUT PARAM cList AS CHAR NO-UNDO.

&ELSE

DEF VAR cAction     AS CHAR INIT "Add" NO-UNDO.
DEF VAR iNbr        AS INT  INIT 7 NO-UNDO.
DEF VAR dFirstDate  AS DATE INIT 02/29/2000 FORMAT "99/99/9999" NO-UNDO.
DEF VAR cHeader     AS CHAR INIT " This is a Test List " NO-UNDO.
DEF VAR cLabel      AS CHAR INIT " Sum Insured/USD " NO-UNDO.
DEF VAR cList       AS CHAR INIT "1500,1600,1700,1800" NO-UNDO.


{incl\UIBisRun.i}

&ENDIF

DEF TEMP-TABLE T-SIList 
  FIELD SerNo  AS INT 
  FIELD dDate  AS DATE FORMAT "99/99/9999"
  FIELD cData  AS DEC FORMAT ">>>,>>>,>>9" .
  
/* Local Variable Definitions ---                                       */

DEF VAR LL_Save    AS LOG NO-UNDO.
DEF VAR LL_Stopped AS LOG NO-UNDO.
DEF VAR LL_Add     AS LOG NO-UNDO.
DEF VAR LL_Edit    AS LOG NO-UNDO.
DEF VAR LL_Del     AS LOG NO-UNDO.
DEF VAR LL_Work    AS LOG NO-UNDO.

DEF VAR iSerNo   AS INT NO-UNDO.

DEF VAR dLastDate AS DATE FORMAT "99/99/9999" NO-UNDO.

DEF VAR Choice AS LOG NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-SIList

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW SerNo dDate cData   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW cData   
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-SIList
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-SIList.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-SIList
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-SIList


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cHdr B_Help B_Done MAIN-BRW 
&Scoped-Define DISPLAYED-OBJECTS cHdr 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u.bmp":U
     IMAGE-DOWN FILE "icons/new_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/new_h.bmp":U
     LABEL "Add" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u.bmp":U
     IMAGE-DOWN FILE "icons/del_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/del_h.bmp":U
     LABEL "Delete" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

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

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "icons/save_u.bmp":U
     IMAGE-DOWN FILE "icons/save_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/save_h.bmp":U
     LABEL "Save" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE cHdr AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 56.2 BY 2.86
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33 BY 1.62.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-SIList SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _FREEFORM
  QUERY MAIN-BRW DISPLAY
      SerNo   LABEL " List Ser No " 
      dDate   LABEL "   Date   List " FORMAT "99/99/9999"
      cData   LABEL " Sum Insured/USD "  FORMAT ">>>,>>>,>>9" WIDTH 40 
    
    ENABLE 
      cData
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 70 BY 7.29 ROW-HEIGHT-CHARS .71.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     cHdr AT ROW 1.14 COL 2.2 NO-LABEL
     B_Add AT ROW 1.38 COL 61.2
     B_Delete AT ROW 1.38 COL 67
     B_Save AT ROW 1.38 COL 74.6
     B_Help AT ROW 1.38 COL 81.2
     B_Done AT ROW 1.38 COL 87.2
     MAIN-BRW AT ROW 4.52 COL 3
     RECT-145 AT ROW 1.19 COL 60.4
     SPACE(0.59) SKIP(9.61)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Sum Insureds List".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW B_Done MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       cHdr:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-SIList.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Sum Insureds List */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-FRAME
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
  
  DEF VAR LL_RowID AS ROWID NO-UNDO.

  FIND LAST T-SIList NO-ERROR.
  IF NOT AVAIlABLE T-SIList THEN iSerNo = 1.
  ELSE DO:
    iSerNo = T-SIList.SerNo + 1.
    dLastDate = T-SIList.dDate.
  END.  
  
  dLastDate = dFirstDate.
  RUN LIB\AddMonth.p(12 * (iSerNo - 1),INPUT-OUTPUT dLastDate).
      
  CREATE T-SIList.
  ASSIGN
    T-SIList.SerNo = iSerNo
    T-SIList.dDate = (IF iSerNo = 1 THEN dFirstDate ELSE dLastDate)
    T-SIList.cData = 0 
    LL_RowID = ROWID(T-SIList)
    LL_Save  = FALSE.

  {&OPEN-QUERY-MAIN-BRW}  
  REPOSITION MAIN-BRW TO ROWID LL_ROWID.
  APPLY "ENTRY" TO cDATA IN BROWSE MAIN-BRW.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-FRAME
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
  
 MESSAGE "Sure You Want To Delete This Record ?"
    VIEW-AS ALERT-BOX QUESTION BUTTON Yes-No UPDATE Choice.
    
  CASE Choice :
    
    WHEN TRUE THEN DO:
       
      IF AVAILABLE T-SIList THEN DO:
        LL_Save = FALSE.
        FIND CURRENT T-SIList EXCLUSIVE-LOCK .
        DELETE T-SIList.
    
        {&OPEN-QUERY-MAIN-BRW}
      END.
    END.
    WHEN FALSE THEN RETURN NO-APPLY.
  END.    
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF NOT LL_Save THEN DO:
       MESSAGE "Data Not Saved" SKIP(1)
               "Do You Want To Save It ?" 
            VIEW-AS ALERT-BOX QUESTION BUTTON YES-NO UPDATE choice.
       CASE choice:
           WHEN TRUE THEN APPLY "CHOOSE" TO B_Save.
           WHEN FALSE THEN RETURN.
       END CASE.
   END.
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


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-FRAME
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
  cList = "".
  
  FOR EACH T-SIList:
    cList = cList + "," + REPLACE(TRIM(STRING(T-SIList.cData,">>>,>>>,>>9.99")),",","").
  END.
  ASSIGN
    cList   = SUBSTRING(cList,2) 
    LL_Save = TRUE.
  
  message cList.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  APPLY "ENTRY" TO cDATA IN BROWSE MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ROW-LEAVE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  
  FIND CURRENT T-SIList.

   IF T-SIList.cDATA <> DEC(cData:SCREEN-VALUE IN BROWSE MAIN-BRW) THEN DO:
     ASSIGN
       LL_Save = FALSE
       T-SIList.cDATA = DEC(TRIM(cData:SCREEN-VALUE IN BROWSE MAIN-BRW)).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  
  IF cAction <> "View" AND AVAILABLE T-SIList THEN DO:

    ASSIGN
      B_Save:SENSITIVE   = LL_Edit 
      B_Delete:SENSITIVE = LL_Del.
    
  END.  
  ELSE DO:

    ASSIGN
      B_Save:SENSITIVE   = FALSE 
      B_Delete:SENSITIVE = FALSE.
    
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
   cHdr:SCREEN-VALUE = cHeader.

   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   WAIT-FOR CHOOSE OF B_Done.
   
END.
RUN disable_UI.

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
  DISPLAY cHdr 
      WITH FRAME MAIN-FRAME.
  ENABLE cHdr B_Help B_Done MAIN-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

  DEF VAR iEntries AS INT NO-UNDO.
  DEF VAR i        AS INT NO-UNDO.
  
  DO WITH FRAME MAIN-FRAME :
    
    RUN util\SesSetup.p.
    RUN lib\CanDoIt.p ({&MODULE-NAME}, "RUN", OUTPUT LL_Work).
    IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
    END.

    RUN lib\CanDoIt.p ({&MODULE-NAME}, "Add", OUTPUT LL_Add).
    RUN lib\CanDoIt.p ({&MODULE-NAME}, "Save", OUTPUT LL_Edit).
    RUN lib\CanDoIt.p ({&MODULE-NAME}, "Delete", OUTPUT LL_Del).
    
    ASSIGN
      LL_Save   = TRUE
      dLAstDate = dFirstDate
      iEntries  = NUM-ENTRIES(cList) 
      cData:LABEL IN BROWSE MAIN-BRW = cLabel.
    
    DO i = 1 TO iNbr:
      
      FIND LAST T-SIList NO-ERROR.
      IF NOT AVAIlABLE T-SIList THEN iSerNo = 1.
      ELSE DO:
        iSerNo = T-SIList.SerNo + 1.
        dLastDate = T-SIList.dDate.
      END.  

      dLastDate = dFirstDate.
      RUN LIB\AddMonth.p(12 * (i - 1),INPUT-OUTPUT dLastDate).
      
      CREATE T-SIList.
      ASSIGN
        T-SIList.SerNo = iSerNo
        T-SIList.dDate = (IF i = 1 THEN dFirstDate ELSE dLastDate).
        
      IF i > iEntries THEN DO:
          T-SIList.cData = 0.
      END.
      ELSE DO:
          T-SIList.cData = DEC(TRIM(ENTRY(i,cList,","))).
      END.

    END.
    
    IF cAction <> "View" THEN DO:
      ASSIGN
        B_Add:SENSITIVE = LL_Add
        cData:READ-ONLY IN BROWSE MAIN-BRW = FALSE. 
    END.
    ELSE DO:
      ASSIGN
        B_Add:SENSITIVE = FALSE
        cData:READ-ONLY IN BROWSE MAIN-BRW = TRUE.
    END.    
  END.
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE StopProcess MAIN-FRAME 
PROCEDURE StopProcess :
DO WITH FRAME MAIN-FRAME:
   LL_Stopped = no.
   MESSAGE "ATTENTION" GC_UserID + "," SKIP(1)
           "This will STOP the Process and" SKIP
           "  Delete All Extracted Data." SKIP(1)
           "Sure you want to Stop this Process?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Stopped.
    IF LL_Stopped THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

