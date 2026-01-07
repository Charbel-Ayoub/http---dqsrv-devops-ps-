&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-GRPMBR FOR GRPMBR.
DEFINE BUFFER B-MSMADEP FOR MSMADEP.
DEFINE BUFFER B-PERSONS FOR PERSONS.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: insur\group\...\GrpMList.w
  Description: List Group Members
------------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

CREATE WIDGET-POOL.

{incl\sysvar.i}
{incl\GetProg.i}

&SCOPED-DEFINE CoDir                {insur\group\Deploy.i}
&SCOPED-DEFINE DOCUMENTS-DIR        "_DOCUMENTS-DIR"
                                      
&SCOPED-DEFINE MENU_RUN     yes

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ELSE
&IF "{&MENU_RUN}" = "yes" &THEN
{incl\process.i}
&ENDIF
&ENDIF

/* Local Variable Definitions ---                                       */

    DEF TEMP-TABLE T-Groups NO-UNDO
        FIELD Product       AS CHAR
        FIELD Policy        AS INT
        FIELD Pol_SerNo     AS INT
        FIELD GROUP_ID      AS CHAR
        FIELD PolicyHolder  AS CHAR
        FIELD Inception     AS DATE
        FIELD Expiry        AS DATE
        FIELD Cur_Code      AS CHAR
        FIELD NetPrem       AS DEC
        FIELD Charges       AS DEC
        FIELD PropStps      AS DEC
        FIELD Tax           AS DEC
        FIELD Gross         AS DEC
        FIELD Com_Rate      AS DEC
        FIELD Com_Amt       AS DEC
        FIELD ClaimsEval    AS DEC
        FIELD LossRatio     AS DEC
        INDEX ByPolicy Product Policy Pol_SerNo.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Li_Month Li_Year Btn_Export Btn_Close 
&Scoped-Define DISPLAYED-OBJECTS Li_Month Li_Year LC_StatusBar 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetInsName Dialog-Frame 
FUNCTION GetInsName RETURNS CHARACTER
( PI_PIN AS INT, PC_Name AS CHAR)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24 TOOLTIP "Exit"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Export 
     IMAGE-UP FILE "icons/export-u.bmp":U
     IMAGE-DOWN FILE "icons/export-d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/export-i.bmp":U
     LABEL "Export" 
     SIZE 8 BY 1.62 TOOLTIP "Export Group Data"
     BGCOLOR 8 .

DEFINE VARIABLE LC_StatusBar AS CHARACTER FORMAT "X(256)":U INITIAL "Press Export Button to Start Processing" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 78 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Li_Month AS INTEGER FORMAT "99":U INITIAL 0 
     LABEL "Month" 
     VIEW-AS FILL-IN 
     SIZE 15.6 BY 1 NO-UNDO.

DEFINE VARIABLE Li_Year AS INTEGER FORMAT "9999":U INITIAL 0 
     LABEL "Year" 
     VIEW-AS FILL-IN 
     SIZE 15.6 BY 1 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     Li_Month AT ROW 2.67 COL 18.4 COLON-ALIGNED
     Li_Year AT ROW 3.76 COL 18.4 COLON-ALIGNED
     Btn_Export AT ROW 2.62 COL 41.8
     Btn_Close AT ROW 1.24 COL 74.4
     LC_StatusBar AT ROW 5.24 COL 2.4 NO-LABEL
     SPACE(1.19) SKIP(2.18)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Group Loss Ratio".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-GRPMBR B "?" ? ims GRPMBR
      TABLE: B-MSMADEP B "?" ? ims MSMADEP
      TABLE: B-PERSONS B "?" ? ims PERSONS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
   Custom                                                               */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN LC_StatusBar IN FRAME Dialog-Frame
   NO-ENABLE ALIGN-L                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Dialog-Frame
/* Query rebuild information for DIALOG-BOX Dialog-Frame
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Dialog-Frame */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Group Loss Ratio */
DO:
   APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Export
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Export Dialog-Frame
ON CHOOSE OF Btn_Export IN FRAME Dialog-Frame /* Export */
DO:
    IF LI_Month = 0 OR LI_Year = 0 THEN DO:
        MESSAGE "Invalid Month" VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.

    ASSIGN LC_StatusBar = "Please wait...".
    DISPLAY LC_StatusBar WITH FRAME Dialog-Frame.
    
    RUN PolicyLossRatio.
    RUN ExportData.
    
    ASSIGN LC_StatusBar = "Procedure Successfully Terminated...".
    DISPLAY LC_StatusBar WITH FRAME Dialog-Frame.

    MESSAGE "Exported File created under " SKIP (1)
            GC_Dir + "Grp_LossRatio.csv".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_Month
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_Month Dialog-Frame
ON LEAVE OF Li_Month IN FRAME Dialog-Frame /* Month */
DO:
  ASSIGN {&SELF-NAME}.
  IF Li_Month > 12 THEN DO:
      MESSAGE "Invalid Month" VIEW-AS ALERT-BOX ERROR. 
      ASSIGN Li_Month = 0
             Li_Month:SCREEN-VALUE = "0".
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_Year Dialog-Frame
ON LEAVE OF Li_Year IN FRAME Dialog-Frame /* Year */
DO:
  ASSIGN {&SELF-NAME}.
  IF (Li_Year > YEAR(TODAY) OR Li_Year < 1900) AND Li_Year <> 0 THEN DO:
      MESSAGE "Invalid Year" VIEW-AS ALERT-BOX ERROR. 
      ASSIGN Li_Year = 0
             Li_Year:SCREEN-VALUE = "0".
      RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */
/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Close.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&IF "{&MENU_RUN}" = "yes" &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  DISPLAY Li_Month Li_Year LC_StatusBar 
      WITH FRAME Dialog-Frame.
  ENABLE Li_Month Li_Year Btn_Export Btn_Close 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportData Dialog-Frame 
PROCEDURE ExportData :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

OUTPUT TO VALUE(GC_Dir + "Grp_LossRatio.csv").
EXPORT DELIMITER ","
       "Product"
       "Policy"
       "Group ID"
       "Policy Holder" 
       "Inception"
       "Expiry" 
       "Ccy"
       "Net Premium" 
       "Charges"
       "Prop. Stamps"
       "Tax"
       "Gross Premium"
       "Commission Rate"
       "Commission Amount" 
       "Claims Evaluated"
       "Loss Ratio".

FOR EACH T-GROUPS:
    EXPORT DELIMITER "," 
        T-GROUPS.Product       
        T-GROUPS.Policy      
        T-GROUPS.GROUP_ID
        T-GROUPS.PolicyHolder
        T-GROUPS.Inception
        T-GROUPS.Expiry
        T-GROUPS.Cur_Code
        T-GROUPS.NetPrem
        T-GROUPS.Charges  
        T-GROUPS.PropStps 
        T-GROUPS.Tax      
        T-GROUPS.Gross
        T-GROUPS.Com_Rate      
        T-GROUPS.Com_Amt
        T-GROUPS.ClaimsEval
        T-GROUPS.LossRatio.
END.
OUTPUT CLOSE.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PolicyLossRatio Dialog-Frame 
PROCEDURE PolicyLossRatio :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LD_Date    AS DATE NO-UNDO.
DEF VAR LI_LastDay AS INT  NO-UNDO.
DEF VAR LC_GroupID AS CHAR NO-UNDO.
DEF VAR LC_PinName AS CHAR NO-UNDO.

DO WITH FRAME Dialog-Frame:
    EMPTY TEMP-TABLE T-GROUPS.
    RUN Lib\LastDay.p (DATE(Li_Month,01,Li_Year), OUTPUT Li_LastDay).
    LD_Date = DATE(Li_Month,Li_LastDay,Li_Year).

    FOR EACH POLCOM WHERE POLCOM.Product    = "GRH"
                      AND POLCOM.Rec_Type   = "1" NO-LOCK,
        EACH SUBFYL WHERE SUBFYL.Product    = Polcom.Product
                      AND SUBFYL.Policy     = POLCOM.Policy_No  
                      AND SUBFYL.Pol_SerNo  = POLCOM.Pol_SerNo NO-LOCK:

        IF LOOKUP(POLCOM.Status_Code,"B,C,D,E,R") > 0 THEN NEXT.
        
        IF POLCOM.Expiry > LD_Date AND POLCOM.Inception <= LD_Date THEN DO:
            FIND T-GROUPS WHERE T-GROUPS.Product   = SUBFYL.Product
                            AND T-GROUPS.Policy    = SUBFYL.Policy
                            AND T-GROUPS.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK NO-ERROR.
            IF NOT AVAILABLE T-GROUPS THEN DO:
                CREATE T-GROUPS.
                ASSIGN T-GROUPS.Product   = SUBFYL.Product
                       T-GROUPS.Policy    = SUBFYL.Policy
                       T-GROUPS.Pol_SerNo = SUBFYL.Pol_SerNo.
                ASSIGN LC_PinName = "" LC_GroupID = "".
                FIND FIRST GRPBNF WHERE GRPBNF.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
                IF AVAILABLE GRPBNF THEN DO:
                    FIND GRPPOL WHERE GRPPOL.Grp_Serial = GRPBNF.Grp_Serial NO-LOCK NO-ERROR.
                    IF AVAILABLE GRPPOL THEN DO:
                        FIND GROUPS WHERE GROUPS.Grp_SerNo = GRPPOL.Grp_SerNo NO-LOCK NO-ERROR.
                        IF AVAILABLE GROUPS THEN DO:
                            ASSIGN T-GROUPS.GROUP_ID = GROUPS.GROUP_ID.
                            FIND PERSONS WHERE PERSONS.Pin = GROUPS.Pin NO-LOCK NO-ERROR.
                            IF AVAILABLE PERSONS THEN
                                ASSIGN T-GROUPS.PolicyHolder = PERSONS.FirstName.
                        END.
                    END.
                END.
            END.

            ASSIGN 
                T-Groups.Inception = POLCOM.Inception
                T-Groups.Expiry    = POLCOM.Expiry
                T-Groups.Cur_Code  = SUBFYL.Cur_Code
                T-Groups.NetPrem   = T-Groups.NetPrem + SUBFYL.FC_Net
                T-Groups.Charges   = T-Groups.Charges + SUBFYL.FC_Charges
                T-Groups.PropStps  = T-Groups.PropStps + SUBFYL.FC_Stamps 
                T-Groups.Tax       = T-Groups.Tax + SUBFYL.FC_Tax
                T-Groups.Gross     = T-Groups.Gross + SUBFYL.FC_Total
                T-Groups.Com_Amt   = T-Groups.Com_Amt + ROUND(SUBFYL.FC_Net * SUBFYL.Com_Rate / 100,2)
                T-Groups.Com_Rate  = IF T-Groups.NetPrem <> 0 THEN ROUND(T-Groups.Com_Amt * 100 / T-Groups.NetPrem,2) ELSE 0.
        END.
    END.

    FOR EACH T-GROUPS:
        FOR EACH CLAIMS WHERE CLAIMS.Product   = T-GROUPS.Product
                          AND CLAIMS.Policy    = T-GROUPS.Policy
                          AND CLAIMS.Pol_SerNo = T-GROUPS.Pol_SerNo NO-LOCK:
            ASSIGN T-Groups.ClaimsEval = T-Groups.ClaimsEval + (CLAIMS.ClaimEval[1] + CLAIMS.FeesEval[1])
                   T-Groups.LossRatio  = IF T-GROUPS.NetPrem <> 0 THEN ROUND(T-GROUPS.ClaimsEval * 100 / T-GROUPS.NetPrem, 2) ELSE 0.
            IF T-Groups.LossRatio < 0 THEN 
                ASSIGN T-Groups.LossRatio = 0.
        END.
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Dialog-Frame 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.

DO WITH FRAME Dialog-Frame:
    
    IF iIncrementValue = 0 THEN
        ASSIGN LC_StatusBar = "Wait...".
    ELSE 
        ASSIGN LC_StatusBar = LC_StatusBar + ">".
                
    DISPLAY LC_StatusBar WITH FRAME Dialog-Frame.

    /*MESSAGE LC_StatusBar:SCREEN-VALUE.*/
    IF LENGTH(LC_StatusBar) > 65 THEN 
        LC_StatusBar = "".
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetInsName Dialog-Frame 
FUNCTION GetInsName RETURNS CHARACTER
( PI_PIN AS INT, PC_Name AS CHAR) :

  DEF VAR LC_InsName AS CHAR NO-UNDO.
  IF PI_PIN > 0 THEN DO:
     FIND PERSONS WHERE PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PERSONS THEN
        ASSIGN LC_InsName = "*** PIN Not Found ***".
     ELSE
        ASSIGN LC_InsName = PERSONS.Family + ", " +
                            PERSONS.FirstName + 
                            (IF PERSONS.Father <> "" 
                                THEN (" " + PERSONS.Father) ELSE "") +
                            (IF PERSONS.Maiden <> "" 
                                THEN " (" + PERSONS.Maiden + ")" ELSE "").
  END.
  ELSE DO:
     ASSIGN LC_InsName = ENTRY(3,PC_Name,"|") + ", " +
                         ENTRY(1,PC_Name,"|") + 
                         (IF ENTRY(2,PC_Name,"|") <> "" 
                             THEN (" " + ENTRY(2,PC_Name,"|")) ELSE "") +
                         (IF ENTRY(4,PC_Name,"|") <> "" 
                             THEN " (" + ENTRY(4,PC_Name,"|") + ")" ELSE "").
  END.
  RETURN LC_InsName.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

