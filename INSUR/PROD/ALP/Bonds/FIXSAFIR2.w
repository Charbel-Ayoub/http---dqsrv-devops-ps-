&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-FRAME 
/* SMAALP.Sales_SerNo Value Description

   SMAALP.Sales_SerNo = 0   Not Issued
                      = 1   New Bond Issued
                      = 2   Bond Issued in Old System
                      = 3   Bond Cancelled
                      = 4   Bond Cancelled in Old System
*/                    
{incl\sysvar.i}
{incl\getprog.i}
{INSUR\PROD\ALP\KYNCVRS.I}  

&SCOPED-DEFINE MENU_RUN     yes

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ELSE
&IF "{&MENU_RUN}" = "yes" &THEN
{incl\process.i}
&ENDIF
&ENDIF

&SCOPED-DEFINE MODULE        "FIXSAFIR"
&SCOPED-DEFINE REP_NAME      ""
&SCOPED-DEFINE REP_DESC      ""
&SCOPED-DEFINE PATH_NAME     "Dev\Sebouh\"
&SCOPED-DEFINE PROG_NAME     "FIXSAFIR.W"
&SCOPED-DEFINE REP_TEMP       ""
&SCOPED-DEFINE REP_LIB        ""
&SCOPED-DEFINE FRAME-NAME     "Main-Dlg"
&SCOPED-DEFINE DOCUMENTS-DIR  "_DOCUMENTS-DIR"
&SCOPED-DEFINE PROD-LIST      "KSA,KSF"

DEF VAR LC_Work             AS CHAR NO-UNDO.
DEF VAR LL_Work             AS LOG  NO-UNDO.
DEF VAR LI_Work             AS INT  NO-UNDO.

DEF VAR LCB_PROD            AS CHAR INIT "*" NO-UNDO.

DEF VAR DirName             AS CHAR NO-UNDO.
DEF VAR LC_IMP_D            AS CHAR NO-UNDO.

DEF STREAM T-STREAM.

DEF TEMP-TABLE T-BONDS NO-UNDO
    FIELD Product           AS CHAR
    FIELD Policy_No         AS INT
    FIELD HolderPIN         AS INT
    FIELD AgentPIN          AS INT
    FIELD GrpProduct        AS CHAR
    FIELD GrpPolicy         AS INT    
    FIELD Sales_SerNo       AS INT.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-BONDS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-BONDS.Product T-BONDS.Policy_No T-BONDS.HolderPIN T-BONDS.AgentPIN T-BONDS.GrpProduct T-BONDS.GrpPolicy T-BONDS.Sales_SerNo   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW   
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-BONDS NO-LOCK.      APPLY "ENTRY" TO MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME}      FOR EACH T-BONDS NO-LOCK.      APPLY "ENTRY" TO MAIN-BRW.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-BONDS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-BONDS


/* Definitions for DIALOG-BOX Main-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS CB_Prod MAIN-BRW Btn_Import Btn_Save ~
Btn_Cancel RECT-84 
&Scoped-Define DISPLAYED-OBJECTS FC_HDR CB_Prod 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-6 CB_Prod 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14 TOOLTIP "Exit"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Import 
     LABEL "Import" 
     SIZE 15 BY 1.14 TOOLTIP "Import from file".

DEFINE BUTTON Btn_Save 
     LABEL "Update" 
     SIZE 15 BY 1.14 TOOLTIP "Update records".

DEFINE VARIABLE CB_Prod AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS COMBO-BOX INNER-LINES 9
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 24.6 BY 1 TOOLTIP "Select Product"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE FC_HDR AS CHARACTER FORMAT "X(256)":U INITIAL "Updating Bonds" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05 TOOLTIP "Updating Bonds"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-84
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 106 BY 13.1 TOOLTIP "Bonds Information".

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-BONDS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-FRAME _FREEFORM
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-BONDS.Product     FORMAT "X(3)":U WIDTH 9
      T-BONDS.Policy_No   FORMAT ">>>>>>>9":U WIDTH 12
      T-BONDS.HolderPIN         FORMAT ">>>>>>>9":U WIDTH 12
      T-BONDS.AgentPIN         FORMAT ">>>>>>>9":U WIDTH 12
      T-BONDS.GrpProduct  FORMAT "X(3)":U WIDTH 9
      T-BONDS.GrpPolicy   FORMAT ">>>>>>>9":U WIDTH 12
      T-BONDS.Sales_SerNo
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 95.2 BY 9.52
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .62 EXPANDABLE TOOLTIP "Bonds to be updated".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-FRAME
     FC_HDR AT ROW 1.43 COL 45 COLON-ALIGNED NO-LABEL
     CB_Prod AT ROW 4.1 COL 19.4 COLON-ALIGNED
     MAIN-BRW AT ROW 5.71 COL 10.4
     Btn_Import AT ROW 17.19 COL 29
     Btn_Save AT ROW 17.19 COL 50.6
     Btn_Cancel AT ROW 17.19 COL 72.4
     RECT-84 AT ROW 3.29 COL 5.2
     SPACE(3.79) SKIP(3.03)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Updating Bonds"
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
/* SETTINGS FOR DIALOG-BOX Main-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW CB_Prod Main-FRAME */
ASSIGN 
       FRAME Main-FRAME:SCROLLABLE       = FALSE
       FRAME Main-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR COMBO-BOX CB_Prod IN FRAME Main-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN FC_HDR IN FRAME Main-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       FC_HDR:READ-ONLY IN FRAME Main-FRAME        = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM

OPEN QUERY {&SELF-NAME}
     FOR EACH T-BONDS NO-LOCK.

    APPLY "ENTRY" TO MAIN-BRW.
     _END_FREEFORM
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "POLCOM.Rec_Type = ""1""
 AND POLCOM.Product = ""KSA"""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-FRAME Main-FRAME
ON END-ERROR OF FRAME Main-FRAME /* Updating Bonds */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-FRAME Main-FRAME
ON GO OF FRAME Main-FRAME /* Updating Bonds */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-FRAME Main-FRAME
ON WINDOW-CLOSE OF FRAME Main-FRAME /* Updating Bonds */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME Main-FRAME /* Cancel */
DO:
  /*APPLY "CLOSE" TO THIS-PROCEDURE. */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Import
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Import Main-FRAME
ON CHOOSE OF Btn_Import IN FRAME Main-FRAME /* Import */
DO:
    FOR EACH T-BONDS:
        DELETE T-BONDS.
    END.
    RUN FILL_Combo.
    RUN ImportFile.

    RETURN "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Save Main-FRAME
ON CHOOSE OF Btn_Save IN FRAME Main-FRAME /* Update */
DO:
    MESSAGE "Sure you want to Update?"
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm Action"
    UPDATE LL_WORK.

    IF LL_WORK = NO THEN RETURN "".

    RUN UpdateInfo.
    
    IF RETURN-VALUE = "" THEN
        MESSAGE "Records updated sucsessfully!".        
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Prod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Prod Main-FRAME
ON VALUE-CHANGED OF CB_Prod IN FRAME Main-FRAME /* Product */
DO:
  ASSIGN {&SELF-NAME}
         {INCL\GETCOMBO.I LCB_PROD CB_PROD}.
                   
  RUN OPENQUERY.
  APPLY "ENTRY" TO MAIN-BRW.    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-FRAME 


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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-FRAME  _DEFAULT-DISABLE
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
  HIDE FRAME Main-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-FRAME  _DEFAULT-ENABLE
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
  DISPLAY FC_HDR CB_Prod 
      WITH FRAME Main-FRAME.
  ENABLE CB_Prod MAIN-BRW Btn_Import Btn_Save Btn_Cancel RECT-84 
      WITH FRAME Main-FRAME.
  VIEW FRAME Main-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-Main-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_Combo Main-FRAME 
PROCEDURE Fill_Combo :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_LIST AS CHAR NO-UNDO.
DEF VAR LI_I    AS INT  NO-UNDO.
DEF BUFFER B-PRODUCT  FOR PRODUCT.
DEF BUFFER B-CURRENCY FOR CURRENCY.
DEF BUFFER B-AGENCY   FOR AGENCY.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_WORK = ""
          LC_LIST = "".
         
   DO LI_I = 1 TO NUM-ENTRIES({&PROD-LIST}) :
       FIND B-PRODUCT WHERE B-PRODUCT.PRODUCT = ENTRY(LI_I,{&PROD-LIST})
                        AND B-PRODUCT.ALProduct NO-LOCK NO-ERROR.
       IF NOT AVAIL B-PRODUCT THEN NEXT.
       ASSIGN LC_WORK = LC_WORK + "," + B-PRODUCT.Prod_Desc
              LC_LIST = LC_LIST + "," + B-PRODUCT.PRODUCT.
   END.
   
   ASSIGN cb_PROD:PRIVATE-DATA = "All" + LC_WORK + "|" + "*" + LC_LIST.
   ASSIGN LCB_PROD = "*".
          
   ASSIGN {INCL\INICOMBO.I CB_PROD}
          {INCL\SETCOMBO.I LCB_PROD CB_PROD}
          CB_PROD:SCREEN-VALUE = CB_PROD.
   
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ImportFile Main-FRAME 
PROCEDURE ImportFile :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_FileName  AS CHAR NO-UNDO. 
DEF VAR LC_List      AS CHAR NO-UNDO.
DEF VAR LI_Count     AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_FileName = DirName + "\SafirAll.txt".
    
    INPUT FROM VALUE(LC_FileName).
    REPEAT:
        IMPORT UNFORMATTED LC_List. 

        IF NUM-ENTRIES(LC_List) > 5 THEN DO:
            CREATE T-BONDS.
            ASSIGN T-BONDS.Product     = ENTRY(1,LC_List)
                   T-BONDS.Policy_No   = INT(ENTRY(2,LC_List))
                   T-BONDS.HolderPIN   = INT(ENTRY(3,LC_List))
                   T-BONDS.AgentPIN    = INT(ENTRY(4,LC_List))
                   T-BONDS.GrpProduct  = ENTRY(5,LC_List)
                   T-BONDS.GrpPolicy   = INT(ENTRY(6,LC_List))
                   T-BONDS.Sales_SerNo = (IF NUM-ENTRIES(LC_List) = 7 THEN INT(ENTRY(7,LC_List)) ELSE 0).
            ASSIGN LI_Count = LI_Count + 1.
        END.        
    END.           

    OPEN QUERY MAIN-BRW 
            FOR EACH T-BONDS NO-LOCK.    
END.               
                   
RETURN "".         
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Initialize Main-FRAME 
PROCEDURE Initialize :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-DLG:       
    RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_IMP_D).
    IF RETURN-VALUE <> "" THEN RETURN "ERROR".
    
    ASSIGN DirName  = LC_IMP_D + "\Insur".
    RUN ImportFile.
    RUN FILL_Combo.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery Main-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF LCB_PROD = "*" THEN DO:
       OPEN QUERY MAIN-BRW 
            FOR EACH T-BONDS NO-LOCK.
    END.
    ELSE DO:
        OPEN QUERY MAIN-BRW 
             FOR EACH T-BONDS WHERE T-BONDS.Product = LCB_PROD NO-LOCK.                 
    END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateInfo Main-FRAME 
PROCEDURE UpdateInfo :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF LCB_PROD = "*" THEN DO:
        FOR EACH T-BONDS:
            FIND POLCOM WHERE POLCOM.Rec_Type  = "1"
                          AND POLCOM.Product   = T-BONDS.Product
                          AND POLCOM.Policy_No = T-BONDS.Policy_No NO-LOCK NO-ERROR.
            IF AVAIL POLCOM THEN DO:
                FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO EXCLUSIVE-LOCK NO-ERROR.
                IF AVAIL SMAALP THEN DO:
                    ASSIGN SMAALP.Sales_SerNo = T-BONDS.Sales_SerNo
                           SMAALP.GrpProduct  = T-BONDS.GrpProduct
                           SMAALP.GrpPolicy   = T-BONDS.GrpPolicy.
                END.
                ELSE DO:
                    MESSAGE "SMAALP Record Not Found!".
                END.
            END.
            ELSE DO:
                MESSAGE "POLCOM Record Not Found!".
            END.
        END.
    END.
    ELSE DO:
        FOR EACH T-BONDS WHERE T-BONDS.Product = LCB_PROD:
            FIND POLCOM WHERE POLCOM.Rec_Type  = "1"
                          AND POLCOM.Product   = T-BONDS.Product
                          AND POLCOM.Policy_No = T-BONDS.Policy_No NO-LOCK NO-ERROR.
            IF AVAIL POLCOM THEN DO:
                FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO EXCLUSIVE-LOCK NO-ERROR.
                IF AVAIL SMAALP THEN DO:
                    ASSIGN SMAALP.Sales_SerNo = T-BONDS.Sales_SerNo
                           SMAALP.GrpProduct  = T-BONDS.GrpProduct
                           SMAALP.GrpPolicy   = T-BONDS.GrpPolicy.
                END.
                ELSE DO:
                    MESSAGE "SMAALP Record Not Found!".
                END.
            END.
            ELSE DO:
                MESSAGE "POLCOM Record Not Found!".
            END.
        END.
    END.
END.

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Validate Main-FRAME 
PROCEDURE Validate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:

END.

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

