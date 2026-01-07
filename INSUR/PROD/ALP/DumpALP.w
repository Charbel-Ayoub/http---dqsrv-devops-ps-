&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg

/* Temp-Table and Buffer definitions                                    */
DEFINE NEW SHARED TEMP-TABLE T-ORDTRN NO-UNDO LIKE ORDTRN.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
{incl\sysvar.i}
{incl\getprog.i}

&SCOPED-DEFINE MENU_RUN     yes

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ELSE
&IF "{&MENU_RUN}" = "yes" &THEN
{incl\process.i}
&ENDIF
&ENDIF

&SCOPED-DEFINE MODULE        "DumpALP"
&SCOPED-DEFINE REP_NAME      
&SCOPED-DEFINE REP_DESC      
&SCOPED-DEFINE PATH_NAME     "insur\prod\alp"
&SCOPED-DEFINE PROG_NAME     "DumpALP.W"
&SCOPED-DEFINE REP_TEMP       
&SCOPED-DEFINE REP_LIB        
&SCOPED-DEFINE FRAME-NAME     "Main-Dlg"

&SCOPED-DEFINE DOCUMENTS-DIR "_DOCUMENTS-DIR"
/*&scoped-define Caps-List      LC_Product
&SCOPED-DEFINE Main-update-frame       Main-Dlg*/


/* Local Variable Definitions ---  */ 
DEF VAR DirName             AS CHAR NO-UNDO.
DEF VAR LC_IMP_D            AS CHAR NO-UNDO.
DEF VAR LL_WORK             AS LOG  NO-UNDO.
DEF VAR LL_Stopped          AS LOG  NO-UNDO.
DEF VAR LL_Started          AS LOG  INIT NO NO-UNDO.

DEF STREAM T-STREAM.

DEF TEMP-TABLE TT_Info NO-UNDO
    FIELD Product               LIKE POLCOM.Product
    FIELD Policy                LIKE POLCOM.Policy_No
    FIELD ClientName            AS   CHAR 
    FIELD ClientPin             LIKE POLCOM.PIN
    FIELD AgtCode               LIKE POLCOM.Agt_Code
    FIELD AgtName               AS   CHAR
    FIELD FirstInception        LIKE POLCOM.FirstInception
    FIELD Expiry                LIKE POLCOM.Expiry
    FIELD Irrevocable           AS   CHAR 
    FIELD Collector             LIKE POLCOM.Col_Code
    FIELD Cur                   LIKE POLCOM.Cur_Code
    FIELD SOP                   AS   DEC
    FIELD Loan                  AS   DEC

    
    INDEX Policy_Index          Policy  ASC.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS btn_generate Btn_Cancel RECT-92 
&Scoped-Define DISPLAYED-OBJECTS FC_HDR LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON btn_generate 
     LABEL "Generate" 
     SIZE 15 BY 1.14.

DEFINE VARIABLE FC_HDR AS CHARACTER FORMAT "X(256)":U INITIAL "Dump ALP Contracts" 
     VIEW-AS FILL-IN 
     SIZE 31.2 BY 1.05
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Generate Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 78.2 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Today AS CHARACTER FORMAT "X(10)":U 
     LABEL "As At" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-92
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 78.8 BY 2.24.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     FC_HDR AT ROW 1.67 COL 26.4 COLON-ALIGNED NO-LABEL
     LC_Today AT ROW 3.95 COL 8.2
     LC_Status AT ROW 6.19 COL 4.4 NO-LABEL
     btn_generate AT ROW 8.19 COL 27
     Btn_Cancel AT ROW 8.19 COL 47.4
     RECT-92 AT ROW 3.33 COL 4.2
     SPACE(3.79) SKIP(5.04)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Dump ALP Contracts"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-ORDTRN T "NEW SHARED" NO-UNDO ims ORDTRN
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN FC_HDR IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       FC_HDR:READ-ONLY IN FRAME Main-Dlg        = TRUE.

/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Today IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Dump ALP Contracts */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Dump ALP Contracts */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Dump ALP Contracts */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
  IF NOT LL_Started THEN RETURN.
  ASSIGN LL_Work = NO.
  MESSAGE "Do you wish to stop Generating the report?"
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        UPDATE LL_Work.

  IF NOT LL_WORK THEN RETURN NO-APPLY.

  ASSIGN LL_Stopped = YES
         LL_Started = NO.

  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME btn_generate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL btn_generate Main-Dlg
ON CHOOSE OF btn_generate IN FRAME Main-Dlg /* Generate */
DO:
    FOR EACH TT_Info:
        DELETE TT_Info.
    END.
           
    RUN Generate.

    ASSIGN LL_Started = NO
           LL_Stopped = NO.

    RUN DumpAll.

    ASSIGN Btn_Cancel:LABEL = "Close"                                                                     
           LC_Status:SCREEN-VALUE = "Dump File was Created Under " + DirName + "\Kynetic" + STRING(DAY(TODAY),"99")
                                                                             + STRING(MONTH(TODAY),"99") 
                                                                             + STRING(YEAR(TODAY),"9999")     
                                                                             + ".TXT".                                             
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN Initialize.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.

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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg  _DEFAULT-DISABLE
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
  HIDE FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpAll Main-Dlg 
PROCEDURE DumpAll :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
ASSIGN LC_IMP_D = DirName + "\Kynetic" 
                          + STRING(DAY(TODAY),"99")
                          + STRING(MONTH(TODAY),"99") 
                          + STRING(YEAR(TODAY),"9999")     
                          + ".TXT".

OUTPUT STREAM T-STREAM TO VALUE(LC_IMP_D).  

EXPORT STREAM T-STREAM DELIMITER "|"
                    "Client Name"
                    "Client PIN"
                    "Agent Code"
                    "Agent Name"  
                    "Product"
                    "Policy"
                    "Effective Date"
                    "Expiry Date"
                    "Irrevocable"
                    "Collector"
                    "C/Y"
                    "SOP"
                    "Available For Loan".
                       
FOR EACH TT_Info NO-LOCK :
    EXPORT STREAM T-Stream DELIMITER "|"
        TT_Info.ClientName
        TT_Info.ClientPIN
        TT_Info.AgtCode
        TT_Info.AgtName
        TT_Info.Product
        TT_Info.Policy
        STRING(TT_Info.FirstInception,"99/99/9999")
        STRING(TT_Info.Expiry,"99/99/9999")
        TT_Info.Irrevocable
        TT_Info.Collector
        TT_Info.Cur
        TT_Info.SOP
        TT_Info.Loan.                                
END.

OUTPUT STREAM T-STREAM CLOSE.

OUTPUT TO C:\IMS\PRODUCT.TXT.

IF GL_Develop THEN DO:
    FOR EACH TT_Info USE-INDEX Policy_index NO-LOCK:
        EXPORT TT_Info.
    END.
END.

OUTPUT CLOSE.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg  _DEFAULT-ENABLE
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
  DISPLAY FC_HDR LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE btn_generate Btn_Cancel RECT-92 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate Main-Dlg 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:
-------------------------------------------------------------------------------*/
DEF VAR LC_Name         AS CHAR NO-UNDO.
DEF VAR LC_AgtName      AS CHAR NO-UNDO.
DEF VAR LC_Irrevocable  AS CHAR NO-UNDO.
DEF VAR LC_Prog         AS CHAR NO-UNDO.
DEF VAR LC_ACCKEY       AS CHAR NO-UNDO.
DEF VAR LD_SOP          AS DEC  NO-UNDO.
DEF VAR LD_CASHVALUE    AS DEC  NO-UNDO. 
DEF VAR LD_AVIALBLE     AS DEC  NO-UNDO.
DEF VAR i               AS INT  NO-UNDO.

DO WITH  FRAME Main-Dlg:

    RUN SetProgressBar(0).

    ASSIGN LL_Started = YES.  

    FOR EACH PRODUCT WHERE ALProduct    
                       AND ULProduct NO-LOCK,
        EACH POLCOM WHERE POLCOM.Rec_Type                 = "1"                 
                      AND POLCOM.Product                  = PRODUCT.Product                  
                      AND INDEX("ILA",POLCOM.Status_Code) > 0 NO-LOCK:  
        

        FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
        IF AVAIL PERSONS THEN
            ASSIGN  LC_Name = {incl\FullName.i}.
        ELSE
            LC_Name = "-".

        FIND AGENTS WHERE AGENTS.Agt_Code = POLCOM.Agt_Code NO-LOCK NO-ERROR.
        IF AVAIL AGENTS THEN DO:
            FIND PERSONS WHERE PERSONS.PIN = AGENTS.PIN NO-LOCK NO-ERROR.
            IF AVAIL PERSONS THEN 
                ASSIGN  LC_AgtName = {incl\FullName.i}.
            ELSE
                LC_AgtName = "-".
        END.

        FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
        IF AVAIL SMAALP THEN
            ASSIGN LC_Irrevocable = STRING(SMAALP.benfcvbl).
        ELSE
            ASSIGN LC_Irrevocable = "-".

        ASSIGN LC_Prog   = "insur\Prod\ALp\Transactions\GET_sop.p"
               LC_ACCKEY = TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)) + "/".

        RUN VALUE(GetProgram(LC_Prog, gl_develop))(POLCOM.POL_SERNO,LC_ACCKEY, "0", TODAY, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE,OUTPUT LD_AVIALBLE).

        CREATE TT_Info.

        ASSIGN  TT_Info.Product        = TRIM(POLCOM.Product) 
                TT_Info.Policy         = POLCOM.Policy_No
                TT_Info.ClientName     = LC_Name
                TT_Info.ClientPin      = POLCOM.PIN
                TT_Info.AgtCode        = POLCOM.Agt_Code
                TT_Info.AgtName        = LC_AgtName
                TT_Info.FirstInception = POLCOM.FirstInception
                TT_Info.Expiry         = POLCOM.Expiry
                TT_Info.Irrevocable    = LC_Irrevocable
                TT_Info.Collector      = POLCOM.Col_Code
                TT_Info.Cur            = POLCOM.Cur_Code 
                TT_Info.SOP            = LD_SOP
                TT_Info.Loan           = LD_AVIALBLE.
        
        PROCESS EVENTS.
        IF LL_Stopped THEN RETURN "".

        RUN SetProgressBar(1).
        /*
        IF i = 1 THEN LEAVE.
        i = i + 1.
        */
    END. /*FOR EACH*/ 
END.


RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Initialize Main-Dlg 
PROCEDURE Initialize :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-DLG:
   
    RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_IMP_D).
    IF RETURN-VALUE <> "" THEN RETURN "ERROR".
    
    ASSIGN DirName  = LC_IMP_D + "\insur".

    ASSIGN LC_Today:SCREEN-VALUE = STRING(TODAY,"99/99/9999"). 
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Main-Dlg 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR PB_NRecords                 AS INT.
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.

DO WITH FRAME Main-Dlg:
   IF iIncrementValue = 0 THEN
      ASSIGN LC_STATUS   = "Wait..."
             PB_NRecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue.
      
  /* IF PB_NRecords MODULO 5 = 0 THEN DO:*/
      LC_STATUS = LC_STATUS + ">".
      DISPLAY LC_STATUS.
      IF LENGTH(LC_STATUS) > 50 THEN 
         LC_STATUS = "".
   /*END.*/
      
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

