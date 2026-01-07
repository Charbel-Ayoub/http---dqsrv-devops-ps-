&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS C-Win 
CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\process.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {\dqprog\incl\UIBisRUN.i}.
    RUN util\SesSetup.p.
&ENDIF

{incl\GetProg.i}

&SCOPED-DEFINE REP_NAME     "BalsamRep"
&SCOPED-DEFINE REP_DESC     "Balsam Report"
&SCOPED-DEFINE REP_LIB      "Insur\Reports\Reports0.prl"


/* Local Variable Definitions ---                                       */
DEF VAR LL_WORK         AS LOG  NO-UNDO.
DEF VAR LC_WORK         AS CHAR NO-UNDO.
DEF VAR LL_VIEWED       AS LOG  NO-UNDO.
DEF VAR LI_WORK         AS INT  NO-UNDO.
DEF VAR LI_i            AS INT  NO-UNDO.
DEF VAR LI_Month        AS INT  NO-UNDO.
DEF VAR LC_Months       AS CHAR NO-UNDO.
DEF VAR LD_FromDate     AS DATE NO-UNDO.
DEF VAR LD_ToDate       AS DATE NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Generate CB_Months LI_Year Btn_Print ~
Btn_Cancel LI_MaxAge RECT-17 
&Scoped-Define DISPLAYED-OBJECTS CB_Months LI_Year LI_MaxAge REP-MSG1 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR C-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 14.6 BY 1.1
     BGCOLOR 8 .

DEFINE BUTTON Btn_Generate 
     LABEL "Generate" 
     SIZE 14.6 BY 1.1.

DEFINE BUTTON Btn_Print 
     LABEL "Print" 
     SIZE 14.6 BY 1.1.

DEFINE VARIABLE CB_Months AS CHARACTER FORMAT "X(256)":U 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 19.4 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_MaxAge AS INTEGER FORMAT ">9":U INITIAL 0 
     LABEL "Children's Maximum Age" 
     VIEW-AS FILL-IN 
     SIZE 7.2 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Year AS INTEGER FORMAT "9999":U INITIAL 0 
     LABEL "Year" 
     VIEW-AS FILL-IN 
     SIZE 8 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
     VIEW-AS FILL-IN 
     SIZE 86.2 BY 1.19
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-17
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19.6 BY 5.43.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 76.6 BY 5.43.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Btn_Generate AT ROW 2.05 COL 81.8
     CB_Months AT ROW 2.81 COL 17.4 COLON-ALIGNED
     LI_Year AT ROW 2.81 COL 50.8 COLON-ALIGNED
     Btn_Print AT ROW 3.57 COL 81.8
     Btn_Cancel AT ROW 5.14 COL 81.8
     LI_MaxAge AT ROW 5.33 COL 29.2 COLON-ALIGNED
     REP-MSG1 AT ROW 7 COL 10.8 COLON-ALIGNED
     RECT-2 AT ROW 1.38 COL 1.8
     RECT-17 AT ROW 1.38 COL 79
     "Choice" VIEW-AS TEXT
          SIZE 7 BY .76 AT ROW 1.14 COL 79.8
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 100.4 BY 7.33.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW C-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "Balsam Report - Children reaching Maximum Age"
         HEIGHT             = 7.43
         WIDTH              = 100.8
         MAX-HEIGHT         = 16
         MAX-WIDTH          = 102.6
         VIRTUAL-HEIGHT     = 16
         VIRTUAL-WIDTH      = 102.6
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
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
THEN C-Win:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON END-ERROR OF C-Win /* Balsam Report - Children reaching Maximum Age */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON WINDOW-CLOSE OF C-Win /* Balsam Report - Children reaching Maximum Age */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Generate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Generate C-Win
ON CHOOSE OF Btn_Generate IN FRAME MAIN-FRAME /* Generate */
DO:
    RUN SetDates.
    REP-MSG1 = "Generating the Report, Please wait...".
    DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
    SESSION:SET-WAIT-STATE ("GENERAL").
    RUN Generate.
    SESSION:SET-WAIT-STATE ("").
    REP-MSG1 = "Press the Print Button to Start Printing the report.".
    DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print C-Win
ON CHOOSE OF Btn_Print IN FRAME MAIN-FRAME /* Print */
DO:
  RUN PrintReport.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Months
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Months C-Win
ON VALUE-CHANGED OF CB_Months IN FRAME MAIN-FRAME /* Month */
DO:
  ASSIGN {&SELF-NAME}
         LI_Month = CB_Months:LOOKUP(CB_Months).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_MaxAge
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_MaxAge C-Win
ON LEAVE OF LI_MaxAge IN FRAME MAIN-FRAME /* Children's Maximum Age */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Year C-Win
ON LEAVE OF LI_Year IN FRAME MAIN-FRAME /* Year */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK C-Win 


/* ***************************  Main Block  *************************** */

ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}
       LC_WORK = (IF GC_STACK = "" THEN string(0)
                  ELSE (substr(ENTRY(2,ENTRY(NUM-ENTRIES(GC_STACK), GC_STACK),":"),4))
                 )
       THIS-PROCEDURE:PRIVATE-DATA   = "{&MODULE}" + 
                                       ":TP-" + string(THIS-PROCEDURE) +
                                       ":CW-" + string(CURRENT-WINDOW) +
                                       ":PP-" + LC_WORK
       LL_VIEWED                     = FALSE.
/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
/*ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI. */
ON CLOSE OF THIS-PROCEDURE DO:
    &IF DEFINED(UIB_is_Running) EQ 0 &THEN
      RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
      Assign LI_WORK = LOOKUP(THIS-PROCEDURE:PRIVATE-DATA, GC_STACK).
      IF LI_WORK > 0 THEN 
         ASSIGN ENTRY(LI_WORK, GC_STACK) = "*"
                GC_STACK = REPLACE(GC_STACK, ",*,", ",")
                GC_STACK = REPLACE(GC_STACK, ",*", "")
                GC_STACK = REPLACE(GC_STACK, "*,", "")
                GC_STACK = REPLACE(GC_STACK, "*", "").
    &ENDIF
    IF LL_VIEWED THEN DO:
        RUN disable_UI.
    END.
    ELSE IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                                      ELSE RETURN.
   END.

   /* These events will close the window and terminate the procedure.
      NOTE: a) Yhis will override any user-defined triggers previously
               defined on the window.
            b) The IF FRAME... statement was added to prevent WINDOW-CLOSE 
               if any CHILD FRAME is ACTIVE                                */

   ON WINDOW-CLOSE OF {&WINDOW-NAME} DO:
     IF FRAME MAIN-FRAME:VISIBLE   = yes AND
        FRAME MAIN-FRAME:SENSITIVE = yes THEN
        APPLY "CLOSE":U TO THIS-PROCEDURE.
     RETURN NO-APPLY.
   END.

   ON ENDKEY, END-ERROR OF {&WINDOW-NAME} ANYWHERE DO:
     IF FRAME MAIN-FRAME:VISIBLE   = yes AND
        FRAME MAIN-FRAME:SENSITIVE = yes THEN DO:
        APPLY "CLOSE":U TO THIS-PROCEDURE.
        RETURN NO-APPLY.
     END.
   END.
/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN BtnSecur IN DQ-LIB1 (FRAME MAIN-FRAME:HANDLE, "{&MODULE}").
  ASSIGN GC_STACK  = GC_STACK + (IF GC_STACK = "" THEN "" ELSE ",") +
                                   THIS-PROCEDURE:PRIVATE-DATA.

  ASSIGN LI_Month  = MONTH(TODAY) + 1 
         LI_Year   = YEAR(TODAY)
         LI_MaxAge = 21.
  IF LI_Month = 13 THEN
      ASSIGN LI_Month = 1
             LI_Year  = LI_Year + 1.

  ASSIGN LC_Months            = {incl\Months.i}
         CB_Months:LIST-ITEMS = LC_Months
         CB_Months            = ENTRY(LI_Month, LC_Months).

  RUN enable_UI.
  IF NOT THIS-PROCEDURE:PERSISTENT THEN
    WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanDocDet C-Win 
PROCEDURE CleanDocDet :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH DOCDET WHERE DOCDET.DocType = "BR" EXCLUSIVE-LOCK:
   DELETE DOCDET.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocDet C-Win 
PROCEDURE CreateDocDet :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER PC_Section  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_DetType  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_SeqNo    AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_Field1   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field2   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field3   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field4   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field5   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field6   AS CHAR NO-UNDO.

CREATE DOCDET.
ASSIGN DOCDET.DocType     = "BR"
       DOCDET.Pol_SerNo   = 0
       DOCDET.Sub_SerNo   = 0 
       DOCDET.Det_Section = PC_Section
       DOCDET.Det_Seq     = PI_SeqNo
       DOCDET.Det_Type    = PC_DetType
       DOCDET.Det_Fld1    = PC_Field1
       DOCDET.Det_Fld2    = PC_Field2
       DOCDET.Det_Fld3    = PC_Field3
       DOCDET.Det_Fld4    = PC_Field4
       DOCDET.Det_Fld5    = PC_Field5
       DOCDET.Det_Fld6    = PC_Field6.
RETURN "".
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
  DISPLAY CB_Months LI_Year LI_MaxAge REP-MSG1 
      WITH FRAME MAIN-FRAME IN WINDOW C-Win.
  ENABLE Btn_Generate CB_Months LI_Year Btn_Print Btn_Cancel LI_MaxAge RECT-17 
      WITH FRAME MAIN-FRAME IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW C-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate C-Win 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_Products   AS CHAR NO-UNDO.
DEF VAR LD_Date       AS DATE NO-UNDO.
DEF VAR LD_BirthDate  AS DATE NO-UNDO.
DEF VAR LI_NewAge     AS INT  NO-UNDO.
DEF VAR i             AS INT  NO-UNDO.

RUN CleanDocDet.    
LI_i = 0.  

FOR EACH PRODUCT WHERE PRODUCT.TemplateCode = "MEDIC" NO-LOCK: 
    LC_Products = LC_Products + MINIMUM(LC_Products, ",") + PRODUCT.Product.      
END.

RUN CreateDocDet ("", "HDR", LI_i, STRING(LI_Month, "99") + "/" + STRING(Li_Year, "9999"), STRING(LI_MaxAge), "", "", "", "").

DO i = 1 TO NUM-ENTRIES(LC_Products):
    FOR EACH POLCOM WHERE POLCOM.Product     = ENTRY(i, LC_Products)
                      AND POLCOM.Rec_Type    = "1"
                      AND POLCOM.Status_Code = "I" USE-INDEX RENEWAL NO-LOCK:

        /*ASSIGN LD_Date = DATE(MONTH(POLCOM.FirstInception), DAY(POLCOM.FirstInception),
                              YEAR(POLCOM.FirstInception) + INT(SUBSTRING(STRING(Policy_Seq, "9999"), 1, 2)) + 1 ).*/

        ASSIGN LD_Date = POLCOM.NEXT_Premium.

        IF LD_Date < LD_FromDate OR LD_Date > LD_ToDate THEN DO:
            NEXT.
        END.

        IF MONTH(LD_Date) <> MONTH(POLCOM.Inception) THEN DO:
            NEXT.
        END.
            
        FOR EACH MSMADEP WHERE MSMADEP.Product   = POLCOM.Product
                           AND MSMADEP.Policy_No = POLCOM.Pol_SerNo NO-LOCK,
            EACH PERSONS WHERE PERSONS.PIN = MSMADEP.PIN NO-LOCK:

            IF MSMADEP.DepRelation <> "2" /* Child */ THEN DO:
                NEXT.
            END.

            ASSIGN LD_BirthDate = DATE((IF PERSONS.DOB_Month = 0 THEN 1 ELSE PERSONS.DOB_Month),
                                 (IF PERSONS.DOB_Day = 0 THEN 1 ELSE PERSONS.DOB_Day),
                                  PERSONS.DOB_Year).

            RUN lib\Get-Age.p (LD_BirthDate, POLCOM.Inception, "2", OUTPUT LI_NewAge).

            IF LI_NewAge < LI_MaxAge THEN DO:
                NEXT.
            END.

            LI_i = LI_i + 1.
            RUN CreateDocDet (POLCOM.Product, "REC", LI_i, 
                              POLCOM.Product + "/" + STRING(POLCOM.Policy_No), POLCOM.Agt_Code, POLCOM.PolicyName, 
                              PERSONS.FirstName + " " + PERSONS.Family, STRING(MSMADEP.Age), STRING(LD_Date, "99/99/9999")).
        END.
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintReport C-Win 
PROCEDURE PrintReport :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_RepLib          AS CHAR NO-UNDO.
DEF VAR LC_RepName         AS CHAR NO-UNDO.
DEF VAR LC_Filter          AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType      AS CHAR NO-UNDO.
DEF VAR LC_Title           AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies          AS INT  NO-UNDO.

IF LI_i = 0 THEN DO:
    MESSAGE "No Information to Print.".
    RETURN NO-APPLY.
END.

/* Set the report parameters: */
ASSIGN LC_RepLib          = GetProgram ({&REP_LIB}, GL_Develop)
       LC_RepName         = {&REP_NAME}
       LC_Title           = {&Rep_Desc}
       LC_OtherParameters = ""
       LI_Copies          = 0     /* Set to 0 to enable the user to choose */
       LC_FilterType      = "O"   /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
       LC_Filter          = "DOCDET.DocType = " + '"BR"'.

IF GL_Develop OR GC_UserID = "Nabil" THEN 
    MESSAGE "Printing From:" SKIP(1)
         " - Library:" LC_RepLib SKIP
         " - Report:"  LC_RepName SKIP
         " - Filter:"  LC_Filter.                 
IF GL_NetWork THEN  
    RUN util\R-Print.w (LC_RepLib,      /* Library Name */
                    LC_RepName,         /* Report Name */
                    LC_Title,
                    LC_FilterType,      /* Override Filter */
                    LC_Filter,          /* Filter */
                    LC_OtherParameters, /* Parameters */
                    LI_Copies).         /* #Copies */
    
RUN SysLog IN DQ-LIB1 (LC_Work).
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetDates C-Win 
PROCEDURE SetDates :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
ASSIGN LD_FromDate = DATE(LI_Month, 01, LI_Year).
RUN lib\LastDay.p (LD_FromDate, OUTPUT LI_Work).
ASSIGN LD_ToDate = DATE(LI_Month, LI_Work, LI_Year).
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

