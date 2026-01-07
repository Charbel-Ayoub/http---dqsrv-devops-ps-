&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: KYNPersist.w
  Description: Kynetic Persistancy Analysis Reports
       Author: HAVATIAN SEBOUH
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\DQ-LOOKUP.i}
{incl\Dialog.i}
{incl\GetProg.i}
{insur\prod\alp\KYNCVRS.I}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE MODULE       KYNPERS
&SCOPED-DEFINE REP_NAME     "KYNPERS"
&SCOPED-DEFINE REP_DESC     "Kynetic Persistency Analysis"
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "INSUR\LETTERS\SNA\Letters.prl" 
&SCOPED-DEFINE PROG_NAME    "KYNPersist.w"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "INSUR\LETTERS\SNA\Letters.prl"
&SCOPED-DEFINE DOCUMENTS-DIR "_DOCUMENTS-DIR"



{INCL\MAKEREP.I}

/* Local Variable Definitions ---                                       */
DEF VAR PB_NRecords         AS INT  NO-UNDO.
DEF VAR LC_Work             AS CHAR NO-UNDO.

DEF VAR c_systempath        AS CHAR NO-UNDO.
DEF VAR LC_string           AS CHAR NO-UNDO.
DEF VAR LC_TDate            AS CHAR INIT "" NO-UNDO.

DEF STREAM T-STREAM.

DEF TEMP-TABLE T-INFO NO-UNDO
    FIELD UWYear            AS INT
    FIELD Age               AS INT
    FIELD New-BD            AS INT
    FIELD ReNew-BD          AS INT
    FIELD New-CN            AS INT
    FIELD ReNew-CN          AS INT
    FIELD InForce           AS INT
    
    INDEX MainIndex  UWYear Age ASC.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS SEL-prod LD_Date Btn_Generate Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS SEL-prod LD_Date Lc_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LD_Date 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Generate 
     LABEL "Generate" 
     SIZE 15 BY 1.14.

DEFINE BUTTON Btn_Print 
     LABEL "Print..." 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE Lc_Status AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 90.8 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "As at" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 98.4 BY 11.24.

DEFINE VARIABLE SEL-prod AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 17 BY 6.67
     FGCOLOR 1  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     SEL-prod AT ROW 2.52 COL 12.6 HELP
          "Units where User have Access" NO-LABEL
     LD_Date AT ROW 2.76 COL 39.6 COLON-ALIGNED DEBLANK 
     Btn_Generate AT ROW 11.05 COL 26.6
     Btn_Print AT ROW 11.05 COL 43.6 HELP
          "Generate Report"
     Btn_Cancel AT ROW 11.05 COL 59.6
     Lc_Status AT ROW 9.71 COL 6.4 NO-LABEL
     RECT-2 AT ROW 1.43 COL 2.6
     "Scope" VIEW-AS TEXT
          SIZE 7.6 BY .62 AT ROW 1.14 COL 5
     "Product" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 1.86 COL 12.8
          FONT 4
     SPACE(79.39) SKIP(10.51)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Kynetic Persistency Analysis"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
   Custom                                                               */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Print IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Lc_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LD_Date IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       SEL-prod:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "HELP-RUN".

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Kynetic Persistency Analysis */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Kynetic Persistency Analysis */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Kynetic Persistency Analysis */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Generate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Generate Main-Dlg
ON CHOOSE OF Btn_Generate IN FRAME Main-Dlg /* Generate */
DO:
    RUN SetProgressBar(0).
    RUN ValidateForm.
    IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.

    RUN Generate.    
    RUN Dump_Recs.
    MESSAGE "File was dumped under " + c_systempath + "\KYNPersist-" + LC_TDate + ".txt".

    FIND FIRST T-INFO NO-LOCK NO-ERROR.
    IF AVAIL T-INFO THEN
        ASSIGN Btn_Print:SENSITIVE = YES
               LC_Status:SCREEN-VALUE = "Generated Report: " + {&REP_DESC}.
    ELSE
        ASSIGN LC_Status:SCREEN-VALUE = "No Records Generated!".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Print... */
DO:
   RUN SetProgressBar(0).
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.

   RUN PrintRep.
   ASSIGN LC_Work = "Generated Report: " + {&REP_DESC}
          Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint...".
   APPLY "ENTRY" TO BTN_CANCEL.
   RUN SysLog IN DQ-LIB1 (LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Date Main-Dlg
ON LEAVE OF LD_Date IN FRAME Main-Dlg /* As at */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-prod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-prod Main-Dlg
ON HELP OF SEL-prod IN FRAME Main-Dlg
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.  
  
  ASSIGN LH_PARENT           = SELF:FRAME
         LC_RETURN           = SELF:LIST-ITEMS
         LH_PARENT:SENSITIVE = NO
         LC_RETURN = IF TRIM(LC_Return) = "" THEN "" ELSE LC_RETURN.

  RUN HELP\Alpprod-Sel.w(FALSE, INPUT-OUTPUT LC_RETURN).
                                
  ASSIGN LH_PARENT:SENSITIVE = YES.
  IF LC_RETURN <> ? THEN DO:
     ASSIGN SELF:LIST-ITEMS = IF LC_RETURN = "" THEN " " ELSE LC_RETURN            
            SEL-PROD        = ENTRY(1,LC_RETURN).
  END.
                                
  DISPLAY SEL-prod
     WITH FRAME MAIN-dlg. 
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

ASSIGN LD_Date = TODAY
       SEL-prod:LIST-ITEMS = "*".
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Dump_Recs Main-Dlg 
PROCEDURE Dump_Recs :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE VARIABLE LCTDATE AS CHARACTER  NO-UNDO.

 RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT c_systempath).
 IF RETURN-VALUE <> "" THEN RETURN "ERROR".

ASSIGN lc_TDate = REPLACE(STRING(TODAY,"99/99/9999"),"/","-").

OUTPUT STREAM T-STREAM TO VALUE(c_systempath + "\KYNPersist-" + lc_TDate + ".txt").

EXPORT STREAM T-STREAM DELIMITER ","
                   "U/W Year"
                   "Age"
                   "New - BD"
                   "Renew - BD"
                   "New - CN"
                   "Renew - CN"
                   "In Force".

FOR EACH T-INFO:
    EXPORT STREAM T-stream DELIMITER ","        
        T-INFO.UWYear
        T-INFO.Age
        T-INFO.New-BD
        T-INFO.ReNew-BD
        T-INFO.New-CN
        T-INFO.ReNew-CN
        T-INFO.InForce.
END.

OUTPUT STREAM T-STREAM CLOSE. 

RETURN "".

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
  DISPLAY SEL-prod LD_Date Lc_Status 
      WITH FRAME Main-Dlg.
  ENABLE SEL-prod LD_Date Btn_Generate Btn_Cancel 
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
------------------------------------------------------------------------------*/
DEF VAR LI_New-BD       AS INT  NO-UNDO.
DEF VAR LI_ReNew-BD     AS INT  NO-UNDO.
DEF VAR LI_New-CN       AS INT  NO-UNDO.
DEF VAR LI_ReNew-CN     AS INT  NO-UNDO.
DEF VAR LI_InForce      AS INT  NO-UNDO.
DEF VAR I               AS INT  NO-UNDO.
DEF VAR LI_Time         AS INT  NO-UNDO.
DEF VAR LI_Year         AS INT  NO-UNDO.

DEF BUFFER B-POLCOM FOR POLCOM.
EMPTY TEMP-TABLE T-INFO.
                                
DO WITH FRAME MAIN-DLG:  
    ASSIGN LI_Time = TIME.
    FOR EACH PRODUCT WHERE PRODUCT.ALProduct 
                       AND CAN-DO(SEL-PROD:LIST-ITEMS,PRODUCT.PRODUCT) NO-LOCK,
        EACH POLCOM WHERE POLCOM.Rec_Type = "1"
                      AND POLCOM.Product   = PRODUCT.Product NO-LOCK,
        EACH SMAALP WHERE SMAALP.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:

        /* Next if Born Dead */
        IF POLCOM.Status_Code = "B" THEN NEXT.

        /* Next if Cancelled the same date of FirstInception */
        IF (POLCOM.Status_Code = "C" AND POLCOM.FirstInception = POLCOM.Status_Date) THEN NEXT.
        
        /* Find Insured Age */
        FIND ALPINS WHERE ALPINS.Pol_SerNo = POLCOM.Pol_SerNo
                      AND ALPINS.PIN       = POLCOM.InsPIN NO-LOCK NO-ERROR.
        IF NOT AVAIL ALPINS THEN NEXT.        
                
                           
        /* ILA Contracts */
        IF LOOKUP(POLCOM.Status_Code,"I,L,A") > 0 THEN DO:
            DO LI_Year = POLCOM.Und_Yr TO YEAR(LD_Date):
                FIND T-INFO WHERE T-INFO.UWYear = LI_Year
                              AND T-INFO.Age    = ALPINS.InsAge - (YEAR(LD_Date) - LI_Year) NO-LOCK NO-ERROR.

                IF YEAR(POLCOM.FirstInception) = LI_Year THEN DO:
                    ASSIGN LI_New-CN   = 1
                           LI_ReNew-CN = 0
                           LI_New-BD   = 1
                           LI_ReNew-BD = 0.
                END.
                ELSE DO:
                    ASSIGN LI_New-CN   = 0
                           LI_ReNew-CN = 1
                           LI_New-BD   = 0
                           LI_ReNew-BD = 1.
                END.

                ASSIGN LI_Inforce = 1.

                IF AVAIL T-INFO THEN DO:
                    ASSIGN T-INFO.New-BD    = T-INFO.New-BD   + LI_New-BD
                           T-INFO.ReNew-BD  = T-INFO.ReNew-BD + LI_ReNew-BD
                           T-INFO.New-CN    = T-INFO.New-CN   + LI_New-CN
                           T-INFO.ReNew-CN  = T-INFO.ReNew-CN + LI_ReNew-CN
                           T-INFO.InForce   = T-INFO.InForce  + LI_InForce.
                END.
                ELSE DO:
                    CREATE T-INFO.
                    ASSIGN T-INFO.UWYear    = LI_Year
                           T-INFO.Age       = ALPINS.InsAge - (YEAR(LD_Date) - LI_Year)
                           T-INFO.New-BD    = LI_New-BD
                           T-INFO.ReNew-BD  = LI_ReNew-BD
                           T-INFO.New-CN    = LI_New-CN
                           T-INFO.ReNew-CN  = LI_ReNew-CN
                           T-INFO.InForce   = LI_InForce.
                END.
            END.

            ASSIGN i = i + 1.
        END.
        ELSE DO: /* All Contracts Different than ILA */
            DO LI_Year = POLCOM.Und_Yr TO YEAR(LD_Date):
                FIND T-INFO WHERE T-INFO.UWYear = LI_Year
                              AND T-INFO.Age    = ALPINS.InsAge - (YEAR(LD_Date) - LI_Year) NO-LOCK NO-ERROR.


                IF YEAR(POLCOM.FirstInception) = LI_Year THEN DO:
                    ASSIGN LI_New-CN   = 1
                           LI_ReNew-CN = 0
                           LI_New-BD   = 1
                           LI_ReNew-BD = 0
                           LI_Inforce  = 1.
                END.
                ELSE DO:
                    IF LI_Year < YEAR(POLCOM.Status_Date) THEN DO: /* In Force */
                        ASSIGN LI_New-CN   = 0
                               LI_ReNew-CN = 1
                               LI_New-BD   = 0
                               LI_ReNew-BD = 1
                               LI_Inforce  = 1.
                    END.
                    ELSE DO:
                        ASSIGN LI_New-CN   = 0
                               LI_ReNew-CN = 0
                               LI_New-BD   = 0
                               LI_ReNew-BD = 1
                               LI_Inforce  = 0.
                    END.
                END.
                
                IF AVAIL T-INFO THEN DO:
                    ASSIGN T-INFO.New-BD    = T-INFO.New-BD   + LI_New-BD
                           T-INFO.ReNew-BD  = T-INFO.ReNew-BD + LI_ReNew-BD
                           T-INFO.New-CN    = T-INFO.New-CN   + LI_New-CN
                           T-INFO.ReNew-CN  = T-INFO.ReNew-CN + LI_ReNew-CN
                           T-INFO.InForce   = T-INFO.InForce  + LI_InForce.
                END.
                ELSE DO:
                    CREATE T-INFO.
                    ASSIGN T-INFO.UWYear    = LI_Year
                           T-INFO.Age       = ALPINS.InsAge - (YEAR(LD_Date) - LI_Year)
                           T-INFO.New-BD    = LI_New-BD
                           T-INFO.ReNew-BD  = LI_ReNew-BD
                           T-INFO.New-CN    = LI_New-CN
                           T-INFO.ReNew-CN  = LI_ReNew-CN
                           T-INFO.InForce   = LI_InForce.
                END.
            END.
                        
            ASSIGN i = i + 1.
        END.
        /*MESSAGE POLCOM.Product POLCOM.Policy_No POLCOM.Und_Yr.*/
        RUN SetProgressBar(1).        
        /*IF GL_Develop AND i = 100 THEN LEAVE.*/
    END.
    IF GL_Develop THEN DO:
        RUN Dump_Recs.
        MESSAGE STRING(TIME - LI_Time , "HH:MM:SS").
    END.
END.                               

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OldGenerate Main-Dlg 
PROCEDURE OldGenerate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*
DEF VAR LI_New-BD       AS INT  NO-UNDO.
DEF VAR LI_ReNew-BD     AS INT  NO-UNDO.
DEF VAR LI_New-CN       AS INT  NO-UNDO.
DEF VAR LI_ReNew-CN     AS INT  NO-UNDO.
DEF VAR LI_InForce      AS INT  NO-UNDO.
DEF VAR I               AS INT  NO-UNDO.
DEF VAR LI_Time         AS INT  NO-UNDO.

DEF BUFFER B-POLCOM FOR POLCOM.
EMPTY TEMP-TABLE T-INFO.
                                
DO WITH FRAME MAIN-DLG:  
    ASSIGN LI_Time = TIME.
    FOR EACH PRODUCT WHERE ALProduct 
                       AND CAN-DO(SEL-PROD:LIST-ITEMS,PRODUCT.PRODUCT) NO-LOCK,
        EACH POLCOM WHERE POLCOM.Rec_Type = "1"
                      AND POLCOM.Product   = PRODUCT.Product NO-LOCK,
        EACH SMAALP WHERE SMAALP.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:

        /* Next if Born Dead */
        IF POLCOM.Status_Code = "B" THEN NEXT.

        /* Next if Cancelled the same date of FirstInception */
        IF (POLCOM.Status_Code = "C" AND POLCOM.FirstInception = POLCOM.Status_Date) THEN NEXT.
        
        /* Find Insured Age */
        FIND ALPINS WHERE ALPINS.Pol_SerNo = POLCOM.Pol_SerNo
                      AND ALPINS.PIN       = POLCOM.InsPIN NO-LOCK NO-ERROR.
        IF NOT AVAIL ALPINS THEN NEXT.        
                

        /* All Contracts */        
        IF YEAR(POLCOM.FirstInception) = YEAR(LD_Date) THEN DO:
            ASSIGN LI_New-BD   = 1
                   LI_Renew-BD = 0.
        END.
        ELSE DO:
            ASSIGN LI_New-BD   = 0
                   LI_Renew-BD = 1.
        END.

        /* ILA Contracts */
        IF LOOKUP(POLCOM.Status_Code,"I,L,A") > 0 THEN DO:
            ASSIGN LI_New-CN   = 1
                   LI_ReNew-CN = (SMAALP.Pol_Year - 1)
                   LI_InForce  = 1.
        END.
        ELSE DO:
            ASSIGN LI_New-CN   = 0
                   LI_ReNew-CN = 0
                   LI_InForce  = 0.
        END.

        FIND T-INFO WHERE T-INFO.UWYear = POLCOM.Und_Yr
                      AND T-INFO.Age    = ALPINS.InsAge NO-LOCK NO-ERROR.
        IF NOT AVAIL T-INFO THEN DO:
            ASSIGN i = i  + 1.
            CREATE T-INFO.
            ASSIGN T-INFO.UWYear    = POLCOM.Und_Yr
                   T-INFO.Age       = ALPINS.InsAge
                   T-INFO.New-BD    = LI_New-BD
                   T-INFO.ReNew-BD  = LI_ReNew-BD
                   T-INFO.New-CN    = LI_New-CN
                   T-INFO.ReNew-CN  = LI_ReNew-CN
                   T-INFO.InForce   = LI_InForce.
        END.
        ELSE DO:                                       
            ASSIGN T-INFO.New-BD    = T-INFO.New-BD   + LI_New-BD
                   T-INFO.ReNew-BD  = T-INFO.ReNew-BD + LI_ReNew-BD
                   T-INFO.New-CN    = T-INFO.New-CN   + LI_New-CN
                   T-INFO.ReNew-CN  = T-INFO.ReNew-CN + LI_ReNew-CN
                   T-INFO.InForce   = T-INFO.InForce  + LI_InForce.
        END.
        
        RUN SetProgressBar(1).        
        IF GL_Develop AND i = 50 THEN LEAVE.
    END.
    IF GL_DEVELOP THEN DO:
        MESSAGE STRING(TIME - LI_Time,"HH:MM:SS").
        RUN Dump_Recs.
    END.
END.
*/
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintRep Main-Dlg 
PROCEDURE PrintRep :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR LC_RepLib           AS CHAR NO-UNDO.
DEF VAR LC_RepName          AS CHAR NO-UNDO.
DEF VAR LC_Filter           AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType       AS CHAR NO-UNDO.
DEF VAR LC_Title            AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters  AS CHAR NO-UNDO.
DEF VAR LI_Copies           AS INT  NO-UNDO.
DEF VAR LC_TYPFLTR          AS CHAR NO-UNDO.
DEF VAR LC_DELM             AS CHAR INIT "^" NO-UNDO.

/* DELETE previous docdet */
FOR EACH DOCDET WHERE DOCDET.DocType  = "KYNPER-" + GC_Station:
    DELETE DOCDET.
END.

/* Fill DOCDET with current values from T-INFO filled in proc Generate */
FOR EACH T-INFO:
    CREATE DOCDET.
    ASSIGN DOCDET.DocType     = "KYNPER-" + GC_STATION
           DOCDET.Pol_SerNo   = 1
           DOCDET.Sub_SerNo   = 0
           DOCDET.Det_Section = "1"
           DOCDET.Det_type    = ""
           DOCDET.Det_Seq     = 0
           DOCDET.Det_Fld1    = STRING(UWYear)   + LC_DELM
           DOCDET.Det_Fld2    = STRING(Age)      + LC_DELM
           DOCDET.Det_Fld3    = STRING(New-BD)   + LC_DELM
           DOCDET.Det_Fld4    = STRING(ReNew-BD) + LC_DELM
           DOCDET.Det_Fld5    = STRING(New-CN)   + LC_DELM
           DOCDET.Det_Fld6    = STRING(ReNew-CN) + LC_DELM
           DOCDET.Det_Fld7    = STRING(InForce)  + LC_DELM 
           DOCDET.Det_Fld8    = STRING(LD_Date,"99/99/9999") + LC_DELM + STRING(TODAY,"99/99/9999").
    RELEASE DOCDET.
END.                                                    
                                                                         
/* Sending DOCDET to report */
FIND FIRST DOCDET WHERE DOCDET.DocType = "KYNPER-" + GC_STATION NO-LOCK NO-ERROR.
IF NOT AVAILABLE DOCDET THEN DO:
    MESSAGE "Nothing To Print!".
    RETURN "".
END.
ASSIGN  LC_TYPFLTR         = "KYNPER-" + GC_STATION
        LC_RepLib          = {&REP_LIB}
        LC_RepName         = {&REP_NAME}
        LC_Title           = {&Rep_Desc}
        LC_OtherParameters = ""
        LI_Copies          = 0  
        LC_FilterType      = "O"
        LC_Filter          = "DOCDET.DocType = '" + LC_TYPFLTR + "'" .
    
IF gl_develop THEN MESSAGE LC_RepLib SKIP LC_RepName SKIP LC_Title SKIP LC_Filter.

RUN util\r-print.w (LC_RepLib, 
                    LC_RepName, 
                    LC_Title, 
                    LC_FilterType, 
                    LC_Filter, 
                    LC_OtherParameters, 
                    LI_Copies).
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
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.
DO WITH FRAME Main-Dlg:
   IF iIncrementValue = 0 THEN
      ASSIGN LC_STATUS   = "Wait..."
             PB_NRecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue.
      
   /*IF PB_NRecords MODULO 5 = 0 THEN DO:*/
      LC_STATUS = LC_STATUS + ">".
      DISPLAY LC_STATUS.
      IF LENGTH(LC_STATUS) > 65 THEN 
         LC_STATUS = "".
   /*END.*/
      
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Main-Dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
    /* Validation code goes here... If an error is encountered RETURN "ERROR" */
    /* Assign all widgets on the form */
    ASSIGN {&LIST-2}.    
    IF LD_Date = ? OR LD_Date > TODAY THEN DO:
       MESSAGE "Missing or Invalid Data!"SKIP(1) 
               "Correct/Complete form and Retry." SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.    
    IF SEL-PROD:LIST-ITEMS = "" THEN 
        ASSIGN SEL-PROD:LIST-ITEMS = "*".    
END.

RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

