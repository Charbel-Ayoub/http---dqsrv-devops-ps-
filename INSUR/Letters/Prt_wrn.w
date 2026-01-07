&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\PolPaym.w
 Description: Payment Frequency and Mode of POLCOM
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           POLPAYM
&SCOPED-DEFINE MAIN-TABLE       POLCOM
/* &SCOPED-DEFINE CAPS-LIST        */
/* &SCOPED-DEFINE RETURN-LIST  */
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE DQNO-HELP        yes

{incl\TM-InitX.i}
/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 /*DEF PARAMETER BUFFER POLCOM  FOR POLCOM.*/
 DEF INPUT PARAMETER PI_POLSERNO AS INT  NO-UNDO.
 DEF INPUT PARAMETER PD_DATE     AS DATE NO-UNDO.
 DEF INPUT PARAMETER PC_STATUS   AS CHAR NO-UNDO.
 DEF INPUT PARAMETER PC_WACTION   AS CHAR NO-UNDO.

 DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
 DEF OUTPUT PARAMETER PL_CANCEL AS LOG           NO-UNDO.
&ELSE
 DEF VAR PC_WAction      AS CHAR  INIT "Edit" NO-UNDO.
 DEF VAR PI_POLSERNO   AS INT   NO-UNDO.
 DEF VAR PL_CANCEL     AS LOG   NO-UNDO.
 
 FIND FIRST POLCOM NO-LOCK NO-ERROR.

&ENDIF
DEF VAR P_ACTION            AS CHAR          NO-UNDO.
DEF VAR LL_TPProd           AS LOG           NO-UNDO.
DEF VAR LC_prv_stat         AS CHAR          NO-UNDO.
DEF VAR ld_prv_sdate        AS DATE          NO-UNDO.
DEF VAR LC_WRNACTION        AS CHAR          NO-UNDO.
DEF VAR LI_TotUnpaid        AS INT INIT 0    NO-UNDO.
DEF VAR LD_TotUnpaidAmnt    AS DEC           NO-UNDO.

DEF BUFFER B-Unpaid FOR Unpaid.

DEF VAR LC_agtdesc      AS CHAR     NO-UNDO.
{thecompanyname.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS TG_select TG_AGT B_DONE B_Cancel 
&Scoped-Define DISPLAYED-OBJECTS TG_select TG_AGT lc_Agt_Code LC_AgentName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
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
     SIZE 15.2 BY 1.38.

DEFINE BUTTON B_DONE AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE LC_AgentName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE lc_Agt_Code AS CHARACTER FORMAT "x(4)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-163
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 90.6 BY 2.19.

DEFINE VARIABLE TG_AGT AS LOGICAL INITIAL no 
     LABEL "By Agent" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.2 BY 1.14
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE TG_select AS LOGICAL INITIAL yes 
     LABEL "Selection" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.2 BY 1.14
     FGCOLOR 1  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     TG_select AT ROW 2.71 COL 7.8
     TG_AGT AT ROW 4.52 COL 7.8
     lc_Agt_Code AT ROW 4.52 COL 22 COLON-ALIGNED NO-LABEL
     LC_AgentName AT ROW 4.52 COL 37.8 NO-LABEL
     B_DONE AT ROW 7.43 COL 21.4 HELP
          "Save Record & Exit"
     B_Cancel AT ROW 7.43 COL 53.6 HELP
          "Abort Update & Exit"
     RECT-163 AT ROW 7 COL 3.2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 95.6 BY 8.62
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Print Warning Selection"
         COLUMN             = 29.6
         ROW                = 6.62
         HEIGHT             = 8.67
         WIDTH              = 95.6
         MAX-HEIGHT         = 32.86
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 32.86
         VIRTUAL-WIDTH      = 204.8
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* SETTINGS FOR FILL-IN LC_AgentName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN lc_Agt_Code IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-163 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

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

&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-WIN
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
  ASSIGN PL_CANCEL = TRUE.
  APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DONE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DONE MAIN-WIN
ON CHOOSE OF B_DONE IN FRAME MAIN-FRAME /* OK */
DO:  
    RUN Prt_List.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME lc_Agt_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL lc_Agt_Code MAIN-WIN
ON HELP OF lc_Agt_Code IN FRAME MAIN-FRAME
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_AgentName
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl/fldhelp.i "help\Agents.w(True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL lc_Agt_Code MAIN-WIN
ON LEAVE OF lc_Agt_Code IN FRAME MAIN-FRAME
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_AgentName
  &SCOPED-DEFINE DISPLAY-MSG       yes
  ASSIGN {&SELF-NAME}.
  IF {&SELF-NAME} = "" THEN DO:
     ASSIGN {&DESC-FIELD}:SCREEN-VALUE = "*** All Agents ***"
            {&SELF-NAME} = "*".
     RETURN "".
  END.
  
  /* {incl\IfHelpGo.i} */
  RUN lib\GetAgent.p ({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
  IF RETURN-VALUE = "" THEN DO:
     {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
  END.
  ELSE DO:
     APPLY "HELP" TO {&SELF-NAME}.
     RETURN NO-APPLY.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TG_AGT
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TG_AGT MAIN-WIN
ON VALUE-CHANGED OF TG_AGT IN FRAME MAIN-FRAME /* By Agent */
DO:
  ASSIGN {&self-name}.
  IF NOT tg_agt THEN DO:
      ASSIGN lc_Agt_Code:SCREEN-VALUE  = ""
             LC_AgentName:SCREEN-VALUE = ""
             lc_Agt_Code:SENSITIVE     = NO 
             lc_Agt_Code 
             LC_AgentName.
  END.
  ELSE DO:
      ASSIGN lc_Agt_Code:SENSITIVE     = YES
             TG_select:SCREEN-VALUE    = STRING(NO)
             TG_select.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TG_select
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TG_select MAIN-WIN
ON VALUE-CHANGED OF TG_select IN FRAME MAIN-FRAME /* Selection */
DO:
  ASSIGN {&self-name}.
  IF tg_select THEN DO:
      ASSIGN lc_Agt_Code:SCREEN-VALUE  = ""
             LC_AgentName:SCREEN-VALUE = ""
             lc_Agt_Code:SENSITIVE     = NO 
             TG_AGT:SCREEN-VALUE       = string(NO)
             TG_AGT
             lc_Agt_Code 
             LC_AgentName.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

{incl\TM-MainX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CRT_DOC_AGT MAIN-WIN 
PROCEDURE CRT_DOC_AGT :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    FIND codes WHERE CODES.TBL_NAME = "WRN_ACTION"
                 AND CODES.CODE     = Warnings.wrn_Action NO-LOCK.
    IF AVAILABLE CODES THEN ASSIGN LC_WRNACTION = warnings.wrn_Action + "-" + CODES.Eng_Full.
                       ELSE ASSIGN LC_WRNACTION = warnings.wrn_Action.
    CREATE DOCDET.
    ASSIGN DOCDET.Det_Section = UNPAID.Agt_Code + "|" + STRING(PRODUCT.ALProduct)
           DOCDET.DocType     = "WR-" + gc_station
           DOCDET.Det_Type    = UNPAID.Agt_Code 
           DOCDET.Det_Fld1    = LC_WRNACTION + "|" + WARNINGS.Product + "|" + 
                                STRING(WARNINGS.Policy_No,">>>>>>>9") + "|" + STRING(SUBFYL.Endors_No,">>>>>>9") 
           DOCDET.Det_Fld2    = POLCOM.PolicyName + " [" + TRIM(STRING(POLCOM.PIN)) + "]"
           DOCDET.Det_Fld3    = CURRENCY.Cur_Short 
           DOCDET.Det_Fld4    = TRIM(STRING(SUBFYL.FC_Total,"->>>,>>>,>>>,>>9.99<")) + "|" + TRIM(STRING(LI_TotUnpaid)) + "|" + TRIM(STRING(LD_TotUnpaidAmnt,"->>>,>>>,>>>,>>9.99<"))
           DOCDET.Det_Fld5    = STRING(WARNINGS.wrn_lapsdate,"99/99/9999") 
           DOCDET.Det_Fld6    = (IF WARNINGS.Wrn_Status = "W" THEN "Waiting" 
                                ELSE (IF WARNINGS.Wrn_Status = "D" THEN "Generated" ELSE "Cancelled"))
           DOCDET.Det_Fld7    = STRING(WARNINGS.Extract_Date,"99/99/9999") + "|" + STRING(UNPAID.DueDate,"99/99/9999")
           DOCDET.Det_Fld8    = LC_agtdesc . 
    RELEASE DOCDET.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CRT_DOC_ALL MAIN-WIN 
PROCEDURE CRT_DOC_ALL :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    FIND codes WHERE CODES.TBL_NAME = "WRN_ACTION"
                 AND CODES.CODE     = warnings.wrn_Action NO-LOCK.
    IF AVAILABLE CODES THEN ASSIGN LC_WRNACTION = warnings.wrn_Action + "-" + CODES.Eng_Full.
                       ELSE ASSIGN LC_WRNACTION = warnings.wrn_Action.
        CREATE DOCDET.
        ASSIGN DOCDET.Det_Section = LC_WRNACTION  + "|" + STRING(PRODUCT.ALProduct)
               DOCDET.DocType     = "WR-" + gc_station
               DOCDET.Pol_SerNo   = WARNINGS.Policy_No
               DOCDET.Sub_SerNo   = SUBFYL.Endors_No
               DOCDET.Det_Type    = LC_WRNACTION
               DOCDET.Det_Fld1    = WARNINGS.Product 
               DOCDET.Det_Fld2    = POLCOM.PolicyName + " [" + TRIM(STRING(POLCOM.PIN)) + "]"
               DOCDET.Det_Fld3    = CURRENCY.Cur_Short
               DOCDET.Det_Fld4    = TRIM(STRING(SUBFYL.FC_Total,"->>>,>>>,>>>,>>9.99<")) + "|" + TRIM(STRING(LI_TotUnpaid)) + "|" + TRIM(STRING(LD_TotUnpaidAmnt,"->>>,>>>,>>>,>>9.99<"))
               DOCDET.Det_Fld5    = STRING(WARNINGS.wrn_lapsdate,"99/99/9999")
               DOCDET.Det_Fld6    = (IF WARNINGS.Wrn_Status = "W" THEN "Waiting" 
                                    ELSE (IF WARNINGS.Wrn_Status = "D" THEN "Generated" ELSE "Cancelled"))
               DOCDET.Det_Fld7    = STRING(WARNINGS.Extract_Date,"99/99/9999")  + "|" + STRING(UNPAID.DueDate,"99/99/9999")
               DOCDET.Det_Fld8    = "".
        RELEASE DOCDET.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CRT_DOC_BRD MAIN-WIN 
PROCEDURE CRT_DOC_BRD :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FIND Codes WHERE CODES.TBL_NAME = "WRN_ACTION"
             AND CODES.CODE     = Warnings.wrn_Action NO-LOCK.

IF AVAILABLE CODES THEN ASSIGN LC_WRNACTION = warnings.wrn_Action + "-" + CODES.Eng_Full.
                   ELSE ASSIGN LC_WRNACTION = warnings.wrn_Action.
    CREATE DOCDET.
    ASSIGN DOCDET.Det_Section = UNPAID.Agt_Code 
           DOCDET.DocType     = "WR-" + Gc_station
           DOCDET.Det_Type    = UNPAID.Agt_Code 
           DOCDET.Det_Fld1    = LC_WRNACTION + "|" + WARNINGS.Product + "|" + 
                                STRING(WARNINGS.Policy_No,">>>>>>>9") + "|" + STRING(SUBFYL.Endors_No,">>>>>>9")
           DOCDET.Det_Fld2    = POLCOM.PolicyName + " [" + TRIM(STRING(POLCOM.PIN)) + "]"
           DOCDET.Det_Fld3    = CURRENCY.Cur_Short 
           DOCDET.Det_Fld4    = TRIM(STRING(SUBFYL.FC_Total,"->>>,>>>,>>>,>>9.99<")) + "|" + TRIM(STRING(LI_TotUnpaid)) + "|" + TRIM(STRING(LD_TotUnpaidAmnt,"->>>,>>>,>>>,>>9.99<"))
         /*  DOCDET.Det_Fld5    = STRING(WARNINGS.wrn_lapsdate,"99/99/9999") */
           DOCDET.Det_Fld6    = (IF WARNINGS.Wrn_Status = "W" THEN "Waiting" 
                                ELSE (IF WARNINGS.Wrn_Status = "D" THEN "Generated" ELSE "Cancelled"))
           DOCDET.Det_Fld7    = STRING(WARNINGS.Extract_Date,"99/99/9999") + "|" + STRING(UNPAID.DueDate,"99/99/9999")
           DOCDET.Det_Fld8    = LC_agtdesc + "|" + REPLACE(UNPAID.CollectorCode,"%","") . 
   RELEASE DOCDET.

    RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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
  DISPLAY TG_select TG_AGT lc_Agt_Code LC_AgentName 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE TG_select TG_AGT B_DONE B_Cancel 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE prt_list MAIN-WIN 
PROCEDURE prt_list :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_filtertype      AS CHAR NO-UNDO.
DEF VAR LC_filter          AS CHAR NO-UNDO.
DEF VAR LC_otherparameters AS CHAR NO-UNDO.
DEF VAR LC_RepLib          AS CHAR NO-UNDO.
DEF VAR LC_RepName         AS CHAR NO-UNDO.
DEF VAR LC_Title           AS CHAR NO-UNDO.
DEF VAR li_copies          AS INT  NO-UNDO.
DEF VAR LC_MSG             AS CHAR NO-UNDO.
DEF VAR LC_PRTWERE         AS CHAR NO-UNDO.

DEF BUFFER B-DOCDET FOR DOCDET.
IF tg_agt THEN APPLY "leave" TO lc_Agt_Code IN FRAME main-frame.
FOR EACH docdet WHERE DOCDET.DocType = "WR-" + gc_station NO-LOCK:
    FIND B-DOCDET WHERE RECID(B-DOCDET) = RECID(DOCDET) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF AVAILABLE B-DOCDET THEN DELETE B-docdet.
END.
/*
&SCOPED-DEFINE PRT-WERE        WHERE Warnings.extract_date = pd_Date
&SCOPED-DEFINE PRT-WEREST      WHERE Warnings.extract_date = pd_Date ~
                               AND WARNINGS.Wrn_Status   = PC_STATUS
&SCOPED-DEFINE PRT-WEREACST    WHERE Warnings.extract_date = pd_Date ~
                               AND trim(entry(1,warnings.wrn_Action,"-")) = pc_waction ~
                               AND WARNINGS.Wrn_Status   = PC_STATUS
&SCOPED-DEFINE PRT-WEREAC      WHERE Warnings.extract_date = pd_Date ~
                               AND trim(entry(1,warnings.wrn_Action,"-")) = pc_waction ~
                               
&SCOPED-DEFINE PRT-GNR       (IF pc_waction = "*" THEN (IF PC_STATUS = "*" THEN {&PRT-WERE} ELSE {&PRT-WEREST}) ELSE (IF PC_STATUS = "*" THEN {&PRT-WEREAC} ELSE {&PRT-WEREACST}))
*/

IF TG_AGT THEN DO:
    IF lc_Agt_Code = "" THEN ASSIGN lc_Agt_Code = "*".
    IF Pc_waction = "*" THEN DO:
        IF PC_STATUS = "*" THEN DO:
            FOR EACH WARNINGS WHERE Warnings.extract_date = pd_Date USE-INDEX warnbyact NO-LOCK,
            EACH POLCOM WHERE POLCOM.Rec_Type     = "1" 
                          AND POLCOM.Product      = WARNINGS.Product
                          AND POLCOM.Policy_No    = WARNINGS.Policy_No USE-INDEX POLCOM NO-LOCK,
            EACH UNPAID WHERE UNPAID.ReferCode    = WARNINGS.ReferCode 
                          AND UNPAID.SerialNo     = WARNINGS.SerialNo 
                          AND CAN-DO(lc_Agt_Code,UNPAID.Agt_Code)
                        NO-LOCK,
            EACH SUBFYL WHERE SUBFYL.Sub_SerNo    = UNPAID.SerialNo NO-LOCK,
            EACH Product WHERE Product.Product    = Polcom.Product NO-LOCK,
            EACH CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK:
            IF WARNINGS.Wrn_Status = "C" OR WARNINGS.Wrn_Action = "10" THEN NEXT.
            /*BREAK BY UNPAID.Agt_Code
                  BY warnings.wrn_Action:*/
                RUN lib\GetAgent.p (UNPAID.Agt_Code, NO, OUTPUT LC_agtdesc).
                IF RETURN-VALUE <> "" THEN ASSIGN LC_agtdesc = "Unknown Agent".
                RUN Tot_Unpaid_Per_Policy.  
                RUN CRT_DOC_AGT.                
            END.
        END.
        ELSE DO:
            FOR EACH WARNINGS WHERE Warnings.extract_date = pd_Date 
                                AND WARNINGS.Wrn_Status   = PC_STATUS
                              USE-INDEX warnbyact NO-LOCK,
                EACH POLCOM WHERE POLCOM.Rec_Type     = "1" 
                              AND POLCOM.Product      = WARNINGS.Product
                              AND POLCOM.Policy_No    = WARNINGS.Policy_No USE-INDEX POLCOM NO-LOCK,
                EACH UNPAID WHERE UNPAID.ReferCode    = WARNINGS.ReferCode 
                              AND UNPAID.SerialNo     = WARNINGS.SerialNo 
                              AND CAN-DO(lc_Agt_Code,UNPAID.Agt_Code)
                            NO-LOCK,
                EACH SUBFYL WHERE SUBFYL.Sub_SerNo    = UNPAID.SerialNo NO-LOCK,
                EACH Product WHERE Product.Product    = Polcom.Product NO-LOCK,
                EACH CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK:
                IF WARNINGS.Wrn_Action = "10" THEN NEXT.
                RUN lib\GetAgent.p (UNPAID.Agt_Code, NO, OUTPUT LC_agtdesc).
                IF RETURN-VALUE <> "" THEN ASSIGN LC_agtdesc = "Unknown Agent".
                RUN Tot_Unpaid_Per_Policy. 
                RUN CRT_DOC_AGT.           
            END.
        END.
    END.
    ELSE DO:
        IF PC_STATUS = "*" THEN DO:
            FOR EACH WARNINGS WHERE Warnings.extract_date = pd_Date 
                                AND warnings.wrn_Action   = pc_waction
                                    /*trim(entry(1,warnings.wrn_Action,"-")) = pc_waction*/
                              USE-INDEX warnbyact NO-LOCK,
            EACH POLCOM WHERE POLCOM.Rec_Type     = "1" 
                          AND POLCOM.Product      = WARNINGS.Product
                          AND POLCOM.Policy_No    = WARNINGS.Policy_No USE-INDEX POLCOM NO-LOCK,
            EACH UNPAID WHERE UNPAID.ReferCode    = WARNINGS.ReferCode 
                          AND UNPAID.SerialNo     = WARNINGS.SerialNo 
                          AND CAN-DO(lc_Agt_Code,UNPAID.Agt_Code)
                        NO-LOCK,
            EACH SUBFYL WHERE SUBFYL.Sub_SerNo    = UNPAID.SerialNo NO-LOCK,
            EACH Product WHERE Product.Product    = Polcom.Product NO-LOCK,
            EACH CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK:
                IF WARNINGS.Wrn_Status = "C" THEN NEXT.
                RUN lib\GetAgent.p (UNPAID.Agt_Code, NO, OUTPUT LC_agtdesc).
                IF RETURN-VALUE <> "" THEN ASSIGN LC_agtdesc = "Unknown Agent".
                RUN Tot_Unpaid_Per_Policy. 
                IF WARNINGS.Wrn_Action = "10" THEN 
                    RUN  CRT_DOC_BRD.
                ELSE
                    RUN CRT_DOC_AGT.              
            END.
        END.
        ELSE DO:
            FOR EACH WARNINGS WHERE Warnings.extract_date = pd_Date 
                                AND warnings.wrn_Action   = pc_waction
                                AND WARNINGS.Wrn_Status   = PC_STATUS
                              USE-INDEX warnbyact NO-LOCK,
                EACH POLCOM WHERE POLCOM.Rec_Type     = "1" 
                              AND POLCOM.Product      = WARNINGS.Product
                              AND POLCOM.Policy_No    = WARNINGS.Policy_No USE-INDEX POLCOM NO-LOCK,
                EACH UNPAID WHERE UNPAID.ReferCode    = WARNINGS.ReferCode 
                              AND UNPAID.SerialNo     = WARNINGS.SerialNo 
                              AND CAN-DO(lc_Agt_Code,UNPAID.Agt_Code)
                            NO-LOCK,
                EACH SUBFYL WHERE SUBFYL.Sub_SerNo    = UNPAID.SerialNo NO-LOCK,
                EACH Product WHERE Product.Product    = Polcom.Product NO-LOCK,
                EACH CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK:
                
                RUN lib\GetAgent.p (UNPAID.Agt_Code, NO, OUTPUT LC_agtdesc).
                IF RETURN-VALUE <> "" THEN ASSIGN LC_agtdesc = "Unknown Agent".
                RUN Tot_Unpaid_Per_Policy.
                IF WARNINGS.Wrn_Action = "10" THEN 
                    RUN CRT_DOC_BRD.
                ELSE
                    RUN CRT_DOC_AGT.
            END.
        END.
    END.
END.
ELSE DO:
    IF Pc_Waction = "*" THEN DO:
        IF PC_STATUS = "*" THEN DO:
            FOR EACH WARNINGS WHERE Warnings.extract_date = pd_Date USE-INDEX warnbyact NO-LOCK,
            EACH POLCOM WHERE POLCOM.Rec_Type     = "1" 
                          AND POLCOM.Product      = WARNINGS.Product
                          AND POLCOM.Policy_No    = WARNINGS.Policy_No USE-INDEX POLCOM NO-LOCK,
            EACH UNPAID WHERE UNPAID.ReferCode    = WARNINGS.ReferCode 
                          AND UNPAID.SerialNo     = WARNINGS.SerialNo
                        NO-LOCK,
            EACH SUBFYL WHERE SUBFYL.Sub_SerNo    = UNPAID.SerialNo NO-LOCK,
            EACH Product WHERE Product.Product    = Polcom.Product NO-LOCK,
            EACH CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK
            BREAK BY WARNINGS.Product
                  BY WARNINGS.Policy_No:
                IF WARNINGS.Wrn_Status = "C" OR WARNINGS.Wrn_Action = "10" THEN NEXT.
                RUN Tot_Unpaid_Per_Policy.
                RUN CRT_DOC_ALL.
            END.
        END.
        ELSE DO:
            FOR EACH WARNINGS WHERE Warnings.extract_date = pd_Date 
                                AND WARNINGS.Wrn_Status   = PC_STATUS
                              USE-INDEX warnbyact NO-LOCK,
                EACH POLCOM WHERE POLCOM.Rec_Type     = "1" 
                              AND POLCOM.Product      = WARNINGS.Product
                              AND POLCOM.Policy_No    = WARNINGS.Policy_No USE-INDEX POLCOM NO-LOCK,
                EACH UNPAID WHERE UNPAID.ReferCode    = WARNINGS.ReferCode 
                              AND UNPAID.SerialNo     = WARNINGS.SerialNo
                            NO-LOCK,
                EACH SUBFYL WHERE SUBFYL.Sub_SerNo    = UNPAID.SerialNo NO-LOCK,
                EACH Product WHERE Product.Product    = Polcom.Product NO-LOCK,
                EACH CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK
                BREAK BY WARNINGS.Product
                      BY WARNINGS.Policy_No:
                IF WARNINGS.Wrn_Action = "10" THEN NEXT.
                RUN Tot_Unpaid_Per_Policy.
                RUN CRT_DOC_ALL.
            END.
        END.
    END.
    ELSE DO:
        IF PC_STATUS = "*" THEN DO:
            FOR EACH WARNINGS WHERE Warnings.extract_date = pd_Date 
                                AND warnings.wrn_Action   = pc_waction
                              USE-INDEX warnbyact NO-LOCK,
            EACH POLCOM WHERE POLCOM.Rec_Type     = "1" 
                          AND POLCOM.Product      = WARNINGS.Product
                          AND POLCOM.Policy_No    = WARNINGS.Policy_No USE-INDEX POLCOM NO-LOCK,
            EACH UNPAID WHERE UNPAID.ReferCode    = WARNINGS.ReferCode 
                          AND UNPAID.SerialNo     = WARNINGS.SerialNo
                        NO-LOCK,
            EACH SUBFYL WHERE SUBFYL.Sub_SerNo    = UNPAID.SerialNo NO-LOCK,
            EACH Product WHERE Product.Product    = Polcom.Product NO-LOCK,
            EACH CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK
            BREAK BY WARNINGS.Product
                  BY WARNINGS.Policy_No:
                IF WARNINGS.Wrn_Status = "C" THEN NEXT.
                RUN Tot_Unpaid_Per_Policy.
                IF WARNINGS.Wrn_Action = "10" THEN 
                    RUN CRT_DOC_BRD.
                ELSE 
                    RUN CRT_DOC_ALL.
            END.
        END.
        ELSE DO:
            FOR EACH WARNINGS WHERE Warnings.extract_date = pd_Date 
                                AND warnings.wrn_Action   = pc_waction
                                AND WARNINGS.Wrn_Status   = PC_STATUS
                              USE-INDEX warnbyact NO-LOCK,
                EACH POLCOM WHERE POLCOM.Rec_Type     = "1" 
                              AND POLCOM.Product      = WARNINGS.Product
                              AND POLCOM.Policy_No    = WARNINGS.Policy_No USE-INDEX POLCOM NO-LOCK,
                EACH UNPAID WHERE UNPAID.ReferCode    = WARNINGS.ReferCode 
                              AND UNPAID.SerialNo     = WARNINGS.SerialNo 
                            NO-LOCK,
                EACH SUBFYL WHERE SUBFYL.Sub_SerNo    = UNPAID.SerialNo NO-LOCK,
                EACH Product WHERE Product.Product    = Polcom.Product NO-LOCK,
                EACH CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK
                BREAK BY WARNINGS.Product
                      BY WARNINGS.Policy_No:
                RUN Tot_Unpaid_Per_Policy.
                IF WARNINGS.Wrn_Action = "10" THEN 
                    RUN CRT_DOC_BRD.
                ELSE
                    RUN CRT_DOC_ALL.
            END.
        END.
    END.
END.

FIND FIRST docdet WHERE DOCDET.DocType = "WR-" + gc_station NO-LOCK NO-ERROR.
IF NOT AVAILABLE DOCDET THEN DO:
    MESSAGE "Nothing To Print!".
    RETURN "".
END.
ASSIGN LC_FilterType = "O"     /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
       LC_RepLib = "INSUR\letters\" + "{&thecompanyname}" + "\LETTERS.PRL"  /*"INSUR\LETTERS\LETTERS.PRL"*/
       LC_RepName = (IF Pc_Waction = "10" THEN "WRNBRD" ELSE (IF TG_AGT THEN "WRN_AGT" ELSE "WRN_LST"))
       LC_Title = "Warnings List"
       LI_Copies = 0       /* Set to 0 to enable the user to choose */
       LC_OtherParameters = ""
       LC_FILTER = 'DOCDET.DocType = "WR-' + GC_STATION + '"'.


RUN UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies).
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/* -----------------------------------------------------------
     Purpose:     
-------------------------------------------------------------*/

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTables MAIN-WIN 
PROCEDURE SetTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN lc_Agt_Code:SENSITIVE     = NO .
    /*
    IF PI_POLSERNO <> 0 THEN DO:
        FIND POLCOM WHERE POLCOM.POL_SERNO = PI_POLSERNO NO-LOCK NO-ERROR.
        IF AVAILABLE polcom THEN DO:
            FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
            IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
            FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
            IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
            FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAILABLE SMAALP THEN do:
                MESSAGE "SMAALP Not Found".
                RETURN  "ERROR".
            END.
            ASSIGN LI_Pol         = POLCOM.POLICY_NO
                   Lc_prod        = POLCOM.PRODUCT
                   LC_Product     = (PRODUCT.PROD_DESC + " (" + PRODUCT.PRODUCT + ")")
                   LC_INSURED     = (PERSONS.PER_TITLE + " " + {INCL\FULLNAME.I} + " (" + STRING(PERSONS.PIN) + ")")
                   F_SDate        = POLCOM.Status_Date
                   Rd_status      = POLCOM.Status_Code
                   Tg_skip        = (ENTRY(1,SMAALP.Wrn_Detail,"|") <> "")
                   Tg_APL         = SMAALP.PolApl
                   LC_prv_stat    = POLCOM.Status_Code
                   ld_prv_sdate   = POLCOM.Status_Date.
            RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
             IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
            ASSIGN LC_CurCode  = ENTRY(1,LC_Work).
        END.
    END.
    */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Tot_Unpaid_Per_Policy MAIN-WIN 
PROCEDURE Tot_Unpaid_Per_Policy :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_status AS CHAR NO-UNDO.
DEF VAR LI_I      AS INT  NO-UNDO.

DO WITH FRAME Main-frame:
   ASSIGN LI_TotUnpaid     = 0
          LD_TotUnpaidAmnt = 0
          LC_status        = "U,W".

    DO LI_I = 1 TO NUM-ENTRIES(LC_STATUS):
       FOR EACH B-UNPAID WHERE B-UNPAID.Prm_Status = ENTRY(LI_I,LC_STATUS)
                           AND B-UNPAID.Product    = UNPAID.Product   
                           AND B-UNPAID.Policy_No  = UNPAID.Policy_No NO-LOCK:
    
           ASSIGN LD_TotUnpaidAmnt = (IF B-UNPAID.Prm_Status = "U" THEN LD_TotUnpaidAmnt + (B-UNPAID.TotalFC - B-UNPAID.PAIDFC - B-UNPAID.Discount)
                                                                   ELSE LD_TotUnpaidAmnt + B-UNPAID.UnclearedFC).
                  LI_TotUnpaid     = LI_TotUnpaid + 1.
       END.
    END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

