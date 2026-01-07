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
/*------------------------------------------------------------------------
         File: EVALSTA.W
  Description: EVALUATION & STATISTICS
       Author: HAVATIAN SEBOUH
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}

{incl\DQ-LOOKUP.i}
{INSUR\PROD\ALP\Evaluation\STA-PARAM.I "NEW"}
{INSUR\PROD\ALP\Evaluation\STA-DATA.I "NEW"} 
{INSUR\PROD\ALP\KYNCVRS.I}

{INSUR\PROD\ALP\ALPTCH.I "NEW"} /*TCHTBL*/
&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE MODULE           "EVALSTA"
&SCOPED-DEFINE REP_NAME         "EVALSTA"

&SCOPED-DEFINE REP_DESC         "Evaluation Statistics"

&SCOPED-DEFINE REPORT-TYPE      "EVALSTA" + GC_STATION

&SCOPED-DEFINE REP_SCOPE        T           /* Table */
&SCOPED-DEFINE REP_TYPE         "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH       0
&SCOPED-DEFINE PAGE_LENGTH      0
&SCOPED-DEFINE PATH_NAME        "INSUR\PROD\ALP\Evaluation\"
&SCOPED-DEFINE PROG_NAME        "EVALSTA.w"
&SCOPED-DEFINE REP_TEMP         ""
&SCOPED-DEFINE REP_LIB          "INSUR\PROD\ALP\Evaluation\EVALSTA.prl"
&SCOPED-DEFINE REPORT-NAME      "" 
&SCOPED-DEFINE DOCUMENTS-DIR    "_DOCUMENTS-DIR"
&SCOPED-DEFINE LETTER-EQUAL-DLM "="
&SCOPED-DEFINE LETTER-SEPAR-DLM "|"

/*&SCOPED-DEFINE REP_TABLE      ULPTRANS*/
&SCOPED-DEFINE REPORT-LETTER    "ALP-L" + GC_STATION
&SCOPED-DEFINE REPORT_LTR-PRL   "INSUR\LETTERS\LETTERS.prl"

&SCOPED-DEFINE REPORT-FILTER    "DOCDET.DocType = " + '"' + {&REPORT-TYPE} + '"'



/* Local Variable Definitions ---                                       */
DEF VAR LC_Work             AS CHAR NO-UNDO.
DEF VAR LL_WORK             AS LOG  NO-UNDO.
DEF VAR LC_FullName         AS CHAR NO-UNDO.
DEF VAR LC_DataFile         AS CHAR NO-UNDO.
DEF VAR LC_ParamFile        AS CHAR NO-UNDO.
DEF VAR LC_TempFile         AS CHAR NO-UNDO.
DEF VAR LC_IMP_D            AS CHAR NO-UNDO.
DEF VAR LL_Started          AS LOG  NO-UNDO.
DEF VAR PB_NRecords         AS INT  NO-UNDO.
DEF VAR DirName             AS CHAR NO-UNDO.
DEF VAR LI_SEQ              AS INT  NO-UNDO.
DEF VAR LD_SOP              AS DEC  NO-UNDO.
DEF VAR LD_CASHVALUE        AS DEC  NO-UNDO.
DEF VAR LD_AVIALBLE         AS DEC  NO-UNDO.
DEF VAR LC_FRQ              AS CHAR NO-UNDO.
DEF VAR LC_File1            AS CHAR NO-UNDO.
DEF VAR LC_File2            AS CHAR NO-UNDO.
DEF VAR LC_File41           AS CHAR NO-UNDO.
DEF VAR LC_File42           AS CHAR NO-UNDO.
DEF VAR LC_FileTCH          AS CHAR NO-UNDO.
DEF VAR LC_DELM             AS CHAR INIT "^" NO-UNDO. 

DEF STREAM T-STREAM.

DEF TEMP-TABLE B-STA-DATA LIKE T-STA-DATA
    FIELD IssuedCount      AS INT.

DEF TEMP-TABLE T-TECHNICAL NO-UNDO
    FIELD Year_Seq      AS INT
    FIELD Cur_Code      AS CHAR
    FIELD Product       AS CHAR
    FIELD SumAtRisk     AS DEC      /* Sum At Risk Death 1st + 2nd Insured*/
    FIELD Premium       AS DEC
    FIELD Acquisition   AS DEC
    FIELD Fees          AS DEC
    FIELD Allocation    AS DEC
    FIELD RiskPrem      AS DEC
    FIELD MinCashValue  AS DEC
    FIELD P1_CashValue  AS DEC 
    FIELD P2_CashValue  AS DEC
    FIELD Commision     AS DEC
    FIELD ProdDesc      AS CHAR
    FIELD CYDesc        AS CHAR
    
    INDEX MainIndex  Year_Seq Cur_Code Product ASC.

DEF TEMP-TABLE T-PROD NO-UNDO
    FIELD Product   AS CHAR
    FIELD Policy_No AS INT.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RD-Report RD-FRQ RD-TermLife TG-New LD_Date ~
Btn_Generate Btn_Cancel SEL-prod 
&Scoped-Define DISPLAYED-OBJECTS RD-Report RD-FRQ RD-TermLife TG-New ~
LD_Date Lc_Status FC_HDR SEL-prod 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 RD-Report RD-FRQ RD-TermLife TG-New LD_Date SEL-prod 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Dump 
     LABEL "Dump to File" 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Generate 
     LABEL "Generate" 
     SIZE 15 BY 1.14.

DEFINE BUTTON Btn_Print 
     LABEL "Print..." 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE FC_HDR AS CHARACTER FORMAT "X(256)":U INITIAL "Evaluation & Statistics" 
     VIEW-AS FILL-IN 
     SIZE 33.4 BY 1.05
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE Lc_Status AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 95 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "As At" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.2 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE RD-FRQ AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All", "A",
"Yearly", "Y",
"Half-Yearly", "H",
"Quarterly", "Q",
"Monthly", "M"
     SIZE 16.6 BY 4.43 TOOLTIP "Select contract payment frequency"
     FONT 4 NO-UNDO.

DEFINE VARIABLE RD-Report AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Statistics (1 && 2 && 4-1 && 4-2)", "1",
"Technical Tables ", "2"
     SIZE 37 BY 2.95 TOOLTIP "Select report type"
     FONT 4 NO-UNDO.

DEFINE VARIABLE RD-TermLife AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All", "A",
"Only Term Life", "T",
"All Except Term Life", "N"
     SIZE 27 BY 2.57
     FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 95 BY 4.29.

DEFINE RECTANGLE RECT-_2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 95 BY 8.71.

DEFINE VARIABLE SEL-prod AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 17 BY 6.67 TOOLTIP "Select list of products"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE TG-New AS LOGICAL INITIAL no 
     LABEL "This Year Production Only?" 
     VIEW-AS TOGGLE-BOX
     SIZE 33 BY .81
     FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     RD-Report AT ROW 4.71 COL 40.4 NO-LABEL
     RD-FRQ AT ROW 12.1 COL 68.2 NO-LABEL
     RD-TermLife AT ROW 13.71 COL 32.2 NO-LABEL
     TG-New AT ROW 11.24 COL 32.4 HELP
          "This Year Production Only?"
     LD_Date AT ROW 5 COL 10 COLON-ALIGNED DEBLANK 
     Btn_Generate AT ROW 19.57 COL 18.2
     Btn_Print AT ROW 19.57 COL 35.2 HELP
          "Generate Report"
     Btn_Dump AT ROW 19.57 COL 51 HELP
          "Generate Report"
     Btn_Cancel AT ROW 19.57 COL 66.4
     Lc_Status AT ROW 17.91 COL 3.4 NO-LABEL
     FC_HDR AT ROW 1.62 COL 32.4 COLON-ALIGNED NO-LABEL
     SEL-prod AT ROW 9.81 COL 9.8 HELP
          "Units where User have Access" NO-LABEL
     RECT-3 AT ROW 4 COL 3.4
     RECT-_2 AT ROW 8.62 COL 3.4
     "Product" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 9.19 COL 8.2
          FONT 4
     "Select Report Type" VIEW-AS TEXT
          SIZE 22.8 BY .62 AT ROW 3.76 COL 5.8
          FONT 6
     SPACE(72.19) SKIP(16.85)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Print Statement of Portfolio"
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
   Custom                                                               */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Dump IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_Print IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FC_HDR IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       FC_HDR:READ-ONLY IN FRAME Main-Dlg        = TRUE.

/* SETTINGS FOR FILL-IN Lc_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LD_Date IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR RADIO-SET RD-FRQ IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR RADIO-SET RD-Report IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR RADIO-SET RD-TermLife IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-_2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST SEL-prod IN FRAME Main-Dlg
   2                                                                    */
ASSIGN 
       SEL-prod:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "HELP-RUN".

/* SETTINGS FOR TOGGLE-BOX TG-New IN FRAME Main-Dlg
   2                                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Print Statement of Portfolio */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Print Statement of Portfolio */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Print Statement of Portfolio */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
  DEF VAR LL_WORK AS LOG NO-UNDO.
  DO WITH FRAME MAIN-FRAME:
       IF ll_started THEN DO:
          LL_Work = NO.
          MESSAGE "Sure you want to Stop the Process of Extracting Data "
                  VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                  TITLE "Please Confirm..."
                  UPDATE LL_Work.
          IF NOT LL_Work THEN RETURN NO-APPLY.
          /*ASSIGN PL_Cancel = yes. /*terry*/*/
          
          ll_started = NO.
          /*ENABLE b_done B_Cancel B_HELP.*/
          RETURN NO-APPLY.
       END.
       ELSE DO:
            LL_Work = NO.
            MESSAGE "Sure you want to leave?"
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Please Confirm..."
             UPDATE LL_Work.   
            IF NOT LL_Work THEN RETURN NO-APPLY.
            /*ASSIGN PL_Cancel = yes. /*terry*/*/
            
            APPLY "CLOSE" TO THIS-PROCEDURE.
       end.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Dump
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Dump Main-Dlg
ON CHOOSE OF Btn_Dump IN FRAME Main-Dlg /* Dump to File */
DO:
    DEF VAR LC_Filter   AS CHAR NO-UNDO.
    DEF VAR LC_Type     AS CHAR NO-UNDO.    
    DEF VAR LL_WORK1    AS LOG  NO-UNDO.

    FIND FIRST T-STA-PARAM NO-LOCK NO-ERROR.
    ASSIGN LC_FRQ = "A".
    IF AVAIL T-STA-PARAM THEN
        ASSIGN LC_FRQ     = ENTRY(LOOKUP(T-STA-PARAM.Cnt_Pay_FRQ,"A,Y,H,Q,M"),"All Frequencies,Yearly,Half-Yearly,Quarterly,Monthly").  

    RUN Get_DumpFiles. 
    IF RD-REPORT = "1" THEN DO:
        ASSIGN LC_Status:SCREEN-VALUE   = "Dumping Statistics...".  
    
        RUN SetProgressBar(0).
    
        EMPTY TEMP-TABLE B-STA-DATA.

        MESSAGE "Dump (1) STATISTICS Sorted By Agent ?"
                VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                      TITLE "Please Confirm..."
                      UPDATE LL_Work1.
    
        IF NOT LL_Work1 THEN DO:    
            RUN Dump1.
        END.
        ELSE DO:
            RUN Dump1Agt.
        END.

        RUN Dump2.

        RUN Dump41.

        RUN Dump42.
                  
        ASSIGN LC_Status:SCREEN-VALUE   = "Statistics Dumped Successfully.".
        MESSAGE "Dump Files were created under: "   SKIP 
                "                       " LC_File1  SKIP 
                "                       " LC_File2  SKIP 
                "                       " LC_File41 SKIP 
                "                       " LC_File42.
    END.
    ELSE DO:
        ASSIGN LC_Status:SCREEN-VALUE   = "Dumping Technical Table...".  
    
        RUN SetProgressBar(0).
    
        RUN DumpTCH.

        MESSAGE "Dump File was created under: "   SKIP                 
                "                       " LC_FileTCH.

        ASSIGN LC_Status:SCREEN-VALUE   = "Technical Tables Dumped Successfully.".
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Generate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Generate Main-Dlg
ON CHOOSE OF Btn_Generate IN FRAME Main-Dlg /* Generate */
DO:
    DO WITH FRAME Main-Dlg:                  
        IF LD_Date > TODAY THEN DO:
            MESSAGE "The date can not be greater than today!".
            RETURN NO-APPLY.
        END.

        ASSIGN RD-REPORT
               LD_Date
               RD-TermLife
               TG-New
               RD-FRQ.        

        RUN Empty_Tables.

        RUN GET_FileNames.

        ASSIGN LL_Work = TRUE
               LC_Status:SCREEN-VALUE   = "Processing Please Wait...".
        IF SEARCH(LC_DataFile) <> ? AND SEARCH(LC_ParamFile) <> ? THEN DO:
           MESSAGE "The data already exists! Do you want to regenerate?"
                   VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                   TITLE "Please Confirm..."
                   UPDATE LL_Work.
           IF NOT ll_work THEN RUN LoadFile.
        END.

        IF LL_Work THEN DO: 
            DISABLE {&LIST-2}.
            RUN Generate.
            /*MSG-OFF = NO.*/
        END.

        IF RETURN-VALUE <> "" THEN DO:
           MESSAGE RETURN-VALUE.
           RETURN NO-APPLY.
        END.
        
        ASSIGN Btn_Print:SENSITIVE      = YES 
               Btn_Dump:SENSITIVE       = YES
               LL_Started               = NO.

        ENABLE {&LIST-2}.
        IF RD-REPORT = "2" THEN
            ASSIGN RD-TermLife:SENSITIVE = NO.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Print... */
DO:
    DEF VAR LC_Filter   AS CHAR NO-UNDO.
    DEF VAR LC_Type     AS CHAR NO-UNDO.    
    DEF VAR LL_WORK1    AS LOG  NO-UNDO.

    FIND FIRST T-STA-PARAM NO-LOCK NO-ERROR.
    ASSIGN LC_FRQ = "A".
    IF AVAIL T-STA-PARAM THEN
        ASSIGN LC_FRQ     = ENTRY(LOOKUP(T-STA-PARAM.Cnt_Pay_FRQ,"A,Y,H,Q,M"),"All Frequencies,Yearly,Half-Yearly,Quarterly,Monthly").  

    IF RD-REPORT = "1" THEN DO:
        ASSIGN LC_Status:SCREEN-VALUE   = "Printing Statistics...".  
    
        RUN SetProgressBar(0).
    
        EMPTY TEMP-TABLE B-STA-DATA.
    
        ASSIGN LC_Type   = {&REPORT-TYPE}
               LC_Filter = "DOCDET.DocType = '" + LC_Type + "'".
        
        MESSAGE "Print (1) STATISTICS Sorted By Agent ?"
                VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                      TITLE "Please Confirm..."
                      UPDATE LL_Work1.
    
        IF NOT LL_Work1 THEN DO:    
            RUN CreateDOCDET.
            
            FIND FIRST DOCDET WHERE DOCDET.DocType = LC_Type NO-LOCK NO-ERROR.
            IF NOT AVAIL DOCDET THEN DO:
                MESSAGE "(1) Statistics: NOTHING TO PRINT!".        
            END.
            ELSE DO:                     
                IF GL_Network AND RETURN-VALUE = "" THEN DO:
                    RUN util\R-Print.w ({&REP_LIB},         /* Library Name    */
                                        "Statistics1" ,     /* Report Name     */
                                        "Statistics" ,
                                        "O" ,               /* Override Filter */
                                        LC_Filter ,         /* Filter          */
                                        "" ,                /* Parameters      */
                                        0).                 /* #Copies         */
                END.
            END.
        END.
        ELSE DO:
            RUN CreateDOCDETAgt.
            
            FIND FIRST DOCDET WHERE DOCDET.DocType = LC_Type NO-LOCK NO-ERROR.
            IF NOT AVAIL DOCDET THEN DO:
                MESSAGE "(1) Statistics By Agent: NOTHING TO PRINT!".        
            END.
            ELSE DO:                     
                IF GL_Network AND RETURN-VALUE = "" THEN DO:
                    RUN util\R-Print.w ({&REP_LIB},         /* Library Name    */
                                        "Statistics1Agt" ,  /* Report Name     */
                                        "Statistics By Agent" ,
                                        "O" ,               /* Override Filter */
                                        LC_Filter ,         /* Filter          */
                                        "" ,                /* Parameters      */
                                        0).                 /* #Copies         */
                END.
            END.
        END.
    
    
        RUN CreateDOCDET2.
            
        ASSIGN LC_Type   = {&REPORT-TYPE}
               LC_Filter = "DOCDET.DocType = '" + LC_Type + "'".
    
        FIND FIRST DOCDET WHERE DOCDET.DocType = LC_Type NO-LOCK NO-ERROR.
        IF NOT AVAIL DOCDET THEN DO:
            MESSAGE "(2) In Force Average Profile: NOTHING TO PRINT!".        
        END.
        ELSE DO:                     
            IF GL_Network AND RETURN-VALUE = "" THEN DO:
                RUN util\R-Print.w ({&REP_LIB},         /* Library Name    */
                                    "Statistics2" ,     /* Report Name     */
                                    "In Force Average Profile" ,
                                    "O" ,               /* Override Filter */
                                    LC_Filter ,         /* Filter          */
                                    "" ,                /* Parameters      */
                                    0).                 /* #Copies         */
            END.
        END.
    
    
    
       
       RUN CreateDOCDET41.
    
       FIND FIRST DOCDET WHERE DOCDET.DocType = LC_Type NO-LOCK NO-ERROR.
        IF NOT AVAIL DOCDET THEN DO:
            MESSAGE "(4.1) In Force Portfolio: NOTHING TO PRINT!".        
        END.
        ELSE DO:
            IF GL_Network AND RETURN-VALUE = "" THEN DO:
            RUN util\R-Print.w ({&REP_LIB},         /* Library Name    */
                                "Statistics41" ,    /* Report Name     */
                                "In Force Portfolio" ,
                                "O" ,               /* Override Filter */
                                LC_Filter ,         /* Filter          */
                                "" ,                /* Parameters      */
                                0).                 /* #Copies         */
            END.
        END.
    
    
    
       RUN CreateDOCDET42.
    
       FIND FIRST DOCDET WHERE DOCDET.DocType = LC_Type NO-LOCK NO-ERROR.
        IF NOT AVAIL DOCDET THEN DO:
            MESSAGE "(4.2) New Production: NOTHING TO PRINT!".        
        END.
        ELSE DO:
            IF GL_Network AND RETURN-VALUE = "" THEN DO:
            RUN util\R-Print.w ({&REP_LIB},         /* Library Name    */
                                "Statistics41" ,    /* Report Name     */
                                "New Production" ,
                                "O" ,               /* Override Filter */
                                LC_Filter ,         /* Filter          */
                                "" ,                /* Parameters      */
                                0).                 /* #Copies         */
            END.
        END.
       
       ASSIGN LC_Status:SCREEN-VALUE   = "Statistics Printed Successfully.".
    END.
    ELSE DO:
        ASSIGN LC_Status:SCREEN-VALUE   = "Printing Technical Table...".  
    
        RUN SetProgressBar(0).
    
        ASSIGN LC_Type   = {&REPORT-TYPE}
               LC_Filter = "DOCDET.DocType = '" + LC_Type + "'".

        RUN CreateDOCDETTCH.
    
        FIND FIRST DOCDET WHERE DOCDET.DocType = LC_Type NO-LOCK NO-ERROR.
        IF NOT AVAIL DOCDET THEN DO:
            MESSAGE "Technical Table: NOTHING TO PRINT!".        
        END.
        ELSE DO:
            IF GL_Network AND RETURN-VALUE = "" THEN DO:
            RUN util\R-Print.w ({&REP_LIB},         /* Library Name    */
                                "Technical" ,       /* Report Name     */
                                "Technical Tables" ,
                                "O" ,               /* Override Filter */
                                LC_Filter ,         /* Filter          */
                                "" ,                /* Parameters      */
                                0).                 /* #Copies         */
            END.
        END.

        ASSIGN LC_Status:SCREEN-VALUE   = "Statistics Printed Successfully.".
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Date Main-Dlg
ON LEAVE OF LD_Date IN FRAME Main-Dlg /* As At */
DO:
    ASSIGN {&SELF-NAME}.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RD-FRQ
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RD-FRQ Main-Dlg
ON VALUE-CHANGED OF RD-FRQ IN FRAME Main-Dlg
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RD-Report
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RD-Report Main-Dlg
ON VALUE-CHANGED OF RD-Report IN FRAME Main-Dlg
DO:
    ASSIGN {&SELF-NAME}.
    IF RD-REPORT = "1" THEN
        ASSIGN RD-TermLife = "A"
               RD-TermLife:SCREEN-VALUE = "A"
               RD-TermLife:SENSITIVE    = YES.
    ELSE
        ASSIGN RD-TermLife = "A"
               RD-TermLife:SCREEN-VALUE = "A"
               RD-TermLife:SENSITIVE    = YES.
    ASSIGN Btn_Print:SENSITIVE = NO
           Btn_Dump:SENSITIVE  = NO.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RD-TermLife
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RD-TermLife Main-Dlg
ON VALUE-CHANGED OF RD-TermLife IN FRAME Main-Dlg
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
  IF LC_RETURN = ? THEN ASSIGN LC_Return = "*".

  ASSIGN SELF:LIST-ITEMS = LC_RETURN
         SEL-prod        = ENTRY(1,LC_RETURN).

  DISPLAY SEL-prod WITH FRAME MAIN-DLG. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TG-New
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TG-New Main-Dlg
ON VALUE-CHANGED OF TG-New IN FRAME Main-Dlg /* This Year Production Only? */
DO:
    ASSIGN {&SELF-NAME}.  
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

   ASSIGN LD_Date  = TODAY.
   RUN Initialize.       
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDOCDET Main-Dlg 
PROCEDURE CreateDOCDET :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_Issued       AS INT  NO-UNDO.   
DEF VAR LD_IssPrem      AS DEC  NO-UNDO.
DEF VAR LI_InForce      AS INT  NO-UNDO.
DEF VAR LD_Prem         AS DEC  NO-UNDO.
DEF VAR LD_RskPrm       AS DEC  NO-UNDO.
DEF VAR LD_Fees         AS DEC  NO-UNDO.
DEF VAR LD_Acq          AS DEC  NO-UNDO.
DEF VAR LD_Inv          AS DEC  NO-UNDO.

DEF VAR LI_AllIssued    AS INT  NO-UNDO.   
DEF VAR LD_AllIssPrem   AS DEC  NO-UNDO.
DEF VAR LI_AllInForce   AS INT  NO-UNDO.
DEF VAR LD_AllPrem      AS DEC  NO-UNDO.
DEF VAR LD_AllRskPrm    AS DEC  NO-UNDO.
DEF VAR LD_AllFees      AS DEC  NO-UNDO.
DEF VAR LD_AllAcq       AS DEC  NO-UNDO.
DEF VAR LD_AllInv       AS DEC  NO-UNDO.

DEF VAR LC_Cur          AS CHAR NO-UNDO.
DEF VAR LC_Product      AS CHAR NO-UNDO.
DEF VAR J               AS INT  NO-UNDO.

DO WITH FRAME MAIN-DLG:
    FOR EACH DOCDET WHERE DOCDET.DocType = {&REPORT-TYPE}:
        DELETE DOCDET.
    END.

    FOR EACH T-STA-DATA BREAK BY T-STA-DATA.Cur_Code
                              BY T-STA-DATA.Product
                              BY T-STA-DATA.UW_Year:

        IF FIRST-OF(T-STA-DATA.Cur_Code) OR 
           FIRST-OF(T-STA-DATA.Product)  OR 
           FIRST-OF(T-STA-DATA.UW_Year) THEN DO:
            ASSIGN LI_Issued     = 0
                   LD_IssPrem    = 0
                   LI_InForce    = 0
                   LD_Prem       = 0

                   LD_RskPrm     = 0
                   LD_Fees       = 0
                   LD_Acq        = 0
                   LD_Inv        = 0.
        END.
    
        ASSIGN LI_Issued     = LI_Issued     + 1
               LD_IssPrem    = LD_IssPrem    + T-STA-DATA.Iss_Premium
               LI_InForce    = LI_InForce    + T-STA-DATA.Count_Flag
               LD_Prem       = LD_Prem       + T-STA-DATA.Anl_Premium               

               LD_RskPrm     = LD_RskPrm     + T-STA-DATA.Rsk_Prm
               LD_Fees       = LD_Fees       + T-STA-DATA.Fees
               LD_Acq        = LD_Acq        + T-STA-DATA.Acquisition
               LD_Inv        = LD_Inv        + T-STA-DATA.Inv.

        IF LAST-OF(T-STA-DATA.Cur_Code) OR 
           LAST-OF(T-STA-DATA.Product)  OR 
           LAST-OF(T-STA-DATA.UW_Year) THEN DO:                   
            FIND CURRENCY WHERE CURRENCY.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
            IF AVAIL CURRENCY THEN 
                ASSIGN LC_Cur = CURRENCY.Cur_Desc.
            ELSE
                ASSIGN LC_Cur = "-".

            FIND PRODUCT WHERE PRODUCT.Product = T-STA-DATA.Product NO-LOCK NO-ERROR.
            IF AVAIL PRODUCT THEN
                ASSIGN LC_Product = PRODUCT.Prod_Desc.
            ELSE 
                ASSIGN LC_Product = "-".

            CREATE DOCDET.
            ASSIGN DOCDET.DocType     = {&REPORT-TYPE}
                   DOCDET.Pol_SerNO   = 0
                   DOCDET.Sub_SerNO   = 0
                   DOCDET.Det_Section = "1" /*Report Type*/
                   DOCDET.Det_Seq     = 0
                   DOCDET.Det_Fld1    = (IF TG-New = YES THEN "This Year Production" ELSE "All Years Production") + LC_DELM + STRING(TODAY,"99/99/9999")
                   DOCDET.Det_Fld2    = LC_FRQ + LC_DELM + SEL-Prod:LIST-ITEMS
                   DOCDET.Det_Fld3    = T-STA-DATA.Cur_Code + LC_DELM + T-STA-DATA.Product + LC_DELM + STRING(T-STA-DATA.UW_Year)
                   DOCDET.Det_Fld4    = STRING(LI_Issued)  + LC_DELM + STRING(LD_IssPrem)  + LC_DELM + STRING(LD_RskPrm) + LC_DELM + 
                                        STRING(LD_Fees)    + LC_DELM + STRING(LD_Acq)
                   DOCDET.Det_Fld5    = STRING(LI_InForce) + LC_DELM + STRING(LD_Prem)  + LC_DELM + STRING(LD_Inv)
                   DOCDET.Det_Fld6    = STRING(LD_Date,"99/99/9999") + LC_DELM + LC_Cur + LC_DELM + LC_Product.
            RELEASE DOCDET.

            CREATE B-STA-DATA.
            BUFFER-COPY T-STA-DATA TO B-STA-DATA.
            ASSIGN B-STA-DATA.Iss_Premium  = LD_IssPrem
                   B-STA-DATA.Count_Flag   = LI_InForce
                   B-STA-DATA.Anl_Premium  = LD_Prem
                   B-STA-DATA.IssuedCount  = LI_Issued           
                   B-STA-DATA.Rsk_Prm      = LD_RskPrm
                   B-STA-DATA.Fees         = LD_Fees
                   B-STA-DATA.Acquisition  = LD_Acq
                   B-STA-DATA.Inv          = LD_Inv.            
        END.

        /*ALL PRODUCTS*********************************************************************/
        IF LAST-OF(T-STA-DATA.Cur_Code) THEN DO:
            FIND FIRST B-STA-DATA NO-LOCK NO-ERROR.    
            FOR EACH B-STA-DATA WHERE B-STA-DATA.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK BREAK BY B-STA-DATA.UW_Year:
                IF FIRST-OF(B-STA-DATA.UW_Year) THEN DO:
                    ASSIGN LI_AllIssued  = 0
                           LD_AllIssPrem = 0
                           LI_AllInForce = 0
                           LD_AllPrem    = 0

                           LD_AllRskPrm  = 0
                           LD_AllFees    = 0
                           LD_AllAcq     = 0
                           LD_AllInv     = 0.
                END.

                ASSIGN LI_AllIssued  = LI_AllIssued  + B-STA-DATA.IssuedCount
                       LD_AllIssPrem = LD_AllIssPrem + B-STA-DATA.Iss_Premium 
                       LI_AllInForce = LI_AllInForce + B-STA-DATA.Count_Flag  
                       LD_AllPrem    = LD_AllPrem    + B-STA-DATA.Anl_Premium

                       LD_AllRskPrm  = LD_AllRskPrm  + B-STA-DATA.Rsk_Prm
                       LD_AllFees    = LD_AllFees    + B-STA-DATA.Fees
                       LD_AllAcq     = LD_AllAcq     + B-STA-DATA.Acquisition
                       LD_AllInv     = LD_AllInv     + B-STA-DATA.Inv.

                IF LAST-OF(B-STA-DATA.UW_Year) THEN DO:                    
                    FIND CURRENCY WHERE CURRENCY.Cur_Code = B-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
                    IF AVAIL CURRENCY THEN 
                        ASSIGN LC_Cur = CURRENCY.Cur_Desc.
                    ELSE
                        ASSIGN LC_Cur = "-".
        
                    ASSIGN LC_Product = "All Products".
                                                                   
                    CREATE DOCDET.
                    ASSIGN DOCDET.DocType     = {&REPORT-TYPE}
                           DOCDET.Pol_SerNO   = 0
                           DOCDET.Sub_SerNO   = 0
                           DOCDET.Det_Section = "1" /*Report Type*/
                           DOCDET.Det_Seq     = 0
                           DOCDET.Det_Fld1    = (IF TG-New = YES THEN "This Year Production" ELSE "All Years Production") + LC_DELM + STRING(TODAY,"99/99/9999")
                           DOCDET.Det_Fld2    = LC_FRQ + LC_DELM + SEL-Prod:LIST-ITEMS
                           DOCDET.Det_Fld3    = B-STA-DATA.Cur_Code + LC_DELM + "ZZZ|*" + LC_DELM + STRING(B-STA-DATA.UW_Year)
                           DOCDET.Det_Fld4    = STRING(LI_AllIssued)  + LC_DELM + STRING(LD_AllIssPrem) + LC_DELM + STRING(LD_AllRskPrm) + LC_DELM + 
                                                STRING(LD_AllFees)    + LC_DELM + STRING(LD_AllAcq)
                           DOCDET.Det_Fld5    = STRING(LI_AllInForce) + LC_DELM + STRING(LD_AllPrem)    + LC_DELM + STRING(LD_AllInv)
                           DOCDET.Det_Fld6    = STRING(LD_Date,"99/99/9999") + LC_DELM + LC_Cur + LC_DELM + LC_Product.
                    RELEASE DOCDET.
                END.
            END.            
            
            EMPTY TEMP-TABLE B-STA-DATA.
        END.
        /**********************************************************************************/
    END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDOCDET2 Main-Dlg 
PROCEDURE CreateDOCDET2 :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR LI_InForce      AS INT  NO-UNDO.
DEF VAR LD_Prem         AS DEC  NO-UNDO.
DEF VAR LD_VAR1         AS DEC  NO-UNDO.
DEF VAR LD_SAR          AS DEC  NO-UNDO.
DEF VAR LD_VAR2         AS DEC  NO-UNDO.
DEF VAR LD_PolAge       AS DEC  NO-UNDO.
DEF VAR LD_TermAge      AS DEC  NO-UNDO.
DEF VAR LD_Age          AS DEC  NO-UNDO.

DEF VAR LI_AllInForce   AS INT  NO-UNDO.
DEF VAR LD_AllPrem      AS DEC  NO-UNDO.
DEF VAR LD_AllAge       AS DEC  NO-UNDO.
DEF VAR LD_AllVAR1      AS DEC  NO-UNDO.
DEF VAR LD_AllSAR       AS DEC  NO-UNDO.
DEF VAR LD_AllVAR2      AS DEC  NO-UNDO.
DEF VAR LD_AllPolAge    AS DEC  NO-UNDO.
DEF VAR LD_AllTermAge   AS DEC  NO-UNDO.

DEF VAR LC_Cur          AS CHAR NO-UNDO.
DEF VAR LC_Product      AS CHAR NO-UNDO.
DEF VAR J               AS INT  NO-UNDO.

DO WITH FRAME MAIN-DLG:
    FOR EACH DOCDET WHERE DOCDET.DocType = {&REPORT-TYPE}:
        DELETE DOCDET.
    END.

    /* Only In Force */
    FOR EACH T-STA-DATA WHERE T-STA-DATA.COUNT_Flag =  1 BREAK BY T-STA-DATA.Cur_Code
                                                               BY T-STA-DATA.Product:

        IF FIRST-OF(T-STA-DATA.Cur_Code) OR 
           FIRST-OF(T-STA-DATA.Product) THEN DO:
            ASSIGN LI_InForce    = 0
                   LD_Prem       = 0
                   LD_Age        = 0
                   LD_VAR1       = 0
                   LD_SAR        = 0
                   LD_VAR2       = 0
                   LD_PolAge     = 0
                   LD_TermAge    = 0.
                   
        END.
    
        ASSIGN LI_InForce    = LI_InForce    + T-STA-DATA.Count_Flag
               LD_Prem       = LD_Prem       + T-STA-DATA.Anl_Premium
               LD_Age        = LD_Age        + T-STA-DATA.Age 
               LD_VAR1       = LD_VAR1       + T-STA-DATA.Cap_Var
               LD_SAR        = LD_SAR        + T-STA-DATA.SAR
               LD_VAR2       = LD_VAR2       + T-STA-DATA.VAR_Rate
               LD_PolAge     = LD_PolAge     + T-STA-DATA.Pol_Age
               LD_TermAge    = LD_TermAge    + T-STA-DATA.Term_Age.
               

        IF LAST-OF(T-STA-DATA.Cur_Code) OR 
           LAST-OF(T-STA-DATA.Product) THEN DO:                   
            FIND CURRENCY WHERE CURRENCY.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
            IF AVAIL CURRENCY THEN 
                ASSIGN LC_Cur = CURRENCY.Cur_Desc.
            ELSE
                ASSIGN LC_Cur = "-".

            FIND PRODUCT WHERE PRODUCT.Product = T-STA-DATA.Product NO-LOCK NO-ERROR.
            IF AVAIL PRODUCT THEN
                ASSIGN LC_Product = PRODUCT.Prod_Desc.
            ELSE 
                ASSIGN LC_Product = "-".
                                               
            CREATE DOCDET.
            ASSIGN DOCDET.DocType     = {&REPORT-TYPE}
                   DOCDET.Pol_SerNO   = 0
                   DOCDET.Sub_SerNO   = 0
                   DOCDET.Det_Section = "1" /*Report Type*/
                   DOCDET.Det_Seq     = 0
                   DOCDET.Det_Fld1    = (IF TG-New = YES THEN "This Year Production" ELSE "All Years Production") + LC_DELM + STRING(TODAY,"99/99/9999")
                   DOCDET.Det_Fld2    = LC_FRQ + LC_DELM + SEL-Prod:LIST-ITEMS
                   DOCDET.Det_Fld3    = T-STA-DATA.Cur_Code + LC_DELM + T-STA-DATA.Product + LC_DELM + STRING(T-STA-DATA.UW_Year)
                   DOCDET.Det_Fld4    = STRING(ROUND((LD_SAR / LI_Inforce),2))  + LC_DELM + STRING(ROUND((LD_VAR2 / LI_Inforce),2))  + LC_DELM + 
                                        STRING(ROUND((LD_PolAge / LI_InForce),2)) + LC_DELM + STRING(ROUND((LD_TermAge / LI_InForce),2)) + LC_DELM + 
                                        "-"
                   DOCDET.Det_Fld5    = STRING(LI_InForce) + LC_DELM + STRING(ROUND((LD_Prem / LI_Inforce),2))  + LC_DELM + 
                                        STRING(ROUND((LD_VAR1 / LI_InForce),2)) + LC_DELM + STRING(ROUND((LD_Age / LI_InForce),2))
                   DOCDET.Det_Fld6    = STRING(LD_Date,"99/99/9999") + LC_DELM + LC_Cur + LC_DELM + LC_Product
                   DOCDET.Det_Fld7    = "(2)   I n   F o r c e   A v e r a g e   P r o f i l e".
            RELEASE DOCDET.

            CREATE B-STA-DATA.
            BUFFER-COPY T-STA-DATA TO B-STA-DATA.
            ASSIGN B-STA-DATA.Count_Flag   = LI_InForce
                   B-STA-DATA.Anl_Premium  = LD_Prem
                   B-STA-DATA.Age          = LD_Age  
                   B-STA-DATA.Cap_Var      = LD_VAR1
                   B-STA-DATA.SAR          = LD_SAR
                   B-STA-DATA.Var_Rate     = LD_VAr2
                   B-STA-DATA.Pol_Age      = LD_PolAge
                   B-STA-DATA.TERM_Age     = LD_TermAge
                   /*B-STA-DATA.             = LD_Remain ??*/.
        END.

        /*ALL PRODUCTS*********************************************************************/
        IF LAST-OF(T-STA-DATA.Cur_Code) THEN DO:

            ASSIGN LI_AllInForce = 0
                   LD_AllPrem    = 0
                   LD_AllAge     = 0 
                   LD_AllVAR1    = 0
                   LD_AllSAR     = 0
                   LD_AllVAR2    = 0
                   LD_AllPolAge  = 0
                   LD_AllTermAge = 0.

            FIND FIRST B-STA-DATA NO-LOCK NO-ERROR.    
            FOR EACH B-STA-DATA WHERE B-STA-DATA.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK:
                
                ASSIGN LI_AllInForce = LI_AllInForce + B-STA-DATA.Count_Flag  
                       LD_AllPrem    = LD_AllPrem    + B-STA-DATA.Anl_Premium
                       LD_AllAge     = LD_AllAge     + B-STA-DATA.Age
                       LD_AllVAR1    = LD_AllVAR1    + B-STA-DATA.Cap_Var 
                       LD_AllSAR     = LD_AllSAR     + B-STA-DATA.SAR
                       LD_ALLVAR2    = LD_AllVAR2    + B-STA-DATA.VAR_Rate
                       LD_AllPolAge  = LD_ALLPolAge  + B-STA-DATA.Pol_Age
                       LD_AllTermAge = LD_AllTermAge + B-STA-DATA.Term_Age.

                FIND CURRENCY WHERE CURRENCY.Cur_Code = B-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
                IF AVAIL CURRENCY THEN 
                    ASSIGN LC_Cur = CURRENCY.Cur_Desc.
                ELSE
                    ASSIGN LC_Cur = "-".
    
                ASSIGN LC_Product = "All Products".                                            
            END.
                                                                            
            CREATE DOCDET.
            ASSIGN DOCDET.DocType     = {&REPORT-TYPE}
                   DOCDET.Pol_SerNO   = 0
                   DOCDET.Sub_SerNO   = 0
                   DOCDET.Det_Section = "1" /*Report Type*/
                   DOCDET.Det_Seq     = 0
                   DOCDET.Det_Fld1    = (IF TG-New = YES THEN "This Year Production" ELSE "All Years Production") + LC_DELM + STRING(TODAY,"99/99/9999")
                   DOCDET.Det_Fld2    = LC_FRQ + LC_DELM + SEL-Prod:LIST-ITEMS
                   DOCDET.Det_Fld3    = T-STA-DATA.Cur_Code + LC_DELM + "ZZZ|*" + LC_DELM + "-"
                   DOCDET.Det_Fld4    = STRING(ROUND((LD_AllSAR / LI_AllInforce),2))  + LC_DELM + STRING(ROUND((LD_AllVAR2 / LI_AllInForce),2)) + LC_DELM +
                                        STRING(ROUND((LD_AllPolAge / LI_AllInforce),2)) + LC_DELM + STRING(ROUND((LD_AllTermAge / LI_AllInForce),2)) + LC_DELM + 
                                        "-"
                   DOCDET.Det_Fld5    = STRING(LI_AllInForce) + LC_DELM + STRING(ROUND((LD_AllPrem / LI_AllInForce),2)) + LC_DELM + 
                                        STRING(ROUND((LD_AllVAR1 / LI_AllInforce),2)) + LC_DELM + STRING(ROUND((LD_AllAge / LI_AllInForce),2))
                   DOCDET.Det_Fld6    = STRING(LD_Date,"99/99/9999") + LC_DELM + LC_Cur + LC_DELM + LC_Product
                   DOCDET.Det_Fld7    = "(2)   I n   F o r c e   A v e r a g e   P r o f i l e".
            RELEASE DOCDET.
            
            EMPTY TEMP-TABLE B-STA-DATA.
        END.
        /**********************************************************************************/
    END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDOCDET41 Main-Dlg 
PROCEDURE CreateDOCDET41 :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR LI_InForce      AS INT  NO-UNDO.
DEF VAR LD_Prem         AS DEC  NO-UNDO.
DEF VAR LD_RskPrm       AS DEC  NO-UNDO.
DEF VAR LD_Fees         AS DEC  NO-UNDO.
DEF VAR LD_Acq          AS DEC  NO-UNDO.
DEF VAR LD_Inv          AS DEC  NO-UNDO.
DEF VAR LD_Cash         AS DEC  NO-UNDO.

DEF VAR LI_AllInForce   AS INT  NO-UNDO.
DEF VAR LD_AllPrem      AS DEC  NO-UNDO.
DEF VAR LD_AllRskPrm    AS DEC  NO-UNDO.
DEF VAR LD_AllFees      AS DEC  NO-UNDO.
DEF VAR LD_AllAcq       AS DEC  NO-UNDO.
DEF VAR LD_AllInv       AS DEC  NO-UNDO.
DEF VAR LD_AllCash      AS DEC  NO-UNDO.

DEF VAR LC_Cur          AS CHAR NO-UNDO.
DEF VAR LC_Product      AS CHAR NO-UNDO.
DEF VAR J               AS INT  NO-UNDO.

DO WITH FRAME MAIN-DLG:
    FOR EACH DOCDET WHERE DOCDET.DocType = {&REPORT-TYPE}:
        DELETE DOCDET.
    END.

    /* Only In Force */
    FOR EACH T-STA-DATA WHERE T-STA-DATA.COUNT_Flag =  1 BREAK BY T-STA-DATA.Cur_Code
                                                               BY T-STA-DATA.Product:

        IF FIRST-OF(T-STA-DATA.Cur_Code) OR 
           FIRST-OF(T-STA-DATA.Product) THEN DO:
            ASSIGN LI_InForce    = 0
                   LD_Prem       = 0
                   LD_RskPrm     = 0
                   LD_Fees       = 0
                   LD_Acq        = 0
                   LD_Inv        = 0
                   LD_Cash       = 0.
        END.
    
        ASSIGN LI_InForce    = LI_InForce    + T-STA-DATA.Count_Flag
               LD_Prem       = LD_Prem       + T-STA-DATA.Anl_Premium               
               LD_RskPrm     = LD_RskPrm     + T-STA-DATA.Rsk_Prm
               LD_Fees       = LD_Fees       + T-STA-DATA.Fees
               LD_Acq        = LD_Acq        + T-STA-DATA.Acquisition
               LD_Inv        = LD_Inv        + T-STA-DATA.Inv
               LD_Cash       = LD_Cash       + T-STA-DATA.SOP.

        IF LAST-OF(T-STA-DATA.Cur_Code) OR 
           LAST-OF(T-STA-DATA.Product) THEN DO:                   
            FIND CURRENCY WHERE CURRENCY.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
            IF AVAIL CURRENCY THEN 
                ASSIGN LC_Cur = CURRENCY.Cur_Desc.
            ELSE
                ASSIGN LC_Cur = "-".

            FIND PRODUCT WHERE PRODUCT.Product = T-STA-DATA.Product NO-LOCK NO-ERROR.
            IF AVAIL PRODUCT THEN
                ASSIGN LC_Product = PRODUCT.Prod_Desc.
            ELSE 
                ASSIGN LC_Product = "-".

            CREATE DOCDET.
            ASSIGN DOCDET.DocType     = {&REPORT-TYPE}
                   DOCDET.Pol_SerNO   = 0
                   DOCDET.Sub_SerNO   = 0
                   DOCDET.Det_Section = "1" /*Report Type*/
                   DOCDET.Det_Seq     = 0
                   DOCDET.Det_Fld1    = (IF TG-New = YES THEN "This Year Production" ELSE "All Years Production") + LC_DELM + STRING(TODAY,"99/99/9999")
                   DOCDET.Det_Fld2    = LC_FRQ + LC_DELM + SEL-Prod:LIST-ITEMS
                   DOCDET.Det_Fld3    = T-STA-DATA.Cur_Code + LC_DELM + T-STA-DATA.Product + LC_DELM + STRING(T-STA-DATA.UW_Year)
                   DOCDET.Det_Fld4    = "-"  + LC_DELM + "-"  + LC_DELM + STRING(LD_RskPrm) + LC_DELM + 
                                        STRING(LD_Fees)    + LC_DELM + STRING(LD_Acq)
                   DOCDET.Det_Fld5    = STRING(LI_InForce) + LC_DELM + STRING(LD_Prem)  + LC_DELM + STRING(LD_Inv) + LC_DELM + 
                                        STRING(LD_Cash)
                   DOCDET.Det_Fld6    = STRING(LD_Date,"99/99/9999") + LC_DELM + LC_Cur + LC_DELM + LC_Product
                   DOCDET.Det_Fld7    = "(4.1)   I n   F o r c e   P o r t f o l i o".
            RELEASE DOCDET.

            CREATE B-STA-DATA.
            BUFFER-COPY T-STA-DATA TO B-STA-DATA.
            ASSIGN B-STA-DATA.Count_Flag   = LI_InForce
                   B-STA-DATA.Anl_Premium  = LD_Prem                   
                   B-STA-DATA.Rsk_Prm      = LD_RskPrm
                   B-STA-DATA.Fees         = LD_Fees
                   B-STA-DATA.Acquisition  = LD_Acq
                   B-STA-DATA.Inv          = LD_Inv
                   B-STA-DATA.SOP          = LD_Cash.
        END.

        /*ALL PRODUCTS*********************************************************************/
        IF LAST-OF(T-STA-DATA.Cur_Code) THEN DO:

            ASSIGN LI_AllInForce = 0
                   LD_AllPrem    = 0
                   LD_AllRskPrm  = 0
                   LD_AllFees    = 0
                   LD_AllAcq     = 0
                   LD_AllInv     = 0
                   LD_AllCash    = 0.

            FIND FIRST B-STA-DATA NO-LOCK NO-ERROR.    
            FOR EACH B-STA-DATA WHERE B-STA-DATA.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK:
                
                ASSIGN LI_AllInForce = LI_AllInForce + B-STA-DATA.Count_Flag  
                       LD_AllPrem    = LD_AllPrem    + B-STA-DATA.Anl_Premium

                       LD_AllRskPrm  = LD_AllRskPrm  + B-STA-DATA.Rsk_Prm
                       LD_AllFees    = LD_AllFees    + B-STA-DATA.Fees
                       LD_AllAcq     = LD_AllAcq     + B-STA-DATA.Acquisition
                       LD_AllInv     = LD_AllInv     + B-STA-DATA.Inv
                       LD_AllCash    = LD_AllCash    + B-STA-DATA.SOP.

                
                FIND CURRENCY WHERE CURRENCY.Cur_Code = B-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
                IF AVAIL CURRENCY THEN 
                    ASSIGN LC_Cur = CURRENCY.Cur_Desc.
                ELSE
                    ASSIGN LC_Cur = "-".
    
                ASSIGN LC_Product = "All Products".                                            
            END.

            CREATE DOCDET.
            ASSIGN DOCDET.DocType     = {&REPORT-TYPE}
                   DOCDET.Pol_SerNO   = 0
                   DOCDET.Sub_SerNO   = 0
                   DOCDET.Det_Section = "1" /*Report Type*/
                   DOCDET.Det_Seq     = 0
                   DOCDET.Det_Fld1    = (IF TG-New = YES THEN "This Year Production" ELSE "All Years Production") + LC_DELM + STRING(TODAY,"99/99/9999")
                   DOCDET.Det_Fld2    = LC_FRQ + LC_DELM + SEL-Prod:LIST-ITEMS
                   DOCDET.Det_Fld3    = T-STA-DATA.Cur_Code + LC_DELM + "ZZZ|*" + LC_DELM + "-"
                   DOCDET.Det_Fld4    = "-"  + LC_DELM + "-" + LC_DELM + STRING(LD_AllRskPrm) + LC_DELM + 
                                        STRING(LD_AllFees)    + LC_DELM + STRING(LD_AllAcq)
                   DOCDET.Det_Fld5    = STRING(LI_AllInForce) + LC_DELM + STRING(LD_AllPrem)    + LC_DELM + STRING(LD_AllInv) + LC_DELM + 
                                        STRING(LD_AllCash)
                   DOCDET.Det_Fld6    = STRING(LD_Date,"99/99/9999") + LC_DELM + LC_Cur + LC_DELM + LC_Product
                   DOCDET.Det_Fld7    = "(4.1)   I n   F o r c e   P o r t f o l i o".
            RELEASE DOCDET.
            
            EMPTY TEMP-TABLE B-STA-DATA.
        END.
        /**********************************************************************************/
    END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDOCDET42 Main-Dlg 
PROCEDURE CreateDOCDET42 :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR LI_InForce      AS INT  NO-UNDO.
DEF VAR LD_Prem         AS DEC  NO-UNDO.
DEF VAR LD_RskPrm       AS DEC  NO-UNDO.
DEF VAR LD_Fees         AS DEC  NO-UNDO.
DEF VAR LD_Acq          AS DEC  NO-UNDO.
DEF VAR LD_Inv          AS DEC  NO-UNDO.
DEF VAR LD_Cash         AS DEC  NO-UNDO.

DEF VAR LI_AllInForce   AS INT  NO-UNDO.
DEF VAR LD_AllPrem      AS DEC  NO-UNDO.
DEF VAR LD_AllRskPrm    AS DEC  NO-UNDO.
DEF VAR LD_AllFees      AS DEC  NO-UNDO.
DEF VAR LD_AllAcq       AS DEC  NO-UNDO.
DEF VAR LD_AllInv       AS DEC  NO-UNDO.
DEF VAR LD_AllCash      AS DEC  NO-UNDO.

DEF VAR LC_Cur          AS CHAR NO-UNDO.
DEF VAR LC_Product      AS CHAR NO-UNDO.
DEF VAR J               AS INT  NO-UNDO.
                                        
DO WITH FRAME MAIN-DLG:
    FOR EACH DOCDET WHERE DOCDET.DocType = {&REPORT-TYPE}:
        DELETE DOCDET.
    END.
    
    /* Only In Force & New Production */
    FOR EACH T-STA-DATA WHERE T-STA-DATA.COUNT_Flag =  1 
                          AND T-STA-DATA.New_Prod         BREAK BY T-STA-DATA.Cur_Code
                                                                BY T-STA-DATA.Product:        
        IF FIRST-OF(T-STA-DATA.Cur_Code) OR 
           FIRST-OF(T-STA-DATA.Product) THEN DO:
            ASSIGN LI_InForce    = 0
                   LD_Prem       = 0
                   LD_RskPrm     = 0
                   LD_Fees       = 0
                   LD_Acq        = 0
                   LD_Inv        = 0
                   LD_Cash       = 0.
        END.
    
        ASSIGN LI_InForce    = LI_InForce    + T-STA-DATA.Count_Flag
               LD_Prem       = LD_Prem       + T-STA-DATA.Anl_Premium               
               LD_RskPrm     = LD_RskPrm     + T-STA-DATA.Rsk_Prm
               LD_Fees       = LD_Fees       + T-STA-DATA.Fees
               LD_Acq        = LD_Acq        + T-STA-DATA.Acquisition
               LD_Inv        = LD_Inv        + T-STA-DATA.Inv
               LD_Cash       = LD_Cash       + T-STA-DATA.SOP.

        IF LAST-OF(T-STA-DATA.Cur_Code) OR 
           LAST-OF(T-STA-DATA.Product) THEN DO:                   
            FIND CURRENCY WHERE CURRENCY.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
            IF AVAIL CURRENCY THEN 
                ASSIGN LC_Cur = CURRENCY.Cur_Desc.
            ELSE
                ASSIGN LC_Cur = "-".

            FIND PRODUCT WHERE PRODUCT.Product = T-STA-DATA.Product NO-LOCK NO-ERROR.
            IF AVAIL PRODUCT THEN
                ASSIGN LC_Product = PRODUCT.Prod_Desc.
            ELSE 
                ASSIGN LC_Product = "-".

            CREATE DOCDET.
            ASSIGN DOCDET.DocType     = {&REPORT-TYPE}
                   DOCDET.Pol_SerNO   = 0
                   DOCDET.Sub_SerNO   = 0
                   DOCDET.Det_Section = "1" /*Report Type*/
                   DOCDET.Det_Seq     = 0
                   DOCDET.Det_Fld1    = (IF TG-New = YES THEN "This Year Production" ELSE "All Years Production") + LC_DELM + STRING(TODAY,"99/99/9999")
                   DOCDET.Det_Fld2    = LC_FRQ + LC_DELM + SEL-Prod:LIST-ITEMS
                   DOCDET.Det_Fld3    = T-STA-DATA.Cur_Code + LC_DELM + T-STA-DATA.Product + LC_DELM + STRING(T-STA-DATA.UW_Year)
                   DOCDET.Det_Fld4    = "-"  + LC_DELM + "-"  + LC_DELM + STRING(LD_RskPrm) + LC_DELM + 
                                        STRING(LD_Fees)    + LC_DELM + STRING(LD_Acq)
                   DOCDET.Det_Fld5    = STRING(LI_InForce) + LC_DELM + STRING(LD_Prem)  + LC_DELM + STRING(LD_Inv) + LC_DELM + 
                                        STRING(LD_Cash)
                   DOCDET.Det_Fld6    = STRING(LD_Date,"99/99/9999") + LC_DELM + LC_Cur + LC_DELM + LC_Product
                   DOCDET.Det_Fld7    = "(4.2)   N e w   P r o d u c t i o n".
            RELEASE DOCDET.

            CREATE B-STA-DATA.
            BUFFER-COPY T-STA-DATA TO B-STA-DATA.
            ASSIGN B-STA-DATA.Count_Flag   = LI_InForce
                   B-STA-DATA.Anl_Premium  = LD_Prem                   
                   B-STA-DATA.Rsk_Prm      = LD_RskPrm
                   B-STA-DATA.Fees         = LD_Fees
                   B-STA-DATA.Acquisition  = LD_Acq
                   B-STA-DATA.Inv          = LD_Inv
                   B-STA-DATA.SOP          = LD_Cash.
        END.

        /*ALL PRODUCTS*********************************************************************/
        IF LAST-OF(T-STA-DATA.Cur_Code) THEN DO:

            ASSIGN LI_AllInForce = 0
                   LD_AllPrem    = 0
                   LD_AllRskPrm  = 0
                   LD_AllFees    = 0
                   LD_AllAcq     = 0
                   LD_AllInv     = 0
                   LD_AllCash    = 0.

            FIND FIRST B-STA-DATA NO-LOCK NO-ERROR.    
            FOR EACH B-STA-DATA WHERE B-STA-DATA.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK:
                
                ASSIGN LI_AllInForce = LI_AllInForce + B-STA-DATA.Count_Flag  
                       LD_AllPrem    = LD_AllPrem    + B-STA-DATA.Anl_Premium

                       LD_AllRskPrm  = LD_AllRskPrm  + B-STA-DATA.Rsk_Prm
                       LD_AllFees    = LD_AllFees    + B-STA-DATA.Fees
                       LD_AllAcq     = LD_AllAcq     + B-STA-DATA.Acquisition
                       LD_AllInv     = LD_AllInv     + B-STA-DATA.Inv
                       LD_AllCash    = LD_AllCash    + B-STA-DATA.SOP.

                
                FIND CURRENCY WHERE CURRENCY.Cur_Code = B-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
                IF AVAIL CURRENCY THEN 
                    ASSIGN LC_Cur = CURRENCY.Cur_Desc.
                ELSE
                    ASSIGN LC_Cur = "-".
    
                ASSIGN LC_Product = "All Products".                                            
            END.

            CREATE DOCDET.
            ASSIGN DOCDET.DocType     = {&REPORT-TYPE}
                   DOCDET.Pol_SerNO   = 0
                   DOCDET.Sub_SerNO   = 0
                   DOCDET.Det_Section = "1" /*Report Type*/
                   DOCDET.Det_Seq     = 0
                   DOCDET.Det_Fld1    = (IF TG-New = YES THEN "This Year Production" ELSE "All Years Production") + LC_DELM + STRING(TODAY,"99/99/9999")
                   DOCDET.Det_Fld2    = LC_FRQ + LC_DELM + SEL-Prod:LIST-ITEMS
                   DOCDET.Det_Fld3    = T-STA-DATA.Cur_Code + LC_DELM + "ZZZ|*" + LC_DELM + "-"
                   DOCDET.Det_Fld4    = "-"  + LC_DELM + "-" + LC_DELM + STRING(LD_AllRskPrm) + LC_DELM + 
                                        STRING(LD_AllFees)    + LC_DELM + STRING(LD_AllAcq)
                   DOCDET.Det_Fld5    = STRING(LI_AllInForce) + LC_DELM + STRING(LD_AllPrem)    + LC_DELM + STRING(LD_AllInv) + LC_DELM + 
                                        STRING(LD_AllCash)
                   DOCDET.Det_Fld6    = STRING(LD_Date,"99/99/9999") + LC_DELM + LC_Cur + LC_DELM + LC_Product
                   DOCDET.Det_Fld7    = "(4.2)   N e w   P r o d u c t i o n".
            RELEASE DOCDET.
            
            EMPTY TEMP-TABLE B-STA-DATA.
        END.
        /**********************************************************************************/
    END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDOCDETAgt Main-Dlg 
PROCEDURE CreateDOCDETAgt :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_Issued       AS INT  NO-UNDO.   
DEF VAR LD_IssPrem      AS DEC  NO-UNDO.
DEF VAR LI_InForce      AS INT  NO-UNDO.
DEF VAR LD_Prem         AS DEC  NO-UNDO.
DEF VAR LD_RskPrm       AS DEC  NO-UNDO.
DEF VAR LD_Fees         AS DEC  NO-UNDO.
DEF VAR LD_Acq          AS DEC  NO-UNDO.
DEF VAR LD_Inv          AS DEC  NO-UNDO.

DEF VAR LI_AllIssued    AS INT  NO-UNDO.   
DEF VAR LD_AllIssPrem   AS DEC  NO-UNDO.
DEF VAR LI_AllInForce   AS INT  NO-UNDO.
DEF VAR LD_AllPrem      AS DEC  NO-UNDO.
DEF VAR LD_AllRskPrm    AS DEC  NO-UNDO.
DEF VAR LD_AllFees      AS DEC  NO-UNDO.
DEF VAR LD_AllAcq       AS DEC  NO-UNDO.
DEF VAR LD_AllInv       AS DEC  NO-UNDO.

DEF VAR LC_Cur          AS CHAR NO-UNDO.
DEF VAR LC_Product      AS CHAR NO-UNDO.
DEF VAR LC_Agt          AS CHAR NO-UNDO.
DEF VAR J               AS INT  NO-UNDO.

DO WITH FRAME MAIN-DLG:
    FOR EACH DOCDET WHERE DOCDET.DocType = {&REPORT-TYPE}:
        DELETE DOCDET.
    END.

    FOR EACH T-STA-DATA BREAK BY T-STA-DATA.Agt_Code
                              BY T-STA-DATA.Cur_Code
                              BY T-STA-DATA.Product
                              BY T-STA-DATA.UW_Year:

        IF FIRST-OF(T-STA-DATA.Agt_Code) OR
           FIRST-OF(T-STA-DATA.Cur_Code) OR 
           FIRST-OF(T-STA-DATA.Product)  OR 
           FIRST-OF(T-STA-DATA.UW_Year) THEN DO:
            ASSIGN LI_Issued     = 0
                   LD_IssPrem    = 0
                   LI_InForce    = 0
                   LD_Prem       = 0

                   LD_RskPrm     = 0
                   LD_Fees       = 0
                   LD_Acq        = 0
                   LD_Inv        = 0.
        END.
    
        ASSIGN LI_Issued     = LI_Issued     + 1
               LD_IssPrem    = LD_IssPrem    + T-STA-DATA.Iss_Premium
               LI_InForce    = LI_InForce    + T-STA-DATA.Count_Flag
               LD_Prem       = LD_Prem       + T-STA-DATA.Anl_Premium               

               LD_RskPrm     = LD_RskPrm     + T-STA-DATA.Rsk_Prm
               LD_Fees       = LD_Fees       + T-STA-DATA.Fees
               LD_Acq        = LD_Acq        + T-STA-DATA.Acquisition
               LD_Inv        = LD_Inv        + T-STA-DATA.Inv.

        IF LAST-OF(T-STA-DATA.Agt_Code) OR
           LAST-OF(T-STA-DATA.Cur_Code) OR 
           LAST-OF(T-STA-DATA.Product)  OR 
           LAST-OF(T-STA-DATA.UW_Year) THEN DO:                   
            FIND CURRENCY WHERE CURRENCY.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
            IF AVAIL CURRENCY THEN 
                ASSIGN LC_Cur = CURRENCY.Cur_Desc.
            ELSE
                ASSIGN LC_Cur = "-".

            FIND PRODUCT WHERE PRODUCT.Product = T-STA-DATA.Product NO-LOCK NO-ERROR.
            IF AVAIL PRODUCT THEN
                ASSIGN LC_Product = PRODUCT.Prod_Desc.
            ELSE 
                ASSIGN LC_Product = "-".


            FIND AGENTS WHERE AGENTS.Agt_Code = T-STA-DATA.Agt_Code NO-LOCK NO-ERROR.
            IF AVAIL AGENTS THEN DO:
                FIND PERSONS WHERE PERSONS.PIN = AGENTS.PIN NO-LOCK NO-ERROR.
                IF AVAIL PERSONS THEN
                    ASSIGN LC_Agt = {incl\FullName.i}.
                ELSE ASSIGN LC_Agt = "-".
            END.
            ELSE DO:
                ASSIGN LC_Agt = "-".
            END.

            CREATE DOCDET.
            ASSIGN DOCDET.DocType     = {&REPORT-TYPE}
                   DOCDET.Pol_SerNO   = 0
                   DOCDET.Sub_SerNO   = 0
                   DOCDET.Det_Section = "1" /*Report Type*/
                   DOCDET.Det_Seq     = 0
                   DOCDET.Det_Fld1    = (IF TG-New = YES THEN "This Year Production" ELSE "All Years Production") + LC_DELM + STRING(TODAY,"99/99/9999")
                   DOCDET.Det_Fld2    = LC_FRQ + LC_DELM + SEL-Prod:LIST-ITEMS
                   DOCDET.Det_Fld3    = T-STA-DATA.Cur_Code + LC_DELM + T-STA-DATA.Product + LC_DELM + STRING(T-STA-DATA.UW_Year)
                   DOCDET.Det_Fld4    = STRING(LI_Issued)  + LC_DELM + STRING(LD_IssPrem)  + LC_DELM + STRING(LD_RskPrm) + LC_DELM + 
                                        STRING(LD_Fees)    + LC_DELM + STRING(LD_Acq)
                   DOCDET.Det_Fld5    = STRING(LI_InForce) + LC_DELM + STRING(LD_Prem)  + LC_DELM + STRING(LD_Inv)
                   DOCDET.Det_Fld6    = STRING(LD_Date,"99/99/9999") + LC_DELM + LC_Cur + LC_DELM + LC_Product
                   DOCDET.Det_Fld7    = TRIM(T-STA-DATA.Agt_Code) + LC_DELM + LC_Agt.
            RELEASE DOCDET.

            CREATE B-STA-DATA.
            BUFFER-COPY T-STA-DATA TO B-STA-DATA.
            ASSIGN B-STA-DATA.Iss_Premium  = LD_IssPrem
                   B-STA-DATA.Count_Flag   = LI_InForce
                   B-STA-DATA.Anl_Premium  = LD_Prem
                   B-STA-DATA.IssuedCount  = LI_Issued           
                   B-STA-DATA.Rsk_Prm      = LD_RskPrm
                   B-STA-DATA.Fees         = LD_Fees
                   B-STA-DATA.Acquisition  = LD_Acq
                   B-STA-DATA.Inv          = LD_Inv.
        END.

        /*ALL PRODUCTS*********************************************************************/
        IF LAST-OF(T-STA-DATA.Cur_Code) THEN DO:
            FIND FIRST B-STA-DATA NO-LOCK NO-ERROR.    
            FOR EACH B-STA-DATA WHERE B-STA-DATA.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK BREAK BY B-STA-DATA.UW_Year:
                IF FIRST-OF(B-STA-DATA.UW_Year) THEN DO:
                    ASSIGN LI_AllIssued  = 0
                           LD_AllIssPrem = 0
                           LI_AllInForce = 0
                           LD_AllPrem    = 0

                           LD_AllRskPrm  = 0
                           LD_AllFees    = 0
                           LD_AllAcq     = 0
                           LD_AllInv     = 0.
                END.

                ASSIGN LI_AllIssued  = LI_AllIssued  + B-STA-DATA.IssuedCount
                       LD_AllIssPrem = LD_AllIssPrem + B-STA-DATA.Iss_Premium 
                       LI_AllInForce = LI_AllInForce + B-STA-DATA.Count_Flag  
                       LD_AllPrem    = LD_AllPrem    + B-STA-DATA.Anl_Premium

                       LD_AllRskPrm  = LD_AllRskPrm  + B-STA-DATA.Rsk_Prm
                       LD_AllFees    = LD_AllFees    + B-STA-DATA.Fees
                       LD_AllAcq     = LD_AllAcq     + B-STA-DATA.Acquisition
                       LD_AllInv     = LD_AllInv     + B-STA-DATA.Inv.

                IF LAST-OF(B-STA-DATA.UW_Year) THEN DO:                    
                    FIND CURRENCY WHERE CURRENCY.Cur_Code = B-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
                    IF AVAIL CURRENCY THEN 
                        ASSIGN LC_Cur = CURRENCY.Cur_Desc.
                    ELSE
                        ASSIGN LC_Cur = "-".
        
                    ASSIGN LC_Product = "All Products".
                                                                   
                    CREATE DOCDET.
                    ASSIGN DOCDET.DocType     = {&REPORT-TYPE}
                           DOCDET.Pol_SerNO   = 0
                           DOCDET.Sub_SerNO   = 0
                           DOCDET.Det_Section = "1" /*Report Type*/
                           DOCDET.Det_Seq     = 0
                           DOCDET.Det_Fld1    = (IF TG-New = YES THEN "This Year Production" ELSE "All Years Production") + LC_DELM + STRING(TODAY,"99/99/9999")
                           DOCDET.Det_Fld2    = LC_FRQ + LC_DELM + SEL-Prod:LIST-ITEMS
                           DOCDET.Det_Fld3    = B-STA-DATA.Cur_Code + LC_DELM + "ZZZ|*" + LC_DELM + STRING(B-STA-DATA.UW_Year)
                           DOCDET.Det_Fld4    = STRING(LI_AllIssued)  + LC_DELM + STRING(LD_AllIssPrem) + LC_DELM + STRING(LD_AllRskPrm) + LC_DELM + 
                                                STRING(LD_AllFees)    + LC_DELM + STRING(LD_AllAcq)
                           DOCDET.Det_Fld5    = STRING(LI_AllInForce) + LC_DELM + STRING(LD_AllPrem)    + LC_DELM + STRING(LD_AllInv)
                           DOCDET.Det_Fld6    = STRING(LD_Date,"99/99/9999") + LC_DELM + LC_Cur + LC_DELM + LC_Product
                           DOCDET.Det_Fld7    = TRIM(B-STA-DATA.Agt_Code) + LC_DELM + LC_Agt.
                    RELEASE DOCDET.
                END.
            END.            
            
            EMPTY TEMP-TABLE B-STA-DATA.
        END.
        /**********************************************************************************/
    END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDOCDETTCH Main-Dlg 
PROCEDURE CreateDOCDETTCH :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LD_SAR          AS DEC  NO-UNDO.
DEF VAR LD_AnlPrem      AS DEC  NO-UNDO.
DEF VAR LD_RskPrm       AS DEC  NO-UNDO.
DEF VAR LD_Fees         AS DEC  NO-UNDO.
DEF VAR LD_Acq          AS DEC  NO-UNDO.
DEF VAR LD_Com          AS DEC  NO-UNDO.
DEF VAR LD_Alloc        AS DEC  NO-UNDO.
DEF VAR LD_MinCV        AS DEC  NO-UNDO.
DEF VAR LD_P1CV         AS DEC  NO-UNDO.
DEF VAR LD_P2CV         AS DEC  NO-UNDO.

DO WITH FRAME MAIN-DLG:
    FOR EACH DOCDET WHERE DOCDET.DocType = {&REPORT-TYPE}:
        DELETE DOCDET.
    END.

    FOR EACH T-TECHNICAL NO-LOCK 
        BREAK BY T-TECHNICAL.Cur_Code                                       
              BY T-TECHNICAL.YEAR_Seq:

        IF FIRST-OF(T-TECHNICAL.Cur_Code) OR           
           FIRST-OF(T-TECHNICAL.YEAR_Seq) THEN DO:
            ASSIGN LD_SAR     = 0
                   LD_AnlPrem = 0
                   LD_RskPrm  = 0
                   LD_Fees    = 0
                   LD_Acq     = 0
                   LD_Com     = 0
                   LD_Alloc   = 0
                   LD_MinCV   = 0
                   LD_P1CV    = 0
                   LD_P2CV    = 0.
        END.

        ASSIGN LD_SAR     = LD_SAR     + T-TECHNICAL.SumAtRisk   
               LD_AnlPrem = LD_AnlPrem + T-TECHNICAL.Premium
               LD_RskPrm  = LD_RskPrm  + T-TECHNICAL.RiskPrem
               LD_Fees    = LD_Fees    + T-TECHNICAL.Fees
               LD_Acq     = LD_Acq     + T-TECHNICAL.Acquisition 
               LD_Com     = LD_Com     + T-TECHNICAL.Commision   
               LD_Alloc   = LD_Alloc   + T-TECHNICAL.Allocation
               LD_MinCV   = LD_MinCV   + T-TECHNICAL.MinCashValue
               LD_P1CV    = LD_P1CV    + T-TECHNICAL.P1_CashValue
               LD_P2CV    = LD_P2CV    + T-TECHNICAL.P2_CashValue.

        
        CREATE DOCDET.
        ASSIGN DOCDET.DocType     = {&REPORT-TYPE}
               DOCDET.Pol_SerNO   = 0
               DOCDET.Sub_SerNO   = 0
               DOCDET.Det_Section = "2" /*Report Type*/
               DOCDET.Det_Seq     = 0
               DOCDET.Det_Fld1    = (IF TG-New = YES THEN "This Year Production" ELSE "All Years Production") + LC_DELM + STRING(TODAY,"99/99/9999")
               DOCDET.Det_Fld2    = LC_FRQ + LC_DELM + SEL-Prod:LIST-ITEMS 
               DOCDET.Det_Fld3    = T-TECHNICAL.Cur_Code  + LC_DELM + T-TECHNICAL.Product + LC_DELM + STRING(T-TECHNICAL.Year_Seq)
               DOCDET.Det_Fld4    = STRING(T-TECHNICAL.SumAtRisk)    + LC_DELM + STRING(T-TECHNICAL.Premium)      + LC_DELM + 
                                    STRING(T-TECHNICAL.RiskPrem)     + LC_DELM + STRING(T-TECHNICAL.Fees)
               DOCDET.Det_Fld5    = STRING(T-TECHNICAL.Acquisition)  + LC_DELM + STRING(T-TECHNICAL.Commision)    + LC_DELM +
                                    STRING(T-TECHNICAL.Allocation)   + LC_DELM 
               DOCDET.Det_Fld6    = STRING(LD_Date,"99/99/9999")     + LC_DELM + T-TECHNICAL.CYDesc + LC_DELM + T-TECHNICAL.ProdDesc 
               DOCDET.Det_Fld8    = STRING(T-TECHNICAL.MinCashValue) + LC_DELM + STRING(T-TECHNICAL.P1_CashValue) + LC_DELM +
                                    STRING(T-TECHNICAL.P2_CashValue). 
        RELEASE DOCDET.

        /* ALL PRODUCTS */
        IF LAST-OF(T-TECHNICAL.Cur_Code) OR       
           LAST-OF(T-TECHNICAL.YEAR_Seq) THEN DO:
            CREATE DOCDET.
            ASSIGN DOCDET.DocType     = {&REPORT-TYPE}
                   DOCDET.Pol_SerNO   = 0
                   DOCDET.Sub_SerNO   = 0
                   DOCDET.Det_Section = "2" /*Report Type*/
                   DOCDET.Det_Seq     = 0
                   DOCDET.Det_Fld1    = (IF TG-New = YES THEN "This Year Production" ELSE "All Years Production") + LC_DELM + STRING(TODAY,"99/99/9999")
                   DOCDET.Det_Fld2    = LC_FRQ + LC_DELM + SEL-Prod:LIST-ITEMS 
                   DOCDET.Det_Fld3    = T-TECHNICAL.Cur_Code  + LC_DELM + "ZZZ|All" + LC_DELM + STRING(T-TECHNICAL.Year_Seq)
                   DOCDET.Det_Fld4    = STRING(LD_SAR)    + LC_DELM + STRING(LD_AnlPrem) + LC_DELM + 
                                        STRING(LD_RskPrm) + LC_DELM + STRING(LD_Fees)
                   DOCDET.Det_Fld5    = STRING(LD_Acq)    + LC_DELM + STRING(LD_Com)     + LC_DELM +
                                        STRING(LD_Alloc)   + LC_DELM 
                   DOCDET.Det_Fld6    = STRING(LD_Date,"99/99/9999")     + LC_DELM + T-TECHNICAL.CYDesc + LC_DELM + "All Products" 
                   DOCDET.Det_Fld8    = STRING(LD_MinCV) + LC_DELM + STRING(LD_P1CV) + LC_DELM +
                                        STRING(LD_P2CV).              
            RELEASE DOCDET.
        END.

    END.

END.
              
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Dump1 Main-Dlg 
PROCEDURE Dump1 :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_Issued       AS INT  NO-UNDO.   
DEF VAR LD_IssPrem      AS DEC  NO-UNDO.
DEF VAR LI_InForce      AS INT  NO-UNDO.
DEF VAR LD_Prem         AS DEC  NO-UNDO.
DEF VAR LD_RskPrm       AS DEC  NO-UNDO.
DEF VAR LD_Fees         AS DEC  NO-UNDO.
DEF VAR LD_Acq          AS DEC  NO-UNDO.
DEF VAR LD_Inv          AS DEC  NO-UNDO.

DEF VAR LI_AllIssued    AS INT  NO-UNDO.   
DEF VAR LD_AllIssPrem   AS DEC  NO-UNDO.
DEF VAR LI_AllInForce   AS INT  NO-UNDO.
DEF VAR LD_AllPrem      AS DEC  NO-UNDO.
DEF VAR LD_AllRskPrm    AS DEC  NO-UNDO.
DEF VAR LD_AllFees      AS DEC  NO-UNDO.
DEF VAR LD_AllAcq       AS DEC  NO-UNDO.
DEF VAR LD_AllInv       AS DEC  NO-UNDO.

DEF VAR LC_Cur          AS CHAR NO-UNDO.
DEF VAR LC_Product      AS CHAR NO-UNDO.
DEF VAR J               AS INT  NO-UNDO.

DO WITH FRAME MAIN-DLG:
    OUTPUT STREAM T-STREAM TO VALUE(LC_File1).

    EXPORT STREAM T-STREAM DELIMITER "^"
                "C/Y"
                "Product"
                "U/W Year"
                "Issued Contracts"
                "Premium"
                "In Force Contracts"
                "Premium".

    FOR EACH T-STA-DATA BREAK BY T-STA-DATA.Cur_Code
                              BY T-STA-DATA.Product
                              BY T-STA-DATA.UW_Year:

        IF FIRST-OF(T-STA-DATA.Cur_Code) OR 
           FIRST-OF(T-STA-DATA.Product)  OR 
           FIRST-OF(T-STA-DATA.UW_Year) THEN DO:
            ASSIGN LI_Issued     = 0
                   LD_IssPrem    = 0
                   LI_InForce    = 0
                   LD_Prem       = 0

                   LD_RskPrm     = 0
                   LD_Fees       = 0
                   LD_Acq        = 0
                   LD_Inv        = 0.
        END.
    
        ASSIGN LI_Issued     = LI_Issued     + 1
               LD_IssPrem    = LD_IssPrem    + T-STA-DATA.Iss_Premium
               LI_InForce    = LI_InForce    + T-STA-DATA.Count_Flag
               LD_Prem       = LD_Prem       + T-STA-DATA.Anl_Premium               

               LD_RskPrm     = LD_RskPrm     + T-STA-DATA.Rsk_Prm
               LD_Fees       = LD_Fees       + T-STA-DATA.Fees
               LD_Acq        = LD_Acq        + T-STA-DATA.Acquisition
               LD_Inv        = LD_Inv        + T-STA-DATA.Inv.

        IF LAST-OF(T-STA-DATA.Cur_Code) OR 
           LAST-OF(T-STA-DATA.Product)  OR 
           LAST-OF(T-STA-DATA.UW_Year) THEN DO:                   
            FIND CURRENCY WHERE CURRENCY.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
            IF AVAIL CURRENCY THEN 
                ASSIGN LC_Cur = CURRENCY.Cur_Desc.
            ELSE
                ASSIGN LC_Cur = "-".

            FIND PRODUCT WHERE PRODUCT.Product = T-STA-DATA.Product NO-LOCK NO-ERROR.
            IF AVAIL PRODUCT THEN
                ASSIGN LC_Product = PRODUCT.Prod_Desc.
            ELSE 
                ASSIGN LC_Product = "-".


            /* Dump Recs to File */
            EXPORT STREAM T-STREAM DELIMITER "^"
                    T-STA-DATA.Cur_Code
                    T-STA-DATA.Product
                    T-STA-DATA.UW_Year
                    LI_Issued
                    LD_IssPrem
                    LI_InForce
                    LD_Prem.

            CREATE B-STA-DATA.
            BUFFER-COPY T-STA-DATA TO B-STA-DATA.
            ASSIGN B-STA-DATA.Iss_Premium  = LD_IssPrem
                   B-STA-DATA.Count_Flag   = LI_InForce
                   B-STA-DATA.Anl_Premium  = LD_Prem
                   B-STA-DATA.IssuedCount  = LI_Issued           
                   B-STA-DATA.Rsk_Prm      = LD_RskPrm
                   B-STA-DATA.Fees         = LD_Fees
                   B-STA-DATA.Acquisition  = LD_Acq
                   B-STA-DATA.Inv          = LD_Inv.            
        END.

        /*ALL PRODUCTS*********************************************************************/
        IF LAST-OF(T-STA-DATA.Cur_Code) THEN DO:
            FIND FIRST B-STA-DATA NO-LOCK NO-ERROR.    
            FOR EACH B-STA-DATA WHERE B-STA-DATA.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK BREAK BY B-STA-DATA.UW_Year:
                IF FIRST-OF(B-STA-DATA.UW_Year) THEN DO:
                    ASSIGN LI_AllIssued  = 0
                           LD_AllIssPrem = 0
                           LI_AllInForce = 0
                           LD_AllPrem    = 0

                           LD_AllRskPrm  = 0
                           LD_AllFees    = 0
                           LD_AllAcq     = 0
                           LD_AllInv     = 0.
                END.

                ASSIGN LI_AllIssued  = LI_AllIssued  + B-STA-DATA.IssuedCount
                       LD_AllIssPrem = LD_AllIssPrem + B-STA-DATA.Iss_Premium 
                       LI_AllInForce = LI_AllInForce + B-STA-DATA.Count_Flag  
                       LD_AllPrem    = LD_AllPrem    + B-STA-DATA.Anl_Premium

                       LD_AllRskPrm  = LD_AllRskPrm  + B-STA-DATA.Rsk_Prm
                       LD_AllFees    = LD_AllFees    + B-STA-DATA.Fees
                       LD_AllAcq     = LD_AllAcq     + B-STA-DATA.Acquisition
                       LD_AllInv     = LD_AllInv     + B-STA-DATA.Inv.

                IF LAST-OF(B-STA-DATA.UW_Year) THEN DO:                    
                    FIND CURRENCY WHERE CURRENCY.Cur_Code = B-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
                    IF AVAIL CURRENCY THEN 
                        ASSIGN LC_Cur = CURRENCY.Cur_Desc.
                    ELSE
                        ASSIGN LC_Cur = "-".
        
                    ASSIGN LC_Product = "All Products".
                                                                   
                    /* Dump Recs to File */
                    EXPORT STREAM T-STREAM DELIMITER "^"
                            B-STA-DATA.Cur_Code
                            "All Products"
                            B-STA-DATA.UW_Year
                            LI_AllIssued
                            LD_AllIssPrem
                            LI_AllInForce
                            LD_AllPrem.
                END.
            END.            
            
            EMPTY TEMP-TABLE B-STA-DATA.
        END.
        /**********************************************************************************/
    END.
    OUTPUT STREAM T-STREAM CLOSE.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Dump1Agt Main-Dlg 
PROCEDURE Dump1Agt :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_Issued       AS INT  NO-UNDO.   
DEF VAR LD_IssPrem      AS DEC  NO-UNDO.
DEF VAR LI_InForce      AS INT  NO-UNDO.
DEF VAR LD_Prem         AS DEC  NO-UNDO.
DEF VAR LD_RskPrm       AS DEC  NO-UNDO.
DEF VAR LD_Fees         AS DEC  NO-UNDO.
DEF VAR LD_Acq          AS DEC  NO-UNDO.
DEF VAR LD_Inv          AS DEC  NO-UNDO.

DEF VAR LI_AllIssued    AS INT  NO-UNDO.   
DEF VAR LD_AllIssPrem   AS DEC  NO-UNDO.
DEF VAR LI_AllInForce   AS INT  NO-UNDO.
DEF VAR LD_AllPrem      AS DEC  NO-UNDO.
DEF VAR LD_AllRskPrm    AS DEC  NO-UNDO.
DEF VAR LD_AllFees      AS DEC  NO-UNDO.
DEF VAR LD_AllAcq       AS DEC  NO-UNDO.
DEF VAR LD_AllInv       AS DEC  NO-UNDO.

DEF VAR LC_Cur          AS CHAR NO-UNDO.
DEF VAR LC_Product      AS CHAR NO-UNDO.
DEF VAR LC_Agt          AS CHAR NO-UNDO.
DEF VAR J               AS INT  NO-UNDO.

DO WITH FRAME MAIN-DLG:
    OUTPUT STREAM T-STREAM TO VALUE(LC_File1).

    EXPORT STREAM T-STREAM DELIMITER "^"
                "Agent Code"
                "Agent Name"
                "C/Y"
                "Product"
                "U/W Year"
                "Issued Contracts"
                "Premium"
                "In Force Contracts"
                "Premium".
    
    FOR EACH T-STA-DATA BREAK BY T-STA-DATA.Agt_Code
                              BY T-STA-DATA.Cur_Code
                              BY T-STA-DATA.Product
                              BY T-STA-DATA.UW_Year:

        IF FIRST-OF(T-STA-DATA.Agt_Code) OR
           FIRST-OF(T-STA-DATA.Cur_Code) OR 
           FIRST-OF(T-STA-DATA.Product)  OR 
           FIRST-OF(T-STA-DATA.UW_Year) THEN DO:
            ASSIGN LI_Issued     = 0
                   LD_IssPrem    = 0
                   LI_InForce    = 0
                   LD_Prem       = 0

                   LD_RskPrm     = 0
                   LD_Fees       = 0
                   LD_Acq        = 0
                   LD_Inv        = 0.
        END.
    
        ASSIGN LI_Issued     = LI_Issued     + 1
               LD_IssPrem    = LD_IssPrem    + T-STA-DATA.Iss_Premium
               LI_InForce    = LI_InForce    + T-STA-DATA.Count_Flag
               LD_Prem       = LD_Prem       + T-STA-DATA.Anl_Premium               

               LD_RskPrm     = LD_RskPrm     + T-STA-DATA.Rsk_Prm
               LD_Fees       = LD_Fees       + T-STA-DATA.Fees
               LD_Acq        = LD_Acq        + T-STA-DATA.Acquisition
               LD_Inv        = LD_Inv        + T-STA-DATA.Inv.

        IF LAST-OF(T-STA-DATA.Agt_Code) OR
           LAST-OF(T-STA-DATA.Cur_Code) OR 
           LAST-OF(T-STA-DATA.Product)  OR 
           LAST-OF(T-STA-DATA.UW_Year) THEN DO:                   
            FIND CURRENCY WHERE CURRENCY.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
            IF AVAIL CURRENCY THEN 
                ASSIGN LC_Cur = CURRENCY.Cur_Desc.
            ELSE
                ASSIGN LC_Cur = "-".

            FIND PRODUCT WHERE PRODUCT.Product = T-STA-DATA.Product NO-LOCK NO-ERROR.
            IF AVAIL PRODUCT THEN
                ASSIGN LC_Product = PRODUCT.Prod_Desc.
            ELSE 
                ASSIGN LC_Product = "-".


            FIND AGENTS WHERE AGENTS.Agt_Code = T-STA-DATA.Agt_Code NO-LOCK NO-ERROR.
            IF AVAIL AGENTS THEN DO:
                FIND PERSONS WHERE PERSONS.PIN = AGENTS.PIN NO-LOCK NO-ERROR.
                IF AVAIL PERSONS THEN
                    ASSIGN LC_Agt = {incl\FullName.i}.
                ELSE ASSIGN LC_Agt = "-".
            END.
            ELSE DO:
                ASSIGN LC_Agt = "-".
            END.

            /* Dump Recs to File */
            EXPORT STREAM T-STREAM DELIMITER "^"
                    TRIM(T-STA-DATA.Agt_Code)
                    LC_Agt
                    T-STA-DATA.Cur_Code
                    T-STA-DATA.Product
                    T-STA-DATA.UW_Year
                    LI_Issued
                    LD_IssPrem
                    LI_InForce
                    LD_Prem.
            
            CREATE B-STA-DATA.
            BUFFER-COPY T-STA-DATA TO B-STA-DATA.
            ASSIGN B-STA-DATA.Iss_Premium  = LD_IssPrem
                   B-STA-DATA.Count_Flag   = LI_InForce
                   B-STA-DATA.Anl_Premium  = LD_Prem
                   B-STA-DATA.IssuedCount  = LI_Issued           
                   B-STA-DATA.Rsk_Prm      = LD_RskPrm
                   B-STA-DATA.Fees         = LD_Fees
                   B-STA-DATA.Acquisition  = LD_Acq
                   B-STA-DATA.Inv          = LD_Inv.
        END.

        /*ALL PRODUCTS*********************************************************************/
        IF LAST-OF(T-STA-DATA.Cur_Code) THEN DO:
            FIND FIRST B-STA-DATA NO-LOCK NO-ERROR.    
            FOR EACH B-STA-DATA WHERE B-STA-DATA.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK BREAK BY B-STA-DATA.UW_Year:
                IF FIRST-OF(B-STA-DATA.UW_Year) THEN DO:
                    ASSIGN LI_AllIssued  = 0
                           LD_AllIssPrem = 0
                           LI_AllInForce = 0
                           LD_AllPrem    = 0

                           LD_AllRskPrm  = 0
                           LD_AllFees    = 0
                           LD_AllAcq     = 0
                           LD_AllInv     = 0.
                END.

                ASSIGN LI_AllIssued  = LI_AllIssued  + B-STA-DATA.IssuedCount
                       LD_AllIssPrem = LD_AllIssPrem + B-STA-DATA.Iss_Premium 
                       LI_AllInForce = LI_AllInForce + B-STA-DATA.Count_Flag  
                       LD_AllPrem    = LD_AllPrem    + B-STA-DATA.Anl_Premium

                       LD_AllRskPrm  = LD_AllRskPrm  + B-STA-DATA.Rsk_Prm
                       LD_AllFees    = LD_AllFees    + B-STA-DATA.Fees
                       LD_AllAcq     = LD_AllAcq     + B-STA-DATA.Acquisition
                       LD_AllInv     = LD_AllInv     + B-STA-DATA.Inv.

                IF LAST-OF(B-STA-DATA.UW_Year) THEN DO:                    
                    FIND CURRENCY WHERE CURRENCY.Cur_Code = B-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
                    IF AVAIL CURRENCY THEN 
                        ASSIGN LC_Cur = CURRENCY.Cur_Desc.
                    ELSE
                        ASSIGN LC_Cur = "-".
        
                    ASSIGN LC_Product = "All Products".

                    EXPORT STREAM T-STREAM DELIMITER "^"
                            TRIM(B-STA-DATA.Agt_Code)
                            LC_Agt
                            B-STA-DATA.Cur_Code
                            "All Products"
                            B-STA-DATA.UW_Year
                            LI_AllIssued
                            LD_AllIssPrem
                            LI_AllInForce
                            LD_AllPrem.
                END.
            END.            
            
            EMPTY TEMP-TABLE B-STA-DATA.
        END.
        /**********************************************************************************/
    END.
    OUTPUT STREAM T-STREAM CLOSE.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Dump2 Main-Dlg 
PROCEDURE Dump2 :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_InForce      AS INT  NO-UNDO.
DEF VAR LD_Prem         AS DEC  NO-UNDO.
DEF VAR LD_VAR1         AS DEC  NO-UNDO.
DEF VAR LD_SAR          AS DEC  NO-UNDO.
DEF VAR LD_VAR2         AS DEC  NO-UNDO.
DEF VAR LD_PolAge       AS DEC  NO-UNDO.
DEF VAR LD_TermAge      AS DEC  NO-UNDO.
DEF VAR LD_Age          AS DEC  NO-UNDO.

DEF VAR LI_AllInForce   AS INT  NO-UNDO.
DEF VAR LD_AllPrem      AS DEC  NO-UNDO.
DEF VAR LD_AllAge       AS DEC  NO-UNDO.
DEF VAR LD_AllVAR1      AS DEC  NO-UNDO.
DEF VAR LD_AllSAR       AS DEC  NO-UNDO.
DEF VAR LD_AllVAR2      AS DEC  NO-UNDO.
DEF VAR LD_AllPolAge    AS DEC  NO-UNDO.
DEF VAR LD_AllTermAge   AS DEC  NO-UNDO.

DEF VAR LC_Cur          AS CHAR NO-UNDO.
DEF VAR LC_Product      AS CHAR NO-UNDO.
DEF VAR J               AS INT  NO-UNDO.

DO WITH FRAME MAIN-DLG:
    OUTPUT STREAM T-STREAM TO VALUE(LC_File2).

    EXPORT STREAM T-STREAM DELIMITER "^"                    
                    "C/Y"
                    "Product"
                    "Age"
                    "Premium"
                    "Var"
                    "Sum @ Risk"
                    "Var"
                    "Policy Age"
                    "Term Age"
                    "Remain".

    /* Only In Force */
    FOR EACH T-STA-DATA WHERE T-STA-DATA.COUNT_Flag =  1 BREAK BY T-STA-DATA.Cur_Code
                                                               BY T-STA-DATA.Product:

        IF FIRST-OF(T-STA-DATA.Cur_Code) OR 
           FIRST-OF(T-STA-DATA.Product) THEN DO:
            ASSIGN LI_InForce    = 0
                   LD_Prem       = 0
                   LD_Age        = 0
                   LD_VAR1       = 0
                   LD_SAR        = 0
                   LD_VAR2       = 0
                   LD_PolAge     = 0
                   LD_TermAge    = 0.
                   
        END.
    
        ASSIGN LI_InForce    = LI_InForce    + T-STA-DATA.Count_Flag
               LD_Prem       = LD_Prem       + T-STA-DATA.Anl_Premium
               LD_Age        = LD_Age        + T-STA-DATA.Age 
               LD_VAR1       = LD_VAR1       + T-STA-DATA.Cap_Var
               LD_SAR        = LD_SAR        + T-STA-DATA.SAR
               LD_VAR2       = LD_VAR2       + T-STA-DATA.VAR_Rate
               LD_PolAge     = LD_PolAge     + T-STA-DATA.Pol_Age
               LD_TermAge    = LD_TermAge    + T-STA-DATA.Term_Age.
               

        IF LAST-OF(T-STA-DATA.Cur_Code) OR 
           LAST-OF(T-STA-DATA.Product) THEN DO:                   
            FIND CURRENCY WHERE CURRENCY.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
            IF AVAIL CURRENCY THEN 
                ASSIGN LC_Cur = CURRENCY.Cur_Desc.
            ELSE
                ASSIGN LC_Cur = "-".

            FIND PRODUCT WHERE PRODUCT.Product = T-STA-DATA.Product NO-LOCK NO-ERROR.
            IF AVAIL PRODUCT THEN
                ASSIGN LC_Product = PRODUCT.Prod_Desc.
            ELSE 
                ASSIGN LC_Product = "-".
                                               
            /* Dump Recs to File */
            EXPORT STREAM T-STREAM DELIMITER "^"                    
                    T-STA-DATA.Cur_Code
                    T-STA-DATA.Product 
                    ROUND((LD_Age / LI_InForce),2)
                    ROUND((LD_Prem / LI_Inforce),2)
                    ROUND((LD_VAR2 / LI_InForce),2)
                    ROUND((LD_SAR / LI_Inforce),2)
                    ROUND((LD_VAR1 / LI_Inforce),2)
                    ROUND((LD_PolAge / LI_InForce),2)
                    ROUND((LD_TermAge / LI_InForce),2)
                    (ROUND((LD_TermAge / LI_InForce),2) - ROUND((LD_Age / LI_InForce),2)).

            CREATE B-STA-DATA.
            BUFFER-COPY T-STA-DATA TO B-STA-DATA.
            ASSIGN B-STA-DATA.Count_Flag   = LI_InForce
                   B-STA-DATA.Anl_Premium  = LD_Prem
                   B-STA-DATA.Age          = LD_Age  
                   B-STA-DATA.Cap_Var      = LD_VAR1
                   B-STA-DATA.SAR          = LD_SAR
                   B-STA-DATA.Var_Rate     = LD_VAr2
                   B-STA-DATA.Pol_Age      = LD_PolAge
                   B-STA-DATA.TERM_Age     = LD_TermAge
                   /*B-STA-DATA.             = LD_Remain ??*/.
        END.

        /*ALL PRODUCTS*********************************************************************/
        IF LAST-OF(T-STA-DATA.Cur_Code) THEN DO:

            ASSIGN LI_AllInForce = 0
                   LD_AllPrem    = 0
                   LD_AllAge     = 0 
                   LD_AllVAR1    = 0
                   LD_AllSAR     = 0
                   LD_AllVAR2    = 0
                   LD_AllPolAge  = 0
                   LD_AllTermAge = 0.

            FIND FIRST B-STA-DATA NO-LOCK NO-ERROR.    
            FOR EACH B-STA-DATA WHERE B-STA-DATA.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK:
                
                ASSIGN LI_AllInForce = LI_AllInForce + B-STA-DATA.Count_Flag  
                       LD_AllPrem    = LD_AllPrem    + B-STA-DATA.Anl_Premium
                       LD_AllAge     = LD_AllAge     + B-STA-DATA.Age
                       LD_AllVAR1    = LD_AllVAR1    + B-STA-DATA.Cap_Var 
                       LD_AllSAR     = LD_AllSAR     + B-STA-DATA.SAR
                       LD_ALLVAR2    = LD_AllVAR2    + B-STA-DATA.VAR_Rate
                       LD_AllPolAge  = LD_ALLPolAge  + B-STA-DATA.Pol_Age
                       LD_AllTermAge = LD_AllTermAge + B-STA-DATA.Term_Age.

                FIND CURRENCY WHERE CURRENCY.Cur_Code = B-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
                IF AVAIL CURRENCY THEN 
                    ASSIGN LC_Cur = CURRENCY.Cur_Desc.
                ELSE
                    ASSIGN LC_Cur = "-".
    
                ASSIGN LC_Product = "All Products".                                            
            END.
                                                                            
            EXPORT STREAM T-STREAM DELIMITER "^"                    
                    T-STA-DATA.Cur_Code
                    "All Products" 
                    ROUND((LD_AllAge / LI_AllInForce),2)
                    ROUND((LD_AllPrem / LI_AllInforce),2)
                    ROUND((LD_AllVAR2 / LI_AllInForce),2)
                    ROUND((LD_AllSAR / LI_AllInforce),2)
                    ROUND((LD_AllVAR1 / LI_AllInforce),2)
                    ROUND((LD_AllPolAge / LI_AllInForce),2)
                    ROUND((LD_AllTermAge / LI_AllInForce),2)
                    (ROUND((LD_AllTermAge / LI_AllInForce),2) - ROUND((LD_AllAge / LI_AllInForce),2)).

            EMPTY TEMP-TABLE B-STA-DATA.
        END.
        /**********************************************************************************/
    END.
    OUTPUT STREAM T-STREAM CLOSE.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Dump41 Main-Dlg 
PROCEDURE Dump41 :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR LI_InForce      AS INT  NO-UNDO.
DEF VAR LD_Prem         AS DEC  NO-UNDO.
DEF VAR LD_RskPrm       AS DEC  NO-UNDO.
DEF VAR LD_Fees         AS DEC  NO-UNDO.
DEF VAR LD_Acq          AS DEC  NO-UNDO.
DEF VAR LD_Inv          AS DEC  NO-UNDO.
DEF VAR LD_Cash         AS DEC  NO-UNDO.

DEF VAR LI_AllInForce   AS INT  NO-UNDO.
DEF VAR LD_AllPrem      AS DEC  NO-UNDO.
DEF VAR LD_AllRskPrm    AS DEC  NO-UNDO.
DEF VAR LD_AllFees      AS DEC  NO-UNDO.
DEF VAR LD_AllAcq       AS DEC  NO-UNDO.
DEF VAR LD_AllInv       AS DEC  NO-UNDO.
DEF VAR LD_AllCash      AS DEC  NO-UNDO.

DEF VAR LC_Cur          AS CHAR NO-UNDO.
DEF VAR LC_Product      AS CHAR NO-UNDO.
DEF VAR J               AS INT  NO-UNDO.

DO WITH FRAME MAIN-DLG:
    OUTPUT STREAM T-STREAM TO VALUE(LC_File41).
    
    EXPORT STREAM T-STREAM DELIMITER "^"                    
            "C/Y"
            "Product"
            "Nbr"
            "Premium"
            "Risk Prmium"
            "Fees"
            "Investment"
            "Acquisition"
            "Cash Value".
    /* Only In Force */
    FOR EACH T-STA-DATA WHERE T-STA-DATA.COUNT_Flag =  1 BREAK BY T-STA-DATA.Cur_Code
                                                               BY T-STA-DATA.Product:

        IF FIRST-OF(T-STA-DATA.Cur_Code) OR 
           FIRST-OF(T-STA-DATA.Product) THEN DO:
            ASSIGN LI_InForce    = 0
                   LD_Prem       = 0
                   LD_RskPrm     = 0
                   LD_Fees       = 0
                   LD_Acq        = 0
                   LD_Inv        = 0
                   LD_Cash       = 0.
        END.
    
        ASSIGN LI_InForce    = LI_InForce    + T-STA-DATA.Count_Flag
               LD_Prem       = LD_Prem       + T-STA-DATA.Anl_Premium               
               LD_RskPrm     = LD_RskPrm     + T-STA-DATA.Rsk_Prm
               LD_Fees       = LD_Fees       + T-STA-DATA.Fees
               LD_Acq        = LD_Acq        + T-STA-DATA.Acquisition
               LD_Inv        = LD_Inv        + T-STA-DATA.Inv
               LD_Cash       = LD_Cash       + T-STA-DATA.SOP.

        IF LAST-OF(T-STA-DATA.Cur_Code) OR 
           LAST-OF(T-STA-DATA.Product) THEN DO:                   
            FIND CURRENCY WHERE CURRENCY.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
            IF AVAIL CURRENCY THEN 
                ASSIGN LC_Cur = CURRENCY.Cur_Desc.
            ELSE
                ASSIGN LC_Cur = "-".

            FIND PRODUCT WHERE PRODUCT.Product = T-STA-DATA.Product NO-LOCK NO-ERROR.
            IF AVAIL PRODUCT THEN
                ASSIGN LC_Product = PRODUCT.Prod_Desc.
            ELSE 
                ASSIGN LC_Product = "-".

            /* Dump Recs to File */
            EXPORT STREAM T-STREAM DELIMITER "^"                    
                    T-STA-DATA.Cur_Code
                    T-STA-DATA.Product
                    LI_InForce
                    LD_Prem
                    LD_RskPrm
                    LD_Fees
                    LD_Inv
                    LD_Acq
                    LD_Cash.

            CREATE B-STA-DATA.
            BUFFER-COPY T-STA-DATA TO B-STA-DATA.
            ASSIGN B-STA-DATA.Count_Flag   = LI_InForce
                   B-STA-DATA.Anl_Premium  = LD_Prem                   
                   B-STA-DATA.Rsk_Prm      = LD_RskPrm
                   B-STA-DATA.Fees         = LD_Fees
                   B-STA-DATA.Acquisition  = LD_Acq
                   B-STA-DATA.Inv          = LD_Inv
                   B-STA-DATA.SOP          = LD_Cash.
        END.

        /*ALL PRODUCTS*********************************************************************/
        IF LAST-OF(T-STA-DATA.Cur_Code) THEN DO:

            ASSIGN LI_AllInForce = 0
                   LD_AllPrem    = 0
                   LD_AllRskPrm  = 0
                   LD_AllFees    = 0
                   LD_AllAcq     = 0
                   LD_AllInv     = 0
                   LD_AllCash    = 0.

            FIND FIRST B-STA-DATA NO-LOCK NO-ERROR.    
            FOR EACH B-STA-DATA WHERE B-STA-DATA.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK:
                
                ASSIGN LI_AllInForce = LI_AllInForce + B-STA-DATA.Count_Flag  
                       LD_AllPrem    = LD_AllPrem    + B-STA-DATA.Anl_Premium

                       LD_AllRskPrm  = LD_AllRskPrm  + B-STA-DATA.Rsk_Prm
                       LD_AllFees    = LD_AllFees    + B-STA-DATA.Fees
                       LD_AllAcq     = LD_AllAcq     + B-STA-DATA.Acquisition
                       LD_AllInv     = LD_AllInv     + B-STA-DATA.Inv
                       LD_AllCash    = LD_AllCash    + B-STA-DATA.SOP.

                
                FIND CURRENCY WHERE CURRENCY.Cur_Code = B-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
                IF AVAIL CURRENCY THEN 
                    ASSIGN LC_Cur = CURRENCY.Cur_Desc.
                ELSE
                    ASSIGN LC_Cur = "-".
    
                ASSIGN LC_Product = "All Products".                                            
            END.

            EXPORT STREAM T-STREAM DELIMITER "^"                    
                    T-STA-DATA.Cur_Code
                    "All Products"
                    LI_AllInForce
                    LD_AllPrem
                    LD_AllRskPrm
                    LD_AllFees
                    LD_AllInv
                    LD_AllAcq
                    LD_AllCash.
            
            EMPTY TEMP-TABLE B-STA-DATA.
        END.
        /**********************************************************************************/
    END.
    OUTPUT STREAM T-STREAM CLOSE.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Dump42 Main-Dlg 
PROCEDURE Dump42 :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR LI_InForce      AS INT  NO-UNDO.
DEF VAR LD_Prem         AS DEC  NO-UNDO.
DEF VAR LD_RskPrm       AS DEC  NO-UNDO.
DEF VAR LD_Fees         AS DEC  NO-UNDO.
DEF VAR LD_Acq          AS DEC  NO-UNDO.
DEF VAR LD_Inv          AS DEC  NO-UNDO.
DEF VAR LD_Cash         AS DEC  NO-UNDO.

DEF VAR LI_AllInForce   AS INT  NO-UNDO.
DEF VAR LD_AllPrem      AS DEC  NO-UNDO.
DEF VAR LD_AllRskPrm    AS DEC  NO-UNDO.
DEF VAR LD_AllFees      AS DEC  NO-UNDO.
DEF VAR LD_AllAcq       AS DEC  NO-UNDO.
DEF VAR LD_AllInv       AS DEC  NO-UNDO.
DEF VAR LD_AllCash      AS DEC  NO-UNDO.

DEF VAR LC_Cur          AS CHAR NO-UNDO.
DEF VAR LC_Product      AS CHAR NO-UNDO.
DEF VAR J               AS INT  NO-UNDO.
                                        
DO WITH FRAME MAIN-DLG:
    OUTPUT STREAM T-STREAM TO VALUE(LC_File42).
    
    EXPORT STREAM T-STREAM DELIMITER "^"                    
            "C/Y"
            "Product"
            "Nbr"
            "Premium"
            "Risk Prmium"
            "Fees"
            "Investment"
            "Acquisition"
            "Cash Value".

    /* Only In Force & New Production */
    FOR EACH T-STA-DATA WHERE T-STA-DATA.COUNT_Flag =  1 
                          AND T-STA-DATA.New_Prod         BREAK BY T-STA-DATA.Cur_Code
                                                                BY T-STA-DATA.Product:        
        IF FIRST-OF(T-STA-DATA.Cur_Code) OR 
           FIRST-OF(T-STA-DATA.Product) THEN DO:
            ASSIGN LI_InForce    = 0
                   LD_Prem       = 0
                   LD_RskPrm     = 0
                   LD_Fees       = 0
                   LD_Acq        = 0
                   LD_Inv        = 0
                   LD_Cash       = 0.
        END.
    
        ASSIGN LI_InForce    = LI_InForce    + T-STA-DATA.Count_Flag
               LD_Prem       = LD_Prem       + T-STA-DATA.Anl_Premium               
               LD_RskPrm     = LD_RskPrm     + T-STA-DATA.Rsk_Prm
               LD_Fees       = LD_Fees       + T-STA-DATA.Fees
               LD_Acq        = LD_Acq        + T-STA-DATA.Acquisition
               LD_Inv        = LD_Inv        + T-STA-DATA.Inv
               LD_Cash       = LD_Cash       + T-STA-DATA.SOP.

        IF LAST-OF(T-STA-DATA.Cur_Code) OR 
           LAST-OF(T-STA-DATA.Product) THEN DO:                   
            FIND CURRENCY WHERE CURRENCY.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
            IF AVAIL CURRENCY THEN 
                ASSIGN LC_Cur = CURRENCY.Cur_Desc.
            ELSE
                ASSIGN LC_Cur = "-".

            FIND PRODUCT WHERE PRODUCT.Product = T-STA-DATA.Product NO-LOCK NO-ERROR.
            IF AVAIL PRODUCT THEN
                ASSIGN LC_Product = PRODUCT.Prod_Desc.
            ELSE 
                ASSIGN LC_Product = "-".

            /* Dump Recs to File */
            EXPORT STREAM T-STREAM DELIMITER "^"                    
                    T-STA-DATA.Cur_Code
                    T-STA-DATA.Product
                    LI_InForce
                    LD_Prem
                    LD_RskPrm
                    LD_Fees
                    LD_Inv
                    LD_Acq
                    LD_Cash.

            CREATE B-STA-DATA.
            BUFFER-COPY T-STA-DATA TO B-STA-DATA.
            ASSIGN B-STA-DATA.Count_Flag   = LI_InForce
                   B-STA-DATA.Anl_Premium  = LD_Prem                   
                   B-STA-DATA.Rsk_Prm      = LD_RskPrm
                   B-STA-DATA.Fees         = LD_Fees
                   B-STA-DATA.Acquisition  = LD_Acq
                   B-STA-DATA.Inv          = LD_Inv
                   B-STA-DATA.SOP          = LD_Cash.
        END.

        /*ALL PRODUCTS*********************************************************************/
        IF LAST-OF(T-STA-DATA.Cur_Code) THEN DO:

            ASSIGN LI_AllInForce = 0
                   LD_AllPrem    = 0
                   LD_AllRskPrm  = 0
                   LD_AllFees    = 0
                   LD_AllAcq     = 0
                   LD_AllInv     = 0
                   LD_AllCash    = 0.

            FIND FIRST B-STA-DATA NO-LOCK NO-ERROR.    
            FOR EACH B-STA-DATA WHERE B-STA-DATA.Cur_Code = T-STA-DATA.Cur_Code NO-LOCK:
                
                ASSIGN LI_AllInForce = LI_AllInForce + B-STA-DATA.Count_Flag  
                       LD_AllPrem    = LD_AllPrem    + B-STA-DATA.Anl_Premium

                       LD_AllRskPrm  = LD_AllRskPrm  + B-STA-DATA.Rsk_Prm
                       LD_AllFees    = LD_AllFees    + B-STA-DATA.Fees
                       LD_AllAcq     = LD_AllAcq     + B-STA-DATA.Acquisition
                       LD_AllInv     = LD_AllInv     + B-STA-DATA.Inv
                       LD_AllCash    = LD_AllCash    + B-STA-DATA.SOP.

                
                FIND CURRENCY WHERE CURRENCY.Cur_Code = B-STA-DATA.Cur_Code NO-LOCK NO-ERROR.
                IF AVAIL CURRENCY THEN 
                    ASSIGN LC_Cur = CURRENCY.Cur_Desc.
                ELSE
                    ASSIGN LC_Cur = "-".
    
                ASSIGN LC_Product = "All Products".                                            
            END.

            EXPORT STREAM T-STREAM DELIMITER "^"                    
                    T-STA-DATA.Cur_Code
                    "All Products"
                    LI_AllInForce
                    LD_AllPrem
                    LD_AllRskPrm
                    LD_AllFees
                    LD_AllInv
                    LD_AllAcq
                    LD_AllCash.

            EMPTY TEMP-TABLE B-STA-DATA.
        END.
        /**********************************************************************************/
    END.
    OUTPUT STREAM T-STREAM CLOSE.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpTCH Main-Dlg 
PROCEDURE DumpTCH :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LD_SAR          AS DEC  NO-UNDO.
DEF VAR LD_AnlPrem      AS DEC  NO-UNDO.
DEF VAR LD_RskPrm       AS DEC  NO-UNDO.
DEF VAR LD_Fees         AS DEC  NO-UNDO.
DEF VAR LD_Acq          AS DEC  NO-UNDO.
DEF VAR LD_Com          AS DEC  NO-UNDO.
DEF VAR LD_Alloc        AS DEC  NO-UNDO.
DEF VAR LD_MinCV        AS DEC  NO-UNDO.
DEF VAR LD_P1CV         AS DEC  NO-UNDO.
DEF VAR LD_P2CV         AS DEC  NO-UNDO.

DO WITH FRAME MAIN-DLG:
    OUTPUT STREAM T-STREAM TO VALUE(LC_FileTCH).

    FOR EACH T-TECHNICAL NO-LOCK 
        BREAK BY T-TECHNICAL.Cur_Code                                       
              BY T-TECHNICAL.YEAR_Seq:

        IF FIRST-OF(T-TECHNICAL.Cur_Code) OR           
           FIRST-OF(T-TECHNICAL.YEAR_Seq) THEN DO:
            ASSIGN LD_SAR     = 0
                   LD_AnlPrem = 0
                   LD_RskPrm  = 0
                   LD_Fees    = 0
                   LD_Acq     = 0
                   LD_Com     = 0
                   LD_Alloc   = 0
                   LD_MinCV   = 0
                   LD_P1CV    = 0
                   LD_P2CV    = 0.
        END.

        ASSIGN LD_SAR     = LD_SAR     + T-TECHNICAL.SumAtRisk   
               LD_AnlPrem = LD_AnlPrem + T-TECHNICAL.Premium
               LD_RskPrm  = LD_RskPrm  + T-TECHNICAL.RiskPrem
               LD_Fees    = LD_Fees    + T-TECHNICAL.Fees
               LD_Acq     = LD_Acq     + T-TECHNICAL.Acquisition 
               LD_Com     = LD_Com     + T-TECHNICAL.Commision   
               LD_Alloc   = LD_Alloc   + T-TECHNICAL.Allocation
               LD_MinCV   = LD_MinCV   + T-TECHNICAL.MinCashValue
               LD_P1CV    = LD_P1CV    + T-TECHNICAL.P1_CashValue
               LD_P2CV    = LD_P2CV    + T-TECHNICAL.P2_CashValue.

        
        /* Dump Recs to File */
        EXPORT STREAM T-STREAM DELIMITER "^"                    
                T-TECHNICAL.Cur_Code
                T-TECHNICAL.Product
                T-TECHNICAL.Year_Seq
                T-TECHNICAL.SumAtRisk
                T-TECHNICAL.Premium
                T-TECHNICAL.RiskPrem
                T-TECHNICAL.Fees
                T-TECHNICAL.Acquisition
                T-TECHNICAL.Commision
                T-TECHNICAL.Allocation
                T-TECHNICAL.MinCashValue
                T-TECHNICAL.P1_CashValue
                T-TECHNICAL.P2_CashValue.

        /* ALL PRODUCTS */
        IF LAST-OF(T-TECHNICAL.Cur_Code) OR       
           LAST-OF(T-TECHNICAL.YEAR_Seq) THEN DO:
            EXPORT STREAM T-STREAM DELIMITER "^"                    
                T-TECHNICAL.Cur_Code
                "All Products"
                T-TECHNICAL.Year_Seq
                LD_SAR
                LD_AnlPrem
                LD_RskPrm
                LD_Fees
                LD_Acq
                LD_Com
                LD_Alloc
                LD_MinCV
                LD_P1CV
                LD_P2CV.            
        END.
    END.
    OUTPUT STREAM T-STREAM CLOSE.
END.
              
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Dump_All Main-Dlg 
PROCEDURE Dump_All :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/* PARAM FILE */ 
OUTPUT STREAM T-STREAM TO VALUE(LC_ParamFile).

FOR EACH T-STA-PARAM:
    EXPORT STREAM T-STREAM DELIMITER "^"                        
        T-STA-PARAM.STA_Type                
        T-STA-PARAM.TheDate                 
        T-STA-PARAM.Product                 
        T-STA-PARAM.This_Year        
        T-STA-PARAM.TERM_Life               
        T-STA-PARAM.Cnt_Pay_FRQ.             
END.
                   
OUTPUT STREAM T-STREAM CLOSE.

/* DATA FILE */ 
OUTPUT STREAM T-STREAM TO VALUE(LC_DataFile).

EXPORT STREAM T-STREAM DELIMITER "^"
    "Product"    
    "Policy_No"  
    "Cur_Code"   
    "Agt_Code"   
    "UW_Year"    
    "New_Prod"   
    "Anl_Premium"
    "Iss_Premium"
    "Count_Flag" 
    "Age"        
    "Var_Rate"   
    "Pol_Age"    
    "Term_Age"   
    "SAR"        
    "Cap_Var"    
    "Rsk_Prm"    
    "Fees"       
    "Acquisition"
    "Inv"        
    "SOP".        

FOR EACH T-STA-DATA:    
    EXPORT STREAM T-STREAM DELIMITER "^"                        
        T-STA-DATA.Product    
        T-STA-DATA.Policy_No  
        T-STA-DATA.Cur_Code   
        T-STA-DATA.Agt_Code   
        T-STA-DATA.UW_Year    
        T-STA-DATA.New_Prod   
        T-STA-DATA.Anl_Premium
        T-STA-DATA.Iss_Premium
        T-STA-DATA.Count_Flag 
        T-STA-DATA.Age        
        T-STA-DATA.Var_Rate   
        T-STA-DATA.Pol_Age    
        T-STA-DATA.Term_Age   
        T-STA-DATA.SAR        
        T-STA-DATA.Cap_Var    
        T-STA-DATA.Rsk_Prm    
        T-STA-DATA.Fees       
        T-STA-DATA.Acquisition
        T-STA-DATA.Inv        
        T-STA-DATA.SOP.        
END.
                   
OUTPUT STREAM T-STREAM CLOSE.
/*
MESSAGE "The dump files were created under: " SKIP 
        "             " LC_ParamFile SKIP
        "             " LC_DataFile. 
*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Dump_ProdPol Main-Dlg 
PROCEDURE Dump_ProdPol :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

OUTPUT STREAM T-STREAM TO VALUE(LC_TempFile).

EXPORT STREAM T-STREAM DELIMITER "^"
    "Product"    
    "Policy_No".

FOR EACH T-PROD NO-LOCK:
    EXPORT STREAM T-STREAM DELIMITER "^"                        
        T-PROD.Product
        T-PROD.Policy_No.
END.
                   
OUTPUT STREAM T-STREAM CLOSE.

MESSAGE "The dump file of Policies was created under: " + LC_TempFile.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Dump_TCH Main-Dlg 
PROCEDURE Dump_TCH :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/* PARAM FILE */ 
OUTPUT STREAM T-STREAM TO VALUE(LC_ParamFile).

FOR EACH T-STA-PARAM:
    EXPORT STREAM T-STREAM DELIMITER "^"                        
        T-STA-PARAM.STA_Type                
        T-STA-PARAM.TheDate                 
        T-STA-PARAM.Product                 
        T-STA-PARAM.This_Year        
        T-STA-PARAM.TERM_Life               
        T-STA-PARAM.Cnt_Pay_FRQ.             
END.
                   
OUTPUT STREAM T-STREAM CLOSE.

/* DATA FILE */ 
OUTPUT STREAM T-STREAM TO VALUE(LC_DataFile).

EXPORT STREAM T-STREAM DELIMITER "^"
    "Year"    
    "C/Y"
    "Product"
    "SUM @ Rsk Amt"  
    "Anl Prem"   
    "Risk Prm"   
    "Fees"    
    "Acquisition"   
    "Commision"
    "Allocation"
    "Min Cash Value" 
    "P1 Cash Value"        
    "P2 Cash Value"
    "Prod Desc"
    "C/Y Desc".

FOR EACH T-TECHNICAL NO-LOCK:    
    EXPORT STREAM T-STREAM DELIMITER "^"                        
        T-TECHNICAL.Year_Seq     
        T-TECHNICAL.Cur_Code
        T-TECHNICAL.Product
        T-TECHNICAL.SumAtRisk    
        T-TECHNICAL.Premium      
        T-TECHNICAL.RiskPrem
        T-TECHNICAL.Fees
        T-TECHNICAL.Acquisition  
        T-TECHNICAL.Commision
        T-TECHNICAL.Allocation                
        T-TECHNICAL.MinCashValue 
        T-TECHNICAL.P1_CashValue 
        T-TECHNICAL.P2_CashValue 
        T-TECHNICAL.ProdDesc
        T-TECHNICAL.CYDesc.        
END.
                   
OUTPUT STREAM T-STREAM CLOSE.
/*
MESSAGE "The dump files were created under: " SKIP 
        "             " LC_ParamFile SKIP
        "             " LC_DataFile. 
*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Empty_Tables Main-Dlg 
PROCEDURE Empty_Tables :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-DLG:
    EMPTY TEMP-TABLE T-STA-PARAM.
    EMPTY TEMP-TABLE T-STA-DATA.
END.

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
  DISPLAY RD-Report RD-FRQ RD-TermLife TG-New LD_Date Lc_Status FC_HDR SEL-prod 
      WITH FRAME Main-Dlg.
  ENABLE RD-Report RD-FRQ RD-TermLife TG-New LD_Date Btn_Generate Btn_Cancel 
         SEL-prod 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate Main-Dlg 
PROCEDURE Generate :
DEF VAR LC_AgtCode      AS CHAR NO-UNDO.
DEF VAR LI_I            AS INT  NO-UNDO.
DEF VAR LC_ACCKEY       AS CHAR NO-UNDO.
DEF VAR LC_Type         AS CHAR NO-UNDO.
DEF VAR LD_SAR          AS DEC  NO-UNDO.
/*DEF VAR LI_I            AS INT  NO-UNDO.*/
DEF VAR LC_STAT         AS CHAR NO-UNDO.
DEF VAR LISSDATE        AS DATE NO-UNDO.
DEF VAR LL_TERM         AS LOG  NO-UNDO.
DEF VAR LL_educ         AS LOG  NO-UNDO.
DEF VAR LL_NotInforce   AS LOG  NO-UNDO.
DEF VAR LD_FrstPrem     AS DEC  NO-UNDO.
DEF VAR LC_Cur          AS CHAR NO-UNDO.
DEF VAR LC_Product      AS CHAR NO-UNDO.
DEF VAR LI_Time         AS INT  NO-UNDO.
DEF VAR LI_Time2        AS INT  NO-UNDO.
DEF VAR LD_WORK         AS DEC  NO-UNDO.
DEF VAR LD_Com1         AS DEC  NO-UNDO.
DEF VAR LD_Com2         AS DEC  NO-UNDO.
DEF VAR LD_Com3         AS DEC  NO-UNDO.
DEF VAR LD_Com4         AS DEC  NO-UNDO.
DEF VAR LD_Com5         AS DEC  NO-UNDO.
DEF VAR LL_TermLife     AS LOG  NO-UNDO.
DEF VAR LD_Incep        AS DATE NO-UNDO. 
DEF BUFFER B-PRODUCT FOR PRODUCT.
DEF BUFFER E-POLCOM  FOR POLCOM. 
DEF BUFFER EE-POLCOM FOR POLCOM. 
    

DO WITH FRAME Main-Dlg:  
    /*RUN SetProgressBar(0).*/
    ASSIGN LL_Started = YES
           LC_STAT    = "I,A"  /*In Force, Amended*/
           LI_Time    = TIME
           LI_Time2   = TIME.           
   
    EMPTY TEMP-TABLE T-STA-PARAM.
    CREATE T-STA-PARAM.
    ASSIGN T-STA-PARAM.STA_Type    = RD-Report
           T-STA-PARAM.TheDate     = LD_Date
           T-STA-PARAM.Product     = SEL-prod:LIST-ITEMS
           T-STA-PARAM.This_Year   = TG-New
           T-STA-PARAM.TERM_Life   = RD-TermLife
           T-STA-PARAM.Cnt_Pay_FRQ = RD-FRQ.
                   
    FIND FIRST T-STA-PARAM NO-LOCK NO-ERROR.
    IF RD-REPORT = "1" THEN DO:
        FOR EACH PRODUCT WHERE ALProduct
                           AND CAN-DO(T-STA-PARAM.Product,PRODUCT.Product) NO-LOCK:
            /*ASSIGN i = 0.*/
            RUN INSUR\PROD\ALPGETSTR.P(PRODUCT.Product,PRODUCT.Prod_Str,"TermLifePlan","01",OUTPUT LC_WORK).
            IF RETURN-VALUE <> "" THEN LC_WORK = "NO".
            ASSIGN LL_TERM = (LC_WORK = "YES").
            IF (RD-TermLife = "T" AND NOT LL_TERM) OR (RD-TermLife = "N" AND LL_TERM) THEN NEXT.
            
            FOR EACH POLCOM WHERE POLCOM.Rec_Type     = "1" 
                              AND POLCOM.Product      = PRODUCT.Product NO-LOCK:

                ASSIGN LL_NotInforce = FALSE.   

                IF POLCOM.STATUS_Code = "B" THEN NEXT.

                /****/
                IF TG-NEW THEN DO:
                    IF POLCOM.Und_Yr <> YEAR(LD_Date) THEN NEXT.
                END.
                /****/

                IF NOT CAN-DO(LC_STAT,POLCOM.STATUS_Code) AND POLCOM.STATUS_DATE <= LD_DATE THEN ASSIGN LL_NotInforce = TRUE.
                                          
                IF T-STA-PARAM.Cnt_Pay_FRQ <> "A" AND T-STA-PARAM.Cnt_Pay_FRQ <> POLCOM.PAY_FRQ THEN NEXT.

                ASSIGN LISSDATE     = POLCOM.Issued
                       LD_FrstPrem  = POLCOM.Anl_Premium.
                FIND SUBFYL WHERE SUBFYL.PRODUCT = POLCOM.PRODUCT
                              AND SUBFYL.POLICY_NO = POLCOM.POLICY_NO
                              AND SUBFYL.Endors_No = 0
                              AND SUBFYL.Sub_Type  = "0" NO-LOCK NO-ERROR.
                IF AVAIL SUBFYL THEN DO:
                   ASSIGN LISSDATE = MIN(SUBFYL.Issued,LISSDATE)
                          LD_FrstPrem = SUBFYL.FC_Net * MAX(INDEX("YH Q       M",SUBFYL.Pay_Frq),1).
                END.
                IF LISSDATE > LD_DATE OR (T-STA-PARAM.This_Year AND YEAR(LISSDATE) <> YEAR(LD_DATE)) THEN NEXT.

                FIND SMAALP WHERE SMAALP.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
                FIND ALPINS WHERE ALPINS.Pol_SerNo = POLCOM.Pol_SerNo
                              AND ALPINS.PIN       = POLCOM.InsPIN NO-LOCK NO-ERROR.
                FIND ALPINSCVR WHERE ALPINSCVR.POL_SERNO = POLCOM.Pol_SerNo
                                 AND ALPINSCVR.PIN       = POLCOM.InsPIN
                                 AND ALPINSCVR.Cover     = {&DEATH_CVR_CODE} NO-LOCK NO-ERROR.
                IF NOT AVAIL SMAALP OR NOT AVAIL ALPINS THEN NEXT.
                ASSIGN LD_SAR = 0.
                IF AVAIL ALPINSCVR THEN ASSIGN LD_SAR = ALPINSCVR.SumAtRisk.

                RUN INSUR\PROD\ALPGETSTR.P(POLCOM.Product,POLCOM.STR_NO,"EducationPlan",polcom.cur_code,OUTPUT LC_WORK).
                IF RETURN-VALUE <> "" THEN LC_WORK = "NO".
                ASSIGN LL_educ = (LC_WORK = "YES").
                
                ASSIGN LD_SOP = 0.
                IF NOT LL_TERM AND NOT LL_NotInforce THEN DO:                    
                   ASSIGN LC_ACCKEY = TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_no)) + "/"
                          LC_Type   = "0".
                   RUN VALUE(GetProgram("INSUR\PROD\ALP\Transactions\GET_SOP.p",GL_Develop)) (POLCOM.POL_SERNO,LC_ACCKEY, LC_Type, LD_Date, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE,OUTPUT LD_AVIALBLE).
                   IF RETURN-VALUE <> "" THEN LD_SOP = 0.
                END.

                CREATE T-STA-DATA.                
                ASSIGN T-STA-DATA.Product     = POLCOM.Product
                       T-STA-DATA.Policy_No   = POLCOM.Policy_No
                       T-STA-DATA.Cur_Code    = POLCOM.Cur_Code
                       T-STA-DATA.Agt_Code    = POLCOM.Agt_Code
                       T-STA-DATA.UW_Year     = POLCOM.UND_YR
                       T-STA-DATA.New_Prod    = (YEAR(LISSDATE) = YEAR(LD_DATE))
                       T-STA-DATA.Anl_Premium = (IF LL_NotInForce THEN 0 ELSE POLCOM.Anl_Premium) /**/
                       T-STA-DATA.Iss_Premium = LD_FrstPrem
                       T-STA-DATA.Age         = ALPINS.InsAge
                       T-STA-DATA.Var_Rate    = SMAALP.VarRate
                       T-STA-DATA.Pol_Age     = (SMAALP.Pol_year - 1)
                       T-STA-DATA.Term_Age    = ALPINS.TrmAge
                       T-STA-DATA.SAR         = LD_SAR
                       T-STA-DATA.Cap_Var     = (IF LL_educ THEN SMAALP.CvrC_var ELSE SMAALP.CvrA_var)
                       T-STA-DATA.Rsk_Prm     = SMAALP.Rsk_Prm
                       T-STA-DATA.Fees        = SMAALP.Fees_amt
                       T-STA-DATA.Acquisition = SMAALP.Acq_Amt
                       T-STA-DATA.Inv         = SMAALP.Aloc_amt
                       T-STA-DATA.SOP         = LD_SOP
                       T-STA-DATA.Count_Flag  = (IF LL_NotInforce THEN 0 ELSE 1).

                /* RUN SetProgressBar(1). */

                /*ASSIGN i = i + 1.
                IF (i = 5 AND GL_DEVELOP) THEN LEAVE.*/

                PROCESS EVENTS.
                IF NOT ll_started THEN DO:
                    Lc_Status:SCREEN-VALUE = "Process Ended By User request".           
                    RUN Dump_All.
                    RETURN "".
                END.                                       
            END. /* FOR EACH POLCOM... */
        END. /* FOR EACH PRODUCT... */        
        RUN Dump_All.
        ASSIGN LC_Status:SCREEN-VALUE   = "Process Terminated Normaly Please Print.".
        IF GL_DEVELOP THEN MESSAGE STRING((TIME - LI_Time),"HH:MM:SS").
    END. /* RD-REPORT = 1 */
    ELSE DO:          
        /*MSG-OFF = YES.*/
        EMPTY TEMP-TABLE T-TECHNICAL.
        EMPTY TEMP-TABLE T-PROD.
        ASSIGN Li_I = 0.
        FOR EACH PRODUCT WHERE ALProduct
                           /*AND ULPRODUCT*/
                           AND CAN-DO(T-STA-PARAM.Product,PRODUCT.Product) NO-LOCK:
            
            RUN INSUR\PROD\ALPGETSTR.P(PRODUCT.Product,PRODUCT.Prod_Str,"TermLifePlan","01",OUTPUT LC_WORK).  
            IF RETURN-VALUE <> "" THEN LC_WORK = "NO".
            ASSIGN LL_TermLife = (LC_WORK = "YES").
            IF (RD-TermLife = "T" AND NOT LL_TermLife) OR (RD-TermLife = "N" AND LL_TermLife) THEN NEXT.
            FOR EACH E-POLCOM WHERE E-POLCOM.Rec_Type     = "1" 
                                AND E-POLCOM.Product      = PRODUCT.Product 
                               /* AND E-POLCOM.POLICY_NO    = 202036*/ NO-LOCK,
                EACH SMAALP WHERE SMAALP.Pol_SerNo        = E-POLCOM.Pol_SerNo NO-LOCK:  
                /*Is Issued*/
                IF E-POLCOM.Issued > LD_Date THEN NEXT.
                /*New Production*/
                IF TG-NEW THEN DO:
                    IF E-POLCOM.Und_Yr <> YEAR(LD_Date) THEN NEXT.
                END.
                /*Get the image that LD_Date falls in*/ 
                ASSIGN LD_Incep = (IF E-POLCOM.EndInception <> ? THEN E-POLCOM.EndInception ELSE E-POLCOM.FirstInception).
                IF LD_Date >= LD_Incep THEN DO:
                    FIND POLCOM WHERE POLCOM.Pol_SerNo = E-POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
                    IF NOT AVAIL POLCOM THEN NEXT.
                END.
                ELSE DO:
                    ASSIGN LD_Incep = ?.
                    FOR EACH EE-POLCOM WHERE EE-POLCOM.Rec_Type  = "2"
                                         AND EE-POLCOM.Product   = E-POLCOM.Product 
                                         AND EE-POLCOM.Policy_No = E-POLCOM.Policy_No NO-LOCK:
                         ASSIGN LD_Incep = (IF EE-POLCOM.EndInception <> ? THEN EE-POLCOM.EndInception ELSE EE-POLCOM.FIRSTINCEPTION).
                         IF LD_Date >= LD_Incep THEN LEAVE.
                         ASSIGN LD_Incep = ?.
                    END.
                    IF LD_Incep = ? THEN DO:
                         FIND POLCOM WHERE POLCOM.Pol_SerNo = E-POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
                         IF NOT AVAIL POLCOM THEN NEXT.
                    END.
                    ELSE DO:
                       FIND POLCOM WHERE POLCOM.Pol_SerNo = EE-POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
                       IF NOT AVAIL POLCOM THEN NEXT.
                    END.
                END.
                /**************************************************************************************************************************/

                IF NOT CAN-DO(LC_STAT,POLCOM.STATUS_Code) THEN NEXT.
                IF T-STA-PARAM.Cnt_Pay_FRQ <> "A" AND T-STA-PARAM.Cnt_Pay_FRQ <> POLCOM.PAY_FRQ THEN NEXT.

                RUN VALUE(GetProgram("INSUR\PROD\ALP\Evaluation\EVAL_COMPUT.P",GL_DEVELOP)) (BUFFER POLCOM).
                IF RETURN-VALUE <> "" THEN DO:
                    MESSAGE "Error In Computation Process [" + POLCOM.Product + "/" + STRING(POLCOM.Policy_No) + "]" + (IF gl_develop THEN RETURN-VALUE ELSE "").
                    NEXT.
                END. 
                /*Commision*/
                CASE SMAALP.ComEntry:
                    WHEN 1 THEN DO: 
                        RUN Insur\ComputeAcr.p((SMAALP.ComEntry)    ,1,1,SMAALP.ComRates,3, OUTPUT LD_Com1).
                        RUN Insur\ComputeAcr.p((SMAALP.ComEntry + 1),1,1,SMAALP.ComRates,3, OUTPUT LD_Com2).
                        RUN Insur\ComputeAcr.p((SMAALP.ComEntry + 2),1,1,SMAALP.ComRates,3, OUTPUT LD_Com3).
                        RUN Insur\ComputeAcr.p((SMAALP.ComEntry + 3),1,1,SMAALP.ComRates,3, OUTPUT LD_Com4).
                        RUN Insur\ComputeAcr.p((SMAALP.ComEntry + 4),1,1,SMAALP.ComRates,3, OUTPUT LD_Com5).
                    END.
                    WHEN 2 THEN DO: 
                        RUN Insur\ComputeAcr.p((SMAALP.ComEntry)    ,1,1,SMAALP.ComRates,3, OUTPUT LD_Com1).
                        RUN Insur\ComputeAcr.p((SMAALP.ComEntry + 1),1,1,SMAALP.ComRates,3, OUTPUT LD_Com2).
                        RUN Insur\ComputeAcr.p((SMAALP.ComEntry + 2),1,1,SMAALP.ComRates,3, OUTPUT LD_Com3).
                        RUN Insur\ComputeAcr.p((SMAALP.ComEntry + 3),1,1,SMAALP.ComRates,3, OUTPUT LD_Com4).
                        ASSIGN LD_Com5 = LD_Com4.
                    END.
                    WHEN 3 THEN DO: 
                        RUN Insur\ComputeAcr.p((SMAALP.ComEntry)    ,1,1,SMAALP.ComRates,3, OUTPUT LD_Com1).
                        RUN Insur\ComputeAcr.p((SMAALP.ComEntry + 1),1,1,SMAALP.ComRates,3, OUTPUT LD_Com2).
                        RUN Insur\ComputeAcr.p((SMAALP.ComEntry + 2),1,1,SMAALP.ComRates,3, OUTPUT LD_Com3).                        
                        ASSIGN LD_Com4 = LD_Com3.
                               LD_Com5 = LD_Com4.
                    END.
                    WHEN 4 THEN DO: 
                        RUN Insur\ComputeAcr.p((SMAALP.ComEntry)    ,1,1,SMAALP.ComRates,3, OUTPUT LD_Com1).
                        RUN Insur\ComputeAcr.p((SMAALP.ComEntry + 1),1,1,SMAALP.ComRates,3, OUTPUT LD_Com2).
                        ASSIGN LD_Com3 = LD_Com2.
                               LD_Com4 = LD_Com3.
                               LD_Com5 = LD_Com4.
                    END.
                    WHEN 5 THEN DO: 
                        RUN Insur\ComputeAcr.p((SMAALP.ComEntry)    ,1,1,SMAALP.ComRates,3, OUTPUT LD_Com1).
                        ASSIGN LD_Com2 = LD_Com1
                               LD_Com3 = LD_Com2.
                               LD_Com4 = LD_Com3.
                               LD_Com5 = LD_Com4.
                    END.
                END CASE.
                
                /*MESSAGE SMAALP.ComEntry SKIP SMAALP.ComRate SKIP(2) LD_Com1 SKIP LD_Com2 SKIP LD_Com3 SKIP LD_Com4 SKIP LD_Com5.*/
                
                FOR EACH T-TCHTBL:
                    FIND T-TECHNICAL WHERE T-TECHNICAL.Year_Seq   = T-TCHTBL.Year_Seq 
                                       AND T-TECHNICAL.Cur_Code   = POLCOM.Cur_Code
                                       AND T-TECHNICAL.Product    = POLCOM.Product EXCLUSIVE-LOCK NO-ERROR.
                    IF NOT AVAIL T-TECHNICAL THEN DO:                    
                        ASSIGN LC_Cur = "-".
                        FIND CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
                        IF AVAIL CURRENCY THEN ASSIGN LC_Cur = CURRENCY.Cur_Desc.
                        ASSIGN LC_Product = "-".            
                        FIND B-PRODUCT WHERE B-PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
                        IF AVAIL B-PRODUCT THEN ASSIGN LC_Product = B-PRODUCT.Prod_Desc.

                        CREATE T-TECHNICAL.
                        BUFFER-COPY T-TCHTBL TO T-TECHNICAL.
                        ASSIGN T-TECHNICAL.Cur_Code     = POLCOM.Cur_Code
                               T-TECHNICAL.Product      = POLCOM.Product
                               T-TECHNICAL.SumAtRisk    = T-TCHTBL.SumAtRiskDth[1] + T-TCHTBL.SumAtRiskDth[2]
                               T-TECHNICAL.ProdDesc     = LC_Product
                               T-TECHNICAL.CYDesc       = LC_Cur.
                        IF LL_TermLife THEN DO:
                            ASSIGN T-TECHNICAL.P1_CashValue = T-TECHNICAL.MinCashValue
                                   T-TECHNICAL.P2_CashValue = T-TECHNICAL.MinCashValue
                                   T-TECHNICAL.SumAtRisk    = T-TCHTBL.InvAmount.
                        END.
                        CASE T-TECHNICAL.Year_Seq:
                            WHEN 1 THEN DO:
                                ASSIGN T-TECHNICAL.Commision = LD_Com1 * T-TCHTBL.Premium.
                            END.
                            WHEN 2 THEN DO:
                                ASSIGN T-TECHNICAL.Commision = LD_Com2 * T-TCHTBL.Premium.
                            END.
                            WHEN 3 THEN DO:
                                ASSIGN T-TECHNICAL.Commision = LD_Com3 * T-TCHTBL.Premium.
                            END.
                            WHEN 4 THEN DO:
                                ASSIGN T-TECHNICAL.Commision = LD_Com4 * T-TCHTBL.Premium.
                            END.
                            OTHERWISE DO:
                                ASSIGN T-TECHNICAL.Commision = LD_Com5 * T-TCHTBL.Premium.
                            END.
                        END CASE.
                    END.
                    ELSE DO:
                        ASSIGN T-TECHNICAL.Acquisition  = T-TECHNICAL.Acquisition   + T-TCHTBL.Acquisition 
                               T-TECHNICAL.Fees         = T-TECHNICAL.Fees          + T-TCHTBL.Fees 
                               T-TECHNICAL.Allocation   = T-TECHNICAL.Allocation    + T-TCHTBL.Allocation 
                               T-TECHNICAL.RiskPrem     = T-TECHNICAL.RiskPrem      + T-TCHTBL.RiskPrem
                               T-TECHNICAL.Premium      = T-TECHNICAL.Premium       + T-TCHTBL.Premium
                               T-TECHNICAL.MinCashValue = T-TECHNICAL.MinCashValue  + T-TCHTBL.MinCashValue.
                        
                        IF LL_TermLife THEN DO:
                            ASSIGN T-TECHNICAL.P1_CashValue = T-TECHNICAL.P1_CashValue + T-TCHTBL.MinCashValue
                                   T-TECHNICAL.P2_CashValue = T-TECHNICAL.P2_CashValue + T-TCHTBL.MinCashValue
                                   T-TECHNICAL.SumAtRisk    = T-TECHNICAL.SumAtRisk    + T-TCHTBL.InvAmount.
                        END.
                        ELSE DO:
                            ASSIGN T-TECHNICAL.SumAtRisk    = T-TECHNICAL.SumAtRisk     + T-TCHTBL.SumAtRiskDth[1] + T-TCHTBL.SumAtRiskDth[2]
                                   T-TECHNICAL.P1_CashValue = T-TECHNICAL.P1_CashValue  + T-TCHTBL.P1_CashValue
                                   T-TECHNICAL.P2_CashValue = T-TECHNICAL.P2_CashValue  + T-TCHTBL.P2_CashValue.
                        END.

                        CASE T-TECHNICAL.Year_Seq:
                            WHEN 1 THEN DO:
                                ASSIGN T-TECHNICAL.Commision = T-TECHNICAL.Commision + (LD_Com1 * T-TCHTBL.Premium).
                            END.
                            WHEN 2 THEN DO:
                                ASSIGN T-TECHNICAL.Commision = T-TECHNICAL.Commision + (LD_Com2 * T-TCHTBL.Premium).
                            END.
                            WHEN 3 THEN DO:
                                ASSIGN T-TECHNICAL.Commision = T-TECHNICAL.Commision + (LD_Com3 * T-TCHTBL.Premium).
                            END.
                            WHEN 4 THEN DO:
                                ASSIGN T-TECHNICAL.Commision = T-TECHNICAL.Commision + (LD_Com4 * T-TCHTBL.Premium).
                            END.
                            OTHERWISE DO:
                                ASSIGN T-TECHNICAL.Commision = T-TECHNICAL.Commision + (LD_Com5 * T-TCHTBL.Premium).
                            END.
                        END CASE.
                    END.        
                END.
                
                CREATE T-PROD.
                ASSIGN T-PROD.Product   = POLCOM.Product
                       T-PROD.Policy_No = POLCOM.Policy_No.
                
                /*ASSIGN i = i + 1.
                IF (i >= 3 AND GL_DEVELOP) THEN LEAVE.*/
ASSIGN LI_I = LI_I + 1.
Lc_Status:SCREEN-VALUE = "Process " + STRING(LI_I) + "  " + POLCOM.PRODUCT + "/" + STRING(POLCOM.POLICY_NO).
                PROCESS EVENTS.
                IF NOT ll_started THEN DO:
                    Lc_Status:SCREEN-VALUE = "Process Ended By User request".
                    LEAVE.
                END.                
            END. /* FOR EACH POLICY... */
            IF NOT ll_started THEN LEAVE.
        END. /* FOR EACH PRODUCT... */
        RUN Dump_TCH.
        /*RUN Dump_ProdPol.*/
        IF ll_started THEN ASSIGN LC_Status:SCREEN-VALUE   = "Process Terminated Normaly Please Print.".
        IF GL_DEVELOP THEN MESSAGE STRING((TIME - LI_Time),"HH:MM:SS").
    END. /* RD-REPORT = 2 */

    RETURN "".    
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Get_DumpFiles Main-Dlg 
PROCEDURE Get_DumpFiles :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-DLG:
    RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_IMP_D).
    IF RETURN-VALUE <> "" THEN RETURN "ERROR".
    
    ASSIGN DirName     = LC_IMP_D + "\INSUR"
           LC_File1    = DirName + "\STAT1-"     + STRING(DAY(LD_Date),"99")
                                                 + STRING(MONTH(LD_Date),"99") 
                                                 + STRING(YEAR(LD_Date),"9999")     
                                                 + ".TXT"           
           LC_File2    = DirName + "\STAT2-"     + STRING(DAY(LD_Date),"99")
                                                 + STRING(MONTH(LD_Date),"99") 
                                                 + STRING(YEAR(LD_Date),"9999")     
                                                 + ".TXT"
           LC_File41   = DirName + "\STAT41-"    + STRING(DAY(LD_Date),"99")
                                                 + STRING(MONTH(LD_Date),"99") 
                                                 + STRING(YEAR(LD_Date),"9999")     
                                                 + ".TXT"
           LC_File42   = DirName + "\STAT42-"    + STRING(DAY(LD_Date),"99")
                                                 + STRING(MONTH(LD_Date),"99") 
                                                 + STRING(YEAR(LD_Date),"9999")     
                                                 + ".TXT"
           LC_FileTCH =  DirName + "\TCHTBL-"    + STRING(DAY(LD_Date),"99")
                                                 + STRING(MONTH(LD_Date),"99") 
                                                 + STRING(YEAR(LD_Date),"9999")     
                                                 + ".TXT".        
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GET_FileNames Main-Dlg 
PROCEDURE GET_FileNames :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-DLG:
    RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_IMP_D).
    IF RETURN-VALUE <> "" THEN RETURN "ERROR".
    
    ASSIGN DirName     = LC_IMP_D + "\INSUR".
    IF RD-Report = "1" THEN DO:
       LC_ParamFile = DirName + "\EVLPRM1-" + STRING(DAY(LD_Date),"99")
                                            + STRING(MONTH(LD_Date),"99") 
                                            + STRING(YEAR(LD_Date),"9999")     
                                            + ".TXT".
       LC_DataFile = DirName + "\EVALDATA-" + STRING(DAY(LD_Date),"99")
                                            + STRING(MONTH(LD_Date),"99") 
                                            + STRING(YEAR(LD_Date),"9999")     
                                            + ".TXT".
    END.
    IF RD-Report = "2" THEN DO:
       LC_ParamFile = DirName + "\EVLPRM2-" + STRING(DAY(LD_Date),"99")
                                            + STRING(MONTH(LD_Date),"99") 
                                            + STRING(YEAR(LD_Date),"9999")     
                                            + ".TXT".
       LC_DataFile = DirName + "\TECHNICAL-" + STRING(DAY(LD_Date),"99")
                                             + STRING(MONTH(LD_Date),"99") 
                                             + STRING(YEAR(LD_Date),"9999")     
                                             + ".TXT".
    END.
    ASSIGN LC_TempFile = DirName + "\TEMP-" + STRING(DAY(LD_Date),"99")
                                            + STRING(MONTH(LD_Date),"99") 
                                            + STRING(YEAR(LD_Date),"9999")     
                                            + ".TXT".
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
    ASSIGN SEL-prod:LIST-ITEMS = "*".
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadFile Main-Dlg 
PROCEDURE LoadFile :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_FileName  AS CHAR NO-UNDO. 
DEF VAR LC_List      AS CHAR NO-UNDO.
DEF VAR LI_Count     AS INT  NO-UNDO.

DO WITH FRAME MAIN-DLG:
    ASSIGN LC_FileName = LC_ParamFile.

    EMPTY TEMP-TABLE T-STA-PARAM.
    INPUT FROM VALUE(LC_FileName).    
    REPEAT:
        IMPORT UNFORMATTED LC_List.  
        ASSIGN LC_List = REPLACE(LC_List,'"',"").
        IF NUM-ENTRIES(LC_List,"^") > 5 THEN DO:
            CREATE T-STA-PARAM.
            ASSIGN T-STA-PARAM.STA_Type    = ENTRY(1,LC_List,"^")
                   T-STA-PARAM.TheDate     = DATE(ENTRY(2,LC_List,"^"))
                   T-STA-PARAM.Product     = ENTRY(3,LC_List,"^")
                   T-STA-PARAM.This_Year   = (ENTRY(4,LC_List,"^") = "YES")
                   T-STA-PARAM.TERM_Life   = ENTRY(5,LC_List,"^")
                   T-STA-PARAM.Cnt_Pay_FRQ = ENTRY(6,LC_List,"^").            
        END.
    END.
    /* Update_Buttons========================================*/
    FIND FIRST T-STA-PARAM NO-LOCK NO-ERROR.
    IF AVAIL T-STA-PARAM THEN DO:    
        ASSIGN LD_Date                  = T-STA-PARAM.TheDate
               LD_Date:SCREEN-VALUE     = STRING(T-STA-PARAM.TheDate)
               TG-New                   = T-STA-PARAM.This_Year
               TG-New:SCREEN-VALUE      = STRING(T-STA-PARAM.This_Year)
               RD-TermLife              = T-STA-PARAM.TERM_Life
               RD-TermLife:SCREEN-VALUE = T-STA-PARAM.TERM_Life
               RD-FRQ                   = T-STA-PARAM.Cnt_Pay_FRQ
               RD-FRQ:SCREEN-VALUE      = T-STA-PARAM.Cnt_Pay_FRQ
               SEL-prod:LIST-ITEMS      = T-STA-PARAM.Product.
    END.



    ASSIGN LC_FileName = LC_DataFile.

    IF RD-REPORT = "1" THEN DO:
        INPUT FROM VALUE(LC_FileName).
        REPEAT:
            IMPORT UNFORMATTED LC_List.   
            ASSIGN LC_List = REPLACE(LC_List,'"',"")
                   LI_Count = LI_Count + 1.
            IF (NUM-ENTRIES(LC_List,"^") > 5  AND LI_Count > 1) THEN DO: 
                CREATE T-STA-DATA.                
                ASSIGN T-STA-DATA.Product     = ENTRY(1,LC_List,"^")
                       T-STA-DATA.Policy_No   = INT(ENTRY(2,LC_List,"^"))
                       T-STA-DATA.Cur_Code    = ENTRY(3,LC_List,"^")
                       T-STA-DATA.Agt_Code    = ENTRY(4,LC_List,"^")
                       T-STA-DATA.UW_Year     = INT(ENTRY(5,LC_List,"^"))
                       T-STA-DATA.New_Prod    = (STRING(ENTRY(6,LC_List,"^")) = "YES") 
                       T-STA-DATA.Anl_Premium = DEC(ENTRY(7,LC_List,"^"))
                       T-STA-DATA.Iss_Premium = DEC(ENTRY(8,LC_List,"^"))
                       T-STA-DATA.Count_Flag  = INT(ENTRY(9,LC_List,"^")) 
                       T-STA-DATA.Age         = INT(ENTRY(10,LC_List,"^"))
                       T-STA-DATA.Var_Rate    = DEC(ENTRY(11,LC_List,"^"))
                       T-STA-DATA.Pol_Age     = INT(ENTRY(12,LC_List,"^"))
                       T-STA-DATA.Term_Age    = INT(ENTRY(13,LC_List,"^"))
                       T-STA-DATA.SAR         = DEC(ENTRY(14,LC_List,"^"))
                       T-STA-DATA.Cap_Var     = DEC(ENTRY(15,LC_List,"^"))
                       T-STA-DATA.Rsk_Prm     = DEC(ENTRY(16,LC_List,"^"))
                       T-STA-DATA.Fees        = DEC(ENTRY(17,LC_List,"^"))
                       T-STA-DATA.Acquisition = DEC(ENTRY(18,LC_List,"^"))
                       T-STA-DATA.Inv         = DEC(ENTRY(19,LC_List,"^"))
                       T-STA-DATA.SOP         = DEC(ENTRY(20,LC_List,"^")).
            END.        
        END.               
    END.
    ELSE DO:
        EMPTY TEMP-TABLE T-TECHNICAL.

        ASSIGN LI_Count = 0.
        INPUT FROM VALUE(LC_FileName).
        REPEAT:
            IMPORT UNFORMATTED LC_List.   
            ASSIGN LC_List = REPLACE(LC_List,'"',"")
                   LI_Count = LI_Count + 1.
            IF (NUM-ENTRIES(LC_List,"^") > 5  AND LI_Count > 1) THEN DO: 
                CREATE T-TECHNICAL.                
                ASSIGN T-TECHNICAL.Year_Seq     = INT(ENTRY(1,LC_List,"^"))
                       T-TECHNICAL.Cur_Code     = ENTRY(2,LC_List,"^")
                       T-TECHNICAL.Product      = ENTRY(3,LC_List,"^")
                       T-TECHNICAL.SumAtRisk    = DEC(ENTRY(4,LC_List,"^"))
                       T-TECHNICAL.Premium      = DEC(ENTRY(5,LC_List,"^"))
                       T-TECHNICAL.RiskPrem     = DEC(ENTRY(6,LC_List,"^"))
                       T-TECHNICAL.Fees         = DEC(ENTRY(7,LC_List,"^"))
                       T-TECHNICAL.Acquisition  = DEC(ENTRY(8,LC_List,"^"))
                       T-TECHNICAL.Commision    = DEC(ENTRY(9,LC_List,"^"))
                       T-TECHNICAL.Allocation   = DEC(ENTRY(10,LC_List,"^"))                       
                       T-TECHNICAL.MinCashValue = DEC(ENTRY(11,LC_List,"^"))
                       T-TECHNICAL.P1_CashValue = DEC(ENTRY(12,LC_List,"^")) 
                       T-TECHNICAL.P2_CashValue = DEC(ENTRY(13,LC_List,"^"))
                       T-TECHNICAL.ProdDesc     = ENTRY(14,LC_List,"^")
                       T-TECHNICAL.CYDesc       = ENTRY(15,LC_List,"^").
            END.        
        END.               
    END.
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
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.
DO WITH FRAME Main-Dlg:
   IF iIncrementValue = 0 THEN
      ASSIGN LC_STATUS   = "Wait..."
             PB_NRecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue.
      
  LC_STATUS = LC_STATUS + ">".
  DISPLAY LC_STATUS.
  IF LENGTH(LC_STATUS) > 65 THEN 
     LC_STATUS = "".
  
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

    /*IF LC_Prod = "" THEN DO:
        ASSIGN LC_Prod = "*".               
    END.*/
    
    IF LD_Date = ? OR       
       LD_Date > TODAY THEN DO:
       
        MESSAGE "Missing or Invalid Data!"SKIP(1) 
                "Correct/Complete form and Retry." SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.

    /*IF Ag-Code = "" THEN DO:
        ASSIGN Ag-Code = "*".
    END.    
      */
    /*IF GL_DEVELOP THEN
        MESSAGE LD_Date SKIP LC_PROD SKIP LI_FromPolicy SKIP 
                LI_ToPolicy SKIP AG-Code SKIP RB_Status.*/
   
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

