&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN


/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-PERSONS LIKE PERSONS.



&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  root\PersonDE.w
      PURPOSE:  Person Data Entry
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

/*{INSUR\prod\ALP\CONSTANT_ON.I}*/

&SCOPED-DEFINE MODULE           TentBorRnw
/*&SCOPED-DEFINE SUB-MODULE       */

&SCOPED-DEFINE MAIN-TABLE       POLCOM /* alpsubs*/
&SCOPED-DEFINE MAIN-KEY         POLCOM.POL_SERNO /*alpsubs.ReferCode*/
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE

/*&SCOPED-DEFINE MAIN-VALIDATE  */
/*&SCOPED-DEFINE CAPS-LIST        */
/*&SCOPED-DEFINE RETURN-LIST    */
&SCOPED-DEFINE MAIN-DISPLAY     

{incl\TM-InitX.i}                /* Define/Initialize Template Variables */

/* PARAMETERS DEFINITIONS:                                              */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT  PARAMETER P_MMYY     AS CHAR NO-UNDO.
 DEF INPUT  PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
 DEF OUTPUT PARAMETER PL_Cancel  AS LOG  NO-UNDO.
&ELSE
 DEF VAR P_MMYY       AS CHAR INIT "01/2002" NO-UNDO.
 DEF VAR WIN-HANDLE   AS WIDGET-HANDLE    NO-UNDO.
 DEF VAR PL_Cancel    AS LOG              NO-UNDO.
&ENDIF
DEF VAR P_Action     AS CHAR INIT "Edit" NO-UNDO.

DEF VAR FD_TOT      AS DEC EXTENT 10        NO-UNDO.
DEF VAR LL_ACCSS    AS LOG                  NO-UNDO.
DEF VAR LC_EXT      AS CHAR                 NO-UNDO.
DEF VAR LC_FILE     AS CHAR                 NO-UNDO.
DEF VAR DirName     AS CHAR                 NO-UNDO.
DEF VAR LC_IMP_D    AS CHAR                 NO-UNDO.
def var ll_started  AS LOG                  NO-UNDO.
def stream e-stream.

/* fields */
DEF VAR   LD_ComRate            as DEC           NO-UNDO.
DEF VAR   LC_NAME               AS CHAR          NO-UNDO.
DEF VAR   LC_EduPlan            AS CHAR          NO-UNDO.
DEF VAR   LC_Address            AS CHAR          NO-UNDO.
DEF VAR   LI_Dpnd_TAge          AS INT           NO-UNDO.
DEF VAR   LI_Ins_Age            AS INT           NO-UNDO.
DEF VAR   LC_INS_NAME           AS CHAR          NO-UNDO.
DEF VAR   LC_Dpnd               AS CHAR          NO-UNDO.
DEF VAR   LC_Univ               AS CHAR          NO-UNDO.
DEF VAR   LC_Phone              AS CHAR          NO-UNDO. 
DEF VAR   LI_UnpaidPrem         AS INT           NO-UNDO. 
DEF VAR   LC_agent              AS CHAR          NO-UNDO.
DEF VAR   LI_NPAY               AS INT           NO-UNDO.
DEF VAR   LC_FPAY               AS CHAR          NO-UNDO.
DEF VAR   LC_FACC               AS CHAR          NO-UNDO.
DEF VAR   LC_Delm               AS CHAR init "^" NO-UNDO.
DEF VAR   LC_PRD                AS CHAR          NO-UNDO.
DEF VAR   LI_SEQ                AS INT           NO-UNDO.
DEF VAR   LI_Anl_Premium        AS INT           NO-UNDO.

DEF VAR   LC_Agents             AS CHAR          NO-UNDO. /**/
DEF SHARED TEMP-TABLE T-POLCOM  LIKE POLCOM
    FIELD PolStatus    AS CHAR
    INDEX I-DATE AS PRIMARY STATUS_DATE.
DEF SHARED TEMP-TABLE T-SMAALP    LIKE SMAALP.
DEF SHARED TEMP-TABLE T-ALPDPND   LIKE ALPDPND.
DEF SHARED TEMP-TABLE T-ALPINS    LIKE ALPINS.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS SEL-prod TG-Expire B_HELP B_Done B_Cancel 
&Scoped-Define DISPLAYED-OBJECTS FC_HDR F_fDate F_tDATE SEL-prod Tg-Agt ~
TG-Expire F_displ 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-3 FC_HDR 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD DTOS MAIN-WIN 
FUNCTION DTOS RETURNS CHARACTER
  ( P_DATE AS DATE )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD PAD MAIN-WIN 
FUNCTION PAD RETURNS CHARACTER
  ( P_STRING AS CHAR, P_LENGTH AS INT )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD STOD MAIN-WIN 
FUNCTION STOD RETURNS DATE
  ( P_STR AS CHAR )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Done AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE FC_HDR AS CHARACTER FORMAT "X(256)":U INITIAL "TENTATIVE Renewal Bordereau" 
     VIEW-AS FILL-IN 
     SIZE 47 BY 1.05
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE F_displ AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 64.4 BY 1.1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE F_fDate AS DATE FORMAT "99/99/9999":U 
     LABEL "From Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15.2 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE F_tDATE AS DATE FORMAT "99/99/9999":U 
     LABEL "To Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15.2 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 72.8 BY 1.86.

DEFINE RECTANGLE RECT-158
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 72.4 BY 7.19.

DEFINE VARIABLE SEL-prod AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 17 BY 3.81
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Tg-Agc AS LOGICAL INITIAL no 
     LABEL "by Branch" 
     VIEW-AS TOGGLE-BOX
     SIZE 16 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE Tg-Agt AS LOGICAL INITIAL yes 
     LABEL "by  Agent" 
     VIEW-AS TOGGLE-BOX
     SIZE 17 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE Tg-clm AS LOGICAL INITIAL no 
     LABEL "by Claims" 
     VIEW-AS TOGGLE-BOX
     SIZE 16 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE Tg-Ctr AS LOGICAL INITIAL no 
     LABEL "by Contract" 
     VIEW-AS TOGGLE-BOX
     SIZE 16 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE TG-Expire AS LOGICAL INITIAL no 
     LABEL "Print only policies due to expire." 
     VIEW-AS TOGGLE-BOX
     SIZE 38.6 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     FC_HDR AT ROW 1.62 COL 12.8 COLON-ALIGNED NO-LABEL
     F_fDate AT ROW 3.76 COL 17 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     F_tDATE AT ROW 3.76 COL 51 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Tg-Ctr AT ROW 5 COL 12.4
     SEL-prod AT ROW 5.52 COL 30.8 HELP
          "Units where User have Access" NO-LABEL
     Tg-Agc AT ROW 6 COL 12.4
     Tg-Agt AT ROW 6.91 COL 12.4
     Tg-clm AT ROW 7.86 COL 12.4
     TG-Expire AT ROW 9.57 COL 12.4
     F_displ AT ROW 11.05 COL 4.4 COLON-ALIGNED NO-LABEL
     B_HELP AT ROW 12.71 COL 65.6 HELP
          "Help"
     B_Done AT ROW 12.86 COL 20 HELP
          "Save Record & Exit"
     B_Cancel AT ROW 12.86 COL 36 HELP
          "Abort Update & Exit"
     RECT-158 AT ROW 3.43 COL 2.6
     RECT-1 AT ROW 12.52 COL 2.2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 76.2 BY 14.52
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-PERSONS T "?" ? ims PERSONS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Renewal Bordereau"
         COLUMN             = 101.8
         ROW                = 7.52
         HEIGHT             = 14.52
         WIDTH              = 76.8
         MAX-HEIGHT         = 33.29
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 33.29
         VIRTUAL-WIDTH      = 204.8
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = 8
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
ASSIGN 
       B_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_Done:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PERSONS-FORM".

/* SETTINGS FOR FILL-IN FC_HDR IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN F_displ IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_fDate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_tDATE IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-158 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       SEL-prod:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR TOGGLE-BOX Tg-Agc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       Tg-Agc:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX Tg-Agt IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX Tg-clm IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       Tg-clm:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX Tg-Ctr IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       Tg-Ctr:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  RUN help\AppHelp.p (B_Help:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-WIN
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
DO WITH FRAME MAIN-FRAME:
   if ll_started then do:
      LL_Work = no.
      MESSAGE "Sure you want to Stop the Process of Bordereau Printing ?"
              VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Please Confirm..."
              UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
      ll_started = no.
      Enable {&LIST-2}.
      enable b_done B_Cancel.
      RETURN NO-APPLY.
   end.
   else do:
        LL_Work = no.
        MESSAGE "Sure you want to leave without  Bordereau Printing ?"
           VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          TITLE "Please Confirm..."
         UPDATE LL_Work.
        IF NOT LL_Work THEN RETURN NO-APPLY.
        APPLY "CLOSE" TO THIS-PROCEDURE.
   end.
END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* OK */
DO:
        ASSIGN {&LIST-2}.
        RUN VALIDATE.
        IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.

        LL_Work = no.
        LC_WORK = "Sure you want to  Print Bordereau".
        MESSAGE LC_WORK
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
            UPDATE LL_Work.
        IF NOT LL_Work THEN RETURN NO-APPLY.

        RUN REPL-DATA.
        IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.

        APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-prod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-prod MAIN-WIN
ON HELP OF SEL-prod IN FRAME MAIN-FRAME
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.

  ASSIGN LH_PARENT           = SELF:FRAME
         LC_RETURN           = SELF:LIST-ITEMS
         LH_PARENT:SENSITIVE = no
         LC_RETURN = IF TRIM(LC_Return) = "" THEN "" ELSE LC_RETURN.

  RUN help\Agent-Sel.w(False, INPUT-OUTPUT LC_RETURN).


  ASSIGN /*CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW*/
         LH_PARENT:SENSITIVE = yes.

  IF LC_RETURN <> ? THEN DO:
     ASSIGN SELF:LIST-ITEMS = IF LC_RETURN = "" THEN " " ELSE LC_RETURN
            LC_Agents     = LC_RETURN
            SEL-prod    = ENTRY(1,LC_RETURN).
  END.
      
  IF LOOKUP("*",LC_RETURN) > 0 THEN DO:
      FOR EACH AGENTS NO-LOCK:
          IF CAN-DO(LC_RETURN,AGENTS.Agt_Code) THEN 
          ASSIGN LC_Agents = LC_Agents + "," + AGENTS.Agt_Code.
      END.
  END.
  DISPLAY SEL-prod
     WITH FRAME MAIN-FRAME. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TG-Expire
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TG-Expire MAIN-WIN
ON VALUE-CHANGED OF TG-Expire IN FRAME MAIN-FRAME /* Print only policies due to expire. */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */

{incl\TM-MainX.i}

{incl\TM-IPLbX.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
/* MESSAGE (IF PL_Cancel THEN "Cancelled" ELSE "Done").*/
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN  _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
  THEN DELETE WIDGET MAIN-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN  _DEFAULT-ENABLE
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
  DISPLAY FC_HDR F_fDate F_tDATE SEL-prod Tg-Agt TG-Expire F_displ 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE SEL-prod TG-Expire B_HELP B_Done B_Cancel 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FILLDOC MAIN-WIN 
PROCEDURE FILLDOC :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

    ASSIGN DOCDET.Det_Seq     = T-POLCOM.POLICY_NO /*ALPSUBS.POLICY_No*/
           DOCDET.Det_Fld1    = T-POLCOM.PRODUCT + "/" + STRING(T-POLCOM.POLICY_No)
           DOCDET.Det_Fld2    = "-" + LC_Delm + STRING(t-polcom.next_premium) /*string(ALPSUBS.Inception)*/ 
                + LC_Delm + STRING(T-SMAALP.pol_year - 1) + "/" + STRING(year(T-POLCOM.expiry) -  year(T-POLCOM.firstinception)) + LC_Delm + T-smaalp.pol_acc_no
                + LC_Delm + STRING(T-SMAALP.CvrA_amt) + LC_Delm + STRING(T-SMAALP.CvrA_var) + LC_Delm + STRING(T-SMAALP.CvrB_amt,"->>>,>>>,>>>,>>9") 
                + LC_Delm + STRING(T-SMAALP.CvrB_Mth) + LC_Delm + STRING(T-SMAALP.CvrB_var) + LC_Delm + STRING(T-SMAALP.CvrC_var) 
                + LC_Delm + STRING(T-SMAALP.PTD_pct_dth) + LC_Delm + STRING(T-SMAALP.Acc_pct) + LC_Delm + STRING(T-SMAALP.War_pct) 
                + LC_Delm + T-POLCOM.Col_Code
           DOCDET.Det_Fld3    = STRING(T-POLCOM.PIN) + LC_Delm + LC_NAME + LC_Delm + STRING(LI_Anl_Premium) /*string(UNPAID.TotalFC)*/ 
                + LC_Delm + CURRENCY.Cur_Desc + LC_Delm + CURRENCY.Cur_Short + LC_Delm + T-POLCOM.POLSTATUS /*+ codes.Eng_full*/
           DOCDET.Det_Fld4    = T-POLCOM.Agt_Type + LC_Delm /*string(ALPSUBS.AgencyNo,"999") + LC_Delm + AGENCY.AgencyName*/
           DOCDET.Det_Fld5    = T-POLCOM.agt_code + LC_Delm + LC_Agent + LC_Delm + STRING(LD_ComRate)
                + LC_Delm + STRING(T-SMAALP.VarRate) + LC_Delm + T-POLCOM.Pay_Frq + LC_Delm + T-POLCOM.Pay_Mode 
                + LC_Delm + STRING(T-POLCOM.Net_Frq) + LC_Delm + LC_Dpnd + LC_Delm + STRING(LI_UnpaidPrem) + LC_Delm + STRING(LI_Ins_Age) + LC_Delm + LC_INS_NAME
                + LC_Delm + LC_Phone + LC_Delm + "-" + LC_Delm + STRING(LI_Dpnd_TAge) + LC_Delm + LC_EduPlan + LC_Delm + LC_Univ
           DOCDET.DET_Fld6    = STRING(LI_NPAY) + LC_Delm + LC_FPAY + LC_Delm + LC_FACC
           DOCDET.DET_Fld7    = DOCDET.DET_Fld7 + " as at " + ENTRY(MONTH(f_tdate),{incl\months.i}) + " " +
                                STRING(YEAR(f_tdate),"9999")
           DOCDET.DET_Fld8    = LC_Address .
     RELEASE DOCDET.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrntBData MAIN-WIN 
PROCEDURE PrntBData :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF BUFFER REP-CODES  FOR CODES.

DEF VAR   LC_Type               AS CHAR          NO-UNDO.
DEF VAR   LC_Program            AS CHAR          NO-UNDO.
DEF VAR   LC_RepName            AS CHAR          NO-UNDO.
DEF VAR   LC_Title              AS CHAR          NO-UNDO.
DEF VAR   LC_Filter             AS CHAR          NO-UNDO.
def var   LC_TYPELIST           AS CHAR          NO-UNDO.
DEF VAR   i                     AS INT           NO-UNDO.
DEF VAR   LI_Agents             AS INT           NO-UNDO.
DEF VAR   LC_Agents1            AS CHAR          NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    F_displ:screen-value ="Cleaning Report Data: ".
    ASSIGN LC_Type    = " , , , "
           LC_Program = " , , , "
           LC_RepName = " , , , "
           LC_Title   = " , , , ". 
    IF TG-CTR THEN DO: /* NOT USED */
       FIND REP-CODES WHERE REP-CODES.TBL_NAME = "_REPTYPE"
                         AND REP-CODES.CODE     = "RNWCTR" NO-LOCK NO-ERROR.
       IF NOT AVAILABLE REP-CODES THEN RETURN "ERROR".
       ASSIGN ENTRY(1,LC_Type)    = REP-CODES.Eng_short + GC_STATION 
              ENTRY(1,LC_Program) = REP-CODES.Arb_full               
              ENTRY(1,LC_RepName) = REP-CODES.Arb_Short              
              ENTRY(1,LC_Title)   = "Renewal Bordereau by Contract".
      
       FOR EACH DOCDET WHERE DOCDET.DocType = ENTRY(1,LC_Type):
           PROCESS EVENTS.
           DELETE DOCDET.
       END.
    end.
    IF TG-AGC THEN DO:  /* NOT USED */
       FIND REP-CODES WHERE REP-CODES.TBL_NAME = "_REPTYPE"
                         AND REP-CODES.CODE     = "RNWAGC" NO-LOCK NO-ERROR.
       IF NOT AVAILABLE REP-CODES THEN RETURN "ERROR".
       assign ENTRY(2,LC_Type)    = REP-CODES.Eng_short + GC_STATION 
              ENTRY(2,LC_Program) = REP-CODES.Arb_full               
              ENTRY(2,LC_RepName) = REP-CODES.Arb_Short              
              ENTRY(2,LC_Title)   = "TENTATIVE Renewal Bordereau by Branch".
       FOR EACH DOCDET WHERE DOCDET.DocType = ENTRY(2,LC_Type):
           PROCESS EVENTS.
           DELETE DOCDET.
       END.
    end.

    /****************************************************************************************/
    IF TG-AGT THEN DO: /* BY AGENTS */
       FIND REP-CODES WHERE REP-CODES.TBL_NAME = "_REPTYPE"
                        AND REP-CODES.CODE     = "RNWAGTtent" NO-LOCK NO-ERROR.
       IF NOT AVAILABLE REP-CODES THEN RETURN "ERROR".
       assign ENTRY(3,LC_Type)    = REP-CODES.Eng_short + GC_STATION 
              ENTRY(3,LC_Program) = REP-CODES.Arb_full               
              ENTRY(3,LC_RepName) = REP-CODES.Arb_Short              
              ENTRY(3,LC_Title)   = "TENTATIVE Renewal Bordereau by Agent".
       
       FOR EACH DOCDET WHERE DOCDET.DocType = ENTRY(3,LC_Type):
           PROCESS EVENTS.
           DELETE DOCDET.
       END.
    end.
    /****************************************************************************************/

    IF TG-CLM THEN DO:  /* NOT USED */
       FIND REP-CODES WHERE REP-CODES.TBL_NAME = "_REPTYPE"
                         AND REP-CODES.CODE     = "RNWCLM" NO-LOCK NO-ERROR.
       IF NOT AVAILABLE REP-CODES THEN RETURN "ERROR".
       assign ENTRY(4,LC_Type)    = REP-CODES.Eng_short + GC_STATION 
              ENTRY(4,LC_Program) = REP-CODES.Arb_full               
              ENTRY(4,LC_RepName) = REP-CODES.Arb_Short              
              ENTRY(4,LC_Title)   = "TENTATIVE  Claims Renewal Bordereau by Contract".
       FOR EACH DOCDET WHERE DOCDET.DocType = ENTRY(4,LC_Type):
           PROCESS EVENTS.
           DELETE DOCDET.
       END.
    end.
    IF TG-CTR OR TG-AGC OR TG-AGT THEN DO:
       LC_TYPELIST = "1,2,3".
    END.
    IF TG-CLM THEN DO:
       LC_TYPELIST = (IF LC_TYPELIST <> "" THEN LC_TYPELIST + "," ELSE "") + "A,B,C".
    END.
    
  /******************************************************************/    
    /*IF the list is empty than take all agents********************/
    IF LC_Agents = "" THEN 
        ASSIGN LC_Agents1 = "*"
               LC_Agents  = "*".
  
  
    IF LOOKUP("*",LC_Agents1) > 0 THEN DO:
        FOR EACH AGENTS NO-LOCK:
            IF CAN-DO(LC_Agents1,AGENTS.Agt_Code) THEN 
            ASSIGN LC_Agents = LC_Agents + "," + AGENTS.Agt_Code.
        END.
    END.
    /**************************************************************/
  /******************************************************************/
    
    DO LI_Agents = 1 TO NUM-ENTRIES(LC_Agents): 
    FOR EACH T-POLCOM WHERE T-POLCOM.Agt_Code = ENTRY(LI_Agents,LC_Agents)
                        AND T-POLCOM.STATUS_date  >= f_fdate 
                        AND T-POLCOM.STATUS_date  <= f_tdate NO-LOCK,
        EACH T-SMAALP OF T-POLCOM NO-LOCK,
        EACH CURRENCY OF T-POLCOM NO-LOCK,
        EACH PRODUCT  OF T-POLCOM NO-LOCK:      

        
        F_displ:screen-value ="Create Report Data: " + T-POLCOM.PRODUCT + "/" + STRING(T-POLCOM.POLICY_No).

        PROCESS EVENTS.
        IF NOT ll_started THEN RETURN "ERROR".

        IF TG-Expire AND ( (T-SMAALP.Pol_Year - 1)  <> (YEAR(T-POLCOM.Expiry) - YEAR(T-POLCOM.FirstInception)) ) THEN NEXT.
                
        IF T-POLCOM.POLSTATUS <> "Anniversary" THEN NEXT.
                
        /* get names */
        RUN LIB\GETPNAME.P (T-POLCOM.PIN,NO, OUTPUT LC_NAME).
        RUN LIB\GETAGENT.P (T-POLCOM.AGT_CODE,NO, OUTPUT LC_Agent).

        /* get insured name */
        ASSIGN LC_INS_NAME = "".
        IF T-POLCOM.PIN <> T-POLCOM.insPIN THEN DO:
            RUN LIB\GETPNAME.P (T-POLCOM.insPIN,NO, OUTPUT LC_INS_NAME).
            FIND T-ALPINS WHERE T-ALPINS.Pol_Serno = T-POLCOM.Pol_Serno
                            AND T-ALPINS.PIN = T-POLCOM.InsPIN NO-LOCK NO-ERROR.
        END.
        ELSE 
            FIND T-ALPINS WHERE T-ALPINS.Pol_Serno = T-POLCOM.Pol_Serno
                            AND T-ALPINS.PIN       = T-POLCOM.PIN NO-LOCK NO-ERROR.

        IF AVAIL T-ALPINS THEN 
            ASSIGN LI_Ins_Age = T-ALPINS.InsAge.
        ELSE 
            ASSIGN LI_Ins_Age = 0.

        /* get address information */
        FIND ADDRESS WHERE ADDRESS.PIN     = T-POLCOM.PIN
                       AND ADDRESS.ADR_SEQ = T-POLCOM.Adr_Seq NO-LOCK NO-ERROR.
        IF AVAIL ADDRESS THEN
                ASSIGN LC_Phone = TRIM(ADDRESS.Adr_Phone[1] + " " + ADDRESS.Adr_Phone[2] + " " + ADDRESS.Adr_Phone[3])
                       LC_Address = TRIM(ADDRESS.Adr_Line1 + " " + ADDRESS.Adr_Line2 + " " + ADDRESS.Adr_Line3).
        ELSE ASSIGN LC_Phone = " "
                    LC_Address = " ".

        /* retrieving dependants */
        ASSIGN LC_Dpnd=" - - - - "
               LC_Univ=" - - - - "
               i=1
               LI_Dpnd_TAge = 0.
        FOR EACH T-ALPDPND WHERE T-ALPDPND.Pol_Serno = T-POLCOM.Pol_Serno NO-LOCK:
            ASSIGN ENTRY(i,LC_Dpnd,"-") = STRING(T-ALPDPND.Dp_Age) + "/" + TRIM(STRING( T-ALPDPND.Dp_Schooling, ">>>,>>>,>>9" ))
                   ENTRY(i,LC_Univ,"-") = STRING(T-ALPDPND.Dp_university, ">>>,>>>,>>9" )
                   LI_Dpnd_TAge = T-ALPDPND.Dp_Schl_Term_Age
                   i = i + 1.
        END.                     
        
        /* getting EducationPlan status */                
        FIND POLCOM WHERE POLCOM.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK NO-ERROR.
        IF AVAIL POLCOM THEN DO:   
            RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_PRD, OUTPUT LI_SEQ).
            IF RETURN-VALUE <> "" THEN UNDO ,RETURN "Could not find U/W Strategy".
            RUN INSUR\PROD\ALPGETSTR.P (LC_PRD,LI_SEQ,"EducationPlan",POLCOM.cur_code,OUTPUT LC_work).
            ASSIGN  LC_EduPlan = LC_work
                    LI_Anl_Premium = POLCOM.Anl_Premium.
        END.
        ELSE 
            ASSIGN  LC_EduPlan = "no"
                    LI_Anl_Premium = 0.

        /* getting unpaids to calculate total unpaid ammount */
        LI_UnpaidPrem = 0.
        FOR EACH UNPAID WHERE UNPAID.Prm_Status = "U" 
                          AND UNPAID.Product = T-POLCOM.Product
                          AND UNPAID.Policy_no = T-POLCOM.Policy_no NO-LOCK:
               ASSIGN LI_UnpaidPrem = LI_UnpaidPrem + UNPAID.TotalFC - UNPAID.PaidFC - UNPAID.Discount - UNPAID.AddDiscountFC. 
        END.
                                                                                                   
        ASSIGN LD_ComRate = (IF T-SMAALP.POL_YEAR = 1 THEN t-POLCOM.COM1_RATE ELSE t-POLCOM.COM2_RATE) /*0*/
               LI_NPAY    = 0
               LC_FPAY    = "-"
               LC_FACC    = "-".
        /*
        IF INDEX("1,2,3",ALPSUBS.Issu_type) > 0 THEN DO:
           FIND SUBFYL WHERE SUBFYL.Sub_SerNo = ALPSUBS.SerialNo NO-LOCK NO-ERROR.
           IF AVAILABLE SUBFYL THEN assign LD_ComRate = SUBFYL.Com_Rate.
           
        END.
        ELSE DO:
           FIND first CLAIMDET WHERE CLAIMDET.ClaimSerial = ALPSUBS.SerialNo no-lock no-error.
           IF AVAILABLE CLAIMDET THEN DO:
              FIND first CLMALP WHERE CLMALP.Claimserno = CLAIMDET.Claimserno no-lock no-error.
              IF AVAILABLE CLMALP then do:
                 ASSIGN LI_NPAY    = CLMALP.clm_nbrpay
                        LC_FPAY    = (IF CLMALP.clm_frqpay <> "" THEN CLMALP.clm_frqpay ELSE LC_FPAY)
                        LC_FACC    = (IF CLMALP.clm_acc <> "" THEN CLMALP.clm_acc ELSE LC_FACC).
                 li_work = index("MQHY",LC_FPAY).
                 LC_FPAY = ENTRY(LI_WORK,"Monthly,Quarterly,Half-yearly,Yearly").
              END.
           END.
        END.
        */      

        IF TG-CTR /*AND INDEX("1,2,3",ALPSUBS.Issu_type) > 0 */ THEN DO:
           CREATE DOCDET.
           ASSIGN DOCDET.DocType     = ENTRY(1,LC_Type)
                  DOCDET.Pol_SerNo   = 0
                  DOCDET.Sub_SerNo   = 0
                  DOCDET.Det_Section = T-POLCOM.CUR_CODE /*ALPSUBS.CUR_CODE*/
                  DOCDET.Det_TYPE    = T-POLCOM.POLSTATUS /*ALPSUBS.Issu_Type*/
                  DOCDET.DET_Fld7    = ENTRY(1,LC_Title).
           run filldoc.
        END.
        IF TG-AGC /* AND INDEX("1,2,3",ALPSUBS.Issu_type) > 0 */ THEN DO:
           CREATE DOCDET.
           ASSIGN DOCDET.DocType     = ENTRY(2,LC_Type)
                  DOCDET.Pol_SerNo   = 0
                  DOCDET.Sub_SerNo   = 0
                  DOCDET.Det_Section = "" /*string(ALPSUBS.AgencyNo,"999")*/
                  DOCDET.Det_TYPE    = T-POLCOM.CUR_CODE /*ALPSUBS.CUR_CODE*/
                  DOCDET.DET_Fld7    = ENTRY(2,LC_Title).
           run filldoc.
        END.
        IF TG-AGT /* AND INDEX("1,2,3",ALPSUBS.Issu_type) > 0 */ THEN DO:   
           CREATE DOCDET.
           ASSIGN DOCDET.DocType     = ENTRY(3,LC_Type)
                  DOCDET.Pol_SerNo   = 0
                  DOCDET.Sub_SerNo   = 0
                  DOCDET.Det_Section = "" /*string(ALPSUBS.AgencyNo,"999")*/
                  DOCDET.Det_TYPE    = T-POLCOM.AGT_CODE + "-" + T-POLCOM.CUR_CODE /*unpaid.Agt_code + "-" + ALPSUBS.CUR_CODE*/
                  DOCDET.DET_Fld7    = ENTRY(3,LC_Title).
           run filldoc.
        END.
        IF TG-CLM /* AND INDEX("A,B,C",ALPSUBS.Issu_type) > 0 */ THEN DO:
           CREATE DOCDET.
           ASSIGN DOCDET.DocType     = ENTRY(4,LC_Type)
                  DOCDET.Pol_SerNo   = 0
                  DOCDET.Sub_SerNo   = 0
                  DOCDET.Det_Section = T-POLCOM.CUR_CODE /*ALPSUBS.CUR_CODE*/
                  DOCDET.Det_TYPE    = T-POLCOM.POLSTATUS /*ALPSUBS.Issu_Type*/
                  DOCDET.DET_Fld7    = ENTRY(4,LC_Title).
           run filldoc.
        END.
    END.     /*For Each*/
    END. /*DO*/   
    
    IF TG-CTR THEN DO:
       ASSIGN LC_Filter  = "DOCDET.DocType = '" + entry(1,LC_Type) + "'". 
       FIND FIRST DOCDET WHERE DOCDET.DocType = entry(1,LC_Type) NO-LOCK NO-ERROR.
       IF GL_NetWork AND AVAILABLE DOCDET THEN DO: 
          RUN util\R-Print.w (ENTRY(1,LC_Program),         /* Library Name */
                              ENTRY(1,LC_RepName),         /* Report Name */
                              ENTRY(1,LC_Title),
                              "O",                /* Override Filter */
                              LC_Filter,          /* Filter */
                              "",                 /* Parameters */
                              0).                 /* #Copies */
       END.
    END.
    IF TG-AGC THEN DO:
       ASSIGN LC_Filter  = "DOCDET.DocType = '" + entry(2,LC_Type) + "'". 
       FIND FIRST DOCDET WHERE DOCDET.DocType = entry(2,LC_Type) NO-LOCK NO-ERROR.
       IF GL_NetWork AND AVAILABLE DOCDET THEN DO: 
          RUN util\R-Print.w (ENTRY(2,LC_Program),         /* Library Name */
                              ENTRY(2,LC_RepName),         /* Report Name */
                              ENTRY(2,LC_Title),
                              "O",                /* Override Filter */
                              LC_Filter,          /* Filter */
                              "",                 /* Parameters */
                              0).                 /* #Copies */
       END.
    END.
    IF TG-AGT THEN DO:
       ASSIGN LC_Filter  = "DOCDET.DocType = '" + entry(3,LC_Type) + "'". 
       
       FIND FIRST DOCDET WHERE DOCDET.DocType = entry(3,LC_Type) NO-LOCK NO-ERROR. 
       IF GL_NetWork AND AVAILABLE DOCDET THEN DO:                                                          
          RUN util\R-Print.w (ENTRY(3,LC_Program),         /* Library Name */
                              ENTRY(3,LC_RepName),         /* Report Name */
                              ENTRY(3,LC_Title),
                              "O",                /* Override Filter */
                              LC_Filter,          /* Filter */
                              "",                 /* Parameters */
                              0).                 /* #Copies */
       END.
    END.
    IF TG-CLM THEN DO:
       ASSIGN LC_Filter  = "DOCDET.DocType = '" + entry(4,LC_Type) + "'". 
       FIND FIRST DOCDET WHERE DOCDET.DocType = entry(4,LC_Type) NO-LOCK NO-ERROR.
       IF GL_NetWork AND AVAILABLE DOCDET THEN DO: 
          RUN util\R-Print.w (ENTRY(4,LC_Program),         /* Library Name */
                              ENTRY(4,LC_RepName),         /* Report Name */
                              ENTRY(4,LC_Title),
                              "O",                /* Override Filter */
                              LC_Filter,          /* Filter */
                              "",                 /* Parameters */
                              0).                 /* #Copies */
       END.
    END.
END.               
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE repl-data MAIN-WIN 
PROCEDURE repl-data :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_retry  AS INT INIT 0 NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    disable {&list-2} B_Done.
    ll_started = yes.
    F_displ:screen-value = "Clean Temporary Files".
    RUN PrntBData.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
    
    ASSIGN f_FDATE = date(INT(ENTRY(1,P_MMYY,"/")), 1, INT(ENTRY(2,P_MMYY,"/"))).
    run lib\Lastday.p (f_FDATE, output li_work).
    ASSIGN f_TDATE = date(month(f_FDATE),li_work,year(f_FDATE)).

    DISPLAY f_FDATE f_TDATE {&LIST-2}.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE VALIDATE MAIN-WIN 
PROCEDURE VALIDATE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT TG-CTR AND NOT TG-AGC AND NOT TG-AGT and not tg-clm THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION DTOS MAIN-WIN 
FUNCTION DTOS RETURNS CHARACTER
  ( P_DATE AS DATE ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
  LC_WORK = STRING(YEAR(P_DATE),"9999") + STRING(MONTH(P_DATE),"99") + STRING(DAY(P_DATE),"99").
  RETURN LC_WORK.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION PAD MAIN-WIN 
FUNCTION PAD RETURNS CHARACTER
  ( P_STRING AS CHAR, P_LENGTH AS INT ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
  LC_WORK = SUBSTR(P_STRING,1,P_LENGTH).
  IF LENGTH(LC_WORK) < P_LENGTH THEN 
     LC_WORK = LC_WORK + FILL(" ",P_LENGTH - LENGTH(LC_WORK)).
  RETURN LC_WORK.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION STOD MAIN-WIN 
FUNCTION STOD RETURNS DATE
  ( P_STR AS CHAR ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
  DEF VAR LD_DATE AS DATE NO-UNDO.
  LD_DATE = DATE(INT(SUBSTR(P_STR,5,2)),INT(SUBSTR(P_STR,7,2)),INT(SUBSTR(P_STR,1,4))) NO-ERROR.
  RETURN LD_DATE.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

